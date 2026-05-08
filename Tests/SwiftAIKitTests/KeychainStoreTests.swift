//
//  KeychainStoreTests.swift
//  SwiftAIKitTests
//
//  Created by Rouzbeh Abadi on 2026.
//

import Testing
import Foundation
@testable import SwiftAIKit

@Suite("KeychainStore", .serialized)
struct KeychainStoreTests {

    private func makeStore() -> KeychainStore {
        KeychainStore(service: "build.spaceport.ai.test.\(UUID().uuidString)")
    }

    @Test("Save and read round-trip")
    func saveAndRead() throws {
        let store = makeStore()
        try store.save("test-value", forKey: "key")

        let result = store.read("key")
        #expect(result == "test-value")

        store.delete("key")
    }

    @Test("Overwrite existing key")
    func overwrite() throws {
        let store = makeStore()
        try store.save("first", forKey: "key")
        try store.save("second", forKey: "key")

        let result = store.read("key")
        #expect(result == "second")

        store.delete("key")
    }

    @Test("Delete key")
    func deleteKey() throws {
        let store = makeStore()
        try store.save("value", forKey: "key")
        store.delete("key")

        let result = store.read("key")
        #expect(result == nil)
    }

    @Test("Read non-existent key returns nil")
    func readNonExistent() {
        let store = makeStore()
        let result = store.read("does-not-exist")
        #expect(result == nil)
    }
}
