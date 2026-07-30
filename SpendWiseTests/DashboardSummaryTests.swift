//
//  DashboardSummaryTests.swift
//  SpendWiseTests
//
//  Created by BitFuse on 30/07/2026.
//

import Testing
import Foundation
@testable import SpendWise

@MainActor
@Suite("Dashboard summary derivation")
struct DashboardSummaryTests {
    private let food = Sample.category(id: UUID(), name: "Food", type: .expense)
    private let transport = Sample.category(id: UUID(), name: "Transport", type: .expense)
    private let salary = Sample.category(id: UUID(), name: "Salary", type: .income)

    private func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        Calendar.current.date(from: DateComponents(year: year, month: month, day: day))!
    }

    private func makeTransactions() -> [Transaction] {
        [
            Sample.transaction(title: "Pay", amount: 3000, type: .income, categoryId: salary.id, date: date(2026, 7, 1)),
            Sample.transaction(title: "Lunch", amount: 100, type: .expense, categoryId: food.id, date: date(2026, 7, 5)),
            Sample.transaction(title: "Dinner", amount: 50, type: .expense, categoryId: food.id, date: date(2026, 7, 9)),
            Sample.transaction(title: "Bus", amount: 40, type: .expense, categoryId: transport.id, date: date(2026, 7, 12)),
            // Prior month — must be excluded from July's summary.
            Sample.transaction(title: "June Lunch", amount: 999, type: .expense, categoryId: food.id, date: date(2026, 6, 5))
        ]
    }

    @Test("totals and balance are derived for the selected month only")
    func totals() {
        let summary = CalculateDashboardSummaryUseCase()(
            transactions: makeTransactions(),
            categories: [food, transport, salary],
            budgets: [],
            month: "2026-07",
            currencyCode: "USD"
        )
        #expect(summary.totalIncome.amount == 3000)
        #expect(summary.totalExpense.amount == 190)
        #expect(summary.balance.amount == 2810)
    }

    @Test("remaining budget subtracts spending in budgeted categories")
    func remainingBudget() {
        let budgets = [
            Sample.budget(categoryId: food.id, month: "2026-07", limit: 300),
            Sample.budget(categoryId: transport.id, month: "2026-07", limit: 100)
        ]
        let summary = CalculateDashboardSummaryUseCase()(
            transactions: makeTransactions(),
            categories: [food, transport, salary],
            budgets: budgets,
            month: "2026-07",
            currencyCode: "USD"
        )
        // Limits 400 − (food 150 + transport 40) = 210
        #expect(summary.remainingBudget.amount == 210)
    }

    @Test("top category is the highest-expense category")
    func topCategory() {
        let summary = CalculateDashboardSummaryUseCase()(
            transactions: makeTransactions(),
            categories: [food, transport, salary],
            budgets: [],
            month: "2026-07",
            currencyCode: "USD"
        )
        #expect(summary.topCategoryName == "Food")
    }

    @Test("recent transactions are limited and newest-first")
    func recent() {
        let summary = CalculateDashboardSummaryUseCase(recentLimit: 2)(
            transactions: makeTransactions(),
            categories: [food, transport, salary],
            budgets: [],
            month: "2026-07",
            currencyCode: "USD"
        )
        #expect(summary.recentTransactions.count == 2)
        #expect(summary.recentTransactions.first?.title == "Bus")
    }

    @Test("an empty month yields a zeroed summary")
    func emptyMonth() {
        let summary = CalculateDashboardSummaryUseCase()(
            transactions: makeTransactions(),
            categories: [food, transport, salary],
            budgets: [],
            month: "2026-01",
            currencyCode: "USD"
        )
        #expect(summary.totalIncome.amount == 0)
        #expect(summary.totalExpense.amount == 0)
        #expect(summary.recentTransactions.isEmpty)
        #expect(summary.topCategoryName == nil)
    }
}
