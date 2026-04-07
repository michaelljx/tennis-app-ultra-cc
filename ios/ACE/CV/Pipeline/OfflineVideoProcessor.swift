import Foundation
import AVFoundation
import CoreML
import ImageIO

// ============================================================
// OfflineVideoProcessor — ACE Tennis App (iOS)
// Processes a recorded video file through the full CV pipeline:
// AVAsset → frames → skeleton → normalize → buffer → classify → persist
// Used by UploadVideoView to analyse uploaded video files.
// ============================================================

@MainActor
final class OfflineVideoProcessor {

    private let skeletonExtractor = SkeletonExtractor()
    private let normalizer = KeypointNormalizer()
    private let frameBuffer = FrameBuffer()
    private let persistenceManager = CVPersistenceManager.shared

    /// Target sampling rate (frames per second to analyse)
    private let targetFPS: Double = 6.0

    // MARK: - Public API

    /// Process a video file and return a SessionSummary.
    /// - Parameters:
    ///   - url: Local file URL of the video
    ///   - mode: Session mode string (e.g. "Training")
    ///   - userId: User identifier
    ///   - onProgress: Called with 0.0–1.0 as processing advances
    func processVideo(
        url: URL,
        mode: String,
        userId: String = "local",
        onProgress: @escaping @MainActor (Float) -> Void
    ) async throws -> SessionSummary {

        let asset = AVURLAsset(url: url)

        // Load duration and video track
        let duration = try await asset.load(.duration)
        let totalSeconds = CMTimeGetSeconds(duration)
        guard totalSeconds > 0 else {
            throw OfflineProcessingError.invalidVideo("Zero duration video")
        }

        guard let track = try await asset.loadTracks(withMediaType: .video).first else {
            throw OfflineProcessingError.invalidVideo("No video track found")
        }

        // Set up AVAssetReader
        guard let reader = try? AVAssetReader(asset: asset) else {
            throw OfflineProcessingError.readerFailed
        }

        let outputSettings: [String: Any] = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA
        ]
        let trackOutput = AVAssetReaderTrackOutput(track: track, outputSettings: outputSettings)

        guard reader.canAdd(trackOutput) else {
            throw OfflineProcessingError.readerFailed
        }
        reader.add(trackOutput)

        // Determine if video is landscape or portrait from track transform.
        // Training extraction script always used orientation: .up regardless of video orientation.
        // Training videos were portrait-shot, so raw pixels had person sideways + .up = sideways coords.
        // We must replicate this: always pass .up to Vision, but for landscape videos we need to
        // swap x↔y in the keypoints to match the portrait-trained coordinate space.
        let preferredTransform = try await track.load(.preferredTransform)
        // Heuristic: iPhone portrait videos have transform (a=0, b=±1, c=∓1, d=0) — sensor
        // delivers landscape pixels, transform rotates for display. Landscape videos have a≠0
        // (identity a=1 or 180° a=-1). This binary split matches all iPhone recording modes.
        // Assumption verified against training data: all training videos were portrait-shot.
        let isLandscape = (preferredTransform.a != 0)
        print("[ACE CV] Video transform: a=\(preferredTransform.a) b=\(preferredTransform.b) c=\(preferredTransform.c) d=\(preferredTransform.d) → isLandscape=\(isLandscape)")

        // Load CoreML classifier (no Mock fallback — fail early if model missing)
        let classifier = CoreMLStrokeClassifier()
        do {
            try await classifier.warmup()
            print("[ACE CV] ✅ CoreML model loaded: \(classifier.modelVersion)")
        } catch {
            print("[ACE CV] ❌ CoreML warmup failed: \(error.localizedDescription)")
            throw error
        }

        // Create persistence session
        let session = persistenceManager.createSession(
            userId: userId,
            mode: mode,
            modelVersion: classifier.modelVersion
        )

        await frameBuffer.clear()
        reader.startReading()

        var frameIndex = 0
        var strokeCount = 0
        var latencySamples: [Double] = []
        var processedTime: Double = 0
        let frameInterval = 1.0 / targetFPS
        var nextSampleTime: Double = 0

        // Diagnostic counters
        var sampledFrames = 0
        var skeletonHits = 0
        var skeletonMisses = 0
        var windowCount = 0
        var classificationErrors = 0
        var highConfCount = 0
        var dedupSkipped = 0

        // Stroke deduplication: track last stroke PTS to prevent overlapping windows
        // from counting the same stroke multiple times
        var lastStrokePTS: Double = -.greatestFiniteMagnitude
        let strokeDeduplicationInterval: Double = 2.5  // seconds — prevents overlapping windows counting same stroke

        // Process frames
        while reader.status == .reading {
            guard let sampleBuffer = trackOutput.copyNextSampleBuffer() else { break }

            let pts = CMTimeGetSeconds(CMSampleBufferGetPresentationTimeStamp(sampleBuffer))

            // Sample at targetFPS by skipping frames between intervals
            guard pts >= nextSampleTime else { continue }
            nextSampleTime = pts + frameInterval

            let frameStart = Date()
            processedTime = pts
            sampledFrames += 1

            // Always use .up to match training extraction script exactly.
            // Training script used .up for all videos regardless of actual orientation.
            let rawKeypoints = skeletonExtractor.extract(from: sampleBuffer, orientation: .up)

            guard let raw = rawKeypoints else {
                skeletonMisses += 1
                frameIndex += 1
                onProgress(Float(pts / totalSeconds))
                continue
            }

            skeletonHits += 1

            // Convert raw keypoints to model input format.
            // Training data: portrait videos → raw landscape pixels → .up → Vision sees sideways person.
            // Keypoints are in raw pixel space with Y flipped to top-left origin.
            // For landscape videos, the person is upright in pixels (not sideways like training),
            // so we swap x↔y to simulate the portrait coordinate space the model learned from.
            let rawForModel: [NormalizedKeypoint]
            if isLandscape {
                rawForModel = raw.map { kp in
                    NormalizedKeypoint(joint: kp.joint, x: 1.0 - kp.y, y: kp.x, confidence: kp.confidence)
                }
            } else {
                rawForModel = raw.map { kp in
                    NormalizedKeypoint(joint: kp.joint, x: kp.x, y: 1.0 - kp.y, confidence: kp.confidence)
                }
            }

            // Buffer
            await frameBuffer.append(rawForModel)

            // Classify with sliding window (stride=5) for overlapping coverage
            if let window = await frameBuffer.slideWindow(stride: 5) {
                windowCount += 1
                do {
                    let result = try await classifier.classify(keypoints: window)
                    let latency = Date().timeIntervalSince(frameStart) * 1000
                    latencySamples.append(latency)

                    if windowCount <= 5 {
                        print("[ACE CV] Window \(windowCount): \(result.strokeType.rawValue) conf=\(String(format: "%.3f", result.confidence))")
                    }

                    if result.confidence > 0.5, result.strokeType != .invalid {
                        highConfCount += 1
                        // Deduplicate: skip if too close to last detected stroke
                        guard pts - lastStrokePTS >= strokeDeduplicationInterval else {
                            dedupSkipped += 1
                            continue
                        }
                        lastStrokePTS = pts

                        let event = StrokeEvent(
                            strokeType: result.strokeType,
                            confidence: result.confidence,
                            timestamp: Date().addingTimeInterval(-totalSeconds + pts),
                            skeletonData: normalizer.normalize(raw)
                        )
                        persistenceManager.addStroke(to: session, event: event)
                        strokeCount += 1
                    }
                } catch {
                    classificationErrors += 1
                    if classificationErrors <= 3 {
                        print("[ACE CV] Classification error: \(error.localizedDescription)")
                    }
                }
            }

            frameIndex += 1
            onProgress(Float(pts / totalSeconds))
        }

        print("[ACE CV] === Pipeline Summary ===")
        print("[ACE CV] Sampled frames: \(sampledFrames)")
        print("[ACE CV] Skeleton hits: \(skeletonHits), misses: \(skeletonMisses)")
        print("[ACE CV] Windows classified: \(windowCount)")
        print("[ACE CV] Classification errors: \(classificationErrors)")
        print("[ACE CV] High confidence strokes: \(highConfCount)")
        print("[ACE CV] Dedup skipped: \(dedupSkipped)")
        print("[ACE CV] Final stroke count: \(strokeCount)")
        print("[ACE CV] =========================")

        if reader.status == .failed {
            throw OfflineProcessingError.readerFailed
        }

        // Finalise session
        let avgLatency = latencySamples.isEmpty ? nil : latencySamples.reduce(0, +) / Double(latencySamples.count)
        persistenceManager.endSession(session, totalStrokes: strokeCount, averageLatencyMs: avgLatency, videoDuration: processedTime > 0 ? processedTime : totalSeconds)

        // Build summary
        let strokes = persistenceManager.fetchStrokes(for: session)
        var breakdown: [StrokeType: Int] = [:]
        var totalConf: Float = 0
        for record in strokes {
            if let type = StrokeType(rawValue: record.strokeType) {
                breakdown[type, default: 0] += 1
            }
            totalConf += record.confidence
        }
        let avgConf = strokes.isEmpty ? 0 : totalConf / Float(strokes.count)

        return SessionSummary(
            sessionId: UUID(uuidString: session.id) ?? UUID(),
            duration: processedTime,
            totalStrokes: strokeCount,
            strokeBreakdown: breakdown,
            averageConfidence: avgConf,
            modelVersion: classifier.modelVersion
        )
    }

}

// MARK: - Error

enum OfflineProcessingError: Error, LocalizedError {
    case invalidVideo(String)
    case readerFailed

    var errorDescription: String? {
        switch self {
        case .invalidVideo(let reason): return "Invalid video: \(reason)"
        case .readerFailed: return "Failed to read video file"
        }
    }
}
