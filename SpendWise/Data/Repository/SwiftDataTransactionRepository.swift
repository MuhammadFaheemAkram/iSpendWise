//
//  SwiftDataTransactionRepository.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation
import SwiftData

/// SwiftData-backed `TransactionRepository`.
///
/// Runs on the main actor because a `ModelContext` is not `Sendable`. Every
/// write saves the context and pings the shared `StoreNotifier`, which re-emits
/// all open `observeAll` streams — the mechanism that keeps the UI in sync with
/// the single source of truth.
@MainActor
final class SwiftDataTransactionRepository: TransactionRepository {
    private let context: ModelContext
    private let notifier: StoreNotifier

    init(context: ModelContext, notifier: StoreNotifier) {
        self.context = context
        self.notifier = notifier
    }

    func observeAll() -> AsyncStream<[Transaction]> {
        let notifier = self.notifier
        return AsyncStream { continuation in
            continuation.yield(self.currentTransactions())
            let token = notifier.subscribe { [weak self] in
                guard let self else { return }
                continuation.yield(self.currentTransactions())
            }
            continuation.onTermination = { _ in
                Task { @MainActor in notifier.unsubscribe(token) }
            }
        }
    }

    func fetchAll() throws -> [Transaction] {
        do {
            let descriptor = FetchDescriptor<TransactionEntity>(
                sortBy: [SortDescriptor(\.date, order: .reverse)]
            )
            return try context.fetch(descriptor).map(TransactionMapper.domain(from:))
        } catch {
            throw AppError.persistence
        }
    }

    func fetch(id: UUID) throws -> Transaction? {
        try entity(id: id).map(TransactionMapper.domain(from:))
    }

    func add(_ transaction: Transaction) throws {
        context.insert(TransactionMapper.entity(from: transaction))
        try save()
    }

    func update(_ transaction: Transaction) throws {
        guard let entity = try entity(id: transaction.id) else { throw AppError.notFound }
        TransactionMapper.apply(transaction, to: entity)
        try save()
    }

    func delete(id: UUID) throws {
        guard let entity = try entity(id: id) else { throw AppError.notFound }
        context.delete(entity)
        try save()
    }

    // MARK: - Helpers

    private func entity(id: UUID) throws -> TransactionEntity? {
        do {
            let descriptor = FetchDescriptor<TransactionEntity>(
                predicate: #Predicate { $0.id == id }
            )
            return try context.fetch(descriptor).first
        } catch {
            throw AppError.persistence
        }
    }

    private func currentTransactions() -> [Transaction] {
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
