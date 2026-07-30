//
//  BudgetProgressTests.swift
//  SpendWiseTests
//
//  Created by BitFuse on 30/07/2026.
//

import Testing
import Foundation
@testable import SpendWise

@MainActor
@Suite("Budget progress derivation")
struct BudgetProgressTests {
    private let food = Sample.category(id: UUID(), name: "Food", type: .expense)
    private let transport = Sample.category(id: UUID(), name: "Transport", type: .expense)

    private func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        Calendar.current.date(from: DateComponents(year: year, month: month, day: day))!
    }

    @Test("spent is summed from the month's expenses in that category")
    func spentDerivation() {
        let budgets = [Sample.budget(categoryId: food.id, month: "2026-07", limit: 300)]
        let transactions = [
            Sample.transaction(amount: 100, type: .expense, categoryId: food.id, date: date(2026, 7, 3)),
            Sample.transaction(amount: 50, type: .expense, categoryId: food.id, date: date(2026, 7, 9)),
            // Different category, month, and type — all excluded.
            Sample.transaction(amount: 40, type: .expense, categoryId: transport.id, date: date(2026, 7, 5)),
            Sample.transaction(amount: 80, type: .expense, categoryId: food.id, date: date(2026, 6, 5)),
            Sample.transaction(amount: 999, type: .income, categoryId: food.id, date: date(2026, 7, 1))
        ]
        let result = CalculateBudgetProgressUseCase()(
            budgets: budgets,
            transactions: transactions,
            categories: [food, transport],
            month: "2026-07"
        )
        #expect(result.count == 1)
        #expect(result.first?.spent.amount == 150)
        #expect(result.first?.remaining.amount == 150)
        #expect(result.first?.isOverBudget == false)
    }

    @Test("over-budget is flagged when spending exceeds the limit")
    func overBudget() {
        let budgets = [Sample.budget(categoryId: food.id, month: "2026-07", limit: 100)]
        let transactions = [
            Sample.transaction(amount: 140, type: .expense, categoryId: food.id, date: date(2026, 7, 3))
        ]
        let result = CalculateBudgetProgressUseCase()(
            budgets: budgets,
            transactions: transactions,
            categories: [food],
            month: "2026-07"
        )
        #expect(result.first?.isOverBudget == true)
        #expect(result.first?.remaining.amount == -40)
        #expect((result.first?.fraction ?? 0) > 1)
    }

    @Test("only budgets in the selected month are returned")
    func monthFilter() {
        let budgets = [
            Sample.budget(categoryId: food.id, month: "2026-07", limit: 300),
            Sample.budget(categoryId: transport.id, month: "2026-06", limit: 150)
        ]
        let result = CalculateBudgetProgressUseCase()(
            budgets: budgets,
            transactions: [],
            categories: [food, transport],
            month: "2026-07"
        )
        #expect(result.count == 1)
        #expect(result.first?.categoryName == "Food")
    }
}
