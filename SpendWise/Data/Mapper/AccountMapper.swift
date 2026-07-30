//
//  AccountMapper.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

/// Translates `Account` between its DTO, persistence, and domain forms.
enum AccountMapper {
    static func domain(from dto: AccountDTO) -> Account {
        Account(
            id: dto.id,
            name: dto.name,
            type: AccountType(rawValue: dto.type) ?? .cash,
            balance: Money(amount: dto.balance, currencyCode: dto.currencyCode)
        )
    }

    static func domain(from entity: AccountEntity) -> Account {
        Account(
            id: entity.id,
            name: entity.name,
            type: AccountType(rawValue: entity.typeRaw) ?? .cash,
            balance: Money(amount: entity.balance, currencyCode: entity.currencyCode)
        )
    }

    static func entity(from domain: Account) -> AccountEntity {
        AccountEntity(
            id: domain.id,
            name: domain.name,
            typeRaw: domain.type.rawValue,
            balance: domain.balance.amount,
            currencyCode: domain.balance.currencyCode
        )
    }

    static func apply(_ domain: Account, to entity: AccountEntity) {
        entity.name = domain.name
        entity.typeRaw = domain.type.rawValue
        entity.balance = domain.balance.amount
        entity.currencyCode = domain.balance.currencyCode
    }
}
