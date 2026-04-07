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
    var videoFilePath: String?  // Relative path under Documents/cv_videos/

    @Relationship(deleteRule: .cascade)
    var strokes: [LocalStrokeRecord] = []

    /// Resolved absolute URL from relative videoFilePath
    var videoFileURL: URL? {
        guard let path = videoFilePath else { return nil }
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return docs.appendingPathComponent(path)
    }

    init(
        id: String = UUID().uuidString,
        userId: String,
        startedAt: Date = Date(),
        endedAt: Date? = nil,
        totalStrokes: Int = 0,
        mode: String,
        modelVersion: String,
        averageLatencyMs: Double? = nil,
        videoFilePath: String? = nil
    ) {
        self.id = id
        self.userId = userId
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.totalStrokes = totalStrokes
        self.mode = mode
        self.modelVersion = modelVersion
        self.averageLatencyMs = averageLatencyMs
        self.videoFilePath = videoFilePath
    }
}

// MARK: - Conversion to UI Model

extension LocalCVSession {
    func toSessionCardData() -> SessionCardData {
        let dateFormatter = DateFormatter()
        dateFormatter.doesRelativeDateFormatting = true
        dateFormatter.dateStyle = .medium
        dateFormatter.timeStyle = .none
        let dateString = dateFormatter.string(from: startedAt)

        let durationString: String
        if let ended = endedAt {
            let interval = ended.timeIntervalSince(startedAt)
            let hours = Int(interval) / 3600
            let minutes = (Int(interval) % 3600) / 60
            durationString = hours > 0 ? "\(hours)h \(minutes)m" : "\(minutes)m"
        } else {
            durationString = "In Progress"
        }

        let confidenceScore: Int
        if !strokes.isEmpty {
            let avgConf = strokes.reduce(Float(0)) { $0 + $1.confidence } / Float(strokes.count)
            confidenceScore = Int(avgConf * 100)
        } else {
            confidenceScore = totalStrokes > 0 ? 50 : 0
        }

        return SessionCardData(
            id: id,
            date: dateString,
            type: mode,
            duration: durationString,
            score: confidenceScore,
            image: ""
        )
    }
}
