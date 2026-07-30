//
//  FinanceDTOs.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

/// Data-transfer objects decoded from the (fake) finance API's JSON.
///
/// DTOs are `Codable` and mirror the wire format exactly. They are deliberately
/// separate from domain models: mappers translate DTO → domain so that a change
/// in the JSON shape never leaks into the rest of the app.

struct FinanceSeedDTO: Codable, Sendable {
    let categories: [CategoryDTO]
    let accounts: [AccountDTO]
    let transactions: [TransactionDTO]
    let budgets: [BudgetDTO]
}

struct CategoryDTO: Codable, Sendable {
    let id: UUID
    let name: String
    let type: String
    let iconName: String
    let colorHex: String
}

struct AccountDTO: Codable, Sendable {
    let id: UUID
    let name: String
    let type: String
    let balance: Decimal
    let currencyCode: String
}

struct TransactionDTO: Codable, Sendable {
    let id: UUID
    let title: String
    let amount: Decimal
    let currencyCode: String
    let type: String
    let categoryId: UUID
    let accountId: UUID
    let date: Date
    let note: String?
    let createdAt: Date
    let updatedAt: Date
}

struct BudgetDTO: Codable, Sendable {
    let id: UUID
    let categoryId: UUID
    let month: String
    let limit: Decimal
    let currencyCode: String
}
