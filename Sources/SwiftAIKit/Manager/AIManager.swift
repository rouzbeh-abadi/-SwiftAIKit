//
//  AIManager.swift
//  SwiftAIKit
//
//  Created by Rouzbeh Abadi on 2026.
//

import Foundation

/// Top-level facade for managing AI providers and making requests.
@MainActor
@Observable
public final class AIManager {

    public static let shared = AIManager()

    /// The currently selected provider.
    public private(set) var selectedProvider: ProviderKind

    private let keychain: KeychainStore
    private let defaults: UserDefaults
    private static let selectedProviderKey = "swiftaikit.selected_provider"

    public init(
        keychain: KeychainStore = KeychainStore(),
        defaults: UserDefaults = .standard
    ) {
        self.keychain = keychain
        self.defaults = defaults
        self.selectedProvider = defaults.string(forKey: Self.selectedProviderKey)
            .flatMap(ProviderKind.init(rawValue:)) ?? .openai
    }

    // MARK: - Provider Selection

    /// Select the active provider.
    public func selectProvider(_ kind: ProviderKind) {
        selectedProvider = kind
        defaults.set(kind.rawValue, forKey: Self.selectedProviderKey)
    }

    // MARK: - API Key Management

    /// Saves an API key for a provider.
    public func setAPIKey(_ key: String, for provider: ProviderKind) throws {
        guard let keychainKey = provider.keychainKey else { return }
        try keychain.save(key, forKey: keychainKey)
    }

    /// Removes the stored API key for a provider.
    public func removeAPIKey(for provider: ProviderKind) {
        guard let keychainKey = provider.keychainKey else { return }
        keychain.delete(keychainKey)
    }

    /// Whether an API key is stored for a provider.
    public func hasAPIKey(for provider: ProviderKind) -> Bool {
        guard let keychainKey = provider.keychainKey else {
            return provider == .apple && AppleProvider.makeIfAvailable() != nil
        }
        return keychain.read(keychainKey) != nil
    }

    /// Providers that are ready to use (key stored or no key needed).
    public var availableProviders: [ProviderKind] {
        ProviderKind.allCases.filter { hasAPIKey(for: $0) }
    }

    // MARK: - Provider Construction

    /// Returns the currently configured provider instance.
    public func currentProvider() throws -> AIProvider {
        try provider(for: selectedProvider)
    }

    /// Builds a provider instance for the given kind.
    public func provider(for kind: ProviderKind) throws -> AIProvider {
        switch kind {
        case .openai:
            guard let keychainKey = kind.keychainKey,
                  let apiKey = keychain.read(keychainKey) else {
                throw AIError.missingAPIKey(provider: kind.displayName)
            }
            return OpenAIProvider(apiKey: apiKey)

        case .anthropic:
            guard let keychainKey = kind.keychainKey,
                  let apiKey = keychain.read(keychainKey) else {
                throw AIError.missingAPIKey(provider: kind.displayName)
            }
            return AnthropicProvider(apiKey: apiKey)

        case .apple:
            guard let provider = AppleProvider.makeIfAvailable() else {
                throw AIError.providerUnavailable(reason: "Apple Intelligence is not available on this device.")
            }
            return provider
        }
    }

    // MARK: - Convenience

    /// Ask a single question using the selected provider.
    public func ask(_ prompt: String, options: ChatOptions = .default) async throws -> String {
        let provider = try currentProvider()
        return try await provider.ask(prompt, options: options)
    }

    /// Send a chat conversation using the selected provider.
    public func chat(
        messages: [AIMessage],
        options: ChatOptions = .default
    ) async throws -> AIMessage {
        let provider = try currentProvider()
        return try await provider.chat(messages: messages, options: options)
    }

    /// Stream a response using the selected provider.
    public func stream(
        messages: [AIMessage],
        options: ChatOptions = .default
    ) throws -> AsyncThrowingStream<String, Error> {
        let provider = try currentProvider()
        return provider.stream(messages: messages, options: options)
    }
}
