# Contributing to SpendWise

Thanks for your interest in improving SpendWise! This project is built as a
clean, well-documented reference app, so contributions that keep it that way
are especially welcome.

## Getting started

1. Fork and clone the repository.
2. Open `SpendWise.xcodeproj` in **Xcode 26** (or newer).
3. Build and run against an iOS 17+ simulator (**⌘R**).
4. Run the tests with **⌘U**, or:

   ```bash
   xcodebuild test -project SpendWise.xcodeproj -scheme SpendWise \
     -destination 'platform=iOS Simulator,name=iPhone 17'
   ```

## Architecture expectations

Please follow the patterns already in the codebase (see
[`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md)):

- **Views** are thin and stateless; they render an `Equatable` state value and
  send intents to an `@Observable` view model.
- **Business logic and derivations** live in **use cases**, not in views or
  repositories, and are pure where possible so they can be unit-tested.
- **Repositories** hide the data source behind a protocol defined in the domain
  layer. UI-facing types are `@MainActor`; shared value types are `Sendable`.
- **Models are separated** into DTO (`Codable`) ↔ `@Model` entity ↔ domain
  struct, bridged by mappers. Never leak a SwiftData entity into a view.
- **Derived, not stored** — totals, balances, and progress are computed from
  transactions, never persisted redundantly.

## Code style

- Swift 6 language mode with strict concurrency; keep the build warning-free.
- Match the surrounding code's naming and formatting.
- Add brief comments only to explain *why* (architecture decisions), not to
  narrate obvious code.
- Every Swift file uses the standard header with `Created by BitFuse`.

## Tests

- Add or update **Swift Testing** cases for any logic you change.
- Prefer testing use cases and view models with protocol fakes and an in-memory
  `ModelContainer` (see `SpendWiseTests/TestSupport.swift`).
- All tests must pass before opening a PR.

## Commits & pull requests

- Use [Conventional Commits](https://www.conventionalcommits.org/):
  `feat(scope): …`, `fix(scope): …`, `docs(scope): …`, `test(scope): …`,
  `refactor(scope): …`.
- Keep PRs focused and describe the change and its rationale. Fill out the
  pull-request template.
- Note any user-facing changes in [`CHANGELOG.md`](CHANGELOG.md).

By contributing, you agree that your contributions are licensed under the
project's [MIT License](LICENSE).
