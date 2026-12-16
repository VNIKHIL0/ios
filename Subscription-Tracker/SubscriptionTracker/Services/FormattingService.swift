import Foundation

/// Centralized formatting helpers for currency, dates, and renewal countdowns.
enum FormattingService {
    /// Formats a monetary amount using the user's current locale (defaults to USD if needed).
    static func currency(_ amount: Double) -> String {
        amount.formatted(.currency(code: Locale.current.currency?.identifier ?? "USD"))
    }

    /// Formats a date in a clean medium style (e.g., "Dec 24, 2026").
    static func mediumDate(_ date: Date) -> String {
        date.formatted(date: .abbreviated, time: .omitted)
    }

    /// Produces a concise, human-friendly renewal countdown string.
    static func renewalCountdown(daysRemaining: Int) -> String {
        switch daysRemaining {
        case ...0:
            return "Renews today"
        case 1:
            return "Renews tomorrow"
        default:
            return "In \(daysRemaining) days"
        }
    }
}
