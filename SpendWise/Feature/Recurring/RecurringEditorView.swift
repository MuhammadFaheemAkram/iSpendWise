//
//  RecurringEditorView.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI

/// Add/edit form for a recurring transaction.
struct RecurringEditorView: View {
    @Environment(\.dismiss) private var dismiss

    enum Mode: Identifiable {
        case add
        case edit(RecurringTransaction)
        var id: String {
            switch self {
            case .add: return "add"
            case .edit(let recurring): return "edit-\(recurring.id)"
            }
        }
    }

    let mode: Mode
    let currencyCode: String
    let categories: [Category]
    let accounts: [Account]
    let onSave: (RecurringTransaction, Bool) -> Void

    @State private var title: String
    @State private var amount: String
    @State private var type: TransactionType
    @State private var categoryId: UUID?
    @State private var accountId: UUID?
    @State private var frequency: RecurrenceFrequency
    @State private var startDate: Date
    @State private var note: String
    @State private var titleError: String?
    @State private var amountError: String?

    private let editingId: UUID?
    private let editingIsEnabled: Bool

    init(
        mode: Mode,
        currencyCode: String,
        categories: [Category],
        accounts: [Account],
        onSave: @escaping (RecurringTransaction, Bool) -> Void
    ) {
        self.mode = mode
        self.currencyCode = currencyCode
        self.categories = categories
        self.accounts = accounts
        self.onSave = onSave
        switch mode {
        case .add:
            _title = State(initialValue: "")
            _amount = State(initialValue: "")
            _type = State(initialValue: .expense)
            _categoryId = State(initialValue: categories.first { $0.type == .expense }?.id)
            _accountId = State(initialValue: accounts.first?.id)
            _frequency = State(initialValue: .monthly)
            _startDate = State(initialValue: Date())
            _note = State(initialValue: "")
            editingId = nil
            editingIsEnabled = true
        case .edit(let recurring):
            _title = State(initialValue: recurring.title)
            _amount = State(initialValue: NSDecimalNumber(decimal: recurring.amount.amount).stringValue)
            _type = State(initialValue: recurring.type)
            _categoryId = State(initialValue: recurring.categoryId)
            _accountId = State(initialValue: recurring.accountId)
            _frequency = State(initialValue: recurring.frequency)
            _startDate = State(initialValue: recurring.startDate)
            _note = State(initialValue: recurring.note ?? "")
            editingId = recurring.id
            editingIsEnabled = recurring.isEnabled
        }
    }

    private var selectableCategories: [Category] {
        categories.filter { $0.type == type }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Type", selection: $type) {
                        ForEach(TransactionType.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: type) { _, _ in
                        if let id = categoryId, !selectableCategories.contains(where: { $0.id == id }) {
                            categoryId = selectableCategories.first?.id
                        }
                    }
                    HStack {
                        Text(currencyCode).foregroundStyle(Theme.Colors.secondaryText)
                        TextField("0", text: $amount).keyboardType(.decimalPad)
                    }
                    if let amountError {
                        Text(amountError).font(Theme.Typography.caption).foregroundStyle(Theme.Colors.expense)
                    }
                }

                Section("Details") {
                    SpendTextField(title: "Title", text: $title, placeholder: "e.g. Rent", error: titleError)
                    Picker("Category", selection: $categoryId) {
                        ForEach(selectableCategories) { category in
                            Label(category.name, systemImage: category.iconName).tag(UUID?.some(category.id))
                        }
                    }
                    Picker("Account", selection: $accountId) {
                        ForEach(accounts) { account in
                            Label(account.name, systemImage: account.type.iconName).tag(UUID?.some(account.id))
                        }
                    }
                }

                Section("Schedule") {
                    Picker("Frequency", selection: $frequency) {
                        ForEach(RecurrenceFrequency.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    DatePicker("Starts", selection: $startDate, displayedComponents: .date)
                }

                Section("Notes") {
                    SpendTextField(title: "Notes", text: $note, placeholder: "Optional", axis: .vertical)
                }
            }
            .navigationTitle(editingId == nil ? "New Recurring" : "Edit Recurring")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Save", action: save).fontWeight(.semibold) }
            }
        }
    }

    private func save() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        titleError = trimmedTitle.isEmpty ? "Title is required" : nil

        let parsedAmount = AddEditTransactionViewModel.parseAmount(amount)
        if parsedAmount == nil || parsedAmount! <= 0 {
            amountError = "Enter an amount greater than zero"
        } else {
            amountError = nil
        }

        guard titleError == nil, let amountValue = parsedAmount, amountValue > 0,
              let categoryId, let accountId else { return }

        let note = note.trimmingCharacters(in: .whitespacesAndNewlines)
        let recurring = RecurringTransaction(
            id: editingId ?? UUID(),
            title: trimmedTitle,
            amount: Money(amount: amountValue, currencyCode: currencyCode),
            type: type,
            categoryId: categoryId,
            accountId: accountId,
            frequency: frequency,
            startDate: startDate,
            isEnabled: editingIsEnabled,
            note: note.isEmpty ? nil : note
        )
        onSave(recurring, editingId == nil)
        dismiss()
    }
}
