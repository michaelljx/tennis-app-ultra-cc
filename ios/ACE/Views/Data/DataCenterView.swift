import SwiftUI
import Charts

struct DataCenterView: View {
    @StateObject private var viewModel = DataViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Header with Export
                    HStack {
                        Text("Data Center")
                            .font(.aceDisplay(28))
                            .foregroundColor(.acePrimary)
                        Spacer()
                        ShareLink(item: "ACE Tennis Data Export") {
                            Image(systemName: "square.and.arrow.up")
                                .font(.system(size: 16))
                                .foregroundColor(.aceSecondary)
                                .frame(width: 36, height: 36)
                                .background(Color.aceSurface)
                                .clipShape(Circle())
                        }
                    }
                    .padding(.horizontal)

                    // Weekly Overview Card — tappable → DataDetailView
                    if let overview = viewModel.weeklyOverview {
                        NavigationLink {
                            DataDetailView()
                        } label: {
                            WeeklyOverviewCard(overview: overview)
                        }
                        .padding(.horizontal)
                    }

                    // AI Insights Section
                    AIInsightsSection()
                        .padding(.horizontal)

                    // Range Selector
                    HStack(spacing: 8) {
                        ForEach([DataRange.week, .month, .year], id: \.self) { range in
                            SortChip(
                                label: range.rawValue.capitalized,
                                isSelected: viewModel.selectedRange == range
                            ) {
                                viewModel.selectedRange = range
                            }
                        }
                    }
                    .padding(.horizontal)

                    // Swing Chart
                    if !viewModel.chartData.isEmpty {
                        SwingChart(data: viewModel.chartData)
                            .padding(.horizontal)
                    }

                    // HealthKit Live Data
                    HealthKitCard()
                        .padding(.horizontal)

                    // Recent Sessions — tappable → TrainingReportView
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Recent Sessions")
                            .font(.aceDisplay(20))
                            .foregroundColor(.acePrimary)
                            .padding(.horizontal)

                        ForEach(viewModel.sessions, id: \.id) { session in
                            NavigationLink {
                                TrainingReportView(
                                    session: session,
                                    cvSession: session.id.flatMap { viewModel.cvSessionMap[$0] }
                                )
                            } label: {
                                SessionRow(session: session)
                            }
                            .buttonStyle(.plain)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    if let id = session.id, let cv = viewModel.cvSessionMap[id] {
                                        CVPersistenceManager.shared.deleteSession(cv)
                                        NotificationCenter.default.post(name: .cvSessionDidUpdate, object: nil)
                                        Task { await viewModel.loadData() }
                                    }
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                }
                .padding(.bottom, 100)
            }
            .background(Color.aceBase)
        }
        .onAppear {
            Task { await viewModel.loadData() }
        }
        .onReceive(NotificationCenter.default.publisher(for: .cvSessionDidUpdate)) { _ in
            Task { await viewModel.loadData() }
        }
    }
}

// MARK: - AI Insights Section

struct AIInsightsSection: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: "sparkles")
                    .foregroundColor(.acePremium)
                Text("AI Insights")
                    .font(.aceBody(16, weight: .semibold))
                    .foregroundColor(.acePrimary)
            }

            ForEach(MockData.aiInsights) { insight in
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
                            .font(.aceBody(12))
                            .foregroundColor(.aceSecondary)
                    }

                    Spacer()

                    Text("+\(insight.improvementPercent)%")
                        .font(.aceMono(14, weight: .bold))
                        .foregroundColor(.aceSuccess)
                }
            }
        }
        .padding(16)
        .aceCard()
    }
}

// MARK: - Weekly Overview Card

struct WeeklyOverviewCard: View {
    let overview: WeeklyOverview

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("This Week")
                        .font(.aceBody(14))
                        .foregroundColor(.aceSecondary)
                    Text("\(overview.totalSwings)")
                        .font(.aceMono(32, weight: .bold))
                        .foregroundColor(.acePrimary)
                    Text("total swings")
                        .font(.aceBody(13))
                        .foregroundColor(.aceSecondary)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Beat")
                        .font(.aceBody(12))
                        .foregroundColor(.aceSecondary)
                    Text("\(overview.percentileBeat)%")
                        .font(.aceMono(24, weight: .bold))
                        .foregroundColor(.acePremiumText)
                    Text("of players")
                        .font(.aceBody(12))
                        .foregroundColor(.aceSecondary)
                }
            }

            HStack(spacing: 0) {
                StatPill(label: "Duration", value: overview.duration, icon: "clock")
                StatPill(label: "Distance", value: overview.distance, icon: "figure.run")
                StatPill(label: "Calories", value: overview.calories, icon: "flame")
            }

            // Chevron hint for navigation
            HStack {
                Spacer()
                Text("View Details")
                    .font(.aceBody(12))
                    .foregroundColor(.aceSecondary)
                Image(systemName: "chevron.right")
                    .font(.system(size: 10))
                    .foregroundColor(.aceSecondary)
            }
        }
        .padding(16)
        .aceCard()
    }
}

struct StatPill: View {
    let label: String
    let value: String
    let icon: String

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(.aceAccent)
            Text(value)
                .font(.aceMono(14, weight: .semibold))
                .foregroundColor(.acePrimary)
            Text(label)
                .font(.aceBody(11))
                .foregroundColor(.aceSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Swing Chart (Swift Charts)

struct SwingChart: View {
    let data: [WeeklyChartDataPoint]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Swing Activity")
                .font(.aceBody(16, weight: .semibold))
                .foregroundColor(.acePrimary)

            Chart(data) { point in
                BarMark(
                    x: .value("Day", point.day),
                    y: .value("Swings", point.swings)
                )
                .foregroundStyle(
                    LinearGradient(
                        colors: [.acePremium, .aceAccent],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .cornerRadius(4)
            }
            .frame(height: 180)
            .chartXAxis {
                AxisMarks(values: .automatic) { _ in
                    AxisValueLabel()
                        .foregroundStyle(Color.aceSecondary)
                }
            }
            .chartYAxis {
                AxisMarks(values: .automatic) { _ in
                    AxisValueLabel()
                        .foregroundStyle(Color.aceSecondary)
                    AxisGridLine()
                        .foregroundStyle(Color.aceSurface)
                }
            }
        }
        .padding(16)
        .aceCard()
    }
}

// MARK: - HealthKit Card

struct HealthKitCard: View {
    @StateObject private var healthKit = HealthKitManager.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "heart.fill")
                    .foregroundColor(.aceError)
                Text("Health Data")
                    .font(.aceBody(16, weight: .semibold))
                    .foregroundColor(.acePrimary)
                Spacer()

                if !healthKit.isAuthorized {
                    Button("Connect") {
                        Task { await healthKit.requestAuthorization() }
                    }
                    .font(.aceBody(13, weight: .medium))
                    .foregroundColor(.acePremiumText)
                }
            }

            if healthKit.isAuthorized {
                HStack(spacing: 0) {
                    if let hr = healthKit.latestHeartRate {
                        StatPill(label: "Heart Rate", value: "\(Int(hr)) bpm", icon: "heart.fill")
                    } else {
                        StatPill(label: "Heart Rate", value: "—", icon: "heart.fill")
                    }

                    if let cal = healthKit.todayCalories {
                        StatPill(label: "Calories", value: "\(Int(cal))", icon: "flame.fill")
                    } else {
                        StatPill(label: "Calories", value: "—", icon: "flame.fill")
                    }

                    if let mins = healthKit.todayActiveMinutes {
                        StatPill(label: "Active", value: "\(Int(mins))m", icon: "figure.run")
                    } else {
                        StatPill(label: "Active", value: "—", icon: "figure.run")
                    }
                }
            } else {
                Text("Connect HealthKit to see real-time heart rate and calorie data")
                    .font(.aceBody(13))
                    .foregroundColor(.aceSecondary)
            }
        }
        .padding(16)
        .aceCard()
    }
}

// MARK: - Session Row

struct SessionRow: View {
    let session: SessionCardData

    var body: some View {
        HStack(spacing: 12) {
            AsyncImage(url: URL(string: session.image)) { image in
                image.resizable().scaledToFill()
            } placeholder: {
                RoundedRectangle(cornerRadius: 10).fill(Color.aceSurface)
            }
            .frame(width: 56, height: 56)
            .clipShape(RoundedRectangle(cornerRadius: 10))

            VStack(alignment: .leading, spacing: 4) {
                Text(session.type)
                    .font(.aceBody(15, weight: .medium))
                    .foregroundColor(.acePrimary)
                Text("\(session.date) · \(session.duration)")
                    .font(.aceBody(13))
                    .foregroundColor(.aceSecondary)
            }

            Spacer()

            HStack(spacing: 4) {
                Text("\(session.score)")
                    .font(.aceMono(20, weight: .bold))
                    .foregroundColor(.acePremiumText)
                Image(systemName: "chevron.right")
                    .font(.system(size: 12))
                    .foregroundColor(.aceSecondary)
            }
        }
        .padding(14)
        .aceCard()
    }
}
