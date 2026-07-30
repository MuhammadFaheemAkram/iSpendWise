//
//  SettingsAndDataTests.swift
//  SpendWiseTests
//
//  Created by BitFuse on 30/07/2026.
//

import Testing
import Foundation
@testable import SpendWise

@MainActor
@Suite("Settings and data management")
struct SettingsAndDataTests {

    // MARK: - Settings persistence

    @Test("settings persist across store instances")
    func settingsPersist() {
        let suiteName = "test.settings.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = SettingsStore(defaults: defaults)
        #expect(store.currencyCode == "USD")
        #expect(store.appearance == .system)
        #expect(store.monthStartDay == 1)

        store.currencyCode = "EUR"
        store.appearance = .dark
        store.monthStartDay = 5
        store.notificationsEnabled = true

        let reloaded = SettingsStore(defaults: defaults)
        #expect(reloaded.currencyCode == "EUR")
        #expect(reloaded.appearance == .dark)
        #expect(reloaded.monthStartDay == 5)
        #expect(reloaded.notificationsEnabled == true)
    }

    // MARK: - Clear / reset

    private func clearUseCase(_ store: TestStore) -> ClearAllDataUseCase {
        ClearAllDataUseCase(
            categoryRepository: store.categories,
            accountRepository: store.accounts,
            transactionRepository: store.transactions,
            budgetRepository: store.budgets,
            recurringRepository: store.recurring
        )
    }

    @Test("clear removes every kind of record")
    func clearAll() throws {
        let store = TestStore()
        let category = Sample.category(name: "Food")
        let account = Sample.account(name: "Bank")
        try store.categories.add(category)
        try store.accounts.add(account)
        try store.transactions.add(Sample.transaction(categoryId: category.id, accountId: account.id))
        try store.budgets.add(Sample.budget(categoryId: category.id))
        try store.recurring.add(RecurringTransaction(
            title: "Rent", amount: Money(amount: 900), type: .expense,
            categoryId: category.id, accountId: account.id,
            frequency: .monthly, startDate: Date()
        ))

        try clearUseCase(store)()

        #expect(try store.categories.fetchAll().isEmpty)
        #expect(try store.accounts.fetchAll().isEmpty)
        #expect(try store.transactions.fetchAll().isEmpty)
        #expect(try store.budgets.fetchAll().isEmpty)
        #expect(try store.recurring.fetchAll().isEmpty)
    }

    @Test("reset wipes then re-seeds the demo data")
    func resetDemoData() async throws {
        let store = TestStore()
        // Pre-existing junk that should be wiped.
        try store.categories.add(Sample.category(name: "Junk"))
        try store.recurring.add(RecurringTransaction(
            title: "Old", amount: Money(amount: 1), type: .expense,
            categoryId: UUID(), accountId: UUID(),
            frequency: .weekly, startDate: Date()
        ))

        let reset = ResetDemoDataUseCase(
            clearAll: clearUseCase(store),
            financeService: FakeFinanceService(latency: .zero),
            categoryRepository: store.categories,
            accountRepository: store.accounts,
            transactionRepository: store.transactions,
            budgetRepository: store.budgets
        )
        try await reset()

        #expect(try store.categories.fetchAll().count == 8)
        #expect(try store.accounts.fetchAll().count == 3)
        #expect(try store.transactions.fetchAll().count == 14)
        #expect(try store.budgets.fetchAll().count == 6)
        // Recurring is cleared and not part of the demo seed.
        #expect(try store.recurring.fetchAll().isEmpty)
    }
}
