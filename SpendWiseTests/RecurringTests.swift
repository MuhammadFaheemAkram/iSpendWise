//
//  RecurringTests.swift
//  SpendWiseTests
//
//  Created by BitFuse on 30/07/2026.
//

import Testing
import Foundation
@testable import SpendWise

@MainActor
@Suite("Recurring transactions")
struct RecurringTests {
    private func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        Calendar.current.date(from: DateComponents(year: year, month: month, day: day))!
    }

    private func makeRecurring(
        frequency: RecurrenceFrequency,
        start: Date,
        enabled: Bool = true
    ) -> RecurringTransaction {
        RecurringTransaction(
            title: "Rent",
            amount: Money(amount: 900),
            type: .expense,
            categoryId: UUID(),
            accountId: UUID(),
            frequency: frequency,
            startDate: start,
            isEnabled: enabled
        )
    }

    @Test("monthly occurrences advance to the first on/after the reference date")
    func monthlyUpcoming() {
        let recurring = makeRecurring(frequency: .monthly, start: date(2026, 1, 15))
        let upcoming = recurring.upcomingOccurrences(count: 3, from: date(2026, 7, 31))
        let calendar = Calendar.current
        #expect(upcoming.count == 3)
        #expect(calendar.dateComponents([.year, .month, .day], from: upcoming[0]) == DateComponents(year: 2026, month: 8, day: 15))
        #expect(calendar.dateComponents([.year, .month, .day], from: upcoming[1]) == DateComponents(year: 2026, month: 9, day: 15))
        #expect(calendar.dateComponents([.year, .month, .day], from: upcoming[2]) == DateComponents(year: 2026, month: 10, day: 15))
    }

    @Test("weekly occurrences step by one week")
    func weeklyUpcoming() {
        let recurring = makeRecurring(frequency: .weekly, start: date(2026, 7, 1))
        let upcoming = recurring.upcomingOccurrences(count: 2, from: date(2026, 7, 20))
        let calendar = Calendar.current
        // 07-01, 07-08, 07-15, 07-22 → first on/after 07-20 is 07-22
        #expect(calendar.dateComponents([.year, .month, .day], from: upcoming[0]) == DateComponents(year: 2026, month: 7, day: 22))
        #expect(calendar.dateComponents([.year, .month, .day], from: upcoming[1]) == DateComponents(year: 2026, month: 7, day: 29))
    }

    @Test("a future start date is the first occurrence")
    func futureStart() {
        let recurring = makeRecurring(frequency: .monthly, start: date(2026, 12, 1))
        let upcoming = recurring.upcomingOccurrences(count: 1, from: date(2026, 7, 31))
        let calendar = Calendar.current
        #expect(calendar.dateComponents([.year, .month, .day], from: upcoming[0]) == DateComponents(year: 2026, month: 12, day: 1))
    }

    @Test("store persists recurring transactions")
    func storeCRUD() throws {
        let store = TestStore()
        let recurring = makeRecurring(frequency: .monthly, start: date(2026, 7, 1))
        try store.recurring.add(recurring)
        #expect(try store.recurring.fetchAll().count == 1)
        #expect(try store.recurring.fetch(id: recurring.id)?.title == "Rent")

        try store.recurring.delete(id: recurring.id)
        #expect(try store.recurring.fetchAll().isEmpty)
    }

    @Test("toggle flips and persists the enabled flag")
    func toggle() throws {
        let store = TestStore()
        let recurring = makeRecurring(frequency: .monthly, start: date(2026, 7, 1), enabled: true)
        try store.recurring.add(recurring)

        let useCase = ToggleRecurringUseCase(repository: store.recurring)
        let updated = try useCase(id: recurring.id, isEnabled: false)
        #expect(updated.isEnabled == false)
        #expect(try store.recurring.fetch(id: recurring.id)?.isEnabled == false)
    }
}
