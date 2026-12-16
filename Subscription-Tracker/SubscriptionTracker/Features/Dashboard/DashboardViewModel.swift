import Foundation
import Observation

/// Represents a category's share of active monthly recurring spend.
struct CategorySpendSummary: Identifiable, Sendable {
    let category: SubscriptionCategory
    let monthlyTotal: Double
    let shareOfSpend: Double

    var id: String { category.id }
}

/// ViewModel powering the Dashboard overview metrics and navigation entry points.
@MainActor
@Observable
final class DashboardViewModel {
    private let store: SubscriptionStore

    var searchText: String = ""

    init(store: SubscriptionStore) {
        self.store = store
    }

    /// Whether the user has entered a non-empty search query on the Dashboard.
    var isSearching: Bool {
        !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// Subscriptions matching the Dashboard search query.
    var searchResults: [Subscription] {
        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }
        return store.subscriptions.filter {
            $0.serviceName.localizedCaseInsensitiveContains(trimmed)
                || $0.category.rawValue.localizedCaseInsensitiveContains(trimmed)
        }
    }

    /// Total number of tracked subscriptions.
    var totalSubscriptions: Int {
        store.totalCount
    }

    /// Number of currently active subscriptions.
    var activeSubscriptions: Int {
        store.activeCount
    }

    /// Number of paused or cancelled subscriptions excluded from monthly spend.
    var inactiveSubscriptions: Int {
        max(0, totalSubscriptions - activeSubscriptions)
    }

    /// Combined monthly recurring cost across Active subscriptions only.
    var combinedMonthlyCost: Double {
        store.totalMonthlyCost
    }

    /// Projected annual spend based on active monthly recurring cost.
    var projectedAnnualCost: Double {
        combinedMonthlyCost * 12.0
    }

    /// Active subscription renewing soonest.
    var nextRenewingSubscription: Subscription? {
        store.nextRenewingSubscription()
    }

    /// Category breakdown sorted by highest active monthly spend.
    var categoryBreakdown: [CategorySpendSummary] {
        let total = combinedMonthlyCost
        guard total > 0 else { return [] }

        var totalsByCategory: [SubscriptionCategory: Double] = [:]
        for sub in store.subscriptions where sub.status == .active {
            totalsByCategory[sub.category, default: 0] += sub.effectiveMonthlyCost
        }

        return totalsByCategory
            .map { category, amount in
                CategorySpendSummary(
                    category: category,
                    monthlyTotal: amount,
                    shareOfSpend: amount / total
                )
            }
            .sorted { $0.monthlyTotal > $1.monthlyTotal }
    }
}
