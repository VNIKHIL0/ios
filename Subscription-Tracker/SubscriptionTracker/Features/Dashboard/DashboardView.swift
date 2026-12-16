import SwiftUI

/// Home Dashboard summarizing recurring spend, counts, upcoming renewal, and quick navigation.
struct DashboardView: View {
    let store: SubscriptionStore
    @Binding var selectedTab: AppTab
    let onLockTapped: () -> Void

    @State private var viewModel: DashboardViewModel
    @State private var isPresentingAddSheet = false

    init(
        store: SubscriptionStore,
        selectedTab: Binding<AppTab>,
        onLockTapped: @escaping () -> Void
    ) {
        self.store = store
        self._selectedTab = selectedTab
        self.onLockTapped = onLockTapped
        self._viewModel = State(initialValue: DashboardViewModel(store: store))
    }

    var body: some View {
        ScrollView {
            if viewModel.isSearching {
                searchResultsContent
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
            } else {
                VStack(spacing: 18) {
                    // Hero Monthly Spend Card
                    monthlySpendHeroCard

                    // Summary Metrics Grid
                    HStack(spacing: 12) {
                        Button {
                            selectedTab = .subscriptions
                        } label: {
                            DashboardMetricCard(
                                title: "Total Plans",
                                value: "\(viewModel.totalSubscriptions)",
                                subtitle: "\(viewModel.inactiveSubscriptions) paused/cancelled",
                                systemImage: "square.stack.3d.up.fill",
                                tintColor: .indigo
                            )
                        }
                        .buttonStyle(.plain)

                        Button {
                            selectedTab = .subscriptions
                        } label: {
                            DashboardMetricCard(
                                title: "Active Plans",
                                value: "\(viewModel.activeSubscriptions)",
                                subtitle: "Counted in spend",
                                systemImage: "checkmark.seal.fill",
                                tintColor: .green
                            )
                        }
                        .buttonStyle(.plain)
                    }

                    // Next Renewal Section
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Renewing Next")
                                .font(.headline)
                            Spacer()
                            Button("See All") {
                                selectedTab = .subscriptions
                            }
                            .font(.subheadline.weight(.medium))
                        }

                        if let nextSub = viewModel.nextRenewingSubscription {
                            NavigationLink(value: nextSub.id) {
                                NextRenewalCard(subscription: nextSub)
                            }
                            .buttonStyle(.plain)
                        } else {
                            ContentUnavailableView(
                                "No Upcoming Renewals",
                                systemImage: "calendar.badge.checkmark",
                                description: Text("Add an active subscription to track its next billing date.")
                            )
                            .padding(.vertical, 12)
                            .background(
                                Color(.secondarySystemGroupedBackground),
                                in: RoundedRectangle(cornerRadius: 16, style: .continuous)
                            )
                        }
                    }

                    // Category Breakdown
                    if !viewModel.categoryBreakdown.isEmpty {
                        CategoryBreakdownCard(summaries: viewModel.categoryBreakdown)
                    }

                    // Navigation Entry Point to Subscription List
                    Button {
                        selectedTab = .subscriptions
                    } label: {
                        HStack {
                            Label("Manage All Subscriptions", systemImage: "list.bullet.rectangle.portrait")
                                .font(.headline)
                            Spacer()
                            Image(systemName: "arrow.right")
                                .font(.subheadline.weight(.semibold))
                        }
                        .padding(16)
                        .foregroundStyle(.white)
                        .background(Color.accentColor, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Overview")
        .searchable(
            text: $viewModel.searchText,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: "Search subscriptions"
        )
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    onLockTapped()
                } label: {
                    Image(systemName: "lock.fill")
                }
                .accessibilityLabel("Lock App")
            }

            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    isPresentingAddSheet = true
                } label: {
                    Image(systemName: "plus")
                        .fontWeight(.semibold)
                }
                .accessibilityLabel("Add Subscription")
            }
        }
        .sheet(isPresented: $isPresentingAddSheet) {
            AddEditSubscriptionView(store: store, mode: .add)
        }
    }

    @ViewBuilder
    private var searchResultsContent: some View {
        if viewModel.searchResults.isEmpty {
            ContentUnavailableView.search(text: viewModel.searchText)
                .padding(.top, 40)
        } else {
            VStack(alignment: .leading, spacing: 12) {
                Text("\(viewModel.searchResults.count) Matching Subscriptions")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)

                ForEach(viewModel.searchResults) { subscription in
                    NavigationLink(value: subscription.id) {
                        HStack(spacing: 12) {
                            SubscriptionRowCard(subscription: subscription)
                            Image(systemName: "chevron.right")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.tertiary)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(
                            Color(.secondarySystemGroupedBackground),
                            in: RoundedRectangle(cornerRadius: 16, style: .continuous)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var monthlySpendHeroCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("Monthly Recurring Spend", systemImage: "creditcard.fill")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.9))
                Spacer()
                Text("ACTIVE ONLY")
                    .font(.caption2.weight(.bold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(.white.opacity(0.2), in: Capsule())
                    .foregroundStyle(.white)
            }

            Text(FormattingService.currency(viewModel.combinedMonthlyCost))
                .font(.system(size: 38, weight: .bold, design: .rounded).monospacedDigit())
                .foregroundStyle(.white)

            HStack {
                Text("Projected \(FormattingService.currency(viewModel.projectedAnnualCost)) / year")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(.white.opacity(0.85))
                Spacer()
            }
        }
        .padding(20)
        .background(
            LinearGradient(
                colors: [Color.accentColor, Color(red: 0.16, green: 0.22, blue: 0.68)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 20, style: .continuous)
        )
        .shadow(color: Color.accentColor.opacity(0.25), radius: 12, x: 0, y: 6)
    }
}
