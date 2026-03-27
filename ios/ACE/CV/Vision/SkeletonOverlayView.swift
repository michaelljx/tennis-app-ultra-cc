import SwiftUI

// ============================================================
// SkeletonOverlayView — ACE Tennis App (iOS)
// Real-time rendering of 17 COCO keypoints + bone connections
// ============================================================

struct SkeletonOverlayView: View {
    let keypoints: [NormalizedKeypoint]
    let viewSize: CGSize

    // 17 COCO bone connections (pairs of joint names)
    private static let boneConnections: [(String, String)] = [
        ("nose", "left_eye"), ("nose", "right_eye"),
        ("left_eye", "left_ear"), ("right_eye", "right_ear"),
        ("left_shoulder", "right_shoulder"),
        ("left_shoulder", "left_elbow"), ("left_elbow", "left_wrist"),
        ("right_shoulder", "right_elbow"), ("right_elbow", "right_wrist"),
        ("left_shoulder", "left_hip"), ("right_shoulder", "right_hip"),
        ("left_hip", "right_hip"),
        ("left_hip", "left_knee"), ("left_knee", "left_ankle"),
        ("right_hip", "right_knee"), ("right_knee", "right_ankle")
    ]

    var body: some View {
        Canvas { context, size in
            // Convert normalized keypoints to view coordinates
            let viewKeypoints = denormalizeKeypoints(keypoints, viewSize: size)

            // Draw bone connections
            for (joint1, joint2) in Self.boneConnections {
                guard let kp1 = viewKeypoints[joint1],
                      let kp2 = viewKeypoints[joint2],
                      kp1.confidence > 0.1,
                      kp2.confidence > 0.1 else {
                    continue
                }

                var path = Path()
                path.move(to: CGPoint(x: kp1.x, y: kp1.y))
                path.addLine(to: CGPoint(x: kp2.x, y: kp2.y))

                context.stroke(
                    path,
                    with: .color(.acePremium.opacity(0.6)),
                    lineWidth: 2
                )
            }

            // Draw joint circles
            for (_, kp) in viewKeypoints {
                let center = CGPoint(x: kp.x, y: kp.y)
                let radius: CGFloat = 4

                if kp.confidence > 0.3 {
                    // High confidence: filled circle
                    context.fill(
                        Circle().path(in: CGRect(
                            x: center.x - radius,
                            y: center.y - radius,
                            width: radius * 2,
                            height: radius * 2
                        )),
                        with: .color(.acePremium.opacity(0.8))
                    )
                } else if kp.confidence > 0.1 {
                    // Low confidence: hollow circle
                    context.stroke(
                        Circle().path(in: CGRect(
                            x: center.x - radius,
                            y: center.y - radius,
                            width: radius * 2,
                            height: radius * 2
                        )),
                        with: .color(.acePremium.opacity(0.4)),
                        lineWidth: 1.5
                    )
                }
            }
        }
        .allowsHitTesting(false)
    }

    // MARK: - Denormalization

    /// Convert normalized keypoints back to view coordinates
    private func denormalizeKeypoints(_ keypoints: [NormalizedKeypoint], viewSize: CGSize) -> [String: (x: CGFloat, y: CGFloat, confidence: Float)] {
        var result: [String: (x: CGFloat, y: CGFloat, confidence: Float)] = [:]

        // Find bounding box of normalized keypoints
        let validKeypoints = keypoints.filter { $0.confidence > 0.1 }
        guard !validKeypoints.isEmpty else { return result }

        let minX = validKeypoints.map { $0.x }.min() ?? 0
        let maxX = validKeypoints.map { $0.x }.max() ?? 1
        let minY = validKeypoints.map { $0.y }.min() ?? 0
        let maxY = validKeypoints.map { $0.y }.max() ?? 1

        let rangeX = maxX - minX
        let rangeY = maxY - minY
        let scale = min(viewSize.width / CGFloat(rangeX), viewSize.height / CGFloat(rangeY)) * 0.8

        let centerX = viewSize.width / 2
        let centerY = viewSize.height / 2

        for kp in keypoints {
            let x = centerX + CGFloat(kp.x) * scale
            let y = centerY + CGFloat(kp.y) * scale
            result[kp.joint] = (x, y, kp.confidence)
        }

        return result
    }
}
