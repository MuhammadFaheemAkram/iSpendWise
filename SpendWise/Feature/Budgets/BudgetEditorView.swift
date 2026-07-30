//
//  BudgetEditorView.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI

/// Add/edit form for a monthly budget. On add, the category is chosen from the
/// categories that don't yet have a budget this month; on edit, the category is
/// fixed and only the limit changes.
struct BudgetEditorView: View {
    @Environment(\.dismiss) private var dismiss

    enum Mode: Identifiable {
        case add
        case edit(Budget)
        var id: String {
            switch self {
            case .add: return "add"
            case .edit(let budget): return "edit-\(budget.id)"
            }
        }
    }

    let mode: Mode
    let month: String
    let currencyCode: String
    let availableCategories: [Category]
    let categoryName: (UUID) -> String?
    let onSave: (Budget, Bool) -> Void

    @State private var categoryId: UUID?
    @State private var limit: String
    @State private var limitError: String?

    private let editingBudget: Budget?

    init(
        mode: Mode,
        month: String,
        currencyCode: String,
        availableCategories: [Category],
        categoryName: @escaping (UUID) -> String?,
        onSave: @escaping (Budget, Bool) -> Void
    ) {
        self.mode = mode
        self.month = month
        self.currencyCode = currencyCode
        self.availableCategories = availableCategories
        self.categoryName = categoryName
        self.onSave = onSave
        switch mode {
        case .add:
            _categoryId = State(initialValue: availableCategories.first?.id)
            _limit = State(initialValue: "")
            editingBudget = nil
        case .edit(let budget):
            _categoryId = State(initialValue: budget.categoryId)
            _limit = State(initialValue: NSDecimalNumber(decimal: budget.limit.amount).stringValue)
            editingBudget = budget
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Category") {
                    if editingBudget == nil {
                        if availableCategories.isEmpty {
                            Text("Every expense category already has a budget this month.")
                                .font(Theme.Typography.caption)
                                .foregroundStyle(Theme.Colors.secondaryText)
                        } else {
                            Picker("Category", selection: $categoryId) {
                                ForEach(availableCategories) { category in
                                    Label(category.name, systemImage: category.iconName)
                                        .tag(UUID?.some(category.id))
                                }
                            }
                        }
                    } else if let id = categoryId {
                        LabeledContent("Category", value: categoryName(id) ?? "—")
                    }
                }

                Section("Monthly Limit") {
                    HStack {
                        Text(currencyCode).foregroundStyle(Theme.Colors.secondaryText)
                        TextField("0", text: $limit)
                            .keyboardType(.decimalPad)
                    }
                    if let limitError {
                        Text(limitError)
                            .font(Theme.Typography.caption)
                            .foregroundStyle(Theme.Colors.expense)
                    }
                }

                Section {
                    LabeledContent("Month", value: month.monthKeyDisplayName)
                }
            }
            .navigationTitle(editingBudget == nil ? "New Budget" : "Edit Budget")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .fontWeight(.semibold)
                        .disabled(editingBudget == nil && availableCategories.isEmpty)
                }
            }
        }
    }

    private func save() {
        guard let categoryId else { return }
        guard let amount = AddEditTransactionViewModel.parseAmount(limit), amount > 0 else {
            limitError = "Enter a limit greater than zero"
            return
        }
        let budget = Budget(
            id: editingBudget?.id ?? UUID(),
            categoryId: categoryId,
            month: month,
            limit: Money(amount: amount, currencyCode: currencyCode)
        )
        onSave(budget, editingBudget == nil)
        dismiss()
    }
}
