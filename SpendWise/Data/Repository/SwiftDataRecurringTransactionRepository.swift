//
//  SwiftDataRecurringTransactionRepository.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation
import SwiftData

/// SwiftData-backed `RecurringTransactionRepository`.
@MainActor
final class SwiftDataRecurringTransactionRepository: RecurringTransactionRepository {
    private let context: ModelContext
    private let notifier: StoreNotifier

    init(context: ModelContext, notifier: StoreNotifier) {
        self.context = context
        self.notifier = notifier
    }

    func observeAll() -> AsyncStream<[RecurringTransaction]> {
        let notifier = self.notifier
        return AsyncStream { continuation in
            continuation.yield(self.current())
            let token = notifier.subscribe { [weak self] in
                guard let self else { return }
                continuation.yield(self.current())
            }
            continuation.onTermination = { _ in
                Task { @MainActor in notifier.unsubscribe(token) }
            }
        }
    }

    func fetchAll() throws -> [RecurringTransaction] {
        do {
            let descriptor = FetchDescriptor<RecurringTransactionEntity>(
                sortBy: [SortDescriptor(\.startDate, order: .reverse)]
            )
            return try context.fetch(descriptor).map(RecurringTransactionMapper.domain(from:))
        } catch {
            throw AppError.persistence
        }
    }

    func fetch(id: UUID) throws -> RecurringTransaction? {
        try entity(id: id).map(RecurringTransactionMapper.domain(from:))
    }

    func add(_ recurring: RecurringTransaction) throws {
        context.insert(RecurringTransactionMapper.entity(from: recurring))
        try save()
    }

    func update(_ recurring: RecurringTransaction) throws {
        guard let entity = try entity(id: recurring.id) else { throw AppError.notFound }
        RecurringTransactionMapper.apply(recurring, to: entity)
        try save()
    }

    func delete(id: UUID) throws {
        guard let entity = try entity(id: id) else { throw AppError.notFound }
        context.delete(entity)
        try save()
    }

    // MARK: - Helpers

    private func entity(id: UUID) throws -> RecurringTransactionEntity? {
        do {
            let descriptor = FetchDescriptor<RecurringTransactionEntity>(
                predicate: #Predicate { $0.id == id }
            )
            return try context.fetch(descriptor).first
        } catch {
            throw AppError.persistence
        }
    }

    private func current() -> [RecurringTransaction] {
        (try? fetchAll()) ?? []
    }

    private func save() throws {
        do {
            try context.save()
            notifier.notify()
        } catch {
            throw AppError.persistence
        }
    }
}
