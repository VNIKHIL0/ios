import SwiftUI

/// Lifecycle status of a subscription. Only `.active` subscriptions contribute to monthly spend.
enum SubscriptionStatus: String, CaseIterable, Codable, Identifiable, Sendable {
    case active = "Active"
    case paused = "Paused"
    case cancelled = "Cancelled"

    var id: String { rawValue }

    /// Whether this status should be included in recurring monthly cost totals.
    var countsTowardMonthlySpend: Bool {
        self == .active
    }

    /// Semantic badge color for status pills.
    var badgeColor: Color {
        switch self {
        case .active: return .green
        case .paused: return .orange
        case .cancelled: return .secondary
        }
    }

    /// SF Symbol representing the status.
    var systemIconName: String {
        switch self {
        case .active: return "checkmark.circle.fill"
        case .paused: return "pause.circle.fill"
        case .cancelled: return "xmark.circle.fill"
        }
    }
}
