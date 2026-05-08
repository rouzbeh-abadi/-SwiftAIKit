//
//  AppleProvider.swift
//  SwiftAIKit
//
//  Created by Rouzbeh Abadi on 2026.
//

import Foundation

#if canImport(FoundationModels)
import FoundationModels

/// AI provider wrapping Apple's on-device Foundation Models.
@available(iOS 26.0, macOS 26.0, *)
public struct _AppleProviderImpl: AIProvider {

    public let identifier = "apple"
    public let displayName = "Apple Intelligence"

    public var isAvailable: Bool {
        SystemLanguageModel.default.isAvailable
    }

    public init() {}

    public func chat(
        messages: [AIMessage],
        options: ChatOptions
    ) async throws -> AIMessage {
        guard isAvailable else {
            throw AIError.providerUnavailable(reason: "Apple Intelligence is not available on this device.")
        }

        let session = LanguageModelSession()
        let prompt = messages
            .map { "\($0.role.rawValue): \($0.content)" }
            .joined(separator: "\n\n")

        let response = try await session.respond(to: prompt)
        return .assistant(response.content)
    }

    // Streaming uses the default protocol-extension fallback.
    // Apple's FoundationModels does not yet expose token-level streaming.
}
#endif

/// Factory for creating the Apple provider with proper availability checks.
public enum AppleProvider {

    /// Creates an Apple Intelligence provider if available on this platform.
    public static func makeIfAvailable() -> (any AIProvider)? {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, macOS 26.0, *) {
            let provider = _AppleProviderImpl()
            return provider.isAvailable ? provider : nil
        }
        #endif
        return nil
    }

    /// A stub provider that always throws unavailable.
    public static var unavailable: any AIProvider {
        _UnavailableAppleProvider()
    }
}

/// Stub used when Apple Intelligence is not available.
struct _UnavailableAppleProvider: AIProvider {
    let identifier = "apple"
    let displayName = "Apple Intelligence"
    let isAvailable = false

    func chat(
        messages: [AIMessage],
        options: ChatOptions
    ) async throws -> AIMessage {
        throw AIError.providerUnavailable(reason: "Apple Intelligence requires iOS 26+ or macOS 26+.")
    }
}
