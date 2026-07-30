//
//  BudgetProgress.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

/// A budget paired with its *derived* spending for the month.
///
/// `spent` is computed from transactions, never stored — the same
/// "derived, not stored" rule the dashboard follows.
struct BudgetProgress: Identifiable, Sendable, Equatable {
    let budget: Budget
    let category: Category?
    let spent: Money

    var id: UUID { budget.id }
    var limit: Money { budget.limit }
    var categoryName: String { category?.name ?? "Unknown" }

    var remaining: Money {
        Money(amount: budget.limit.amount - spent.amount, currencyCode: budget.limit.currencyCode)
    }

    /// Spent ÷ limit, as a `Double`. Can exceed 1 when over budget (the UI
    /// caps the bar width but uses this to show the over-budget state).
    var fraction: Double {
        let limitValue = (budget.limit.amount as NSDecimalNumber).doubleValue
        guard limitValue > 0 else { return 0 }
        return (spent.amount as NSDecimalNumber).doubleValue / limitValue
    }

    var isOverBudget: Bool {
        spent.amount > budget.limit.amount
    }
}
