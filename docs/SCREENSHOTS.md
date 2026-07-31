# Screenshots

Drop PNGs into a `screenshots/` folder at the repo root using the file names
below, and they'll render here. Captured on an iPhone 17 simulator (iOS 17+)
with the default demo data seeded.

> To capture from a booted simulator:
> ```bash
> xcrun simctl io booted screenshot screenshots/dashboard.png
> ```

## Dashboard

Monthly balance hero card, income/expense/budget-left summaries, spending-by-
category bars, and recent transactions with a month selector.

![Dashboard](../screenshots/dashboard.png)

## Transactions

Date-grouped, searchable list with filter/sort and swipe-to-delete.

![Transactions](../screenshots/transactions.png)

## Add / Edit Transaction

The validated form sheet — amount field, income/expense selector, category and
account pickers, date, and notes.

![Add Transaction](../screenshots/add_transaction.png)

## Transaction Detail

Full details with created/updated timestamps, Edit, and a confirmation-guarded
Delete.

![Transaction Detail](../screenshots/transaction_detail.png)

## Budgets

Per-category progress cards with an over-budget warning state.

![Budgets](../screenshots/budgets.png)

## Categories & Accounts

Category management (icon + color) and accounts with derived balances.

![Categories](../screenshots/categories.png)
![Accounts](../screenshots/accounts.png)

## Reports

Swift Charts: income-vs-expense bars, a net trend line, and a spending donut,
plus headline stats and a shareable summary.

![Reports — charts](../screenshots/reports_bars.png)
![Reports — donut](../screenshots/reports_donut.png)

## Recurring

Weekly/monthly templates with upcoming-occurrence previews and enable/disable.

![Recurring](../screenshots/recurring.png)

## Settings

Appearance (light/dark/system), currency, month start, reminders, management
links, and reset/clear data.

![Settings — light](../screenshots/settings_light.png)
![Settings — dark](../screenshots/settings_dark.png)
