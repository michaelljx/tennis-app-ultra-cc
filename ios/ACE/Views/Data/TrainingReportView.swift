import SwiftUI
import Charts
import AVKit

struct TrainingReportView: View {
    let session: SessionCardData
    var cvSession: LocalCVSession? = nil
    @Environment(\.dismiss) private var dismiss
    @State private var showDeleteConfirmation = false

    // Mock report data (fallback when no cvSession)
    private let mockMetrics = ReportMetrics(duration: "1h 20m", swings: 342, calories: "580", distance: "4.2 km")
    private let performance = ReportPerformance(avgSpeed: "85 km/h", maxSpeed: "142 km/h", sweetSpot: "72%", consistency: "78%")

    private let mockShotDistribution: [(name: String, value: Int, color: Color)] = [
        ("Forehand", 142, .acePremium),
        ("Backhand", 98, .aceAccent),
        ("Serve", 62, .aceSuccess),
        ("Volley", 40, .aceSecondary),
    ]

    private let speedData: [(time: String, value: Int)] = [
        ("0m", 75), ("10m", 82), ("20m", 88), ("30m", 92),
        ("40m", 85), ("50m", 90), ("60m", 87), ("70m", 82), ("80m", 78),
    ]

    private let insights: [(title: String, description: String, icon: String)] = [
        ("Strong Serve Game", "First serve accuracy at 72%, above your average", "arrow.up.right"),
        ("Endurance Drop", "Performance decreased after 45 minutes — consider interval training", "exclamationmark.triangle"),
        ("Footwork Improved", "Lateral movement speed up 8% from last session", "figure.run"),
    ]

    // MARK: - Computed Real Data

    private var hasRealData: Bool { cvSession != nil && (cvSession?.totalStrokes ?? 0) > 0 }

    private var realMetrics: ReportMetrics? {
        guard let cv = cvSession else { return nil }
        let interval = cv.endedAt?.timeIntervalSince(cv.startedAt) ?? 0
        let m = Int(interval) / 60
        let s = Int(interval) % 60
        let durationStr = m > 0 ? "\(m)m \(s)s" : "\(s)s"
        let hoursPlayed = interval / 3600.0
        let caloriesVal = Int(round(7.3 * 70.0 * hoursPlayed * 1.05))
        let distance = String(format: "%.1f km", 2.5 * hoursPlayed)
        return ReportMetrics(
            duration: durationStr,
            swings: cv.totalStrokes,
            calories: "\(caloriesVal)",
            distance: distance
        )
    }

    private var realShotDistribution: [(name: String, value: Int, color: Color)]? {
        guard let cv = cvSession, !cv.strokes.isEmpty else { return nil }
        let colorMap: [String: Color] = [
            "forehand": .acePremium,
            "backhand": .aceAccent,
            "serve": .aceSuccess,
            "volley": .aceSecondary,
        ]
        var counts: [String: Int] = [:]
        for stroke in cv.strokes {
            counts[stroke.strokeType, default: 0] += 1
        }
        return counts.sorted { $0.value > $1.value }.compactMap { key, value in
            guard value > 0 else { return nil }
            return (name: key.capitalized, value: value, color: colorMap[key] ?? .aceSecondary)
        }
    }

    private var avgConfidence: Int {
        guard let cv = cvSession, !cv.strokes.isEmpty else { return 0 }
        let avg = cv.strokes.reduce(Float(0)) { $0 + $1.confidence } / Float(cv.strokes.count)
        return Int(avg * 100)
    }

    private var effectiveMetrics: ReportMetrics { realMetrics ?? mockMetrics }
    private var effectiveShotDistribution: [(name: String, value: Int, color: Color)] {
        realShotDistribution ?? mockShotDistribution
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Session Info Card
                HStack(spacing: 12) {
                    AsyncImage(url: URL(string: session.image)) { image in
                        image.resizable().scaledToFill()
                    } placeholder: {
                        RoundedRectangle(cornerRadius: 12).fill(Color.aceSurface)
                    }
                    .frame(width: 80, height: 60)
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                    VStack(alignment: .leading, spacing: 4) {
                        Text(session.type)
                            .font(.aceBody(16, weight: .semibold))
                            .foregroundColor(.acePrimary)
                        Text("\(session.date) · \(session.duration)")
                            .font(.aceBody(13))
                            .foregroundColor(.aceSecondary)
                    }

                    Spacer()

                    Text("\(session.score)")
                        .font(.aceMono(24, weight: .bold))
                        .foregroundColor(.aceBlack)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.aceAccent)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .padding(16)
                .aceCard()
                .padding(.horizontal)

                // Video Display Section
                VideoDisplaySection(session: session, videoFileURL: cvSession?.videoFileURL)
                    .padding(.horizontal)

                // Real data badge
                if hasRealData {
                    HStack(spacing: 6) {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 12))
                            .foregroundColor(.aceSuccess)
                        Text("CV Analysis")
                            .font(.aceMono(11, weight: .semibold))
                            .foregroundColor(.aceSuccess)
                        Text("·")
                            .foregroundColor(.aceSecondary)
                        Text(cvSession?.modelVersion ?? "")
                            .font(.aceMono(11))
                            .foregroundColor(.aceSecondary)
                        if avgConfidence > 0 {
                            Text("·")
                                .foregroundColor(.aceSecondary)
                            Text("\(avgConfidence)% conf")
                                .font(.aceMono(11))
                                .foregroundColor(.acePremiumText)
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.aceSuccess.opacity(0.1))
                    .clipShape(Capsule())
                }

                // Key Metrics
                LazyVGrid(columns: [
                    GridItem(.flexible(), spacing: 12),
                    GridItem(.flexible(), spacing: 12),
                ], spacing: 12) {
                    MetricCard(label: "Duration", value: effectiveMetrics.duration, icon: "clock")
                    MetricCard(label: "Swings", value: "\(effectiveMetrics.swings)", icon: "figure.tennis")
                    MetricCard(label: "Calories", value: effectiveMetrics.calories, icon: "flame")
                    MetricCard(label: "Distance", value: effectiveMetrics.distance, icon: "figure.run")
                }
                .padding(.horizontal)

                // Performance
                VStack(alignment: .leading, spacing: 12) {
                    Text("Performance")
                        .font(.aceBody(16, weight: .semibold))
                        .foregroundColor(.acePrimary)

                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible()),
                    ], spacing: 12) {
                        PerformanceStat(label: "Avg Speed", value: performance.avgSpeed)
                        PerformanceStat(label: "Max Speed", value: performance.maxSpeed)
                        PerformanceStat(label: "Sweet Spot", value: performance.sweetSpot)
                        PerformanceStat(label: "Consistency", value: performance.consistency)
                    }
                }
                .padding(16)
                .aceCard()
                .padding(.horizontal)

                // Stroke Breakdown (real CV data)
                if hasRealData, let dist = realShotDistribution, !dist.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Stroke Breakdown")
                            .font(.aceBody(16, weight: .semibold))
                            .foregroundColor(.acePrimary)

                        ForEach(dist, id: \.name) { item in
                            HStack(spacing: 10) {
                                Text(item.name)
                                    .font(.aceBody(14))
                                    .foregroundColor(.acePrimary)
                                    .frame(width: 80, alignment: .leading)
                                GeometryReader { geo in
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(item.color.opacity(0.2))
                                        .overlay(alignment: .leading) {
                                            RoundedRectangle(cornerRadius: 4)
                                                .fill(item.color)
                                                .frame(width: geo.size.width * CGFloat(item.value) / CGFloat(max(effectiveMetrics.swings, 1)))
                                        }
                                }
                                .frame(height: 8)
                                Text("\(item.value)")
                                    .font(.aceMono(13, weight: .semibold))
                                    .foregroundColor(.aceSecondary)
                                    .frame(width: 28, alignment: .trailing)
                            }
                        }
                    }
                    .padding(16)
                    .aceCard()
                    .padding(.horizontal)
                }

                // Shot Distribution (chart)
                VStack(alignment: .leading, spacing: 12) {
                    Text("Shot Distribution")
                        .font(.aceBody(16, weight: .semibold))
                        .foregroundColor(.acePrimary)

                    Chart(effectiveShotDistribution, id: \.name) { item in
                        BarMark(
                            x: .value("Count", item.value),
                            y: .value("Type", item.name)
                        )
                        .foregroundStyle(item.color)
                        .cornerRadius(4)
                    }
                    .frame(height: 140)
                    .chartXAxis {
                        AxisMarks { _ in
                            AxisValueLabel()
                                .foregroundStyle(Color.aceSecondary)
                        }
                    }
                    .chartYAxis {
                        AxisMarks { _ in
                            AxisValueLabel()
                                .foregroundStyle(Color.aceSecondary)
                        }
                    }
                }
                .padding(16)
                .aceCard()
                .padding(.horizontal)

                // Speed Over Time
                VStack(alignment: .leading, spacing: 12) {
                    Text("Speed Over Time")
                        .font(.aceBody(16, weight: .semibold))
                        .foregroundColor(.acePrimary)

                    Chart(speedData, id: \.time) { point in
                        AreaMark(
                            x: .value("Time", point.time),
                            y: .value("Speed", point.value)
                        )
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color.acePremium.opacity(0.3), Color.acePremium.opacity(0.05)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )

                        LineMark(
                            x: .value("Time", point.time),
                            y: .value("Speed", point.value)
                        )
                        .foregroundStyle(Color.acePremium)
                    }
                    .frame(height: 160)
                    .chartYScale(domain: 60...100)
                    .chartXAxis {
                        AxisMarks { _ in
                            AxisValueLabel()
                                .foregroundStyle(Color.aceSecondary)
                        }
                    }
                    .chartYAxis {
                        AxisMarks { _ in
                            AxisValueLabel()
                                .foregroundStyle(Color.aceSecondary)
                            AxisGridLine()
                                .foregroundStyle(Color.aceSurface)
                        }
                    }
                }
                .padding(16)
                .aceCard()
                .padding(.horizontal)

                // Physical Condition Section
                PhysicalConditionSection()
                    .padding(.horizontal)

                // Recovery Suggestions
                RecoverySuggestionsSection()

                // Insights
                VStack(alignment: .leading, spacing: 12) {
                    Text("Session Insights")
                        .font(.aceDisplay(20))
                        .foregroundColor(.acePrimary)
                        .padding(.horizontal)

                    ForEach(insights, id: \.title) { insight in
                        HStack(spacing: 12) {
                            Image(systemName: insight.icon)
                                .font(.system(size: 16))
                                .foregroundColor(.acePremiumText)
                                .frame(width: 36, height: 36)
                                .background(Color.acePremium.opacity(0.15))
                                .clipShape(RoundedRectangle(cornerRadius: 10))

                            VStack(alignment: .leading, spacing: 2) {
                                Text(insight.title)
                                    .font(.aceBody(14, weight: .semibold))
                                    .foregroundColor(.acePrimary)
                                Text(insight.description)
                                    .font(.aceBody(13))
                                    .foregroundColor(.aceSecondary)
                            }
                        }
                        .padding(14)
                        .aceCard()
                        .padding(.horizontal)
                    }
                }
            }
            .padding(.bottom, 40)
        }
        .background(Color.aceBase)
        .navigationTitle("Session Report")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                HStack(spacing: 12) {
                    ShareLink(item: "ACE Session Report: \(session.type) — Score \(session.score)") {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 16))
                            .foregroundColor(.acePrimary)
                    }

                    if cvSession != nil {
                        Button {
                            showDeleteConfirmation = true
                        } label: {
                            Image(systemName: "trash")
                                .font(.system(size: 16))
                                .foregroundColor(.aceError)
                        }
                    }
                }
            }
        }
        .confirmationDialog(
            "Delete Session",
            isPresented: $showDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete", role: .destructive) {
                if let cv = cvSession {
                    CVPersistenceManager.shared.deleteSession(cv)
                    NotificationCenter.default.post(name: .cvSessionDidUpdate, object: nil)
                    dismiss()
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will permanently delete this session and all its stroke data.")
        }
    }
}

// MARK: - Video Display Section

private struct VideoDisplaySection: View {
    let session: SessionCardData
    var videoFileURL: URL? = nil
    @State private var showVideoPlayer = false

    private var hasVideo: Bool {
        guard let url = videoFileURL else { return false }
        return FileManager.default.fileExists(atPath: url.path)
    }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            RoundedRectangle(cornerRadius: 16)
                .fill(
                    LinearGradient(
                        colors: [Color.acePremium.opacity(0.15), Color.aceAccent.opacity(0.1)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(height: 160)
                .overlay(
                    VStack(spacing: 8) {
                        Image(systemName: hasVideo ? "play.circle.fill" : "figure.tennis")
                            .font(.system(size: hasVideo ? 48 : 36))
                            .foregroundColor(hasVideo ? .white.opacity(0.9) : .acePrimary.opacity(0.4))
                            .shadow(color: hasVideo ? .black.opacity(0.3) : .clear, radius: 8)
                        if !hasVideo {
                            Text(session.type)
                                .font(.aceBody(14, weight: .medium))
                                .foregroundColor(.aceSecondary)
                        }
                    }
                )
                .onTapGesture {
                    if hasVideo { showVideoPlayer = true }
                }

            // Duration badge
            Text(session.duration)
                .font(.aceMono(11, weight: .semibold))
                .foregroundColor(.aceBase)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.acePrimary.opacity(0.8))
                .clipShape(RoundedRectangle(cornerRadius: 6))
                .padding(12)
        }
        .sheet(isPresented: $showVideoPlayer) {
            if let url = videoFileURL {
                VideoPlayer(player: AVPlayer(url: url))
                    .ignoresSafeArea()
            }
        }
    }
}

// MARK: - Physical Condition Section

private struct PhysicalConditionSection: View {
    private let zones = MockData.heartRateZones

    private func zoneColor(_ colorName: String) -> Color {
        switch colorName {
        case "aceSuccess": return .aceSuccess
        case "aceAccent": return .aceAccent
        case "acePremium": return .acePremium
        case "aceError": return .aceError
        default: return .aceSecondary
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Physical Condition")
                .font(.aceBody(16, weight: .semibold))
                .foregroundColor(.acePrimary)

            // Heart Rate Zones
            VStack(alignment: .leading, spacing: 10) {
                Text("Heart Rate Zones")
                    .font(.aceBody(13, weight: .medium))
                    .foregroundColor(.aceSecondary)

                ForEach(zones, id: \.name) { zone in
                    HStack(spacing: 10) {
                        Text(zone.name)
                            .font(.aceBody(12))
                            .foregroundColor(.acePrimary)
                            .frame(width: 100, alignment: .leading)

                        GeometryReader { geometry in
                            RoundedRectangle(cornerRadius: 4)
                                .fill(zoneColor(zone.color))
                                .frame(width: geometry.size.width * zone.percentage)
                        }
                        .frame(height: 8)

                        Text(zone.duration)
                            .font(.aceMono(11))
                            .foregroundColor(.aceSecondary)
                            .frame(width: 32, alignment: .trailing)
                    }
                }
            }

            // HR Stats
            HStack(spacing: 12) {
                VStack(spacing: 4) {
                    Text("142")
                        .font(.aceMono(20, weight: .bold))
                        .foregroundColor(.acePremiumText)
                    Text("Avg HR")
                        .font(.aceBody(11))
                        .foregroundColor(.aceSecondary)
                }
                .frame(maxWidth: .infinity)

                VStack(spacing: 4) {
                    Text("178")
                        .font(.aceMono(20, weight: .bold))
                        .foregroundColor(.aceError)
                    Text("Peak HR")
                        .font(.aceBody(11))
                        .foregroundColor(.aceSecondary)
                }
                .frame(maxWidth: .infinity)
            }

            // Calories & Volume Grid
            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: 12),
                GridItem(.flexible(), spacing: 12),
            ], spacing: 12) {
                VStack(spacing: 4) {
                    Image(systemName: "flame")
                        .font(.system(size: 16))
                        .foregroundColor(.aceAccent)
                    Text("580")
                        .font(.aceMono(16, weight: .bold))
                        .foregroundColor(.acePrimary)
                    Text("Calories")
                        .font(.aceBody(11))
                        .foregroundColor(.aceSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color.aceBase)
                .clipShape(RoundedRectangle(cornerRadius: 10))

                VStack(spacing: 4) {
                    Image(systemName: "waveform.path.ecg")
                        .font(.system(size: 16))
                        .foregroundColor(.aceAccent)
                    Text("4.2 km")
                        .font(.aceMono(16, weight: .bold))
                        .foregroundColor(.acePrimary)
                    Text("Volume")
                        .font(.aceBody(11))
                        .foregroundColor(.aceSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color.aceBase)
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
        .padding(16)
        .aceCard()
    }
}

// MARK: - Recovery Suggestions Section

private struct RecoverySuggestionsSection: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recovery Suggestions")
                .font(.aceDisplay(20))
                .foregroundColor(.acePrimary)
                .padding(.horizontal)

            ForEach(MockData.recoverySuggestions, id: \.self) { suggestion in
                HStack(spacing: 12) {
                    Image(systemName: "checkmark.circle")
                        .font(.system(size: 18))
                        .foregroundColor(.aceSuccess)

                    Text(suggestion)
                        .font(.aceBody(14))
                        .foregroundColor(.acePrimary)
                }
                .padding(14)
                .aceCard()
                .padding(.horizontal)
            }
        }
    }
}

// MARK: - Metric Card

private struct MetricCard: View {
    let label: String
    let value: String
    let icon: String

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(.aceAccent)
            Text(value)
                .font(.aceMono(16, weight: .bold))
                .foregroundColor(.acePrimary)
            Text(label)
                .font(.aceBody(11))
                .foregroundColor(.aceSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .aceCard()
    }
}

// MARK: - Performance Stat

private struct PerformanceStat: View {
    let label: String
    let value: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.aceMono(16, weight: .bold))
                .foregroundColor(.acePremiumText)
            Text(label)
                .font(.aceBody(11))
                .foregroundColor(.aceSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}
