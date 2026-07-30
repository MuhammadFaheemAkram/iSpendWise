//
//  FakeFinanceServiceTests.swift
//  SpendWiseTests
//
//  Created by BitFuse on 30/07/2026.
//

import Testing
import Foundation
@testable import SpendWise

@Suite("Fake finance service")
struct FakeFinanceServiceTests {
    @Test("decodes the bundled seed with the expected counts")
    func decodesSeed() async throws {
        let service = FakeFinanceService(latency: .zero)
        let seed = try await service.seedData()
        #expect(seed.categories.count == 8)
        #expect(seed.accounts.count == 3)
        #expect(seed.transactions.count == 14)
        #expect(seed.budgets.count == 6)
    }

    @Test("seed transactions reference known category and account ids")
    func seedIntegrity() async throws {
        let service = FakeFinanceService(latency: .zero)
        let seed = try await service.seedData()
        let categoryIds = Set(seed.categories.map(\.id))
        let accountIds = Set(seed.accounts.map(\.id))
        for transaction in seed.transactions {
            #expect(categoryIds.contains(transaction.categoryId))
            #expect(accountIds.contains(transaction.accountId))
        }
    }

    @Test("error toggle surfaces a network error")
    func errorToggle() async {
        let service = FakeFinanceService(shouldThrowError: true, latency: .zero)
        await #expect(throws: AppError.network) {
            _ = try await service.seedData()
        }
    }
}
