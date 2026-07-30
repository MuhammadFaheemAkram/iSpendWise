//
//  TestSupport.swift
//  SpendWiseTests
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation
import SwiftData
@testable import SpendWise

/// Spins up a fresh, in-memory SwiftData store with all four repositories
/// wired to it — the standard fixture for store-level tests. Each instance is
/// fully isolated, so tests never interfere with one another or with disk.
@MainActor
struct TestStore {
    let container: ModelContainer
    let notifier: StoreNotifier
    let categories: SwiftDataCategoryRepository
    let accounts: SwiftDataAccountRepository
    let transactions: SwiftDataTransactionRepository
    let budgets: SwiftDataBudgetRepository
    let recurring: SwiftDataRecurringTransactionRepository

    init() {
        container = PersistenceController.makeContainer(inMemory: true)
        let context = container.mainContext
        let notifier = StoreNotifier()
        self.notifier = notifier
        categories = SwiftDataCategoryRepository(context: context, notifier: notifier)
        accounts = SwiftDataAccountRepository(context: context, notifier: notifier)
        transactions = SwiftDataTransactionRepository(context: context, notifier: notifier)
        budgets = SwiftDataBudgetRepository(context: context, notifier: notifier)
        recurring = SwiftDataRecurringTransactionRepository(context: context, notifier: notifier)
    }
}

// MARK: - Sample factories

enum Sample {
    static let foodCategoryId = UUID()
    static let salaryCategoryId = UUID()
    static let bankAccountId = UUID()

    static func category(
        id: UUID = UUID(),
        name: String = "Food",
        type: TransactionType = .expense
    ) -> SpendWise.Category {
        SpendWise.Category(id: id, name: name, type: type, iconName: "fork.knife", colorHex: "#FF9500")
    }

    static func account(
        id: UUID = UUID(),
        name: String = "Bank",
        type: AccountType = .bank,
        amount: Decimal = 1000
    ) -> Account {
        Account(id: id, name: name, type: type, balance: Money(amount: amount))
    }

    static func transaction(
        id: UUID = UUID(),
        title: String = "Groceries",
        amount: Decimal = 50,
        type: TransactionType = .expense,
        categoryId: UUID = foodCategoryId,
        accountId: UUID = bankAccountId,
        date: Date = Date()
    ) -> Transaction {
        Transaction(
            id: id,
            title: title,
            amount: Money(amount: amount),
            type: type,
            categoryId: categoryId,
            accountId: accountId,
            date: date
        )
    }

    static func budget(
        id: UUID = UUID(),
        categoryId: UUID = foodCategoryId,
        month: String = "2026-07",
        limit: Decimal = 300
    ) -> Budget {
        Budget(id: id, categoryId: categoryId, month: month, limit: Money(amount: limit))
    }
}
