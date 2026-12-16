import SwiftUI

/// Displays active monthly spend grouped by category with proportional progress bars.
struct CategoryBreakdownCard: View {
    let summaries: [CategorySpendSummary]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Spend by Category")
                .font(.headline)

            ForEach(summaries.prefix(5)) { item in
                VStack(spacing: 6) {
                    HStack {
                        Label(item.category.rawValue, systemImage: item.category.systemIconName)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.primary)
                        Spacer()
                        Text("\(FormattingService.currency(item.monthlyTotal))/mo")
                            .font(.subheadline.weight(.semibold).monospacedDigit())
                            .foregroundStyle(.secondary)
                    }

                    GeometryReader { proxy in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Color(.tertiarySystemFill))
                                .frame(height: 6)
                            Capsule()
                                .fill(item.category.tintColor)
                                .frame(width: max(8, proxy.size.width * item.shareOfSpend), height: 6)
                        }
                    }
                    .frame(height: 6)
                }
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}
