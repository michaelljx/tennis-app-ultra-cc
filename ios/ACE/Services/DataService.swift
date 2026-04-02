import Foundation

// ============================================================
// Data Service — ACE Tennis App
// Mock/Real dual-mode service layer
// Mirrors lib/services/*.ts
// ============================================================

@MainActor
final class DataService {
    static let shared = DataService()
    private init() {}

    private var isMock: Bool { AppConfig.useMock }

    // MARK: - Feed

    func getFeedPosts() async throws -> [FeedPost] {
        if isMock {
            return await MockData.simulateNetwork(MockData.feedPosts)
        }

        let client = SupabaseManager.shared.client
        let response: [SocialPost] = try await client
            .from("posts")
            .select()
            .order("created_at", ascending: false)
            .execute()
            .value

        // In real mode, would join with users table for FeedUser data
        return response.map { post in
            FeedPost(
                id: post.id,
                user: FeedUser(name: "User", level: "NTRP 3.5", avatar: ""),
                content: post.content,
                image: post.mediaUrl ?? "",
                likes: post.likes,
                comments: post.comments,
                time: post.createdAt
            )
        }
    }

    // MARK: - Events

    func getEvents() async throws -> [TennisEvent] {
        if isMock {
            return await MockData.simulateNetwork(MockData.events)
        }

        let client = SupabaseManager.shared.client
        struct EventRow: Decodable {
            let id: Int
            let title: String
            let location: String
            let time: String
            let level: String
            let spots: String
            let match_score: Int
            let type: EventType
            let distance: Double
            let created_at: String
        }

        let rows: [EventRow] = try await client
            .from("events")
            .select()
            .eq("status", value: "Active")
            .order("created_at", ascending: false)
            .execute()
            .value

        return rows.map { row in
            TennisEvent(
                id: row.id,
                title: row.title,
                location: row.location,
                time: row.time,
                level: row.level,
                spots: row.spots,
                organizer: EventOrganizer(name: "Organizer", avatar: ""),
                matchScore: row.match_score,
                type: row.type,
                distance: row.distance,
                timestamp: ISO8601DateFormatter().date(from: row.created_at)?.timeIntervalSince1970 ?? 0
            )
        }
    }

    func getMyInitiatedEvents() async throws -> [MyEvent] {
        if isMock {
            return await MockData.simulateNetwork(MockData.myInitiatedEvents)
        }

        let client = SupabaseManager.shared.client
        let user = try await client.auth.session.user

        struct EventRow: Decodable {
            let id: Int
            let title: String
            let status: EventStatus
            let time: String
            let spots: String
        }

        let rows: [EventRow] = try await client
            .from("events")
            .select("id, title, status, time, spots")
            .eq("organizer_id", value: user.id.uuidString)
            .order("created_at", ascending: false)
            .execute()
            .value

        return rows.map { MyEvent(id: $0.id, title: $0.title, status: $0.status, time: $0.time, participants: $0.spots, organizer: nil) }
    }

    func getMyJoinedEvents() async throws -> [MyEvent] {
        if isMock {
            return await MockData.simulateNetwork(MockData.myJoinedEvents)
        }
        // Real implementation would query event_participants join events
        return []
    }

    func createEvent(_ formData: CreateEventFormData) async throws -> MyEvent {
        if isMock {
            let newEvent = MyEvent(
                id: Int(Date().timeIntervalSince1970),
                title: formData.title,
                status: .Active,
                time: "\(formData.date) \(formData.time)",
                participants: "1/\(formData.spots.isEmpty ? "2" : formData.spots)",
                organizer: nil
            )
            return await MockData.simulateNetwork(newEvent, minMs: 400, maxMs: 800)
        }

        let client = SupabaseManager.shared.client
        let user = try await client.auth.session.user

        struct InsertEvent: Encodable {
            let title: String
            let type: String
            let location: String
            let time: String
            let level: String
            let spots: String
            let organizer_id: String
            let distance: Double
            let status: String
            let description: String
        }

        struct EventResponse: Decodable {
            let id: Int
            let title: String
            let status: String
            let time: String
            let spots: String
        }

        let response: EventResponse = try await client
            .from("events")
            .insert(InsertEvent(
                title: formData.title,
                type: formData.type,
                location: formData.location,
                time: "\(formData.date) \(formData.time)",
                level: formData.level,
                spots: "1/\(formData.spots.isEmpty ? "2" : formData.spots)",
                organizer_id: user.id.uuidString,
                distance: 0,
                status: "Active",
                description: formData.description
            ))
            .select()
            .single()
            .execute()
            .value

        return MyEvent(
            id: response.id,
            title: response.title,
            status: EventStatus(rawValue: response.status) ?? .Active,
            time: response.time,
            participants: response.spots,
            organizer: nil
        )
    }

    // MARK: - Sessions

    func getSessions() async throws -> [SessionCardData] {
        let localSessions = CVPersistenceManager.shared.fetchSessions()
        if !localSessions.isEmpty {
            return localSessions.map { $0.toSessionCardData() }
        }
        if isMock {
            return await MockData.simulateNetwork(MockData.sessions)
        }
        return []
    }

    func getWeeklyChartData() async throws -> [WeeklyChartDataPoint] {
        if isMock {
            return await MockData.simulateNetwork(MockData.weeklyChartData)
        }
        return []
    }

    func getWeeklyOverview() async throws -> WeeklyOverview {
        if isMock {
            return await MockData.simulateNetwork(MockData.weeklyOverview)
        }
        return WeeklyOverview(totalSwings: 0, percentileBeat: 0, duration: "0m", distance: "0 km", calories: "0")
    }

    // MARK: - User Profile

    func getCurrentUser() async throws -> UserProfile {
        if isMock {
            return await MockData.simulateNetwork(MockData.currentUser)
        }

        let client = SupabaseManager.shared.client
        let user = try await client.auth.session.user

        struct UserRow: Decodable {
            let id: String
            let email: String
            let name: String
            let avatar: String
            let ntrp_level: String
            let location: String
            let bio: String?
            let is_pro: Bool
            let created_at: String
            let updated_at: String?
        }

        let row: UserRow = try await client
            .from("users")
            .select()
            .eq("id", value: user.id.uuidString)
            .single()
            .execute()
            .value

        return UserProfile(
            id: row.id,
            email: row.email,
            name: row.name,
            avatar: row.avatar,
            ntrpLevel: row.ntrp_level,
            location: row.location,
            bio: row.bio,
            isPro: row.is_pro,
            createdAt: row.created_at,
            updatedAt: row.updated_at,
            stats: UserStats(totalSessions: 0, activeDays: 0, winRate: 0),
            followingCount: 0,
            followersCount: 0,
            friendsCount: 0,
            weekStreak: 0,
            subscriptionPlan: nil
        )
    }

    // MARK: - Notifications

    func getNotifications() async throws -> [AppNotification] {
        if isMock {
            return await MockData.simulateNetwork(MockData.notifications)
        }
        return []
    }
}
