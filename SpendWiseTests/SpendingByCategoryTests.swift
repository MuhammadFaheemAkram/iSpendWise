//
//  SpendingByCategoryTests.swift
//  SpendWiseTests
//
//  Created by BitFuse on 30/07/2026.
//

import Testing
import Foundation
@testable import SpendWise

@MainActor
@Suite("Spending by category derivation")
struct SpendingByCategoryTests {
    private let food = Sample.category(id: UUID(), name: "Food", type: .expense)
    private let transport = Sample.category(id: UUID(), name: "Transport", type: .expense)
    private let salary = Sample.category(id: UUID(), name: "Salary", type: .income)

    private func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        Calendar.current.date(from: DateComponents(year: year, month: month, day: day))!
    }

    @Test("breaks expenses down by category, largest first, with fractions")
    func breakdown() {
        let transactions = [
            Sample.transaction(amount: 150, type: .expense, categoryId: food.id, date: date(2026, 7, 5)),
            Sample.transaction(amount: 50, type: .expense, categoryId: transport.id, date: date(2026, 7, 6)),
            Sample.transaction(amount: 3000, type: .income, categoryId: salary.id, date: date(2026, 7, 1))
        ]
        let result = CalculateSpendingByCategoryUseCase()(
            transactions: transactions,
            categories: [food, transport, salary],
            month: "2026-07",
            currencyCode: "USD"
        )
        #expect(result.count == 2) // income excluded
        #expect(result.first?.categoryName == "Food")
        #expect(result.first?.amount.amount == 150)
        #expect(abs((result.first?.fraction ?? 0) - 0.75) < 0.0001)
        #expect(abs((result.last?.fraction ?? 0) - 0.25) < 0.0001)
    }

    @Test("returns nothing when there are no expenses in the month")
    func emptyWhenNoExpenses() {
        let transactions = [
            Sample.transaction(amount: 3000, type: .income, categoryId: salary.id, date: date(2026, 7, 1))
        ]
        let result = CalculateSpendingByCategoryUseCase()(
            transactions: transactions,
            categories: [salary],
            month: "2026-07",
            currencyCode: "USD"
        )
        #expect(result.isEmpty)
    }
}
