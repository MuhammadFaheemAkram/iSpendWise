//
//  TransactionMapper.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

/// Translates `Transaction` between its DTO, persistence, and domain forms.
enum TransactionMapper {
    static func domain(from dto: TransactionDTO) -> Transaction {
        Transaction(
            id: dto.id,
            title: dto.title,
            amount: Money(amount: dto.amount, currencyCode: dto.currencyCode),
            type: TransactionType(rawValue: dto.type) ?? .expense,
            categoryId: dto.categoryId,
            accountId: dto.accountId,
            date: dto.date,
            note: dto.note,
            createdAt: dto.createdAt,
            updatedAt: dto.updatedAt
        )
    }

    static func domain(from entity: TransactionEntity) -> Transaction {
        Transaction(
            id: entity.id,
            title: entity.title,
            amount: Money(amount: entity.amount, currencyCode: entity.currencyCode),
            type: TransactionType(rawValue: entity.typeRaw) ?? .expense,
            categoryId: entity.categoryId,
            accountId: entity.accountId,
            date: entity.date,
            note: entity.note,
            createdAt: entity.createdAt,
            updatedAt: entity.updatedAt
        )
    }

    static func entity(from domain: Transaction) -> TransactionEntity {
        TransactionEntity(
            id: domain.id,
            title: domain.title,
            amount: domain.amount.amount,
            currencyCode: domain.amount.currencyCode,
            typeRaw: domain.type.rawValue,
            categoryId: domain.categoryId,
            accountId: domain.accountId,
            date: domain.date,
            note: domain.note,
            createdAt: domain.createdAt,
            updatedAt: domain.updatedAt
        )
    }

    static func apply(_ domain: Transaction, to entity: TransactionEntity) {
        entity.title = domain.title
        entity.amount = domain.amount.amount
        entity.currencyCode = domain.amount.currencyCode
        entity.typeRaw = domain.type.rawValue
        entity.categoryId = domain.categoryId
        entity.accountId = domain.accountId
        entity.date = domain.date
        entity.note = domain.note
        entity.updatedAt = domain.updatedAt
    }
}
