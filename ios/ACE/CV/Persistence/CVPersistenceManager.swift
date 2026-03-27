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

    func endSession(_ session: LocalCVSession, totalStrokes: Int, averageLatencyMs: Double?) {
        session.endedAt = Date()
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
        modelContext.delete(session)
        try? modelContext.save()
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
