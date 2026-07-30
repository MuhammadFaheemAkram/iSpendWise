//
//  Router.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI
import Observation

/// Owns navigation state for the whole app.
///
/// Each tab keeps its own navigation path so switching tabs preserves each
/// stack independently (standard iOS behavior). Views push and pop through
/// this observable object rather than manipulating raw `NavigationPath`s,
/// which keeps navigation logic testable and out of the views.
@Observable
@MainActor
final class Router {
    var selectedTab: Tab = .dashboard

    var dashboardPath: [Route] = []
    var transactionsPath: [Route] = []
    var budgetsPath: [Route] = []
    var reportsPath: [Route] = []
    var settingsPath: [Route] = []

    /// The currently presented modal sheet, if any (add/edit transaction).
    var presentedSheet: SheetRoute?

    /// Binding to the path for a given tab, used by each tab's `NavigationStack`.
    func path(for tab: Tab) -> Binding<[Route]> {
        switch tab {
        case .dashboard:
            return Binding(get: { self.dashboardPath }, set: { self.dashboardPath = $0 })
        case .transactions:
            return Binding(get: { self.transactionsPath }, set: { self.transactionsPath = $0 })
        case .budgets:
            return Binding(get: { self.budgetsPath }, set: { self.budgetsPath = $0 })
        case .reports:
            return Binding(get: { self.reportsPath }, set: { self.reportsPath = $0 })
        case .settings:
            return Binding(get: { self.settingsPath }, set: { self.settingsPath = $0 })
        }
    }

    /// Pushes a route onto the currently selected tab's stack.
    func push(_ route: Route) {
        switch selectedTab {
        case .dashboard: dashboardPath.append(route)
        case .transactions: transactionsPath.append(route)
        case .budgets: budgetsPath.append(route)
        case .reports: reportsPath.append(route)
        case .settings: settingsPath.append(route)
        }
    }

    /// Presents a modal sheet (add or edit transaction).
    func present(_ sheet: SheetRoute) {
        presentedSheet = sheet
    }

    /// Dismisses the current modal sheet.
    func dismissSheet() {
        presentedSheet = nil
    }

    /// Pops back to the root of the currently selected tab.
    func popToRoot() {
        switch selectedTab {
        case .dashboard: dashboardPath.removeAll()
        case .transactions: transactionsPath.removeAll()
        case .budgets: budgetsPath.removeAll()
        case .reports: reportsPath.removeAll()
        case .settings: settingsPath.removeAll()
        }
    }
}
