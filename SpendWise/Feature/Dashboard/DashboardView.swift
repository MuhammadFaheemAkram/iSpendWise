//
//  DashboardView.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI

/// Tab root for the financial dashboard.
///
/// The view is a thin shell: it lazily creates its `@Observable` view model
/// from the injected environment, starts observation in `.task`, and renders
/// whatever state the model publishes.
struct DashboardView: View {
    @Environment(AppEnvironment.self) private var environment
    @Environment(Router.self) private var router
    @State private var model: DashboardViewModel?

    var body: some View {
        Group {
            if let model {
                DashboardContent(model: model) { route in
                    router.push(route)
                }
            } else {
                LoadingView()
            }
        }
        .navigationTitle("Dashboard")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    router.present(.addTransaction)
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel("Add Transaction")
            }
        }
        .task {
            let model = model ?? {
                let created = DashboardViewModel(environment: environment)
                self.model = created
                return created
            }()
            await model.observe()
        }
    }
}

/// The rendered dashboard, given a ready view model.
private struct DashboardContent: View {
    let model: DashboardViewModel
    let onSelectRoute: (Route) -> Void

    var body: some View {
        let state = model.state

        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                MonthSelector(month: Binding(
                    get: { state.selectedMonth },
                    set: { model.selectMonth($0) }
                ))

                if state.isLoading {
                    LoadingView()
                        .frame(height: 200)
                } else if let message = state.errorMessage {
                    ErrorView(message: message) { Task { await model.refresh() } }
                        .frame(height: 200)
                } else if state.isEmpty {
                    EmptyStateView(
                        systemImage: "chart.line.uptrend.xyaxis",
                        title: "Nothing This Month",
                        message: "Add a transaction to see your balance and spending here."
                    )
                    .frame(minHeight: 240)
                } else if let summary = state.summary {
                    loadedContent(summary: summary, state: state)
                }
            }
            .padding(Theme.Spacing.md)
        }
        .background(Theme.Colors.background)
        .refreshable { await model.refresh() }
    }

    @ViewBuilder
    private func loadedContent(summary: DashboardSummary, state: DashboardState) -> some View {
        BalanceCard(
            balance: summary.balance,
            income: summary.totalIncome,
            expense: summary.totalExpense
        )

        HStack(spacing: Theme.Spacing.md) {
            SummaryCard(
                title: "Income",
                value: summary.totalIncome.formatted,
                systemImage: "arrow.down.circle.fill",
                tint: Theme.Colors.income
            )
            SummaryCard(
                title: "Expense",
                value: summary.totalExpense.formatted,
                systemImage: "arrow.up.circle.fill",
                tint: Theme.Colors.expense
            )
            SummaryCard(
                title: "Budget Left",
                value: summary.remainingBudget.formatted,
                systemImage: "chart.pie.fill",
                tint: Theme.Colors.accent
            )
        }

        if !state.spendingByCategory.isEmpty {
            SpendingByCategoryCard(items: state.spendingByCategory)
        }

        recentTransactions(summary.recentTransactions, state: state)
    }

    @ViewBuilder
    private func recentTransactions(_ transactions: [Transaction], state: DashboardState) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Recent Transactions")
                .font(Theme.Typography.title)
                .frame(maxWidth: .infinity, alignment: .leading)

            if transactions.isEmpty {
                Text("No transactions yet.")
                    .font(Theme.Typography.body)
                    .foregroundStyle(Theme.Colors.secondaryText)
            } else {
                CardContainer {
                    VStack(spacing: 0) {
                        ForEach(Array(transactions.enumerated()), id: \.element.id) { index, transaction in
                            Button {
                                onSelectRoute(.transactionDetail(transaction.id))
                            } label: {
                                TransactionRow(
                                    transaction: transaction,
                                    category: state.categoriesById[transaction.categoryId],
                                    account: state.accountsById[transaction.accountId]
                                )
                            }
                            .buttonStyle(.plain)
                            if index < transactions.count - 1 {
                                Divider()
                            }
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        DashboardView()
            .environment(AppEnvironment.preview())
            .environment(Router())
    }
}
