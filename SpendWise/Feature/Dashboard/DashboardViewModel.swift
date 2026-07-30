//
//  DashboardViewModel.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation
import Observation

/// Drives the dashboard: observes the transaction store and derives the
/// month's summary and spending breakdown on every change.
///
/// It subscribes to the transaction stream only — because all repositories
/// share one `StoreNotifier`, any write (even to categories or budgets)
/// re-emits it, at which point the view model re-reads categories/budgets and
/// recomputes. Selecting a different month recomputes from the data already in
/// memory, with no new fetch.
@MainActor
@Observable
final class DashboardViewModel {
    private(set) var state = DashboardState()

    private let observeTransactions: ObserveTransactionsUseCase
    private let calculateSummary = CalculateDashboardSummaryUseCase()
    private let calculateSpending = CalculateSpendingByCategoryUseCase()
    private let categoryRepository: any CategoryRepository
    private let accountRepository: any AccountRepository
    private let budgetRepository: any BudgetRepository
    private let settingsStore: SettingsStore

    private var transactions: [Transaction] = []

    init(environment: AppEnvironment) {
        self.observeTransactions = ObserveTransactionsUseCase(repository: environment.transactionRepository)
        self.categoryRepository = environment.categoryRepository
        self.accountRepository = environment.accountRepository
        self.budgetRepository = environment.budgetRepository
        self.settingsStore = environment.settingsStore
    }

    /// Long-lived observation; runs for the lifetime of the `.task` that calls it.
    func observe() async {
        for await transactions in observeTransactions() {
            self.transactions = transactions
            recompute()
        }
    }

    func selectMonth(_ month: String) {
        state.selectedMonth = month
        recompute()
    }

    /// Pull-to-refresh: re-derives from the store. Local data is the source of
    /// truth, so this recomputes rather than making a network call.
    func refresh() async {
        recompute()
    }

    private func recompute() {
        let currency = settingsStore.currencyCode
        let categories = (try? categoryRepository.fetchAll()) ?? []
        let accounts = (try? accountRepository.fetchAll()) ?? []
        let budgets = (try? budgetRepository.fetchAll()) ?? []

        state.categoriesById = Dictionary(categories.map { ($0.id, $0) }) { first, _ in first }
        state.accountsById = Dictionary(accounts.map { ($0.id, $0) }) { first, _ in first }

        state.summary = calculateSummary(
            transactions: transactions,
            categories: categories,
            budgets: budgets,
            month: state.selectedMonth,
            currencyCode: currency
        )
        state.spendingByCategory = calculateSpending(
            transactions: transactions,
            categories: categories,
            month: state.selectedMonth,
            currencyCode: currency
        )
        state.errorMessage = nil
        state.isLoading = false
    }
}
