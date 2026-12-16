import Foundation

/// Core domain model representing a single recurring subscription.
struct Subscription: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    var serviceName: String
    var category: SubscriptionCategory
    var cost: Double
    var billingCycle: BillingCycle
    var startDate: Date
    var status: SubscriptionStatus
    var notes: String

    init(
        id: UUID = UUID(),
        serviceName: String,
        category: SubscriptionCategory,
        cost: Double,
        billingCycle: BillingCycle,
        startDate: Date = .now,
        status: SubscriptionStatus = .active,
        notes: String = ""
    ) {
        self.id = id
        self.serviceName = serviceName
        self.category = category
        self.cost = cost
        self.billingCycle = billingCycle
        self.startDate = startDate
        self.status = status
        self.notes = notes
    }

    /// Normalized monthly equivalent regardless of status.
    var normalizedMonthlyCost: Double {
        billingCycle.monthlyEquivalent(for: cost)
    }

    /// Effective monthly cost counted toward recurring spend (0 when paused or cancelled).
    var effectiveMonthlyCost: Double {
        status.countsTowardMonthlySpend ? normalizedMonthlyCost : 0
    }

    /// Computes the next upcoming renewal date on or after `referenceDate`.
    func nextRenewalDate(relativeTo referenceDate: Date = .now, calendar: Calendar = .current) -> Date {
        let startOfReference = calendar.startOfDay(for: referenceDate)
        var candidate = calendar.startOfDay(for: startDate)

        // Guard against infinite loops if startDate is in the distant past.
        var safetyCounter = 0
        while candidate < startOfReference && safetyCounter < 1200 {
            candidate = billingCycle.nextDate(after: candidate, calendar: calendar)
            safetyCounter += 1
        }
        return candidate
    }

    /// Number of whole calendar days from `referenceDate` until the next renewal.
    func daysUntilRenewal(relativeTo referenceDate: Date = .now, calendar: Calendar = .current) -> Int {
        let startOfReference = calendar.startOfDay(for: referenceDate)
        let renewal = nextRenewalDate(relativeTo: referenceDate, calendar: calendar)
        return calendar.dateComponents([.day], from: startOfReference, to: renewal).day ?? 0
    }
}
