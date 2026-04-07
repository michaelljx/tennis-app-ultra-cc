import Foundation

// ============================================================
// MockStrokeClassifier — ACE Tennis App (iOS)
// Random classification placeholder until real model is ready
// ============================================================

final class MockStrokeClassifier: StrokeClassifier, @unchecked Sendable {
    let modelVersion = "mock-v0.0.1"

    private let validStrokes: [StrokeType] = [.forehand, .backhand, .serve, .volley]

    func classify(keypoints: [[NormalizedKeypoint]]) async throws -> ClassificationResult {
        // Simulate inference latency (30-80ms)
        let delayMs = Int.random(in: 30...80)
        try await Task.sleep(nanoseconds: UInt64(delayMs) * 1_000_000)

        // ~60% of windows are "no stroke" (invalid/low-confidence),
        // matching real-world where most frames aren't a stroke moment
        let isStroke = Int.random(in: 0...9) >= 6  // 40% chance of stroke

        let strokeType: StrokeType = isStroke ? (validStrokes.randomElement() ?? .forehand) : .invalid
        let confidence: Float = isStroke ? Float.random(in: 0.55...0.92) : Float.random(in: 0.10...0.45)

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
