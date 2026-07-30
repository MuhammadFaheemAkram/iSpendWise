//
//  RecurringUseCases.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

struct ObserveRecurringUseCase {
    let repository: any RecurringTransactionRepository
    func callAsFunction() -> AsyncStream<[RecurringTransaction]> { repository.observeAll() }
}

struct AddRecurringUseCase {
    let repository: any RecurringTransactionRepository
    func callAsFunction(_ recurring: RecurringTransaction) throws { try repository.add(recurring) }
}

struct UpdateRecurringUseCase {
    let repository: any RecurringTransactionRepository
    func callAsFunction(_ recurring: RecurringTransaction) throws { try repository.update(recurring) }
}

struct DeleteRecurringUseCase {
    let repository: any RecurringTransactionRepository
    func callAsFunction(id: UUID) throws { try repository.delete(id: id) }
}

/// Flips a recurring transaction's enabled flag and persists it, returning the
/// updated value so callers can (de)schedule a reminder.
struct ToggleRecurringUseCase {
    let repository: any RecurringTransactionRepository

    @discardableResult
    func callAsFunction(id: UUID, isEnabled: Bool) throws -> RecurringTransaction {
        guard var recurring = try repository.fetch(id: id) else { throw AppError.notFound }
        recurring.isEnabled = isEnabled
        try repository.update(recurring)
        return recurring
    }
}
