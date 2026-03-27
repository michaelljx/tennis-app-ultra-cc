import Foundation

// ============================================================
// MockStrokeClassifier — ACE Tennis App (iOS)
// Random classification placeholder until real model is ready
// ============================================================

final class MockStrokeClassifier: StrokeClassifier, @unchecked Sendable {
    let modelVersion = "mock-v0.0.1"

    private let validStrokes: [StrokeType] = [.forehand, .backhand, .serve, .volley]

    func classify(keypoints: [[NormalizedKeypoint]]) async throws -> ClassificationResult {
        // Simulate inference latency (50-150ms)
        let delayMs = Int.random(in: 50...150)
        try await Task.sleep(nanoseconds: UInt64(delayMs) * 1_000_000)

        let strokeType = validStrokes.randomElement() ?? .forehand
        let confidence = Float.random(in: 0.60...0.95)

        var probs: [StrokeType: Float] = [:]
        var remaining: Float = 1.0 - confidence
        for type in StrokeType.allCases where type != strokeType && type != .invalid {
            let p = Float.random(in: 0...remaining)
            probs[type] = p
            remaining -= p
        }
        probs[.invalid] = max(0, remaining)
        probs[strokeType] = confidence

        return ClassificationResult(
            strokeType: strokeType,
            confidence: confidence,
            allProbabilities: probs
        )
    }

    func warmup() async throws {
        // No-op for mock
    }
}
