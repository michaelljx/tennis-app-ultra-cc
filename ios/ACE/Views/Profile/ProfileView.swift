import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var viewModel = ProfileViewModel()
    @State private var selectedProfileTab: ProfileTab = .posts
    @State private var showSocialModal: SocialModalType?
    @State private var showThemeSettings = false
    @State private var showNotifications = false
    @State private var showSearch = false

    enum ProfileTab: String, CaseIterable {
        case posts = "Posts"
        case records = "Records"
    }

    enum SocialModalType: String, Identifiable {
        case following, followers, friends
        var id: String { rawValue }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Profile Header
                    if let user = viewModel.userProfile {
                        ProfileHeaderCard(user: user)
                            .padding(.horizontal)

                        // Social Stats — tappable
                        HStack(spacing: 12) {
                            Button { showSocialModal = .following } label: {
                                ProfileStat(value: "\(user.followingCount)", label: "Following")
                            }
                            Button { showSocialModal = .followers } label: {
                                ProfileStat(value: "\(user.followersCount)", label: "Followers")
                            }
                            Button { showSocialModal = .friends } label: {
                                ProfileStat(value: "\(user.friendsCount)", label: "Friends")
                            }
                        }
                        .padding(.horizontal)

                        // Activity Stats
                        VStack(alignment: .leading, spacing: 12) {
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

                        // Activity Streak Calendar
                        ActivityStreakView(
                            weekStreak: user.weekStreak,
                            activeDayIndices: generateMockActiveDays()
                        )
                        .padding(.horizontal)

                        // Subscription — tappable → SubscriptionView
                        if let plan = user.subscriptionPlan {
                            NavigationLink {
                                SubscriptionView(plan: plan)
                            } label: {
                                SubscriptionCard(plan: plan)
                            }
                            .padding(.horizontal)
                        }

                        // Posts / Records Tab
                        VStack(spacing: 0) {
                            HStack(spacing: 0) {
                                ForEach(ProfileTab.allCases, id: \.self) { tab in
                                    Button {
                                        withAnimation(.easeInOut(duration: 0.2)) {
                                            selectedProfileTab = tab
                                        }
                                    } label: {
                                        VStack(spacing: 6) {
                                            Text(tab.rawValue)
                                                .font(.aceBody(15, weight: selectedProfileTab == tab ? .semibold : .regular))
                                                .foregroundColor(selectedProfileTab == tab ? .acePrimary : .aceSecondary)
                                            Rectangle()
                                                .fill(selectedProfileTab == tab ? Color.acePremium : Color.clear)
                                                .frame(height: 2)
                                        }
                                        .frame(maxWidth: .infinity)
                                    }
                                }
                            }
                            .padding(.horizontal)

                            if selectedProfileTab == .posts {
                                PostsGridView()
                                    .padding(.top, 12)
                            } else {
                                RecordsListView()
                                    .padding(.top, 12)
                            }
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
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    // Search
                    Button { showSearch = true } label: {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 16))
                            .foregroundColor(.acePrimary)
                            .accessibilityLabel("Search")
                    }

                    // Notifications bell
                    Button { showNotifications = true } label: {
                        ZStack(alignment: .topTrailing) {
                            Image(systemName: "bell")
                                .font(.system(size: 16))
                                .foregroundColor(.acePrimary)
                            Circle()
                                .fill(Color.aceError)
                                .frame(width: 6, height: 6)
                                .offset(x: 3, y: -3)
                        }
                        .accessibilityLabel("Notifications")
                    }

                    // Settings (gear)
                    Button { showThemeSettings = true } label: {
                        Image(systemName: "gearshape")
                            .font(.system(size: 16))
                            .foregroundColor(.acePrimary)
                            .accessibilityLabel("Settings")
                    }
                }
            }
            .sheet(item: $showSocialModal) { modalType in
                SocialListModal(type: modalType)
                    .presentationDetents([.medium, .large])
            }
            .sheet(isPresented: $showThemeSettings) {
                ThemeSettingsSheet()
                    .presentationDetents([.medium])
            }
            .sheet(isPresented: $showNotifications) {
                NotificationsSheet()
                    .presentationDetents([.medium, .large])
            }
            .sheet(isPresented: $showSearch) {
                ProfileSearchSheet()
                    .presentationDetents([.medium, .large])
            }
        }
        .task {
            await viewModel.loadProfile()
        }
    }

    private func generateMockActiveDays() -> [Int] {
        // Generate ~45 active days spread across 52 weeks
        var indices: [Int] = []
        for week in 0..<52 {
            let daysActive = week > 40 ? Int.random(in: 2...5) : Int.random(in: 0...3)
            for _ in 0..<daysActive {
                let day = Int.random(in: 0..<7)
                indices.append(week * 7 + day)
            }
        }
        return Array(Set(indices))
    }
}

// MARK: - Theme Settings Sheet

struct ThemeSettingsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("aceColorScheme") private var colorSchemeRaw: String = "dark"

    private var isDark: Bool {
        colorSchemeRaw == "dark"
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("Appearance")
                    .font(.aceDisplay(22))
                    .foregroundColor(.acePrimary)
                    .padding(.top, 8)

                HStack(spacing: 16) {
                    // Light mode option
                    Button {
                        colorSchemeRaw = "light"
                    } label: {
                        VStack(spacing: 10) {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(hex: "F2EDE4"))
                                .frame(height: 80)
                                .overlay(
                                    Image(systemName: "sun.max.fill")
                                        .font(.system(size: 24))
                                        .foregroundColor(Color(hex: "0F0D0B"))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(!isDark ? Color.acePremium : Color.clear, lineWidth: 2)
                                )
                            Text("Light")
                                .font(.aceBody(14, weight: !isDark ? .semibold : .regular))
                                .foregroundColor(!isDark ? .acePremium : .aceSecondary)
                        }
                    }

                    // Dark mode option
                    Button {
                        colorSchemeRaw = "dark"
                    } label: {
                        VStack(spacing: 10) {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(hex: "0F0D0B"))
                                .frame(height: 80)
                                .overlay(
                                    Image(systemName: "moon.fill")
                                        .font(.system(size: 24))
                                        .foregroundColor(Color(hex: "F2EDE4"))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(isDark ? Color.acePremium : Color.clear, lineWidth: 2)
                                )
                            Text("Dark")
                                .font(.aceBody(14, weight: isDark ? .semibold : .regular))
                                .foregroundColor(isDark ? .acePremium : .aceSecondary)
                        }
                    }
                }
                .padding(.horizontal)

                Spacer()
            }
            .padding()
            .background(Color.aceBase)
            .navigationTitle("Appearance")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                        .foregroundColor(.acePremiumText)
                }
            }
        }
    }
}

// MARK: - Profile Search Sheet

private struct ProfileSearchSheet: View {
    @State private var searchText = ""
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.aceSecondary)
                    TextField("Search players, posts...", text: $searchText)
                        .font(.aceBody(15))
                        .foregroundColor(.acePrimary)
                }
                .padding(12)
                .background(Color.aceSurface)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .padding(.horizontal)

                Spacer()
            }
            .background(Color.aceBase)
            .navigationTitle("Search")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.aceSecondary)
                }
            }
        }
    }
}

// MARK: - Posts Grid (3-column image grid)

struct PostsGridView: View {
    private let columns = [
        GridItem(.flexible(), spacing: 4),
        GridItem(.flexible(), spacing: 4),
        GridItem(.flexible(), spacing: 4),
    ]

    private let mockImages = (1...9).map { "post-\($0)" }

    var body: some View {
        LazyVGrid(columns: columns, spacing: 4) {
            ForEach(Array(mockImages.enumerated()), id: \.element) { index, _ in
                AsyncImage(url: URL(string: "https://picsum.photos/seed/post\(index + 1)/200/200")) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.aceSurface)
                        .overlay(
                            Image(systemName: "photo")
                                .font(.system(size: 20))
                                .foregroundColor(.aceSecondary)
                        )
                }
                .aspectRatio(1, contentMode: .fill)
                .clipShape(RoundedRectangle(cornerRadius: 4))
            }
        }
        .padding(.horizontal)
    }
}

// MARK: - Records List (MediaFeedCard style)

struct RecordsListView: View {
    @State private var sessions: [LocalCVSession] = []

    var body: some View {
        LazyVStack(spacing: 12) {
            if sessions.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "tray")
                        .font(.system(size: 24))
                        .foregroundColor(.aceSecondary)
                    Text("No records yet")
                        .font(.aceBody(14))
                        .foregroundColor(.aceSecondary)
                }
                .padding(.vertical, 30)
            } else {
                ForEach(sessions, id: \.id) { session in
                    NavigationLink {
                        TrainingReportView(
                            session: session.toSessionCardData(),
                            cvSession: session
                        )
                    } label: {
                        RecordCard(session: session)
                    }
                    .buttonStyle(.plain)
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            deleteSession(session)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                    .padding(.horizontal)
                }
            }

            // View All Media button
            NavigationLink {
                MediaCenterView()
            } label: {
                HStack {
                    Image(systemName: "photo.stack")
                        .font(.system(size: 16))
                        .foregroundColor(.acePremium)
                    Text("View All Media")
                        .font(.aceBody(15, weight: .semibold))
                        .foregroundColor(.acePremiumText)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13))
                        .foregroundColor(.aceSecondary)
                }
                .padding(16)
                .aceCard()
                .padding(.horizontal)
            }
        }
        .frame(maxWidth: 768)
        .onAppear {
            sessions = CVPersistenceManager.shared.fetchSessions()
        }
        .onReceive(NotificationCenter.default.publisher(for: .cvSessionDidUpdate)) { _ in
            sessions = CVPersistenceManager.shared.fetchSessions()
        }
    }

    private func deleteSession(_ session: LocalCVSession) {
        CVPersistenceManager.shared.deleteSession(session)
        NotificationCenter.default.post(name: .cvSessionDidUpdate, object: nil)
        sessions.removeAll { $0.id == session.id }
    }
}

private struct RecordCard: View {
    let session: LocalCVSession

    private var dateString: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: session.startedAt)
    }

    private var durationString: String {
        guard let ended = session.endedAt else { return "In Progress" }
        let interval = ended.timeIntervalSince(session.startedAt)
        let h = Int(interval) / 3600
        let m = (Int(interval) % 3600) / 60
        return h > 0 ? "\(h)h \(m)m" : "\(m)m"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Header
            HStack {
                Text(dateString)
                    .font(.aceMono(12, weight: .medium))
                    .foregroundColor(.aceSecondary)
                    .textCase(.uppercase)
                    .tracking(1)
                Spacer()
                Text(durationString)
                    .font(.aceMono(12))
                    .foregroundColor(.aceSecondary)
                Text("·")
                    .foregroundColor(.aceSecondary)
                Text(session.mode)
                    .font(.aceMono(12))
                    .foregroundColor(.aceSecondary)
                    .textCase(.uppercase)
            }

            // Session Info
            HStack(spacing: 10) {
                Image(systemName: "figure.tennis")
                    .font(.system(size: 16))
                    .foregroundColor(.acePrimary)
                    .frame(width: 36, height: 36)
                    .background(Color.aceSurface)
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 2) {
                    Text(session.mode)
                        .font(.aceBody(14, weight: .medium))
                        .foregroundColor(.acePrimary)
                    HStack(spacing: 8) {
                        Label(session.modelVersion, systemImage: "cpu")
                    }
                    .font(.aceBody(11))
                    .foregroundColor(.aceSecondary)
                }

                Spacer()

                Text("\(session.totalStrokes) shots")
                    .font(.aceMono(13, weight: .semibold))
                    .foregroundColor(.acePremiumText)

                Image(systemName: "chevron.right")
                    .font(.system(size: 12))
                    .foregroundColor(.aceSecondary)
            }
        }
        .padding(14)
        .aceCard()
    }
}

// MARK: - Social List Modal

struct SocialListModal: View {
    let type: ProfileView.SocialModalType
    @Environment(\.dismiss) private var dismiss
    @State private var toggledUserIds: Set<String> = []

    private let mockUsers: [(id: String, name: String, ntrp: String, avatar: String)] = [
        ("u1", "David W.", "NTRP 4.5", "https://picsum.photos/seed/david/100/100"),
        ("u2", "Sarah J.", "NTRP 3.5", "https://picsum.photos/seed/sarah/100/100"),
        ("u3", "Coach Li", "NTRP 5.0", "https://picsum.photos/seed/li/100/100"),
        ("u4", "Mike R.", "NTRP 4.0", "https://picsum.photos/seed/mike/100/100"),
        ("u5", "Emily C.", "NTRP 3.0", "https://picsum.photos/seed/emily/100/100"),
    ]

    private func isToggled(_ userId: String) -> Bool {
        toggledUserIds.contains(userId)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 10) {
                    ForEach(mockUsers, id: \.id) { user in
                        HStack(spacing: 12) {
                            AsyncImage(url: URL(string: user.avatar)) { image in
                                image.resizable().scaledToFill()
                            } placeholder: {
                                Circle().fill(Color.aceSurface)
                            }
                            .frame(width: 44, height: 44)
                            .clipShape(Circle())

                            VStack(alignment: .leading, spacing: 2) {
                                Text(user.name)
                                    .font(.aceBody(15, weight: .medium))
                                    .foregroundColor(.acePrimary)
                                Text(user.ntrp)
                                    .font(.aceBody(13))
                                    .foregroundColor(.aceSecondary)
                            }

                            Spacer()

                            if type == .following || type == .friends {
                                Button {
                                    withAnimation {
                                        if toggledUserIds.contains(user.id) { toggledUserIds.remove(user.id) }
                                        else { toggledUserIds.insert(user.id) }
                                    }
                                } label: {
                                    let removed = isToggled(user.id)
                                    Text(removed ? (type == .friends ? "Removed" : "Follow") : (type == .friends ? "Friend" : "Following"))
                                        .font(.aceBody(12, weight: removed ? .semibold : .medium))
                                        .foregroundColor(removed ? .aceBlack : .aceSecondary)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(removed ? Color.acePremium : Color.aceSurface)
                                        .clipShape(Capsule())
                                }
                            } else {
                                Button {
                                    withAnimation {
                                        if toggledUserIds.contains(user.id) { toggledUserIds.remove(user.id) }
                                        else { toggledUserIds.insert(user.id) }
                                    }
                                } label: {
                                    let followed = isToggled(user.id)
                                    Text(followed ? "Following" : "Follow")
                                        .font(.aceBody(12, weight: .semibold))
                                        .foregroundColor(followed ? .aceSecondary : .aceBlack)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(followed ? Color.aceSurface : Color.acePremium)
                                        .clipShape(Capsule())
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .frame(maxWidth: 768)
                .padding(.vertical)
            }
            .background(Color.aceBase)
            .navigationTitle(type.rawValue.capitalized)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                        .foregroundColor(.acePremiumText)
                }
            }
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
                HStack(spacing: 4) {
                    Text("Manage")
                        .font(.aceBody(12))
                        .foregroundColor(.aceSecondary)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 10))
                        .foregroundColor(.aceSecondary)
                }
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
