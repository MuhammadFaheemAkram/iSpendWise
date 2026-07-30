//
//  SwiftDataCategoryRepository.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation
import SwiftData

/// SwiftData-backed `CategoryRepository`.
@MainActor
final class SwiftDataCategoryRepository: CategoryRepository {
    private let context: ModelContext
    private let notifier: StoreNotifier

    init(context: ModelContext, notifier: StoreNotifier) {
        self.context = context
        self.notifier = notifier
    }

    func observeAll() -> AsyncStream<[Category]> {
        let notifier = self.notifier
        return AsyncStream { continuation in
            continuation.yield(self.currentCategories())
            let token = notifier.subscribe { [weak self] in
                guard let self else { return }
                continuation.yield(self.currentCategories())
            }
            continuation.onTermination = { _ in
                Task { @MainActor in notifier.unsubscribe(token) }
            }
        }
    }

    func fetchAll() throws -> [Category] {
        do {
            let descriptor = FetchDescriptor<CategoryEntity>(
                sortBy: [SortDescriptor(\.name)]
            )
            return try context.fetch(descriptor).map(CategoryMapper.domain(from:))
        } catch {
            throw AppError.persistence
        }
    }

    func fetch(id: UUID) throws -> Category? {
        try entity(id: id).map(CategoryMapper.domain(from:))
    }

    func add(_ category: Category) throws {
        context.insert(CategoryMapper.entity(from: category))
        try save()
    }

    func update(_ category: Category) throws {
        guard let entity = try entity(id: category.id) else { throw AppError.notFound }
        CategoryMapper.apply(category, to: entity)
        try save()
    }

    func delete(id: UUID) throws {
        guard let entity = try entity(id: id) else { throw AppError.notFound }
        context.delete(entity)
        try save()
    }

    // MARK: - Helpers

    private func entity(id: UUID) throws -> CategoryEntity? {
        do {
            let descriptor = FetchDescriptor<CategoryEntity>(
                predicate: #Predicate { $0.id == id }
            )
            return try context.fetch(descriptor).first
        } catch {
            throw AppError.persistence
        }
    }

    private func currentCategories() -> [Category] {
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
