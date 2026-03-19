import SwiftUI

struct AICompanionView: View {
    @Binding var isPresented: Bool
    @State private var messages: [AIMessage] = [MockData.aiGreeting]
    @State private var inputText = ""
    @State private var isTyping = false

    var body: some View {
        ZStack {
            // Backdrop
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture { isPresented = false }

            // Chat Panel
            VStack(spacing: 0) {
                // Handle
                RoundedRectangle(cornerRadius: 3)
                    .fill(Color.aceSecondary.opacity(0.5))
                    .frame(width: 40, height: 5)
                    .padding(.top, 10)

                // Header
                HStack {
                    Image(systemName: "sparkles")
                        .foregroundColor(.acePremium)
                    Text("AI Companion")
                        .font(.aceBody(17, weight: .semibold))
                        .foregroundColor(.acePrimary)
                    Spacer()
                    Button { isPresented = false } label: {
                        Image(systemName: "xmark")
                            .foregroundColor(.aceSecondary)
                            .frame(width: 32, height: 32)
                            .background(Color.aceSurface)
                            .clipShape(Circle())
                    }
                }
                .padding()

                Divider().background(Color.aceSurface)

                // Messages
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(messages) { message in
                                MessageBubble(message: message)
                                    .id(message.id)
                            }

                            if isTyping {
                                HStack(spacing: 4) {
                                    ForEach(0..<3, id: \.self) { i in
                                        Circle()
                                            .fill(Color.aceSecondary)
                                            .frame(width: 6, height: 6)
                                            .opacity(0.6)
                                    }
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 10)
                                .background(Color.aceSurface)
                                .clipShape(RoundedRectangle(cornerRadius: 16))
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal)
                            }
                        }
                        .frame(maxWidth: 768)
                        .padding(.vertical, 12)
                    }
                    .onChange(of: messages.count) { _, _ in
                        if let last = messages.last {
                            withAnimation {
                                proxy.scrollTo(last.id, anchor: .bottom)
                            }
                        }
                    }
                }

                Divider().background(Color.aceSurface)

                // Input Bar
                HStack(spacing: 12) {
                    TextField("Ask about your game...", text: $inputText)
                        .font(.aceBody(15))
                        .foregroundColor(.acePrimary)
                        .padding(12)
                        .background(Color.aceSurface)
                        .clipShape(RoundedRectangle(cornerRadius: 20))

                    Button {
                        sendMessage()
                    } label: {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.system(size: 32))
                            .foregroundColor(inputText.isEmpty ? .aceSecondary : .acePremium)
                    }
                    .disabled(inputText.isEmpty)
                }
                .padding()
            }
            .background(Color.aceBase)
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .padding(.top, 100)
            .ignoresSafeArea(edges: .bottom)
        }
    }

    private func sendMessage() {
        let userMessage = AIMessage(role: .user, content: inputText, timestamp: "Just now")
        messages.append(userMessage)
        let userText = inputText
        inputText = ""

        // Mock AI response
        isTyping = true
        Task {
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            let response = generateMockResponse(for: userText)
            let aiMessage = AIMessage(role: .ai, content: response, timestamp: "Just now")
            messages.append(aiMessage)
            isTyping = false
        }
    }

    private func generateMockResponse(for input: String) -> String {
        let responses = [
            "Based on your recent sessions, I'd recommend focusing on your serve placement. Your first serve accuracy has been trending up — let's capitalize on that momentum.",
            "Great question! Your forehand cross-court has been your strongest shot this week. Try incorporating more approach shots to put pressure on your opponents.",
            "I analyzed your last 5 sessions and noticed your footwork stability drops after the 45-minute mark. Consider adding interval training to build endurance.",
            "Your backhand slice has improved 15% this month! The key change seems to be your grip pressure — keep it relaxed through contact.",
        ]
        return responses.randomElement() ?? responses[0]
    }
}

// MARK: - Message Bubble

struct MessageBubble: View {
    let message: AIMessage

    var isUser: Bool { message.role == .user }

    var body: some View {
        HStack {
            if isUser { Spacer(minLength: 60) }

            VStack(alignment: isUser ? .trailing : .leading, spacing: 4) {
                Text(message.content)
                    .font(.aceBody(15))
                    .foregroundColor(isUser ? .aceBlack : .acePrimary)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(isUser ? Color.acePremium : Color.aceSurface)
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                if let timestamp = message.timestamp {
                    Text(timestamp)
                        .font(.aceBody(11))
                        .foregroundColor(.aceSecondary)
                }
            }

            if !isUser { Spacer(minLength: 60) }
        }
        .padding(.horizontal)
    }
}
