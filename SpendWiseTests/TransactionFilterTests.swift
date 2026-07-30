//
//  TransactionFilterTests.swift
//  SpendWiseTests
//
//  Created by BitFuse on 30/07/2026.
//

import Testing
import Foundation
@testable import SpendWise

@MainActor
@Suite("Transaction search, filter, and sort")
struct TransactionFilterTests {
    private let foodId = UUID()
    private let transportId = UUID()
    private let bankId = UUID()
    private let cashId = UUID()

    private func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        Calendar.current.date(from: DateComponents(year: year, month: month, day: day))!
    }

    private func transactions() -> [Transaction] {
        [
            Sample.transaction(title: "Groceries", amount: 80, type: .expense, categoryId: foodId, accountId: bankId, date: date(2026, 7, 3)),
            Sample.transaction(title: "Salary", amount: 3000, type: .income, categoryId: foodId, accountId: bankId, date: date(2026, 7, 1)),
            Sample.transaction(title: "Taxi ride", amount: 25, type: .expense, categoryId: transportId, accountId: cashId, date: date(2026, 7, 10))
        ]
    }

    // MARK: - Search

    @Test("search matches title case-insensitively")
    func searchTitle() {
        let result = SearchTransactionsUseCase()(transactions(), text: "grocer")
        #expect(result.count == 1)
        #expect(result.first?.title == "Groceries")
    }

    @Test("empty search returns everything")
    func searchEmpty() {
        #expect(SearchTransactionsUseCase()(transactions(), text: "   ").count == 3)
    }

    @Test("search matches the note field")
    func searchNote() {
        let tx = Sample.transaction(title: "Misc", amount: 10, type: .expense)
        var withNote = tx
        withNote.note = "Birthday gift"
        let result = SearchTransactionsUseCase()([withNote], text: "birthday")
        #expect(result.count == 1)
    }

    // MARK: - Filter

    @Test("filter by type keeps only that type")
    func filterType() {
        var query = TransactionQuery()
        query.type = .income
        let result = FilterTransactionsUseCase()(transactions(), query: query)
        #expect(result.count == 1)
        #expect(result.first?.type == .income)
    }

    @Test("filter by category and account")
    func filterCategoryAndAccount() {
        var query = TransactionQuery()
        query.categoryId = transportId
        #expect(FilterTransactionsUseCase()(transactions(), query: query).count == 1)

        var accountQuery = TransactionQuery()
        accountQuery.accountId = cashId
        #expect(FilterTransactionsUseCase()(transactions(), query: accountQuery).count == 1)
    }

    @Test("filter by date range is inclusive")
    func filterDateRange() {
        var query = TransactionQuery()
        query.startDate = date(2026, 7, 2)
        query.endDate = date(2026, 7, 9)
        let result = FilterTransactionsUseCase()(transactions(), query: query)
        #expect(result.count == 1)
        #expect(result.first?.title == "Groceries")
    }

    // MARK: - Sort

    @Test("sort newest and oldest by date")
    func sortByDate() {
        var newest = TransactionQuery(); newest.sortOrder = .newest
        #expect(FilterTransactionsUseCase()(transactions(), query: newest).first?.title == "Taxi ride")

        var oldest = TransactionQuery(); oldest.sortOrder = .oldest
        #expect(FilterTransactionsUseCase()(transactions(), query: oldest).first?.title == "Salary")
    }

    @Test("sort by amount, highest and lowest")
    func sortByAmount() {
        var highest = TransactionQuery(); highest.sortOrder = .highestAmount
        #expect(FilterTransactionsUseCase()(transactions(), query: highest).first?.amount.amount == 3000)

        var lowest = TransactionQuery(); lowest.sortOrder = .lowestAmount
        #expect(FilterTransactionsUseCase()(transactions(), query: lowest).first?.amount.amount == 25)
    }
}
