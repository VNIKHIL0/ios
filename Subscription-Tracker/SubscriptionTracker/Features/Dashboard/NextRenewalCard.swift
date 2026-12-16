import SwiftUI

/// Highlights the active subscription renewing next with a direct link to its details.
struct NextRenewalCard: View {
    let subscription: Subscription

    private var renewalDate: Date {
        subscription.nextRenewalDate()
    }

    private var daysRemaining: Int {
        subscription.daysUntilRenewal()
    }

    var body: some View {
        HStack(spacing: 14) {
            ServiceThumbnailView(category: subscription.category, size: 48)

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(subscription.serviceName)
                        .font(.headline)
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                    Spacer(minLength: 4)
                    Text(FormattingService.currency(subscription.cost))
                        .font(.subheadline.weight(.semibold).monospacedDigit())
                        .foregroundStyle(.primary)
                }

                HStack {
                    Text("Renews \(FormattingService.mediumDate(renewalDate))")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text(FormattingService.renewalCountdown(daysRemaining: daysRemaining))
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(daysRemaining <= 3 ? .orange : Color.accentColor)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(
                            (daysRemaining <= 3 ? Color.orange : Color.accentColor).opacity(0.14),
                            in: Capsule()
                        )
                }
            }

            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}
