//
//  SeedDataUseCaseTests.swift
//  SpendWiseTests
//
//  Created by BitFuse on 30/07/2026.
//

import Testing
import Foundation
@testable import SpendWise

@MainActor
@Suite("Seed data use case")
struct SeedDataUseCaseTests {
    private func makeUseCase(_ store: TestStore) -> SeedDataUseCase {
        SeedDataUseCase(
            financeService: FakeFinanceService(latency: .zero),
            categoryRepository: store.categories,
            accountRepository: store.accounts,
            transactionRepository: store.transactions,
            budgetRepository: store.budgets
        )
    }

    @Test("seeding populates every store from the bundled seed")
    func seedsAllStores() async throws {
        let store = TestStore()
        try await makeUseCase(store).seedIfNeeded()

        #expect(try store.categories.fetchAll().count == 8)
        #expect(try store.accounts.fetchAll().count == 3)
        #expect(try store.transactions.fetchAll().count == 14)
        #expect(try store.budgets.fetchAll().count == 6)
    }

    @Test("seeding is a no-op when data already exists")
    func seedIsIdempotent() async throws {
        let store = TestStore()
        let useCase = makeUseCase(store)

        try await useCase.seedIfNeeded()
        try await useCase.seedIfNeeded()

        // Counts stay the same — no duplicates were inserted.
        #expect(try store.categories.fetchAll().count == 8)
        #expect(try store.transactions.fetchAll().count == 14)
    }
}
