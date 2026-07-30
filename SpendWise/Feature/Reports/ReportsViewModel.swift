//
//  ReportsViewModel.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation
import Observation

/// Drives the Reports screen: observes transactions and generates a derived
/// `MonthlyReport` (totals, category breakdown, top category, highest
/// transaction, and a trailing trend) for the selected month.
@MainActor
@Observable
final class ReportsViewModel {
    private(set) var selectedMonth: String = MonthKey.current
    private(set) var report: MonthlyReport
    private(set) var categoriesById: [UUID: Category] = [:]

    private let observeTransactions: ObserveTransactionsUseCase
    private let generateReport = GenerateMonthlyReportUseCase()
    private let categoryRepository: any CategoryRepository
    private let settingsStore: SettingsStore

    private var transactions: [Transaction] = []

    init(environment: AppEnvironment) {
        self.observeTransactions = ObserveTransactionsUseCase(repository: environment.transactionRepository)
        self.categoryRepository = environment.categoryRepository
        self.settingsStore = environment.settingsStore
        self.report = .empty(month: MonthKey.current, currencyCode: environment.settingsStore.currencyCode)
    }

    func observe() async {
        for await transactions in observeTransactions() {
            self.transactions = transactions
            recompute()
        }
    }

    func selectMonth(_ month: String) {
        selectedMonth = month
        recompute()
    }

    private func recompute() {
        let categories = (try? categoryRepository.fetchAll()) ?? []
        categoriesById = Dictionary(categories.map { ($0.id, $0) }) { first, _ in first }
        report = generateReport(
            transactions: transactions,
            categories: categories,
            month: selectedMonth,
            currencyCode: settingsStore.currencyCode
        )
    }
}
