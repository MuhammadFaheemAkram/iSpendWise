//
//  ReportTests.swift
//  SpendWiseTests
//
//  Created by BitFuse on 30/07/2026.
//

import Testing
import Foundation
@testable import SpendWise

@MainActor
@Suite("Report calculations")
struct ReportTests {
    private let food = Sample.category(id: UUID(), name: "Food", type: .expense)
    private let rent = Sample.category(id: UUID(), name: "Rent", type: .expense)
    private let salary = Sample.category(id: UUID(), name: "Salary", type: .income)

    private func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        Calendar.current.date(from: DateComponents(year: year, month: month, day: day))!
    }

    private func transactions() -> [Transaction] {
        [
            Sample.transaction(title: "Pay", amount: 3000, type: .income, categoryId: salary.id, date: date(2026, 7, 1)),
            Sample.transaction(title: "Rent", amount: 900, type: .expense, categoryId: rent.id, date: date(2026, 7, 2)),
            Sample.transaction(title: "Lunch", amount: 100, type: .expense, categoryId: food.id, date: date(2026, 7, 5)),
            Sample.transaction(title: "June Pay", amount: 3000, type: .income, categoryId: salary.id, date: date(2026, 6, 1))
        ]
    }

    @Test("income vs expense totals per month")
    func incomeVsExpense() {
        let result = CalculateIncomeVsExpenseUseCase()(
            transactions: transactions(),
            months: ["2026-06", "2026-07"],
            currencyCode: "USD"
        )
        #expect(result.count == 2)
        let july = result.first { $0.month == "2026-07" }
        #expect(july?.income.amount == 3000)
        #expect(july?.expense.amount == 1000)
        #expect(july?.net == 2000)
    }

    @Test("monthly report composes totals, top category, and highest transaction")
    func monthlyReport() {
        let report = GenerateMonthlyReportUseCase(trendMonths: 6)(
            transactions: transactions(),
            categories: [food, rent, salary],
            month: "2026-07",
            currencyCode: "USD"
        )
        #expect(report.income.amount == 3000)
        #expect(report.expense.amount == 1000)
        #expect(report.net.amount == 2000)
        #expect(report.topCategory?.categoryName == "Rent") // 900 > 100
        #expect(report.highestTransaction?.title == "Pay") // 3000 is the largest amount
        #expect(report.trend.count == 6)
        #expect(report.trend.last?.month == "2026-07")
    }

    @Test("an empty month reports as empty")
    func emptyMonth() {
        let report = GenerateMonthlyReportUseCase()(
            transactions: transactions(),
            categories: [food, rent, salary],
            month: "2026-01",
            currencyCode: "USD"
        )
        #expect(report.isEmpty)
        #expect(report.byCategory.isEmpty)
    }
}
