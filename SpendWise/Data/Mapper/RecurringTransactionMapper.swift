//
//  RecurringTransactionMapper.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

/// Translates `RecurringTransaction` between its persistence and domain forms.
enum RecurringTransactionMapper {
    static func domain(from entity: RecurringTransactionEntity) -> RecurringTransaction {
        RecurringTransaction(
            id: entity.id,
            title: entity.title,
            amount: Money(amount: entity.amount, currencyCode: entity.currencyCode),
            type: TransactionType(rawValue: entity.typeRaw) ?? .expense,
            categoryId: entity.categoryId,
            accountId: entity.accountId,
            frequency: RecurrenceFrequency(rawValue: entity.frequencyRaw) ?? .monthly,
            startDate: entity.startDate,
            isEnabled: entity.isEnabled,
            note: entity.note
        )
    }

    static func entity(from domain: RecurringTransaction) -> RecurringTransactionEntity {
        RecurringTransactionEntity(
            id: domain.id,
            title: domain.title,
            amount: domain.amount.amount,
            currencyCode: domain.amount.currencyCode,
            typeRaw: domain.type.rawValue,
            categoryId: domain.categoryId,
            accountId: domain.accountId,
            frequencyRaw: domain.frequency.rawValue,
            startDate: domain.startDate,
            isEnabled: domain.isEnabled,
            note: domain.note
        )
    }

    static func apply(_ domain: RecurringTransaction, to entity: RecurringTransactionEntity) {
        entity.title = domain.title
        entity.amount = domain.amount.amount
        entity.currencyCode = domain.amount.currencyCode
        entity.typeRaw = domain.type.rawValue
        entity.categoryId = domain.categoryId
        entity.accountId = domain.accountId
        entity.frequencyRaw = domain.frequency.rawValue
        entity.startDate = domain.startDate
        entity.isEnabled = domain.isEnabled
        entity.note = domain.note
    }
}
