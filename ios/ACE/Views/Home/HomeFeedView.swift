import SwiftUI

struct HomeFeedView: View {
    @StateObject private var viewModel = FeedViewModel()
    @State private var selectedFeedTab: FeedTab = .forYou
    @State private var showNotifications = false

    enum FeedTab: String, CaseIterable {
        case following = "Following"
        case forYou = "For You"
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 16) {
                    // Header
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Good Morning")
                                .font(.aceBody(14))
                                .foregroundColor(.aceSecondary)
                            Text("Michael")
                                .font(.aceDisplay(28))
                                .foregroundColor(.acePrimary)
                        }
                        Spacer()
                        Button {
                            showNotifications = true
                        } label: {
                            ZStack(alignment: .topTrailing) {
                                Circle()
                                    .fill(Color.aceSurface)
                                    .frame(width: 44, height: 44)
                                    .overlay(
                                        Image(systemName: "bell")
                                            .foregroundColor(.acePrimary)
                                    )
                                Circle()
                                    .fill(Color.aceError)
                                    .frame(width: 8, height: 8)
                                    .offset(x: -2, y: 2)
                            }
                        }
                        .accessibilityLabel("Notifications")
                    }
                    .padding(.horizontal)
                    .padding(.top, 8)

                    // Feed Tab Selector (Following / For You)
                    HStack(spacing: 0) {
                        ForEach(FeedTab.allCases, id: \.self) { tab in
                            Button {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    selectedFeedTab = tab
                                }
                            } label: {
                                VStack(spacing: 6) {
                                    Text(tab.rawValue)
                                        .font(.aceBody(15, weight: selectedFeedTab == tab ? .semibold : .regular))
                                        .foregroundColor(selectedFeedTab == tab ? .acePrimary : .aceSecondary)
                                    Rectangle()
                                        .fill(selectedFeedTab == tab ? Color.acePremium : Color.clear)
                                        .frame(height: 2)
                                }
                                .frame(maxWidth: .infinity)
                            }
                        }
                    }
                    .padding(.horizontal)

                    // AI Highlight Hero Card
                    AIHighlightCard()
                        .padding(.horizontal)

                    // Feed Posts
                    if viewModel.isLoading {
                        ForEach(0..<3, id: \.self) { _ in
                            FeedPostPlaceholder()
                        }
                    } else {
                        ForEach(viewModel.posts, id: \.id) { post in
                            FeedPostCard(post: post) {
                                if let id = post.id {
                                    viewModel.toggleLike(postId: id)
                                }
                            }
                        }
                    }
                }
                .frame(maxWidth: 768)
                .padding(.bottom, 100)
            }
            .background(Color.aceBase)
            .refreshable {
                await viewModel.refresh()
            }
            .sheet(isPresented: $showNotifications) {
                NotificationsSheet()
                    .presentationDetents([.medium, .large])
            }
        }
        .task {
            await viewModel.loadPosts()
        }
    }
}

// MARK: - AI Highlight Hero Card

struct AIHighlightCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "sparkles")
                    .font(.system(size: 14))
                    .foregroundColor(.acePremium)
                Text("AI HIGHLIGHT")
                    .font(.aceBody(11, weight: .bold))
                    .foregroundColor(.acePremiumText)
                    .tracking(1)
                Spacer()
            }

            Text("Your backhand improved 12% this week")
                .font(.aceDisplay(22))
                .foregroundColor(.acePrimary)

            Text("Keep the momentum going — your cross-court consistency is at an all-time high.")
                .font(.aceBody(14))
                .foregroundColor(.aceSecondary)
                .lineSpacing(4)

            Button {
                NotificationCenter.default.post(name: .switchToRecordTab, object: nil)
            } label: {
                Text("GO FOR SWING")
                    .font(.aceBody(13, weight: .bold))
                    .foregroundColor(.aceBase)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(Color.acePremium)
                    .clipShape(Capsule())
            }
            .padding(.top, 4)
        }
        .padding(16)
        .background(
            ZStack {
                AsyncImage(url: URL(string: "https://picsum.photos/seed/tennis-court/800/400")) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    Color.aceSurface
                }
                .opacity(0.2)

                LinearGradient(
                    colors: [Color.acePremium.opacity(0.12), Color.aceAccent.opacity(0.08)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.acePremium.opacity(0.15), lineWidth: 1)
        )
    }
}

// MARK: - Feed Post Card

struct FeedPostCard: View {
    let post: FeedPost
    let onLike: () -> Void
    @State private var isFollowing = false
    @State private var isFriend = false
    @State private var showComments = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // User header
            HStack(spacing: 10) {
                AsyncImage(url: URL(string: post.user.avatar)) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    Circle().fill(Color.aceSurface)
                }
                .frame(width: 40, height: 40)
                .clipShape(Circle())

                VStack(alignment: .leading, spacing: 2) {
                    Text(post.user.name)
                        .font(.aceBody(15, weight: .semibold))
                        .foregroundColor(.acePrimary)
                    Text(post.user.level)
                        .font(.aceBody(12))
                        .foregroundColor(.aceSecondary)
                }

                Spacer()

                // Follow/Friend dropdown
                Menu {
                    Button {
                        withAnimation { isFollowing.toggle() }
                    } label: {
                        Label(isFollowing ? "Unfollow" : "Follow", systemImage: isFollowing ? "person.badge.minus" : "person.badge.plus")
                    }
                    Button {
                        withAnimation { isFriend.toggle() }
                    } label: {
                        Label(isFriend ? "Remove Friend" : "Add Friend", systemImage: isFriend ? "person.badge.minus" : "person.2")
                    }
                } label: {
                    Image(systemName: isFollowing ? "checkmark.circle.fill" : "plus.circle")
                        .font(.system(size: 20))
                        .foregroundColor(isFollowing ? .acePremium : .aceSecondary)
                }

                Text(post.time)
                    .font(.aceBody(12))
                    .foregroundColor(.aceSecondary)
            }

            // Content
            Text(post.content)
                .font(.aceBody(15))
                .foregroundColor(.acePrimary)
                .lineSpacing(4)

            // Image
            if !post.image.isEmpty {
                AsyncImage(url: URL(string: post.image)) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.aceSurface)
                        .aspectRatio(4/3, contentMode: .fill)
                }
                .aspectRatio(4/3, contentMode: .fill)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }

            // Actions
            HStack(spacing: 24) {
                Button(action: onLike) {
                    HStack(spacing: 4) {
                        Image(systemName: "heart")
                        Text("\(post.likes)")
                    }
                    .font(.aceBody(13))
                    .foregroundColor(.aceSecondary)
                }

                Button {
                    showComments = true
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "bubble.right")
                        Text("\(post.comments)")
                    }
                    .font(.aceBody(13))
                    .foregroundColor(.aceSecondary)
                }

                Spacer()

                ShareLink(item: post.content) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.aceBody(13))
                        .foregroundColor(.aceSecondary)
                }
            }
        }
        .padding(16)
        .aceCard()
        .padding(.horizontal)
        .sheet(isPresented: $showComments) {
            CommentsSheet(postAuthor: post.user.name, commentCount: post.comments)
                .presentationDetents([.medium, .large])
        }
    }
}

// MARK: - Comments Sheet

private struct CommentsSheet: View {
    let postAuthor: String
    let commentCount: Int
    @Environment(\.dismiss) private var dismiss
    @State private var newComment = ""

    private let mockComments: [(id: String, user: String, text: String, time: String)] = [
        ("c1", "David W.", "Great form! Your backhand is really improving.", "2h ago"),
        ("c2", "Sarah J.", "Nice shot! We should rally sometime.", "4h ago"),
        ("c3", "Coach Li", "Keep working on that follow-through.", "6h ago"),
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(mockComments, id: \.id) { comment in
                            HStack(alignment: .top, spacing: 10) {
                                Circle()
                                    .fill(Color.aceSurface)
                                    .frame(width: 32, height: 32)
                                    .overlay(
                                        Text(String(comment.user.prefix(1)))
                                            .font(.aceMono(12, weight: .bold))
                                            .foregroundColor(.acePrimary)
                                    )

                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text(comment.user)
                                            .font(.aceBody(14, weight: .semibold))
                                            .foregroundColor(.acePrimary)
                                        Spacer()
                                        Text(comment.time)
                                            .font(.aceBody(11))
                                            .foregroundColor(.aceSecondary)
                                    }
                                    Text(comment.text)
                                        .font(.aceBody(14))
                                        .foregroundColor(.acePrimary)
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    .frame(maxWidth: 768)
                    .padding(.vertical, 12)
                }

                // Comment input
                HStack(spacing: 10) {
                    TextField("Add a comment...", text: $newComment)
                        .font(.aceBody(14))
                        .foregroundColor(.acePrimary)
                        .padding(10)
                        .background(Color.aceSurface)
                        .clipShape(RoundedRectangle(cornerRadius: 20))

                    Button {
                        newComment = ""
                    } label: {
                        Image(systemName: "paperplane.fill")
                            .font(.system(size: 16))
                            .foregroundColor(newComment.isEmpty ? .aceSecondary : .acePremium)
                    }
                    .disabled(newComment.isEmpty)
                }
                .padding(.horizontal)
                .padding(.vertical, 8)
                .background(Color.aceBase)
            }
            .background(Color.aceBase)
            .navigationTitle("\(commentCount) Comments")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                        .foregroundColor(.acePremium)
                }
            }
        }
    }
}

// MARK: - Placeholder

struct FeedPostPlaceholder: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Circle().fill(Color.aceSurface.opacity(0.5)).frame(width: 40, height: 40)
                VStack(alignment: .leading, spacing: 4) {
                    RoundedRectangle(cornerRadius: 4).fill(Color.aceSurface.opacity(0.5)).frame(width: 100, height: 14)
                    RoundedRectangle(cornerRadius: 4).fill(Color.aceSurface.opacity(0.3)).frame(width: 60, height: 10)
                }
                Spacer()
            }
            RoundedRectangle(cornerRadius: 4).fill(Color.aceSurface.opacity(0.5)).frame(height: 14)
            RoundedRectangle(cornerRadius: 12).fill(Color.aceSurface.opacity(0.3)).frame(height: 200)
        }
        .padding(16)
        .aceCard()
        .padding(.horizontal)
        .redacted(reason: .placeholder)
    }
}
