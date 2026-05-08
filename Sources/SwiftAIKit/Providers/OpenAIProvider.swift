//
//  OpenAIProvider.swift
//  SwiftAIKit
//
//  Created by Rouzbeh Abadi on 2026.
//

import Foundation

/// AI provider for OpenAI's chat completions API.
public struct OpenAIProvider: AIProvider {

    public let identifier = "openai"
    public let displayName = "OpenAI"
    public let isAvailable = true

    private let apiKey: String
    private let model: String
    private let baseURL: URL

    public init(
        apiKey: String,
        model: String = "gpt-4o-mini",
        baseURL: URL = URL(string: "https://api.openai.com")!
    ) {
        self.apiKey = apiKey
        self.model = model
        self.baseURL = baseURL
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
              let choices = json["choices"] as? [[String: Any]],
              let first = choices.first,
              let message = first["message"] as? [String: Any],
              let content = message["content"] as? String else {
            throw AIError.invalidResponse
        }

        return .assistant(content)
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

                        if payload == "[DONE]" { break }

                        guard let chunkData = payload.data(using: .utf8),
                              let chunk = try JSONSerialization.jsonObject(with: chunkData) as? [String: Any],
                              let choices = chunk["choices"] as? [[String: Any]],
                              let delta = choices.first?["delta"] as? [String: Any],
                              let content = delta["content"] as? String else {
                            continue
                        }

                        continuation.yield(content)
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
        let url = baseURL.appendingPathComponent("/v1/chat/completions")
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        var allMessages = messages
        if options.responseFormat == .json {
            let hasJSONMention = messages.contains { $0.content.localizedCaseInsensitiveContains("json") }
            if !hasJSONMention {
                allMessages.insert(.system("Respond with valid JSON only."), at: 0)
            }
        }

        var body: [String: Any] = [
            "model": model,
            "messages": allMessages.map { ["role": $0.role.rawValue, "content": $0.content] },
            "temperature": options.temperature,
            "max_tokens": options.maxTokens,
            "stream": stream
        ]

        if let topP = options.topP {
            body["top_p"] = topP
        }
        if !options.stopSequences.isEmpty {
            body["stop"] = options.stopSequences
        }
        if options.responseFormat == .json {
            body["response_format"] = ["type": "json_object"]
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
