# Phase 1 — Foundation

## Phase Goal

Phase 1 establishes the **skeleton** every later feature hangs off of. Before writing any finance logic, we set up the project configuration, the layered folder structure, a shared design system, type-safe navigation, and a dependency-injection composition root — then prove it all works by running a five-tab app shell.

The problem this solves: on real teams, jumping straight into features produces inconsistent navigation, duplicated styling, and view models that reach directly for singletons. Doing the foundation first means every feature added later plugs into the same conventions. In iOS architecture terms, this phase creates the *app shell* and the *seams* (protocols, environment injection, routing) that keep the codebase testable and modular.

## What Was Implemented

- **Project configuration** — deployment target set to **iOS 17.0**, **Swift 6 language mode** enabled (strict concurrency), default actor isolation on `@MainActor`.
- **Layered folder structure** — `App`, `Core` (Common, DesignSystem, Storage, Navigation), `DI`, and `Feature/*`.
- **Design-system base** — `Theme` tokens (colors, spacing, radii, typography) plus reusable components: `SpendButton`, `CardContainer`, `LoadingView`, `EmptyStateView`, `ErrorView`, `PlaceholderView`, and a `Color(hex:)` helper.
- **Common utilities** — `AppError` (single user-facing error type), `Money` (Decimal-based, `Sendable` value type with formatting), and `Date` month-key helpers.
- **Navigation** — a type-safe `Route` enum, a `Tab` enum, and an `@Observable` `Router` that owns per-tab navigation paths.
- **Dependency injection** — `AppEnvironment` composition root wiring a `SettingsStore`, exposed through SwiftUI's `@Environment`.
- **Settings store** — `SettingsStore` wrapping `UserDefaults` (appearance, currency, month start day, notifications) so views never touch `UserDefaults` directly.
- **App shell** — `RootView` renders a `TabView` with five tabs (Dashboard, Transactions, Budgets, Reports, Settings), each in its own `NavigationStack` registered for `Route` destinations. Feature roots are placeholders.
- **Docs** — this summary and a full `README.md`.

## iOS / Swift Concepts Demonstrated

- **`@Observable` (Observation framework)** — `Router`, `SettingsStore`, and `AppEnvironment` are observable reference types; SwiftUI re-renders automatically when their properties change. This replaces the older `ObservableObject` / `@Published` pattern.
- **`@Environment` injection of observable objects** — the composition root and router are injected once at the app root and read anywhere with `@Environment(Router.self)`.
- **Swift 6 concurrency** — `@MainActor` isolation on UI-facing types and `Sendable` conformance on the `Money` value type; the project builds under Swift 6's strict concurrency checking.
- **Type-safe navigation** — an enum-driven `Route` with `navigationDestination(for:)` instead of stringly-typed navigation.
- **`@AppStorage` / `UserDefaults` behind a store** — preference access is centralized rather than scattered through views.
- **Design tokens & composable views** — a namespaced `Theme` and small reusable components using `@ViewBuilder`.

## Data Flow (this phase)

The data pipeline is not wired up yet, but the navigation and DI flow is:

```
SpendWiseApp
   ├─ creates AppEnvironment (→ SettingsStore) and Router
   └─ injects both via .environment(...)
        │
        ▼
     RootView (TabView)
        └─ per Tab → NavigationStack(path: router.path(for: tab))
              ├─ root screen (DashboardView, TransactionsView, …)
              └─ .navigationDestination(for: Route.self) → pushed detail screens
```

## Important Files Added

| Path | Purpose |
|---|---|
| `App/SpendWiseApp.swift` | App entry point; builds the composition root and injects environment. |
| `App/RootView.swift` | Root `TabView`; per-tab `NavigationStack` + route destinations. |
| `Core/Common/AppError.swift` | Single user-facing error type with display messages. |
| `Core/Common/Money.swift` | Decimal-based, `Sendable` monetary value type with formatting. |
| `Core/Common/Date+Extensions.swift` | Month-key and display-label helpers for dates. |
| `Core/DesignSystem/Theme.swift` | Color, spacing, radius, and typography tokens. |
| `Core/DesignSystem/Color+Hex.swift` | Hex-string → `Color` initializer (for category colors). |
| `Core/DesignSystem/SpendButton.swift` | Standard primary/secondary button. |
| `Core/DesignSystem/CardContainer.swift` | Rounded surface used to build cards. |
| `Core/DesignSystem/StateViews.swift` | `LoadingView`, `EmptyStateView`, `ErrorView`. |
| `Core/DesignSystem/PlaceholderView.swift` | "Coming soon" screen for foundation-phase routes. |
| `Core/Storage/SettingsStore.swift` | `UserDefaults`-backed observable preferences store. |
| `Core/Navigation/Route.swift` | `Tab` and type-safe `Route` enums. |
| `Core/Navigation/Router.swift` | `@Observable` per-tab navigation state. |
| `DI/AppEnvironment.swift` | Composition root; wires dependencies for injection. |
| `Feature/*/*.swift` | Five placeholder tab-root screens. |

## Important Types Added

| Type | Kind | Responsibility | Why it lives here |
|---|---|---|---|
| `AppEnvironment` | `@Observable` class | Composition root; owns and vends dependencies | `DI` — the single place implementations are chosen |
| `Router` | `@Observable` class | Holds per-tab navigation paths and push/pop intents | `Core/Navigation` — shared UI infrastructure |
| `SettingsStore` | `@Observable` class | Reads/writes preferences via `UserDefaults` | `Core/Storage` — keeps `UserDefaults` out of views |
| `Route` / `Tab` | enums | Type-safe destinations and tabs | `Core/Navigation` — navigation contract |
| `Money` | `Sendable` struct | Exact monetary value + formatting | `Core/Common` — used by every layer |
| `AppError` | enum | Uniform user-facing errors | `Core/Common` — shared error vocabulary |
| `Theme` | enum namespace | Design tokens | `Core/DesignSystem` — one visual language |

## Folder Structure Changes

New folders introduced this phase: `App/`, `Core/Common/`, `Core/DesignSystem/`, `Core/Storage/`, `Core/Navigation/`, `DI/`, and `Feature/{Dashboard,Transactions,Budgets,Reports,Settings}/`. (`Domain/`, `Data/`, `Core/Networking/`, and `Core/Persistence/` arrive in Phase 2.)

## Interview Notes

- **Q: Why `@Observable` instead of `ObservableObject`?**
  A: The Observation framework (iOS 17+) tracks property access automatically, so views only re-render when the specific properties they read change — less boilerplate (no `@Published`) and better performance than the Combine-based `ObservableObject`.

- **Q: How does type-safe navigation work in SwiftUI?**
  A: A `Hashable` `Route` enum is pushed onto a `NavigationStack`'s path; `navigationDestination(for: Route.self)` maps each case to a view. The compiler guarantees every destination and its associated data exist.

- **Q: What is a composition root and why have one?**
  A: A single place (`AppEnvironment`) where concrete implementations are constructed and injected. It keeps features depending on protocols, makes swapping fakes for tests trivial, and avoids scattered singletons.

- **Q: Why `Decimal` for money instead of `Double`?**
  A: Binary floating point can't represent many decimal fractions exactly, causing rounding drift in financial math. `Decimal` stores base-10 values precisely.

- **Q: What does `@MainActor` default isolation buy you?**
  A: UI-facing types are guaranteed to run on the main thread, which the compiler enforces under Swift 6, eliminating a whole class of data races while keeping SwiftUI-facing code simple.

## Learning Checklist

- ✅ Configure a project for Swift 6 language mode + iOS 17 target
- ✅ Structure an app into `App` / `Core` / `DI` / `Feature` layers
- ✅ Build a design-system token set and reusable components
- ✅ Create an `@Observable` router for type-safe navigation
- ✅ Set up a DI composition root injected via `@Environment`
- ✅ Wrap `UserDefaults` in an observable settings store
- ✅ Model `Money` as a `Sendable`, `Decimal`-based value type
- □ Wire SwiftData persistence (Phase 2)
- □ Introduce repositories and use cases (Phase 2+)

## Future Improvements

- Later phases add the `Domain`, `Data`, `Core/Networking`, and `Core/Persistence` layers, turning the placeholder screens into real, data-driven features.
- The `Route` enum already reserves cases (transaction detail, add/edit, categories, accounts, recurring) so wiring them up in Phases 3–6 requires no navigation refactor.
- The `SettingsStore` is ready for the Settings UI in Phase 6 (appearance already applied at the app root).
- A full open-source documentation set and CI pipeline are finalized in Phase 7.
