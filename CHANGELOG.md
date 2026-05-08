# Changelog

All notable changes to SwiftAIKit will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.0] - 2026-05-08

### Added

- `AIManager` singleton for managing providers and making requests.
- `AIProvider` protocol with `chat`, `stream`, and `ask` methods.
- `OpenAIProvider` with full streaming support via SSE.
- `AnthropicProvider` with full streaming support via SSE.
- `AppleProvider` wrapping on-device Foundation Models (iOS 26+, macOS 26+).
- `ProviderKind` enum for switching between providers at runtime.
- `AIMessage` model with role-based factory methods.
- `ChatOptions` with presets for default, creative, precise, and JSON modes.
- `ResponseFormat` enum (`.text`, `.json`) for structured JSON responses.
- `askJSON()` and `chatJSON()` convenience methods for automatic decoding into Codable types.
- `AIError` enum covering missing keys, network issues, rate limiting, and more.
- `KeychainStore` for secure API key storage on Apple platforms.
- Example demo app with chat UI and settings screen.
