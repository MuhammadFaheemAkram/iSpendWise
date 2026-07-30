//
//  TransactionsView.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI

/// Tab root for the transactions list: searchable, filterable, sortable, with
/// swipe-to-delete and navigation into a transaction's detail.
struct TransactionsView: View {
    @Environment(AppEnvironment.self) private var environment
    @Environment(Router.self) private var router
    @State private var model: TransactionsViewModel?
    @State private var isShowingFilters = false

    var body: some View {
        Group {
            if let model {
                content(model: model)
            } else {
                LoadingView()
            }
        }
        .navigationTitle("Transactions")
        .task {
            let model = model ?? {
                let created = TransactionsViewModel(environment: environment)
                self.model = created
                return created
            }()
            await model.observe()
        }
    }

    @ViewBuilder
    private func content(model: TransactionsViewModel) -> some View {
        let state = model.state

        Group {
            if state.isLoading {
                LoadingView()
            } else if state.isStoreEmpty {
                EmptyStateView(
                    systemImage: "tray",
                    title: "No Transactions",
                    message: "Tap + to add your first income or expense.",
                    actionTitle: "Add Transaction",
                    action: { router.present(.addTransaction) }
                )
            } else if state.isFilteredEmpty {
                EmptyStateView(
                    systemImage: "line.3.horizontal.decrease.circle",
                    title: "No Matches",
                    message: "No transactions match your search or filters."
                )
            } else {
                listContent(model: model, state: state)
            }
        }
        .background(Theme.Colors.background)
        .searchable(
            text: Binding(get: { state.searchText }, set: { model.setSearchText($0) }),
            prompt: "Search transactions"
        )
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    isShowingFilters = true
                } label: {
                    Image(systemName: state.query.hasActiveFilters
                          ? "line.3.horizontal.decrease.circle.fill"
                          : "line.3.horizontal.decrease.circle")
                }
                .accessibilityLabel("Filter and Sort")
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    router.present(.addTransaction)
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel("Add Transaction")
            }
        }
        .sheet(isPresented: $isShowingFilters) {
            TransactionFilterSheet(
                query: state.query,
                categories: state.categories,
                accounts: state.accounts,
                onApply: { model.setQuery($0) }
            )
        }
    }

    private func listContent(model: TransactionsViewModel, state: TransactionsState) -> some View {
        List {
            ForEach(state.sections) { section in
                Section {
                    ForEach(section.transactions) { transaction in
                        Button {
                            router.push(.transactionDetail(transaction.id))
                        } label: {
                            TransactionRow(
                                transaction: transaction,
                                category: state.categoriesById[transaction.categoryId],
                                account: state.accountsById[transaction.accountId]
                            )
                        }
                        .buttonStyle(.plain)
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                model.delete(id: transaction.id)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                } header: {
                    if !section.title.isEmpty {
                        Text(section.title)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }
}

#Preview {
    NavigationStack {
        TransactionsView()
            .environment(AppEnvironment.preview())
            .environment(Router())
    }
}
