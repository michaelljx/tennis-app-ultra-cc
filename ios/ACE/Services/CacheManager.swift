import Foundation
import SwiftData

// ============================================================
// Offline Cache Manager — ACE Tennis App
// SwiftData-based local cache for offline access
// ============================================================

// MARK: - Cached Models (SwiftData)

@Model
final class CachedSession {
    @Attribute(.unique) var id: String
    var date: String
    var type: String
    var duration: String
    var score: Int
    var image: String
    var cachedAt: Date

    init(from session: SessionCardData) {
        self.id = session.id ?? UUID().uuidString
        self.date = session.date
        self.type = session.type
        self.duration = session.duration
        self.score = session.score
        self.image = session.image
        self.cachedAt = Date()
    }

    func toSessionCardData() -> SessionCardData {
        SessionCardData(id: id, date: date, type: type, duration: duration, score: score, image: image)
    }
}

@Model
final class CachedEvent {
    @Attribute(.unique) var id: Int
    var title: String
    var location: String
    var time: String
    var level: String
    var spots: String
    var organizerName: String
    var organizerAvatar: String
    var matchScore: Int
    var type: String
    var distance: Double
    var timestamp: Double
    var cachedAt: Date

    init(from event: TennisEvent) {
        self.id = event.id
        self.title = event.title
        self.location = event.location
        self.time = event.time
        self.level = event.level
        self.spots = event.spots
        self.organizerName = event.organizer.name
        self.organizerAvatar = event.organizer.avatar
        self.matchScore = event.matchScore
        self.type = event.type.rawValue
        self.distance = event.distance
        self.timestamp = event.timestamp
        self.cachedAt = Date()
    }

    func toTennisEvent() -> TennisEvent {
        TennisEvent(
            id: id,
            title: title,
            location: location,
            time: time,
            level: level,
            spots: spots,
            organizer: EventOrganizer(name: organizerName, avatar: organizerAvatar),
            matchScore: matchScore,
            type: EventType(rawValue: type) ?? .SINGLE,
            distance: distance,
            timestamp: timestamp
        )
    }
}

@Model
final class CachedFeedPost {
    @Attribute(.unique) var id: String
    var userName: String
    var userLevel: String
    var userAvatar: String
    var content: String
    var image: String
    var likes: Int
    var comments: Int
    var time: String
    var cachedAt: Date

    init(from post: FeedPost) {
        self.id = post.id ?? UUID().uuidString
        self.userName = post.user.name
        self.userLevel = post.user.level
        self.userAvatar = post.user.avatar
        self.content = post.content
        self.image = post.image
        self.likes = post.likes
        self.comments = post.comments
        self.time = post.time
        self.cachedAt = Date()
    }

    func toFeedPost() -> FeedPost {
        FeedPost(
            id: id,
            user: FeedUser(name: userName, level: userLevel, avatar: userAvatar),
            content: content,
            image: image,
            likes: likes,
            comments: comments,
            time: time
        )
    }
}

@Model
final class CachedChartData {
    @Attribute(.unique) var day: String
    var swings: Int
    var perfectPercentage: Int
    var shotStability: Double?
    var footworkStability: Double?
    var cachedAt: Date

    init(from point: WeeklyChartDataPoint) {
        self.day = point.day
        self.swings = point.swings
        self.perfectPercentage = point.perfectPercentage
        self.shotStability = point.shotStability
        self.footworkStability = point.footworkStability
        self.cachedAt = Date()
    }

    func toWeeklyChartDataPoint() -> WeeklyChartDataPoint {
        WeeklyChartDataPoint(day: day, swings: swings, perfectPercentage: perfectPercentage, shotStability: shotStability, footworkStability: footworkStability)
    }
}

// MARK: - Cache Manager

@MainActor
final class CacheManager {
    static let shared = CacheManager()

    private var container: ModelContainer?
    private var context: ModelContext?

    private init() {
        do {
            let schema = Schema([
                CachedSession.self,
                CachedEvent.self,
                CachedFeedPost.self,
                CachedChartData.self,
            ])
            let config = ModelConfiguration(isStoredInMemoryOnly: false)
            container = try ModelContainer(for: schema, configurations: [config])
            context = container.map { ModelContext($0) }
            print("[ACE] SwiftData cache initialized")
        } catch {
            print("[ACE] SwiftData initialization failed: \(error)")
        }
    }

    // MARK: - Sessions Cache

    func cacheSessions(_ sessions: [SessionCardData]) {
        guard let context else { return }
        for session in sessions {
            context.insert(CachedSession(from: session))
        }
        try? context.save()
    }

    func getCachedSessions() -> [SessionCardData] {
        guard let context else { return [] }
        let descriptor = FetchDescriptor<CachedSession>(
            sortBy: [SortDescriptor(\.cachedAt, order: .reverse)]
        )
        let cached = (try? context.fetch(descriptor)) ?? []
        return cached.map { $0.toSessionCardData() }
    }

    // MARK: - Events Cache

    func cacheEvents(_ events: [TennisEvent]) {
        guard let context else { return }
        for event in events {
            context.insert(CachedEvent(from: event))
        }
        try? context.save()
    }

    func getCachedEvents() -> [TennisEvent] {
        guard let context else { return [] }
        let descriptor = FetchDescriptor<CachedEvent>(
            sortBy: [SortDescriptor(\.cachedAt, order: .reverse)]
        )
        let cached = (try? context.fetch(descriptor)) ?? []
        return cached.map { $0.toTennisEvent() }
    }

    // MARK: - Feed Cache

    func cacheFeedPosts(_ posts: [FeedPost]) {
        guard let context else { return }
        for post in posts {
            context.insert(CachedFeedPost(from: post))
        }
        try? context.save()
    }

    func getCachedFeedPosts() -> [FeedPost] {
        guard let context else { return [] }
        let descriptor = FetchDescriptor<CachedFeedPost>(
            sortBy: [SortDescriptor(\.cachedAt, order: .reverse)]
        )
        let cached = (try? context.fetch(descriptor)) ?? []
        return cached.map { $0.toFeedPost() }
    }

    // MARK: - Chart Data Cache

    func cacheChartData(_ data: [WeeklyChartDataPoint]) {
        guard let context else { return }
        for point in data {
            context.insert(CachedChartData(from: point))
        }
        try? context.save()
    }

    func getCachedChartData() -> [WeeklyChartDataPoint] {
        guard let context else { return [] }
        let descriptor = FetchDescriptor<CachedChartData>(
            sortBy: [SortDescriptor(\.day)]
        )
        let cached = (try? context.fetch(descriptor)) ?? []
        return cached.map { $0.toWeeklyChartDataPoint() }
    }

    // MARK: - Clear Cache

    func clearAll() {
        guard let context else { return }
        try? context.delete(model: CachedSession.self)
        try? context.delete(model: CachedEvent.self)
        try? context.delete(model: CachedFeedPost.self)
        try? context.delete(model: CachedChartData.self)
        try? context.save()
    }
}
