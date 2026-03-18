import SwiftUI

struct MainTabView: View {
    @State private var selectedTab: TabItem = .home
    @State private var showAICompanion = false

    var body: some View {
        ZStack {
            Color.aceBase.ignoresSafeArea()

            TabView(selection: $selectedTab) {
                HomeFeedView()
                    .tag(TabItem.home)
                    .tabItem {
                        Label(TabItem.home.label, systemImage: TabItem.home.iconName)
                    }

                ActivityListView()
                    .tag(TabItem.events)
                    .tabItem {
                        Label(TabItem.events.label, systemImage: TabItem.events.iconName)
                    }

                // Analyze tab — opens AI companion overlay
                Color.clear
                    .tag(TabItem.analyze)
                    .tabItem {
                        Label(TabItem.analyze.label, systemImage: TabItem.analyze.iconName)
                    }

                DataCenterView()
                    .tag(TabItem.data)
                    .tabItem {
                        Label(TabItem.data.label, systemImage: TabItem.data.iconName)
                    }

                ProfileView()
                    .tag(TabItem.profile)
                    .tabItem {
                        Label(TabItem.profile.label, systemImage: TabItem.profile.iconName)
                    }
            }
            .tint(.acePremium)
            .onChange(of: selectedTab) { _, newValue in
                if newValue == .analyze {
                    showAICompanion = true
                    // Reset to previous tab since analyze is an action
                    selectedTab = .home
                }
            }

            // AI Companion overlay
            if showAICompanion {
                AICompanionView(isPresented: $showAICompanion)
                    .transition(.move(edge: .bottom))
            }
        }
        .animation(.spring(response: 0.35), value: showAICompanion)
    }
}
