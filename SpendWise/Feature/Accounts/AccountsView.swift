//
//  AccountsView.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI

/// Manage accounts with derived balances. Reached from the Budgets "More" menu.
struct AccountsView: View {
    @Environment(AppEnvironment.self) private var environment
    @State private var model: AccountsViewModel?
    @State private var editor: AccountEditorView.Mode?

    var body: some View {
        Group {
            if let model {
                content(model: model)
            } else {
                LoadingView()
            }
        }
        .navigationTitle("Accounts")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { editor = .add } label: { Image(systemName: "plus") }
                    .accessibilityLabel("Add Account")
            }
        }
        .sheet(item: $editor) { mode in
            AccountEditorView(mode: mode, currencyCode: environment.settingsStore.currencyCode) { account, isNew in
                model?.save(account, isNew: isNew)
            }
        }
        .task {
            let created = model ?? {
                let vm = AccountsViewModel(environment: environment)
                self.model = vm
                return vm
            }()
            await created.observe()
        }
    }

    @ViewBuilder
    private func content(model: AccountsViewModel) -> some View {
        Group {
            if model.balances.isEmpty {
                EmptyStateView(
                    systemImage: "creditcard",
                    title: "No Accounts",
                    message: "Add a cash, bank, or wallet account to track balances.",
                    actionTitle: "Add Account",
                    action: { editor = .add }
                )
            } else {
                List {
                    Section {
                        ForEach(model.balances) { item in
                            Button {
                                editor = .edit(item.account)
                            } label: {
                                row(item)
                            }
                            .buttonStyle(.plain)
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    model.delete(id: item.account.id)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                    } footer: {
                        HStack {
                            Text("Total")
                            Spacer()
                            Text(model.totalBalance.formatted).fontWeight(.semibold)
                        }
                        .font(Theme.Typography.body)
                        .foregroundStyle(Theme.Colors.primaryText)
                        .padding(.top, Theme.Spacing.sm)
                    }
                }
            }
        }
        .alert(
            "Can't Delete",
            isPresented: Binding(
                get: { model.errorMessage != nil },
                set: { if !$0 { model.errorMessage = nil } }
            )
        ) {
            Button("OK", role: .cancel) { model.errorMessage = nil }
        } message: {
            Text(model.errorMessage ?? "")
        }
    }

    private func row(_ item: AccountBalance) -> some View {
        HStack(spacing: Theme.Spacing.md) {
            ZStack {
                Circle().fill(Theme.Colors.accent.opacity(0.15))
                Image(systemName: item.account.type.iconName).foregroundStyle(Theme.Colors.accent)
            }
            .frame(width: 36, height: 36)
            VStack(alignment: .leading, spacing: 2) {
                Text(item.account.name)
                Text(item.account.type.title)
                    .font(Theme.Typography.caption)
                    .foregroundStyle(Theme.Colors.secondaryText)
            }
            Spacer()
            Text(item.balance.formatted)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(item.balance.amount < 0 ? Theme.Colors.expense : Theme.Colors.primaryText)
        }
    }
}

#Preview {
    NavigationStack {
        AccountsView().environment(AppEnvironment.preview())
    }
}
