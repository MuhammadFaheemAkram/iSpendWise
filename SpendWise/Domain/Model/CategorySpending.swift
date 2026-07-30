//
//  CategorySpending.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

/// A derived breakdown of how much was spent in one category over a period.
///
/// Computed from transactions (never stored) and used by the dashboard's
/// spending-by-category summary and, later, the reports screen.
struct CategorySpending: Identifiable, Sendable, Equatable {
    let categoryId: UUID
    let categoryName: String
    let iconName: String
    let colorHex: String
    let amount: Money
    /// Share of the period's total expense, in `0...1`.
    let fraction: Double

    var id: UUID { categoryId }
}
