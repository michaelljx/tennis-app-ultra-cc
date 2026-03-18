import SwiftUI

struct HomeFeedView: View {
    @StateObject private var viewModel = FeedViewModel()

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

// MARK: - Feed Post Card

struct FeedPostCard: View {
    let post: FeedPost
    let onLike: () -> Void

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
                        .frame(height: 200)
                }
                .frame(height: 200)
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
