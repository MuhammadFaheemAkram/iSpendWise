//
//  CategoryMapper.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

/// Translates `Category` between its DTO, persistence, and domain forms.
///
/// Keeping mapping in one place means the domain model never needs to know
/// about JSON keys or SwiftData entities.
enum CategoryMapper {
    static func domain(from dto: CategoryDTO) -> Category {
        Category(
            id: dto.id,
            name: dto.name,
            type: TransactionType(rawValue: dto.type) ?? .expense,
            iconName: dto.iconName,
            colorHex: dto.colorHex
        )
    }

    static func domain(from entity: CategoryEntity) -> Category {
        Category(
            id: entity.id,
            name: entity.name,
            type: TransactionType(rawValue: entity.typeRaw) ?? .expense,
            iconName: entity.iconName,
            colorHex: entity.colorHex
        )
    }

    static func entity(from domain: Category) -> CategoryEntity {
        CategoryEntity(
            id: domain.id,
            name: domain.name,
            typeRaw: domain.type.rawValue,
            iconName: domain.iconName,
            colorHex: domain.colorHex
        )
    }

    /// Applies domain values onto an existing entity (for updates).
    static func apply(_ domain: Category, to entity: CategoryEntity) {
        entity.name = domain.name
        entity.typeRaw = domain.type.rawValue
        entity.iconName = domain.iconName
        entity.colorHex = domain.colorHex
    }
}
