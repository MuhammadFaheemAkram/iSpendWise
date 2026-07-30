//
//  AddTransactionState.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

/// Editable form state for adding or editing a transaction.
///
/// Amount is held as a `String` (raw user input) and parsed on save, so the
/// view model owns validation and the view stays a pure reflection of state.
struct AddTransactionState: Equatable {
    var title: String = ""
    var amount: String = ""
    var type: TransactionType = .expense
    var categoryId: UUID?
    var accountId: UUID?
    var date: Date = Date()
    var note: String = ""

    var titleError: String?
    var amountError: String?
    var categoryError: String?
    var accountError: String?

    var isSaving: Bool = false
    var didSave: Bool = false
    var isEditing: Bool = false

    var categories: [Category] = []
    var accounts: [Account] = []

    /// Categories valid for the currently selected type (income vs expense).
    var selectableCategories: [Category] {
        categories.filter { $0.type == type }
    }

    var navigationTitle: String {
        isEditing ? "Edit Transaction" : "New Transaction"
    }
}
