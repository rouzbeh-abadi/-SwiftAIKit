//
//  AIMessage.swift
//  SwiftAIKit
//
//  Created by Rouzbeh Abadi on 2026.
//

import Foundation

/// The role of a message in a conversation.
public enum AIRole: String, Codable, Sendable, Hashable {
    case system
    case user
    case assistant
}

/// A single message in an AI conversation.
public struct AIMessage: Sendable, Codable, Identifiable, Hashable, Equatable {
    public let id: UUID
    public let role: AIRole
    public let content: String
    public let timestamp: Date

    public init(
        id: UUID = UUID(),
        role: AIRole,
        content: String,
        timestamp: Date = Date()
    ) {
        self.id = id
        self.role = role
        self.content = content
        self.timestamp = timestamp
    }

    public static func system(_ content: String) -> AIMessage {
        AIMessage(role: .system, content: content)
    }

    public static func user(_ content: String) -> AIMessage {
        AIMessage(role: .user, content: content)
    }

    public static func assistant(_ content: String) -> AIMessage {
        AIMessage(role: .assistant, content: content)
    }
}
