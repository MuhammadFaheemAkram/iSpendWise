//
//  CategoryUseCases.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

struct ObserveCategoriesUseCase {
    let repository: any CategoryRepository
    func callAsFunction() -> AsyncStream<[Category]> { repository.observeAll() }
}

struct AddCategoryUseCase {
    let repository: any CategoryRepository
    func callAsFunction(_ category: Category) throws { try repository.add(category) }
}

struct UpdateCategoryUseCase {
    let repository: any CategoryRepository
    func callAsFunction(_ category: Category) throws { try repository.update(category) }
}

/// Deletes a category only when nothing references it — a transaction or a
/// budget in use blocks the delete with a clear validation error, protecting
/// referential integrity in a store that models relationships by id.
struct DeleteCategoryUseCase {
    let categoryRepository: any CategoryRepository
    let transactionRepository: any TransactionRepository
    let budgetRepository: any BudgetRepository

    func callAsFunction(id: UUID) throws {
        let transactions = try transactionRepository.fetchAll()
        if transactions.contains(where: { $0.categoryId == id }) {
            throw AppError.validation("This category is used by transactions and can't be deleted.")
        }
        let budgets = try budgetRepository.fetchAll()
        if budgets.contains(where: { $0.categoryId == id }) {
            throw AppError.validation("This category has a budget and can't be deleted.")
        }
        try categoryRepository.delete(id: id)
    }
}
