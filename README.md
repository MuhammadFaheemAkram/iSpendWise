# SpendWise

A clean, offline-first **personal finance tracker** for iOS, built with SwiftUI, SwiftData, and Swift Charts. SpendWise lets you track income and expenses, categorize spending, manage accounts and budgets, and view reports — all fully offline.

> **Status:** Complete. Built in 7 strict phases, fully implemented and tested (66 passing tests). Every figure on screen is derived from a single SwiftData source of truth, and the app runs entirely offline.

---

## Features

- 📊 **Dashboard** — monthly balance, income, expenses, and spending-by-category, all derived from stored transactions.
- 💸 **Transactions** — add / edit / delete, search, filter, and sort; grouped by date.
- 🗂️ **Categories & Accounts** — manage spending categories (icon + color) and cash / bank / wallet accounts, with derived balances.
- 🎯 **Budgets** — per-category monthly budgets with progress and over-budget warnings.
- 📈 **Reports** — income vs. expense, spending by category, and net trend via **Swift Charts**, plus a shareable summary.
- 🔁 **Recurring transactions** — weekly/monthly templates with upcoming-occurrence previews and optional local reminders.
- ⚙️ **Settings** — appearance (light/dark/system), currency, month start day, notifications, and reset/clear-data controls.

---

## Tech Stack

| Area | Choice |
|---|---|
| Language | Swift 6 (Swift 6 language mode, strict concurrency) |
| Min. deployment | iOS 17.0 · Xcode 26 (Swift 6.2 toolchain) |
| UI | SwiftUI |
| State / observation | Observation framework (`@Observable`) |
| Concurrency | `async/await`, `Task`, actors, `@MainActor` |
| Persistence | **SwiftData** (single source of truth) |
| Preferences | `@AppStorage` / `UserDefaults` behind a settings store |
| Charts | Swift Charts |
| Dependency injection | Protocol-based, single composition root (`AppEnvironment`) |
| Navigation | `NavigationStack` + type-safe `Route` enum |
| Testing | Swift Testing with protocol fakes |

No third-party dependencies — first-party frameworks only.

---

## Architecture

SpendWise follows a layered, unidirectional architecture with a strict separation between DTO, persistence model, and domain model.

```
        ┌──────────────────────────────────────────────┐
        │                   SwiftUI View                │  observes state, sends intents
        └───────────────┬───────────────────────▲──────┘
                        │ intents               │ read-only state
        ┌───────────────▼───────────────────────┴──────┐
        │            @Observable ViewModel               │
        └───────────────┬───────────────────────▲──────┘
                        │                       │
        ┌───────────────▼───────────────────────┴──────┐
        │                  Use Cases                     │  business rules / derivations
        └───────────────┬───────────────────────▲──────┘
                        │                       │
        ┌───────────────▼───────────────────────┴──────┐
        │        Repositories (protocols in Domain)      │
        └──────┬────────────────────────────────▲───────┘
               │                                 │
     ┌─────────▼─────────┐            ┌──────────┴─────────┐
     │   SwiftData store │            │  Fake Finance API  │  (seed / demo data only)
     │ (source of truth) │            │  bundled JSON      │
     └───────────────────┘            └────────────────────┘
```

**Key rules**

1. **Single source of truth** — the UI observes SwiftData. The network layer never drives the UI directly; the fake API only *seeds* the store.
2. **Derived, not stored** — dashboard totals, budget progress, and account balances are computed from transactions via use cases, never persisted redundantly.
3. **Separation of models** — `Codable` DTO ↔ `@Model` persistence entity ↔ plain-struct domain model, connected by mappers.
4. **Type-safe navigation** — a `Route` enum drives `navigationDestination`; detail screens are never tab roots.
5. **Explicit async states** — every async surface models loading / success / empty / error.

---

## Folder Structure

```
SpendWise/
├── App/            App entry point + root TabView (SpendWiseApp, RootView)
├── Core/
│   ├── Common/         AppError, Money, Date helpers, MonthKey
│   ├── DesignSystem/   Theme + reusable components
│   ├── Networking/     FinanceService protocol, FakeFinanceService, DTOs
│   ├── Persistence/    ModelContainer, @Model entities, StoreNotifier
│   ├── Notifications/  RecurringReminderScheduler
│   ├── Storage/        SettingsStore (UserDefaults-backed)
│   └── Navigation/     Route / SheetRoute enums + Router
├── Domain/
│   ├── Model/          Plain Sendable value types + enums
│   ├── Repository/     Repository protocols
│   └── UseCase/        Use cases (observation, CRUD, derivations)
├── Data/
│   ├── Mapper/         DTO ↔ entity ↔ domain mappers
│   └── Repository/     SwiftData-backed repository implementations
├── DI/             AppEnvironment (composition root)
├── Resources/      finance_seed.json (demo data)
└── Feature/
    ├── Dashboard/  Transactions/  AddTransaction/  TransactionDetail/
    ├── Budgets/  Categories/  Accounts/  Reports/  Recurring/  Settings/
```

---

## How to Run

1. Open `SpendWise.xcodeproj` in **Xcode 16** (or newer).
2. Select an iOS 17+ simulator (e.g. iPhone 17).
3. Press **⌘R**.

From the command line:

```bash
xcodebuild -project SpendWise.xcodeproj -scheme SpendWise \
  -destination 'platform=iOS Simulator,name=iPhone 17' build
```

---

## Local Persistence & the Fake API

- **SwiftData** is the on-device store and the single source of truth. All screens observe it, so the app is fully functional offline.
- A **fake finance service** (`FinanceService` protocol + `FakeFinanceService`) decodes bundled JSON with a simulated delay to seed demo data on first launch and on "Reset demo data". It is structured so a real `URLSession` implementation could replace it without touching callers.

> **SwiftData → Core Data note:** SwiftData is a modern Swift-native layer built on top of Core Data. Each `@Model` class corresponds to a Core Data entity, the `ModelContainer` wraps an `NSPersistentContainer`, and the `ModelContext` maps to an `NSManagedObjectContext`. Choosing SwiftData keeps the model layer expressed in idiomatic Swift while still benefiting from Core Data's mature persistence engine.

---

## Testing

Tests use **Swift Testing** (`@Test`, `#expect`) with protocol-based fakes and an in-memory `ModelContainer`. The suite (66 tests) covers money math, mappers, the SwiftData stores, seeding, dashboard/report derivations, transaction filtering/sorting, add/edit validation, budget/account derivation, deletion rules, recurrence math, and settings persistence. Run them with:

```bash
xcodebuild test -project SpendWise.xcodeproj -scheme SpendWise \
  -destination 'platform=iOS Simulator,name=iPhone 17'
```

See [`docs/TESTING.md`](docs/TESTING.md) for the full strategy.

---

## Documentation

**Reference**
- [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) — layers, data flow, and the key architectural decisions.
- [`docs/DATA_MODEL.md`](docs/DATA_MODEL.md) — entities, relationships, and business rules.
- [`docs/TESTING.md`](docs/TESTING.md) — testing strategy and coverage.
- [`docs/ROADMAP.md`](docs/ROADMAP.md) — what's done and what could come next.
- [`docs/SCREENSHOTS.md`](docs/SCREENSHOTS.md) — screenshot gallery.

**Learning**
- [`docs/LEARNING_NOTES.md`](docs/LEARNING_NOTES.md) — every iOS/Swift concept used, explained.
- [`docs/INTERVIEW_NOTES.md`](docs/INTERVIEW_NOTES.md) — Q&A tailored to this app.
- Phase walkthroughs: [1](docs/PHASE_1_SUMMARY.md) · [2](docs/PHASE_2_SUMMARY.md) · [3](docs/PHASE_3_SUMMARY.md) · [4](docs/PHASE_4_SUMMARY.md) · [5](docs/PHASE_5_SUMMARY.md) · [6](docs/PHASE_6_SUMMARY.md)

**Contributing** — see [`CONTRIBUTING.md`](CONTRIBUTING.md), [`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md), and [`SECURITY.md`](SECURITY.md).

---

## Roadmap

| Phase | Focus |
|---|---|
| 1 ✅ | Foundation — config, architecture skeleton, design system, navigation, DI, tab shell |
| 2 ✅ | Data models, SwiftData store, fake API + demo data |
| 3 ✅ | Dashboard + Transactions |
| 4 ✅ | Add / Edit / Delete transaction flow |
| 5 ✅ | Budgets, Categories, Accounts |
| 6 ✅ | Reports, Recurring, Settings |
| 7 ✅ | Documentation & CI |

See [`docs/ROADMAP.md`](docs/ROADMAP.md) for potential future work.

---

## Continuous Integration

GitHub Actions builds and tests the app on a macOS runner against an iOS Simulator on every push and pull request — see [`.github/workflows/ios-ci.yml`](.github/workflows/ios-ci.yml).

---

## License

Released under the [MIT License](LICENSE). See also the [Changelog](CHANGELOG.md).
