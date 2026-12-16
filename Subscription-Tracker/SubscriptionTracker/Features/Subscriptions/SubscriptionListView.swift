import SwiftUI

/// Scrollable list of subscriptions with search, category/status filtering, and swipe-to-delete.
struct SubscriptionListView: View {
    let store: SubscriptionStore
    @State private var viewModel: SubscriptionListViewModel
    @State private var isPresentingAddSheet = false

    init(store: SubscriptionStore) {
        self.store = store
        self._viewModel = State(initialValue: SubscriptionListViewModel(store: store))
    }

    var body: some View {
        VStack(spacing: 0) {
            CategoryFilterBar(selectedCategory: $viewModel.selectedCategory)
                .background(Color(.systemGroupedBackground))

            if viewModel.filteredSubscriptions.isEmpty {
                Spacer()
                ContentUnavailableView {
                    Label("No Subscriptions Found", systemImage: "magnifyingglass")
                } description: {
                    Text("Try adjusting your search or category filter, or add a new subscription.")
                } actions: {
                    if !viewModel.searchText.isEmpty || viewModel.selectedCategory != nil || viewModel.selectedStatus != nil {
                        Button("Clear Filters") {
                            viewModel.clearFilters()
                        }
                        .buttonStyle(.bordered)
                    }
                    Button("Add Subscription") {
                        isPresentingAddSheet = true
                    }
                    .buttonStyle(.borderedProminent)
                }
                Spacer()
            } else {
                List {
                    Section {
                        ForEach(viewModel.filteredSubscriptions) { subscription in
                            NavigationLink(value: subscription.id) {
                                SubscriptionRowCard(subscription: subscription)
                            }
                        }
                        .onDelete(perform: viewModel.delete)
                    } header: {
                        HStack {
                            Text("\(viewModel.filteredSubscriptions.count) Subscriptions")
                            Spacer()
                            Text("Active: \(FormattingService.currency(viewModel.filteredActiveMonthlyCost))/mo")
                        }
                        .font(.caption.weight(.semibold))
                        .textCase(nil)
                    }
                }
                .listStyle(.insetGrouped)
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Subscriptions")
        .searchable(
            text: $viewModel.searchText,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: "Search by service name"
        )
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Picker("Status", selection: $viewModel.selectedStatus) {
                        Text("All Statuses").tag(Optional<SubscriptionStatus>.none)
                        ForEach(SubscriptionStatus.allCases) { status in
                            Label(status.rawValue, systemImage: status.systemIconName)
                                .tag(Optional(status))
                        }
                    }
                } label: {
                    Image(systemName: viewModel.selectedStatus == nil ? "line.3.horizontal.decrease.circle" : "line.3.horizontal.decrease.circle.fill")
                }
                .accessibilityLabel("Filter by Status")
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
}
