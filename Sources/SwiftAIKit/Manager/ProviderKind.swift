//
//  ProviderKind.swift
//  SwiftAIKit
//
//  Created by Rouzbeh Abadi on 2026.
//

import Foundation

/// Supported AI providers.
public enum ProviderKind: String, CaseIterable, Identifiable, Sendable {
    case openai
    case anthropic
    case apple

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .openai:
            return "OpenAI"
        case .anthropic:
            return "Anthropic"
        case .apple:
            return "Apple Intelligence"
        }
    }

    var keychainKey: String? {
        switch self {
        case .openai:
            return "openai_api_key"
        case .anthropic:
            return "anthropic_api_key"
        case .apple:
            return nil
        }
    }
}
