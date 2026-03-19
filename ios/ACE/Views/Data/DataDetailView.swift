import SwiftUI
import Charts

struct DataDetailView: View {
    @State private var selectedRange: DataRange = .week

    // Mock data
    private let totalDuration = "6h 15m"
    private let totalSwings = 1035
    private let totalCalories = "2,840"
    private let avgHeartRate = "142 bpm"

    private let swingSummary: [(name: String, value: Int, color: Color)] = [
        ("Forehand", 420, .acePremium),
        ("Backhand", 310, .aceAccent),
        ("Serve", 180, .aceSuccess),
        ("Volley", 125, .aceSecondary),
    ]

    private let personalRecords: [(label: String, value: String, date: String)] = [
        ("Longest Rally", "45 shots", "Mar 16"),
        ("Top Speed", "142 km/h", "Mar 14"),
        ("Best Session", "92 score", "Mar 16"),
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                DataDetailRangeSelector(selectedRange: $selectedRange)
                DataDetailStatsGrid(
                    totalDuration: totalDuration,
                    totalSwings: totalSwings,
                    totalCalories: totalCalories,
                    avgHeartRate: avgHeartRate
                )
                DataDetailDistributionChart(swingSummary: swingSummary)
                DataDetailStabilityTrend()
                DataDetailPersonalRecords(personalRecords: personalRecords)
                DataDetailShotDetails(swingSummary: swingSummary)
            }
            .padding(.bottom, 40)
        }
        .background(Color.aceBase)
        .navigationTitle("This Week")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                ShareLink(item: "ACE Weekly Data — \(totalSwings) swings, \(totalDuration) total") {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 16))
                        .foregroundColor(.acePrimary)
                }
            }
        }
    }
}

// MARK: - Range Selector

private struct DataDetailRangeSelector: View {
    @Binding var selectedRange: DataRange

    var body: some View {
        HStack(spacing: 8) {
            ForEach([DataRange.week, .month, .year], id: \.self) { range in
                SortChip(
                    label: range.rawValue.capitalized,
                    isSelected: selectedRange == range
                ) {
                    selectedRange = range
                }
            }
        }
        .padding(.horizontal)
    }
}

// MARK: - Stats Grid

private struct DataDetailStatsGrid: View {
    let totalDuration: String
    let totalSwings: Int
    let totalCalories: String
    let avgHeartRate: String

    var body: some View {
        LazyVGrid(columns: [
            GridItem(.flexible(), spacing: 12),
            GridItem(.flexible(), spacing: 12),
        ], spacing: 12) {
            DetailStatCard(label: "Duration", value: totalDuration, icon: "clock")
            DetailStatCard(label: "Swings", value: "\(totalSwings)", icon: "figure.tennis")
            DetailStatCard(label: "Calories", value: totalCalories, icon: "flame")
            DetailStatCard(label: "Avg HR", value: avgHeartRate, icon: "heart.fill")
        }
        .padding(.horizontal)
    }
}

// MARK: - Distribution Chart

private struct DataDetailDistributionChart: View {
    let swingSummary: [(name: String, value: Int, color: Color)]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Swing Distribution")
                .font(.aceBody(16, weight: .semibold))
                .foregroundColor(.acePrimary)

            Chart(swingSummary, id: \.name) { item in
                BarMark(
                    x: .value("Count", item.value),
                    y: .value("Type", item.name)
                )
                .foregroundStyle(item.color)
                .cornerRadius(4)
            }
            .frame(height: 160)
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
    }
}

// MARK: - Stability Trend

private struct DataDetailStabilityTrend: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Stability Trend")
                .font(.aceBody(16, weight: .semibold))
                .foregroundColor(.acePrimary)

            StabilityChart()

            // Legend
            HStack(spacing: 16) {
                HStack(spacing: 4) {
                    Circle().fill(Color.acePremium).frame(width: 8, height: 8)
                    Text("Shot Stability")
                        .font(.aceBody(11))
                        .foregroundColor(.aceSecondary)
                }
                HStack(spacing: 4) {
                    Circle().fill(Color.aceAccent).frame(width: 8, height: 8)
                    Text("Footwork Stability")
                        .font(.aceBody(11))
                        .foregroundColor(.aceSecondary)
                }
            }
        }
        .padding(16)
        .aceCard()
        .padding(.horizontal)
    }
}

private struct StabilityChart: View {
    private var chartData: [WeeklyChartDataPoint] {
        MockData.weeklyChartData.filter { $0.shotStability != nil }
    }

    var body: some View {
        Chart {
            ForEach(chartData) { point in
                LineMark(
                    x: .value("Day", point.day),
                    y: .value("Shot", point.shotStability ?? 0)
                )
                .foregroundStyle(Color.acePremium)
                .symbol(Circle())
            }
            ForEach(chartData.filter { $0.footworkStability != nil }) { point in
                LineMark(
                    x: .value("Day", point.day),
                    y: .value("Footwork", point.footworkStability ?? 0)
                )
                .foregroundStyle(Color.aceAccent)
                .symbol(.triangle)
            }
        }
        .frame(height: 180)
        .chartYScale(domain: 50...100)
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
}

// MARK: - Personal Records

private struct DataDetailPersonalRecords: View {
    let personalRecords: [(label: String, value: String, date: String)]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Personal Records")
                .font(.aceDisplay(20))
                .foregroundColor(.acePrimary)
                .padding(.horizontal)

            ForEach(personalRecords, id: \.label) { record in
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(record.label)
                            .font(.aceBody(15, weight: .medium))
                            .foregroundColor(.acePrimary)
                        Text(record.date)
                            .font(.aceBody(12))
                            .foregroundColor(.aceSecondary)
                    }
                    Spacer()
                    Text(record.value)
                        .font(.aceMono(16, weight: .bold))
                        .foregroundColor(.acePremium)
                }
                .padding(14)
                .aceCard()
                .padding(.horizontal)
            }
        }
    }
}

// MARK: - Shot Details Section

private struct DataDetailShotDetails: View {
    let swingSummary: [(name: String, value: Int, color: Color)]

    private var totalShots: Int {
        swingSummary.reduce(0) { $0 + $1.value }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Shot Details")
                    .font(.aceDisplay(20))
                    .foregroundColor(.acePrimary)
                Spacer()
                Text("\(totalShots) total")
                    .font(.aceMono(13))
                    .foregroundColor(.aceSecondary)
            }
            .padding(.horizontal)

            // Stacked horizontal bar
            GeometryReader { geometry in
                HStack(spacing: 2) {
                    ForEach(swingSummary, id: \.name) { item in
                        let fraction = CGFloat(item.value) / CGFloat(max(totalShots, 1))
                        RoundedRectangle(cornerRadius: 4)
                            .fill(item.color)
                            .frame(width: (geometry.size.width - CGFloat(swingSummary.count - 1) * 2) * fraction)
                    }
                }
            }
            .frame(height: 12)
            .padding(.horizontal)

            // Legend
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
            ], spacing: 8) {
                ForEach(swingSummary, id: \.name) { item in
                    HStack(spacing: 6) {
                        Circle()
                            .fill(item.color)
                            .frame(width: 8, height: 8)
                        Text(item.name)
                            .font(.aceBody(12))
                            .foregroundColor(.aceSecondary)
                        Spacer()
                        Text("\(item.value)")
                            .font(.aceMono(12, weight: .semibold))
                            .foregroundColor(.acePrimary)
                    }
                }
            }
            .padding(.horizontal)
        }
        .padding(.vertical, 16)
        .aceCard()
        .padding(.horizontal)
    }
}

// MARK: - Detail Stat Card

private struct DetailStatCard: View {
    let label: String
    let value: String
    let icon: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(.aceAccent)
            Text(value)
                .font(.aceMono(18, weight: .bold))
                .foregroundColor(.acePrimary)
            Text(label)
                .font(.aceBody(12))
                .foregroundColor(.aceSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .aceCard()
    }
}
