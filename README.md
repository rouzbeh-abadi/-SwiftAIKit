# SwiftAIKit

A lightweight Swift package for integrating multiple AI providers into iOS and macOS apps through a single, unified API.

[![CI](https://github.com/rouzbeh-abadi/-SwiftAIKit/actions/workflows/ci.yml/badge.svg)](https://github.com/rouzbeh-abadi/-SwiftAIKit/actions/workflows/ci.yml)

## Features

- Unified interface across OpenAI, Anthropic, and Apple Intelligence.
- Streaming responses via `AsyncThrowingStream`.
- JSON response mode with automatic decoding into Codable types.
- Secure API key storage in the system Keychain.
- Runtime provider switching with a single method call.
- Zero third-party dependencies -- built entirely on Foundation and Security.

## Requirements

- iOS 17+ / macOS 14+
- Swift 5.9+
- Xcode 16+

## Installation

Add SwiftAIKit to your project using Swift Package Manager.

In Xcode, go to **File > Add Package Dependencies** and enter:

```
https://github.com/rouzbeh-abadi/-SwiftAIKit.git
```

Or add it to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/rouzbeh-abadi/-SwiftAIKit.git", from: "0.1.0")
]
```

Then add `"SwiftAIKit"` to the `dependencies` array of any target that needs it.

## Quick Start

```swift
import SwiftAIKit

// Store your API key (saved to Keychain, only needed once)
try AIManager.shared.setAPIKey("sk-your-key", for: .openai)

// Ask a question
let answer = try await AIManager.shared.ask("What is Swift concurrency?")
print(answer)
```

## Providers

| Provider           | Identifier   | Streaming | API Key Required |
|--------------------|-------------|-----------|------------------|
| OpenAI             | `.openai`    | Yes       | Yes              |
| Anthropic          | `.anthropic` | Yes       | Yes              |
| Apple Intelligence | `.apple`     | No        | No               |

Apple Intelligence requires iOS 26+ or macOS 26+ and a supported device. It runs on-device and does not need an API key.

## API Key Configuration

API keys are stored securely in the system Keychain. Store them once and they persist across app launches.

```swift
let manager = AIManager.shared

// Save keys
try manager.setAPIKey("sk-your-openai-key", for: .openai)
try manager.setAPIKey("sk-ant-your-anthropic-key", for: .anthropic)

// Check if a key is configured
let hasKey = manager.hasAPIKey(for: .openai) // true

// Remove a key
manager.removeAPIKey(for: .openai)

// List providers that are ready to use
let ready = manager.availableProviders // [.anthropic]
```

## Switching Providers

```swift
let manager = AIManager.shared

// Select the active provider
manager.selectProvider(.anthropic)

// All subsequent calls use the selected provider
let reply = try await manager.ask("Explain optionals in Swift.")
```

The selected provider is persisted in `UserDefaults` and restored on the next launch.

## Chat Conversations

Send a sequence of messages to maintain conversation context:

```swift
let messages: [AIMessage] = [
    .system("You are a helpful coding assistant."),
    .user("How do I parse JSON in Swift?")
]

let response = try await AIManager.shared.chat(messages: messages)
print(response.content)
```

## Streaming

Stream responses token by token for real-time display:

```swift
let messages: [AIMessage] = [
    .user("Write a haiku about Swift.")
]

let stream = try AIManager.shared.stream(messages: messages)

for try await token in stream {
    print(token, terminator: "")
}
```

## Chat Options

Customize request parameters with `ChatOptions`:

```swift
// Use a preset
let reply = try await AIManager.shared.ask(
    "Tell me a story.",
    options: .creative  // temperature = 1.0
)

// Or configure manually
let options = ChatOptions(
    temperature: 0.3,
    maxTokens: 2048,
    topP: 0.9,
    stopSequences: ["END"]
)

let precise = try await AIManager.shared.ask(
    "Summarize this code.",
    options: options
)
```

Available presets: `.default` (0.7), `.creative` (1.0), `.precise` (0.2), `.json` (JSON response format).

## JSON Response Mode

Request structured JSON responses from any provider:

```swift
struct WeatherInfo: Codable {
    let city: String
    let temperature: Int
    let condition: String
}

let weather: WeatherInfo = try await AIManager.shared.askJSON(
    "What is the weather in Tokyo? Respond with city, temperature, and condition.",
    as: WeatherInfo.self
)
print(weather.city) // Tokyo
```

You can also use `chatJSON` for multi-message conversations:

```swift
let messages: [AIMessage] = [
    .system("You are a data extraction assistant."),
    .user("Extract the key facts from this text: Swift was introduced in 2014 by Apple.")
]

let facts: [String: String] = try await AIManager.shared.chatJSON(
    messages: messages,
    as: [String: String].self
)
```

Or use the `.json` preset directly with `ChatOptions`:

```swift
let response = try await AIManager.shared.chat(
    messages: [.user("List 3 colors as a JSON array.")],
    options: .json
)
print(response.content) // ["red", "green", "blue"]
```

## Direct Provider Usage

If you need to bypass `AIManager` and work with a provider directly:

```swift
let provider = OpenAIProvider(
    apiKey: "sk-your-key",
    model: "gpt-4o"
)

let response = try await provider.ask("Hello, world.")
print(response)
```

```swift
let anthropic = AnthropicProvider(
    apiKey: "sk-ant-your-key",
    model: "claude-sonnet-4-20250514"
)

let stream = anthropic.stream(
    messages: [.user("Explain async/await.")],
    options: .default
)

for try await token in stream {
    print(token, terminator: "")
}
```

## Architecture

```
SwiftAIKit
|-- Core
|   |-- AIProvider          Protocol all providers conform to
|   |-- AIMessage           Message model with role and content
|   |-- ChatOptions         Temperature, max tokens, top-p, stop sequences, response format
|   |-- AIError             Typed errors for all failure modes
|   |-- KeychainStore       Secure storage for API keys
|
|-- Providers
|   |-- OpenAIProvider      OpenAI chat completions with SSE streaming
|   |-- AnthropicProvider   Anthropic messages API with SSE streaming
|   |-- AppleProvider       On-device Apple Intelligence (iOS 26+)
|
|-- Manager
    |-- AIManager           Top-level facade, provider switching, key management
    |-- ProviderKind        Enum of supported provider types
```

`AIManager` is the primary entry point. It manages provider selection, API key storage, and delegates requests to the active provider. Each provider implements the `AIProvider` protocol independently, so you can also instantiate and use them directly.

## Error Handling

All errors are typed as `AIError` and conform to `LocalizedError`. Cases include `missingAPIKey`, `networkError`, `providerError`, `rateLimited`, `invalidResponse`, `streamingFailed`, and `providerUnavailable`.

```swift
do {
    let reply = try await AIManager.shared.ask("Hello")
    print(reply)
} catch let error as AIError {
    print(error.localizedDescription)
}
```

## Roadmap

- Tool calling and function support
- Vision and image input
- Conversation memory and persistence
- Token counting and usage tracking
- Retry and backoff strategies
- Google Gemini provider
- Ollama provider for local models

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines on filing issues, submitting pull requests, and running the test suite.

## License

SwiftAIKit is released under the MIT License. See [LICENSE](LICENSE) for details.
