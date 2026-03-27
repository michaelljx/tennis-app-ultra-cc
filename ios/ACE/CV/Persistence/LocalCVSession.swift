import Foundation
import SwiftData

// ============================================================
// LocalCVSession — ACE Tennis App (iOS)
// SwiftData model for CV recording sessions (Phase 7a-7c local storage)
// ============================================================

@Model
final class LocalCVSession {
    @Attribute(.unique) var id: String
    var userId: String
    var startedAt: Date
    var endedAt: Date?
    var totalStrokes: Int
    var mode: String  // RecordingMode.rawValue
    var modelVersion: String
    var averageLatencyMs: Double?

    @Relationship(deleteRule: .cascade)
    var strokes: [LocalStrokeRecord] = []

    init(
        id: String = UUID().uuidString,
        userId: String,
        startedAt: Date = Date(),
        endedAt: Date? = nil,
        totalStrokes: Int = 0,
        mode: String,
        modelVersion: String,
        averageLatencyMs: Double? = nil
    ) {
        self.id = id
        self.userId = userId
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.totalStrokes = totalStrokes
        self.mode = mode
        self.modelVersion = modelVersion
        self.averageLatencyMs = averageLatencyMs
    }
}
