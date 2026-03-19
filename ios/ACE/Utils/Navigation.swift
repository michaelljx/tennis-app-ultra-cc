import Foundation

// ============================================================
// Navigation Configuration — ACE Tennis App
// Mirrors lib/constants/navigation.ts NAV_ITEMS
// ============================================================

enum TabItem: Int, CaseIterable, Identifiable {
    case home = 0
    case events
    case analyze
    case data
    case profile

    var id: Int { rawValue }

    var label: String {
        switch self {
        case .home: return "Home"
        case .events: return "Events"
        case .analyze: return "Record"
        case .data: return "Data"
        case .profile: return "My"
        }
    }

    /// SF Symbol name matching the Web lucide-react icons
    var iconName: String {
        switch self {
        case .home: return "house.fill"
        case .events: return "calendar"
        case .analyze: return "plus.circle.fill"
        case .data: return "chart.bar.fill"
        case .profile: return "person.fill"
        }
    }

    var isAction: Bool {
        self == .analyze
    }
}

// MARK: - Notification Names

extension Notification.Name {
    static let switchToRecordTab = Notification.Name("switchToRecordTab")
}
