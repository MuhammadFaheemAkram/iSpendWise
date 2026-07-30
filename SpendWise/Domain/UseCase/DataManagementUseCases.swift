//
//  DataManagementUseCases.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

/// Deletes every locally-stored record. Backs the Settings "Clear local data"
/// destructive action.
@MainActor
struct ClearAllDataUseCase {
    let categoryRepository: any CategoryRepository
    let accountRepository: any AccountRepository
    let transactionRepository: any TransactionRepository
    let budgetRepository: any BudgetRepository
    let recurringRepository: any RecurringTransactionRepository

    func callAsFunction() throws {
        for transaction in try transactionRepository.fetchAll() {
            try transactionRepository.delete(id: transaction.id)
        }
        for budget in try budgetRepository.fetchAll() {
            try budgetRepository.delete(id: budget.id)
        }
        for recurring in try recurringRepository.fetchAll() {
            try recurringRepository.delete(id: recurring.id)
        }
        for account in try accountRepository.fetchAll() {
            try accountRepository.delete(id: account.id)
        }
        for category in try categoryRepository.fetchAll() {
            try categoryRepository.delete(id: category.id)
        }
    }
}

/// Wipes the store and re-seeds it from the fake finance service. Backs the
/// Settings "Reset demo data" action.
@MainActor
struct ResetDemoDataUseCase {
    let clearAll: ClearAllDataUseCase
    let financeService: any FinanceService
    let categoryRepository: any CategoryRepository
    let accountRepository: any AccountRepository
    let transactionRepository: any TransactionRepository
    let budgetRepository: any BudgetRepository

    func callAsFunction() async throws {
        try clearAll()
        let seed = try await financeService.seedData()
        for dto in seed.categories { try categoryRepository.add(CategoryMapper.domain(from: dto)) }
        for dto in seed.accounts { try accountRepository.add(AccountMapper.domain(from: dto)) }
        for dto in seed.transactions { try transactionRepository.add(TransactionMapper.domain(from: dto)) }
        for dto in seed.budgets { try budgetRepository.add(BudgetMapper.domain(from: dto)) }
    }
}
