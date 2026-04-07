import SwiftUI

struct AnalysisView: View {
    @State private var selectedTab: GalleryTab = .videos
    @State private var showRecord = false
    @State private var showUpload = false

    enum GalleryTab: String, CaseIterable {
        case videos = "Videos"
        case photos = "Photos"
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    HStack {
                        Text("Analysis")
                            .font(.aceDisplay(28))
                            .foregroundColor(.acePrimary)
                        Spacer()
                    }
                    .padding(.horizontal)

                    // Record Card — Primary CTA
                    Button {
                        showRecord = true
                    } label: {
                        VStack(spacing: 12) {
                            Image(systemName: "video.fill")
                                .font(.system(size: 32))
                                .foregroundColor(.acePrimary)
                            Text("Record")
                                .font(.aceDisplay(24))
                                .foregroundColor(.acePrimary)
                            Text("Start a new recording session")
                                .font(.aceBody(14))
                                .foregroundColor(.aceSecondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 40)
                        .background(
                            LinearGradient(
                                colors: [Color.acePremium.opacity(0.15), Color.aceAccent.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 24))
                        .overlay(
                            RoundedRectangle(cornerRadius: 24)
                                .stroke(Color.acePrimary.opacity(0.05), lineWidth: 1)
                        )
                    }
                    .padding(.horizontal)

                    // Secondary Actions Grid
                    HStack(spacing: 12) {
                        // Upload
                        Button {
                            showUpload = true
                        } label: {
                            VStack(spacing: 8) {
                                Image(systemName: "arrow.up.circle")
                                    .font(.system(size: 24))
                                    .foregroundColor(.aceAccent)
                                Text("Upload")
                                    .font(.aceBody(15, weight: .semibold))
                                    .foregroundColor(.acePrimary)
                                Text("Import video")
                                    .font(.aceBody(12))
                                    .foregroundColor(.aceSecondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 24)
                            .aceCard()
                        }

                        // Analyze Past
                        NavigationLink {
                            DataCenterView()
                        } label: {
                            VStack(spacing: 8) {
                                Image(systemName: "chart.line.uptrend.xyaxis")
                                    .font(.system(size: 24))
                                    .foregroundColor(.acePremiumText)
                                Text("Analyze")
                                    .font(.aceBody(15, weight: .semibold))
                                    .foregroundColor(.acePrimary)
                                Text("Past sessions")
                                    .font(.aceBody(12))
                                    .foregroundColor(.aceSecondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 24)
                            .aceCard()
                        }
                    }
                    .padding(.horizontal)

                    // Gallery Section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Gallery")
                            .font(.aceDisplay(22))
                            .foregroundColor(.acePrimary)
                            .padding(.horizontal)

                        // Tab Selector
                        HStack(spacing: 8) {
                            ForEach(GalleryTab.allCases, id: \.self) { tab in
                                SortChip(
                                    label: tab.rawValue,
                                    isSelected: selectedTab == tab
                                ) {
                                    selectedTab = tab
                                }
                            }
                        }
                        .padding(.horizontal)

                        // Gallery Content
                        if selectedTab == .videos {
                            VideoGallerySection()
                        } else {
                            PhotoGallerySection()
                        }
                    }
                }
                .padding(.bottom, 100)
            }
            .background(Color.aceBase)
            .fullScreenCover(isPresented: $showRecord) {
                CVRecordingView()
            }
            .sheet(isPresented: $showUpload) {
                UploadVideoView()
            }
        }
    }
}

// MARK: - Video Gallery

private struct VideoGallerySection: View {
    @State private var groupedSessions: [(date: String, sessions: [LocalCVSession])] = []

    var body: some View {
        LazyVStack(spacing: 16) {
            if groupedSessions.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "video.slash")
                        .font(.system(size: 32))
                        .foregroundColor(.aceSecondary)
                    Text("No recordings yet")
                        .font(.aceBody(15))
                        .foregroundColor(.aceSecondary)
                    Text("Start a recording session to see your videos here")
                        .font(.aceBody(13))
                        .foregroundColor(.aceSecondary.opacity(0.7))
                        .multilineTextAlignment(.center)
                }
                .padding(.vertical, 40)
            } else {
                ForEach(groupedSessions, id: \.date) { group in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(group.date)
                            .font(.aceBody(13, weight: .medium))
                            .foregroundColor(.aceSecondary)
                            .padding(.horizontal)

                        ForEach(group.sessions, id: \.id) { session in
                            NavigationLink {
                                TrainingReportView(
                                    session: session.toSessionCardData(),
                                    cvSession: session
                                )
                            } label: {
                                SessionVideoCard(session: session)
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
                }
            }
        }
        .frame(maxWidth: 768)
        .onAppear { loadSessions() }
        .onReceive(NotificationCenter.default.publisher(for: .cvSessionDidUpdate)) { _ in
            loadSessions()
        }
    }

    private func deleteSession(_ session: LocalCVSession) {
        CVPersistenceManager.shared.deleteSession(session)
        NotificationCenter.default.post(name: .cvSessionDidUpdate, object: nil)
        loadSessions()
    }

    private func loadSessions() {
        let sessions = CVPersistenceManager.shared.fetchSessions()
        let formatter = DateFormatter()
        formatter.doesRelativeDateFormatting = true
        formatter.dateStyle = .medium
        formatter.timeStyle = .none

        let grouped = Dictionary(grouping: sessions) { session in
            formatter.string(from: session.startedAt)
        }
        groupedSessions = grouped
            .sorted { ($0.value.first?.startedAt ?? .distantPast) > ($1.value.first?.startedAt ?? .distantPast) }
            .map { (date: $0.key, sessions: $0.value) }
    }
}

private struct SessionVideoCard: View {
    let session: LocalCVSession

    private var timeString: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: session.startedAt)
    }

    private var durationString: String {
        guard let ended = session.endedAt else { return "--:--" }
        let interval = ended.timeIntervalSince(session.startedAt)
        let h = Int(interval) / 3600
        let m = (Int(interval) % 3600) / 60
        let s = Int(interval) % 60
        return String(format: "%d:%02d:%02d", h, m, s)
    }

    private func countStroke(_ type: StrokeType) -> Int {
        session.strokes.filter { $0.strokeType == type.rawValue }.count
    }

    var body: some View {
        HStack(spacing: 12) {
            ZStack(alignment: .bottomTrailing) {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.aceSurface)
                    .frame(width: 96, height: 96)
                    .overlay(
                        Image(systemName: "figure.tennis")
                            .font(.system(size: 28))
                            .foregroundColor(.acePrimary.opacity(0.4))
                    )

                Text(durationString)
                    .font(.aceMono(10, weight: .medium))
                    .foregroundColor(.aceBase)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.acePrimary.opacity(0.8))
                    .clipShape(Capsule())
                    .padding(4)
            }

            VStack(spacing: 6) {
                HStack {
                    Text(timeString)
                        .font(.aceMono(13, weight: .medium))
                        .foregroundColor(.acePrimary)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12))
                        .foregroundColor(.aceSecondary)
                }

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 6) {
                    VideoStatCell(label: "Strokes", value: "\(session.totalStrokes)", icon: "figure.tennis")
                    VideoStatCell(label: "Type", value: session.mode, icon: "tag")
                    VideoStatCell(label: "FH", value: "\(countStroke(.forehand))", icon: "arrow.right")
                    VideoStatCell(label: "BH", value: "\(countStroke(.backhand))", icon: "arrow.left")
                }
            }
        }
        .padding(12)
        .aceCard()
    }
}

private struct VideoStatCell: View {
    let label: String
    let value: String
    let icon: String

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 10))
                .foregroundColor(.aceAccent)
            Text(value)
                .font(.aceMono(12, weight: .semibold))
                .foregroundColor(.acePrimary)
            Text(label)
                .font(.aceBody(10))
                .foregroundColor(.aceSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Photo Gallery

private struct PhotoGallerySection: View {
    private let mockPhotos: [(id: String, title: String, time: String, thumbnail: String)] = [
        ("p1", "Court warmup", "10:30 AM", "https://picsum.photos/seed/tennis-p1/400/400"),
        ("p2", "Backhand drill", "10:45 AM", "https://picsum.photos/seed/tennis-p2/400/400"),
        ("p3", "Rally session", "11:00 AM", "https://picsum.photos/seed/tennis-p3/400/400"),
        ("p4", "Serve practice", "2:15 PM", "https://picsum.photos/seed/tennis-p4/400/400"),
        ("p5", "Match point", "2:30 PM", "https://picsum.photos/seed/tennis-p5/400/400"),
        ("p6", "Post-match", "3:00 PM", "https://picsum.photos/seed/tennis-p6/400/400"),
    ]

    let columns = [
        GridItem(.flexible(), spacing: 8),
        GridItem(.flexible(), spacing: 8),
    ]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 8) {
            ForEach(mockPhotos, id: \.id) { photo in
                VStack(alignment: .leading, spacing: 4) {
                    ZStack(alignment: .bottomTrailing) {
                        AsyncImage(url: URL(string: photo.thumbnail)) { image in
                            image.resizable().scaledToFill()
                        } placeholder: {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.aceSurface)
                        }
                        .aspectRatio(1, contentMode: .fill)
                        .clipped()
                        .clipShape(RoundedRectangle(cornerRadius: 12))

                        // Time badge
                        Text(photo.time)
                            .font(.aceMono(10, weight: .medium))
                            .foregroundColor(.aceBase)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.acePrimary.opacity(0.8))
                            .clipShape(Capsule())
                            .padding(6)
                    }

                    Text(photo.title)
                        .font(.aceBody(12, weight: .medium))
                        .foregroundColor(.acePrimary)
                        .lineLimit(1)
                }
            }
        }
        .padding(.horizontal)
    }
}
