import SwiftUI

/// Displays full details of a selected subscription with Edit, Status, and Delete actions.
struct SubscriptionDetailView: View {
    let store: SubscriptionStore
    @Environment(\.dismiss) private var dismiss

    @State private var viewModel: SubscriptionDetailViewModel
    @State private var isPresentingEditSheet = false
    @State private var isConfirmingDelete = false

    init(store: SubscriptionStore, subscriptionID: UUID) {
        self.store = store
        self._viewModel = State(
            initialValue: SubscriptionDetailViewModel(store: store, subscriptionID: subscriptionID)
        )
    }

    var body: some View {
        Group {
            if let subscription = viewModel.subscription {
                detailContent(for: subscription)
            } else {
                ContentUnavailableView(
                    "Subscription Removed",
                    systemImage: "trash",
                    description: Text("This subscription is no longer in your tracker.")
                )
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if viewModel.subscription != nil {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Edit") {
                        isPresentingEditSheet = true
                    }
                    .fontWeight(.semibold)
                }
            }
        }
        .sheet(isPresented: $isPresentingEditSheet) {
            if let subscription = viewModel.subscription {
                AddEditSubscriptionView(store: store, mode: .edit(subscription))
            }
        }
        .confirmationDialog(
            "Delete Subscription?",
            isPresented: $isConfirmingDelete,
            titleVisibility: .visible
        ) {
            Button("Delete Subscription", role: .destructive) {
                viewModel.deleteSubscription()
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Removing this subscription updates your monthly recurring spend immediately.")
        }
    }

    @ViewBuilder
    private func detailContent(for subscription: Subscription) -> some View {
        List {
            // Header Card
            Section {
                HStack(spacing: 16) {
                    ServiceThumbnailView(category: subscription.category, size: 60)

                    VStack(alignment: .leading, spacing: 6) {
                        Text(subscription.serviceName)
                            .font(.title2.bold())
                        HStack(spacing: 8) {
                            StatusBadgeView(status: subscription.status)
                            Text(subscription.category.rawValue)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .padding(.vertical, 6)
            }

            // Billing & Renewal Details
            Section("Billing & Renewal") {
                detailRow(
                    title: "Plan Cost",
                    value: "\(FormattingService.currency(subscription.cost))\(subscription.billingCycle.shortSuffix)",
                    systemImage: "dollarsign.circle.fill",
                    tint: .green
                )

                detailRow(
                    title: "Monthly Equivalent",
                    value: subscription.status.countsTowardMonthlySpend
                        ? "\(FormattingService.currency(subscription.normalizedMonthlyCost))/mo"
                        : "\(FormattingService.currency(0))/mo (Excluded)",
                    systemImage: "chart.bar.fill",
                    tint: .indigo
                )

                detailRow(
                    title: "Billing Cycle",
                    value: subscription.billingCycle.displayName,
                    systemImage: "arrow.triangle.2.circlepath",
                    tint: .blue
                )

                detailRow(
                    title: "Next Renewal",
                    value: FormattingService.mediumDate(subscription.nextRenewalDate()),
                    systemImage: "calendar",
                    tint: .orange
                )

                detailRow(
                    title: "Start Date",
                    value: FormattingService.mediumDate(subscription.startDate),
                    systemImage: "clock.fill",
                    tint: .secondary
                )
            }

            // Status Tracking
            Section {
                Picker("Subscription Status", selection: Binding(
                    get: { subscription.status },
                    set: { viewModel.updateStatus(to: $0) }
                )) {
                    ForEach(SubscriptionStatus.allCases) { status in
                        Text(status.rawValue).tag(status)
                    }
                }
                .pickerStyle(.segmented)
            } header: {
                Text("Status")
            } footer: {
                Text("Only Active subscriptions are counted in your combined monthly recurring spend.")
            }

            // Notes
            Section("Notes") {
                if subscription.notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text("No notes added.")
                        .foregroundStyle(.secondary)
                        .italic()
                } else {
                    Text(subscription.notes)
                        .foregroundStyle(.primary)
                }
            }

            // Delete Action
            Section {
                Button(role: .destructive) {
                    isConfirmingDelete = true
                } label: {
                    HStack {
                        Spacer()
                        Label("Delete Subscription", systemImage: "trash")
                            .fontWeight(.semibold)
                        Spacer()
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    private func detailRow(title: String, value: String, systemImage: String, tint: Color) -> some View {
        HStack {
            Label {
                Text(title)
            } icon: {
                Image(systemName: systemImage)
                    .foregroundStyle(tint)
            }
            Spacer()
            Text(value)
                .font(.subheadline.weight(.medium).monospacedDigit())
                .foregroundStyle(.secondary)
        }
    }
}
