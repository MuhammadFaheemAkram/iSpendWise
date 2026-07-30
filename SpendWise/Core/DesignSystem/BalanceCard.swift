//
//  BalanceCard.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI

/// The dashboard's hero card: the month's net balance shown prominently on an
/// accent gradient, with income and expense totals beneath.
struct BalanceCard: View {
    let balance: Money
    let income: Money
    let expense: Money

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text("Balance")
                    .font(Theme.Typography.caption)
                    .foregroundStyle(.white.opacity(0.85))
                Text(balance.formatted)
                    .font(.system(.largeTitle, design: .rounded).weight(.bold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }

            HStack(spacing: Theme.Spacing.lg) {
                miniStat(title: "Income", value: income.formatted, systemImage: "arrow.down")
                miniStat(title: "Expense", value: expense.formatted, systemImage: "arrow.up")
            }
        }
        .padding(Theme.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [Theme.Colors.accent, Theme.Colors.accent.opacity(0.75)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.lg, style: .continuous))
    }

    private func miniStat(title: String, value: String, systemImage: String) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: systemImage)
                .font(.caption.weight(.bold))
                .foregroundStyle(.white)
                .padding(6)
                .background(.white.opacity(0.2), in: Circle())
            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.85))
                Text(value)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
        }
    }
}

#Preview {
    BalanceCard(
        balance: Money(amount: 3059),
        income: Money(amount: 3750),
        expense: Money(amount: 691)
    )
    .padding()
    .background(Theme.Colors.background)
}
