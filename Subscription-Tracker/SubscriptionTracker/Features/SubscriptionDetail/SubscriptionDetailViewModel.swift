import Foundation
import Observation

/// ViewModel managing the Subscription Details screen, quick status updates, and deletion.
@MainActor
@Observable
final class SubscriptionDetailViewModel {
    private let store: SubscriptionStore
    let subscriptionID: UUID

    init(store: SubscriptionStore, subscriptionID: UUID) {
        self.store = store
        self.subscriptionID = subscriptionID
    }

    /// Live subscription record from the store.
    var subscription: Subscription? {
        store.subscription(withID: subscriptionID)
    }

    /// Updates the subscription status (Active, Paused, or Cancelled).
    func updateStatus(to status: SubscriptionStatus) {
        store.updateStatus(for: subscriptionID, to: status)
    }

    /// Permanently deletes the subscription from the tracker.
    func deleteSubscription() {
        store.delete(id: subscriptionID)
    }
}
