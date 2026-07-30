//
//  MonthKey.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

/// Helpers for working with `yyyy-MM` month keys — the string used throughout
/// the app to group and select transactions and budgets by month.
enum MonthKey {
    /// The current calendar month, e.g. `2026-07`.
    static var current: String { Date().monthKey }

    /// Returns the month key `months` away from `key` (negative goes back).
    static func adding(_ months: Int, to key: String) -> String {
        guard let date = date(from: key),
              let shifted = Calendar.current.date(byAdding: .month, value: months, to: date)
        else { return key }
        return shifted.monthKey
    }

    /// Parses a `yyyy-MM` key into the first day of that month.
    static func date(from key: String) -> Date? {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.dateFormat = "yyyy-MM"
        return formatter.date(from: key)
    }

    /// `true` when `key` represents the current month or a future one.
    static func isCurrentOrFuture(_ key: String) -> Bool {
        key >= current
    }
}
