//
//  TransactionRow.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI

/// A single transaction row: a colored category glyph, title and subtitle,
/// and a signed, color-coded amount. Resolving the category/account is the
/// caller's job so this stays a pure presentation component.
struct TransactionRow: View {
    let transaction: Transaction
    var category: Category?
    var account: Account?

    private var tint: Color {
        Color(hex: category?.colorHex ?? "#8E8E93")
    }

    private var icon: String {
        category?.iconName ?? "questionmark.circle"
    }

    private var subtitle: String {
        [category?.name, account?.name]
            .compactMap { $0 }
            .joined(separator: " • ")
    }

    private var amountText: String {
        let sign = transaction.type == .income ? "+" : "-"
        return sign + transaction.amount.formatted
    }

    private var amountColor: Color {
        transaction.type == .income ? Theme.Colors.income : Theme.Colors.primaryText
    }

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            ZStack {
                Circle().fill(tint.opacity(0.15))
                Image(systemName: icon)
                    .foregroundStyle(tint)
                    .font(.system(size: 18, weight: .semibold))
            }
            .frame(width: 40, height: 40)

            VStack(alignment: .leading, spacing: 2) {
                Text(transaction.title)
                    .font(Theme.Typography.headline)
                    .foregroundStyle(Theme.Colors.primaryText)
                    .lineLimit(1)
                if !subtitle.isEmpty {
                    Text(subtitle)
                        .font(Theme.Typography.caption)
                        .foregroundStyle(Theme.Colors.secondaryText)
                        .lineLimit(1)
                }
            }

            Spacer(minLength: Theme.Spacing.sm)

            VStack(alignment: .trailing, spacing: 2) {
                Text(amountText)
                    .font(.system(.subheadline, design: .rounded).weight(.semibold))
                    .foregroundStyle(amountColor)
                Text(transaction.date.shortDayLabel)
                    .font(Theme.Typography.caption)
                    .foregroundStyle(Theme.Colors.secondaryText)
            }
        }
        .padding(.vertical, Theme.Spacing.xs)
    }
}

#Preview {
    List {
        TransactionRow(
            transaction: Transaction(
                title: "Groceries",
                amount: Money(amount: 85.50),
                type: .expense,
                categoryId: UUID(),
                accountId: UUID(),
                date: Date()
            ),
            category: Category(name: "Food", type: .expense, iconName: "fork.knife", colorHex: "#FF9500"),
            account: Account(name: "Bank", type: .bank, balance: .zero())
        )
    }
}
