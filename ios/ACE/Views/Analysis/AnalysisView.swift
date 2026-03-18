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
                        Button {
                            // TODO: Navigate to past sessions
                        } label: {
                            VStack(spacing: 8) {
                                Image(systemName: "chart.line.uptrend.xyaxis")
                                    .font(.system(size: 24))
                                    .foregroundColor(.acePremium)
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
                CameraCaptureView()
            }
            .sheet(isPresented: $showUpload) {
                UploadVideoView()
            }
        }
    }
}

// MARK: - Video Gallery

private struct VideoGallerySection: View {
    private let mockVideos: [(date: String, videos: [(id: String, time: String, clips: Int, rally: Int, over5: Int, perfect: Int)])] = [
        ("Today", [
            ("v1", "10:30 AM", 8, 32, 5, 12),
            ("v2", "2:15 PM", 5, 18, 3, 8),
        ]),
        ("Yesterday", [
            ("v3", "4:00 PM", 12, 45, 8, 18),
        ]),
    ]

    var body: some View {
        LazyVStack(spacing: 16) {
            ForEach(mockVideos, id: \.date) { group in
                VStack(alignment: .leading, spacing: 8) {
                    Text(group.date)
                        .font(.aceBody(13, weight: .medium))
                        .foregroundColor(.aceSecondary)
                        .padding(.horizontal)

                    ForEach(group.videos, id: \.id) { video in
                        HStack(spacing: 12) {
                            // Thumbnail
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.aceSurface)
                                .frame(width: 80, height: 60)
                                .overlay(
                                    Image(systemName: "play.circle.fill")
                                        .font(.system(size: 24))
                                        .foregroundColor(.acePrimary.opacity(0.7))
                                )

                            VStack(alignment: .leading, spacing: 4) {
                                Text(video.time)
                                    .font(.aceMono(14, weight: .medium))
                                    .foregroundColor(.acePrimary)
                                HStack(spacing: 12) {
                                    Label("\(video.clips)", systemImage: "film")
                                    Label("\(video.rally)", systemImage: "arrow.triangle.2.circlepath")
                                    Label("\(video.perfect)", systemImage: "star.fill")
                                }
                                .font(.aceBody(11))
                                .foregroundColor(.aceSecondary)
                            }

                            Spacer()

                            Image(systemName: "chevron.right")
                                .font(.system(size: 12))
                                .foregroundColor(.aceSecondary)
                        }
                        .padding(12)
                        .aceCard()
                        .padding(.horizontal)
                    }
                }
            }
        }
    }
}

// MARK: - Photo Gallery

private struct PhotoGallerySection: View {
    private let mockPhotos = (1...6).map { "photo-\($0)" }

    let columns = [
        GridItem(.flexible(), spacing: 8),
        GridItem(.flexible(), spacing: 8),
    ]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 8) {
            ForEach(mockPhotos, id: \.self) { photo in
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.aceSurface)
                    .aspectRatio(1, contentMode: .fit)
                    .overlay(
                        Image(systemName: "photo")
                            .font(.system(size: 24))
                            .foregroundColor(.aceSecondary)
                    )
            }
        }
        .padding(.horizontal)
    }
}
