# Phase 4 — Add / Edit / Delete Transaction

## Phase Goal

Phases 3 gave us read-only screens. Phase 4 closes the loop by letting users **create, edit, and delete** transactions — the core write path of the app. It also introduces the app's two modal patterns: a form presented as a **sheet** (add/edit) and a **pushed** detail screen.

The problem this solves: a finance tracker is only useful if you can record and correct entries. Doing this well means validating input before it reaches the store, reusing one form for both "add" and "edit", and making every other screen update the instant something changes — all without the form knowing anything about SwiftData.

## What Was Implemented

- **Add / Edit form** (`AddEditTransactionView`) presented as a sheet, with a prominent amount field, income/expense selector, title, type-filtered category picker, account picker, date picker, and notes. One view handles both add and edit.
- **Validation** — amount > 0, title required, category and account required, with inline per-field errors surfaced live.
- **Success dismiss effect** — a success sensory-feedback haptic fires on save and the sheet dismisses.
- **Transaction Detail** (`TransactionDetailView`) — full details, category/account, created & updated timestamps, an Edit action (reopens the form), and a Delete action behind a confirmation dialog. It observes the store, so it updates after an edit and pops itself if the transaction is deleted.
- **Navigation rewiring** — a new `SheetRoute` on the `Router` drives add/edit as sheets from anywhere; the transaction-detail `Route` now resolves to the real detail screen.
- **Use cases** — `AddTransactionUseCase`, `UpdateTransactionUseCase`, `GetTransactionDetailUseCase`.
- **Design-system components** — `SpendTextField` (labeled field with inline error) and `AmountField` (large currency entry).
- **Tests** — 7 new Swift Testing cases covering validation, add, in-place edit, type→category reset, and amount parsing (45 total).

## iOS / Swift Concepts Demonstrated

- **Sheets vs. pushes** — a type-safe `SheetRoute` presented with `.sheet(item:)` at the app root, alongside `NavigationStack` pushes for detail.
- **One view model, two modes** — `AddEditTransactionViewModel` switches to edit when given an id, preserving `id` and `createdAt` while bumping `updatedAt`.
- **Form validation** — raw `String` amount input parsed to `Decimal`, per-field error state cleared as the user types.
- **`@Environment(\.dismiss)`** — dismissing both sheets and pushed screens.
- **`.confirmationDialog`** — a destructive delete confirmation.
- **`.sensoryFeedback`** — a success haptic as the on-save effect.
- **Live-updating detail** — observing the store so an edit reflects immediately and a delete auto-pops the screen.

## Data Flow (this phase)

```
Add / Edit (sheet)
   AddEditTransactionView → AddEditTransactionViewModel
       validate() → parse amount, check required fields (inline errors)
       save() → AddTransactionUseCase / UpdateTransactionUseCase → TransactionRepository → SwiftData
                                                                          │
                                    StoreNotifier re-emits ──────────────┘
                                    ▼
   Dashboard, Transactions, and Detail (all observing) refresh automatically

Detail (push)
   TransactionDetailView → TransactionDetailViewModel.observe()
       resolves transaction + category + account by id
       delete() → DeleteTransactionUseCase → store → stream re-emits → isMissing → view pops
```

## Important Files Added

| Path | Purpose |
|---|---|
| `Domain/UseCase/EditTransactionUseCases.swift` | Add / update / get-detail use cases. |
| `Core/DesignSystem/SpendTextField.swift` | Labeled text field with inline error. |
| `Core/DesignSystem/AmountField.swift` | Large currency amount input. |
| `Feature/AddTransaction/AddTransactionState.swift` | Editable form state + validation fields. |
| `Feature/AddTransaction/AddEditTransactionViewModel.swift` | Loads pickers, validates, saves (add or edit). |
| `Feature/AddTransaction/AddEditTransactionView.swift` | The form sheet UI. |
| `Feature/TransactionDetail/TransactionDetailViewModel.swift` | Observes and resolves one transaction; delete. |
| `Feature/TransactionDetail/TransactionDetailView.swift` | Detail UI with edit/delete. |
| `SpendWiseTests/AddEditTransactionViewModelTests.swift` | Validation, save, edit, and parsing tests. |

## Important Types Added

| Type | Kind | Responsibility | Layer |
|---|---|---|---|
| `AddEditTransactionViewModel` | `@Observable` class | Load pickers, validate, persist add/edit | Feature/AddTransaction |
| `AddTransactionState` | struct | Editable form + error state | Feature/AddTransaction |
| `TransactionDetailViewModel` | `@Observable` class | Observe/resolve one transaction; delete | Feature/TransactionDetail |
| `AddTransactionUseCase` / `UpdateTransactionUseCase` / `GetTransactionDetailUseCase` | struct | Write / read a single transaction | Domain/UseCase |
| `SheetRoute` | enum | Type-safe modal destinations | Core/Navigation |
| `SpendTextField` / `AmountField` | View | Reusable form inputs | Core/DesignSystem |

## Folder Structure Changes

New folders: `Feature/AddTransaction/` and `Feature/TransactionDetail/`. The `Route` enum was split — modal add/edit moved to a new `SheetRoute`, leaving `Route` for pushed destinations.

## Interview Notes

- **Q: Why is add/edit a sheet but detail a push?**
  A: Add/edit is a self-contained, cancellable task — a sheet communicates "finish or dismiss." Detail is part of the browsing hierarchy, so it pushes and supports back navigation. Modeling both with type-safe routes keeps the intent explicit.

- **Q: How does one view model serve both add and edit?**
  A: It takes an optional id. With an id it loads the existing transaction and, on save, rebuilds it preserving `id`/`createdAt` and updating `updatedAt`; without one it creates a fresh transaction. The UI only differs by title.

- **Q: Where does validation live, and why there?**
  A: In the view model, as a pure `validate()` that parses the amount and sets per-field errors. That keeps the view declarative and makes validation unit-testable without any UI.

- **Q: How does the detail screen know to close after a delete?**
  A: It observes the transaction stream. When the deleted transaction no longer appears, the view model flags `isMissing` and the view calls `dismiss()` — the same mechanism that lets an edit update the detail live.

- **Q: Why keep the amount as a `String` in state?**
  A: Text fields edit strings; parsing to `Decimal` only at save time avoids fighting the keyboard, supports partial input, and centralizes number handling (including separator normalization) in one testable place.

## Learning Checklist

- ✅ Present a type-safe sheet with `.sheet(item:)`
- ✅ Reuse one form/view model for add and edit
- ✅ Validate form input with inline, per-field errors
- ✅ Parse user text to `Decimal` safely
- ✅ Confirm destructive actions with `.confirmationDialog`
- ✅ Add an on-save effect with `.sensoryFeedback`
- ✅ Keep a detail screen live via store observation
- □ Budgets, Categories, Accounts CRUD (Phase 5)

## Future Improvements

- The category/account pickers will grow "add new" affordances once Categories and Accounts management lands in Phase 5.
- Editing a category or account (Phase 5) will flow through the same observation, so open detail/form screens stay consistent automatically.
- The delete path could gain undo (a snackbar with a grace period) in a later polish pass.
