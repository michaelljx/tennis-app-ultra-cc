import Foundation

// ============================================================
// KeypointNormalizer — ACE Tennis App (iOS)
// Hip-center + bone-length normalization for skeleton data
// ============================================================

final class KeypointNormalizer {

    private let lowConfidenceThreshold: Float = 0.1

    /// Normalize raw keypoints:
    /// 1. Flip Y axis (Vision: bottom-left → top-left origin)
    /// 2. Translate so hip center is at (0, 0)
    /// 3. Scale by inverse of shoulder-hip distance (bone-length normalization)
    /// Low-confidence joints (< threshold) are zeroed out
    func normalize(_ rawKeypoints: [RawKeypoint]) -> [NormalizedKeypoint] {
        // Step 1: Flip Y axis first
        var flipped = rawKeypoints.map { kp in
            RawKeypoint(joint: kp.joint, x: kp.x, y: 1.0 - kp.y, confidence: kp.confidence)
        }

        // Step 2: Compute hip center
        let leftHip = flipped.first(where: { $0.joint == "left_hip" })
        let rightHip = flipped.first(where: { $0.joint == "right_hip" })

        var hipCenterX: Float = 0.5
        var hipCenterY: Float = 0.5

        if let lh = leftHip, let rh = rightHip,
           lh.confidence >= lowConfidenceThreshold,
           rh.confidence >= lowConfidenceThreshold {
            hipCenterX = (lh.x + rh.x) / 2.0
            hipCenterY = (lh.y + rh.y) / 2.0
        }

        // Step 3: Compute reference bone length (shoulder-to-hip distance)
        let leftShoulder = flipped.first(where: { $0.joint == "left_shoulder" })
        let rightShoulder = flipped.first(where: { $0.joint == "right_shoulder" })

        var referenceLength: Float = 1.0

        if let ls = leftShoulder, let lh = leftHip,
           ls.confidence >= lowConfidenceThreshold,
           lh.confidence >= lowConfidenceThreshold {
            let dx = ls.x - lh.x
            let dy = ls.y - lh.y
            let dist = sqrt(dx * dx + dy * dy)
            if dist > 0.001 {
                referenceLength = dist
            }
        } else if let rs = rightShoulder, let rh = rightHip,
                  rs.confidence >= lowConfidenceThreshold,
                  rh.confidence >= lowConfidenceThreshold {
            let dx = rs.x - rh.x
            let dy = rs.y - rh.y
            let dist = sqrt(dx * dx + dy * dy)
            if dist > 0.001 {
                referenceLength = dist
            }
        }

        // Step 4: Normalize each keypoint
        return flipped.map { kp in
            guard kp.confidence >= lowConfidenceThreshold else {
                return NormalizedKeypoint(joint: kp.joint, x: 0.0, y: 0.0, confidence: kp.confidence)
            }

            let normX = (kp.x - hipCenterX) / referenceLength
            let normY = (kp.y - hipCenterY) / referenceLength

            return NormalizedKeypoint(joint: kp.joint, x: normX, y: normY, confidence: kp.confidence)
        }
    }
}
