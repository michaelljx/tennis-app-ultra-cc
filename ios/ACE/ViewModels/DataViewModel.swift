import SwiftUI

@MainActor
final class DataViewModel: ObservableObject {
    @Published var sessions: [SessionCardData] = []
    @Published var chartData: [WeeklyChartDataPoint] = []
    @Published var weeklyOverview: WeeklyOverview?
    @Published var selectedRange: DataRange = .week
    @Published var isLoading = false

    func loadData() async {
        isLoading = true
        do {
            async let sessionsTask = DataService.shared.getSessions()
            async let chartTask = DataService.shared.getWeeklyChartData()
            async let overviewTask = DataService.shared.getWeeklyOverview()

            sessions = try await sessionsTask
            chartData = try await chartTask
            weeklyOverview = try await overviewTask
        } catch {
            print("[ACE] Failed to load data: \(error)")
        }
        isLoading = false
    }
}
