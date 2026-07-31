## Summary

What does this PR change, and why?

## Related issue

Closes #

## Type of change

- [ ] Bug fix
- [ ] New feature
- [ ] Refactor (no behavior change)
- [ ] Documentation
- [ ] Tests / CI

## How it was tested

Describe the tests you added or ran (and the destination simulator).

```bash
xcodebuild test -project SpendWise.xcodeproj -scheme SpendWise \
  -destination 'platform=iOS Simulator,name=iPhone 17'
```

## Checklist

- [ ] Follows the architecture in [`docs/ARCHITECTURE.md`](../docs/ARCHITECTURE.md)
      (thin views, logic in use cases, SwiftData behind repositories).
- [ ] Builds warning-free under Swift 6 strict concurrency.
- [ ] Added/updated **Swift Testing** cases; all tests pass.
- [ ] Uses [Conventional Commits](https://www.conventionalcommits.org/).
- [ ] Updated docs and `CHANGELOG.md` for user-facing changes.
- [ ] New Swift files use the standard `Created by BitFuse` header.

## Screenshots

If there are UI changes, include before/after screenshots.
