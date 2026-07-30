//
//  RecurringReminderScheduler.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation
import UserNotifications

/// Schedules local reminders for enabled recurring transactions.
///
/// Abstracted behind a protocol so the app can inject a real
/// `UserNotifications`-backed scheduler and previews/tests a no-op. Real
/// background *posting* of transactions would use `BGTaskScheduler`; here we
/// surface a user-facing reminder for the next occurrence.
protocol RecurringReminderScheduling: Sendable {
    /// Requests notification authorization. Returns whether it was granted.
    func requestAuthorization() async -> Bool
    /// Schedules (or reschedules) a reminder for the recurring transaction's
    /// next occurrence. Cancels any reminder if it is disabled.
    func schedule(for recurring: RecurringTransaction) async
    /// Cancels a pending reminder.
    func cancel(id: UUID)
}

/// `UNUserNotificationCenter`-backed scheduler.
final class UserNotificationReminderScheduler: RecurringReminderScheduling {
    private let center = UNUserNotificationCenter.current()

    func requestAuthorization() async -> Bool {
        (try? await center.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
    }

    func schedule(for recurring: RecurringTransaction) async {
        cancel(id: recurring.id)
        guard recurring.isEnabled else { return }

        let settings = await center.notificationSettings()
        guard settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional else { return }

        guard let next = recurring.upcomingOccurrences(count: 1, from: Date()).first else { return }

        let content = UNMutableNotificationContent()
        content.title = "Upcoming: \(recurring.title)"
        content.body = "\(recurring.frequency.title) \(recurring.type.title.lowercased()) of \(recurring.amount.formatted) is due."
        content.sound = .default

        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: next)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(identifier: recurring.id.uuidString, content: content, trigger: trigger)
        try? await center.add(request)
    }

    func cancel(id: UUID) {
        center.removePendingNotificationRequests(withIdentifiers: [id.uuidString])
    }
}

/// A no-op scheduler for previews and tests (no permission prompts, no side
/// effects).
struct NoopReminderScheduler: RecurringReminderScheduling {
    func requestAuthorization() async -> Bool { false }
    func schedule(for recurring: RecurringTransaction) async {}
    func cancel(id: UUID) {}
}
