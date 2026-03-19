import SwiftUI
import MapKit

struct ActivityListView: View {
    @StateObject private var viewModel = EventsViewModel()
    @State private var showCreateEvent = false
    @State private var showMyEvents = false
    @State private var showSearch = false
    @State private var showMapExplore = false
    @State private var showNotifications = false
    @State private var selectedEvent: TennisEvent?
    @State private var searchText = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Header with action buttons
                    HStack(spacing: 10) {
                        Text("Events")
                            .font(.aceDisplay(28))
                            .foregroundColor(.acePrimary)
                        Spacer()

                        // My Events button
                        Button { showMyEvents = true } label: {
                            Text("MY")
                                .font(.aceBody(11, weight: .bold))
                                .foregroundColor(.aceBase)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(Color.acePrimary)
                                .clipShape(Capsule())
                        }

                        // Search
                        Button { showSearch = true } label: {
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: 16))
                                .foregroundColor(.acePrimary)
                                .frame(width: 36, height: 36)
                                .background(Color.aceSurface)
                                .clipShape(Circle())
                        }
                        .accessibilityLabel("Search Events")

                        // Notification bell with badge
                        Button { showNotifications = true } label: {
                            ZStack(alignment: .topTrailing) {
                                Image(systemName: "bell")
                                    .font(.system(size: 16))
                                    .foregroundColor(.acePrimary)
                                    .frame(width: 36, height: 36)
                                    .background(Color.aceSurface)
                                    .clipShape(Circle())

                                // Red dot badge
                                Circle()
                                    .fill(Color.aceError)
                                    .frame(width: 8, height: 8)
                                    .offset(x: 2, y: -2)
                            }
                        }
                        .accessibilityLabel("Notifications")

                        // Create
                        Button { showCreateEvent = true } label: {
                            Image(systemName: "plus")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.aceBlack)
                                .frame(width: 36, height: 36)
                                .background(Color.acePremium)
                                .clipShape(Circle())
                        }
                        .accessibilityLabel("Create Event")
                    }
                    .padding(.horizontal)

                    // Explore Map Button
                    Button { showMapExplore = true } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Explore Nearby")
                                    .font(.aceBody(16, weight: .semibold))
                                    .foregroundColor(.acePrimary)
                                Text("Find courts and players near you")
                                    .font(.aceBody(13))
                                    .foregroundColor(.aceSecondary)
                            }
                            Spacer()
                            Image(systemName: "map.fill")
                                .font(.system(size: 22))
                                .foregroundColor(.acePremium)
                        }
                        .padding(14)
                        .background(Color.acePremium.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.acePremium.opacity(0.15), lineWidth: 1)
                        )
                    }
                    .padding(.horizontal)

                    // Sort Options
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(SortOption.allCases, id: \.self) { option in
                                SortChip(
                                    label: option.displayLabel,
                                    isSelected: viewModel.selectedSort == option
                                ) {
                                    viewModel.selectedSort = option
                                }
                            }
                        }
                        .padding(.horizontal)
                    }

                    // Type Filter (now includes TRAINING)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(["ALL", "SINGLE", "DOUBLES", "TRAINING"], id: \.self) { type in
                                SortChip(
                                    label: type == "ALL" ? "All" : type.capitalized,
                                    isSelected: viewModel.selectedType == type
                                ) {
                                    viewModel.selectedType = type
                                }
                            }
                        }
                        .padding(.horizontal)
                    }

                    // Event Cards
                    if viewModel.isLoading {
                        ProgressView()
                            .tint(.acePremium)
                            .padding(.top, 40)
                    } else {
                        LazyVStack(spacing: 12) {
                            ForEach(viewModel.filteredEvents) { event in
                                Button {
                                    selectedEvent = event
                                } label: {
                                    EventCard(event: event)
                                }
                                .buttonStyle(ScaleButtonStyle())
                            }
                        }
                        .frame(maxWidth: 768)
                        .padding(.horizontal)
                    }
                }
                .padding(.bottom, 100)
            }
            .background(Color.aceBase)
            .sheet(isPresented: $showCreateEvent) {
                CreateActivityView(viewModel: viewModel)
            }
            .sheet(isPresented: $showMyEvents) {
                MyEventsModal(
                    initiatedEvents: viewModel.myInitiatedEvents,
                    joinedEvents: viewModel.myJoinedEvents
                )
                .presentationDetents([.medium, .large])
            }
            .sheet(isPresented: $showSearch) {
                SearchSheet(searchText: $searchText)
                    .presentationDetents([.medium, .large])
            }
            .sheet(isPresented: $showMapExplore) {
                MapExploreView()
                    .presentationDetents([.large])
            }
            .sheet(isPresented: $showNotifications) {
                NotificationsSheet()
                    .presentationDetents([.medium, .large])
            }
            .sheet(item: $selectedEvent) { event in
                EventMapView(event: event)
                    .presentationDetents([.medium, .large])
            }
        }
        .task {
            await viewModel.loadEvents()
        }
    }
}

// MARK: - Notifications Sheet

struct NotificationsSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 10) {
                    ForEach(MockData.notifications) { notification in
                        HStack(spacing: 12) {
                            Image(systemName: notification.category == .activity ? "calendar" : notification.category == .personal ? "person" : "bell.fill")
                                .font(.system(size: 16))
                                .foregroundColor(notification.isRead ? .aceSecondary : .acePremium)
                                .frame(width: 36, height: 36)
                                .background((notification.isRead ? Color.aceSecondary : Color.acePremium).opacity(0.15))
                                .clipShape(RoundedRectangle(cornerRadius: 10))

                            VStack(alignment: .leading, spacing: 2) {
                                Text(notification.title)
                                    .font(.aceBody(14, weight: .semibold))
                                    .foregroundColor(.acePrimary)
                                Text(notification.content)
                                    .font(.aceBody(13))
                                    .foregroundColor(.aceSecondary)
                            }

                            Spacer()

                            if !notification.isRead {
                                Circle()
                                    .fill(Color.acePremium)
                                    .frame(width: 8, height: 8)
                            }
                        }
                        .padding(14)
                        .aceCard()
                        .padding(.horizontal)
                    }
                }
                .frame(maxWidth: 768)
                .padding(.vertical)
            }
            .background(Color.aceBase)
            .navigationTitle("Notifications")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                        .foregroundColor(.acePremium)
                }
            }
        }
    }
}

// MARK: - Event Map View

struct EventMapView: View {
    let event: TennisEvent
    @Environment(\.dismiss) private var dismiss

    private var eventCoordinate: CLLocationCoordinate2D {
        // Map known locations to coordinates
        switch event.location {
        case let loc where loc.contains("Chaoyang"):
            return CLLocationCoordinate2D(latitude: 39.9219, longitude: 116.4435)
        case let loc where loc.contains("Olympic") || loc.contains("Forest"):
            return CLLocationCoordinate2D(latitude: 40.0175, longitude: 116.3833)
        case let loc where loc.contains("Workers") || loc.contains("Stadium"):
            return CLLocationCoordinate2D(latitude: 39.9293, longitude: 116.4465)
        default:
            return CLLocationCoordinate2D(latitude: 39.9219, longitude: 116.4435)
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Map {
                    Annotation(event.title, coordinate: eventCoordinate) {
                        Image(systemName: "tennisball.fill")
                            .font(.system(size: 16))
                            .foregroundColor(.acePremium)
                            .padding(6)
                            .background(Color.aceBlack)
                            .clipShape(Circle())
                    }
                }
                .frame(height: 250)

                // Event details
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        Text(event.title)
                            .font(.aceDisplay(22))
                            .foregroundColor(.acePrimary)

                        HStack(spacing: 16) {
                            Label(event.location, systemImage: "mappin")
                            Label(event.time, systemImage: "clock")
                        }
                        .font(.aceBody(14))
                        .foregroundColor(.aceSecondary)

                        HStack(spacing: 8) {
                            Text(event.level)
                                .font(.aceBody(12, weight: .medium))
                                .foregroundColor(.aceAccent)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.aceAccent.opacity(0.15))
                                .clipShape(Capsule())

                            Text(event.type.rawValue)
                                .font(.aceBody(12, weight: .medium))
                                .foregroundColor(.acePremiumText)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.acePremium.opacity(0.15))
                                .clipShape(Capsule())

                            Spacer()

                            Text(event.spots)
                                .font(.aceMono(13))
                                .foregroundColor(.aceSecondary)
                        }

                        // Directions button
                        Button {
                            let placemark = MKPlacemark(coordinate: eventCoordinate)
                            let mapItem = MKMapItem(placemark: placemark)
                            mapItem.name = event.location
                            mapItem.openInMaps(launchOptions: [MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDriving])
                        } label: {
                            HStack {
                                Image(systemName: "arrow.triangle.turn.up.right.diamond")
                                Text("Get Directions")
                            }
                            .font(.aceBody(15, weight: .semibold))
                            .foregroundColor(.aceBlack)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.acePremium)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                    .padding()
                }
            }
            .background(Color.aceBase)
            .navigationTitle("Event Location")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                        .foregroundColor(.aceSecondary)
                }
            }
        }
    }
}

// MARK: - TennisEvent Identifiable conformance for sheet(item:)

extension TennisEvent: @retroactive Identifiable {}

// MARK: - My Events Modal

struct MyEventsModal: View {
    let initiatedEvents: [MyEvent]
    let joinedEvents: [MyEvent]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    if !initiatedEvents.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Initiated")
                                .font(.aceBody(14, weight: .semibold))
                                .foregroundColor(.aceSecondary)
                                .padding(.horizontal)

                            ForEach(initiatedEvents) { event in
                                MyEventRow(event: event)
                                    .padding(.horizontal)
                            }
                        }
                    }

                    if !joinedEvents.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Joined")
                                .font(.aceBody(14, weight: .semibold))
                                .foregroundColor(.aceSecondary)
                                .padding(.horizontal)

                            ForEach(joinedEvents) { event in
                                MyEventRow(event: event)
                                    .padding(.horizontal)
                            }
                        }
                    }
                }
                .padding(.vertical)
            }
            .background(Color.aceBase)
            .navigationTitle("My Events")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                        .foregroundColor(.acePremium)
                }
            }
        }
    }
}

// MARK: - Search Sheet

struct SearchSheet: View {
    @Binding var searchText: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.aceSecondary)
                    TextField("Search events, players...", text: $searchText)
                        .font(.aceBody(15))
                        .foregroundColor(.acePrimary)
                }
                .padding(12)
                .background(Color.aceSurface)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .padding(.horizontal)

                if searchText.isEmpty {
                    VStack(spacing: 8) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 32))
                            .foregroundColor(.aceSecondary)
                        Text("Search for events or players")
                            .font(.aceBody(15))
                            .foregroundColor(.aceSecondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }

                Spacer()
            }
            .background(Color.aceBase)
            .navigationTitle("Search")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.aceSecondary)
                }
            }
        }
    }
}

// MARK: - Map Explore View

struct MapExploreView: View {
    @Environment(\.dismiss) private var dismiss

    private let nearbyCourts: [(String, String, Int, CLLocationCoordinate2D)] = [
        ("Chaoyang Tennis Center", "2.5 km", 3, CLLocationCoordinate2D(latitude: 39.9219, longitude: 116.4435)),
        ("Olympic Forest Park", "5.2 km", 1, CLLocationCoordinate2D(latitude: 40.0175, longitude: 116.3833)),
        ("Workers Stadium", "1.2 km", 2, CLLocationCoordinate2D(latitude: 39.9293, longitude: 116.4465)),
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Map {
                    ForEach(nearbyCourts, id: \.0) { court in
                        Annotation(court.0, coordinate: court.3) {
                            Image(systemName: "tennisball.fill")
                                .font(.system(size: 14))
                                .foregroundColor(.acePremium)
                                .padding(5)
                                .background(Color.aceBlack)
                                .clipShape(Circle())
                        }
                    }
                }
                .frame(height: 300)

                // Nearby Courts List
                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(nearbyCourts, id: \.0) { court in
                            HStack(spacing: 12) {
                                Image(systemName: "mappin.circle.fill")
                                    .font(.system(size: 24))
                                    .foregroundColor(.aceAccent)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(court.0)
                                        .font(.aceBody(15, weight: .medium))
                                        .foregroundColor(.acePrimary)
                                    Text(court.1)
                                        .font(.aceBody(13))
                                        .foregroundColor(.aceSecondary)
                                }

                                Spacer()

                                Text("\(court.2) active")
                                    .font(.aceMono(12))
                                    .foregroundColor(.aceSuccess)
                            }
                            .padding(14)
                            .aceCard()
                            .padding(.horizontal)
                        }
                    }
                    .padding(.vertical)
                }
            }
            .background(Color.aceBase)
            .navigationTitle("Explore")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                        .foregroundColor(.aceSecondary)
                }
            }
        }
    }
}

// MARK: - Sort Chip

struct SortChip: View {
    let label: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.aceBody(13, weight: isSelected ? .semibold : .regular))
                .foregroundColor(isSelected ? .aceBlack : .aceSecondary)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.acePremium : Color.aceSurface)
                .clipShape(Capsule())
        }
    }
}

// MARK: - Event Card

struct EventCard: View {
    let event: TennisEvent
    @State private var hasJoined = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(event.title)
                    .font(.aceBody(16, weight: .semibold))
                    .foregroundColor(.acePrimary)
                Spacer()

                ShareLink(item: "\(event.title) — \(event.location) at \(event.time)") {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 14))
                        .foregroundColor(.aceSecondary)
                }

                Text("\(event.matchScore)% match")
                    .font(.aceMono(12, weight: .medium))
                    .foregroundColor(.acePremiumText)
            }

            HStack(spacing: 16) {
                Label(event.location, systemImage: "mappin")
                Label(event.time, systemImage: "clock")
                Label(String(format: "%.1fkm", event.distance), systemImage: "location")
            }
            .font(.aceBody(13))
            .foregroundColor(.aceSecondary)

            HStack {
                Text(event.level)
                    .font(.aceBody(12, weight: .medium))
                    .foregroundColor(.aceAccent)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.aceAccent.opacity(0.15))
                    .clipShape(Capsule())

                Text(event.type.rawValue)
                    .font(.aceBody(12, weight: .medium))
                    .foregroundColor(.acePremiumText)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.acePremium.opacity(0.15))
                    .clipShape(Capsule())

                Spacer()

                Text(event.spots)
                    .font(.aceMono(13))
                    .foregroundColor(.aceSecondary)

                // Join button
                Button {
                    withAnimation { hasJoined.toggle() }
                } label: {
                    Text(hasJoined ? "Joined" : "Join")
                        .font(.aceBody(13, weight: .semibold))
                        .foregroundColor(hasJoined ? .acePremiumText : .aceBase)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        .background(hasJoined ? Color.acePremium.opacity(0.15) : Color.acePrimary)
                        .clipShape(Capsule())
                }
            }

            // Organizer row
            HStack(spacing: 8) {
                AsyncImage(url: URL(string: event.organizer.avatar)) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    Circle().fill(Color.aceSurface)
                }
                .frame(width: 24, height: 24)
                .clipShape(Circle())

                Text("by \(event.organizer.name)")
                    .font(.aceBody(12))
                    .foregroundColor(.aceSecondary)
            }
        }
        .padding(16)
        .aceCard()
    }
}

// MARK: - My Event Row

struct MyEventRow: View {
    let event: MyEvent

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(event.title)
                    .font(.aceBody(15, weight: .medium))
                    .foregroundColor(.acePrimary)
                Text(event.time)
                    .font(.aceBody(13))
                    .foregroundColor(.aceSecondary)
            }
            Spacer()
            Text(event.status.rawValue)
                .font(.aceBody(12, weight: .medium))
                .foregroundColor(event.status == .Active ? .aceSuccess : .aceSecondary)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background((event.status == .Active ? Color.aceSuccess : Color.aceSecondary).opacity(0.15))
                .clipShape(Capsule())
        }
        .padding(14)
        .aceCard()
    }
}
