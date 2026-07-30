//
//  AccountBalanceTests.swift
//  SpendWiseTests
//
//  Created by BitFuse on 30/07/2026.
//

import Testing
import Foundation
@testable import SpendWise

@MainActor
@Suite("Account balance derivation")
struct AccountBalanceTests {
    @Test("balance is starting plus net of income minus expense")
    func derivedBalance() {
        let account = Sample.account(id: UUID(), name: "Bank", amount: 1000)
        let other = Sample.account(id: UUID(), name: "Cash", amount: 50)
        let transactions = [
            Sample.transaction(amount: 500, type: .income, accountId: account.id),
            Sample.transaction(amount: 200, type: .expense, accountId: account.id),
            Sample.transaction(amount: 30, type: .expense, accountId: account.id),
            // Belongs to the other account — must not affect Bank.
            Sample.transaction(amount: 999, type: .expense, accountId: other.id)
        ]
        let result = CalculateAccountBalanceUseCase()(
            accounts: [account, other],
            transactions: transactions
        )
        let bank = result.first { $0.account.id == account.id }
        // 1000 + 500 - 200 - 30 = 1270
        #expect(bank?.balance.amount == 1270)
    }

    @Test("an account with no transactions keeps its starting balance")
    func noTransactions() {
        let account = Sample.account(amount: 250)
        let result = CalculateAccountBalanceUseCase()(accounts: [account], transactions: [])
        #expect(result.first?.balance.amount == 250)
    }
}
