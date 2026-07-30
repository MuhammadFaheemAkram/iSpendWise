//
//  Category.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

/// A spending or income category (e.g. Food, Salary).
///
/// A plain `Sendable` value type in the domain layer — free of any SwiftData
/// or Codable concerns, which live in the persistence and networking layers
/// respectively and are bridged by mappers.
struct Category: Identifiable, Sendable, Equatable, Hashable {
    let id: UUID
    var name: String
    var type: TransactionType
    var iconName: String
    var colorHex: String

    init(
        id: UUID = UUID(),
        name: String,
        type: TransactionType,
        iconName: String,
        colorHex: String
    ) {
        self.id = id
        self.name = name
        self.type = type
        self.iconName = iconName
        self.colorHex = colorHex
    }
}
