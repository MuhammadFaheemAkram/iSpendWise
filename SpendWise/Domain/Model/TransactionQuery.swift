//
//  TransactionQuery.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

/// How a list of transactions should be ordered.
enum TransactionSortOrder: String, CaseIterable, Identifiable, Sendable {
    case newest
    case oldest
    case highestAmount
    case lowestAmount

    var id: String { rawValue }

    var title: String {
        switch self {
        case .newest: return "Newest"
        case .oldest: return "Oldest"
        case .highestAmount: return "Highest Amount"
        case .lowestAmount: return "Lowest Amount"
        }
    }

    /// Amount-based orders are a flat list; date-based orders group by day.
    var groupsByDate: Bool {
        self == .newest || self == .oldest
    }
}

/// A type filter that includes an "all" option for the UI.
enum TransactionTypeFilter: String, CaseIterable, Identifiable, Sendable {
    case all
    case income
    case expense

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: return "All"
        case .income: return "Income"
        case .expense: return "Expense"
        }
    }

    var transactionType: TransactionType? {
        switch self {
        case .all: return nil
        case .income: return .income
        case .expense: return .expense
        }
    }
}

/// The full set of search / filter / sort criteria applied to the
/// transactions list. A plain value type so it is trivial to test and diff.
struct TransactionQuery: Equatable, Sendable {
    var searchText: String = ""
    var type: TransactionTypeFilter = .all
    var categoryId: UUID? = nil
    var accountId: UUID? = nil
    var startDate: Date? = nil
    var endDate: Date? = nil
    var sortOrder: TransactionSortOrder = .newest

    /// Whether any non-default filter (excluding search text) is active — used
    /// to badge the filter button.
    var hasActiveFilters: Bool {
        type != .all
            || categoryId != nil
            || accountId != nil
            || startDate != nil
            || endDate != nil
            || sortOrder != .newest
    }
}
