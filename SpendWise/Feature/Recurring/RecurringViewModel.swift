//
//  RecurringViewModel.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation
import Observation

/// Manages recurring transactions: CRUD, enable/disable, and (optionally)
/// scheduling a local reminder for the next occurrence when notifications are
/// enabled.
@MainActor
@Observable
final class RecurringViewModel {
    private(set) var items: [RecurringTransaction] = []
    private(set) var categoriesById: [UUID: Category] = [:]
    private(set) var accountsById: [UUID: Account] = [:]
    var errorMessage: String?

    private let observeRecurring: ObserveRecurringUseCase
    private let addRecurring: AddRecurringUseCase
    private let updateRecurring: UpdateRecurringUseCase
    private let toggleRecurring: ToggleRecurringUseCase
    private let deleteRecurring: DeleteRecurringUseCase
    private let categoryRepository: any CategoryRepository
    private let accountRepository: any AccountRepository
    private let reminderScheduler: any RecurringReminderScheduling
    private let settingsStore: SettingsStore

    init(environment: AppEnvironment) {
        self.observeRecurring = ObserveRecurringUseCase(repository: environment.recurringRepository)
        self.addRecurring = AddRecurringUseCase(repository: environment.recurringRepository)
        self.updateRecurring = UpdateRecurringUseCase(repository: environment.recurringRepository)
        self.toggleRecurring = ToggleRecurringUseCase(repository: environment.recurringRepository)
        self.deleteRecurring = DeleteRecurringUseCase(repository: environment.recurringRepository)
        self.categoryRepository = environment.categoryRepository
        self.accountRepository = environment.accountRepository
        self.reminderScheduler = environment.reminderScheduler
        self.settingsStore = environment.settingsStore
    }

    var currencyCode: String { settingsStore.currencyCode }

    func observe() async {
        for await items in observeRecurring() {
            self.items = items
            loadLookups()
        }
    }

    func categories() -> [Category] { (try? categoryRepository.fetchAll()) ?? [] }
    func accounts() -> [Account] { (try? accountRepository.fetchAll()) ?? [] }

    func save(_ recurring: RecurringTransaction, isNew: Bool) {
        do {
            if isNew {
                try addRecurring(recurring)
            } else {
                try updateRecurring(recurring)
            }
            scheduleReminder(for: recurring)
        } catch {
            present(error)
        }
    }

    func toggle(_ recurring: RecurringTransaction) {
        do {
            let updated = try toggleRecurring(id: recurring.id, isEnabled: !recurring.isEnabled)
            scheduleReminder(for: updated)
        } catch {
            present(error)
        }
    }

    func delete(id: UUID) {
        do {
            try deleteRecurring(id: id)
            reminderScheduler.cancel(id: id)
        } catch {
            present(error)
        }
    }

    func upcoming(for recurring: RecurringTransaction, count: Int = 3) -> [Date] {
        recurring.upcomingOccurrences(count: count, from: Date())
    }

    private func scheduleReminder(for recurring: RecurringTransaction) {
        guard settingsStore.notificationsEnabled else {
            reminderScheduler.cancel(id: recurring.id)
            return
        }
        let scheduler = reminderScheduler
        Task { await scheduler.schedule(for: recurring) }
    }

    private func loadLookups() {
        categoriesById = Dictionary(categories().map { ($0.id, $0) }) { first, _ in first }
        accountsById = Dictionary(accounts().map { ($0.id, $0) }) { first, _ in first }
    }

    private func present(_ error: Error) {
        errorMessage = (error as? AppError)?.userMessage ?? AppError.unknown.userMessage
    }
}
