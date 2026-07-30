//
//  AddEditTransactionViewModelTests.swift
//  SpendWiseTests
//
//  Created by BitFuse on 30/07/2026.
//

import Testing
import Foundation
@testable import SpendWise

@MainActor
@Suite("Add/Edit transaction view model")
struct AddEditTransactionViewModelTests {

    private struct Fixture {
        let environment: AppEnvironment
        let food: SpendWise.Category
        let salary: SpendWise.Category
        let bank: Account
    }

    private func makeFixture() -> Fixture {
        let environment = AppEnvironment.preview()
        let food = Sample.category(name: "Food", type: .expense)
        let salary = Sample.category(name: "Salary", type: .income)
        let bank = Sample.account(name: "Bank")
        try? environment.categoryRepository.add(food)
        try? environment.categoryRepository.add(salary)
        try? environment.accountRepository.add(bank)
        return Fixture(environment: environment, food: food, salary: salary, bank: bank)
    }

    // MARK: - Validation

    @Test("a missing title fails validation")
    func requiresTitle() {
        let fixture = makeFixture()
        let vm = AddEditTransactionViewModel(environment: fixture.environment)
        vm.load()
        vm.setAmount("10")
        vm.setTitle("   ")
        #expect(vm.save() == false)
        #expect(vm.state.titleError != nil)
    }

    @Test("a non-positive or unparseable amount fails validation")
    func requiresPositiveAmount() {
        let fixture = makeFixture()
        let vm = AddEditTransactionViewModel(environment: fixture.environment)
        vm.load()
        vm.setTitle("Lunch")

        vm.setAmount("0")
        #expect(vm.save() == false)
        #expect(vm.state.amountError != nil)

        vm.setAmount("-5")
        #expect(vm.save() == false)

        vm.setAmount("abc")
        #expect(vm.save() == false)
    }

    @Test("missing category or account fails validation")
    func requiresCategoryAndAccount() {
        let fixture = makeFixture()
        let vm = AddEditTransactionViewModel(environment: fixture.environment)
        vm.load()
        vm.setTitle("Lunch")
        vm.setAmount("10")
        vm.setCategory(nil)
        vm.setAccount(nil)
        #expect(vm.save() == false)
        #expect(vm.state.categoryError != nil)
        #expect(vm.state.accountError != nil)
    }

    // MARK: - Saving

    @Test("valid input saves a new transaction")
    func savesNewTransaction() throws {
        let fixture = makeFixture()
        let vm = AddEditTransactionViewModel(environment: fixture.environment)
        vm.load()
        vm.setType(.expense)
        vm.setTitle("Lunch")
        vm.setAmount("12.50")
        vm.setCategory(fixture.food.id)
        vm.setAccount(fixture.bank.id)

        #expect(vm.save() == true)
        #expect(vm.state.didSave)

        let all = try fixture.environment.transactionRepository.fetchAll()
        #expect(all.count == 1)
        #expect(all.first?.title == "Lunch")
        #expect(all.first?.amount.amount == Decimal(string: "12.50"))
        #expect(all.first?.type == .expense)
    }

    @Test("editing loads existing values and updates in place")
    func editsExistingTransaction() throws {
        let fixture = makeFixture()
        let original = Sample.transaction(
            title: "Old",
            amount: 5,
            type: .expense,
            categoryId: fixture.food.id,
            accountId: fixture.bank.id
        )
        try fixture.environment.transactionRepository.add(original)

        let vm = AddEditTransactionViewModel(environment: fixture.environment, editing: original.id)
        vm.load()
        #expect(vm.state.isEditing)
        #expect(vm.state.title == "Old")

        vm.setTitle("New Title")
        vm.setAmount("9")
        #expect(vm.save() == true)

        let updated = try fixture.environment.transactionRepository.fetch(id: original.id)
        #expect(updated?.title == "New Title")
        #expect(updated?.amount.amount == 9)
        // Updated in place, not duplicated, and createdAt preserved.
        #expect(try fixture.environment.transactionRepository.fetchAll().count == 1)
        #expect(updated?.createdAt == original.createdAt)
    }

    // MARK: - Behavior

    @Test("switching type resets an incompatible category")
    func typeSwitchResetsCategory() {
        let fixture = makeFixture()
        let vm = AddEditTransactionViewModel(environment: fixture.environment)
        vm.load()
        vm.setType(.expense)
        vm.setCategory(fixture.food.id)

        vm.setType(.income)
        // Food is an expense category, so it must be replaced by an income one.
        #expect(vm.state.categoryId == fixture.salary.id)
    }

    @Test("amount parsing accepts separators and rejects junk")
    func amountParsing() {
        #expect(AddEditTransactionViewModel.parseAmount("1,50") == Decimal(string: "1.50"))
        #expect(AddEditTransactionViewModel.parseAmount(" 42.50 ") == Decimal(string: "42.50"))
        #expect(AddEditTransactionViewModel.parseAmount("") == nil)
        #expect(AddEditTransactionViewModel.parseAmount("abc") == nil)
    }
}
