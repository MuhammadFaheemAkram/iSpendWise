//
//  EditTransactionUseCases.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

/// Persists a brand-new transaction.
struct AddTransactionUseCase {
    let repository: any TransactionRepository

    func callAsFunction(_ transaction: Transaction) throws {
        try repository.add(transaction)
    }
}

/// Persists changes to an existing transaction.
struct UpdateTransactionUseCase {
    let repository: any TransactionRepository

    func callAsFunction(_ transaction: Transaction) throws {
        try repository.update(transaction)
    }
}

/// Fetches a single transaction by id for the detail screen.
struct GetTransactionDetailUseCase {
    let repository: any TransactionRepository

    func callAsFunction(id: UUID) throws -> Transaction? {
        try repository.fetch(id: id)
    }
}
