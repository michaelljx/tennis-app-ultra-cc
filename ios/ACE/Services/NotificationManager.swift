import Foundation
import UserNotifications
import UIKit

// ============================================================
// Push Notification Manager — ACE Tennis App
// APNs registration + local/remote notification handling
// ============================================================

@MainActor
final class NotificationManager: NSObject, ObservableObject {
    static let shared = NotificationManager()

    @Published var isAuthorized = false
    @Published var deviceToken: String?

    private override init() {
        super.init()
    }

    // MARK: - Request Permission

    func requestAuthorization() async {
        do {
            let options: UNAuthorizationOptions = [.alert, .badge, .sound]
            let granted = try await UNUserNotificationCenter.current().requestAuthorization(options: options)
            isAuthorized = granted

            if granted {
                // Register for remote notifications on main thread
                UIApplication.shared.registerForRemoteNotifications()
                print("[ACE] Push notification authorization granted")
            } else {
                print("[ACE] Push notification authorization denied")
            }
        } catch {
            print("[ACE] Push notification authorization error: \(error)")
        }
    }

    // MARK: - Handle Device Token

    func handleDeviceToken(_ deviceToken: Data) {
        let token = deviceToken.map { String(format: "%02.2hhx", $0) }.joined()
        self.deviceToken = token
        print("[ACE] APNs device token: \(token)")

        // In real mode, send token to Supabase for server-side push
        if !AppConfig.useMock {
            Task {
                await registerTokenWithServer(token)
            }
        }
    }

    func handleRegistrationError(_ error: Error) {
        print("[ACE] APNs registration failed: \(error.localizedDescription)")
    }

    // MARK: - Schedule Local Notification

    func scheduleEventReminder(eventTitle: String, eventTime: Date) {
        let content = UNMutableNotificationContent()
        content.title = "Event Starting Soon"
        content.body = "\(eventTitle) starts in 1 hour"
        content.sound = .default
        content.categoryIdentifier = "EVENT_REMINDER"

        // Trigger 1 hour before event
        let triggerDate = eventTime.addingTimeInterval(-3600)
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: triggerDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

        let request = UNNotificationRequest(
            identifier: "event-\(eventTitle)-\(eventTime.timeIntervalSince1970)",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error {
                print("[ACE] Failed to schedule notification: \(error)")
            }
        }
    }

    /// Schedule a test notification (for development)
    func sendTestNotification() {
        let content = UNMutableNotificationContent()
        content.title = "ACE Tennis"
        content.body = "Your weekly training report is ready! You beat 78% of players this week."
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 3, repeats: false)
        let request = UNNotificationRequest(identifier: "test-\(Date().timeIntervalSince1970)", content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request)
    }

    // MARK: - Server Registration

    private func registerTokenWithServer(_ token: String) async {
        // TODO: Store APNs token in Supabase user_devices table
        // try await SupabaseManager.shared.client
        //     .from("user_devices")
        //     .upsert(["user_id": userId, "apns_token": token, "platform": "ios"])
        //     .execute()
    }
}

// MARK: - Notification Categories

extension NotificationManager {
    func registerCategories() {
        let eventAction = UNNotificationAction(identifier: "VIEW_EVENT", title: "View Event", options: .foreground)
        let dismissAction = UNNotificationAction(identifier: "DISMISS", title: "Dismiss", options: .destructive)

        let eventCategory = UNNotificationCategory(
            identifier: "EVENT_REMINDER",
            actions: [eventAction, dismissAction],
            intentIdentifiers: [],
            options: []
        )

        let reportAction = UNNotificationAction(identifier: "VIEW_REPORT", title: "View Report", options: .foreground)

        let reportCategory = UNNotificationCategory(
            identifier: "WEEKLY_REPORT",
            actions: [reportAction, dismissAction],
            intentIdentifiers: [],
            options: []
        )

        UNUserNotificationCenter.current().setNotificationCategories([eventCategory, reportCategory])
    }
}
