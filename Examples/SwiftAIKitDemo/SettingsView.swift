// Not built by SwiftPM -- copy into a regular iOS app target.

import SwiftAIKit
import SwiftUI

struct SettingsView: View {

    @State private var selectedProvider: ProviderKind = AIManager.shared.selectedProvider
    @State private var openAIKey = ""
    @State private var anthropicKey = ""
    @State private var testResult: String?
    @State private var isTesting = false

    private let manager = AIManager.shared

    var body: some View {
        NavigationStack {
            Form {
                providerSection
                apiKeysSection
                actionsSection
            }
            .navigationTitle("Settings")
            .alert("Connection Test", isPresented: .constant(testResult != nil)) {
                Button("OK") { testResult = nil }
            } message: {
                Text(testResult ?? "")
            }
        }
    }

    // MARK: - Provider Picker

    private var providerSection: some View {
        Section("Provider") {
            Picker("Active Provider", selection: $selectedProvider) {
                ForEach(ProviderKind.allCases) { kind in
                    Text(kind.displayName).tag(kind)
                }
            }
            .onChange(of: selectedProvider) { _, newValue in
                manager.selectProvider(newValue)
            }
        }
    }

    // MARK: - API Keys

    private var apiKeysSection: some View {
        Section("API Keys") {
            SecureField("OpenAI API Key", text: $openAIKey)
                .textContentType(.password)
                .autocorrectionDisabled()

            SecureField("Anthropic API Key", text: $anthropicKey)
                .textContentType(.password)
                .autocorrectionDisabled()
        }
    }

    // MARK: - Actions

    private var actionsSection: some View {
        Section {
            Button("Save Keys") {
                saveKeys()
            }

            Button("Test Connection") {
                Task { await testConnection() }
            }
            .disabled(isTesting)
        }
    }

    // MARK: - Logic

    private func saveKeys() {
        do {
            if !openAIKey.isEmpty {
                try manager.setAPIKey(openAIKey, for: .openai)
                openAIKey = ""
            }
            if !anthropicKey.isEmpty {
                try manager.setAPIKey(anthropicKey, for: .anthropic)
                anthropicKey = ""
            }
        } catch {
            testResult = "Failed to save: \(error.localizedDescription)"
        }
    }

    private func testConnection() async {
        isTesting = true
        defer { isTesting = false }

        do {
            let reply = try await manager.ask("Say hello in one sentence.")
            testResult = "Success: \(reply)"
        } catch {
            testResult = "Error: \(error.localizedDescription)"
        }
    }
}

#Preview {
    SettingsView()
}
