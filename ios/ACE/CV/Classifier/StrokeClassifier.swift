import Foundation

// ============================================================
// StrokeClassifier Protocol — ACE Tennis App (iOS)
// Protocol-driven design enables Mock/BiLSTM/CTR-GCN swap
// ============================================================

protocol StrokeClassifier: Sendable {
    var modelVersion: String { get }

    /// Classify a temporal window of skeleton frames.
    /// - Parameter keypoints: Array of frames, each frame is 17 COCO keypoints.
    ///   Expected shape: [45 frames][17 keypoints]
    func classify(keypoints: [[NormalizedKeypoint]]) async throws -> ClassificationResult

    /// Warm up the model (load weights, run dummy inference).
    func warmup() async throws
}
