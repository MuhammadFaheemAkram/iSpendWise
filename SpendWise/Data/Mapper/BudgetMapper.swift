//
//  BudgetMapper.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

/// Translates `Budget` between its DTO, persistence, and domain forms.
///
/// Note that `spent` is never mapped here — it is a derived figure computed
/// from transactions elsewhere, so a budget read from storage starts at zero
/// spent.
enum BudgetMapper {
    static func domain(from dto: BudgetDTO) -> Budget {
        Budget(
            id: dto.id,
            categoryId: dto.categoryId,
            month: dto.month,
            limit: Money(amount: dto.limit, currencyCode: dto.currencyCode)
        )
    }

    static func domain(from entity: BudgetEntity) -> Budget {
        Budget(
            id: entity.id,
            categoryId: entity.categoryId,
            month: entity.month,
            limit: Money(amount: entity.limit, currencyCode: entity.currencyCode)
        )
    }

    static func entity(from domain: Budget) -> BudgetEntity {
        BudgetEntity(
            id: domain.id,
            categoryId: domain.categoryId,
            month: domain.month,
            limit: domain.limit.amount,
            currencyCode: domain.limit.currencyCode
        )
    }

    static func apply(_ domain: Budget, to entity: BudgetEntity) {
        entity.categoryId = domain.categoryId
        entity.month = domain.month
        entity.limit = domain.limit.amount
        entity.currencyCode = domain.limit.currencyCode
    }
}
