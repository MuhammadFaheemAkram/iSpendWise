# Data Model

This document describes SpendWise's entities, how they relate, and the business
rules that govern them. Each entity exists in three forms — a `Codable` DTO
(wire format), a SwiftData `@Model` entity (storage), and a plain `Sendable`
domain struct (the app's vocabulary) — bridged by mappers. Amounts are always
`Decimal` (never `Double`) for exact money math.

## Entities

### Category

| Field | Type | Notes |
|---|---|---|
| `id` | `UUID` | unique |
| `name` | `String` | |
| `type` | `TransactionType` | `income` or `expense` |
| `iconName` | `String` | SF Symbol |
| `colorHex` | `String` | e.g. `#FF9500` |

A category's `type` constrains which transactions can use it (an expense
transaction picks from expense categories).

### Account

| Field | Type | Notes |
|---|---|---|
| `id` | `UUID` | unique |
| `name` | `String` | |
| `type` | `AccountType` | `cash`, `bank`, or `wallet` |
| `balance` | `Money` | **starting** balance only |

The live balance shown in the UI is *derived* (starting balance + net of the
account's transactions), not stored.

### Transaction

| Field | Type | Notes |
|---|---|---|
| `id` | `UUID` | unique |
| `title` | `String` | |
| `amount` | `Money` | `Decimal` + currency code |
| `type` | `TransactionType` | income / expense |
| `categoryId` | `UUID` | → Category |
| `accountId` | `UUID` | → Account |
| `date` | `Date` | |
| `note` | `String?` | optional |
| `createdAt` / `updatedAt` | `Date` | audit timestamps |

`signedAmount` returns the amount signed by type (+income / −expense) and is the
basis for all balance and net calculations.

### Budget

| Field | Type | Notes |
|---|---|---|
| `id` | `UUID` | unique |
| `categoryId` | `UUID` | → Category |
| `month` | `String` | `yyyy-MM` key |
| `limit` | `Money` | stored |
| `spent` | `Money` | **derived**, defaults to 0 from storage |

`spent` is computed from the month's expenses in that category; only `limit` is
persisted.

### RecurringTransaction

| Field | Type | Notes |
|---|---|---|
| `id` | `UUID` | unique |
| `title` | `String` | |
| `amount` | `Money` | |
| `type` | `TransactionType` | |
| `categoryId` / `accountId` | `UUID` | → Category / Account |
| `frequency` | `RecurrenceFrequency` | `weekly` or `monthly` |
| `startDate` | `Date` | first occurrence |
| `isEnabled` | `Bool` | paused when false |
| `note` | `String?` | optional |

Occurrences are *previewed* (computed from `startDate` + `frequency`), not
auto-posted, so actual transactions are always user-created.

## Relationships

Relationships are modeled by **`UUID` reference**, not SwiftData object
relationships:

```
Category (1) ───< Transaction (many)        via Transaction.categoryId
Account  (1) ───< Transaction (many)        via Transaction.accountId
Category (1) ───< Budget (many, ≤1 / month) via Budget.categoryId
Category (1) ───< RecurringTransaction      via RecurringTransaction.categoryId
Account  (1) ───< RecurringTransaction      via RecurringTransaction.accountId
```

This keeps the domain a flat graph of value types and makes seeding/mapping
deterministic. The trade-off — no database-enforced foreign keys — is handled by
business rules in use cases (below).

## Business rules

- **Money is `Decimal`.** All arithmetic stays on `Decimal`; `Double` is used
  only for chart plotting.
- **Derived, never stored.** Dashboard totals, budget `spent`, account balances,
  and reports are computed from transactions on demand.
- **Category `type` gates selection.** The add/edit forms only offer categories
  matching the selected transaction type.
- **Delete only if unused.** `DeleteCategoryUseCase` refuses to delete a category
  referenced by any transaction or budget; `DeleteAccountUseCase` refuses to
  delete an account referenced by any transaction. Both throw
  `AppError.validation` with a user-facing message.
- **One budget per category per month.** The "add budget" picker excludes
  categories already budgeted for the selected month.
- **Remaining budget** = Σ(month's budget limits) − Σ(month's expenses in
  budgeted categories).
- **Account balance** = starting balance + Σ(signed amounts of the account's
  transactions, across all time).
- **Validation on write.** A transaction requires a positive amount, a title,
  and a category and account; the amount is parsed from text to `Decimal` at
  save time.

## Seeding

On first launch (and on "Reset demo data"), `SeedDataUseCase` /
`ResetDemoDataUseCase` decode `Resources/finance_seed.json` through the fake
service and insert 8 categories, 3 accounts, 14 transactions, and 6 budgets.
Recurring transactions are not part of the seed.

## SwiftData → Core Data

Each `@Model` becomes a Core Data entity in an SQLite store managed by the
`ModelContainer` (an `NSPersistentContainer` under the hood). On disk the tables
appear with Core Data's `Z` prefix — `ZCATEGORYENTITY`, `ZACCOUNTENTITY`,
`ZTRANSACTIONENTITY`, `ZBUDGETENTITY`, `ZRECURRINGTRANSACTIONENTITY`.
