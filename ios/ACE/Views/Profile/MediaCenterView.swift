import SwiftUI

struct MediaCenterView: View {
    private let mockSessions: [(id: String, date: String, duration: String, type: String, shots: Int)] = [
        ("ms1", "Mar 18, 2026", "1h 20m", "Singles Match", 342),
        ("ms2", "Mar 16, 2026", "45m", "Training", 186),
        ("ms3", "Mar 14, 2026", "1h 45m", "Doubles Match", 428),
    ]

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(mockSessions, id: \.id) { session in
                    MediaFeedCard(
                        date: session.date,
                        duration: session.duration,
                        type: session.type,
                        shots: session.shots
                    )
                    .padding(.horizontal)
                }
            }
            .frame(maxWidth: 768)
            .padding(.vertical)
            .padding(.bottom, 40)
        }
        .background(Color.aceBase)
        .navigationTitle("Media Center")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Media Feed Card

struct MediaFeedCard: View {
    let date: String
    let duration: String
    let type: String
    let shots: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                Text(date)
                    .font(.aceMono(12, weight: .medium))
                    .foregroundColor(.aceSecondary)
                    .textCase(.uppercase)
                    .tracking(1)
                Spacer()
                Text(duration)
                    .font(.aceMono(12))
                    .foregroundColor(.aceSecondary)
                Text("·")
                    .foregroundColor(.aceSecondary)
                Text(type)
                    .font(.aceMono(12))
                    .foregroundColor(.aceSecondary)
                    .textCase(.uppercase)
            }

            // Player Info
            HStack(spacing: 10) {
                Text("ML")
                    .font(.aceMono(14, weight: .bold))
                    .foregroundColor(.acePrimary)
                    .frame(width: 40, height: 40)
                    .background(Color.aceSurface)
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 2) {
                    Text("Michael Liu")
                        .font(.aceBody(14, weight: .medium))
                        .foregroundColor(.acePrimary)
                    HStack(spacing: 12) {
                        Label("4.2 km", systemImage: "figure.run")
                        Label("580 cal", systemImage: "flame")
                    }
                    .font(.aceBody(11))
                    .foregroundColor(.aceSecondary)
                }

                Spacer()

                Text("\(shots) shots")
                    .font(.aceMono(14, weight: .semibold))
                    .foregroundColor(.acePremiumText)
            }

            // Video clips
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(0..<4, id: \.self) { i in
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.aceSurface)
                            .frame(width: 200, height: 120)
                            .overlay(
                                VStack(spacing: 4) {
                                    Image(systemName: "play.circle.fill")
                                        .font(.system(size: 28))
                                        .foregroundColor(.acePrimary.opacity(0.7))
                                    Text(i == 0 ? "Full Session" : "Clip \(i)")
                                        .font(.aceBody(11))
                                        .foregroundColor(.aceSecondary)
                                }
                            )
                    }
                }
            }

            // Photos row
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(0..<5, id: \.self) { _ in
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.aceSurface)
                            .frame(width: 100, height: 130)
                            .overlay(
                                Image(systemName: "photo")
                                    .font(.system(size: 16))
                                    .foregroundColor(.aceSecondary)
                            )
                    }
                }
            }

            // Engagement
            HStack(spacing: 16) {
                Label("24", systemImage: "heart")
                Label("8", systemImage: "bubble.right")
            }
            .font(.aceBody(13))
            .foregroundColor(.aceSecondary)
        }
        .padding(16)
        .aceCard()
    }
}
