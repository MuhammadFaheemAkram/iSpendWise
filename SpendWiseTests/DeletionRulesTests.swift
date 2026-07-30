//
//  DeletionRulesTests.swift
//  SpendWiseTests
//
//  Created by BitFuse on 30/07/2026.
//

import Testing
import Foundation
@testable import SpendWise

@MainActor
@Suite("Delete-if-unused rules")
struct DeletionRulesTests {

    private func makeCategoryUseCase(_ store: TestStore) -> DeleteCategoryUseCase {
        DeleteCategoryUseCase(
            categoryRepository: store.categories,
            transactionRepository: store.transactions,
            budgetRepository: store.budgets
        )
    }

    private func makeAccountUseCase(_ store: TestStore) -> DeleteAccountUseCase {
        DeleteAccountUseCase(
            accountRepository: store.accounts,
            transactionRepository: store.transactions
        )
    }

    // MARK: - Categories

    @Test("a category used by a transaction can't be deleted")
    func categoryInUseByTransaction() throws {
        let store = TestStore()
        let category = Sample.category(name: "Food")
        try store.categories.add(category)
        try store.transactions.add(Sample.transaction(categoryId: category.id))

        #expect(throws: AppError.self) {
            try makeCategoryUseCase(store)(id: category.id)
        }
        #expect(try store.categories.fetchAll().count == 1)
    }

    @Test("a category with a budget can't be deleted")
    func categoryInUseByBudget() throws {
        let store = TestStore()
        let category = Sample.category(name: "Food")
        try store.categories.add(category)
        try store.budgets.add(Sample.budget(categoryId: category.id))

        #expect(throws: AppError.self) {
            try makeCategoryUseCase(store)(id: category.id)
        }
    }

    @Test("an unused category is deleted")
    func unusedCategoryDeletes() throws {
        let store = TestStore()
        let category = Sample.category(name: "Unused")
        try store.categories.add(category)

        try makeCategoryUseCase(store)(id: category.id)
        #expect(try store.categories.fetchAll().isEmpty)
    }

    // MARK: - Accounts

    @Test("an account used by a transaction can't be deleted")
    func accountInUse() throws {
        let store = TestStore()
        let account = Sample.account(name: "Bank")
        try store.accounts.add(account)
        try store.transactions.add(Sample.transaction(accountId: account.id))

        #expect(throws: AppError.self) {
            try makeAccountUseCase(store)(id: account.id)
        }
        #expect(try store.accounts.fetchAll().count == 1)
    }

    @Test("an unused account is deleted")
    func unusedAccountDeletes() throws {
        let store = TestStore()
        let account = Sample.account(name: "Spare")
        try store.accounts.add(account)

        try makeAccountUseCase(store)(id: account.id)
        #expect(try store.accounts.fetchAll().isEmpty)
    }
}
