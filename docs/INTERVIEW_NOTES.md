# Interview Notes

Q&A tailored to SpendWise — the kinds of questions this codebase prepares you to
answer, with concise answers grounded in the actual implementation.

## Architecture

**Q: Walk me through the architecture.**
A: Four layers — Feature (SwiftUI views + `@Observable` view models over
`Equatable` state), Domain (framework-free models, repository protocols, use
cases), Data (mappers + SwiftData repository implementations), and Core
(infrastructure). `AppEnvironment` is the composition root that wires concrete
implementations and injects them via `@Environment`. Data flows one way: view →
view model → use case → repository → SwiftData, and back up via an `AsyncStream`.

**Q: How do you keep the UI in sync with the database?**
A: Repositories expose `observeAll() -> AsyncStream`. A single shared
`StoreNotifier` fires after every write, so every open stream re-emits and all
observing view models recompute. One write refreshes every derived screen with
no manual reload.

**Q: Why not use `@Query` directly in views?**
A: `@Query` couples views to SwiftData and scatters query logic across the UI.
Observing through repositories keeps SwiftData behind a protocol, keeps views
testable and framework-agnostic, and lets use cases own derivations.

**Q: Why three model types (DTO, entity, domain)?**
A: They change for different reasons — DTOs track the API, entities track the
database, domain models are the app's stable vocabulary. Mappers isolate each,
so a JSON or schema change never ripples into features.

## Data & correctness

**Q: Why `Decimal` instead of `Double` for money?**
A: Binary floating point can't represent decimal fractions exactly, causing
rounding drift. `Decimal` is base-10 exact. A test asserts `0.1 + 0.2 == 0.3`.
`Double` appears only for chart plotting.

**Q: Dashboard totals and balances — stored or computed?**
A: Computed. Pure use cases derive them from transactions on demand, so they
can't drift out of sync, and the pure functions are easy to unit-test.

**Q: How do you prevent deleting a category that's in use?**
A: `DeleteCategoryUseCase` checks the transaction and budget repositories first
and throws `AppError.validation` if referenced; the view model surfaces the
message. The rule lives in the use case so it's enforced everywhere and tested
in isolation.

## SwiftUI & state

**Q: `@Observable` vs `ObservableObject`?**
A: The Observation framework (iOS 17+) tracks per-property access, so views
re-render only for the properties they actually read — less boilerplate (no
`@Published`) and better performance than the Combine-based `ObservableObject`.

**Q: You made `SettingsStore` use stored properties with `didSet`. Why did the
computed version not work?**
A: `@Observable` only tracks stored properties. The original computed accessors
over `UserDefaults` weren't observable, so changing the theme didn't re-render
anything. Stored properties that persist in `didSet` are both observable and
saved.

**Q: Where do you create view models, and why in `.task`?**
A: `@Environment` (the DI container) isn't available during a view's `init`.
Views hold the model as `@State` and construct it in `.task`, then start
observation there.

## Concurrency

**Q: Why are repositories `@MainActor`?**
A: A SwiftData `ModelContext` isn't `Sendable` and must be used on one actor.
Pinning repositories to the main actor makes access safe under Swift 6 strict
concurrency and matches the `@MainActor` view models that consume them.

**Q: How does observation avoid leaks?**
A: `.task` cancels when the view disappears, ending the `for await`. The
`AsyncStream`'s `onTermination` unsubscribes from the `StoreNotifier`.

## Navigation

**Q: Sheet vs push — how do you decide, and how is it type-safe?**
A: Self-contained, cancellable tasks (add/edit) are sheets; browsing hierarchy
(detail) is a push. A `Route` enum drives `navigationDestination`; a `SheetRoute`
enum drives `.sheet(item:)`. Add/edit lives on the `Router` because it's
launched from multiple screens; feature-local editors use a local sheet.

## Features

**Q: How do the report charts work?**
A: A `GenerateMonthlyReportUseCase` derives totals, a category breakdown, the
top category, the highest transaction, and a trailing 6-month trend. Swift Charts
renders grouped `BarMark`s (income vs expense), a `LineMark`+`PointMark` net
trend, and a `SectorMark` donut.

**Q: Are recurring transactions posted automatically?**
A: No — occurrences are previewed from start date + frequency and can trigger a
local reminder. Auto-posting in the background would need `BGTaskScheduler` with
background entitlements; keeping actuals user-created preserves SwiftData as the
single source of truth.

## Testing

**Q: How do you test persistence without hitting disk?**
A: `PersistenceController.makeContainer(inMemory: true)` gives each test an
isolated in-memory `ModelContainer`; `TestStore` wires the repositories to it.
Use cases and view models are tested with these plus protocol fakes.

**Q: What's the highest-value thing you test?**
A: The pure derivation and validation use cases — that's where the behavior
users care about lives (correct totals, budget progress, filtering, form
validation), and they're fast and deterministic to test.
