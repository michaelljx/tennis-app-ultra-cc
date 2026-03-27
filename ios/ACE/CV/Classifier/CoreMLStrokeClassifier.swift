import Foundation
import CoreML

// ============================================================
// CoreMLStrokeClassifier — ACE Tennis App (iOS)
// Real CoreML inference wrapper (stub until .mlpackage available)
// ============================================================

final class CoreMLStrokeClassifier: StrokeClassifier, @unchecked Sendable {
    let modelVersion: String
    private var model: MLModel?

    init(modelName: String = "ctrgcn_stroke", modelVersion: String = "1.0.0") {
        self.modelVersion = modelVersion
    }

    func classify(keypoints: [[NormalizedKeypoint]]) async throws -> ClassificationResult {
        guard let model = model else {
            throw CVPipelineError.classificationFailed("Model not loaded")
        }

        // Convert keypoints to MLMultiArray [1, 3, 45, 17]
        // Shape: [batch=1, channels=3 (x,y,conf), frames=45, joints=17]
        guard let inputArray = try? MLMultiArray(shape: [1, 3, 45, 17], dataType: .float32) else {
            throw CVPipelineError.classificationFailed("Failed to create input array")
        }

        for (frameIdx, frame) in keypoints.enumerated() {
            guard frameIdx < 45 else { break }
            for (jointIdx, kp) in frame.enumerated() {
                guard jointIdx < 17 else { break }
                inputArray[[0, 0, frameIdx, jointIdx] as [NSNumber]] = NSNumber(value: kp.x)
                inputArray[[0, 1, frameIdx, jointIdx] as [NSNumber]] = NSNumber(value: kp.y)
                inputArray[[0, 2, frameIdx, jointIdx] as [NSNumber]] = NSNumber(value: kp.confidence)
            }
        }

        // Run inference (placeholder - actual model input/output names TBD)
        // let prediction = try model.prediction(from: inputFeatures)
        // Parse output MLMultiArray [1, 5] -> probabilities

        throw CVPipelineError.classificationFailed("CoreML model not implemented")
    }

    func warmup() async throws {
        // Load model from CV/Models/ directory
        guard let modelURL = Bundle.main.url(forResource: "ctrgcn_stroke", withExtension: "mlmodelc") else {
            throw CVPipelineError.classificationFailed("Model file not found")
        }

        let config = MLModelConfiguration()
        config.computeUnits = .all  // Use ANE if available

        self.model = try MLModel(contentsOf: modelURL, configuration: config)
    }
}
