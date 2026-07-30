//
//  CalculateSpendingByCategoryUseCase.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

/// Breaks a month's expenses down by category, largest first.
///
/// Pure and derived — feeds the dashboard's spending summary and the reports
/// screen. Only expense transactions are considered; income is excluded.
struct CalculateSpendingByCategoryUseCase {
    func callAsFunction(
        transactions: [Transaction],
        categories: [Category],
        month: String,
        currencyCode: String
    ) -> [CategorySpending] {
        let expenses = transactions.filter {
            $0.type == .expense && $0.date.monthKey == month
        }
        let total = expenses.reduce(Decimal.zero) { $0 + $1.amount.amount }
        guard total > 0 else { return [] }

        let categoriesById = Dictionary(categories.map { ($0.id, $0) }) { first, _ in first }

        let totalsByCategory = Dictionary(
            grouping: expenses,
            by: { $0.categoryId }
        ).mapValues { group in
            group.reduce(Decimal.zero) { $0 + $1.amount.amount }
        }

        return totalsByCategory
            .map { categoryId, amount in
                let category = categoriesById[categoryId]
                return CategorySpending(
                    categoryId: categoryId,
                    categoryName: category?.name ?? "Uncategorized",
                    iconName: category?.iconName ?? "questionmark.circle",
                    colorHex: category?.colorHex ?? "#8E8E93",
                    amount: Money(amount: amount, currencyCode: currencyCode),
                    fraction: fraction(of: amount, over: total)
                )
            }
            .sorted { $0.amount.amount > $1.amount.amount }
    }

    private func fraction(of amount: Decimal, over total: Decimal) -> Double {
        guard total > 0 else { return 0 }
        return (amount as NSDecimalNumber).doubleValue / (total as NSDecimalNumber).doubleValue
    }
}
