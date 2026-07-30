//
//  SwiftDataAccountRepository.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation
import SwiftData

/// SwiftData-backed `AccountRepository`.
@MainActor
final class SwiftDataAccountRepository: AccountRepository {
    private let context: ModelContext
    private let notifier: StoreNotifier

    init(context: ModelContext, notifier: StoreNotifier) {
        self.context = context
        self.notifier = notifier
    }

    func observeAll() -> AsyncStream<[Account]> {
        let notifier = self.notifier
        return AsyncStream { continuation in
            continuation.yield(self.currentAccounts())
            let token = notifier.subscribe { [weak self] in
                guard let self else { return }
                continuation.yield(self.currentAccounts())
            }
            continuation.onTermination = { _ in
                Task { @MainActor in notifier.unsubscribe(token) }
            }
        }
    }

    func fetchAll() throws -> [Account] {
        do {
            let descriptor = FetchDescriptor<AccountEntity>(
                sortBy: [SortDescriptor(\.name)]
            )
            return try context.fetch(descriptor).map(AccountMapper.domain(from:))
        } catch {
            throw AppError.persistence
        }
    }

    func fetch(id: UUID) throws -> Account? {
        try entity(id: id).map(AccountMapper.domain(from:))
    }

    func add(_ account: Account) throws {
        context.insert(AccountMapper.entity(from: account))
        try save()
    }

    func update(_ account: Account) throws {
        guard let entity = try entity(id: account.id) else { throw AppError.notFound }
        AccountMapper.apply(account, to: entity)
        try save()
    }

    func delete(id: UUID) throws {
        guard let entity = try entity(id: id) else { throw AppError.notFound }
        context.delete(entity)
        try save()
    }

    // MARK: - Helpers

    private func entity(id: UUID) throws -> AccountEntity? {
        do {
            let descriptor = FetchDescriptor<AccountEntity>(
                predicate: #Predicate { $0.id == id }
            )
            return try context.fetch(descriptor).first
        } catch {
            throw AppError.persistence
        }
    }

    private func currentAccounts() -> [Account] {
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
