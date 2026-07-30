//
//  SettingsViewModel.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation
import Observation

/// Handles the Settings screen's side-effecting actions: notification
/// authorization and the destructive reset/clear data operations. Simple
/// preferences bind directly to the injected `SettingsStore`.
@MainActor
@Observable
final class SettingsViewModel {
    var isWorking = false
    var infoMessage: String?

    let settingsStore: SettingsStore
    private let environment: AppEnvironment
    private let reminderScheduler: any RecurringReminderScheduling

    init(environment: AppEnvironment) {
        self.environment = environment
        self.settingsStore = environment.settingsStore
        self.reminderScheduler = environment.reminderScheduler
    }

    /// Toggling notifications on requests authorization; if denied, the toggle
    /// reverts and an explanation is shown.
    func setNotifications(_ isOn: Bool) async {
        if isOn {
            let granted = await reminderScheduler.requestAuthorization()
            settingsStore.notificationsEnabled = granted
            if !granted {
                infoMessage = "Notifications are disabled in system settings. Enable them there to get reminders."
            }
        } else {
            settingsStore.notificationsEnabled = false
        }
    }

    func resetDemoData() async {
        isWorking = true
        defer { isWorking = false }
        do {
            try await environment.makeResetDemoDataUseCase()()
            infoMessage = "Demo data restored."
        } catch {
            infoMessage = (error as? AppError)?.userMessage ?? AppError.unknown.userMessage
        }
    }

    func clearLocalData() {
        do {
            try environment.makeClearAllDataUseCase()()
            infoMessage = "All local data cleared."
        } catch {
            infoMessage = (error as? AppError)?.userMessage ?? AppError.unknown.userMessage
        }
    }
}
