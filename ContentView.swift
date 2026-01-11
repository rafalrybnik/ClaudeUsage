import SwiftUI

struct ContentView: View {
    @State private var apiKey: String = ""
    @State private var usage: Usage?
    @State private var errorMessage: String?
    @State private var showSettings = false
    @State private var isLoading = false
    @State private var launchAtLogin = LoginItemManager.shared.isEnabled

    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            if apiKey.isEmpty || showSettings {
                apiKeyView
            } else {
                usageView
            }
        }
        .padding()
        .onAppear {
            if let savedKey = KeychainManager.shared.get() {
                self.apiKey = savedKey
                fetchUsage()
            }
        }
    }

    private var usageView: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Claude Usage")
                .font(.headline)

            if isLoading {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle())
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            } else if let usage = usage {
                VStack(alignment: .leading) {
                    Text("5-hour limit:")
                    progressView(value: usage.fiveHourLimit.utilization)
                    Text("Resets at: \(formatDate(usage.fiveHourLimit.resetsAt) ?? "")")
                        .font(.caption)
                }
                .padding(.bottom, 5)

                VStack(alignment: .leading) {
                    Text("7-day limit:")
                    progressView(value: usage.sevenDayLimit.utilization)
                    Text("Resets at: \(formatDate(usage.sevenDayLimit.resetsAt) ?? "")")
                        .font(.caption)
                }
                .padding(.bottom, 5)

                if let extra = usage.extraUsage, extra.isEnabled,
                   let utilization = extra.utilization,
                   let usedCredits = extra.usedCredits,
                   let monthlyLimit = extra.monthlyLimit {
                    VStack(alignment: .leading) {
                        Text("Monthly usage:")
                        progressView(value: utilization)
                        Text(String(format: "$%.2f / $%.2f used", usedCredits / 100, monthlyLimit / 100))
                            .font(.caption)
                    }
                }
            } else if let errorMessage = errorMessage {
                Text(errorMessage)
                    .foregroundColor(.red)
            }

            HStack {
                Button("Refresh") {
                    fetchUsage()
                }
                .disabled(isLoading)

                Spacer()
                Button("Settings") {
                    showSettings = true
                }
                Button("Quit") {
                    NSApplication.shared.terminate(nil)
                }
            }
            .padding(.top)
        }
    }

    private func progressView(value: Double) -> some View {
        VStack(alignment: .leading) {
            ProgressView(value: value, total: 100.0)
                .progressViewStyle(LinearProgressViewStyle())
            Text(String(format: "%.2f%% used", value))
                .font(.caption)
        }
    }

    private var apiKeyView: some View {
        VStack(spacing: 10) {
            Text("Settings")
                .font(.headline)

            Divider()

            Toggle("Launch at login", isOn: $launchAtLogin)
                .onChange(of: launchAtLogin) { newValue in
                    LoginItemManager.shared.isEnabled = newValue
                }

            Divider()

            Text("OAuth Token")
                .font(.subheadline)

            SecureField("Paste token manually", text: $apiKey)
                .textFieldStyle(RoundedBorderTextFieldStyle())

            HStack {
                Button("Load from Keychain") {
                    reloadFromKeychain()
                    if !apiKey.isEmpty {
                        showSettings = false
                    }
                }
                if !apiKey.isEmpty {
                    Button("Use Token") {
                        showSettings = false
                        fetchUsage()
                    }
                }
            }
        }
    }

    public func fetchUsage() {
        guard !apiKey.isEmpty else { return }
        isLoading = true
        errorMessage = nil
        usage = nil

        let api = ClaudeAPI(apiKey: apiKey)
        api.fetchUsage { result in
            DispatchQueue.main.async {
                isLoading = false
                switch result {
                case .success(let usage):
                    self.usage = usage
                case .failure(let error):
                    if let apiError = error as? APIError {
                        switch apiError {
                        case .invalidURL:
                            self.errorMessage = "The API URL is invalid."
                        case .noData:
                            self.errorMessage = "No data received from the API."
                        case .decodingError(let decodingError):
                            self.errorMessage = "Failed to decode API response: \(decodingError.localizedDescription)"
                        case .authenticationError(let message):
                            self.errorMessage = "Authentication failed: \(message)"
                        case .oauthTokenExpired(let message):
                            // Try to reload token from keychain (user might have refreshed it externally)
                            if let newKey = KeychainManager.shared.get(), newKey != self.apiKey {
                                self.apiKey = newKey
                                self.fetchUsage()
                                return
                            }
                            self.errorMessage = "Token expired: \(message)"
                        }
                    } else {
                        self.errorMessage = error.localizedDescription
                    }
                }
            }
        }
    }

    public func reloadFromKeychain() {
        if let savedKey = KeychainManager.shared.get() {
            self.apiKey = savedKey
            fetchUsage()
        }
    }
    
    private func formatDate(_ dateString: String) -> String? {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = formatter.date(from: dateString) {
            let outputFormatter = DateFormatter()
            outputFormatter.dateStyle = .medium
            outputFormatter.timeStyle = .short
            return outputFormatter.string(from: date)
        }
        return nil
    }
}

