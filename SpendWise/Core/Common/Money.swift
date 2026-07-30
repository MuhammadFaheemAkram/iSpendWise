//
//  Money.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

/// A currency-aware monetary value.
///
/// `Decimal` is used (never `Double`) so that money arithmetic stays exact and
/// free of binary floating-point rounding errors. `Money` is a `Sendable`
/// value type and lives in `Core/Common` because every layer — domain, data,
/// and UI — needs to reason about amounts.
struct Money: Sendable, Equatable, Hashable {
    var amount: Decimal
    var currencyCode: String

    init(amount: Decimal, currencyCode: String = "USD") {
        self.amount = amount
        self.currencyCode = currencyCode
    }

    static func zero(currencyCode: String = "USD") -> Money {
        Money(amount: 0, currencyCode: currencyCode)
    }

    /// Lossy `Double` view of the amount, for chart plotting only (never for
    /// arithmetic — that stays on `Decimal`).
    var doubleValue: Double {
        (amount as NSDecimalNumber).doubleValue
    }
}

extension Money {
    /// Localized currency string, e.g. `$1,250.00`.
    var formatted: String {
        amount.formatted(.currency(code: currencyCode))
    }

    /// Currency string without decimals, useful for compact summaries.
    var formattedWholeNumber: String {
        amount.formatted(.currency(code: currencyCode).precision(.fractionLength(0)))
    }

    static func + (lhs: Money, rhs: Money) -> Money {
        Money(amount: lhs.amount + rhs.amount, currencyCode: lhs.currencyCode)
    }

    static func - (lhs: Money, rhs: Money) -> Money {
        Money(amount: lhs.amount - rhs.amount, currencyCode: lhs.currencyCode)
    }
}
