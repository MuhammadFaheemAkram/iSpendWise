//
//  DashboardView.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI

/// Tab root for the financial dashboard.
///
/// Phase 1 shows a placeholder; Phase 3 fills this in with the derived
/// monthly summary, spending-by-category, and recent transactions.
struct DashboardView: View {
    var body: some View {
        PlaceholderView(
            title: "Dashboard",
            systemImage: "square.grid.2x2",
            subtitle: "Your monthly balance, income, and spending overview will appear here."
        )
        .navigationTitle("Dashboard")
    }
}

#Preview {
    NavigationStack { DashboardView() }
}
