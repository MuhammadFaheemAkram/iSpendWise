# Architecture

SpendWise is a layered, unidirectional SwiftUI app with a single local source
of truth. This document explains the layers, how data flows, and the decisions
behind the structure.

## Layers

```
┌──────────────────────────────────────────────────────────────┐
│  Feature (SwiftUI Views + @Observable ViewModels + State)     │  UI
├──────────────────────────────────────────────────────────────┤
│  Domain (Models, Repository protocols, Use Cases)             │  business rules
├──────────────────────────────────────────────────────────────┤
│  Data (Mappers, SwiftData repository implementations)         │  data access
├──────────────────────────────────────────────────────────────┤
│  Core (Persistence, Networking, Storage, Notifications,       │  infrastructure
│        DesignSystem, Navigation, Common)                      │
└──────────────────────────────────────────────────────────────┘
                         DI: AppEnvironment (composition root)
```

- **Feature** — one folder per screen. Views are thin and render an `Equatable`
  state struct; `@Observable` view models hold the state and turn intents +
  store changes into new state.
- **Domain** — framework-free `Sendable` value types, repository **protocols**,
  and **use cases**. All business logic and derivations live here.
- **Data** — `@Model` ↔ domain mappers and the SwiftData-backed repository
  implementations that satisfy the domain protocols.
- **Core** — infrastructure: the `ModelContainer` and entities, the fake
  network service + DTOs, the settings store, the notification scheduler, the
  design system, navigation, and shared helpers (`Money`, `AppError`, dates).
- **DI** — `AppEnvironment` is the single composition root; it constructs
  concrete implementations and injects them via SwiftUI's `@Environment`.

## Data flow

```
SwiftUI View ──intent──▶ @Observable ViewModel ──▶ Use Case ──▶ Repository ──▶ SwiftData
     ▲                          │                                                  │
     └──── renders state ◀──────┘◀──────── AsyncStream re-emits on any write ◀──── StoreNotifier
```

1. A view sends an intent (tap, edit, delete) to its view model.
2. The view model calls a **use case**, which reads/writes through a
   **repository**.
3. A write saves the `ModelContext` and pings a shared **`StoreNotifier`**.
4. Every open `observeAll()` **`AsyncStream`** re-emits, so all observing view
   models recompute and republish state — the UI updates without manual reload.

The **fake finance service never drives the UI**. It only seeds the store on
first launch (and on "Reset demo data"); after that, SwiftData is the sole
source of truth, which is what makes the app fully offline.

## Key decisions

### Single source of truth via `AsyncStream` + a shared notifier

Rather than `@Query` in views, repositories expose `observeAll() ->
AsyncStream<[Domain]>`. A single `StoreNotifier` (shared by all repositories)
fires after every write, so a change to *any* entity refreshes *every* stream.
This keeps derived screens (dashboard, budgets, accounts, reports) perfectly in
sync and keeps SwiftData out of the view layer.

### Derived, not stored

Totals, budget progress, account balances, and reports are computed on demand
by pure use cases (`CalculateDashboardSummaryUseCase`,
`CalculateBudgetProgressUseCase`, `CalculateAccountBalanceUseCase`,
`GenerateMonthlyReportUseCase`). Nothing aggregated is persisted, so figures can
never drift out of sync with the transactions they summarize — and the pure
functions are trivially unit-testable.

### Three model representations

`Codable` **DTO** (wire format) ↔ `@Model` **entity** (storage) ↔ **domain**
struct (the app's stable vocabulary), connected by mappers. A change to the JSON
or the database schema stays contained behind a mapper and never ripples into
features.

### Relationships by `UUID`

Entities reference each other by `UUID` (e.g. `Transaction.categoryId`) rather
than SwiftData object relationships. This keeps the domain a flat graph of value
types and makes mapping and seeding deterministic; referential integrity is
enforced in use cases (`DeleteCategoryUseCase` / `DeleteAccountUseCase` refuse
to delete records still in use). See [`DATA_MODEL.md`](DATA_MODEL.md).

### Type-safe navigation

A `Route` enum drives pushes via `navigationDestination(for:)`, and a separate
`SheetRoute` drives modal sheets. Add/Edit transaction is a sheet (launched from
several places, so it lives on the `Router`); detail is a push. Feature-local
editors (budget/category/account/recurring) use their own `.sheet(item:)` since
they're only launched from within one screen.

### Dependency injection

`AppEnvironment` is the composition root. `live()` wires the real SwiftData
container, repositories, fake service, and notification scheduler; `preview()`
wires an in-memory container and no-op scheduler for previews and tests. Views
reach dependencies through `@Environment(AppEnvironment.self)` and build their
view models lazily in `.task` (where the environment is available).

### Concurrency

Swift 6 language mode with strict concurrency. A `ModelContext` isn't
`Sendable`, so repositories and view models are `@MainActor`; shared value types
(`Money`, domain models, DTOs) are `Sendable`. The project uses
`SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`, so UI-facing types are main-isolated
by default and value types opt into `Sendable` explicitly.

## SwiftData → Core Data

SwiftData is a Swift-native layer over Core Data. Each `@Model` maps to a Core
Data entity, the `ModelContainer` wraps an `NSPersistentContainer`, and the
`ModelContext` maps to an `NSManagedObjectContext`. Inspecting the on-disk store
shows Core Data's `Z`-prefixed SQLite tables (e.g. `ZTRANSACTIONENTITY`),
confirming the bridge. Choosing SwiftData keeps the model layer idiomatic Swift
while benefiting from Core Data's mature persistence engine.
