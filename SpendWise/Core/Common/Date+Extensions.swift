//
//  Date+Extensions.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

extension Date {
    /// A month key in `yyyy-MM` form (e.g. `2026-07`), used to group and
    /// query transactions and budgets by month across the app.
    var monthKey: String {
        let components = Calendar.current.dateComponents([.year, .month], from: self)
        let year = components.year ?? 0
        let month = components.month ?? 0
        return String(format: "%04d-%02d", year, month)
    }

    /// A display label for a month, e.g. `July 2026`.
    var monthDisplayName: String {
        formatted(.dateTime.month(.wide).year())
    }

    /// A short, relative-friendly label for transaction rows, e.g. `Jul 30`.
    var shortDayLabel: String {
        formatted(.dateTime.month(.abbreviated).day())
    }
}

extension String {
    /// Converts a `yyyy-MM` month key back into a display label.
    var monthKeyDisplayName: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM"
        guard let date = formatter.date(from: self) else { return self }
        return date.monthDisplayName
    }
}
