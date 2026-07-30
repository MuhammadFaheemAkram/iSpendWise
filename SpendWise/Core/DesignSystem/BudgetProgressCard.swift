//
//  BudgetProgressCard.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI

/// A card showing one budget's progress: category, spent-of-limit, a progress
/// bar, and an over-budget warning when spending exceeds the limit.
struct BudgetProgressCard: View {
    let progress: BudgetProgress

    private var tint: Color {
        if progress.isOverBudget { return Theme.Colors.expense }
        return Color(hex: progress.category?.colorHex ?? "#8E8E93")
    }

    private var barFraction: CGFloat {
        min(1, max(0, CGFloat(progress.fraction)))
    }

    var body: some View {
        CardContainer {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                HStack {
                    Image(systemName: progress.category?.iconName ?? "questionmark.circle")
                        .foregroundStyle(tint)
                    Text(progress.categoryName)
                        .font(Theme.Typography.headline)
                    Spacer()
                    if progress.isOverBudget {
                        Label("Over", systemImage: "exclamationmark.triangle.fill")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Theme.Colors.expense)
                    }
                }

                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Theme.Colors.separator.opacity(0.4))
                        Capsule()
                            .fill(tint)
                            .frame(width: max(6, geometry.size.width * barFraction))
                    }
                }
                .frame(height: 8)

                HStack {
                    Text("\(progress.spent.formatted) of \(progress.limit.formatted)")
                        .font(Theme.Typography.caption)
                        .foregroundStyle(Theme.Colors.secondaryText)
                    Spacer()
                    Text(progress.isOverBudget
                         ? "\(progress.remaining.formatted) over"
                         : "\(progress.remaining.formatted) left")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(progress.isOverBudget ? Theme.Colors.expense : Theme.Colors.secondaryText)
                }
            }
        }
    }
}

#Preview {
    let category = Category(name: "Food", type: .expense, iconName: "fork.knife", colorHex: "#FF9500")
    return VStack(spacing: Theme.Spacing.md) {
        BudgetProgressCard(progress: BudgetProgress(
            budget: Budget(categoryId: category.id, month: "2026-07", limit: Money(amount: 300)),
            category: category,
            spent: Money(amount: 130)
        ))
        BudgetProgressCard(progress: BudgetProgress(
            budget: Budget(categoryId: category.id, month: "2026-07", limit: Money(amount: 100)),
            category: category,
            spent: Money(amount: 140)
        ))
    }
    .padding()
    .background(Theme.Colors.background)
}
