//
//  Route.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

/// The app's five primary destinations, surfaced as tabs.
enum Tab: String, CaseIterable, Identifiable, Hashable {
    case dashboard
    case transactions
    case budgets
    case reports
    case settings

    var id: String { rawValue }

    var title: String {
        switch self {
        case .dashboard: return "Dashboard"
        case .transactions: return "Transactions"
        case .budgets: return "Budgets"
        case .reports: return "Reports"
        case .settings: return "Settings"
        }
    }

    var systemImage: String {
        switch self {
        case .dashboard: return "square.grid.2x2"
        case .transactions: return "list.bullet.rectangle"
        case .budgets: return "chart.pie"
        case .reports: return "chart.bar.xaxis"
        case .settings: return "gearshape"
        }
    }
}

/// Type-safe navigation destinations pushed onto a `NavigationStack`.
///
/// Using an enum (rather than stringly-typed routes) means the compiler
/// verifies every destination and its associated data. Detail screens are
/// always `Route` values — never tab roots — per the architecture rules.
/// Some cases are implemented in later phases; they exist now so the
/// navigation plumbing is in place from the foundation.
enum Route: Hashable {
    case transactionDetail(UUID)
    case budgetDetail(UUID)
    case categories
    case accounts
    case recurring
}

/// Modally presented destinations. Add and Edit are sheets (per the app's
/// navigation design) rather than pushes, so they live here instead of in
/// `Route`.
enum SheetRoute: Identifiable, Hashable {
    case addTransaction
    case editTransaction(UUID)

    var id: String {
        switch self {
        case .addTransaction: return "add-transaction"
        case .editTransaction(let id): return "edit-transaction-\(id.uuidString)"
        }
    }
}
