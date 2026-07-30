//
//  MapperTests.swift
//  SpendWiseTests
//
//  Created by BitFuse on 30/07/2026.
//

import Testing
import Foundation
@testable import SpendWise

@MainActor
@Suite("Mappers")
struct MapperTests {
    @Test("Category DTO maps into a domain category")
    func categoryFromDTO() {
        let dto = CategoryDTO(
            id: UUID(),
            name: "Food",
            type: "expense",
            iconName: "fork.knife",
            colorHex: "#FF9500"
        )
        let category = CategoryMapper.domain(from: dto)
        #expect(category.id == dto.id)
        #expect(category.name == "Food")
        #expect(category.type == .expense)
        #expect(category.iconName == "fork.knife")
        #expect(category.colorHex == "#FF9500")
    }

    @Test("Category survives a domain → entity → domain round trip")
    func categoryRoundTrip() {
        let original = Sample.category(name: "Transport", type: .expense)
        let restored = CategoryMapper.domain(from: CategoryMapper.entity(from: original))
        #expect(restored == original)
    }

    @Test("Account round trip preserves balance and type")
    func accountRoundTrip() {
        let original = Sample.account(name: "Wallet", type: .wallet, amount: 250.50)
        let restored = AccountMapper.domain(from: AccountMapper.entity(from: original))
        #expect(restored == original)
    }

    @Test("Transaction round trip preserves all fields")
    func transactionRoundTrip() {
        let original = Sample.transaction(title: "Salary", amount: 3000, type: .income)
        let restored = TransactionMapper.domain(from: TransactionMapper.entity(from: original))
        #expect(restored == original)
        #expect(restored.signedAmount == 3000)
    }

    @Test("Budget round trip preserves limit; spent defaults to zero")
    func budgetRoundTrip() {
        let original = Sample.budget(limit: 300)
        let restored = BudgetMapper.domain(from: BudgetMapper.entity(from: original))
        #expect(restored.id == original.id)
        #expect(restored.limit == original.limit)
        #expect(restored.month == original.month)
        #expect(restored.spent.amount == 0)
    }
}
