//
//  SeedDataUseCase.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

/// Populates the store with demo data on first launch.
///
/// This is the one place the fake network layer touches persistence: it pulls
/// a `FinanceSeedDTO` from the `FinanceService`, maps it to domain models, and
/// writes them through the repositories. After this, the SwiftData store is the
/// single source of truth and the network layer is never consulted again.
@MainActor
final class SeedDataUseCase {
    private let financeService: any FinanceService
    private let categoryRepository: any CategoryRepository
    private let accountRepository: any AccountRepository
    private let transactionRepository: any TransactionRepository
    private let budgetRepository: any BudgetRepository

    init(
        financeService: any FinanceService,
        categoryRepository: any CategoryRepository,
        accountRepository: any AccountRepository,
        transactionRepository: any TransactionRepository,
        budgetRepository: any BudgetRepository
    ) {
        self.financeService = financeService
        self.categoryRepository = categoryRepository
        self.accountRepository = accountRepository
        self.transactionRepository = transactionRepository
        self.budgetRepository = budgetRepository
    }

    /// Seeds only if the store is currently empty (fresh install).
    func seedIfNeeded() async throws {
        guard try categoryRepository.fetchAll().isEmpty else { return }
        let seed = try await financeService.seedData()
        try apply(seed)
    }

    /// Writes a decoded seed into the store via the repositories.
    private func apply(_ seed: FinanceSeedDTO) throws {
        for dto in seed.categories {
            try categoryRepository.add(CategoryMapper.domain(from: dto))
        }
        for dto in seed.accounts {
            try accountRepository.add(AccountMapper.domain(from: dto))
        }
        for dto in seed.transactions {
            try transactionRepository.add(TransactionMapper.domain(from: dto))
        }
        for dto in seed.budgets {
            try budgetRepository.add(BudgetMapper.domain(from: dto))
        }
    }
}
