//
//  TransactionFilterSheet.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI

/// The filter & sort sheet for the transactions list. Edits a local draft of
/// the `TransactionQuery` and hands it back on "Apply", so cancelling leaves
/// the list untouched.
struct TransactionFilterSheet: View {
    @Environment(\.dismiss) private var dismiss

    @State private var draft: TransactionQuery
    @State private var useDateRange: Bool

    let categories: [Category]
    let accounts: [Account]
    let onApply: (TransactionQuery) -> Void

    init(
        query: TransactionQuery,
        categories: [Category],
        accounts: [Account],
        onApply: @escaping (TransactionQuery) -> Void
    ) {
        _draft = State(initialValue: query)
        _useDateRange = State(initialValue: query.startDate != nil || query.endDate != nil)
        self.categories = categories
        self.accounts = accounts
        self.onApply = onApply
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Sort") {
                    Picker("Order", selection: $draft.sortOrder) {
                        ForEach(TransactionSortOrder.allCases) { order in
                            Text(order.title).tag(order)
                        }
                    }
                }

                Section("Type") {
                    Picker("Type", selection: $draft.type) {
                        ForEach(TransactionTypeFilter.allCases) { type in
                            Text(type.title).tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Category") {
                    Picker("Category", selection: $draft.categoryId) {
                        Text("All").tag(UUID?.none)
                        ForEach(categories) { category in
                            Text(category.name).tag(UUID?.some(category.id))
                        }
                    }
                }

                Section("Account") {
                    Picker("Account", selection: $draft.accountId) {
                        Text("All").tag(UUID?.none)
                        ForEach(accounts) { account in
                            Text(account.name).tag(UUID?.some(account.id))
                        }
                    }
                }

                Section("Date Range") {
                    Toggle("Filter by date", isOn: $useDateRange.animation())
                    if useDateRange {
                        DatePicker(
                            "From",
                            selection: Binding(
                                get: { draft.startDate ?? Date() },
                                set: { draft.startDate = $0 }
                            ),
                            displayedComponents: .date
                        )
                        DatePicker(
                            "To",
                            selection: Binding(
                                get: { draft.endDate ?? Date() },
                                set: { draft.endDate = $0 }
                            ),
                            displayedComponents: .date
                        )
                    }
                }

                Section {
                    Button("Reset Filters", role: .destructive) {
                        draft = TransactionQuery(searchText: draft.searchText)
                        useDateRange = false
                    }
                }
            }
            .navigationTitle("Filter & Sort")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Apply") {
                        if !useDateRange {
                            draft.startDate = nil
                            draft.endDate = nil
                        }
                        onApply(draft)
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

#Preview {
    TransactionFilterSheet(
        query: TransactionQuery(),
        categories: [Category(name: "Food", type: .expense, iconName: "fork.knife", colorHex: "#FF9500")],
        accounts: [Account(name: "Bank", type: .bank, balance: .zero())],
        onApply: { _ in }
    )
}
