//
//  SwiftDataStoreTests.swift
//  SpendWiseTests
//
//  Created by BitFuse on 30/07/2026.
//

import Testing
import Foundation
@testable import SpendWise

@MainActor
@Suite("SwiftData stores")
struct SwiftDataStoreTests {

    // MARK: - Categories

    @Test("insert, fetch, update, and delete a category")
    func categoryCRUD() throws {
        let store = TestStore()
        var category = Sample.category(name: "Food")

        try store.categories.add(category)
        #expect(try store.categories.fetchAll().count == 1)
        #expect(try store.categories.fetch(id: category.id)?.name == "Food")

        category.name = "Groceries"
        try store.categories.update(category)
        #expect(try store.categories.fetch(id: category.id)?.name == "Groceries")

        try store.categories.delete(id: category.id)
        #expect(try store.categories.fetchAll().isEmpty)
    }

    @Test("deleting a missing category throws notFound")
    func deleteMissingThrows() {
        let store = TestStore()
        #expect(throws: AppError.notFound) {
            try store.categories.delete(id: UUID())
        }
    }

    // MARK: - Accounts

    @Test("insert and fetch an account")
    func accountInsert() throws {
        let store = TestStore()
        let account = Sample.account(name: "Bank", amount: 500)
        try store.accounts.add(account)
        let fetched = try store.accounts.fetch(id: account.id)
        #expect(fetched?.balance.amount == 500)
        #expect(fetched?.type == .bank)
    }

    // MARK: - Transactions

    @Test("filter transactions by type")
    func filterByType() throws {
        let store = TestStore()
        try store.transactions.add(Sample.transaction(title: "Salary", amount: 3000, type: .income))
        try store.transactions.add(Sample.transaction(title: "Rent", amount: 900, type: .expense))
        try store.transactions.add(Sample.transaction(title: "Food", amount: 50, type: .expense))

        let all = try store.transactions.fetchAll()
        #expect(all.count == 3)
        #expect(all.filter { $0.type == .expense }.count == 2)
        #expect(all.filter { $0.type == .income }.count == 1)
    }

    @Test("filter transactions by category")
    func filterByCategory() throws {
        let store = TestStore()
        let foodId = UUID()
        let transportId = UUID()
        try store.transactions.add(Sample.transaction(amount: 20, categoryId: foodId))
        try store.transactions.add(Sample.transaction(amount: 35, categoryId: foodId))
        try store.transactions.add(Sample.transaction(amount: 60, categoryId: transportId))

        let food = try store.transactions.fetchAll().filter { $0.categoryId == foodId }
        #expect(food.count == 2)
    }

    @Test("transactions are returned newest first")
    func sortedByDate() throws {
        let store = TestStore()
        let old = Sample.transaction(title: "Old", date: Date(timeIntervalSince1970: 1_000))
        let recent = Sample.transaction(title: "Recent", date: Date(timeIntervalSince1970: 2_000))
        try store.transactions.add(old)
        try store.transactions.add(recent)

        let all = try store.transactions.fetchAll()
        #expect(all.first?.title == "Recent")
    }

    @Test("updating a transaction persists new values")
    func updateTransaction() throws {
        let store = TestStore()
        var tx = Sample.transaction(title: "Coffee", amount: 5)
        try store.transactions.add(tx)
        tx.title = "Latte"
        tx.amount = Money(amount: 6)
        try store.transactions.update(tx)

        let fetched = try store.transactions.fetch(id: tx.id)
        #expect(fetched?.title == "Latte")
        #expect(fetched?.amount.amount == 6)
    }

    // MARK: - Budgets

    @Test("insert and fetch a budget")
    func budgetInsert() throws {
        let store = TestStore()
        let budget = Sample.budget(month: "2026-07", limit: 300)
        try store.budgets.add(budget)
        let fetched = try store.budgets.fetch(id: budget.id)
        #expect(fetched?.month == "2026-07")
        #expect(fetched?.limit.amount == 300)
    }

    // MARK: - Observation

    @Test("observeAll emits the current transactions on subscription")
    func observeEmitsCurrent() async throws {
        let store = TestStore()
        try store.transactions.add(Sample.transaction(title: "Seeded"))

        var iterator = store.transactions.observeAll().makeAsyncIterator()
        let first = await iterator.next()
        #expect(first?.count == 1)
        #expect(first?.first?.title == "Seeded")
    }
}
