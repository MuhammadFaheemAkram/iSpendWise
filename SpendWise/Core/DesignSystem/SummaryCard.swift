//
//  SummaryCard.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI

/// A compact metric card — an icon, a caption label, and a value — used in the
/// dashboard's income / expense / remaining-budget row.
struct SummaryCard: View {
    let title: String
    let value: String
    let systemImage: String
    var tint: Color = Theme.Colors.accent

    var body: some View {
        CardContainer(padding: Theme.Spacing.md) {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Image(systemName: systemImage)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(tint)
                Text(title)
                    .font(Theme.Typography.caption)
                    .foregroundStyle(Theme.Colors.secondaryText)
                Text(value)
                    .font(.system(.headline, design: .rounded).weight(.bold))
                    .foregroundStyle(Theme.Colors.primaryText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
        }
    }
}

#Preview {
    HStack {
        SummaryCard(title: "Income", value: "$3,750", systemImage: "arrow.down.circle.fill", tint: Theme.Colors.income)
        SummaryCard(title: "Expense", value: "$691", systemImage: "arrow.up.circle.fill", tint: Theme.Colors.expense)
    }
    .padding()
    .background(Theme.Colors.background)
}
