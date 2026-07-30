//
//  RootView.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI

/// The app's root `TabView`.
///
/// Each tab hosts its own `NavigationStack` bound to the `Router`, and every
/// stack registers the shared `navigationDestination(for: Route.self)` so any
/// feature can push type-safe routes. Tab roots are the five primary
/// destinations; detail screens are reached only via `Route` pushes.
struct RootView: View {
    @Environment(Router.self) private var router

    var body: some View {
        @Bindable var router = router

        TabView(selection: $router.selectedTab) {
            ForEach(Tab.allCases) { tab in
                NavigationStack(path: router.path(for: tab)) {
                    rootScreen(for: tab)
                        .navigationDestination(for: Route.self) { route in
                            destination(for: route)
                        }
                }
                .tabItem {
                    Label(tab.title, systemImage: tab.systemImage)
                }
                .tag(tab)
            }
        }
    }

    /// The root screen shown for each tab.
    @ViewBuilder
    private func rootScreen(for tab: Tab) -> some View {
        switch tab {
        case .dashboard: DashboardView()
        case .transactions: TransactionsView()
        case .budgets: BudgetsView()
        case .reports: ReportsView()
        case .settings: SettingsView()
        }
    }

    /// Resolves a pushed `Route` to its screen. Destinations are placeholders
    /// in Phase 1 and are filled in as later phases implement each feature.
    @ViewBuilder
    private func destination(for route: Route) -> some View {
        switch route {
        case .transactionDetail:
            PlaceholderView(title: "Transaction Detail", systemImage: "doc.text")
        case .addTransaction:
            PlaceholderView(title: "Add Transaction", systemImage: "plus.circle")
        case .editTransaction:
            PlaceholderView(title: "Edit Transaction", systemImage: "pencil")
        case .budgetDetail:
            PlaceholderView(title: "Budget Detail", systemImage: "chart.pie")
        case .categories:
            PlaceholderView(title: "Categories", systemImage: "tag")
        case .accounts:
            PlaceholderView(title: "Accounts", systemImage: "creditcard")
        case .recurring:
            PlaceholderView(title: "Recurring", systemImage: "arrow.triangle.2.circlepath")
        }
    }
}

#Preview {
    RootView()
        .environment(AppEnvironment.preview())
        .environment(Router())
}
