import SwiftUI

@MainActor
final class EventsViewModel: ObservableObject {
    @Published var events: [TennisEvent] = []
    @Published var myInitiatedEvents: [MyEvent] = []
    @Published var myJoinedEvents: [MyEvent] = []
    @Published var isLoading = false
    @Published var selectedSort: SortOption = .FOR_YOU
    @Published var selectedType: String = "ALL"

    var filteredEvents: [TennisEvent] {
        var filtered = events

        if selectedType != "ALL" {
            filtered = filtered.filter { $0.type.rawValue == selectedType }
        }

        switch selectedSort {
        case .NEARBY:
            filtered.sort { $0.distance < $1.distance }
        case .THIS_WEEK:
            filtered.sort { $0.timestamp < $1.timestamp }
        case .FOR_YOU:
            filtered.sort { $0.matchScore > $1.matchScore }
        }

        return filtered
    }

    func loadEvents() async {
        isLoading = true
        do {
            async let eventsTask = DataService.shared.getEvents()
            async let initiatedTask = DataService.shared.getMyInitiatedEvents()
            async let joinedTask = DataService.shared.getMyJoinedEvents()

            events = try await eventsTask
            myInitiatedEvents = try await initiatedTask
            myJoinedEvents = try await joinedTask
        } catch {
            print("[ACE] Failed to load events: \(error)")
        }
        isLoading = false
    }

    func createEvent(_ formData: CreateEventFormData) async -> Bool {
        do {
            let newEvent = try await DataService.shared.createEvent(formData)
            myInitiatedEvents.insert(newEvent, at: 0)
            return true
        } catch {
            print("[ACE] Failed to create event: \(error)")
            return false
        }
    }
}
