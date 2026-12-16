import SwiftUI

/// Card-styled row presenting key subscription details in the scrollable list.
struct SubscriptionRowCard: View {
    let subscription: Subscription

    var body: some View {
        HStack(spacing: 14) {
            ServiceThumbnailView(category: subscription.category, size: 46)

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Text(subscription.serviceName)
                        .font(.headline)
                        .foregroundStyle(.primary)
                        .lineLimit(1)

                    Spacer(minLength: 4)

                    Text("\(FormattingService.currency(subscription.cost))\(subscription.billingCycle.shortSuffix)")
                        .font(.subheadline.weight(.semibold).monospacedDigit())
                        .foregroundStyle(subscription.status == .active ? .primary : .secondary)
                }

                HStack(spacing: 8) {
                    Text("\(subscription.billingCycle.displayName) • Renews \(FormattingService.mediumDate(subscription.nextRenewalDate()))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)

                    Spacer(minLength: 4)

                    StatusBadgeView(status: subscription.status)
                }
            }
        }
        .padding(.vertical, 6)
    }
}
