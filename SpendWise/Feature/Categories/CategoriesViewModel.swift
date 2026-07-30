//
//  CategoriesViewModel.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation
import Observation

/// Manages the category list and its CRUD, surfacing the "can't delete a
/// category in use" rule as an error message.
@MainActor
@Observable
final class CategoriesViewModel {
    private(set) var categories: [Category] = []
    var errorMessage: String?

    private let observeCategories: ObserveCategoriesUseCase
    private let addCategory: AddCategoryUseCase
    private let updateCategory: UpdateCategoryUseCase
    private let deleteCategory: DeleteCategoryUseCase

    init(environment: AppEnvironment) {
        self.observeCategories = ObserveCategoriesUseCase(repository: environment.categoryRepository)
        self.addCategory = AddCategoryUseCase(repository: environment.categoryRepository)
        self.updateCategory = UpdateCategoryUseCase(repository: environment.categoryRepository)
        self.deleteCategory = DeleteCategoryUseCase(
            categoryRepository: environment.categoryRepository,
            transactionRepository: environment.transactionRepository,
            budgetRepository: environment.budgetRepository
        )
    }

    var expenseCategories: [Category] { categories.filter { $0.type == .expense } }
    var incomeCategories: [Category] { categories.filter { $0.type == .income } }

    func observe() async {
        for await categories in observeCategories() {
            self.categories = categories
        }
    }

    func save(_ category: Category, isNew: Bool) {
        do {
            if isNew {
                try addCategory(category)
            } else {
                try updateCategory(category)
            }
        } catch {
            present(error)
        }
    }

    func delete(id: UUID) {
        do {
            try deleteCategory(id: id)
        } catch {
            present(error)
        }
    }

    private func present(_ error: Error) {
        errorMessage = (error as? AppError)?.userMessage ?? AppError.unknown.userMessage
    }
}
