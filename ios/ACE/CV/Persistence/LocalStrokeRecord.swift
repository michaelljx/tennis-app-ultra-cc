import Foundation
import SwiftData

// ============================================================
// LocalStrokeRecord — ACE Tennis App (iOS)
// SwiftData model for individual stroke detection records
// ============================================================

@Model
final class LocalStrokeRecord {
    @Attribute(.unique) var id: String
    var strokeType: String  // StrokeType.rawValue
    var confidence: Float
    var timestamp: Date
    var keypointData: Data?  // JSON-encoded [NormalizedKeypoint]

    var session: LocalCVSession?

    init(
        id: String = UUID().uuidString,
        strokeType: String,
        confidence: Float,
        timestamp: Date = Date(),
        keypointData: Data? = nil
    ) {
        self.id = id
        self.strokeType = strokeType
        self.confidence = confidence
        self.timestamp = timestamp
        self.keypointData = keypointData
    }

    /// Convert to StrokeEvent
    func toStrokeEvent() -> StrokeEvent? {
        guard let type = StrokeType(rawValue: strokeType) else { return nil }

        var keypoints: [NormalizedKeypoint]? = nil
        if let data = keypointData {
            keypoints = try? JSONDecoder().decode([NormalizedKeypoint].self, from: data)
        }

        return StrokeEvent(
            id: UUID(uuidString: id) ?? UUID(),
            strokeType: type,
            confidence: confidence,
            timestamp: timestamp,
            skeletonData: keypoints
        )
    }
}
