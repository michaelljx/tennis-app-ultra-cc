import SwiftUI
import Charts

struct TrainingReportView: View {
    let session: SessionCardData

    // Mock report data
    private let metrics = ReportMetrics(duration: "1h 20m", swings: 342, calories: "580", distance: "4.2 km")
    private let performance = ReportPerformance(avgSpeed: "85 km/h", maxSpeed: "142 km/h", sweetSpot: "72%", consistency: "78%")

    private let shotDistribution: [(name: String, value: Int, color: Color)] = [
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

                // Key Metrics
                LazyVGrid(columns: [
                    GridItem(.flexible(), spacing: 12),
                    GridItem(.flexible(), spacing: 12),
                ], spacing: 12) {
                    MetricCard(label: "Duration", value: metrics.duration, icon: "clock")
                    MetricCard(label: "Swings", value: "\(metrics.swings)", icon: "figure.tennis")
                    MetricCard(label: "Calories", value: metrics.calories, icon: "flame")
                    MetricCard(label: "Distance", value: metrics.distance, icon: "figure.run")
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

                // Shot Distribution
                VStack(alignment: .leading, spacing: 12) {
                    Text("Shot Distribution")
                        .font(.aceBody(16, weight: .semibold))
                        .foregroundColor(.acePrimary)

                    Chart(shotDistribution, id: \.name) { item in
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
                                .foregroundColor(.acePremium)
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
                .foregroundColor(.acePremium)
            Text(label)
                .font(.aceBody(11))
                .foregroundColor(.aceSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}
