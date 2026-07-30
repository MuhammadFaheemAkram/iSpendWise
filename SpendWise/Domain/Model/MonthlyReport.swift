//
//  MonthlyReport.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

/// Income and expense totals for a single month — the unit of the reports
/// trend chart.
struct MonthlyTotal: Identifiable, Sendable, Equatable {
    let month: String
    let income: Money
    let expense: Money

    var id: String { month }
    var net: Decimal { income.amount - expense.amount }
    var label: String { month.monthKeyDisplayName }
}

/// A fully derived monthly report — every field computed from transactions,
/// nothing stored.
struct MonthlyReport: Sendable, Equatable {
    let month: String
    let income: Money
    let expense: Money
    let byCategory: [CategorySpending]
    let topCategory: CategorySpending?
    let highestTransaction: Transaction?
    let trend: [MonthlyTotal]

    var net: Money {
        Money(amount: income.amount - expense.amount, currencyCode: income.currencyCode)
    }

    var isEmpty: Bool {
        income.amount == 0 && expense.amount == 0
    }

    static func empty(month: String, currencyCode: String) -> MonthlyReport {
        MonthlyReport(
            month: month,
            income: .zero(currencyCode: currencyCode),
            expense: .zero(currencyCode: currencyCode),
            byCategory: [],
            topCategory: nil,
            highestTransaction: nil,
            trend: []
        )
    }
}
