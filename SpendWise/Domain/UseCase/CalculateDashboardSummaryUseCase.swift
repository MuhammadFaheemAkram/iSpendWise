//
//  CalculateDashboardSummaryUseCase.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

/// Derives a `DashboardSummary` for a given month from stored data.
///
/// This is the heart of the "derived, not stored" rule: totals, remaining
/// budget, top category, and recent activity are all computed on demand from
/// the transactions (and budgets), never persisted. Being a pure function
/// makes the derivation exhaustively unit-testable.
struct CalculateDashboardSummaryUseCase {
    var recentLimit: Int = 5

    func callAsFunction(
        transactions: [Transaction],
        categories: [Category],
        budgets: [Budget],
        month: String,
        currencyCode: String
    ) -> DashboardSummary {
        let monthTransactions = transactions.filter { $0.date.monthKey == month }

        let incomeAmount = monthTransactions
            .filter { $0.type == .income }
            .reduce(Decimal.zero) { $0 + $1.amount.amount }

        let expenseAmount = monthTransactions
            .filter { $0.type == .expense }
            .reduce(Decimal.zero) { $0 + $1.amount.amount }

        // Remaining budget = sum of this month's limits minus what was spent in
        // the categories that actually have a budget.
        let monthBudgets = budgets.filter { $0.month == month }
        let budgetedCategoryIds = Set(monthBudgets.map(\.categoryId))
        let limitTotal = monthBudgets.reduce(Decimal.zero) { $0 + $1.limit.amount }
        let spentInBudgeted = monthTransactions
            .filter { $0.type == .expense && budgetedCategoryIds.contains($0.categoryId) }
            .reduce(Decimal.zero) { $0 + $1.amount.amount }

        let topCategoryName = topExpenseCategoryName(
            in: monthTransactions,
            categories: categories
        )

        let recent = monthTransactions
            .sorted { $0.date > $1.date }
            .prefix(recentLimit)

        return DashboardSummary(
            totalIncome: Money(amount: incomeAmount, currencyCode: currencyCode),
            totalExpense: Money(amount: expenseAmount, currencyCode: currencyCode),
            balance: Money(amount: incomeAmount - expenseAmount, currencyCode: currencyCode),
            remainingBudget: Money(amount: limitTotal - spentInBudgeted, currencyCode: currencyCode),
            topCategoryName: topCategoryName,
            recentTransactions: Array(recent)
        )
    }

    private func topExpenseCategoryName(
        in transactions: [Transaction],
        categories: [Category]
    ) -> String? {
        let totals = Dictionary(
            grouping: transactions.filter { $0.type == .expense },
            by: { $0.categoryId }
        ).mapValues { group in
            group.reduce(Decimal.zero) { $0 + $1.amount.amount }
        }
        guard let topId = totals.max(by: { $0.value < $1.value })?.key else { return nil }
        return categories.first { $0.id == topId }?.name
    }
}
