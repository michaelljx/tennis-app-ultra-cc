import SwiftUI

@MainActor
final class DataViewModel: ObservableObject {
    @Published var sessions: [SessionCardData] = []
    @Published var chartData: [WeeklyChartDataPoint] = []
    @Published var weeklyOverview: WeeklyOverview?
    @Published var selectedRange: DataRange = .week
    @Published var isLoading = false

    /// Maps session ID → LocalCVSession for passing real data to detail views
    var cvSessionMap: [String: LocalCVSession] = [:]

    func loadData() async {
        isLoading = true

        // Build map from real CV sessions
        let cvSessions = CVPersistenceManager.shared.fetchSessions()
        cvSessionMap = Dictionary(uniqueKeysWithValues: cvSessions.map { ($0.id, $0) })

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
