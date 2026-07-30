//
//  PersistenceController.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation
import SwiftData

/// Builds the app's `ModelContainer`.
///
/// The schema lists every `@Model` entity. An in-memory option backs unit
/// tests so each test runs against a clean, isolated store.
enum PersistenceController {
    static let schema = Schema([
        CategoryEntity.self,
        AccountEntity.self,
        TransactionEntity.self,
        BudgetEntity.self,
        RecurringTransactionEntity.self
    ])

    static func makeContainer(inMemory: Bool = false) -> ModelContainer {
        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: inMemory
        )
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }
}
