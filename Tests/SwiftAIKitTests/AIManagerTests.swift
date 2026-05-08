//
//  AIManagerTests.swift
//  SwiftAIKitTests
//
//  Created by Rouzbeh Abadi on 2026.
//

import Testing
import Foundation
@testable import SwiftAIKit

@Suite("AIManager", .serialized)
struct AIManagerTests {

    @MainActor
    private func makeManager() -> AIManager {
        let keychain = KeychainStore(service: "build.spaceport.ai.test.\(UUID().uuidString)")
        let defaults = UserDefaults(suiteName: "SwiftAIKitTest.\(UUID().uuidString)")!
        return AIManager(keychain: keychain, defaults: defaults)
    }

    @Test("Default selected provider is OpenAI")
    @MainActor
    func defaultProvider() {
        let manager = makeManager()
        #expect(manager.selectedProvider == .openai)
    }

    @Test("Select provider persists")
    @MainActor
    func selectProvider() {
        let manager = makeManager()
        manager.selectProvider(.anthropic)
        #expect(manager.selectedProvider == .anthropic)
    }

    @Test("Has API key returns false initially")
    @MainActor
    func noKeyInitially() {
        let manager = makeManager()
        #expect(manager.hasAPIKey(for: .openai) == false)
        #expect(manager.hasAPIKey(for: .anthropic) == false)
    }

    @Test("Set and check API key")
    @MainActor
    func setAndCheckKey() throws {
        let manager = makeManager()
        try manager.setAPIKey("sk-test-123", for: .openai)
        #expect(manager.hasAPIKey(for: .openai) == true)
    }

    @Test("Remove API key")
    @MainActor
    func removeKey() throws {
        let manager = makeManager()
        try manager.setAPIKey("sk-test-123", for: .openai)
        manager.removeAPIKey(for: .openai)
        #expect(manager.hasAPIKey(for: .openai) == false)
    }

    @Test("Available providers reflects stored keys")
    @MainActor
    func availableProviders() throws {
        let manager = makeManager()
        #expect(manager.availableProviders.contains(.openai) == false)

        try manager.setAPIKey("sk-test", for: .openai)
        #expect(manager.availableProviders.contains(.openai) == true)

        manager.removeAPIKey(for: .openai)
    }

    @Test("Throws when no provider configured")
    @MainActor
    func throwsWhenNoProvider() async {
        let manager = makeManager()
        do {
            _ = try await manager.ask("Hello")
            Issue.record("Should have thrown")
        } catch let error as AIError {
            if case .missingAPIKey = error {} else {
                Issue.record("Expected missingAPIKey, got \(error)")
            }
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
    }

    @Test("Provider construction succeeds with key")
    @MainActor
    func providerConstruction() throws {
        let manager = makeManager()
        try manager.setAPIKey("sk-test-key", for: .openai)
        let provider = try manager.provider(for: .openai)
        #expect(provider.identifier == "openai")

        manager.removeAPIKey(for: .openai)
    }
}
