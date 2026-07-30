//
//  BudgetsView.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI

/// Tab root for monthly budgets.
///
/// Phase 1 shows a placeholder; Phase 5 adds per-category budgets with
/// progress indicators and over-budget warnings derived from transactions.
struct BudgetsView: View {
    var body: some View {
        PlaceholderView(
            title: "Budgets",
            systemImage: "chart.pie",
            subtitle: "Track spending against monthly budgets by category here."
        )
        .navigationTitle("Budgets")
    }
}

#Preview {
    NavigationStack { BudgetsView() }
}
