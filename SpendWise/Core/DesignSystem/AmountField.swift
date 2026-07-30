//
//  AmountField.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI

/// A large, prominent amount entry field with a leading currency symbol and a
/// decimal keypad. The value is bound as a `String` so the view model owns
/// parsing and validation.
struct AmountField: View {
    @Binding var amount: String
    var currencyCode: String = "USD"
    var tint: Color = Theme.Colors.accent
    var error: String?

    private var currencySymbol: String {
        // Derive the symbol from a formatted zero, stripping digits/separators.
        let formatted = Decimal.zero.formatted(
            .currency(code: currencyCode).precision(.fractionLength(0))
        )
        let symbol = formatted.filter { !$0.isNumber && $0 != "." && $0 != "," && !$0.isWhitespace }
        return symbol.isEmpty ? currencyCode : symbol
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                Text(currencySymbol)
                    .font(.system(.title, design: .rounded).weight(.semibold))
                    .foregroundStyle(Theme.Colors.secondaryText)
                TextField("0", text: $amount)
                    .keyboardType(.decimalPad)
                    .font(.system(size: 44, weight: .bold, design: .rounded))
                    .foregroundStyle(tint)
                    .multilineTextAlignment(.center)
                    .fixedSize()
            }
            .frame(maxWidth: .infinity)

            if let error {
                Text(error)
                    .font(Theme.Typography.caption)
                    .foregroundStyle(Theme.Colors.expense)
            }
        }
        .padding(.vertical, Theme.Spacing.sm)
    }
}

#Preview {
    AmountField(amount: .constant("42.50"), currencyCode: "USD")
        .padding()
}
