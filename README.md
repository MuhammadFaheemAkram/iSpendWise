# SpendWise

A clean, offline-first **personal finance tracker** for iOS, built with SwiftUI, SwiftData, and Swift Charts. SpendWise lets you track income and expenses, categorize spending, manage accounts and budgets, and view reports — all fully offline.

> **Status:** Feature-complete, built in strict phases. Through **Phase 6**, all features are implemented and tested — Dashboard, Transactions (list + add/edit/delete), Budgets / Categories / Accounts, **Reports** (Swift Charts), **Recurring** transactions with reminders, and a functional **Settings** screen (appearance, currency, data controls). Phase 7 finalizes documentation and CI.

---

## Features (planned)

- 📊 **Dashboard** — monthly balance, income, expenses, and spending-by-category, all derived from stored transactions.
- 💸 **Transactions** — add / edit / delete, search, filter, and sort; grouped by date.
- 🗂️ **Categories & Accounts** — manage spending categories (icon + color) and cash / bank / wallet accounts.
- 🎯 **Budgets** — per-category monthly budgets with progress and over-budget warnings.
- 📈 **Reports** — income vs. expense, spending by category, and trends via **Swift Charts**.
- 🔁 **Recurring transactions** — with optional background reminders.
- ⚙️ **Settings** — appearance, currency, month start day, and demo-data controls.

---

## Tech Stack

| Area | Choice |
|---|---|
| Language | Swift 6 (Swift 6 language mode, strict concurrency) |
| Min. deployment | iOS 17.0 · Xcode 16+ |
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
├── App/            App entry point + root TabView
│   ├── SpendWiseApp.swift
│   └── RootView.swift
├── Core/
│   ├── Common/         AppError, Money, Date helpers
│   ├── DesignSystem/   Theme + reusable components
│   ├── Storage/        SettingsStore (UserDefaults-backed)
│   └── Navigation/     Route enum + Router
├── DI/             AppEnvironment (composition root)
└── Feature/
    ├── Dashboard/  Transactions/  Budgets/  Reports/  Settings/
```

Domain, Data, Networking, and Persistence layers are introduced in Phase 2.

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

Tests use **Swift Testing** (`@Test`, `#expect`) with protocol-based fakes and an in-memory `ModelContainer`. Test suites are added alongside the features they cover, starting in Phase 2.

---

## Documentation

- [`docs/PHASE_1_SUMMARY.md`](docs/PHASE_1_SUMMARY.md) — Foundation phase walkthrough.
- [`docs/PHASE_2_SUMMARY.md`](docs/PHASE_2_SUMMARY.md) — Data models, SwiftData, and demo data.
- [`docs/PHASE_3_SUMMARY.md`](docs/PHASE_3_SUMMARY.md) — Dashboard and Transactions.
- [`docs/PHASE_4_SUMMARY.md`](docs/PHASE_4_SUMMARY.md) — Add / Edit / Delete transaction flow.
- [`docs/PHASE_5_SUMMARY.md`](docs/PHASE_5_SUMMARY.md) — Budgets, Categories, and Accounts.
- [`docs/PHASE_6_SUMMARY.md`](docs/PHASE_6_SUMMARY.md) — Reports, Recurring, and Settings.

Additional docs (`ARCHITECTURE.md`, `DATA_MODEL.md`, `TESTING.md`, learning notes, and CI) are finalized in later phases.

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
| 7 | Documentation & CI |

---

## License

MIT — see [`LICENSE`](LICENSE) (added with the full open-source file set in Phase 7).
