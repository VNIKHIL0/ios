import SwiftUI

/// Top-level navigation tabs available after authentication.
enum AppTab: Hashable {
    case dashboard
    case subscriptions
}

/// Root coordinator view managing the authentication gate and main tab navigation.
struct RootView: View {
    @State private var store = SubscriptionStore()
    @State private var authViewModel = AuthViewModel()
    @State private var selectedTab: AppTab = .dashboard

    var body: some View {
        Group {
            if authViewModel.authState == .unlocked {
                TabView(selection: $selectedTab) {
                    NavigationStack {
                        DashboardView(
                            store: store,
                            selectedTab: $selectedTab,
                            onLockTapped: { authViewModel.lockApp() }
                        )
                        .navigationDestination(for: UUID.self) { id in
                            SubscriptionDetailView(store: store, subscriptionID: id)
                        }
                    }
                    .tabItem {
                        Label("Dashboard", systemImage: "chart.pie.fill")
                    }
                    .tag(AppTab.dashboard)

                    NavigationStack {
                        SubscriptionListView(store: store)
                            .navigationDestination(for: UUID.self) { id in
                                SubscriptionDetailView(store: store, subscriptionID: id)
                            }
                    }
                    .tabItem {
                        Label("Subscriptions", systemImage: "list.bullet.rectangle.portrait.fill")
                    }
                    .tag(AppTab.subscriptions)
                }
                .transition(.opacity)
            } else {
                LockScreenView(viewModel: authViewModel)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: authViewModel.authState)
    }
}
