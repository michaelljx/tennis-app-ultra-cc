import Foundation

// ============================================================
// Mock Data — ACE Tennis App
// Mirrors lib/services/*.ts mock arrays
// ============================================================

enum MockData {

    // MARK: - Current User

    static let currentUser = UserProfile(
        id: "user-001",
        email: "michael@example.com",
        name: "Michael Liu",
        avatar: "https://picsum.photos/seed/michael/200",
        ntrpLevel: "4.0",
        location: "Beijing",
        bio: "Tennis enthusiast & data nerd",
        isPro: true,
        createdAt: "2025-01-15T00:00:00Z",
        updatedAt: nil,
        stats: UserStats(totalSessions: 128, activeDays: 45, winRate: 68),
        followingCount: 128,
        followersCount: 892,
        friendsCount: 45,
        weekStreak: 12,
        subscriptionPlan: SubscriptionPlan(
            id: "sub-001",
            tier: .pro,
            status: .active,
            price: 9.99,
            billingCycle: .monthly,
            nextBillingDate: "2026-04-15",
            paymentMethod: PaymentMethod(type: .card, last4: "4242")
        )
    )

    // MARK: - Feed Posts

    static let feedPosts: [FeedPost] = [
        FeedPost(
            id: "post-1",
            user: FeedUser(name: "David W.", level: "NTRP 4.5", avatar: "https://picsum.photos/seed/david/100"),
            content: "Amazing rally today! 32 consecutive shots 🎾",
            image: "https://picsum.photos/seed/tennis1/400/300",
            likes: 24,
            comments: 8,
            time: "2h ago"
        ),
        FeedPost(
            id: "post-2",
            user: FeedUser(name: "Sarah J.", level: "NTRP 3.5", avatar: "https://picsum.photos/seed/sarah/100"),
            content: "First serve accuracy hit 72% this week!",
            image: "https://picsum.photos/seed/tennis2/400/300",
            likes: 18,
            comments: 5,
            time: "4h ago"
        ),
        FeedPost(
            id: "post-3",
            user: FeedUser(name: "Coach Li", level: "NTRP 5.0", avatar: "https://picsum.photos/seed/li/100"),
            content: "Pro tip: Keep your non-dominant hand up during the backhand follow-through",
            image: "https://picsum.photos/seed/tennis3/400/300",
            likes: 56,
            comments: 12,
            time: "6h ago"
        ),
    ]

    // MARK: - Events

    static let events: [TennisEvent] = [
        TennisEvent(
            id: 1,
            title: "Weekend Mixed Doubles",
            location: "Chaoyang Tennis Center",
            time: "Sat, 3:00 PM",
            level: "NTRP 3.0-4.0",
            spots: "2/4",
            organizer: EventOrganizer(name: "David W.", avatar: "https://picsum.photos/seed/david/100"),
            matchScore: 95,
            type: .DOUBLES,
            distance: 2.5,
            timestamp: Date().timeIntervalSince1970 + 86400
        ),
        TennisEvent(
            id: 2,
            title: "Morning Drill Session",
            location: "Olympic Forest Park",
            time: "Sun, 8:00 AM",
            level: "NTRP 4.0+",
            spots: "1/2",
            organizer: EventOrganizer(name: "Coach Li", avatar: "https://picsum.photos/seed/li/100"),
            matchScore: 88,
            type: .SINGLE,
            distance: 5.2,
            timestamp: Date().timeIntervalSince1970 + 172800
        ),
        TennisEvent(
            id: 3,
            title: "Advanced Singles Match",
            location: "Workers Stadium",
            time: "Today, 6:00 PM",
            level: "NTRP 4.5+",
            spots: "0/2",
            organizer: EventOrganizer(name: "Sarah J.", avatar: "https://picsum.photos/seed/sarah/100"),
            matchScore: 92,
            type: .SINGLE,
            distance: 1.2,
            timestamp: Date().timeIntervalSince1970 + 3600
        ),
    ]

    static let myInitiatedEvents: [MyEvent] = [
        MyEvent(id: 101, title: "Sunday Morning Rally", status: .Active, time: "Sun, 9:00 AM", participants: "3/4", organizer: nil),
        MyEvent(id: 102, title: "Advanced Drill Session", status: .Completed, time: "Last Wed", participants: "2/2", organizer: nil),
    ]

    static let myJoinedEvents: [MyEvent] = [
        MyEvent(id: 201, title: "Weekend Mixed Doubles", status: .Confirmed, time: "Sat, 3:00 PM", participants: nil, organizer: "David W."),
        MyEvent(id: 202, title: "Evening Singles Match", status: .Pending, time: "Mon, 7:00 PM", participants: nil, organizer: "Mike R."),
    ]

    // MARK: - Sessions & Data

    static let sessions: [SessionCardData] = [
        SessionCardData(id: "s1", date: "Today", type: "Singles Match", duration: "1h 20m", score: 85, image: "https://picsum.photos/seed/session1/400/300"),
        SessionCardData(id: "s2", date: "Yesterday", type: "Training", duration: "45m", score: 78, image: "https://picsum.photos/seed/session2/400/300"),
        SessionCardData(id: "s3", date: "Mar 16", type: "Doubles Match", duration: "1h 45m", score: 92, image: "https://picsum.photos/seed/session3/400/300"),
    ]

    static let weeklyChartData: [WeeklyChartDataPoint] = [
        WeeklyChartDataPoint(day: "Mon", swings: 120, perfectPercentage: 68, shotStability: 72, footworkStability: 65),
        WeeklyChartDataPoint(day: "Tue", swings: 85, perfectPercentage: 72, shotStability: 75, footworkStability: 70),
        WeeklyChartDataPoint(day: "Wed", swings: 200, perfectPercentage: 65, shotStability: 68, footworkStability: 62),
        WeeklyChartDataPoint(day: "Thu", swings: 0, perfectPercentage: 0, shotStability: nil, footworkStability: nil),
        WeeklyChartDataPoint(day: "Fri", swings: 150, perfectPercentage: 78, shotStability: 80, footworkStability: 75),
        WeeklyChartDataPoint(day: "Sat", swings: 300, perfectPercentage: 82, shotStability: 85, footworkStability: 80),
        WeeklyChartDataPoint(day: "Sun", swings: 180, perfectPercentage: 75, shotStability: 78, footworkStability: 72),
    ]

    static let weeklyOverview = WeeklyOverview(
        totalSwings: 1035,
        percentileBeat: 78,
        duration: "6h 15m",
        distance: "12.4 km",
        calories: "2,840"
    )

    // MARK: - Notifications

    static let notifications: [AppNotification] = [
        AppNotification(id: "n1", category: .activity, title: "Event Starting Soon", content: "Weekend Mixed Doubles starts in 1 hour", isRead: false, createdAt: "2026-03-18T14:00:00Z"),
        AppNotification(id: "n2", category: .personal, title: "New Follower", content: "Sarah J. started following you", isRead: false, createdAt: "2026-03-18T10:00:00Z"),
        AppNotification(id: "n3", category: .system, title: "Weekly Report Ready", content: "Your training report for this week is available", isRead: true, createdAt: "2026-03-17T08:00:00Z"),
    ]

    // MARK: - Heart Rate Zones (for TrainingReportView)

    static let heartRateZones: [HeartRateZone] = [
        HeartRateZone(name: "Low Intensity", duration: "12m", percentage: 0.15, color: "aceSuccess"),
        HeartRateZone(name: "Fat Burn", duration: "28m", percentage: 0.35, color: "aceAccent"),
        HeartRateZone(name: "Aerobic", duration: "32m", percentage: 0.40, color: "acePremium"),
        HeartRateZone(name: "Sprint", duration: "8m", percentage: 0.10, color: "aceError"),
    ]

    // MARK: - Recovery Suggestions

    static let recoverySuggestions: [String] = [
        "Stretch for 10-15 minutes focusing on shoulders and legs",
        "Hydrate with electrolyte-rich drinks within 30 minutes",
        "Ice any sore joints, especially wrists and elbows",
        "Get 7-8 hours of sleep for optimal muscle recovery",
        "Light foam rolling on calves and quads",
    ]

    // MARK: - AI Messages

    static let aiGreeting = AIMessage(
        role: .ai,
        content: "Hey Michael! I noticed your backhand has improved 12% this week. Want me to suggest some drills to keep the momentum going?",
        timestamp: "Just now"
    )

    // MARK: - AI Insights

    static let aiInsights: [AIInsight] = [
        AIInsight(id: "1", title: "Forehand Power", description: "Your average forehand speed increased this week", icon: "arrow.up.right", improvementPercent: 12),
        AIInsight(id: "2", title: "Serve Accuracy", description: "First serve placement trending upward", icon: "bolt.fill", improvementPercent: 8),
        AIInsight(id: "3", title: "Rally Endurance", description: "Average rally length up from 6 to 9 shots", icon: "arrow.triangle.2.circlepath", improvementPercent: 15),
        AIInsight(id: "4", title: "Net Game", description: "Volley success rate at the net improved", icon: "figure.tennis", improvementPercent: 6),
    ]

    // MARK: - Helpers

    /// Simulates network delay (200-600ms) like the Web _helpers.ts
    static func simulateNetwork<T>(_ data: T, minMs: Int = 200, maxMs: Int = 600) async -> T {
        let delay = Int.random(in: minMs...maxMs)
        try? await Task.sleep(nanoseconds: UInt64(delay) * 1_000_000)
        return data
    }
}
