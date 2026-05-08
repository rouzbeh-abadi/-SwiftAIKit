//
//  ChatOptionsTests.swift
//  SwiftAIKitTests
//
//  Created by Rouzbeh Abadi on 2026.
//

import Testing
import Foundation
@testable import SwiftAIKit

@Suite("ChatOptions")
struct ChatOptionsTests {

    @Test("Default values")
    func defaults() {
        let options = ChatOptions()
        #expect(options.temperature == 0.7)
        #expect(options.maxTokens == 1024)
        #expect(options.topP == nil)
        #expect(options.stopSequences.isEmpty)
        #expect(options.responseFormat == .text)
    }

    @Test("Default preset matches init defaults")
    func defaultPreset() {
        let preset = ChatOptions.default
        let manual = ChatOptions()
        #expect(preset == manual)
    }

    @Test("Creative preset has higher temperature")
    func creativePreset() {
        let creative = ChatOptions.creative
        #expect(creative.temperature == 1.0)
    }

    @Test("Precise preset has lower temperature")
    func precisePreset() {
        let precise = ChatOptions.precise
        #expect(precise.temperature == 0.2)
    }

    @Test("Custom options")
    func customOptions() {
        let options = ChatOptions(
            temperature: 0.5,
            maxTokens: 2048,
            topP: 0.9,
            stopSequences: ["STOP"]
        )
        #expect(options.temperature == 0.5)
        #expect(options.maxTokens == 2048)
        #expect(options.topP == 0.9)
        #expect(options.stopSequences == ["STOP"])
    }

    @Test("JSON preset uses JSON response format")
    func jsonPreset() {
        let json = ChatOptions.json
        #expect(json.responseFormat == .json)
        #expect(json.temperature == 0.7)
    }

    @Test("Default preset uses text response format")
    func defaultResponseFormat() {
        let options = ChatOptions.default
        #expect(options.responseFormat == .text)
    }

    @Test("Custom JSON response format")
    func customResponseFormat() {
        let options = ChatOptions(
            temperature: 0.3,
            responseFormat: .json
        )
        #expect(options.responseFormat == .json)
        #expect(options.temperature == 0.3)
    }
}
