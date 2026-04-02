import Foundation
import AVFoundation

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
        do {
            try await classifier.warmup()
            isUsingMockClassifier = (classifier is MockStrokeClassifier)
        } catch {
            print("[ACE CV] Classifier warmup failed, falling back to MockStrokeClassifier: \(error.localizedDescription)")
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
        await frameBuffer.clear()

        captureSession.start()

        state = .recording
        delegate?.didUpdateSessionState(.recording)

        // Start duration tracking
        startDurationTimer()
    }

    func stopSession() async -> SessionSummary? {
        guard state == .recording || state == .paused else { return nil }

        captureSession.stop()
        durationTask?.cancel()
        durationTask = nil

        state = .idle
        delegate?.didUpdateSessionState(.idle)

        let avgLatency = latencySamples.isEmpty ? 0 : latencySamples.reduce(0, +) / Double(latencySamples.count)

        // Finalize persistence
        if let session = activeCVSession {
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
        captureSession.stop()
        durationTask?.cancel()
        state = .paused
        delegate?.didUpdateSessionState(.paused)
    }

    func resumeSession() {
        guard state == .paused else { return }
        captureSession.start()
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
        let frameStart = Date()

        // Step 1: Extract raw skeleton on vision queue
        let rawKeypoints = skeletonExtractor.extract(from: sampleBuffer)

        Task { @MainActor in
            guard let raw = rawKeypoints else {
                // No person detected — still update UI (clear overlay)
                currentKeypoints = nil
                return
            }

            // Step 2: Normalize
            let normalized = normalizer.normalize(raw)
            currentKeypoints = normalized
            delegate?.didDetectSkeleton(normalized)

            // Step 3: Buffer
            await frameBuffer.append(normalized)

            // Step 4: Classify when window is full
            guard let window = await frameBuffer.getWindow() else { return }
            guard state == .recording else { return }

            do {
                let result = try await classifier.classify(keypoints: window)

                let latency = Date().timeIntervalSince(frameStart) * 1000
                latencySamples.append(latency)
                averageLatencyMs = latencySamples.suffix(30).reduce(0, +) / Double(min(latencySamples.count, 30))

                // Only surface high-confidence strokes (exclude invalid)
                guard result.confidence > 0.5, result.strokeType != .invalid else { return }

                let event = StrokeEvent(
                    strokeType: result.strokeType,
                    confidence: result.confidence,
                    timestamp: Date(),
                    skeletonData: normalized
                )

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
