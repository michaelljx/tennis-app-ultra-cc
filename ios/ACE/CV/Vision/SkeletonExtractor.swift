import Foundation
import Vision
import AVFoundation

// ============================================================
// SkeletonExtractor — ACE Tennis App (iOS)
// Wraps VNDetectHumanBodyPoseRequest for ANE-accelerated
// 17-keypoint COCO skeleton extraction from camera frames
// ============================================================

// MARK: - COCO Joint Name Map

extension VNHumanBodyPoseObservation.JointName {
    /// Maps Vision joint name to COCO string identifier
    var cocoName: String {
        switch self {
        case .nose: return "nose"
        case .leftEye: return "left_eye"
        case .rightEye: return "right_eye"
        case .leftEar: return "left_ear"
        case .rightEar: return "right_ear"
        case .leftShoulder: return "left_shoulder"
        case .rightShoulder: return "right_shoulder"
        case .leftElbow: return "left_elbow"
        case .rightElbow: return "right_elbow"
        case .leftWrist: return "left_wrist"
        case .rightWrist: return "right_wrist"
        case .leftHip: return "left_hip"
        case .rightHip: return "right_hip"
        case .leftKnee: return "left_knee"
        case .rightKnee: return "right_knee"
        case .leftAnkle: return "left_ankle"
        case .rightAnkle: return "right_ankle"
        case .neck: return "neck"
        case .root: return "root"
        default: return rawValue.rawValue
        }
    }
}

// MARK: - Raw Keypoint (pre-normalization)

struct RawKeypoint {
    let joint: String
    let x: Float   // normalized image coords [0, 1]
    let y: Float   // normalized image coords [0, 1], Vision uses bottom-left origin
    let confidence: Float
}

// MARK: - SkeletonExtractor

final class SkeletonExtractor {

    // The 17 COCO joints extracted from Apple Vision
    static let targetJoints: [VNHumanBodyPoseObservation.JointName] = [
        .nose,
        .leftEye, .rightEye,
        .leftEar, .rightEar,
        .leftShoulder, .rightShoulder,
        .leftElbow, .rightElbow,
        .leftWrist, .rightWrist,
        .leftHip, .rightHip,
        .leftKnee, .rightKnee,
        .leftAnkle, .rightAnkle
    ]

    private let poseRequest: VNDetectHumanBodyPoseRequest

    init() {
        self.poseRequest = VNDetectHumanBodyPoseRequest()
    }

    /// Extract raw keypoints from a camera sample buffer.
    /// Returns nil if no person is detected in the frame.
    /// Must NOT be called on the main thread.
    /// - Parameter orientation: Image orientation hint for Vision. Default `.right` suits
    ///   live camera (landscape sensor). For uploaded videos, derive from track transform.
    func extract(from sampleBuffer: CMSampleBuffer, orientation: CGImagePropertyOrientation = .right) -> [RawKeypoint]? {
        guard let imageBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else {
            return nil
        }

        let handler = VNImageRequestHandler(
            cvPixelBuffer: imageBuffer,
            orientation: orientation,
            options: [:]
        )

        do {
            try handler.perform([poseRequest])
        } catch {
            return nil
        }

        guard let observation = poseRequest.results?.first else {
            return nil
        }

        var keypoints: [RawKeypoint] = []
        for jointName in Self.targetJoints {
            if let recognizedPoint = try? observation.recognizedPoint(jointName) {
                keypoints.append(RawKeypoint(
                    joint: jointName.cocoName,
                    x: Float(recognizedPoint.location.x),
                    y: Float(recognizedPoint.location.y),
                    confidence: Float(recognizedPoint.confidence)
                ))
            } else {
                keypoints.append(RawKeypoint(
                    joint: jointName.cocoName,
                    x: 0.0,
                    y: 0.0,
                    confidence: 0.0
                ))
            }
        }

        return keypoints.isEmpty ? nil : keypoints
    }
}
