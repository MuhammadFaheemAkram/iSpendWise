# Phase 5 — Budgets + Categories + Accounts

## Phase Goal

Phase 5 rounds out the app's "setup" data: the **budgets** you track spending against, the **categories** you file transactions under, and the **accounts** money lives in. Two of these screens showcase the app's core principle again — budget progress and account balances are **derived** from transactions, never stored.

The problem this solves: users need to configure their own categories and accounts and set spending limits, and they need to see, at a glance, how they're tracking against those limits and what each account is worth. It also introduces referential-integrity rules — you can't delete a category or account that's still in use.

## What Was Implemented

- **Budgets** (`BudgetsView`) — a month selector, a spent-vs-budgeted summary, per-category progress cards with an over-budget warning state, and add/edit/delete. Progress is derived from transactions.
- **Categories** (`CategoriesView`) — grouped by type, with icon + color selection, add/edit via a sheet, and delete-only-if-unused.
- **Accounts** (`AccountsView`) — cash/bank/wallet with **derived** live balances and a running total, plus add/edit/delete-if-unused.
- **"More" menu** — the Budgets toolbar links to Categories and Accounts (their home until Settings arrives in Phase 6).
- **Derivation use cases** — `CalculateBudgetProgressUseCase` and `CalculateAccountBalanceUseCase`.
- **CRUD use cases** — observe/add/update/delete for categories, accounts, and budgets, with `DeleteCategoryUseCase` and `DeleteAccountUseCase` enforcing the in-use rules.
- **Design-system components** — `BudgetProgressCard`, `IconPickerGrid`, `ColorPickerGrid`, and the `CategoryStyle` icon/color catalog.
- **Tests** — 10 new Swift Testing cases covering budget progress, account balance, and both deletion rules (55 total).

## iOS / Swift Concepts Demonstrated

- **Derived aggregates** — budget progress and account balances computed on demand from transactions via pure use cases.
- **Business rules in use cases** — deletion guarded by cross-repository checks (`DeleteCategoryUseCase` inspects transactions *and* budgets) rather than in the UI.
- **Locally-presented editor sheets** — each management screen owns its own `.sheet(item:)` with an `Identifiable` mode enum, since add/edit is triggered only from within that screen (contrast with the app-wide transaction sheet on the `Router`).
- **Reactive cross-entity updates** — the accounts screen observes the account stream, which the shared `StoreNotifier` re-emits on *any* write, so balances refresh when transactions change.
- **Reusable pickers** — `LazyVGrid`-based icon and color selectors.
- **`Menu` toolbar item** — the "More" menu for secondary navigation.

## Data Flow (this phase)

```
SwiftData store
   │ observe budgets / accounts / categories (AsyncStream, re-emits on any write)
   ▼
BudgetsViewModel / AccountsViewModel / CategoriesViewModel  (@Observable)
   │ fetch transactions + categories, then run pure use cases
   │    • CalculateBudgetProgressUseCase  → [BudgetProgress]
   │    • CalculateAccountBalanceUseCase  → [AccountBalance]
   ▼
Views render cards/rows; edits go back through Add/Update/Delete use cases → store
Delete → DeleteCategory/DeleteAccountUseCase checks references → throws AppError.validation if in use
```

## Important Files Added

| Path | Purpose |
|---|---|
| `Domain/Model/BudgetProgress.swift` | Budget + derived spent/remaining/over-budget. |
| `Domain/Model/AccountBalance.swift` | Account + derived live balance. |
| `Domain/UseCase/CategoryUseCases.swift` | Observe/add/update + delete-if-unused. |
| `Domain/UseCase/AccountUseCases.swift` | CRUD, delete-if-unused, balance derivation. |
| `Domain/UseCase/BudgetUseCases.swift` | CRUD + progress derivation. |
| `Core/DesignSystem/BudgetProgressCard.swift` | Progress card with over-budget state. |
| `Core/DesignSystem/CategoryStyle.swift` | Icon/color catalog + picker grids. |
| `Feature/Budgets/*` | `BudgetsViewModel`, `BudgetsView`, `BudgetEditorView`. |
| `Feature/Categories/*` | `CategoriesViewModel`, `CategoriesView`, `CategoryEditorView`. |
| `Feature/Accounts/*` | `AccountsViewModel`, `AccountsView`, `AccountEditorView`. |
| `SpendWiseTests/BudgetProgressTests.swift`, `AccountBalanceTests.swift`, `DeletionRulesTests.swift` | Derivation + rule tests. |

## Important Types Added

| Type | Kind | Responsibility | Layer |
|---|---|---|---|
| `BudgetProgress` / `AccountBalance` | struct | Derived budget/account view data | Domain/Model |
| `CalculateBudgetProgressUseCase` | struct | Pure budget-progress derivation | Domain/UseCase |
| `CalculateAccountBalanceUseCase` | struct | Pure balance derivation | Domain/UseCase |
| `DeleteCategoryUseCase` / `DeleteAccountUseCase` | struct | Delete with in-use guards | Domain/UseCase |
| `BudgetsViewModel` / `CategoriesViewModel` / `AccountsViewModel` | `@Observable` class | Observe + CRUD per feature | Feature |
| `BudgetProgressCard` | View | Progress + over-budget UI | Core/DesignSystem |

## Folder Structure Changes

New folders: `Feature/Categories/` and `Feature/Accounts/` (and `Feature/Budgets/` gained its view model + editor). No new top-level layers.

## Interview Notes

- **Q: Where do the "can't delete if in use" rules live, and why?**
  A: In `DeleteCategoryUseCase` / `DeleteAccountUseCase`, which check the transaction (and budget) repositories before deleting and throw `AppError.validation` otherwise. Putting the rule in a use case keeps it enforced regardless of which screen calls it, and makes it unit-testable.

- **Q: How are account balances kept correct as transactions change?**
  A: They're never stored. `CalculateAccountBalanceUseCase` sums each account's signed transactions onto its starting balance. The screen observes the account stream, which re-emits on any write, so a new transaction updates the balance immediately.

- **Q: Why present these editors as local sheets rather than through the Router?**
  A: Add/edit for a category, account, or budget is only ever launched from that feature's own screen, so a local `.sheet(item:)` keeps the flow self-contained. The transaction sheet is on the Router because it's launched from multiple places (Dashboard, Transactions, Detail).

- **Q: How does the over-budget state get computed?**
  A: `BudgetProgress.isOverBudget` compares derived `spent` to the stored `limit`; the card switches to a red tint and shows an "Over" label with the negative remaining amount.

- **Q: Why is the "add budget" category list filtered?**
  A: A category can have at most one budget per month, so the picker excludes categories already budgeted that month — preventing duplicates by construction rather than validation after the fact.

## Learning Checklist

- ✅ Derive budget progress and account balances from transactions
- ✅ Enforce referential-integrity rules in use cases
- ✅ Build reusable icon/color picker grids
- ✅ Present feature-local editor sheets with an `Identifiable` mode
- ✅ Surface blocked-delete errors with an alert
- ✅ Add a `Menu`-based "More" navigation entry
- □ Reports with Swift Charts, Recurring, and Settings (Phase 6)

## Future Improvements

- Categories and Accounts currently live behind the Budgets "More" menu; Phase 6 also links them from Settings.
- Reports (Phase 6) reuse `CalculateSpendingByCategoryUseCase` and add income-vs-expense and trend charts with Swift Charts.
- A future polish pass could let a budget roll over month-to-month or copy last month's budgets.
