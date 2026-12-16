import Foundation
import Observation

/// Central observable repository managing subscription persistence and mutations.
@MainActor
@Observable
final class SubscriptionStore {
    /// All tracked subscriptions ordered by next renewal date.
    private(set) var subscriptions: [Subscription] = []

    private let storageURL: URL?

    /// Creates a store backed by a JSON file on disk.
    /// - Parameters:
    ///   - storageURL: Optional custom file URL (pass `nil` in tests for in-memory mode).
    ///   - seedIfEmpty: Seeds realistic sample subscriptions on first launch when no saved file exists.
    init(storageURL: URL? = SubscriptionStore.defaultStorageURL(), seedIfEmpty: Bool = true) {
        self.storageURL = storageURL
        load(seedIfEmpty: seedIfEmpty)
    }

    // MARK: - Computed Metrics

    /// Total number of tracked subscriptions regardless of status.
    var totalCount: Int {
        subscriptions.count
    }

    /// Number of currently active subscriptions.
    var activeCount: Int {
        subscriptions.filter { $0.status == .active }.count
    }

    /// Combined monthly recurring cost across **Active** subscriptions only.
    var totalMonthlyCost: Double {
        subscriptions.reduce(0) { $0 + $1.effectiveMonthlyCost }
    }

    /// The active subscription with the earliest upcoming renewal date.
    func nextRenewingSubscription(relativeTo referenceDate: Date = .now) -> Subscription? {
        subscriptions
            .filter { $0.status == .active }
            .min {
                $0.nextRenewalDate(relativeTo: referenceDate) < $1.nextRenewalDate(relativeTo: referenceDate)
            }
    }

    /// Looks up a subscription by its unique identifier.
    func subscription(withID id: UUID) -> Subscription? {
        subscriptions.first { $0.id == id }
    }

    // MARK: - CRUD Operations

    /// Adds a new subscription and persists the updated list.
    func add(_ subscription: Subscription) {
        subscriptions.append(subscription)
        sortSubscriptions()
        save()
    }

    /// Updates an existing subscription matching `subscription.id`.
    func update(_ subscription: Subscription) {
        guard let index = subscriptions.firstIndex(where: { $0.id == subscription.id }) else {
            return
        }
        subscriptions[index] = subscription
        sortSubscriptions()
        save()
    }

    /// Updates only the status of an existing subscription.
    func updateStatus(for id: UUID, to newStatus: SubscriptionStatus) {
        guard let index = subscriptions.firstIndex(where: { $0.id == id }) else {
            return
        }
        subscriptions[index].status = newStatus
        save()
    }

    /// Removes a subscription by identifier.
    func delete(id: UUID) {
        subscriptions.removeAll { $0.id == id }
        save()
    }

    /// Removes subscriptions at the specified offsets from a provided subset.
    func delete(offsets: IndexSet, in subset: [Subscription]) {
        let idsToDelete = offsets.map { subset[$0].id }
        subscriptions.removeAll { idsToDelete.contains($0.id) }
        save()
    }

    // MARK: - Persistence

    private func sortSubscriptions() {
        subscriptions.sort {
            if $0.status == .active && $1.status != .active { return true }
            if $0.status != .active && $1.status == .active { return false }
            return $0.nextRenewalDate() < $1.nextRenewalDate()
        }
    }

    private func load(seedIfEmpty: Bool) {
        if let storageURL,
           FileManager.default.fileExists(atPath: storageURL.path),
           let data = try? Data(contentsOf: storageURL),
           let decoded = try? JSONDecoder().decode([Subscription].self, from: data) {
            self.subscriptions = decoded
            sortSubscriptions()
            return
        }

        if seedIfEmpty {
            self.subscriptions = Self.sampleSubscriptions()
            sortSubscriptions()
            save()
        }
    }

    private func save() {
        guard let storageURL else { return }
        do {
            let data = try JSONEncoder().encode(subscriptions)
            try data.write(to: storageURL, options: .atomic)
        } catch {
            // Silently ignore write failures in constrained environments; state remains in memory.
        }
    }

    /// Default JSON file path inside the app's Documents directory.
    static func defaultStorageURL() -> URL {
        let directory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return directory.appendingPathComponent("subscriptions.json")
    }

    /// Curated initial dataset demonstrating all categories, cycles, and statuses.
    static func sampleSubscriptions(referenceDate: Date = .now) -> [Subscription] {
        let calendar = Calendar.current
        func daysAgo(_ days: Int) -> Date {
            calendar.date(byAdding: .day, value: -days, to: referenceDate) ?? referenceDate
        }

        return [
            Subscription(
                serviceName: "Apple One Premier",
                category: .productivity,
                cost: 37.95,
                billingCycle: .monthly,
                startDate: daysAgo(25),
                status: .active,
                notes: "Family sharing bundle: iCloud+, Music, TV+, Arcade."
            ),
            Subscription(
                serviceName: "iCloud+ 2TB",
                category: .cloudStorage,
                cost: 9.99,
                billingCycle: .monthly,
                startDate: daysAgo(18),
                status: .active,
                notes: "Encrypted photo library and device backups."
            ),
            Subscription(
                serviceName: "Spotify Duo",
                category: .music,
                cost: 16.99,
                billingCycle: .monthly,
                startDate: daysAgo(12),
                status: .active,
                notes: "Shared music plan."
            ),
            Subscription(
                serviceName: "Netflix Standard",
                category: .entertainment,
                cost: 15.49,
                billingCycle: .monthly,
                startDate: daysAgo(8),
                status: .active,
                notes: "Ad-free 1080p streaming."
            ),
            Subscription(
                serviceName: "Coursera Plus",
                category: .education,
                cost: 399.00,
                billingCycle: .yearly,
                startDate: daysAgo(140),
                status: .active,
                notes: "Annual professional certificate access."
            ),
            Subscription(
                serviceName: "The New York Times",
                category: .news,
                cost: 24.00,
                billingCycle: .quarterly,
                startDate: daysAgo(45),
                status: .paused,
                notes: "Paused while traveling."
            ),
            Subscription(
                serviceName: "Strava Summit",
                category: .fitness,
                cost: 79.99,
                billingCycle: .yearly,
                startDate: daysAgo(200),
                status: .cancelled,
                notes: "Switched to Apple Fitness+."
            )
        ]
    }
}
