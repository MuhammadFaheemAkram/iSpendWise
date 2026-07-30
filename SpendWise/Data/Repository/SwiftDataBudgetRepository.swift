//
//  SwiftDataBudgetRepository.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation
import SwiftData

/// SwiftData-backed `BudgetRepository`.
@MainActor
final class SwiftDataBudgetRepository: BudgetRepository {
    private let context: ModelContext
    private let notifier: StoreNotifier

    init(context: ModelContext, notifier: StoreNotifier) {
        self.context = context
        self.notifier = notifier
    }

    func observeAll() -> AsyncStream<[Budget]> {
        let notifier = self.notifier
        return AsyncStream { continuation in
            continuation.yield(self.currentBudgets())
            let token = notifier.subscribe { [weak self] in
                guard let self else { return }
                continuation.yield(self.currentBudgets())
            }
            continuation.onTermination = { _ in
                Task { @MainActor in notifier.unsubscribe(token) }
            }
        }
    }

    func fetchAll() throws -> [Budget] {
        do {
            let descriptor = FetchDescriptor<BudgetEntity>(
                sortBy: [SortDescriptor(\.month, order: .reverse)]
            )
            return try context.fetch(descriptor).map(BudgetMapper.domain(from:))
        } catch {
            throw AppError.persistence
        }
    }

    func fetch(id: UUID) throws -> Budget? {
        try entity(id: id).map(BudgetMapper.domain(from:))
    }

    func add(_ budget: Budget) throws {
        context.insert(BudgetMapper.entity(from: budget))
        try save()
    }

    func update(_ budget: Budget) throws {
        guard let entity = try entity(id: budget.id) else { throw AppError.notFound }
        BudgetMapper.apply(budget, to: entity)
        try save()
    }

    func delete(id: UUID) throws {
        guard let entity = try entity(id: id) else { throw AppError.notFound }
        context.delete(entity)
        try save()
    }

    // MARK: - Helpers

    private func entity(id: UUID) throws -> BudgetEntity? {
        do {
            let descriptor = FetchDescriptor<BudgetEntity>(
                predicate: #Predicate { $0.id == id }
            )
            return try context.fetch(descriptor).first
        } catch {
            throw AppError.persistence
        }
    }

    private func currentBudgets() -> [Budget] {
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
