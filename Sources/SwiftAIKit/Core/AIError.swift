//
//  AIError.swift
//  SwiftAIKit
//
//  Created by Rouzbeh Abadi on 2026.
//

import Foundation

/// Errors that can occur during AI provider operations.
public enum AIError: Error, Sendable, Equatable {
    case missingAPIKey(provider: String)
    case invalidResponse
    case networkError(description: String)
    case providerError(message: String, statusCode: Int?)
    case streamingFailed
    case providerUnavailable(reason: String)
    case rateLimited(retryAfter: TimeInterval?)

    public static func == (lhs: AIError, rhs: AIError) -> Bool {
        switch (lhs, rhs) {
        case (.missingAPIKey(let a), .missingAPIKey(let b)):
            return a == b
        case (.invalidResponse, .invalidResponse):
            return true
        case (.networkError(let a), .networkError(let b)):
            return a == b
        case (.providerError(let mA, let cA), .providerError(let mB, let cB)):
            return mA == mB && cA == cB
        case (.streamingFailed, .streamingFailed):
            return true
        case (.providerUnavailable(let a), .providerUnavailable(let b)):
            return a == b
        case (.rateLimited(let a), .rateLimited(let b)):
            return a == b
        default:
            return false
        }
    }
}

extension AIError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .missingAPIKey(let provider):
            return "API key not configured for \(provider)."
        case .invalidResponse:
            return "Received an invalid response from the server."
        case .networkError(let description):
            return "Network error: \(description)"
        case .providerError(let message, let statusCode):
            if let code = statusCode {
                return "Provider error (\(code)): \(message)"
            }
            return "Provider error: \(message)"
        case .streamingFailed:
            return "Streaming response failed."
        case .providerUnavailable(let reason):
            return "Provider unavailable: \(reason)"
        case .rateLimited(let retryAfter):
            if let seconds = retryAfter {
                return "Rate limited. Retry after \(Int(seconds)) seconds."
            }
            return "Rate limited. Please try again later."
        }
    }
}
