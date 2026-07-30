//
//  Entities.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation
import SwiftData

/// SwiftData persistence models — the on-disk representation of the domain.
///
/// These `@Model` classes are intentionally kept separate from the domain
/// value types: mappers translate between the two. Relationships are expressed
/// as `UUID` references (matching the domain), rather than SwiftData object
/// relationships, to keep the domain graph flat and mapping deterministic.
/// Amounts are stored as `Decimal` for exact money arithmetic.

@Model
final class CategoryEntity {
    @Attribute(.unique) var id: UUID
    var name: String
    var typeRaw: String
    var iconName: String
    var colorHex: String

    init(id: UUID, name: String, typeRaw: String, iconName: String, colorHex: String) {
        self.id = id
        self.name = name
        self.typeRaw = typeRaw
        self.iconName = iconName
        self.colorHex = colorHex
    }
}

@Model
final class AccountEntity {
    @Attribute(.unique) var id: UUID
    var name: String
    var typeRaw: String
    var balance: Decimal
    var currencyCode: String

    init(id: UUID, name: String, typeRaw: String, balance: Decimal, currencyCode: String) {
        self.id = id
        self.name = name
        self.typeRaw = typeRaw
        self.balance = balance
        self.currencyCode = currencyCode
    }
}

@Model
final class TransactionEntity {
    @Attribute(.unique) var id: UUID
    var title: String
    var amount: Decimal
    var currencyCode: String
    var typeRaw: String
    var categoryId: UUID
    var accountId: UUID
    var date: Date
    var note: String?
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID,
        title: String,
        amount: Decimal,
        currencyCode: String,
        typeRaw: String,
        categoryId: UUID,
        accountId: UUID,
        date: Date,
        note: String?,
        createdAt: Date,
        updatedAt: Date
    ) {
        self.id = id
        self.title = title
        self.amount = amount
        self.currencyCode = currencyCode
        self.typeRaw = typeRaw
        self.categoryId = categoryId
        self.accountId = accountId
        self.date = date
        self.note = note
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

@Model
final class BudgetEntity {
    @Attribute(.unique) var id: UUID
    var categoryId: UUID
    var month: String
    var limit: Decimal
    var currencyCode: String

    init(id: UUID, categoryId: UUID, month: String, limit: Decimal, currencyCode: String) {
        self.id = id
        self.categoryId = categoryId
        self.month = month
        self.limit = limit
        self.currencyCode = currencyCode
    }
}

@Model
final class RecurringTransactionEntity {
    @Attribute(.unique) var id: UUID
    var title: String
    var amount: Decimal
    var currencyCode: String
    var typeRaw: String
    var categoryId: UUID
    var accountId: UUID
    var frequencyRaw: String
    var startDate: Date
    var isEnabled: Bool
    var note: String?

    init(
        id: UUID,
        title: String,
        amount: Decimal,
        currencyCode: String,
        typeRaw: String,
        categoryId: UUID,
        accountId: UUID,
        frequencyRaw: String,
        startDate: Date,
        isEnabled: Bool,
        note: String?
    ) {
        self.id = id
        self.title = title
        self.amount = amount
        self.currencyCode = currencyCode
        self.typeRaw = typeRaw
        self.categoryId = categoryId
        self.accountId = accountId
        self.frequencyRaw = frequencyRaw
        self.startDate = startDate
        self.isEnabled = isEnabled
        self.note = note
    }
}
