//
//  Transaction.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

/// A single income or expense entry — the core record of the app.
///
/// References its category and account by `UUID` (a lightweight foreign-key
/// style) so the domain model stays a flat, value-type graph independent of
/// how persistence models relationships.
struct Transaction: Identifiable, Sendable, Equatable, Hashable {
    let id: UUID
    var title: String
    var amount: Money
    var type: TransactionType
    var categoryId: UUID
    var accountId: UUID
    var date: Date
    var note: String?
    let createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        amount: Money,
        type: TransactionType,
        categoryId: UUID,
        accountId: UUID,
        date: Date,
        note: String? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.amount = amount
        self.type = type
        self.categoryId = categoryId
        self.accountId = accountId
        self.date = date
        self.note = note
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    /// The amount signed by its type: positive for income, negative for expense.
    /// Used when summing transactions into balances and summaries.
    var signedAmount: Decimal {
        amount.amount * type.signMultiplier
    }
}
