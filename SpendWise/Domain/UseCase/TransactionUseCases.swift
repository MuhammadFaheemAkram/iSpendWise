//
//  TransactionUseCases.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

/// Streams all transactions from the store as they change.
struct ObserveTransactionsUseCase {
    let repository: any TransactionRepository

    func callAsFunction() -> AsyncStream<[Transaction]> {
        repository.observeAll()
    }
}

/// Removes a transaction by id.
struct DeleteTransactionUseCase {
    let repository: any TransactionRepository

    func callAsFunction(id: UUID) throws {
        try repository.delete(id: id)
    }
}

/// Filters transactions by free-text against title and note.
///
/// A pure function (no I/O) so it is fast and trivially testable.
struct SearchTransactionsUseCase {
    func callAsFunction(_ transactions: [Transaction], text: String) -> [Transaction] {
        let query = text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !query.isEmpty else { return transactions }
        return transactions.filter { transaction in
            transaction.title.lowercased().contains(query)
                || (transaction.note?.lowercased().contains(query) ?? false)
        }
    }
}

/// Applies type / category / account / date-range filters and a sort order.
///
/// Search text is handled separately by `SearchTransactionsUseCase`; this use
/// case is purely about structured filtering and ordering.
struct FilterTransactionsUseCase {
    func callAsFunction(_ transactions: [Transaction], query: TransactionQuery) -> [Transaction] {
        var result = transactions

        if let type = query.type.transactionType {
            result = result.filter { $0.type == type }
        }
        if let categoryId = query.categoryId {
            result = result.filter { $0.categoryId == categoryId }
        }
        if let accountId = query.accountId {
            result = result.filter { $0.accountId == accountId }
        }
        if let start = query.startDate {
            result = result.filter { $0.date >= start }
        }
        if let end = query.endDate {
            result = result.filter { $0.date <= end }
        }

        return sorted(result, by: query.sortOrder)
    }

    private func sorted(_ transactions: [Transaction], by order: TransactionSortOrder) -> [Transaction] {
        switch order {
        case .newest:
            return transactions.sorted { $0.date > $1.date }
        case .oldest:
            return transactions.sorted { $0.date < $1.date }
        case .highestAmount:
            return transactions.sorted { $0.amount.amount > $1.amount.amount }
        case .lowestAmount:
            return transactions.sorted { $0.amount.amount < $1.amount.amount }
        }
    }
}
