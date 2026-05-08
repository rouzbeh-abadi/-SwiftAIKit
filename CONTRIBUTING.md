# Contributing to SwiftAIKit

Thanks for your interest in contributing. This document covers the basics
of how to report issues, submit pull requests, and run the test suite.

## Reporting Issues

Open an issue on GitHub using one of the provided templates:

- **Bug report** -- for something that is broken or behaving unexpectedly.
- **Feature request** -- for new functionality you would like to see.

Please search existing issues first to avoid duplicates.

## Pull Requests

1. Fork the repository and create a branch from `main`.
2. Keep your changes focused. One logical change per pull request.
3. Add or update tests for any new or changed behavior.
4. Make sure the project builds and all tests pass before opening the PR.
5. Write a clear description of what the PR does and why.

### Code Style

- Swift 5.9+ language features are expected.
- Use 4-space indentation, 120-character max line width.
- Run SwiftFormat with the included `.swiftformat` config before committing:

```bash
swiftformat .
```

- Avoid force unwrapping (`!`) in production code. Use `guard` or optional
  chaining instead.

### Commit Messages

- Use the imperative mood ("Add feature" not "Added feature").
- Keep the subject line under 72 characters.
- Reference related issues with `#123` where applicable.

## Running Tests

```bash
swift build
swift test
```

Tests run on both macOS and iOS simulator targets. The CI workflow uses
`macos-14` with Xcode 16.

## Adding a New Provider

1. Create a new file in `Sources/SwiftAIKit/Providers/`.
2. Implement the `AIProvider` protocol.
3. Add a case to `ProviderKind` with a display name and keychain key.
4. Update `AIManager.provider(for:)` to construct the new provider.
5. Add tests in `Tests/SwiftAIKitTests/`.
6. Update the README providers table.

## License

By contributing, you agree that your contributions will be licensed under
the MIT License that covers this project.
