import Foundation

/// Represents the recurring billing frequency of a subscription.
enum BillingCycle: String, CaseIterable, Codable, Identifiable, Sendable {
    case monthly = "Monthly"
    case quarterly = "Quarterly"
    case yearly = "Yearly"

    var id: String { rawValue }

    /// Human-readable display title.
    var displayName: String { rawValue }

    /// Compact suffix used alongside prices (e.g. "/mo", "/qtr", "/yr").
    var shortSuffix: String {
        switch self {
        case .monthly: return "/mo"
        case .quarterly: return "/qtr"
        case .yearly: return "/yr"
        }
    }

    /// Converts a cycle cost into an equivalent monthly spend.
    func monthlyEquivalent(for cost: Double) -> Double {
        switch self {
        case .monthly: return cost
        case .quarterly: return cost / 3.0
        case .yearly: return cost / 12.0
        }
    }

    /// Advances the given date by one billing interval.
    func nextDate(after date: Date, calendar: Calendar = .current) -> Date {
        switch self {
        case .monthly:
            return calendar.date(byAdding: .month, value: 1, to: date) ?? date
        case .quarterly:
            return calendar.date(byAdding: .month, value: 3, to: date) ?? date
        case .yearly:
            return calendar.date(byAdding: .year, value: 1, to: date) ?? date
        }
    }
}
