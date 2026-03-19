import SwiftUI

struct HomeFeedView: View {
    @StateObject private var viewModel = FeedViewModel()
    @State private var selectedFeedTab: FeedTab = .forYou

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
                        Circle()
                            .fill(Color.aceSurface)
                            .frame(width: 44, height: 44)
                            .overlay(
                                Image(systemName: "bell")
                                    .foregroundColor(.acePrimary)
                            )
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
                .padding(.bottom, 100)
            }
            .background(Color.aceBase)
            .refreshable {
                await viewModel.refresh()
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
                    .font(.aceMono(11, weight: .bold))
                    .foregroundColor(.acePremium)
                    .tracking(1)
                Spacer()
            }

            Text("Your backhand improved 12% this week")
                .font(.aceDisplay(22))
                .foregroundColor(.acePrimary)

            Text("Keep the momentum going — your cross-court consistency is at an all-time high.")
                .font(.aceBody(14))
                .foregroundColor(.aceSecondary)

            Button {
                // CTA action
            } label: {
                Text("GO FOR SWING")
                    .font(.aceMono(13, weight: .bold))
                    .foregroundColor(.aceBlack)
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
    @State private var showFollowMenu = false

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
                        // Follow action
                    } label: {
                        Label("Follow", systemImage: "person.badge.plus")
                    }
                    Button {
                        // Friend request
                    } label: {
                        Label("Add Friend", systemImage: "person.2")
                    }
                } label: {
                    Image(systemName: "plus.circle")
                        .font(.system(size: 20))
                        .foregroundColor(.aceSecondary)
                }

                Text(post.time)
                    .font(.aceBody(12))
                    .foregroundColor(.aceSecondary)
            }

            // Content
            Text(post.content)
                .font(.aceBody(15))
                .foregroundColor(.acePrimary)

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

                HStack(spacing: 4) {
                    Image(systemName: "bubble.right")
                    Text("\(post.comments)")
                }
                .font(.aceBody(13))
                .foregroundColor(.aceSecondary)

                Spacer()

                Image(systemName: "square.and.arrow.up")
                    .font(.aceBody(13))
                    .foregroundColor(.aceSecondary)
            }
        }
        .padding(16)
        .aceCard()
        .padding(.horizontal)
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
