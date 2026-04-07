import Foundation
import AVFoundation
import UIKit

// ============================================================
// CVPipelineCoordinator — ACE Tennis App (iOS)
// Top-level orchestrator: Camera → Skeleton → Buffer → Classify → Persist
// ============================================================

// MARK: - TennisVisionDelegate

protocol TennisVisionDelegate: AnyObject {
    @MainActor func didDetectSkeleton(_ keypoints: [NormalizedKeypoint])
    @MainActor func didClassifyStroke(_ event: StrokeEvent)
    @MainActor func didUpdateSessionState(_ state: CVSessionState)
    @MainActor func didEncounterError(_ error: CVPipelineError)
}

// MARK: - CVPipelineCoordinator

@MainActor
final class CVPipelineCoordinator: ObservableObject {

    // MARK: Published State

    @Published var state: CVSessionState = .idle
    @Published var currentKeypoints: [NormalizedKeypoint]?
    @Published var latestStroke: StrokeEvent?
    @Published var strokeCount: Int = 0
    @Published var sessionDuration: TimeInterval = 0
    @Published var averageLatencyMs: Double = 0
    @Published var isUsingMockClassifier: Bool = false

    // MARK: Delegate

    weak var delegate: TennisVisionDelegate?

    // MARK: Private Properties

    let captureSession: CVCaptureSession
    private let skeletonExtractor: SkeletonExtractor
    private let normalizer: KeypointNormalizer
    private var classifier: any StrokeClassifier
    private let frameBuffer: FrameBuffer
    private let persistenceManager: CVPersistenceManager

    private var activeCVSession: LocalCVSession?
    private var sessionStartTime: Date?
    private var latencySamples: [Double] = []
    private var durationTask: Task<Void, Never>?

    /// Frame throttling: only process every Nth camera frame for skeleton extraction.
    /// At 30fps camera, stride=5 → 6 skeleton extractions/sec (matches BiLSTM design).
    private var frameCounter: Int = 0
    private let frameStride: Int = 5

    /// Prevents overlapping frame processing on MainActor (backpressure guard).
    private var isProcessingFrame = false

    /// Minimum interval between detected strokes to prevent rapid-fire duplicates.
    private let strokeCooldown: TimeInterval = 1.0
    private var lastStrokeTime: Date?

    private let visionQueue = DispatchQueue(label: "com.ace.cv.vision", qos: .userInitiated)

    // MARK: Init

    init(
        classifier: any StrokeClassifier = MockStrokeClassifier(),
        persistenceManager: CVPersistenceManager = CVPersistenceManager.shared
    ) {
        self.captureSession = CVCaptureSession()
        self.skeletonExtractor = SkeletonExtractor()
        self.normalizer = KeypointNormalizer()
        self.classifier = classifier
        self.frameBuffer = FrameBuffer()
        self.persistenceManager = persistenceManager

        // Set capture session delegate (requires nonisolated handling)
        self.captureSession.delegate = nil  // Will be set in configure()
    }

    // MARK: - Session Lifecycle

    var classifierModelVersion: String {
        classifier.modelVersion
    }

    func configure() async throws {
        try captureSession.configure()
        captureSession.delegate = self
        // Always try CoreML first regardless of injected classifier.
        // Fall back to Mock only if the real model fails to load.
        do {
            let coreML = CoreMLStrokeClassifier()
            try await coreML.warmup()
            classifier = coreML
            isUsingMockClassifier = false
            print("[ACE CV] ✅ Real-time classifier: \(coreML.modelVersion)")
        } catch {
            print("[ACE CV] ❌ CoreML warmup failed: \(error.localizedDescription) — falling back to Mock")
            let fallback = MockStrokeClassifier()
            try? await fallback.warmup()
            classifier = fallback
            isUsingMockClassifier = true
        }
    }

    func startSession(config: CVSessionConfig) async {
        guard state == .idle || state == .paused else { return }

        // Create persistence record
        activeCVSession = persistenceManager.createSession(
            userId: config.userId,
            mode: config.mode,
            modelVersion: config.modelVersion
        )

        sessionStartTime = Date()
        strokeCount = 0
        latencySamples = []
        frameCounter = 0
        isProcessingFrame = false
        lastStrokeTime = nil
        await frameBuffer.clear()

        captureSession.start()
        captureSession.startRecordingToFile(orientation: UIDevice.current.orientation)

        // Keep screen on during recording so AVAssetWriter receives continuous frames.
        // Screen sleep interrupts AVCaptureSession frame delivery → writer fails on stop.
        UIApplication.shared.isIdleTimerDisabled = true

        state = .recording
        delegate?.didUpdateSessionState(.recording)

        // Start duration tracking
        startDurationTimer()
    }

    func stopSession() async -> SessionSummary? {
        guard state == .recording || state == .paused else { return nil }

        // Finalize video file before stopping capture
        let videoURL = await captureSession.stopRecordingToFile()

        captureSession.stop()
        durationTask?.cancel()
        durationTask = nil

        // Restore normal idle timer behaviour after recording ends
        UIApplication.shared.isIdleTimerDisabled = false

        state = .idle
        delegate?.didUpdateSessionState(.idle)

        let avgLatency = latencySamples.isEmpty ? 0 : latencySamples.reduce(0, +) / Double(latencySamples.count)

        // Finalize persistence
        if let session = activeCVSession {
            // Attach video file path (relative to Documents)
            if let videoURL {
                let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
                let relPath = videoURL.path.replacingOccurrences(of: docs.path + "/", with: "")
                session.videoFilePath = relPath
                let fileExists = FileManager.default.fileExists(atPath: videoURL.path)
                let fileSize = (try? FileManager.default.attributesOfItem(atPath: videoURL.path)[.size] as? Int) ?? 0
                print("[ACE CV] 📹 Video saved: \(relPath) exists=\(fileExists) size=\(fileSize)B")
            } else {
                print("[ACE CV] ⚠️ Video URL is nil — AVAssetWriter may have failed")
            }

            persistenceManager.endSession(session, totalStrokes: strokeCount, averageLatencyMs: avgLatency)

            // Build summary
            let strokes = persistenceManager.fetchStrokes(for: session)
            var breakdown: [StrokeType: Int] = [:]
            var totalConfidence: Float = 0

            for record in strokes {
                if let type = StrokeType(rawValue: record.strokeType) {
                    breakdown[type, default: 0] += 1
                }
                totalConfidence += record.confidence
            }

            let avgConfidence = strokes.isEmpty ? 0 : totalConfidence / Float(strokes.count)
            let duration = sessionStartTime.map { Date().timeIntervalSince($0) } ?? 0

            activeCVSession = nil

            return SessionSummary(
                sessionId: UUID(uuidString: session.id) ?? UUID(),
                duration: duration,
                totalStrokes: strokeCount,
                strokeBreakdown: breakdown,
                averageConfidence: avgConfidence,
                modelVersion: session.modelVersion
            )
        }

        activeCVSession = nil
        return nil
    }

    func pauseSession() {
        guard state == .recording else { return }
        // Finalize the current video segment before stopping capture.
        // AVAssetWriter cannot tolerate a PTS gap introduced by a mid-stream pause;
        // starting a new segment on resume avoids writer failure / corrupt output.
        Task {
            _ = await captureSession.stopRecordingToFile()
        }
        captureSession.stop()
        durationTask?.cancel()
        UIApplication.shared.isIdleTimerDisabled = false
        state = .paused
        delegate?.didUpdateSessionState(.paused)
    }

    func resumeSession() {
        guard state == .paused else { return }
        captureSession.start()
        // Start a fresh recording segment for this resume period.
        captureSession.startRecordingToFile(orientation: UIDevice.current.orientation)
        UIApplication.shared.isIdleTimerDisabled = true
        startDurationTimer()
        state = .recording
        delegate?.didUpdateSessionState(.recording)
    }

    // MARK: - Duration Timer

    private func startDurationTimer() {
        let startTime = sessionStartTime ?? Date()
        durationTask = Task {
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 500_000_000)  // 0.5s
                if !Task.isCancelled {
                    sessionDuration = Date().timeIntervalSince(startTime)
                }
            }
        }
    }

    // MARK: - Frame Processing

    nonisolated func processFrame(_ sampleBuffer: CMSampleBuffer) {
        // Step 1: Extract raw skeleton (runs on capture callback thread)
        let rawKeypoints = skeletonExtractor.extract(from: sampleBuffer)

        Task { @MainActor in
            // Frame stride: only process every Nth frame (30fps → ~6fps)
            frameCounter += 1
            guard frameCounter % frameStride == 0 else {
                // Still update skeleton overlay on every extracted frame for smooth visuals
                if let raw = rawKeypoints {
                    let normalized = normalizer.normalize(raw)
                    currentKeypoints = normalized
                    delegate?.didDetectSkeleton(normalized)
                } else {
                    currentKeypoints = nil
                }
                return
            }

            // Backpressure: skip if previous frame is still being classified
            guard !isProcessingFrame else { return }

            guard let raw = rawKeypoints else {
                currentKeypoints = nil
                return
            }

            let frameStart = Date()

            // Step 2: Prepare two representations of the keypoints:
            //   • normalizedForDisplay — hip-center normalized, for skeleton overlay
            //   • rawForModel — raw Vision coords with Y flip, matching training data format
            let normalizedForDisplay = normalizer.normalize(raw)
            currentKeypoints = normalizedForDisplay
            delegate?.didDetectSkeleton(normalizedForDisplay)

            // Training extraction used orientation:.up on portrait videos (landscape pixel buffers),
            // producing coordinates where x and y are in the raw sensor space.
            // Real-time camera uses orientation:.right which produces portrait-corrected coords.
            // To match training: swap x↔y and apply Y flip (same as offline landscape handling).
            let rawForModel = raw.map { kp in
                NormalizedKeypoint(joint: kp.joint, x: 1.0 - kp.y, y: kp.x, confidence: kp.confidence)
            }

            // Step 3: Buffer model-input keypoints
            await frameBuffer.append(rawForModel)

            // Step 4: Classify when window is full — consumeWindow() clears the buffer
            // so next classification requires accumulating a fresh 20-frame window
            guard let window = await frameBuffer.consumeWindow() else { return }
            guard state == .recording else { return }

            isProcessingFrame = true
            defer { isProcessingFrame = false }

            do {
                let result = try await classifier.classify(keypoints: window)

                let latency = Date().timeIntervalSince(frameStart) * 1000
                latencySamples.append(latency)
                averageLatencyMs = latencySamples.suffix(30).reduce(0, +) / Double(min(latencySamples.count, 30))

#if DEBUG
                if strokeCount < 5 {
                    print("[ACE CV] Live window: \(result.strokeType.rawValue) conf=\(String(format: "%.2f", result.confidence))")
                }
#endif

                // Only surface high-confidence strokes (exclude invalid)
                guard result.confidence > 0.5, result.strokeType != .invalid else { return }

                // Stroke cooldown: prevent rapid-fire detections
                if let last = lastStrokeTime, Date().timeIntervalSince(last) < strokeCooldown {
                    return
                }

                let event = StrokeEvent(
                    strokeType: result.strokeType,
                    confidence: result.confidence,
                    timestamp: Date(),
                    skeletonData: normalizedForDisplay
                )

                lastStrokeTime = Date()
                latestStroke = event
                strokeCount += 1
                delegate?.didClassifyStroke(event)

                // Step 5: Persist
                if let session = activeCVSession {
                    persistenceManager.addStroke(to: session, event: event)
                }

            } catch {
                delegate?.didEncounterError(.classificationFailed(error.localizedDescription))
            }
        }
    }
}

// MARK: - CVCaptureSessionDelegate

extension CVPipelineCoordinator: CVCaptureSessionDelegate {
    nonisolated func captureSession(_ session: CVCaptureSession, didOutput sampleBuffer: CMSampleBuffer) {
        processFrame(sampleBuffer)
    }
}
