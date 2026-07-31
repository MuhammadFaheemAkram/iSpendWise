# Testing

SpendWise uses **Swift Testing** (`@Test`, `#expect`, `#require`) with
protocol-based fakes and an in-memory `ModelContainer`. Tests are fast,
deterministic, and isolated — each store test spins up its own in-memory
database.

## Running

In Xcode: **⌘U**. From the command line:

```bash
xcodebuild test -project SpendWise.xcodeproj -scheme SpendWise \
  -destination 'platform=iOS Simulator,name=iPhone 17'
```

## Philosophy

- **Test the logic, not the framework.** Pure use cases (derivations, filtering,
  validation, recurrence math) are the primary targets — they hold the behavior
  that matters and need no UI.
- **Real store, in memory.** Store and view-model tests run against a genuine
  SwiftData `ModelContainer` configured with `isStoredInMemoryOnly: true`, so
  persistence behavior is exercised without touching disk.
- **Fakes over mocks.** The `FakeFinanceService` (bundled JSON + optional error
  toggle) and a `NoopReminderScheduler` stand in for external systems.

## Fixtures

`SpendWiseTests/TestSupport.swift` provides:

- `TestStore` — a fresh in-memory container wired to all five repositories.
- `Sample` — factory helpers for categories, accounts, transactions, and
  budgets.

> Note: the domain type `Category` collides with `Testing.Category`, so tests
> refer to it as `SpendWise.Category` where needed.

## Coverage (66 tests, 15 suites)

| Area | What's verified |
|---|---|
| **Money** | zero, exact `Decimal` arithmetic, formatting |
| **Mappers** | DTO→domain and entity↔domain round trips |
| **Fake service** | seed decoding, counts, seed integrity, error toggle |
| **SwiftData stores** | insert/fetch/update/delete, filter by type/category, sort, observation |
| **Seeding** | populates all stores; idempotent |
| **Dashboard summary** | totals, remaining budget, top category, recent, empty month |
| **Spending by category** | breakdown, fractions, income excluded |
| **Transaction query** | search (title/note), filters (type/category/account/date), all sort orders |
| **Add/Edit view model** | validation (title/amount/category/account), add, in-place edit, type→category reset, amount parsing |
| **Budget progress** | spent derivation, over-budget flag, remaining |
| **Account balance** | starting balance + signed net |
| **Deletion rules** | category/account delete blocked when in use |
| **Reports** | income-vs-expense, monthly report composition, trend length, empty month |
| **Recurring** | weekly/monthly occurrence math, future start, store CRUD, toggle |
| **Settings & data** | preference persistence, clear-all, reset-demo |

## Adding tests

- Put pure use-case tests in a focused `@Suite`; drive them with `Sample`
  fixtures and assert with `#expect`.
- For store or view-model behavior, create a `TestStore` (or
  `AppEnvironment.preview()`), seed what you need through the repositories, and
  assert the resulting state.
- Keep tests independent — never rely on ordering or shared mutable state.
