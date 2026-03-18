import SwiftUI
import AuthenticationServices

// ============================================================
// Auth ViewModel — ACE Tennis App
// Handles Sign In with Apple + Supabase Auth
// ============================================================

@MainActor
final class AuthViewModel: ObservableObject {
    @Published var isAuthenticated = false
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var currentUser: UserProfile?

    init() {
        // In mock mode, auto-check for existing session
        if AppConfig.useMock {
            // Start unauthenticated, user must tap sign in
        } else {
            Task { await checkExistingSession() }
        }
    }

    // MARK: - Sign In with Apple (Mock)

    func signInWithApple() async {
        isLoading = true
        errorMessage = nil

        if AppConfig.useMock {
            // Simulate auth delay
            try? await Task.sleep(nanoseconds: 800_000_000)
            currentUser = MockData.currentUser
            isAuthenticated = true
            isLoading = false
            return
        }

        // Real Apple Sign-In would use ASAuthorizationController
        // then pass the identity token to Supabase
        // supabase.auth.signInWithIdToken(...)
        isLoading = false
    }

    /// Handle the ASAuthorization result for real Apple Sign-In
    func handleAppleSignIn(result: Result<ASAuthorization, Error>) async {
        isLoading = true
        errorMessage = nil

        switch result {
        case .success(let authorization):
            guard let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential,
                  let identityTokenData = appleIDCredential.identityToken,
                  let identityToken = String(data: identityTokenData, encoding: .utf8) else {
                errorMessage = "Failed to get Apple ID credentials"
                isLoading = false
                return
            }

            if AppConfig.useMock {
                currentUser = MockData.currentUser
                isAuthenticated = true
                isLoading = false
                return
            }

            do {
                let client = SupabaseManager.shared.client
                try await client.auth.signInWithIdToken(
                    credentials: .init(
                        provider: .apple,
                        idToken: identityToken
                    )
                )
                currentUser = try await DataService.shared.getCurrentUser()
                isAuthenticated = true
            } catch {
                errorMessage = error.localizedDescription
            }

        case .failure(let error):
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    // MARK: - Sign Out

    func signOut() async {
        if !AppConfig.useMock {
            try? await SupabaseManager.shared.client.auth.signOut()
        }
        currentUser = nil
        isAuthenticated = false
    }

    // MARK: - Session Check

    private func checkExistingSession() async {
        do {
            let session = try await SupabaseManager.shared.client.auth.session
            if session.user.id.uuidString.isEmpty == false {
                currentUser = try await DataService.shared.getCurrentUser()
                isAuthenticated = true
            }
        } catch {
            // No existing session — stay on login
        }
    }
}
