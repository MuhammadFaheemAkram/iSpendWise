# Phase 3 — Dashboard + Transactions

## Phase Goal

With a tested data layer in place, Phase 3 builds the app's first two real screens: the **Dashboard** and the **Transactions** list. This is where the architecture proves itself — views observe the SwiftData store through view models and use cases, and every figure on screen is *derived* from stored transactions rather than stored separately.

The problem this solves: turning raw persisted records into the numbers a user actually cares about (this month's balance, where the money went, a searchable history) without duplicating state. By deriving summaries on the fly and observing a single source of truth, the two screens stay perfectly consistent with each other and with the store — add or delete a transaction anywhere and both update instantly.

## What Was Implemented

- **Dashboard** — a hero balance card, income / expense / remaining-budget summary cards, a spending-by-category breakdown, recent transactions, a month selector, pull-to-refresh, and loading / empty / error states.
- **Transactions** — a date-grouped list, live search, a filter & sort sheet (type, category, account, date range, sort order), swipe-to-delete, tap-through to detail, and a `+` entry point.
- **View models + state** — `DashboardViewModel` / `DashboardState` and `TransactionsViewModel` / `TransactionsState`, each an `@Observable` model exposing a plain `Equatable` state value.
- **Use cases** — `ObserveTransactionsUseCase`, `DeleteTransactionUseCase`, `SearchTransactionsUseCase`, `FilterTransactionsUseCase`, `CalculateDashboardSummaryUseCase`, and `CalculateSpendingByCategoryUseCase`.
- **Domain models** — `CategorySpending`, `TransactionQuery`, and the `TransactionSortOrder` / `TransactionTypeFilter` enums; a `MonthKey` helper.
- **Design-system components** — `TransactionRow`, `SummaryCard`, `BalanceCard`, `MonthSelector`, `CategoryChip`.
- **Tests** — 15 new Swift Testing cases covering dashboard-summary derivation, spending-by-category, and transaction search / filter / sort (38 total across the project).

## iOS / Swift Concepts Demonstrated

- **MVVM with `@Observable`** — views render a `state` value; view models turn store changes and user intents into new state.
- **Reactive observation via `AsyncStream`** — each view model `for await`s the transaction stream; the shared `StoreNotifier` means a delete (or any write) automatically re-drives the UI.
- **Derived state / pure use cases** — summaries and breakdowns are computed by side-effect-free functions, so they're fast and exhaustively testable.
- **Lazy view-model creation** — views build their `@Observable` model from the injected `AppEnvironment` in `.task`, keeping construction out of `init` where the environment isn't available yet.
- **SwiftUI idioms** — `.searchable`, `.refreshable`, `.swipeActions`, `Form`-based sheets, `.presentationDetents`, `Picker` with optional tags, and `List` sections.
- **Two-way binding to a view model** — the month selector and search field write back through explicit `Binding`s that call view-model methods.

## Data Flow (this phase)

```
SwiftData store
   │  observeAll() → AsyncStream<[Transaction]>   (re-emits on any write via StoreNotifier)
   ▼
DashboardViewModel / TransactionsViewModel  (@Observable)
   │  fetch categories/accounts/budgets, then run pure use cases
   │     • CalculateDashboardSummaryUseCase
   │     • CalculateSpendingByCategoryUseCase
   │     • SearchTransactionsUseCase → FilterTransactionsUseCase → group by day
   ▼
DashboardState / TransactionsState  (Equatable value)
   ▼
DashboardView / TransactionsView  (SwiftUI, pure function of state)
   │  user intents: select month, search, filter, delete, tap row, tap +
   └──────────────► back into the view model (and store, for deletes)
```

## Important Files Added

| Path | Purpose |
|---|---|
| `Core/Common/MonthKey.swift` | `yyyy-MM` month math (previous/next, current, future check). |
| `Domain/Model/CategorySpending.swift` | Derived per-category spend with fraction of total. |
| `Domain/Model/TransactionQuery.swift` | Search/filter/sort criteria + sort & type enums. |
| `Domain/UseCase/TransactionUseCases.swift` | Observe, delete, search, and filter use cases. |
| `Domain/UseCase/CalculateDashboardSummaryUseCase.swift` | Derives the monthly summary. |
| `Domain/UseCase/CalculateSpendingByCategoryUseCase.swift` | Derives the category breakdown. |
| `Core/DesignSystem/TransactionRow.swift` | Reusable transaction row. |
| `Core/DesignSystem/SummaryCard.swift` | Compact metric card. |
| `Core/DesignSystem/BalanceCard.swift` | Dashboard hero balance card. |
| `Core/DesignSystem/MonthSelector.swift` | Month stepper bound to a month key. |
| `Core/DesignSystem/CategoryChip.swift` | Category pill for filters/pickers. |
| `Feature/Dashboard/*` | `DashboardState`, `DashboardViewModel`, `DashboardView`, `SpendingByCategoryCard`. |
| `Feature/Transactions/*` | `TransactionsState`, `TransactionsViewModel`, `TransactionsView`, `TransactionFilterSheet`. |
| `SpendWiseTests/DashboardSummaryTests.swift`, `SpendingByCategoryTests.swift`, `TransactionFilterTests.swift` | Derivation and filtering tests. |

## Important Types Added

| Type | Kind | Responsibility | Layer |
|---|---|---|---|
| `DashboardViewModel` | `@Observable` class | Observe store, derive monthly summary | Feature/Dashboard |
| `TransactionsViewModel` | `@Observable` class | Observe store, search/filter/sort/group | Feature/Transactions |
| `DashboardState` / `TransactionsState` | struct | Equatable UI state | Feature |
| `CalculateDashboardSummaryUseCase` | struct | Pure monthly-summary derivation | Domain/UseCase |
| `CalculateSpendingByCategoryUseCase` | struct | Pure category breakdown | Domain/UseCase |
| `SearchTransactionsUseCase` / `FilterTransactionsUseCase` | struct | Pure query application | Domain/UseCase |
| `ObserveTransactionsUseCase` / `DeleteTransactionUseCase` | struct | Store observation / mutation | Domain/UseCase |
| `TransactionQuery` | struct | Search/filter/sort criteria | Domain/Model |
| `CategorySpending` | struct | Derived per-category spend | Domain/Model |

## Folder Structure Changes

No new top-level folders — Phase 3 fills in `Feature/Dashboard/` and `Feature/Transactions/`, and adds files under the existing `Domain/`, `Core/Common/`, and `Core/DesignSystem/` folders.

## Interview Notes

- **Q: How does deleting a transaction refresh both screens without a manual reload?**
  A: Both view models observe the transaction repository's `AsyncStream`. The delete writes to the store, which fires the shared `StoreNotifier`; every open stream re-emits, and each view model recomputes its state. One source of truth, no manual refresh.

- **Q: Why compute the dashboard summary instead of storing it?**
  A: Stored aggregates drift out of sync with the records they summarize. Deriving on demand from transactions guarantees correctness, and a pure `CalculateDashboardSummaryUseCase` makes that derivation unit-testable.

- **Q: Why create the view model in `.task` rather than the view's `init`?**
  A: The `@Environment` (the DI container) isn't available during `init`. Creating the model in `.task`, stored in `@State`, gives it the environment while keeping the view a value type.

- **Q: How is search kept separate from filtering?**
  A: `SearchTransactionsUseCase` handles free-text over title/note; `FilterTransactionsUseCase` handles structured filters and sorting. The view model composes them (search, then filter), each independently testable.

- **Q: Why does grouping depend on the sort order?**
  A: Grouping transactions by day only makes sense for date-based orders. For amount-based sorts the list is shown flat, so the amount ordering is preserved rather than broken up by day headers.

## Learning Checklist

- ✅ Build `@Observable` view models exposing `Equatable` state
- ✅ Observe SwiftData via `AsyncStream` in a view model
- ✅ Derive summaries with pure, testable use cases
- ✅ Compose search + filter + sort over a collection
- ✅ Group list data into dated sections
- ✅ Use `.searchable`, `.refreshable`, `.swipeActions`, and detent sheets
- ✅ Lazily construct view models from an injected environment
- □ Create/edit transactions with validation (Phase 4)
- □ Present Add/Edit as a sheet and Detail as a push (Phase 4)

## Future Improvements

- Phase 4 turns the `+` and row-tap destinations (currently placeholder routes) into a real Add/Edit form (as a sheet) and a Transaction Detail screen.
- The `remainingBudget` derivation here is reused by the dedicated Budgets screen in Phase 5, where per-category progress and over-budget warnings are added.
- The spending breakdown is intentionally a simple bar list; Phase 6 adds richer Swift Charts visuals on the Reports screen using the same `CalculateSpendingByCategoryUseCase`.
