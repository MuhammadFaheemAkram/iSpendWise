# Changelog

All notable changes to this project are documented here. The format is based on
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the project aims
to follow [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] — 2026-07-31

First complete release, built across seven phases.

### Added

- **Foundation** — Swift 6 / iOS 17 project setup, layered architecture, design
  system, type-safe navigation (`Route`/`SheetRoute` + `Router`), and a
  five-tab shell with dependency injection via `AppEnvironment`.
- **Data layer** — domain models, `Codable` DTOs, SwiftData `@Model` entities,
  mappers, repositories (protocols + SwiftData implementations exposing
  `AsyncStream`), a fake finance service with bundled seed JSON, and
  seed-on-first-launch.
- **Dashboard** — derived monthly summary (balance, income, expense, remaining
  budget), spending-by-category, recent transactions, month selector, and
  pull-to-refresh.
- **Transactions** — date-grouped list with search, filter, sort, and
  swipe-to-delete.
- **Add / Edit / Delete** — a validated transaction form presented as a sheet
  (add and edit), plus a detail screen with a confirmation-guarded delete.
- **Budgets, Categories, Accounts** — full CRUD, derived budget progress with
  over-budget warnings, derived account balances, and delete-only-if-unused
  rules.
- **Reports** — income-vs-expense bars, a net trend line, and a spending
  donut via Swift Charts, with a shareable text summary.
- **Recurring transactions** — weekly/monthly templates with upcoming-occurrence
  previews and optional local-notification reminders.
- **Settings** — reactive appearance, currency, month start day, notifications,
  and reset/clear-data actions.
- **Docs & CI** — full open-source documentation set and a GitHub Actions
  workflow that builds and tests on a macOS runner.

[1.0.0]: https://github.com/BitFuse/SpendWise/releases/tag/v1.0.0
