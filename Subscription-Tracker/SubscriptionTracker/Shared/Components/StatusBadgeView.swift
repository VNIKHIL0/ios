import SwiftUI

/// Compact capsule badge indicating subscription status (Active, Paused, Cancelled).
struct StatusBadgeView: View {
    let status: SubscriptionStatus

    var body: some View {
        Label(status.rawValue, systemImage: status.systemIconName)
            .font(.caption2.weight(.semibold))
            .foregroundStyle(status.badgeColor)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(status.badgeColor.opacity(0.14), in: Capsule())
            .accessibilityLabel("Status: \(status.rawValue)")
    }
}
