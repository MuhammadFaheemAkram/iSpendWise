//
//  DashboardSummary.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

/// An entirely *derived* snapshot of a month's finances.
///
/// Never persisted — computed from stored transactions (and budgets) by a use
/// case in Phase 3. Defined in the domain layer now so the data flow it feeds
/// is documented from the start.
struct DashboardSummary: Sendable, Equatable {
    var totalIncome: Money
    var totalExpense: Money
    var balance: Money
    var remainingBudget: Money
    var topCategoryName: String?
    var recentTransactions: [Transaction]

    static func empty(currencyCode: String = "USD") -> DashboardSummary {
        DashboardSummary(
            totalIncome: .zero(currencyCode: currencyCode),
            totalExpense: .zero(currencyCode: currencyCode),
            balance: .zero(currencyCode: currencyCode),
            remainingBudget: .zero(currencyCode: currencyCode),
            topCategoryName: nil,
            recentTransactions: []
        )
    }
}
