import SwiftUI

@MainActor
final class ProfileViewModel: ObservableObject {
    @Published var userProfile: UserProfile?
    @Published var notifications: [AppNotification] = []
    @Published var isLoading = false

    func loadProfile() async {
        isLoading = true
        do {
            async let profileTask = DataService.shared.getCurrentUser()
            async let notificationsTask = DataService.shared.getNotifications()

            userProfile = try await profileTask
            notifications = try await notificationsTask
        } catch {
            print("[ACE] Failed to load profile: \(error)")
        }
        isLoading = false
    }
}
