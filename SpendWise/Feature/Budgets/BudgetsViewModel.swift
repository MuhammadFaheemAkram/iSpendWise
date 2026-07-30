//
//  BudgetsViewModel.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation
import Observation

/// Drives the Budgets screen: observes budgets and derives per-category
/// progress for the selected month from transactions.
@MainActor
@Observable
final class BudgetsViewModel {
    private(set) var selectedMonth: String = MonthKey.current
    private(set) var progress: [BudgetProgress] = []
    private(set) var categories: [Category] = []
    var errorMessage: String?

    private let observeBudgets: ObserveBudgetsUseCase
    private let addBudget: AddBudgetUseCase
    private let updateBudget: UpdateBudgetUseCase
    private let deleteBudget: DeleteBudgetUseCase
    private let calculateProgress = CalculateBudgetProgressUseCase()
    private let categoryRepository: any CategoryRepository
    private let transactionRepository: any TransactionRepository
    private let settingsStore: SettingsStore

    private var budgets: [Budget] = []

    init(environment: AppEnvironment) {
        self.observeBudgets = ObserveBudgetsUseCase(repository: environment.budgetRepository)
        self.addBudget = AddBudgetUseCase(repository: environment.budgetRepository)
        self.updateBudget = UpdateBudgetUseCase(repository: environment.budgetRepository)
        self.deleteBudget = DeleteBudgetUseCase(repository: environment.budgetRepository)
        self.categoryRepository = environment.categoryRepository
        self.transactionRepository = environment.transactionRepository
        self.settingsStore = environment.settingsStore
    }

    var currencyCode: String { settingsStore.currencyCode }

    var totalLimit: Money {
        let total = progress.reduce(Decimal.zero) { $0 + $1.limit.amount }
        return Money(amount: total, currencyCode: currencyCode)
    }

    var totalSpent: Money {
        let total = progress.reduce(Decimal.zero) { $0 + $1.spent.amount }
        return Money(amount: total, currencyCode: currencyCode)
    }

    /// Expense categories that don't yet have a budget in the selected month
    /// (used to populate the "add budget" picker).
    var availableCategoriesForNewBudget: [Category] {
        let budgetedIds = Set(budgets.filter { $0.month == selectedMonth }.map(\.categoryId))
        return categories.filter { $0.type == .expense && !budgetedIds.contains($0.id) }
    }

    func observe() async {
        for await budgets in observeBudgets() {
            self.budgets = budgets
            recompute()
        }
    }

    func selectMonth(_ month: String) {
        selectedMonth = month
        recompute()
    }

    func save(_ budget: Budget, isNew: Bool) {
        do {
            if isNew {
                try addBudget(budget)
            } else {
                try updateBudget(budget)
            }
        } catch {
            present(error)
        }
    }

    func delete(id: UUID) {
        do {
            try deleteBudget(id: id)
        } catch {
            present(error)
        }
    }

    func category(for id: UUID) -> Category? {
        categories.first { $0.id == id }
    }

    private func recompute() {
        categories = (try? categoryRepository.fetchAll()) ?? []
        let transactions = (try? transactionRepository.fetchAll()) ?? []
        progress = calculateProgress(
            budgets: budgets,
            transactions: transactions,
            categories: categories,
            month: selectedMonth
        )
    }

    private func present(_ error: Error) {
        errorMessage = (error as? AppError)?.userMessage ?? AppError.unknown.userMessage
    }
}
