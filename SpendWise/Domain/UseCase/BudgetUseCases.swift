//
//  BudgetUseCases.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

struct ObserveBudgetsUseCase {
    let repository: any BudgetRepository
    func callAsFunction() -> AsyncStream<[Budget]> { repository.observeAll() }
}

struct AddBudgetUseCase {
    let repository: any BudgetRepository
    func callAsFunction(_ budget: Budget) throws { try repository.add(budget) }
}

struct UpdateBudgetUseCase {
    let repository: any BudgetRepository
    func callAsFunction(_ budget: Budget) throws { try repository.update(budget) }
}

struct DeleteBudgetUseCase {
    let repository: any BudgetRepository
    func callAsFunction(id: UUID) throws { try repository.delete(id: id) }
}

/// Derives spending progress for each budget in a month from transactions.
///
/// Pure and testable: for every budget in the month it sums the month's
/// expenses in that category, producing a `BudgetProgress` (spent vs. limit,
/// over-budget flag, remaining).
struct CalculateBudgetProgressUseCase {
    func callAsFunction(
        budgets: [Budget],
        transactions: [Transaction],
        categories: [Category],
        month: String
    ) -> [BudgetProgress] {
        let categoriesById = Dictionary(categories.map { ($0.id, $0) }) { first, _ in first }

        return budgets
            .filter { $0.month == month }
            .map { budget in
                let spent = transactions
                    .filter {
                        $0.type == .expense
                            && $0.date.monthKey == month
                            && $0.categoryId == budget.categoryId
                    }
                    .reduce(Decimal.zero) { $0 + $1.amount.amount }

                return BudgetProgress(
                    budget: budget,
                    category: categoriesById[budget.categoryId],
                    spent: Money(amount: spent, currencyCode: budget.limit.currencyCode)
                )
            }
            .sorted { $0.categoryName < $1.categoryName }
    }
}
