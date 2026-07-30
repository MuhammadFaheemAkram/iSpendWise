//
//  AccountUseCases.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

struct ObserveAccountsUseCase {
    let repository: any AccountRepository
    func callAsFunction() -> AsyncStream<[Account]> { repository.observeAll() }
}

struct AddAccountUseCase {
    let repository: any AccountRepository
    func callAsFunction(_ account: Account) throws { try repository.add(account) }
}

struct UpdateAccountUseCase {
    let repository: any AccountRepository
    func callAsFunction(_ account: Account) throws { try repository.update(account) }
}

/// Deletes an account only when no transaction references it.
struct DeleteAccountUseCase {
    let accountRepository: any AccountRepository
    let transactionRepository: any TransactionRepository

    func callAsFunction(id: UUID) throws {
        let transactions = try transactionRepository.fetchAll()
        if transactions.contains(where: { $0.accountId == id }) {
            throw AppError.validation("This account is used by transactions and can't be deleted.")
        }
        try accountRepository.delete(id: id)
    }
}

/// Derives each account's live balance: its starting balance plus the signed
/// net of all its transactions (income adds, expense subtracts).
struct CalculateAccountBalanceUseCase {
    func callAsFunction(accounts: [Account], transactions: [Transaction]) -> [AccountBalance] {
        accounts.map { account in
            let net = transactions
                .filter { $0.accountId == account.id }
                .reduce(Decimal.zero) { $0 + $1.signedAmount }
            return AccountBalance(
                account: account,
                balance: Money(
                    amount: account.balance.amount + net,
                    currencyCode: account.balance.currencyCode
                )
            )
        }
    }
}
