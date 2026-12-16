import Foundation
import Testing
@testable import SubscriptionTracker

@Suite("Subscription Tracker Core Tests")
@MainActor
struct SubscriptionTrackerTests {

    // MARK: - Billing & Status Math

    @Test("Monthly equivalent normalizes Monthly, Quarterly, and Yearly cycles")
    func monthlyEquivalentCalculations() {
        #expect(abs(BillingCycle.monthly.monthlyEquivalent(for: 15.0) - 15.0) < 0.001)
        #expect(abs(BillingCycle.quarterly.monthlyEquivalent(for: 30.0) - 10.0) < 0.001)
        #expect(abs(BillingCycle.yearly.monthlyEquivalent(for: 120.0) - 10.0) < 0.001)
    }

    @Test("Only Active subscriptions count toward effective monthly cost")
    func statusFilteringForMonthlySpend() {
        let active = Subscription(
            serviceName: "Music",
            category: .music,
            cost: 12.0,
            billingCycle: .monthly,
            status: .active
        )
        let paused = Subscription(
            serviceName: "News",
            category: .news,
            cost: 12.0,
            billingCycle: .monthly,
            status: .paused
        )
        let cancelled = Subscription(
            serviceName: "Fitness",
            category: .fitness,
            cost: 12.0,
            billingCycle: .monthly,
            status: .cancelled
        )

        #expect(active.effectiveMonthlyCost == 12.0)
        #expect(paused.effectiveMonthlyCost == 0.0)
        #expect(cancelled.effectiveMonthlyCost == 0.0)
    }

    // MARK: - Store CRUD & Dashboard Metrics

    @Test("Store add, update, status change, and delete keep monthly spend accurate")
    func storeLifecycleAndMetrics() {
        let store = SubscriptionStore(storageURL: nil, seedIfEmpty: false)
        #expect(store.totalCount == 0)
        #expect(store.totalMonthlyCost == 0)

        let netflix = Subscription(
            serviceName: "Netflix",
            category: .entertainment,
            cost: 15.0,
            billingCycle: .monthly,
            status: .active
        )
        let annualEdu = Subscription(
            serviceName: "Coursera",
            category: .education,
            cost: 120.0,
            billingCycle: .yearly,
            status: .active
        )

        store.add(netflix)
        store.add(annualEdu)
        #expect(store.totalCount == 2)
        #expect(store.activeCount == 2)
        #expect(abs(store.totalMonthlyCost - 25.0) < 0.001)

        // Pause Coursera -> monthly cost drops to 15.0
        store.updateStatus(for: annualEdu.id, to: .paused)
        #expect(store.activeCount == 1)
        #expect(abs(store.totalMonthlyCost - 15.0) < 0.001)

        // Edit Netflix cost to 20.0
        var updatedNetflix = netflix
        updatedNetflix.cost = 20.0
        store.update(updatedNetflix)
        #expect(abs(store.totalMonthlyCost - 20.0) < 0.001)

        // Delete Netflix
        store.delete(id: netflix.id)
        #expect(store.totalCount == 1)
        #expect(store.totalMonthlyCost == 0.0)
    }

    // MARK: - Search & Category Filtering

    @Test("List ViewModel filters by search text, category, and status")
    func listSearchAndFilter() {
        let store = SubscriptionStore(storageURL: nil, seedIfEmpty: false)
        store.add(Subscription(serviceName: "Spotify", category: .music, cost: 10.99, billingCycle: .monthly, status: .active))
        store.add(Subscription(serviceName: "iCloud+", category: .cloudStorage, cost: 2.99, billingCycle: .monthly, status: .active))
        store.add(Subscription(serviceName: "Apple News+", category: .news, cost: 12.99, billingCycle: .monthly, status: .paused))

        let listVM = SubscriptionListViewModel(store: store)
        #expect(listVM.filteredSubscriptions.count == 3)

        listVM.searchText = "spot"
        #expect(listVM.filteredSubscriptions.count == 1)
        #expect(listVM.filteredSubscriptions.first?.serviceName == "Spotify")

        listVM.searchText = ""
        listVM.selectedCategory = .cloudStorage
        #expect(listVM.filteredSubscriptions.count == 1)
        #expect(listVM.filteredSubscriptions.first?.serviceName == "iCloud+")

        listVM.selectedCategory = nil
        listVM.selectedStatus = .paused
        #expect(listVM.filteredSubscriptions.count == 1)
        #expect(listVM.filteredSubscriptions.first?.serviceName == "Apple News+")
    }

    @Test("Dashboard ViewModel filters subscriptions when searching")
    func dashboardSearch() {
        let store = SubscriptionStore(storageURL: nil, seedIfEmpty: false)
        store.add(Subscription(serviceName: "Netflix", category: .entertainment, cost: 15.49, billingCycle: .monthly))
        store.add(Subscription(serviceName: "iCloud+", category: .cloudStorage, cost: 9.99, billingCycle: .monthly))

        let dashboardVM = DashboardViewModel(store: store)
        #expect(dashboardVM.isSearching == false)
        #expect(dashboardVM.searchResults.isEmpty)

        dashboardVM.searchText = "net"
        #expect(dashboardVM.isSearching == true)
        #expect(dashboardVM.searchResults.count == 1)
        #expect(dashboardVM.searchResults.first?.serviceName == "Netflix")
    }

    // MARK: - Authentication Fallback

    @Test("AuthViewModel falls back to local login when biometrics are unavailable and validates credentials")
    func authLocalFallbackValidation() async {
        struct MockUnavailableAuthService: AuthServicing {
            func biometricCapability() -> BiometricCapability {
                .unavailable(reason: "Not supported in test")
            }
            func authenticateWithBiometrics(reason: String) async -> Result<Void, AuthError> {
                .failure(.biometricsUnavailable("Not supported in test"))
            }
            func validateLocalCredentials(username: String, password: String) -> Result<Void, AuthError> {
                BiometricAuthService().validateLocalCredentials(username: username, password: password)
            }
        }

        let authVM = AuthViewModel(authService: MockUnavailableAuthService())
        await authVM.handleLaunchIfNeeded()
        #expect(authVM.showLocalLogin == true)
        #expect(authVM.authState == .locked)

        // Empty credentials
        authVM.signInWithLocalCredentials()
        #expect(authVM.authState == .locked)
        #expect(authVM.errorMessage != nil)

        // Invalid credentials
        authVM.username = "wrong@user.com"
        authVM.password = "wrong"
        authVM.signInWithLocalCredentials()
        #expect(authVM.authState == .locked)
        #expect(authVM.errorMessage != nil)

        // Valid credentials
        authVM.username = BiometricAuthService.defaultUsername
        authVM.password = BiometricAuthService.defaultPassword
        authVM.signInWithLocalCredentials()
        #expect(authVM.authState == .unlocked)
        #expect(authVM.errorMessage == nil)
    }
}
