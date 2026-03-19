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

                // Central tab — Record/Analysis entry (matches web design)
                AnalysisView()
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

            // AI Floating Button — global overlay (bottom-right, above tab bar)
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    AIFloatingButton(showAICompanion: $showAICompanion)
                }
                .padding(.trailing, 16)
            }
            .safeAreaInset(edge: .bottom) {
                Color.clear.frame(height: 10)
            }

            // AI Companion overlay
            if showAICompanion {
                AICompanionView(isPresented: $showAICompanion)
                    .transition(.move(edge: .bottom))
            }
        }
        .animation(.spring(response: 0.35), value: showAICompanion)
        .onReceive(NotificationCenter.default.publisher(for: .switchToRecordTab)) { _ in
            selectedTab = .analyze
        }
    }
}
