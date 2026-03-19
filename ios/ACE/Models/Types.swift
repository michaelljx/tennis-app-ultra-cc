import Foundation

// ============================================================
// Core Data Models — ACE Tennis App (iOS)
// Mirrors types/index.ts from the Web project
// ============================================================

// MARK: - User & Auth

struct User: Codable, Identifiable {
    let id: String
    let email: String
    let name: String
    let avatar: String
    let ntrpLevel: String
    let location: String
    let bio: String?
    let isPro: Bool?
    let createdAt: String
    let updatedAt: String?
}

struct UserProfile: Codable, Identifiable {
    let id: String
    let email: String
    let name: String
    let avatar: String
    let ntrpLevel: String
    let location: String
    let bio: String?
    let isPro: Bool?
    let createdAt: String
    let updatedAt: String?
    let stats: UserStats
    let followingCount: Int
    let followersCount: Int
    let friendsCount: Int
    let weekStreak: Int
    let subscriptionPlan: SubscriptionPlan?
}

struct UserStats: Codable {
    let totalSessions: Int
    let activeDays: Int
    let winRate: Int
}

struct SocialRelation: Codable, Identifiable {
    let id: String
    let userId: String
    let targetUserId: String
    let type: SocialRelationType
    let status: SocialRelationStatus
    let createdAt: String
}

enum SocialRelationType: String, Codable {
    case following, follower, friend
}

enum SocialRelationStatus: String, Codable {
    case active, pending
}

// MARK: - Social Feed

struct FeedUser: Codable {
    let name: String
    let level: String
    let avatar: String
}

struct FeedPost: Codable, Identifiable {
    let id: String?
    let user: FeedUser
    let content: String
    let image: String
    var likes: Int
    let comments: Int
    let time: String
}

struct SocialPost: Codable, Identifiable {
    let id: String
    let userId: String
    let content: String
    let mediaUrl: String?
    let mediaType: MediaType?
    var likes: Int
    let comments: Int
    let createdAt: String
}

enum MediaType: String, Codable {
    case image, video
}

// MARK: - Events / Activities

enum EventType: String, Codable {
    case SINGLE, DOUBLES, TRAINING
}

enum EventStatus: String, Codable {
    case Active, Completed, Cancelled, Pending, Confirmed
}

enum SortOption: String, Codable, CaseIterable {
    case FOR_YOU, NEARBY, THIS_WEEK

    var displayLabel: String {
        switch self {
        case .FOR_YOU: return "For You"
        case .NEARBY: return "Nearby"
        case .THIS_WEEK: return "This Week"
        }
    }
}

struct EventOrganizer: Codable {
    let name: String
    let avatar: String
}

struct TennisEvent: Codable, Identifiable {
    let id: Int
    let title: String
    let location: String
    let time: String
    let level: String
    let spots: String
    let organizer: EventOrganizer
    let matchScore: Int
    let type: EventType
    let distance: Double
    let timestamp: TimeInterval
}

struct MyEvent: Codable, Identifiable {
    let id: Int
    let title: String
    let status: EventStatus
    let time: String
    let participants: String?
    let organizer: String?
}

struct CreateEventFormData: Codable {
    var title: String = ""
    var type: String = ""
    var location: String = ""
    var date: String = ""
    var time: String = ""
    var level: String = ""
    var spots: String = ""
    var description: String = ""
}

struct SortOptionConfig: Codable, Identifiable {
    let id: String
    let label: String
}

// MARK: - Sessions & Data

struct SessionCardData: Codable, Identifiable {
    let id: String?
    let date: String
    let type: String
    let duration: String
    let score: Int
    let image: String
}

struct WeeklyChartDataPoint: Codable, Identifiable {
    var id: String { day }
    let day: String
    let swings: Int
    let perfectPercentage: Int
    let shotStability: Double?
    let footworkStability: Double?
}

struct SwingSummaryItem: Codable, Identifiable {
    var id: String { name }
    let name: String
    let value: Int
    let color: String
}

struct ServeDetailItem: Codable, Identifiable {
    var id: String { label }
    let label: String
    let value: Int
    let color: String
}

struct RallyData: Codable {
    let longestRally: Int
    let longestRallyDate: String
    let longestRunningDistance: String
    let longestRunningDistanceDate: String
    let over5Shots: Int
    let over5ShotsDate: String
}

struct DataRangeConfig: Codable {
    let title: String
    let location: String
    let chartData: [WeeklyChartDataPoint]
    let summary: [SwingSummaryItem]
    let totalSwings: Int
    let totalDuration: String
    let totalCalories: String
    let avgHeartRate: String
    let maxHeartRate: String
    let serveDetails: [ServeDetailItem]
    let rallyData: RallyData
}

enum DataRange: String, Codable {
    case week, month, year
}

// MARK: - Gallery

struct GalleryVideo: Codable, Identifiable {
    let id: String
    let time: String
    let totalClips: Int
    let longestRally: Int
    let over5Rallies: Int
    let perfectSwings: Int
    let thumbnail: String
}

struct GalleryVideoGroup: Codable, Identifiable {
    var id: String { date }
    let date: String
    let videos: [GalleryVideo]
}

struct GalleryPic: Codable, Identifiable {
    let id: String
    let time: String
    let title: String
    let thumbnail: String
}

struct GalleryPicGroup: Codable, Identifiable {
    var id: String { date }
    let date: String
    let pics: [GalleryPic]
}

// MARK: - Media

struct PlayerInfo: Codable {
    let name: String
    let initials: String
    let isPro: Bool
    let distance: String
    let calories: String
    let shots: Int
}

struct MediaClip: Codable, Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let count: String
    let thumbnail: String
    let isMain: Bool?
    let likes: Int?
    let comments: Int?
    let icon: String?
}

struct MediaPhoto: Codable, Identifiable {
    let id: String
    let url: String
}

struct MediaSession: Codable, Identifiable {
    let id: String
    let date: String
    let duration: String
    let type: String
    let player1: PlayerInfo
    let clips: [MediaClip]
    let photos: [MediaPhoto]?
}

// MARK: - AI Companion

enum AIMessageRole: String, Codable {
    case ai, user
}

struct AIMessage: Codable, Identifiable {
    var id = UUID()
    let role: AIMessageRole
    let content: String
    let timestamp: String?

    enum CodingKeys: String, CodingKey {
        case role, content, timestamp
    }
}

struct AIConversation: Codable, Identifiable {
    let id: String
    var messages: [AIMessage]
    let createdAt: String
}

// MARK: - Notifications

enum NotificationCategory: String, Codable {
    case system, activity, personal
}

struct AppNotification: Codable, Identifiable {
    let id: String
    let category: NotificationCategory
    let title: String
    let content: String
    var isRead: Bool
    let createdAt: String
}

// MARK: - Subscription

enum SubscriptionStatus: String, Codable {
    case active, cancelled, expired, trial
}

enum SubscriptionTier: String, Codable {
    case free, pro
}

struct SubscriptionPlan: Codable, Identifiable {
    let id: String
    let tier: SubscriptionTier
    let status: SubscriptionStatus
    let price: Double
    let billingCycle: BillingCycle
    let nextBillingDate: String
    let paymentMethod: PaymentMethod
}

enum BillingCycle: String, Codable {
    case monthly, yearly
}

struct PaymentMethod: Codable {
    let type: PaymentType
    let last4: String
}

enum PaymentType: String, Codable {
    case card
    case apple_pay
}

// MARK: - Training Report

struct ReportMetrics: Codable {
    let duration: String
    let swings: Int
    let calories: String
    let distance: String
}

struct ReportPerformance: Codable {
    let avgSpeed: String
    let maxSpeed: String
    let sweetSpot: String
    let consistency: String
}

struct ShotDistributionItem: Codable, Identifiable {
    var id: String { name }
    let name: String
    let value: Int
    let color: String
}

struct TimeSeriesPoint: Codable, Identifiable {
    var id: String { time }
    let time: String
    let value: Int
}

struct ReportInsight: Codable, Identifiable {
    var id: String { title }
    let title: String
    let description: String
    let iconType: String
    let bgColor: String
}

struct TrainingReport: Codable {
    let date: String
    let location: String
    let type: String
    let score: Int
    let metrics: ReportMetrics
    let performance: ReportPerformance
    let shotDistribution: [ShotDistributionItem]
    let speedData: [TimeSeriesPoint]
    let insights: [ReportInsight]
}

// MARK: - Weekly Overview

struct WeeklyOverview: Codable {
    let totalSwings: Int
    let percentileBeat: Int
    let duration: String
    let distance: String
    let calories: String
}

struct AIInsight: Codable, Identifiable {
    let id: String
    let title: String
    let description: String
    let icon: String
    let improvementPercent: Int
}

// MARK: - Profile Social

struct SocialUser: Codable, Identifiable {
    let id: String
    let name: String
    let avatar: String
    let ntrpLevel: String
}

struct ActivityCalendarData: Codable {
    let weekStreak: Int
    let activeDayIndices: [Int]
}

// MARK: - Recording Mode (Camera)

enum RecordingMode: String, CaseIterable {
    case match = "Match"
    case training = "Training"
    case rally = "Rally"
}

// MARK: - Heart Rate Zone

struct HeartRateZone {
    let name: String
    let duration: String
    let percentage: Double
    let color: String
}

// MARK: - Recovery Suggestion

struct RecoverySuggestion: Identifiable {
    let id = UUID()
    let text: String
    var isChecked: Bool = false
}
