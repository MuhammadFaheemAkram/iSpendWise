//
//  AddEditTransactionViewModel.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation
import Observation

/// Drives the add/edit transaction form: loads pickers, validates input, and
/// persists via the add or update use case. The same view model powers both
/// modes — passing an id switches it to edit.
@MainActor
@Observable
final class AddEditTransactionViewModel {
    private(set) var state = AddTransactionState()

    private let addTransaction: AddTransactionUseCase
    private let updateTransaction: UpdateTransactionUseCase
    private let getDetail: GetTransactionDetailUseCase
    private let categoryRepository: any CategoryRepository
    private let accountRepository: any AccountRepository
    private let settingsStore: SettingsStore

    private let editingId: UUID?
    private var original: Transaction?

    init(environment: AppEnvironment, editing transactionId: UUID? = nil) {
        self.addTransaction = AddTransactionUseCase(repository: environment.transactionRepository)
        self.updateTransaction = UpdateTransactionUseCase(repository: environment.transactionRepository)
        self.getDetail = GetTransactionDetailUseCase(repository: environment.transactionRepository)
        self.categoryRepository = environment.categoryRepository
        self.accountRepository = environment.accountRepository
        self.settingsStore = environment.settingsStore
        self.editingId = transactionId
    }

    var currencyCode: String { settingsStore.currencyCode }

    /// Loads picker data and, in edit mode, the existing transaction's values.
    func load() {
        state.categories = (try? categoryRepository.fetchAll()) ?? []
        state.accounts = (try? accountRepository.fetchAll()) ?? []

        if let editingId, let transaction = try? getDetail(id: editingId) {
            original = transaction
            state.isEditing = true
            state.title = transaction.title
            state.amount = Self.amountString(from: transaction.amount.amount)
            state.type = transaction.type
            state.categoryId = transaction.categoryId
            state.accountId = transaction.accountId
            state.date = transaction.date
            state.note = transaction.note ?? ""
        } else {
            // Sensible defaults for a new transaction.
            state.accountId = state.accounts.first?.id
            state.categoryId = state.selectableCategories.first?.id
        }
    }

    // MARK: - Intents

    func setTitle(_ value: String) {
        state.title = value
        if state.titleError != nil { state.titleError = nil }
    }

    func setAmount(_ value: String) {
        state.amount = value
        if state.amountError != nil { state.amountError = nil }
    }

    func setType(_ value: TransactionType) {
        state.type = value
        // If the current category no longer matches the type, pick a valid one.
        if let id = state.categoryId,
           !state.selectableCategories.contains(where: { $0.id == id }) {
            state.categoryId = state.selectableCategories.first?.id
        } else if state.categoryId == nil {
            state.categoryId = state.selectableCategories.first?.id
        }
    }

    func setCategory(_ id: UUID?) {
        state.categoryId = id
        if state.categoryError != nil { state.categoryError = nil }
    }

    func setAccount(_ id: UUID?) {
        state.accountId = id
        if state.accountError != nil { state.accountError = nil }
    }

    func setDate(_ value: Date) { state.date = value }
    func setNote(_ value: String) { state.note = value }

    // MARK: - Validation & save

    /// Validates the form, populating per-field errors. Returns the parsed
    /// amount when valid.
    @discardableResult
    func validate() -> Decimal? {
        var amountValue: Decimal?

        let trimmedTitle = state.title.trimmingCharacters(in: .whitespacesAndNewlines)
        state.titleError = trimmedTitle.isEmpty ? "Title is required" : nil

        if let parsed = Self.parseAmount(state.amount), parsed > 0 {
            amountValue = parsed
            state.amountError = nil
        } else {
            state.amountError = "Enter an amount greater than zero"
        }

        state.categoryError = state.categoryId == nil ? "Choose a category" : nil
        state.accountError = state.accountId == nil ? "Choose an account" : nil

        let isValid = state.titleError == nil
            && state.amountError == nil
            && state.categoryError == nil
            && state.accountError == nil
        return isValid ? amountValue : nil
    }

    /// Persists the transaction. Returns `true` on success.
    @discardableResult
    func save() -> Bool {
        guard let amountValue = validate(),
              let categoryId = state.categoryId,
              let accountId = state.accountId
        else { return false }

        state.isSaving = true
        defer { state.isSaving = false }

        let money = Money(amount: amountValue, currencyCode: currencyCode)
        let title = state.title.trimmingCharacters(in: .whitespacesAndNewlines)
        let note = state.note.trimmingCharacters(in: .whitespacesAndNewlines)
        let now = Date()

        do {
            if let original {
                let updated = Transaction(
                    id: original.id,
                    title: title,
                    amount: money,
                    type: state.type,
                    categoryId: categoryId,
                    accountId: accountId,
                    date: state.date,
                    note: note.isEmpty ? nil : note,
                    createdAt: original.createdAt,
                    updatedAt: now
                )
                try updateTransaction(updated)
            } else {
                let new = Transaction(
                    title: title,
                    amount: money,
                    type: state.type,
                    categoryId: categoryId,
                    accountId: accountId,
                    date: state.date,
                    note: note.isEmpty ? nil : note,
                    createdAt: now,
                    updatedAt: now
                )
                try addTransaction(new)
            }
            state.didSave = true
            return true
        } catch {
            return false
        }
    }

    // MARK: - Amount parsing

    static func parseAmount(_ text: String) -> Decimal? {
        let normalized = text
            .trimmingCharacters(in: .whitespaces)
            .replacingOccurrences(of: ",", with: ".")
        guard !normalized.isEmpty else { return nil }
        return Decimal(string: normalized)
    }

    static func amountString(from decimal: Decimal) -> String {
        NSDecimalNumber(decimal: decimal).stringValue
    }
}
