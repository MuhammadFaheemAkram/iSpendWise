//
//  AppEnvironment.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI
import SwiftData
import Observation

/// The single composition root for SpendWise.
///
/// `AppEnvironment` wires concrete implementations together and hands them to
/// the UI via SwiftUI's `@Environment`. It follows protocol-based constructor
/// injection: features depend on the domain protocols, and this type decides
/// which real (or fake) implementations satisfy them.
///
/// As of Phase 2 it owns the SwiftData `ModelContainer`, the four repositories
/// (sharing one `ModelContext` and one `StoreNotifier`), the fake
/// `FinanceService`, and the `SeedDataUseCase` used to populate demo data.
@Observable
@MainActor
final class AppEnvironment {
    let settingsStore: SettingsStore
    let modelContainer: ModelContainer

    let categoryRepository: any CategoryRepository
    let accountRepository: any AccountRepository
    let transactionRepository: any TransactionRepository
    let budgetRepository: any BudgetRepository
    let recurringRepository: any RecurringTransactionRepository

    let financeService: any FinanceService
    let reminderScheduler: any RecurringReminderScheduling
    let seedDataUseCase: SeedDataUseCase

    init(
        settingsStore: SettingsStore,
        modelContainer: ModelContainer,
        financeService: any FinanceService,
        reminderScheduler: any RecurringReminderScheduling
    ) {
        self.settingsStore = settingsStore
        self.modelContainer = modelContainer
        self.financeService = financeService
        self.reminderScheduler = reminderScheduler

        // All repositories share the container's main context and a single
        // notifier so any write refreshes every observing stream.
        let context = modelContainer.mainContext
        let notifier = StoreNotifier()

        let categoryRepository = SwiftDataCategoryRepository(context: context, notifier: notifier)
        let accountRepository = SwiftDataAccountRepository(context: context, notifier: notifier)
        let transactionRepository = SwiftDataTransactionRepository(context: context, notifier: notifier)
        let budgetRepository = SwiftDataBudgetRepository(context: context, notifier: notifier)
        let recurringRepository = SwiftDataRecurringTransactionRepository(context: context, notifier: notifier)

        self.categoryRepository = categoryRepository
        self.accountRepository = accountRepository
        self.transactionRepository = transactionRepository
        self.budgetRepository = budgetRepository
        self.recurringRepository = recurringRepository

        self.seedDataUseCase = SeedDataUseCase(
            financeService: financeService,
            categoryRepository: categoryRepository,
            accountRepository: accountRepository,
            transactionRepository: transactionRepository,
            budgetRepository: budgetRepository
        )
    }

    // MARK: - Data-management use cases (Settings)

    func makeClearAllDataUseCase() -> ClearAllDataUseCase {
        ClearAllDataUseCase(
            categoryRepository: categoryRepository,
            accountRepository: accountRepository,
            transactionRepository: transactionRepository,
            budgetRepository: budgetRepository,
            recurringRepository: recurringRepository
        )
    }

    func makeResetDemoDataUseCase() -> ResetDemoDataUseCase {
        ResetDemoDataUseCase(
            clearAll: makeClearAllDataUseCase(),
            financeService: financeService,
            categoryRepository: categoryRepository,
            accountRepository: accountRepository,
            transactionRepository: transactionRepository,
            budgetRepository: budgetRepository
        )
    }

    /// The production composition used by the running app.
    static func live() -> AppEnvironment {
        AppEnvironment(
            settingsStore: SettingsStore(),
            modelContainer: PersistenceController.makeContainer(),
            financeService: FakeFinanceService(),
            reminderScheduler: UserNotificationReminderScheduler()
        )
    }

    /// An isolated, in-memory composition for previews and tests.
    static func preview() -> AppEnvironment {
        let defaults = UserDefaults(suiteName: "preview.spendwise") ?? .standard
        return AppEnvironment(
            settingsStore: SettingsStore(defaults: defaults),
            modelContainer: PersistenceController.makeContainer(inMemory: true),
            financeService: FakeFinanceService(latency: .zero),
            reminderScheduler: NoopReminderScheduler()
        )
    }
}
