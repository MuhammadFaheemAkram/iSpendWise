//
//  TransactionsViewModel.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation
import Observation

/// Drives the transactions list: observes the store, then searches, filters,
/// sorts, and groups the results for display.
///
/// Deletes go straight to the store; because the repository stream re-emits on
/// every write, the list refreshes itself without any manual reload.
@MainActor
@Observable
final class TransactionsViewModel {
    private(set) var state = TransactionsState()

    private let observeTransactions: ObserveTransactionsUseCase
    private let deleteTransaction: DeleteTransactionUseCase
    private let search = SearchTransactionsUseCase()
    private let filter = FilterTransactionsUseCase()
    private let categoryRepository: any CategoryRepository
    private let accountRepository: any AccountRepository

    private var allTransactions: [Transaction] = []

    private let sectionDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }()

    init(environment: AppEnvironment) {
        self.observeTransactions = ObserveTransactionsUseCase(repository: environment.transactionRepository)
        self.deleteTransaction = DeleteTransactionUseCase(repository: environment.transactionRepository)
        self.categoryRepository = environment.categoryRepository
        self.accountRepository = environment.accountRepository
    }

    func observe() async {
        for await transactions in observeTransactions() {
            allTransactions = transactions
            apply()
        }
    }

    func setSearchText(_ text: String) {
        state.searchText = text
        apply()
    }

    func setQuery(_ query: TransactionQuery) {
        state.query = query
        apply()
    }

    func delete(id: UUID) {
        do {
            try deleteTransaction(id: id)
        } catch {
            state.errorMessage = (error as? AppError)?.userMessage ?? AppError.unknown.userMessage
        }
    }

    // MARK: - Derivation

    private func apply() {
        let categories = (try? categoryRepository.fetchAll()) ?? []
        let accounts = (try? accountRepository.fetchAll()) ?? []
        state.categories = categories
        state.accounts = accounts
        state.categoriesById = Dictionary(categories.map { ($0.id, $0) }) { first, _ in first }
        state.accountsById = Dictionary(accounts.map { ($0.id, $0) }) { first, _ in first }
        state.totalCount = allTransactions.count

        let searched = search(allTransactions, text: state.searchText)
        let filtered = filter(searched, query: state.query)
        state.sections = makeSections(from: filtered, order: state.query.sortOrder)
        state.isLoading = false
    }

    private func makeSections(
        from transactions: [Transaction],
        order: TransactionSortOrder
    ) -> [TransactionSection] {
        guard order.groupsByDate else {
            guard !transactions.isEmpty else { return [] }
            return [TransactionSection(id: "all", title: "", transactions: transactions)]
        }

        let calendar = Calendar.current
        let groups = Dictionary(grouping: transactions) { calendar.startOfDay(for: $0.date) }
        let sortedDays = groups.keys.sorted(by: order == .newest ? (>) : (<))

        return sortedDays.map { day in
            TransactionSection(
                id: ISO8601DateFormatter().string(from: day),
                title: sectionTitle(for: day, calendar: calendar),
                transactions: groups[day] ?? []
            )
        }
    }

    private func sectionTitle(for day: Date, calendar: Calendar) -> String {
        if calendar.isDateInToday(day) { return "Today" }
        if calendar.isDateInYesterday(day) { return "Yesterday" }
        return sectionDateFormatter.string(from: day)
    }
}
