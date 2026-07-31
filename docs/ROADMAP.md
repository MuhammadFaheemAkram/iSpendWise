# Roadmap

## Completed

SpendWise was built in seven strict phases, each with its own summary doc and a
single commit.

| Phase | Focus | Summary |
|---|---|---|
| 1 ✅ | Foundation — config, architecture skeleton, design system, navigation, DI, tab shell | [PHASE_1](PHASE_1_SUMMARY.md) |
| 2 ✅ | Data models, SwiftData store, fake API + demo data | [PHASE_2](PHASE_2_SUMMARY.md) |
| 3 ✅ | Dashboard + Transactions | [PHASE_3](PHASE_3_SUMMARY.md) |
| 4 ✅ | Add / Edit / Delete transaction flow | [PHASE_4](PHASE_4_SUMMARY.md) |
| 5 ✅ | Budgets, Categories, Accounts | [PHASE_5](PHASE_5_SUMMARY.md) |
| 6 ✅ | Reports, Recurring, Settings | [PHASE_6](PHASE_6_SUMMARY.md) |
| 7 ✅ | Documentation & CI | — |

## Possible future work

These are deliberately out of scope for the reference build but are natural next
steps:

- **Background posting of recurring transactions** via `BGTaskScheduler` (needs
  background-mode entitlements), turning previewed occurrences into real
  transactions automatically.
- **Currency conversion** — today, changing the currency applies to new entries
  and derived summaries; a full solution would convert or re-tag existing
  amounts with stored FX rates.
- **Reports enhancements** — arbitrary date ranges (not just months), and PDF/CSV
  export in addition to the current text share.
- **iCloud sync** via SwiftData's CloudKit integration, so data follows the user
  across devices.
- **Budget rollover** — carry an unused budget into the next month, or copy last
  month's budgets forward.
- **Search & filter on more screens** — e.g. filtering budgets or accounts.
- **Widgets & App Intents** — a home-screen balance widget and "add transaction"
  shortcut.
- **Accessibility & localization passes** — audit VoiceOver labels and extract
  user-facing strings for translation.
- **Real backend** — swap `FakeFinanceService` for a `URLSession` implementation
  behind the existing `FinanceService` protocol, with SwiftData as the offline
  cache.
