import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var viewModel = ProfileViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Profile Header
                    if let user = viewModel.userProfile {
                        ProfileHeaderCard(user: user)
                            .padding(.horizontal)

                        // Stats Grid
                        HStack(spacing: 12) {
                            ProfileStat(value: "\(user.followingCount)", label: "Following")
                            ProfileStat(value: "\(user.followersCount)", label: "Followers")
                            ProfileStat(value: "\(user.friendsCount)", label: "Friends")
                        }
                        .padding(.horizontal)

                        // Activity Stats
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Activity")
                                .font(.aceDisplay(20))
                                .foregroundColor(.acePrimary)

                            HStack(spacing: 12) {
                                ActivityStatCard(
                                    icon: "tennisball.fill",
                                    value: "\(user.stats.totalSessions)",
                                    label: "Sessions"
                                )
                                ActivityStatCard(
                                    icon: "calendar",
                                    value: "\(user.stats.activeDays)",
                                    label: "Active Days"
                                )
                                ActivityStatCard(
                                    icon: "trophy.fill",
                                    value: "\(user.stats.winRate)%",
                                    label: "Win Rate"
                                )
                            }
                        }
                        .padding(.horizontal)

                        // Subscription
                        if let plan = user.subscriptionPlan {
                            SubscriptionCard(plan: plan)
                                .padding(.horizontal)
                        }
                    } else if viewModel.isLoading {
                        ProgressView()
                            .tint(.acePremium)
                            .padding(.top, 60)
                    }

                    // Settings & Permissions
                    SettingsSection()
                        .padding(.horizontal)

                    // Sign Out
                    Button {
                        Task { await authViewModel.signOut() }
                    } label: {
                        Text("Sign Out")
                            .font(.aceBody(16, weight: .medium))
                            .foregroundColor(.aceError)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.aceError.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .padding(.horizontal)
                }
                .padding(.bottom, 100)
            }
            .background(Color.aceBase)
        }
        .task {
            await viewModel.loadProfile()
        }
    }
}

// MARK: - Profile Header

struct ProfileHeaderCard: View {
    let user: UserProfile

    var body: some View {
        HStack(spacing: 16) {
            AsyncImage(url: URL(string: user.avatar)) { image in
                image.resizable().scaledToFill()
            } placeholder: {
                Circle().fill(Color.aceSurface)
            }
            .frame(width: 72, height: 72)
            .clipShape(Circle())

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(user.name)
                        .font(.aceDisplay(24))
                        .foregroundColor(.acePrimary)
                    if user.isPro == true {
                        Text("PRO")
                            .font(.aceMono(10, weight: .bold))
                            .foregroundColor(.aceBlack)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.acePremium)
                            .clipShape(Capsule())
                    }
                }

                Text("NTRP \(user.ntrpLevel) · \(user.location)")
                    .font(.aceBody(14))
                    .foregroundColor(.aceSecondary)

                if let bio = user.bio {
                    Text(bio)
                        .font(.aceBody(13))
                        .foregroundColor(.aceSecondary)
                }
            }

            Spacer()
        }
        .padding(16)
        .aceCard()
    }
}

// MARK: - Profile Stat

struct ProfileStat: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.aceMono(18, weight: .bold))
                .foregroundColor(.acePrimary)
            Text(label)
                .font(.aceBody(12))
                .foregroundColor(.aceSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .aceCard()
    }
}

// MARK: - Activity Stat Card

struct ActivityStatCard: View {
    let icon: String
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(.aceAccent)
            Text(value)
                .font(.aceMono(16, weight: .bold))
                .foregroundColor(.acePrimary)
            Text(label)
                .font(.aceBody(11))
                .foregroundColor(.aceSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .aceCard()
    }
}

// MARK: - Subscription Card

struct SubscriptionCard: View {
    let plan: SubscriptionPlan

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Subscription")
                    .font(.aceBody(14))
                    .foregroundColor(.aceSecondary)
                Spacer()
                Text(plan.tier.rawValue.uppercased())
                    .font(.aceMono(12, weight: .bold))
                    .foregroundColor(.aceBlack)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.acePremium)
                    .clipShape(Capsule())
            }

            HStack {
                Text("$\(plan.price, specifier: "%.2f")/\(plan.billingCycle.rawValue)")
                    .font(.aceMono(16, weight: .semibold))
                    .foregroundColor(.acePrimary)
                Spacer()
                Text("Next: \(plan.nextBillingDate)")
                    .font(.aceBody(12))
                    .foregroundColor(.aceSecondary)
            }

            HStack(spacing: 6) {
                Image(systemName: plan.paymentMethod.type == .card ? "creditcard" : "apple.logo")
                    .foregroundColor(.aceSecondary)
                Text("···· \(plan.paymentMethod.last4)")
                    .font(.aceMono(13))
                    .foregroundColor(.aceSecondary)
            }
        }
        .padding(16)
        .aceCard()
    }
}

// MARK: - Settings Section

struct SettingsSection: View {
    @StateObject private var notificationManager = NotificationManager.shared
    @StateObject private var healthKit = HealthKitManager.shared
    @State private var showCamera = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Settings")
                .font(.aceDisplay(20))
                .foregroundColor(.acePrimary)

            // Notifications
            SettingsRow(
                icon: "bell.fill",
                iconColor: .aceAccent,
                title: "Push Notifications",
                status: notificationManager.isAuthorized ? "Enabled" : "Disabled"
            ) {
                Task { await notificationManager.requestAuthorization() }
            }

            // HealthKit
            SettingsRow(
                icon: "heart.fill",
                iconColor: .aceError,
                title: "HealthKit",
                status: healthKit.isAuthorized ? "Connected" : "Not Connected"
            ) {
                Task { await healthKit.requestAuthorization() }
            }

            // Camera
            SettingsRow(
                icon: "camera.fill",
                iconColor: .acePremium,
                title: "Camera",
                status: "Open"
            ) {
                showCamera = true
            }

            // Test Notification (dev only)
            if AppConfig.useMock {
                SettingsRow(
                    icon: "bell.badge.fill",
                    iconColor: .aceSuccess,
                    title: "Send Test Notification",
                    status: ""
                ) {
                    notificationManager.sendTestNotification()
                }
            }
        }
        .fullScreenCover(isPresented: $showCamera) {
            CameraCaptureView()
        }
    }
}

struct SettingsRow: View {
    let icon: String
    let iconColor: Color
    let title: String
    let status: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundColor(iconColor)
                    .frame(width: 32, height: 32)
                    .background(iconColor.opacity(0.15))
                    .clipShape(RoundedRectangle(cornerRadius: 8))

                Text(title)
                    .font(.aceBody(15))
                    .foregroundColor(.acePrimary)

                Spacer()

                if !status.isEmpty {
                    Text(status)
                        .font(.aceBody(13))
                        .foregroundColor(.aceSecondary)
                }

                Image(systemName: "chevron.right")
                    .font(.system(size: 12))
                    .foregroundColor(.aceSecondary)
            }
            .padding(14)
            .aceCard()
        }
    }
}
