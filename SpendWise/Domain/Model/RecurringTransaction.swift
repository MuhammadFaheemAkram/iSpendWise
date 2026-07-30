//
//  RecurringTransaction.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

/// How often a recurring transaction repeats.
enum RecurrenceFrequency: String, CaseIterable, Identifiable, Sendable {
    case weekly
    case monthly

    var id: String { rawValue }

    var title: String {
        switch self {
        case .weekly: return "Weekly"
        case .monthly: return "Monthly"
        }
    }

    /// The `Calendar.Component` used to step from one occurrence to the next.
    var component: Calendar.Component {
        switch self {
        case .weekly: return .weekOfYear
        case .monthly: return .month
        }
    }
}

/// A template that generates transactions on a schedule. Occurrences are
/// *previewed* (computed) from `startDate` + `frequency`; this phase does not
/// auto-post them, keeping the store the single source of truth for actuals.
struct RecurringTransaction: Identifiable, Sendable, Equatable {
    let id: UUID
    var title: String
    var amount: Money
    var type: TransactionType
    var categoryId: UUID
    var accountId: UUID
    var frequency: RecurrenceFrequency
    var startDate: Date
    var isEnabled: Bool
    var note: String?

    init(
        id: UUID = UUID(),
        title: String,
        amount: Money,
        type: TransactionType,
        categoryId: UUID,
        accountId: UUID,
        frequency: RecurrenceFrequency,
        startDate: Date,
        isEnabled: Bool = true,
        note: String? = nil
    ) {
        self.id = id
        self.title = title
        self.amount = amount
        self.type = type
        self.categoryId = categoryId
        self.accountId = accountId
        self.frequency = frequency
        self.startDate = startDate
        self.isEnabled = isEnabled
        self.note = note
    }

    /// The next `count` occurrence dates on or after `reference`.
    func upcomingOccurrences(count: Int, from reference: Date, calendar: Calendar = .current) -> [Date] {
        guard count > 0 else { return [] }
        var date = startDate
        // Advance to the first occurrence that is not before the reference date.
        while date < reference {
            guard let next = calendar.date(byAdding: frequency.component, value: 1, to: date) else { break }
            date = next
        }
        var results: [Date] = []
        for _ in 0..<count {
            results.append(date)
            guard let next = calendar.date(byAdding: frequency.component, value: 1, to: date) else { break }
            date = next
        }
        return results
    }
}
