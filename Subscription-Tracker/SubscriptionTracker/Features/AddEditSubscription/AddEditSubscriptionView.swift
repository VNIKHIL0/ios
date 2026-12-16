import SwiftUI

/// Modal form for adding a new subscription or editing an existing one.
struct AddEditSubscriptionView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: AddEditSubscriptionViewModel

    init(store: SubscriptionStore, mode: SubscriptionFormMode) {
        self._viewModel = State(initialValue: AddEditSubscriptionViewModel(store: store, mode: mode))
    }

    var body: some View {
        NavigationStack {
            Form {
                if let validationError = viewModel.validationError {
                    Section {
                        Label(validationError, systemImage: "exclamationmark.triangle.fill")
                            .foregroundStyle(.red)
                            .font(.subheadline)
                    }
                }

                Section("Service") {
                    TextField("Service Name (e.g. Netflix, iCloud+)", text: $viewModel.serviceName)
                        .textInputAutocapitalization(.words)

                    Picker("Category", selection: $viewModel.category) {
                        ForEach(SubscriptionCategory.allCases) { category in
                            Label(category.rawValue, systemImage: category.systemIconName)
                                .tag(category)
                        }
                    }
                }

                Section("Billing") {
                    HStack {
                        Text("Cost")
                        Spacer()
                        TextField("0.00", text: $viewModel.costString)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }

                    Picker("Billing Cycle", selection: $viewModel.billingCycle) {
                        ForEach(BillingCycle.allCases) { cycle in
                            Text(cycle.displayName).tag(cycle)
                        }
                    }
                    .pickerStyle(.segmented)

                    DatePicker(
                        "Start Date",
                        selection: $viewModel.startDate,
                        displayedComponents: .date
                    )
                }

                Section("Status") {
                    Picker("Status", selection: $viewModel.status) {
                        ForEach(SubscriptionStatus.allCases) { status in
                            Text(status.rawValue).tag(status)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Notes") {
                    TextField("Optional plan notes, shared members, or reminders…", text: $viewModel.notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle(viewModel.mode.navigationTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button(viewModel.mode.saveButtonTitle) {
                        if viewModel.save() {
                            dismiss()
                        }
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}
