import SwiftUI
import AuthenticationServices

struct LoginView: View {
    @EnvironmentObject var authViewModel: AuthViewModel

    var body: some View {
        ZStack {
            Color.aceBase.ignoresSafeArea()

            VStack(spacing: 40) {
                Spacer()

                // Logo & Branding
                VStack(spacing: 16) {
                    Image(systemName: "tennisball.fill")
                        .font(.system(size: 64))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.acePremium, .aceAccent],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )

                    Text("ACE")
                        .font(.aceDisplay(48))
                        .foregroundColor(.acePrimary)
                        .tracking(-2)

                    Text("Your AI Tennis Companion")
                        .font(.aceBody(16))
                        .foregroundColor(.aceSecondary)
                }

                Spacer()

                // Sign In Button
                VStack(spacing: 16) {
                    if AppConfig.useMock {
                        // Mock mode: simple button
                        Button {
                            Task { await authViewModel.signInWithApple() }
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "apple.logo")
                                    .font(.system(size: 18, weight: .semibold))
                                Text("Sign in with Apple")
                                    .font(.aceBody(17, weight: .semibold))
                            }
                            .foregroundColor(.aceBlack)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(Color.acePrimary)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                        .disabled(authViewModel.isLoading)
                    } else {
                        // Real Sign in with Apple
                        SignInWithAppleButton(.signIn) { request in
                            request.requestedScopes = [.fullName, .email]
                        } onCompletion: { result in
                            Task { await authViewModel.handleAppleSignIn(result: result) }
                        }
                        .signInWithAppleButtonStyle(.white)
                        .frame(height: 54)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }

                    if authViewModel.isLoading {
                        ProgressView()
                            .tint(.acePremium)
                    }

                    if let error = authViewModel.errorMessage {
                        Text(error)
                            .font(.aceBody(13))
                            .foregroundColor(.aceError)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(.horizontal, 32)

                // Footer
                Text("By continuing, you agree to our Terms of Service")
                    .font(.aceBody(12))
                    .foregroundColor(.aceSecondary)
                    .padding(.bottom, 16)
            }
        }
    }
}
