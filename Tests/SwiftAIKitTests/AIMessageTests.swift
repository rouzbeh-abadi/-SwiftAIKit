//
//  AIMessageTests.swift
//  SwiftAIKitTests
//
//  Created by Rouzbeh Abadi on 2026.
//

import Testing
import Foundation
@testable import SwiftAIKit

@Suite("AIMessage")
struct AIMessageTests {

    @Test("System factory sets role correctly")
    func systemFactory() {
        let message = AIMessage.system("You are helpful.")
        #expect(message.role == .system)
        #expect(message.content == "You are helpful.")
    }

    @Test("User factory sets role correctly")
    func userFactory() {
        let message = AIMessage.user("Hello")
        #expect(message.role == .user)
        #expect(message.content == "Hello")
    }

    @Test("Assistant factory sets role correctly")
    func assistantFactory() {
        let message = AIMessage.assistant("Hi there")
        #expect(message.role == .assistant)
        #expect(message.content == "Hi there")
    }

    @Test("Messages have unique IDs")
    func uniqueIDs() {
        let a = AIMessage.user("A")
        let b = AIMessage.user("B")
        #expect(a.id != b.id)
    }

    @Test("Encoding and decoding round-trip")
    func codableRoundTrip() throws {
        let original = AIMessage.user("Test message")
        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(AIMessage.self, from: data)

        #expect(decoded.id == original.id)
        #expect(decoded.role == original.role)
        #expect(decoded.content == original.content)
    }

    @Test("Hashable conformance")
    func hashable() {
        let message = AIMessage.user("Test")
        var set = Set<AIMessage>()
        set.insert(message)
        set.insert(message)
        #expect(set.count == 1)
    }

    @Test("Equatable conformance")
    func equatable() {
        let id = UUID()
        let date = Date()
        let a = AIMessage(id: id, role: .user, content: "Hi", timestamp: date)
        let b = AIMessage(id: id, role: .user, content: "Hi", timestamp: date)
        #expect(a == b)
    }
}
