//
//  ReportUseCases.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

/// Computes income and expense totals for each of the given months — the data
/// behind the income-vs-expense bars and the trend line.
struct CalculateIncomeVsExpenseUseCase {
    func callAsFunction(
        transactions: [Transaction],
        months: [String],
        currencyCode: String
    ) -> [MonthlyTotal] {
        months.map { month in
            let monthTransactions = transactions.filter { $0.date.monthKey == month }
            let income = monthTransactions
                .filter { $0.type == .income }
                .reduce(Decimal.zero) { $0 + $1.amount.amount }
            let expense = monthTransactions
                .filter { $0.type == .expense }
                .reduce(Decimal.zero) { $0 + $1.amount.amount }
            return MonthlyTotal(
                month: month,
                income: Money(amount: income, currencyCode: currencyCode),
                expense: Money(amount: expense, currencyCode: currencyCode)
            )
        }
    }
}

/// Composes a full `MonthlyReport` for a month: totals, category breakdown,
/// top category, highest single transaction, and a trailing months trend.
struct GenerateMonthlyReportUseCase {
    var trendMonths: Int = 6

    private let spendingByCategory = CalculateSpendingByCategoryUseCase()
    private let incomeVsExpense = CalculateIncomeVsExpenseUseCase()

    func callAsFunction(
        transactions: [Transaction],
        categories: [Category],
        month: String,
        currencyCode: String
    ) -> MonthlyReport {
        let monthTransactions = transactions.filter { $0.date.monthKey == month }

        let income = monthTransactions
            .filter { $0.type == .income }
            .reduce(Decimal.zero) { $0 + $1.amount.amount }
        let expense = monthTransactions
            .filter { $0.type == .expense }
            .reduce(Decimal.zero) { $0 + $1.amount.amount }

        let byCategory = spendingByCategory(
            transactions: transactions,
            categories: categories,
            month: month,
            currencyCode: currencyCode
        )

        let highest = monthTransactions.max { $0.amount.amount < $1.amount.amount }

        // Trailing trend, oldest → newest, ending on the selected month.
        let trendKeys = (0..<max(1, trendMonths))
            .map { MonthKey.adding(-$0, to: month) }
            .reversed()
        let trend = incomeVsExpense(
            transactions: transactions,
            months: Array(trendKeys),
            currencyCode: currencyCode
        )

        return MonthlyReport(
            month: month,
            income: Money(amount: income, currencyCode: currencyCode),
            expense: Money(amount: expense, currencyCode: currencyCode),
            byCategory: byCategory,
            topCategory: byCategory.first,
            highestTransaction: highest,
            trend: trend
        )
    }
}
