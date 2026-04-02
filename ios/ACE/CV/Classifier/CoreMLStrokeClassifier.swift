import Foundation
import CoreML

// ============================================================
// CoreMLStrokeClassifier — ACE Tennis App (iOS)
// BiLSTM baseline CoreML inference (bilstm_stroke_int8.mlpackage)
// Input:  (1, 20, 51)  — 20 frames × 17 joints × 3 channels (x, y, conf)
// Output: (1, 5)       — softmax probabilities [FH, BH, Srv, Vol, Inv]
//
// Phase 7b: will be replaced by CTR-GCN (input: 1×3×45×17)
// ============================================================

final class CoreMLStrokeClassifier: StrokeClassifier, @unchecked Sendable {

    let modelVersion: String

    // MARK: - Constants

    /// Frames in the temporal window (must match FrameBuffer.capacity)
    static let windowSize = 20
    /// Joints per frame (COCO 17)
    static let jointCount = 17
    /// Channels per joint (x, y, confidence)
    static let channelCount = 3
    /// Flattened input size per frame: 17 × 3 = 51
    static let inputSize = jointCount * channelCount

    // MARK: - Private

    private var model: MLModel?
    private let strokeTypes: [StrokeType] = [.forehand, .backhand, .serve, .volley, .invalid]

    // MARK: - Init

    init(modelVersion: String = "bilstm-v1") {
        self.modelVersion = modelVersion
    }

    // MARK: - StrokeClassifier

    func classify(keypoints: [[NormalizedKeypoint]]) async throws -> ClassificationResult {
        guard let model else {
            throw CVPipelineError.classificationFailed("Model not loaded — call warmup() first")
        }

        let W = Self.windowSize
        let inputSize = Self.inputSize

        // Build flat input: (1, W, 51)
        // CoreML sees this as a Float32 MLMultiArray of shape [1, W, 51]
        guard let inputArray = try? MLMultiArray(shape: [1, W, inputSize] as [NSNumber], dataType: .float32) else {
            throw CVPipelineError.classificationFailed("Failed to allocate MLMultiArray")
        }

        // Pad or truncate to exactly W frames
        let frameCount = min(keypoints.count, W)
        for frameIdx in 0..<W {
            let srcIdx = frameIdx < frameCount ? frameIdx : frameCount - 1  // edge-pad
            let frame = keypoints[srcIdx]
            for jointIdx in 0..<Self.jointCount {
                let kp = jointIdx < frame.count ? frame[jointIdx] : NormalizedKeypoint(joint: "", x: 0, y: 0, confidence: 0)
                let base = frameIdx * inputSize + jointIdx * Self.channelCount
                inputArray[base]     = NSNumber(value: kp.x)
                inputArray[base + 1] = NSNumber(value: kp.y)
                inputArray[base + 2] = NSNumber(value: kp.confidence)
            }
        }

        // Run inference
        let inputFeatures = try MLDictionaryFeatureProvider(dictionary: ["input": inputArray])
        let output = try await model.prediction(from: inputFeatures)

        // Parse output: MLMultiArray [1, 5]
        guard let outputArray = output.featureValue(for: "output")?.multiArrayValue else {
            throw CVPipelineError.classificationFailed("Missing output feature")
        }

        let logits = (0..<5).map { Float(truncating: outputArray[$0]) }
        let probs = softmax(logits)

        guard let maxIdx = probs.indices.max(by: { probs[$0] < probs[$1] }) else {
            throw CVPipelineError.classificationFailed("Empty output")
        }

        var allProbs: [StrokeType: Float] = [:]
        for (i, st) in strokeTypes.enumerated() {
            allProbs[st] = probs[i]
        }

        return ClassificationResult(
            strokeType: strokeTypes[maxIdx],
            confidence: probs[maxIdx],
            allProbabilities: allProbs
        )
    }

    func warmup() async throws {
        guard let modelURL = Bundle.main.url(forResource: "bilstm_stroke_int8", withExtension: "mlpackage") else {
            throw CVPipelineError.classificationFailed("bilstm_stroke_int8.mlpackage not found in app bundle")
        }

        let config = MLModelConfiguration()
        config.computeUnits = .all  // prefer ANE

        let loaded = try await MLModel.load(contentsOf: modelURL, configuration: config)

        // Dummy inference to warm up ANE
        if let dummy = try? MLMultiArray(shape: [1, Self.windowSize, Self.inputSize] as [NSNumber], dataType: .float32),
           let dummyFeatures = try? MLDictionaryFeatureProvider(dictionary: ["input": dummy]) {
            _ = try? await loaded.prediction(from: dummyFeatures)
        }

        self.model = loaded
    }

    // MARK: - Helpers

    private func softmax(_ logits: [Float]) -> [Float] {
        let maxLogit = logits.max() ?? 0
        let exps = logits.map { exp($0 - maxLogit) }
        let sum = exps.reduce(0, +)
        return sum > 0 ? exps.map { $0 / sum } : exps
    }
}
