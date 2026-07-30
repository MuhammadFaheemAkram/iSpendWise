//
//  DashboardState.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

/// The observable state the dashboard renders. A plain, `Equatable` value type
/// so the view stays a pure function of it and the logic stays testable.
struct DashboardState: Equatable {
    var isLoading: Bool = true
    var selectedMonth: String = MonthKey.current
    var summary: DashboardSummary?
    var spendingByCategory: [CategorySpending] = []
    var categoriesById: [UUID: Category] = [:]
    var accountsById: [UUID: Account] = [:]
    var errorMessage: String?

    /// True once loaded with no activity in the selected month.
    var isEmpty: Bool {
        !isLoading && errorMessage == nil && (summary?.recentTransactions.isEmpty ?? true)
    }
}
