import SwiftUI

struct ActivityListView: View {
    @StateObject private var viewModel = EventsViewModel()
    @State private var showCreateEvent = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    HStack {
                        Text("Events")
                            .font(.aceDisplay(28))
                            .foregroundColor(.acePrimary)
                        Spacer()
                        Button {
                            showCreateEvent = true
                        } label: {
                            Image(systemName: "plus")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.aceBlack)
                                .frame(width: 36, height: 36)
                                .background(Color.acePremium)
                                .clipShape(Circle())
                        }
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

                    // Type Filter
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(["ALL", "SINGLE", "DOUBLES"], id: \.self) { type in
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
                                EventCard(event: event)
                            }
                        }
                        .padding(.horizontal)
                    }

                    // My Events Section
                    if !viewModel.myInitiatedEvents.isEmpty || !viewModel.myJoinedEvents.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("My Events")
                                .font(.aceDisplay(22))
                                .foregroundColor(.acePrimary)
                                .padding(.horizontal)

                            ForEach(viewModel.myInitiatedEvents) { event in
                                MyEventRow(event: event)
                            }
                            ForEach(viewModel.myJoinedEvents) { event in
                                MyEventRow(event: event)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.bottom, 100)
            }
            .background(Color.aceBase)
            .sheet(isPresented: $showCreateEvent) {
                CreateActivityView(viewModel: viewModel)
            }
        }
        .task {
            await viewModel.loadEvents()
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

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(event.title)
                    .font(.aceBody(16, weight: .semibold))
                    .foregroundColor(.acePrimary)
                Spacer()
                Text("\(event.matchScore)% match")
                    .font(.aceMono(12, weight: .medium))
                    .foregroundColor(.acePremium)
            }

            HStack(spacing: 16) {
                Label(event.location, systemImage: "mappin")
                Label(event.time, systemImage: "clock")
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
                    .foregroundColor(.acePremium)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.acePremium.opacity(0.15))
                    .clipShape(Capsule())

                Spacer()

                Text(event.spots)
                    .font(.aceMono(13))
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
