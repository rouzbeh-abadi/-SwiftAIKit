//
//  AIProvider.swift
//  SwiftAIKit
//
//  Created by Rouzbeh Abadi on 2026.
//

import Foundation

/// Protocol that all AI providers conform to.
public protocol AIProvider: Sendable {

    /// Unique identifier for this provider (e.g. "openai", "anthropic").
    var identifier: String { get }

    /// Human-readable display name (e.g. "OpenAI", "Anthropic").
    var displayName: String { get }

    /// Whether this provider is currently available for use.
    var isAvailable: Bool { get }

    /// Sends a chat request and returns the assistant's response.
    func chat(
        messages: [AIMessage],
        options: ChatOptions
    ) async throws -> AIMessage

    /// Streams the response token by token.
    func stream(
        messages: [AIMessage],
        options: ChatOptions
    ) -> AsyncThrowingStream<String, Error>
}

public extension AIProvider {

    /// Convenience method for a single-prompt question.
    func ask(_ prompt: String, options: ChatOptions = .default) async throws -> String {
        let response = try await chat(messages: [.user(prompt)], options: options)
        return response.content
    }

    /// Sends a prompt and decodes the JSON response into the given type.
    func askJSON<T: Decodable>(
        _ prompt: String,
        as type: T.Type,
        decoder: JSONDecoder = JSONDecoder(),
        options: ChatOptions = .json
    ) async throws -> T {
        let response = try await chat(messages: [.user(prompt)], options: options)
        guard let data = response.content.data(using: .utf8) else {
            throw AIError.invalidResponse
        }
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw AIError.invalidResponse
        }
    }

    /// Sends a conversation and decodes the JSON response into the given type.
    func chatJSON<T: Decodable>(
        messages: [AIMessage],
        as type: T.Type,
        decoder: JSONDecoder = JSONDecoder(),
        options: ChatOptions = .json
    ) async throws -> T {
        let response = try await chat(messages: messages, options: options)
        guard let data = response.content.data(using: .utf8) else {
            throw AIError.invalidResponse
        }
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw AIError.invalidResponse
        }
    }

    /// Default streaming implementation wraps non-streaming for providers that don't support SSE.
    func stream(
        messages: [AIMessage],
        options: ChatOptions
    ) -> AsyncThrowingStream<String, Error> {
        AsyncThrowingStream { continuation in
            Task {
                do {
                    let response = try await chat(messages: messages, options: options)
                    continuation.yield(response.content)
                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }
        }
    }
}
