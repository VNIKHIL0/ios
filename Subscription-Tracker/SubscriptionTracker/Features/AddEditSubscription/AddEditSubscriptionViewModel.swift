import Foundation
import Observation

/// Determines whether the form is creating a new subscription or editing an existing one.
enum SubscriptionFormMode {
    case add
    case edit(Subscription)

    var navigationTitle: String {
        switch self {
        case .add: return "Add Subscription"
        case .edit: return "Edit Subscription"
        }
    }

    var saveButtonTitle: String {
        switch self {
        case .add: return "Add"
        case .edit: return "Save"
        }
    }
}

/// ViewModel handling form state, input validation, and persistence for Add/Edit Subscription.
@MainActor
@Observable
final class AddEditSubscriptionViewModel {
    private let store: SubscriptionStore
    let mode: SubscriptionFormMode

    var serviceName: String
    var category: SubscriptionCategory
    var costString: String
    var billingCycle: BillingCycle
    var startDate: Date
    var status: SubscriptionStatus
    var notes: String
    var validationError: String?

    init(store: SubscriptionStore, mode: SubscriptionFormMode) {
        self.store = store
        self.mode = mode

        switch mode {
        case .add:
            self.serviceName = ""
            self.category = .entertainment
            self.costString = ""
            self.billingCycle = .monthly
            self.startDate = .now
            self.status = .active
            self.notes = ""
        case .edit(let existing):
            self.serviceName = existing.serviceName
            self.category = existing.category
            self.costString = String(format: "%.2f", existing.cost)
            self.billingCycle = existing.billingCycle
            self.startDate = existing.startDate
            self.status = existing.status
            self.notes = existing.notes
        }
    }

    /// Validates user inputs and commits the new or updated subscription to `SubscriptionStore`.
    /// - Returns: `true` if validation succeeded and the record was saved.
    @discardableResult
    func save() -> Bool {
        validationError = nil
        let trimmedName = serviceName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            validationError = "Please enter a service name."
            return false
        }

        let normalizedCostText = costString
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: ",", with: ".")
        guard let parsedCost = Double(normalizedCostText), parsedCost > 0 else {
            validationError = "Please enter a valid cost greater than 0."
            return false
        }

        let trimmedNotes = notes.trimmingCharacters(in: .whitespacesAndNewlines)

        switch mode {
        case .add:
            let newSubscription = Subscription(
                serviceName: trimmedName,
                category: category,
                cost: parsedCost,
                billingCycle: billingCycle,
                startDate: startDate,
                status: status,
                notes: trimmedNotes
            )
            store.add(newSubscription)

        case .edit(let existing):
            let updated = Subscription(
                id: existing.id,
                serviceName: trimmedName,
                category: category,
                cost: parsedCost,
                billingCycle: billingCycle,
                startDate: startDate,
                status: status,
                notes: trimmedNotes
            )
            store.update(updated)
        }

        return true
    }
}
