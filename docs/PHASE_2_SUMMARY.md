# Phase 2 — Data Models + SwiftData + Demo Data

## Phase Goal

Phase 1 gave us an empty shell. Phase 2 builds the **data layer** that every feature will read from and write to: the domain models, the SwiftData store that persists them, the mappers that keep layers decoupled, a fake API that seeds realistic demo data, and the repositories that expose it all behind protocols.

The problem this solves: features should never talk to SwiftData (or JSON) directly. If they did, swapping the store, testing in isolation, or changing the wire format would ripple through the whole app. By landing a clean, well-tested data layer first — with a strict DTO / persistence-model / domain-model separation — Phases 3–6 can focus purely on UI and business rules against stable abstractions. This is where the app's **single source of truth** (SwiftData) is established.

## What Was Implemented

- **Domain models** — `Transaction`, `Category`, `Account`, `Budget`, `DashboardSummary`, plus `TransactionType` and `AccountType` enums. Plain, `Sendable` value types with no framework dependencies.
- **DTOs** — `Codable` `FinanceSeedDTO` and per-entity DTOs mirroring the JSON wire format.
- **SwiftData `@Model` entities** — `CategoryEntity`, `AccountEntity`, `TransactionEntity`, `BudgetEntity`, with `Decimal` amounts and `UUID` references.
- **Mappers** — `CategoryMapper`, `AccountMapper`, `TransactionMapper`, `BudgetMapper`, each translating DTO → domain, entity ↔ domain, and applying updates.
- **Persistence** — `PersistenceController` builds the `ModelContainer` (with an in-memory option for tests); `StoreNotifier` broadcasts change events to observers.
- **Repositories** — protocols in the domain layer (`TransactionRepository`, `CategoryRepository`, `AccountRepository`, `BudgetRepository`) and SwiftData-backed implementations exposing `AsyncStream` observation plus synchronous CRUD.
- **Fake API** — `FinanceService` protocol + `FakeFinanceService` decoding a bundled `finance_seed.json` with simulated latency and an error toggle.
- **Seeding** — `SeedDataUseCase.seedIfNeeded()` populates the store on first launch, wired into the app via a `.task`.
- **Dependency injection** — `AppEnvironment` now composes the container, repositories (sharing one context + notifier), the service, and the seeder.
- **Tests** — 23 Swift Testing cases across Money, mappers, the fake service, the SwiftData stores (with an in-memory container), and the seeder.

## iOS / Swift Concepts Demonstrated

- **SwiftData** — `@Model`, `@Attribute(.unique)`, `Schema`, `ModelConfiguration`, `ModelContainer`, `ModelContext`, `FetchDescriptor`, `#Predicate`, and `SortDescriptor`.
- **Layered model separation** — DTO (`Codable`) ↔ persistence (`@Model`) ↔ domain (struct), bridged by mappers, so no layer leaks into another.
- **`AsyncStream`** — repositories expose observation as an async sequence; a shared `StoreNotifier` re-emits on every write.
- **`Codable` with strategies** — `JSONDecoder` with `.iso8601` date decoding; `Decimal` amounts kept exact.
- **Protocol-oriented design + DI** — features depend on repository protocols; `AppEnvironment` chooses implementations.
- **Swift 6 concurrency** — `@MainActor` repositories (a `ModelContext` isn't `Sendable`), `Sendable` domain/DTO types, `Sendable` service protocol.
- **Swift Testing with an in-memory store** — isolated, fast, deterministic persistence tests.

## Data Flow (this phase)

```
First launch
   SpendWiseApp .task
      └─ SeedDataUseCase.seedIfNeeded()
            └─ FakeFinanceService.seedData()  →  finance_seed.json  →  FinanceSeedDTO
                  └─ Mappers: DTO → domain
                        └─ Repositories.add(...)  →  @Model entities  →  SwiftData (ModelContainer)

Reads (used by features in later phases)
   Repository.observeAll()  →  AsyncStream<[Domain]>
        ▲                            │  re-emits on every write
        └──────── StoreNotifier ◀────┘
```

## Important Files Added

| Path | Purpose |
|---|---|
| `Domain/Model/*.swift` | Domain value types + `TransactionType` / `AccountType` enums. |
| `Core/Networking/FinanceDTOs.swift` | `Codable` DTOs for the seed payload. |
| `Core/Networking/FinanceService.swift` | Remote data-source protocol. |
| `Core/Networking/FakeFinanceService.swift` | Bundled-JSON implementation with latency + error toggle. |
| `Resources/finance_seed.json` | Demo categories, accounts, transactions, budgets. |
| `Core/Persistence/Entities.swift` | SwiftData `@Model` entities. |
| `Core/Persistence/PersistenceController.swift` | `ModelContainer` factory (disk / in-memory). |
| `Core/Persistence/StoreNotifier.swift` | Main-actor change broadcaster for streams. |
| `Data/Mapper/*.swift` | DTO / entity / domain mappers. |
| `Domain/Repository/Repositories.swift` | Repository protocols. |
| `Data/Repository/SwiftData*Repository.swift` | SwiftData-backed repository implementations. |
| `Domain/UseCase/SeedDataUseCase.swift` | First-launch seeding. |
| `SpendWiseTests/*.swift` | Store, mapper, service, seed, and Money tests. |

## Important Types Added

| Type | Kind | Responsibility | Layer |
|---|---|---|---|
| `Transaction` / `Category` / `Account` / `Budget` | struct | Core domain values | Domain/Model |
| `DashboardSummary` | struct | Derived monthly snapshot (populated Phase 3) | Domain/Model |
| `FinanceSeedDTO` + DTOs | `Codable` struct | Wire format for the fake API | Core/Networking |
| `*Entity` | `@Model` class | On-disk persistence records | Core/Persistence |
| `*Mapper` | enum | Translate between DTO/entity/domain | Data/Mapper |
| `PersistenceController` | enum | Build the `ModelContainer` | Core/Persistence |
| `StoreNotifier` | `@MainActor` class | Broadcast store changes to streams | Core/Persistence |
| `*Repository` (protocol) | protocol | Data access contract | Domain/Repository |
| `SwiftData*Repository` | `@MainActor` class | SwiftData-backed data access | Data/Repository |
| `FakeFinanceService` | class | Seed data from bundled JSON | Core/Networking |
| `SeedDataUseCase` | `@MainActor` class | Seed the store on first launch | Domain/UseCase |

## Folder Structure Changes

New folders: `Domain/Model/`, `Domain/Repository/`, `Domain/UseCase/`, `Data/Mapper/`, `Data/Repository/`, `Core/Networking/`, `Core/Persistence/`, `Resources/`, and the `SpendWiseTests/` test target.

## SwiftData → Core Data note

SwiftData is layered on Core Data. Verifying the seeded store on disk showed tables named `ZCATEGORYENTITY`, `ZACCOUNTENTITY`, `ZTRANSACTIONENTITY`, and `ZBUDGETENTITY` — the `Z`-prefixed naming is Core Data's SQLite convention, confirming that each `@Model` maps to a Core Data entity and the `ModelContainer` wraps an `NSPersistentContainer` under the hood.

## Interview Notes

- **Q: DTO vs. `@Model` vs. domain model — why three?**
  A: DTOs match the API's shape (and change with it), `@Model` entities match the database, and domain models are the stable, framework-free types the app reasons about. Mappers isolate each layer so a change in one doesn't cascade.

- **Q: How do you observe SwiftData changes without `@Query`?**
  A: Repositories expose `AsyncStream`. A shared `StoreNotifier` fires after every write, and each open stream re-fetches and re-emits — so view models observe the store as a single source of truth from outside SwiftUI.

- **Q: Why `Decimal` and not `Double` for money?**
  A: Binary floating point can't represent decimal fractions exactly; `Decimal` avoids rounding drift. The seed even uses exactly-representable values and tests assert `0.1 + 0.2 == 0.3`.

- **Q: Why are the repositories `@MainActor`?**
  A: A `ModelContext` is not `Sendable` and must be used on a single actor. Pinning repositories to the main actor keeps SwiftData access safe under Swift 6 strict concurrency and matches the `@MainActor` UI that consumes them.

- **Q: Why reference categories/accounts by `UUID` instead of SwiftData relationships?**
  A: It keeps the domain model a flat graph of value types and makes mapping and seeding deterministic. A relationship-based model is a valid alternative; this app favors an explicit, decoupled domain.

## Learning Checklist

- ✅ Define framework-free domain models
- ✅ Separate DTO / `@Model` / domain with mappers
- ✅ Configure a SwiftData `ModelContainer` (disk + in-memory)
- ✅ Implement repositories behind domain protocols
- ✅ Observe the store via `AsyncStream`
- ✅ Decode bundled JSON through a fake service with latency + error toggle
- ✅ Seed the store on first launch
- ✅ Write Swift Testing store tests with an in-memory container
- □ Derive dashboard summaries from transactions (Phase 3)
- □ Build the transactions list and CRUD UI (Phases 3–4)

## Future Improvements

- Phase 3 consumes these repositories to build the Dashboard (derived `DashboardSummary`) and the Transactions list.
- `DeleteCategory`/`DeleteAccount` "only if unused" rules and derived account balances arrive in Phase 5 as use cases on top of these repositories.
- A `ResetDemoDataUseCase` (Phase 6) will extend the seeder to clear and re-seed on demand.
- The `FinanceService` protocol means a real `URLSession` backend could replace `FakeFinanceService` with no changes to callers.
