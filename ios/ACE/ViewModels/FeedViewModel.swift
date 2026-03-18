import SwiftUI

@MainActor
final class FeedViewModel: ObservableObject {
    @Published var posts: [FeedPost] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    func loadPosts() async {
        isLoading = true
        do {
            posts = try await DataService.shared.getFeedPosts()
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    func toggleLike(postId: String) {
        guard let index = posts.firstIndex(where: { $0.id == postId }) else { return }
        posts[index].likes += 1
    }

    func refresh() async {
        await loadPosts()
    }
}
