import Foundation
import Observation

/// ViewModel managing subscription list filtering, search, and deletion.
@MainActor
@Observable
final class SubscriptionListViewModel {
    private let store: SubscriptionStore

    var searchText: String = ""
    var selectedCategory: SubscriptionCategory?
    var selectedStatus: SubscriptionStatus?

    init(store: SubscriptionStore) {
        self.store = store
    }

    /// Subscriptions matching the current search query, category, and status filters.
    var filteredSubscriptions: [Subscription] {
        store.subscriptions.filter { subscription in
            let matchesSearch: Bool
            let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed.isEmpty {
                matchesSearch = true
            } else {
                matchesSearch = subscription.serviceName.localizedCaseInsensitiveContains(trimmed)
                    || subscription.category.rawValue.localizedCaseInsensitiveContains(trimmed)
            }

            let matchesCategory = selectedCategory == nil || subscription.category == selectedCategory
            let matchesStatus = selectedStatus == nil || subscription.status == selectedStatus

            return matchesSearch && matchesCategory && matchesStatus
        }
    }

    /// Active monthly spend across the currently filtered subscriptions.
    var filteredActiveMonthlyCost: Double {
        filteredSubscriptions.reduce(0) { $0 + $1.effectiveMonthlyCost }
    }

    /// Deletes subscriptions at the given offsets within `filteredSubscriptions`.
    func delete(at offsets: IndexSet) {
        store.delete(offsets: offsets, in: filteredSubscriptions)
    }

    /// Clears all active search and filter selections.
    func clearFilters() {
        searchText = ""
        selectedCategory = nil
        selectedStatus = nil
    }
}
