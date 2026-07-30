//
//  TransactionType.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

/// Whether a transaction adds to (income) or subtracts from (expense) balance.
enum TransactionType: String, CaseIterable, Identifiable, Sendable {
    case income
    case expense

    var id: String { rawValue }

    var title: String {
        switch self {
        case .income: return "Income"
        case .expense: return "Expense"
        }
    }

    /// Sign applied when summing amounts into a running balance.
    var signMultiplier: Decimal {
        switch self {
        case .income: return 1
        case .expense: return -1
        }
    }
}
