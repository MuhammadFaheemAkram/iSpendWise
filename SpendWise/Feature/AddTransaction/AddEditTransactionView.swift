//
//  AddEditTransactionView.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI

/// The add/edit transaction form, presented as a sheet. Reused for both modes:
/// pass an `editingId` to edit an existing transaction.
struct AddEditTransactionView: View {
    @Environment(AppEnvironment.self) private var environment
    @Environment(\.dismiss) private var dismiss

    let editingId: UUID?
    @State private var model: AddEditTransactionViewModel?

    var body: some View {
        NavigationStack {
            Group {
                if let model {
                    form(model: model)
                } else {
                    LoadingView()
                }
            }
        }
        .task {
            if model == nil {
                let created = AddEditTransactionViewModel(environment: environment, editing: editingId)
                created.load()
                model = created
            }
        }
    }

    @ViewBuilder
    private func form(model: AddEditTransactionViewModel) -> some View {
        let state = model.state

        Form {
            Section {
                AmountField(
                    amount: Binding(get: { state.amount }, set: { model.setAmount($0) }),
                    currencyCode: model.currencyCode,
                    tint: state.type == .income ? Theme.Colors.income : Theme.Colors.expense,
                    error: state.amountError
                )
                .listRowBackground(Color.clear)

                Picker("Type", selection: Binding(get: { state.type }, set: { model.setType($0) })) {
                    ForEach(TransactionType.allCases) { type in
                        Text(type.title).tag(type)
                    }
                }
                .pickerStyle(.segmented)
            }

            Section("Details") {
                SpendTextField(
                    title: "Title",
                    text: Binding(get: { state.title }, set: { model.setTitle($0) }),
                    placeholder: "e.g. Groceries",
                    error: state.titleError
                )

                categoryPicker(model: model, state: state)
                accountPicker(model: model, state: state)

                DatePicker(
                    "Date",
                    selection: Binding(get: { state.date }, set: { model.setDate($0) }),
                    in: ...Date(),
                    displayedComponents: .date
                )
            }

            Section("Notes") {
                SpendTextField(
                    title: "Notes",
                    text: Binding(get: { state.note }, set: { model.setNote($0) }),
                    placeholder: "Optional",
                    axis: .vertical
                )
            }
        }
        .navigationTitle(state.navigationTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    if model.save() { dismiss() }
                }
                .fontWeight(.semibold)
            }
        }
        .sensoryFeedback(.success, trigger: state.didSave)
    }

    @ViewBuilder
    private func categoryPicker(model: AddEditTransactionViewModel, state: AddTransactionState) -> some View {
        Picker(
            "Category",
            selection: Binding(get: { state.categoryId }, set: { model.setCategory($0) })
        ) {
            ForEach(state.selectableCategories) { category in
                Label(category.name, systemImage: category.iconName)
                    .tag(UUID?.some(category.id))
            }
        }
        if let error = state.categoryError {
            Text(error).font(Theme.Typography.caption).foregroundStyle(Theme.Colors.expense)
        }
    }

    @ViewBuilder
    private func accountPicker(model: AddEditTransactionViewModel, state: AddTransactionState) -> some View {
        Picker(
            "Account",
            selection: Binding(get: { state.accountId }, set: { model.setAccount($0) })
        ) {
            ForEach(state.accounts) { account in
                Label(account.name, systemImage: account.type.iconName)
                    .tag(UUID?.some(account.id))
            }
        }
        if let error = state.accountError {
            Text(error).font(Theme.Typography.caption).foregroundStyle(Theme.Colors.expense)
        }
    }
}

#Preview {
    AddEditTransactionView(editingId: nil)
        .environment(AppEnvironment.preview())
}
