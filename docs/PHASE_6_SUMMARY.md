# Phase 6 — Reports + Recurring + Settings

## Phase Goal

Phase 6 completes the feature set: **Reports** turn the transaction history into Swift Charts visuals, **Recurring transactions** add a second persisted entity with scheduled reminders, and **Settings** finally makes appearance, currency, and data controls real and reactive.

The problem this solves: users want insight (where did the money go, how am I trending?), automation (recognize repeating bills), and control (theme, currency, a clean slate). This phase also proves the architecture scales to a new entity type and to reactive global preferences.

## What Was Implemented

- **Reports** (`ReportsView`) — month selector, headline stats (net, top category, highest transaction), and three Swift Charts: income-vs-expense grouped **bars** over a 6-month trend, a net **line** trend, and a spending-by-category **donut**. Plus a `ShareLink` text export.
- **Recurring** (`RecurringView`) — a new `RecurringTransaction` entity with full SwiftData persistence, CRUD, enable/disable, and an upcoming-occurrences preview. Enabling one (with reminders on) schedules a local notification.
- **Settings** (`SettingsView`) — reactive appearance (System/Light/Dark), currency, month-start-day, and a reminders toggle that requests notification authorization; management links to Categories/Accounts/Recurring; and confirmation-guarded **Reset demo data** / **Clear local data**.
- **Reactive `SettingsStore`** — refactored from computed `UserDefaults` accessors to `@Observable` stored properties (persisted in `didSet`), so appearance/currency changes update the UI live.
- **Use cases** — `CalculateIncomeVsExpenseUseCase`, `GenerateMonthlyReportUseCase`, recurring CRUD + `ToggleRecurringUseCase`, and `ClearAllDataUseCase` / `ResetDemoDataUseCase`.
- **Reminder scheduling** — a `RecurringReminderScheduling` protocol with a `UserNotifications` implementation (and a no-op for previews/tests).
- **Tests** — 14 new Swift Testing cases across report calculations, recurring occurrence math + persistence, settings persistence, and clear/reset (69 total).

## iOS / Swift Concepts Demonstrated

- **Swift Charts** — `BarMark` (grouped via `position(by:)` + `chartForegroundStyleScale`), `LineMark` with `PointMark` and Catmull-Rom interpolation, and `SectorMark` donuts.
- **Reactive preferences** — `@Observable` stored properties with `didSet` persistence; `@Bindable` to derive SwiftUI bindings; a scene-level `preferredColorScheme` that reacts to the store.
- **A second SwiftData entity** — `RecurringTransactionEntity` added to the schema with its mapper and repository, reusing the established pattern.
- **`UserNotifications`** — authorization requests and `UNCalendarNotificationTrigger` reminders, behind an injectable protocol.
- **Date math** — computing upcoming occurrences by stepping a `Calendar.Component`.
- **Destructive flows** — `.confirmationDialog` guarding reset/clear, with an async working state.
- **`ShareLink`** — exporting a generated report summary.

## Data Flow (this phase)

```
Reports:  transactions stream → ReportsViewModel → GenerateMonthlyReportUseCase
              (→ CalculateSpendingByCategoryUseCase, CalculateIncomeVsExpenseUseCase)
              → MonthlyReport → Swift Charts

Recurring: recurring stream → RecurringViewModel → RecurringView
              save/toggle → Add/Update/ToggleRecurringUseCase → store
              enabled + reminders on → RecurringReminderScheduling.schedule(...)

Settings:  SettingsView ⇄ @Bindable SettingsStore (didSet → UserDefaults)
              appearance → SpendWiseApp.preferredColorScheme (reactive)
              reset/clear → Reset/ClearAllDataUseCase → repositories → store
```

## Important Files Added

| Path | Purpose |
|---|---|
| `Domain/Model/MonthlyReport.swift` | `MonthlyReport` + `MonthlyTotal`. |
| `Domain/Model/RecurringTransaction.swift` | Recurring model + occurrence math. |
| `Domain/UseCase/ReportUseCases.swift` | Income-vs-expense + report generation. |
| `Domain/UseCase/RecurringUseCases.swift` | Recurring CRUD + toggle. |
| `Domain/UseCase/DataManagementUseCases.swift` | Clear-all and reset-demo. |
| `Core/Persistence/Entities.swift` | + `RecurringTransactionEntity`. |
| `Data/Mapper/RecurringTransactionMapper.swift` | Recurring entity ↔ domain. |
| `Data/Repository/SwiftDataRecurringTransactionRepository.swift` | Recurring store. |
| `Core/Notifications/RecurringReminderScheduler.swift` | Reminder protocol + impls. |
| `Feature/Reports/*` | `ReportsViewModel`, `ReportsView`. |
| `Feature/Recurring/*` | `RecurringViewModel`, `RecurringView`, `RecurringEditorView`. |
| `Feature/Settings/*` | `SettingsViewModel`, `SettingsView` (real). |
| `SpendWiseTests/ReportTests.swift`, `RecurringTests.swift`, `SettingsAndDataTests.swift` | New tests. |

## Important Types Added

| Type | Kind | Responsibility | Layer |
|---|---|---|---|
| `MonthlyReport` / `MonthlyTotal` | struct | Derived report data | Domain/Model |
| `RecurringTransaction` | struct | Recurring template + occurrence math | Domain/Model |
| `GenerateMonthlyReportUseCase` | struct | Compose a month's report | Domain/UseCase |
| `CalculateIncomeVsExpenseUseCase` | struct | Per-month income/expense totals | Domain/UseCase |
| `ToggleRecurringUseCase` | struct | Flip + persist enabled flag | Domain/UseCase |
| `ClearAllDataUseCase` / `ResetDemoDataUseCase` | struct | Destructive data ops | Domain/UseCase |
| `RecurringTransactionRepository` | protocol | Recurring data access | Domain/Repository |
| `RecurringReminderScheduling` | protocol | Local-notification reminders | Core/Notifications |
| `ReportsViewModel` / `RecurringViewModel` / `SettingsViewModel` | `@Observable` class | Feature logic | Feature |

## Folder Structure Changes

New folders: `Core/Notifications/`, `Feature/Reports/`, `Feature/Recurring/`. `Feature/Settings/` gained a real view + view model.

## Interview Notes

- **Q: Why did `SettingsStore` need refactoring for this phase?**
  A: Its properties were computed over `UserDefaults`, which `@Observable` can't track, so changing the theme didn't re-render anything. Switching to stored properties that persist in `didSet` makes them observable and reactive while still saved.

- **Q: How are the grouped income/expense bars built in Swift Charts?**
  A: The trend is flattened into one point per (month, kind); `BarMark` plots amount by month, `foregroundStyle(by:)` colors by kind, and `position(by:)` splits income and expense into side-by-side bars, with an explicit `chartForegroundStyleScale`.

- **Q: Are recurring transactions actually posted automatically?**
  A: No — occurrences are *previewed* (computed from start date + frequency) and can trigger a local reminder. Auto-posting in the background would need `BGTaskScheduler` with background entitlements; keeping actuals user-created preserves the store as the single source of truth.

- **Q: How is notification permission handled without nagging users?**
  A: Authorization is only requested when the user turns the reminders toggle on. If denied, the toggle reverts and an explanation is shown. Scheduling is gated on both the setting and the granted status.

- **Q: Why separate `ClearAllDataUseCase` from `ResetDemoDataUseCase`?**
  A: They're different intents — clear wipes everything (including recurring); reset wipes then restores the demo seed. Reset composes clear, so the wipe logic isn't duplicated.

## Learning Checklist

- ✅ Build bar, line, and donut charts with Swift Charts
- ✅ Make preferences reactive with `@Observable` + `didSet`
- ✅ Add a second SwiftData entity end-to-end
- ✅ Compute recurrence dates with `Calendar`
- ✅ Schedule local notifications behind an injectable protocol
- ✅ Guard destructive actions and show an async working state
- ✅ Export data with `ShareLink`

## Future Improvements

- Real background posting of recurring transactions via `BGTaskScheduler` (needs background-mode entitlements).
- Changing the currency could re-tag existing amounts or convert them; today it applies to new entries and derived summaries.
- Reports could add a date-range (not just month) mode and PDF/CSV export.
- Phase 7 finalizes the open-source docs (`ARCHITECTURE.md`, `DATA_MODEL.md`, learning/interview notes) and CI.
