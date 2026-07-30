//
//  AccountsViewModel.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation
import Observation

/// Manages accounts and their *derived* balances. Observes the account stream
/// (which re-emits on any store write, including transactions) and recomputes
/// each balance from transactions.
@MainActor
@Observable
final class AccountsViewModel {
    private(set) var balances: [AccountBalance] = []
    var errorMessage: String?

    private let observeAccounts: ObserveAccountsUseCase
    private let addAccount: AddAccountUseCase
    private let updateAccount: UpdateAccountUseCase
    private let deleteAccount: DeleteAccountUseCase
    private let calculateBalances = CalculateAccountBalanceUseCase()
    private let transactionRepository: any TransactionRepository
    private let settingsStore: SettingsStore

    init(environment: AppEnvironment) {
        self.observeAccounts = ObserveAccountsUseCase(repository: environment.accountRepository)
        self.addAccount = AddAccountUseCase(repository: environment.accountRepository)
        self.updateAccount = UpdateAccountUseCase(repository: environment.accountRepository)
        self.deleteAccount = DeleteAccountUseCase(
            accountRepository: environment.accountRepository,
            transactionRepository: environment.transactionRepository
        )
        self.transactionRepository = environment.transactionRepository
        self.settingsStore = environment.settingsStore
    }

    var totalBalance: Money {
        let total = balances.reduce(Decimal.zero) { $0 + $1.balance.amount }
        return Money(amount: total, currencyCode: settingsStore.currencyCode)
    }

    func observe() async {
        for await accounts in observeAccounts() {
            let transactions = (try? transactionRepository.fetchAll()) ?? []
            balances = calculateBalances(accounts: accounts, transactions: transactions)
        }
    }

    func save(_ account: Account, isNew: Bool) {
        do {
            if isNew {
                try addAccount(account)
            } else {
                try updateAccount(account)
            }
        } catch {
            present(error)
        }
    }

    func delete(id: UUID) {
        do {
            try deleteAccount(id: id)
        } catch {
            present(error)
        }
    }

    private func present(_ error: Error) {
        errorMessage = (error as? AppError)?.userMessage ?? AppError.unknown.userMessage
    }
}
