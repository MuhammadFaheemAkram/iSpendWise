# Learning Notes

A tour of the iOS and Swift concepts SpendWise demonstrates, with pointers to
where each is used. Read this alongside the per-phase summaries for the story of
how the app was built.

## SwiftUI & app structure

- **App lifecycle & scenes** — `@main struct SpendWiseApp: App` with a
  `WindowGroup`. The composition root and router are created as `@State` and
  injected once.
- **`TabView` + per-tab `NavigationStack`** — each tab owns its own navigation
  path so stacks are preserved independently (`RootView`).
- **Type-safe navigation** — a `Hashable` `Route` enum with
  `navigationDestination(for:)`, and a separate `SheetRoute` for modals.
- **`@Environment` injection** — dependencies (`AppEnvironment`) and navigation
  (`Router`) flow through the environment; sheets inherit it automatically.
- **State-driven views** — views render an `Equatable` state struct and send
  intents; they hold no business logic.

## Observation & state

- **Observation framework (`@Observable`)** — view models, `Router`,
  `SettingsStore`, and `AppEnvironment`. SwiftUI tracks exactly the properties a
  view reads, so re-renders are minimal.
- **`@Observable` + `didSet`** — `SettingsStore` uses *stored* properties (not
  computed) so they're observable, persisting to `UserDefaults` in `didSet`.
  Computed properties would not be tracked.
- **`@Bindable`** — derives SwiftUI bindings from an `@Observable` object (the
  settings form).
- **`@State` lazy view models** — created in `.task` from the injected
  environment, since `@Environment` isn't available in `init`.

## Concurrency (Swift 6)

- **Strict concurrency** — Swift 6 language mode with
  `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`.
- **`@MainActor`** — UI-facing types and SwiftData repositories (a
  `ModelContext` isn't `Sendable`).
- **`Sendable`** — shared value types (`Money`, domain models, DTOs).
- **`async/await`** — the fake service, seeding, notification authorization, and
  reset-demo-data.
- **`AsyncStream`** — repositories expose store observation as an async
  sequence; view models `for await` over it.
- **`Task` & cancellation** — `.task` starts observation and cancels it when the
  view disappears; the stream's `onTermination` unsubscribes from the notifier.

## Persistence

- **SwiftData** — `@Model`, `@Attribute(.unique)`, `Schema`,
  `ModelConfiguration`, `ModelContainer`, `ModelContext`.
- **Querying** — `FetchDescriptor`, `#Predicate`, `SortDescriptor`.
- **In-memory store** — `isStoredInMemoryOnly` for tests.
- **SwiftData ↔ Core Data** — the Swift layer over Core Data's engine (see
  `DATA_MODEL.md`).
- **`@AppStorage`/`UserDefaults`** — behind a settings store; views never touch
  `UserDefaults` directly.

## Domain & architecture patterns

- **Layered, unidirectional** — Feature → Domain → Data → Core.
- **Repository pattern** — protocols in the domain, SwiftData implementations in
  data.
- **Use cases** — pure derivations and single-responsibility operations that
  hold the business logic and are easy to test.
- **DTO / entity / domain separation** — three representations bridged by
  mappers.
- **Dependency injection** — a single composition root (`AppEnvironment`).
- **Derived state** — aggregates computed on demand, never stored.

## Values & formatting

- **`Decimal` for money** — exact base-10 arithmetic; a `Money` value type wraps
  amount + currency code and formats via `.currency(code:)`.
- **`Codable`** — DTOs with `JSONDecoder` and `.iso8601` date decoding.
- **Date math** — `Calendar` for month keys and recurrence stepping.

## UI building blocks

- **Design system** — a `Theme` token namespace (colors, spacing, radii,
  typography) and reusable components (`SpendButton`, cards, rows, pickers,
  state views).
- **Light/dark & Dynamic Type** — semantic colors adapt automatically;
  `preferredColorScheme` reacts to the settings store.
- **Lists** — `.searchable`, `.swipeActions`, sections, `.refreshable`.
- **Forms & input** — `Form`, `Picker` (segmented, menu, optional tags),
  `DatePicker`, decimal-pad text fields, inline validation errors.
- **Modals & dialogs** — `.sheet(item:)`, `.confirmationDialog`, `.alert`,
  `.presentationDetents`.
- **Feedback & sharing** — `.sensoryFeedback`, `ShareLink`.
- **`LazyVGrid`** — icon and color pickers.

## Swift Charts

- **`BarMark`** — grouped income-vs-expense via `foregroundStyle(by:)` +
  `position(by:)` + `chartForegroundStyleScale`.
- **`LineMark` + `PointMark`** — a net trend with Catmull-Rom interpolation.
- **`SectorMark`** — a spending-by-category donut (`innerRadius`,
  `angularInset`).

## Notifications

- **`UserNotifications`** — authorization requests and
  `UNCalendarNotificationTrigger` reminders, behind an injectable
  `RecurringReminderScheduling` protocol (with a no-op for previews/tests).
- **Background note** — auto-posting recurring transactions would use
  `BGTaskScheduler` with background entitlements (documented as future work).

## Testing

- **Swift Testing** — `@Test`, `@Suite`, `#expect`, async tests.
- **Protocol fakes + in-memory store** — deterministic, isolated tests of use
  cases, stores, and view models.
