import Foundation
import AVFoundation
import CoreML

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

        // Load classifier
        let classifier: any StrokeClassifier
        do {
            let coreML = CoreMLStrokeClassifier()
            try await coreML.warmup()
            classifier = coreML
        } catch {
            let mock = MockStrokeClassifier()
            try? await mock.warmup()
            classifier = mock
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

        // Process frames
        while reader.status == .reading {
            guard let sampleBuffer = trackOutput.copyNextSampleBuffer() else { break }

            let pts = CMTimeGetSeconds(CMSampleBufferGetPresentationTimeStamp(sampleBuffer))

            // Sample at targetFPS by skipping frames between intervals
            guard pts >= nextSampleTime else { continue }
            nextSampleTime = pts + frameInterval

            let frameStart = Date()
            processedTime = pts

            // Skeleton extraction (sync — Vision runs on calling thread)
            let rawKeypoints = skeletonExtractor.extract(from: sampleBuffer)

            guard let raw = rawKeypoints else {
                frameIndex += 1
                onProgress(Float(pts / totalSeconds))
                continue
            }

            // Normalize
            let normalized = normalizer.normalize(raw)

            // Buffer
            await frameBuffer.append(normalized)

            // Classify when window full
            if let window = await frameBuffer.getWindow() {
                do {
                    let result = try await classifier.classify(keypoints: window)
                    let latency = Date().timeIntervalSince(frameStart) * 1000
                    latencySamples.append(latency)

                    if result.confidence > 0.5, result.strokeType != .invalid {
                        let event = StrokeEvent(
                            strokeType: result.strokeType,
                            confidence: result.confidence,
                            timestamp: Date().addingTimeInterval(-totalSeconds + pts),
                            skeletonData: normalized
                        )
                        persistenceManager.addStroke(to: session, event: event)
                        strokeCount += 1
                    }
                } catch {
                    // Ignore individual frame classification errors
                }
            }

            frameIndex += 1
            onProgress(Float(pts / totalSeconds))
        }

        if reader.status == .failed {
            throw OfflineProcessingError.readerFailed
        }

        // Finalise session
        let avgLatency = latencySamples.isEmpty ? nil : latencySamples.reduce(0, +) / Double(latencySamples.count)
        persistenceManager.endSession(session, totalStrokes: strokeCount, averageLatencyMs: avgLatency)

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
