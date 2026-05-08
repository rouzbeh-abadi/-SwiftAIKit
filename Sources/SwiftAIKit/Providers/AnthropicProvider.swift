//
//  AnthropicProvider.swift
//  SwiftAIKit
//
//  Created by Rouzbeh Abadi on 2026.
//

import Foundation

/// AI provider for Anthropic's messages API.
public struct AnthropicProvider: AIProvider {

    public let identifier = "anthropic"
    public let displayName = "Anthropic"
    public let isAvailable = true

    private let apiKey: String
    private let model: String

    public init(
        apiKey: String,
        model: String = "claude-sonnet-4-20250514"
    ) {
        self.apiKey = apiKey
        self.model = model
    }

    // MARK: - Chat

    public func chat(
        messages: [AIMessage],
        options: ChatOptions
    ) async throws -> AIMessage {
        let request = try buildRequest(messages: messages, options: options, stream: false)
        let (data, response) = try await performRequest(request)

        try validateResponse(response, data: data)

        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let content = json["content"] as? [[String: Any]] else {
            throw AIError.invalidResponse
        }

        let text = content
            .filter { ($0["type"] as? String) == "text" }
            .compactMap { $0["text"] as? String }
            .joined()

        guard !text.isEmpty else {
            throw AIError.invalidResponse
        }

        return .assistant(text)
    }

    // MARK: - Streaming

    public func stream(
        messages: [AIMessage],
        options: ChatOptions
    ) -> AsyncThrowingStream<String, Error> {
        AsyncThrowingStream { continuation in
            Task {
                do {
                    let request = try buildRequest(messages: messages, options: options, stream: true)
                    let (bytes, response) = try await URLSession.shared.bytes(for: request)

                    if let httpResponse = response as? HTTPURLResponse {
                        try validateHTTPStatus(httpResponse, data: nil)
                    }

                    for try await line in bytes.lines {
                        guard line.hasPrefix("data: ") else { continue }
                        let payload = String(line.dropFirst(6))

                        guard let chunkData = payload.data(using: .utf8),
                              let chunk = try JSONSerialization.jsonObject(with: chunkData) as? [String: Any],
                              let type = chunk["type"] as? String else {
                            continue
                        }

                        if type == "content_block_delta",
                           let delta = chunk["delta"] as? [String: Any],
                           let text = delta["text"] as? String {
                            continuation.yield(text)
                        }

                        if type == "message_stop" {
                            break
                        }
                    }

                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }
        }
    }

    // MARK: - Private

    private func buildRequest(
        messages: [AIMessage],
        options: ChatOptions,
        stream: Bool
    ) throws -> URLRequest {
        var request = URLRequest(url: URL(string: "https://api.anthropic.com/v1/messages")!)
        request.httpMethod = "POST"
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let systemMessages = messages.filter { $0.role == .system }
        let chatMessages = messages.filter { $0.role != .system }

        var body: [String: Any] = [
            "model": model,
            "messages": chatMessages.map { ["role": $0.role.rawValue, "content": $0.content] },
            "max_tokens": options.maxTokens,
            "temperature": options.temperature,
            "stream": stream
        ]

        var systemText = systemMessages.map(\.content).joined(separator: "\n\n")

        if options.responseFormat == .json {
            let jsonHint = "You must respond with valid JSON only. No markdown, no explanation, no extra text."
            systemText = systemText.isEmpty ? jsonHint : systemText + "\n\n" + jsonHint
        }

        if !systemText.isEmpty {
            body["system"] = systemText
        }

        if let topP = options.topP {
            body["top_p"] = topP
        }
        if !options.stopSequences.isEmpty {
            body["stop_sequences"] = options.stopSequences
        }

        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        return request
    }

    private func performRequest(_ request: URLRequest) async throws -> (Data, URLResponse) {
        do {
            return try await URLSession.shared.data(for: request)
        } catch {
            throw AIError.networkError(description: error.localizedDescription)
        }
    }

    private func validateResponse(_ response: URLResponse, data: Data) throws {
        guard let httpResponse = response as? HTTPURLResponse else {
            throw AIError.invalidResponse
        }
        try validateHTTPStatus(httpResponse, data: data)
    }

    private func validateHTTPStatus(_ response: HTTPURLResponse, data: Data?) throws {
        switch response.statusCode {
        case 200..<300:
            return
        case 429:
            let retryAfter = response.value(forHTTPHeaderField: "Retry-After")
                .flatMap(TimeInterval.init)
            throw AIError.rateLimited(retryAfter: retryAfter)
        default:
            let message = data
                .flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }
                .flatMap { $0["error"] as? [String: Any] }
                .flatMap { $0["message"] as? String }
                ?? "Request failed."
            throw AIError.providerError(message: message, statusCode: response.statusCode)
        }
    }
}
