//
//  SpendingByCategoryCard.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI

/// A compact spending-by-category breakdown: one colored progress bar per
/// category with its share of the month's expenses. (Rich Swift Charts
/// visuals arrive on the Reports screen in Phase 6.)
struct SpendingByCategoryCard: View {
    let items: [CategorySpending]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Spending by Category")
                .font(Theme.Typography.title)

            CardContainer {
                VStack(spacing: Theme.Spacing.md) {
                    ForEach(items) { item in
                        row(for: item)
                    }
                }
            }
        }
    }

    private func row(for item: CategorySpending) -> some View {
        let tint = Color(hex: item.colorHex)
        return VStack(spacing: Theme.Spacing.xs) {
            HStack {
                Image(systemName: item.iconName)
                    .foregroundStyle(tint)
                    .frame(width: 22)
                Text(item.categoryName)
                    .font(Theme.Typography.body)
                Spacer()
                Text(item.amount.formatted)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.Colors.primaryText)
                Text("\(Int((item.fraction * 100).rounded()))%")
                    .font(Theme.Typography.caption)
                    .foregroundStyle(Theme.Colors.secondaryText)
                    .frame(width: 40, alignment: .trailing)
            }

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Theme.Colors.separator.opacity(0.4))
                    Capsule()
                        .fill(tint)
                        .frame(width: max(4, geometry.size.width * item.fraction))
                }
            }
            .frame(height: 6)
        }
    }
}

#Preview {
    SpendingByCategoryCard(items: [
        CategorySpending(categoryId: UUID(), categoryName: "Food", iconName: "fork.knife", colorHex: "#FF9500", amount: Money(amount: 130), fraction: 0.45),
        CategorySpending(categoryId: UUID(), categoryName: "Bills", iconName: "bolt.fill", colorHex: "#FFCC00", amount: Money(amount: 140), fraction: 0.30),
        CategorySpending(categoryId: UUID(), categoryName: "Transport", iconName: "car.fill", colorHex: "#5AC8FA", amount: Money(amount: 90), fraction: 0.25)
    ])
    .padding()
    .background(Theme.Colors.background)
}
