//
//  Repositories.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

/// Repository protocols owned by the domain layer.
///
/// Features depend on these abstractions, never on SwiftData directly. Each
/// exposes an `AsyncStream` so callers can *observe* the store as the single
/// source of truth, plus synchronous CRUD for one-shot reads and writes.
/// Implementations are `@MainActor` (SwiftData contexts are not `Sendable`),
/// so the protocols are `Sendable`-safe by virtue of main-actor isolation.

protocol CategoryRepository: Sendable {
    func observeAll() -> AsyncStream<[Category]>
    func fetchAll() throws -> [Category]
    func fetch(id: UUID) throws -> Category?
    func add(_ category: Category) throws
    func update(_ category: Category) throws
    func delete(id: UUID) throws
}

protocol AccountRepository: Sendable {
    func observeAll() -> AsyncStream<[Account]>
    func fetchAll() throws -> [Account]
    func fetch(id: UUID) throws -> Account?
    func add(_ account: Account) throws
    func update(_ account: Account) throws
    func delete(id: UUID) throws
}

protocol TransactionRepository: Sendable {
    func observeAll() -> AsyncStream<[Transaction]>
    func fetchAll() throws -> [Transaction]
    func fetch(id: UUID) throws -> Transaction?
    func add(_ transaction: Transaction) throws
    func update(_ transaction: Transaction) throws
    func delete(id: UUID) throws
}

protocol BudgetRepository: Sendable {
    func observeAll() -> AsyncStream<[Budget]>
    func fetchAll() throws -> [Budget]
    func fetch(id: UUID) throws -> Budget?
    func add(_ budget: Budget) throws
    func update(_ budget: Budget) throws
    func delete(id: UUID) throws
}

protocol RecurringTransactionRepository: Sendable {
    func observeAll() -> AsyncStream<[RecurringTransaction]>
    func fetchAll() throws -> [RecurringTransaction]
    func fetch(id: UUID) throws -> RecurringTransaction?
    func add(_ recurring: RecurringTransaction) throws
    func update(_ recurring: RecurringTransaction) throws
    func delete(id: UUID) throws
}
