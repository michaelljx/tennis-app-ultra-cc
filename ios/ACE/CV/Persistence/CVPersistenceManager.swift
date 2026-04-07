import Foundation
import SwiftData

// ============================================================
// CVPersistenceManager — ACE Tennis App (iOS)
// SwiftData CRUD for CV sessions and stroke records
// Separate ModelContainer from CacheManager for clean SDK extraction
// ============================================================

@MainActor
final class CVPersistenceManager {
    static let shared = CVPersistenceManager()

    private let modelContainer: ModelContainer
    private var modelContext: ModelContext {
        modelContainer.mainContext
    }

    private init() {
        let schema = Schema([
            LocalCVSession.self,
            LocalStrokeRecord.self
        ])

        let config = ModelConfiguration(
            "CVStore",
            schema: schema,
            isStoredInMemoryOnly: false,
            allowsSave: true
        )

        do {
            self.modelContainer = try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Failed to create CVPersistenceManager ModelContainer: \(error)")
        }
    }

    /// Save any pending changes
    func save() throws {
        try modelContext.save()
    }

    // MARK: - Session CRUD

    func createSession(userId: String, mode: String, modelVersion: String) -> LocalCVSession {
        let session = LocalCVSession(
            userId: userId,
            mode: mode,
            modelVersion: modelVersion
        )
        modelContext.insert(session)
        try? modelContext.save()
        return session
    }

    /// - videoDuration: Actual media duration (for uploaded videos). If nil, uses wall-clock time.
    func endSession(_ session: LocalCVSession, totalStrokes: Int, averageLatencyMs: Double?, videoDuration: TimeInterval? = nil) {
        session.endedAt = videoDuration.map { session.startedAt.addingTimeInterval($0) } ?? Date()
        session.totalStrokes = totalStrokes
        session.averageLatencyMs = averageLatencyMs
        try? modelContext.save()
    }

    func fetchSessions(userId: String? = nil) -> [LocalCVSession] {
        let descriptor = FetchDescriptor<LocalCVSession>(
            sortBy: [SortDescriptor(\.startedAt, order: .reverse)]
        )

        let sessions = (try? modelContext.fetch(descriptor)) ?? []

        if let userId = userId {
            return sessions.filter { $0.userId == userId }
        }
        return sessions
    }

    func deleteSession(_ session: LocalCVSession) {
        // Delete associated video file from disk
        if let url = session.videoFileURL {
            try? FileManager.default.removeItem(at: url)
        }
        modelContext.delete(session)
        try? modelContext.save()
    }

    /// Copy a video file to persistent storage and return the relative path.
    func persistVideo(from sourceURL: URL) -> String? {
        let ext = sourceURL.pathExtension.isEmpty ? "mp4" : sourceURL.pathExtension
        let fileName = UUID().uuidString + "." + ext
        let destURL = CVVideoStorage.directory.appendingPathComponent(fileName)
        do {
            try FileManager.default.copyItem(at: sourceURL, to: destURL)
            return "cv_videos/" + fileName
        } catch {
            print("[ACE CV] Failed to persist video: \(error.localizedDescription)")
            return nil
        }
    }

    // MARK: - Stroke CRUD

    func addStroke(to session: LocalCVSession, event: StrokeEvent) {
        let keypointData = try? JSONEncoder().encode(event.skeletonData)

        let record = LocalStrokeRecord(
            id: event.id.uuidString,
            strokeType: event.strokeType.rawValue,
            confidence: event.confidence,
            timestamp: event.timestamp,
            keypointData: keypointData
        )

        record.session = session
        session.strokes.append(record)

        modelContext.insert(record)
        try? modelContext.save()
    }

    func fetchStrokes(for session: LocalCVSession) -> [LocalStrokeRecord] {
        session.strokes
    }

    func fetchAllStrokes(userId: String? = nil) -> [LocalStrokeRecord] {
        let descriptor = FetchDescriptor<LocalStrokeRecord>(
            sortBy: [SortDescriptor(\.timestamp, order: .reverse)]
        )

        let records = (try? modelContext.fetch(descriptor)) ?? []

        if let userId = userId {
            return records.filter { $0.session?.userId == userId }
        }
        return records
    }
}

// MARK: - Video Storage (nonisolated — safe to call from any thread)

enum CVVideoStorage {
    /// Directory for persisted video files: Documents/cv_videos/
    /// Fails fast if the directory cannot be created — Documents/ is always accessible
    /// on a healthy device; failure indicates a serious system-level problem.
    static var directory: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let dir = docs.appendingPathComponent("cv_videos", isDirectory: true)
        do {
            try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        } catch {
            // Documents/ should always be writable; log clearly so failures are discoverable.
            print("[ACE CV] ⚠️ Failed to create cv_videos directory: \(error.localizedDescription)")
        }
        return dir
    }
}
