//
//  TransactionDetailViewModel.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation
import Observation

/// Drives the transaction detail screen. Observes the store so the detail
/// updates live after an edit, and reports when the transaction no longer
/// exists (e.g. after deletion) so the view can pop itself.
@MainActor
@Observable
final class TransactionDetailViewModel {
    private(set) var transaction: Transaction?
    private(set) var category: Category?
    private(set) var account: Account?
    private(set) var isMissing = false

    private let transactionId: UUID
    private let observeTransactions: ObserveTransactionsUseCase
    private let deleteTransaction: DeleteTransactionUseCase
    private let categoryRepository: any CategoryRepository
    private let accountRepository: any AccountRepository

    init(environment: AppEnvironment, transactionId: UUID) {
        self.transactionId = transactionId
        self.observeTransactions = ObserveTransactionsUseCase(repository: environment.transactionRepository)
        self.deleteTransaction = DeleteTransactionUseCase(repository: environment.transactionRepository)
        self.categoryRepository = environment.categoryRepository
        self.accountRepository = environment.accountRepository
    }

    func observe() async {
        for await transactions in observeTransactions() {
            update(from: transactions)
        }
    }

    func delete() {
        try? deleteTransaction(id: transactionId)
    }

    private func update(from transactions: [Transaction]) {
        guard let match = transactions.first(where: { $0.id == transactionId }) else {
            // Only flag as missing once we've actually loaded something, or when
            // a previously-shown transaction disappears (deleted).
            if transaction != nil || !transactions.isEmpty {
                isMissing = true
            }
            return
        }
        transaction = match
        category = try? categoryRepository.fetch(id: match.categoryId)
        account = try? accountRepository.fetch(id: match.accountId)
    }
}
