//
//  AccountEditorView.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI

/// Add/edit form for an account: name, type, and starting balance.
struct AccountEditorView: View {
    @Environment(\.dismiss) private var dismiss

    enum Mode: Identifiable {
        case add
        case edit(Account)
        var id: String {
            switch self {
            case .add: return "add"
            case .edit(let account): return "edit-\(account.id)"
            }
        }
    }

    let mode: Mode
    let currencyCode: String
    let onSave: (Account, Bool) -> Void

    @State private var name: String
    @State private var type: AccountType
    @State private var balance: String
    @State private var nameError: String?

    private let editingId: UUID?

    init(mode: Mode, currencyCode: String, onSave: @escaping (Account, Bool) -> Void) {
        self.mode = mode
        self.currencyCode = currencyCode
        self.onSave = onSave
        switch mode {
        case .add:
            _name = State(initialValue: "")
            _type = State(initialValue: .cash)
            _balance = State(initialValue: "")
            editingId = nil
        case .edit(let account):
            _name = State(initialValue: account.name)
            _type = State(initialValue: account.type)
            _balance = State(initialValue: NSDecimalNumber(decimal: account.balance.amount).stringValue)
            editingId = account.id
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Details") {
                    SpendTextField(
                        title: "Name",
                        text: $name,
                        placeholder: "e.g. Checking",
                        error: nameError
                    )
                    Picker("Type", selection: $type) {
                        ForEach(AccountType.allCases) { accountType in
                            Label(accountType.title, systemImage: accountType.iconName).tag(accountType)
                        }
                    }
                }

                Section("Starting Balance") {
                    HStack {
                        Text(currencyCode)
                            .foregroundStyle(Theme.Colors.secondaryText)
                        TextField("0", text: $balance)
                            .keyboardType(.decimalPad)
                    }
                }
            }
            .navigationTitle(editingId == nil ? "New Account" : "Edit Account")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save).fontWeight(.semibold)
                }
            }
        }
    }

    private func save() {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            nameError = "Name is required"
            return
        }
        let amount = AddEditTransactionViewModel.parseAmount(balance) ?? 0
        let account = Account(
            id: editingId ?? UUID(),
            name: trimmed,
            type: type,
            balance: Money(amount: amount, currencyCode: currencyCode)
        )
        onSave(account, editingId == nil)
        dismiss()
    }
}

#Preview {
    AccountEditorView(mode: .add, currencyCode: "USD") { _, _ in }
}
