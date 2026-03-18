import SwiftUI

struct AIFloatingButton: View {
    @Binding var showAICompanion: Bool

    var body: some View {
        Button {
            showAICompanion = true
        } label: {
            Image(systemName: "sparkles")
                .font(.system(size: 22, weight: .medium))
                .foregroundColor(.acePrimary)
                .frame(width: 56, height: 56)
                .background(Color.aceBlack)
                .clipShape(Circle())
                .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
                .overlay(
                    Circle()
                        .stroke(Color.acePremium.opacity(0.3), lineWidth: 1)
                )
        }
    }
}
