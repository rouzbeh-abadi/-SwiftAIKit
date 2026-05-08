//
//  ChatOptions.swift
//  SwiftAIKit
//
//  Created by Rouzbeh Abadi on 2026.
//

import Foundation

/// The format the AI should respond in.
public enum ResponseFormat: Sendable, Equatable {
    case text
    case json
}

/// Configuration options for AI chat requests.
public struct ChatOptions: Sendable, Equatable {
    public let temperature: Double
    public let maxTokens: Int
    public let topP: Double?
    public let stopSequences: [String]
    public let responseFormat: ResponseFormat

    public init(
        temperature: Double = 0.7,
        maxTokens: Int = 1024,
        topP: Double? = nil,
        stopSequences: [String] = [],
        responseFormat: ResponseFormat = .text
    ) {
        self.temperature = temperature
        self.maxTokens = maxTokens
        self.topP = topP
        self.stopSequences = stopSequences
        self.responseFormat = responseFormat
    }

    public static let `default` = ChatOptions()
    public static let creative = ChatOptions(temperature: 1.0)
    public static let precise = ChatOptions(temperature: 0.2)
    public static let json = ChatOptions(responseFormat: .json)
}
