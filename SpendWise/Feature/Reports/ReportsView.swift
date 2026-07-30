//
//  ReportsView.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI

/// Tab root for reports and charts.
///
/// Phase 1 shows a placeholder; Phase 6 adds Swift Charts visuals for
/// income vs. expense, spending by category, and spending trends.
struct ReportsView: View {
    var body: some View {
        PlaceholderView(
            title: "Reports",
            systemImage: "chart.bar.xaxis",
            subtitle: "Visual reports powered by Swift Charts will live here."
        )
        .navigationTitle("Reports")
    }
}

#Preview {
    NavigationStack { ReportsView() }
}
