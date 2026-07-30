//
//  TransactionsState.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

/// A dated group of transactions shown as a list section.
struct TransactionSection: Identifiable, Equatable {
    let id: String
    let title: String
    let transactions: [Transaction]
}

/// Observable state for the transactions list.
struct TransactionsState: Equatable {
    var isLoading: Bool = true
    var searchText: String = ""
    var query: TransactionQuery = TransactionQuery()
    var sections: [TransactionSection] = []
    var categories: [Category] = []
    var accounts: [Account] = []
    var categoriesById: [UUID: Category] = [:]
    var accountsById: [UUID: Account] = [:]
    var totalCount: Int = 0
    var errorMessage: String?

    /// The store has transactions but the current search/filter hides them all.
    var isFilteredEmpty: Bool {
        !isLoading && sections.isEmpty && totalCount > 0
    }

    /// The store is genuinely empty.
    var isStoreEmpty: Bool {
        !isLoading && totalCount == 0
    }
}
