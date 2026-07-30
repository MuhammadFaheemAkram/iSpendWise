//
//  SettingsView.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI

/// Tab root for app settings: appearance, currency, month start, notifications,
/// links to management screens, and destructive data actions. Preferences are
/// `@AppStorage`-style (via the injected `SettingsStore`); destructive actions
/// require confirmation.
struct SettingsView: View {
    @Environment(AppEnvironment.self) private var environment
    @State private var model: SettingsViewModel?
    @State private var isConfirmingReset = false
    @State private var isConfirmingClear = false

    private static let currencyCodes = ["USD", "EUR", "GBP", "JPY", "CAD", "AUD", "INR", "PKR", "AED", "CNY"]

    var body: some View {
        Group {
            if let model {
                form(model: model)
            } else {
                LoadingView()
            }
        }
        .navigationTitle("Settings")
        .task {
            if model == nil {
                model = SettingsViewModel(environment: environment)
            }
        }
    }

    @ViewBuilder
    private func form(model: SettingsViewModel) -> some View {
        @Bindable var settings = model.settingsStore

        Form {
            Section("Appearance") {
                Picker("Theme", selection: $settings.appearance) {
                    ForEach(AppearanceMode.allCases) { Text($0.title).tag($0) }
                }
            }

            Section("Preferences") {
                Picker("Currency", selection: $settings.currencyCode) {
                    ForEach(Self.currencyCodes, id: \.self) { Text($0).tag($0) }
                }
                Picker("Month starts on", selection: $settings.monthStartDay) {
                    ForEach(1...28, id: \.self) { day in
                        Text("Day \(day)").tag(day)
                    }
                }
                Toggle("Reminders", isOn: Binding(
                    get: { settings.notificationsEnabled },
                    set: { newValue in Task { await model.setNotifications(newValue) } }
                ))
            }

            Section("Manage") {
                NavigationLink(value: Route.categories) {
                    Label("Categories", systemImage: "tag")
                }
                NavigationLink(value: Route.accounts) {
                    Label("Accounts", systemImage: "creditcard")
                }
                NavigationLink(value: Route.recurring) {
                    Label("Recurring", systemImage: "arrow.triangle.2.circlepath")
                }
            }

            Section("Data") {
                Button {
                    isConfirmingReset = true
                } label: {
                    Label("Reset Demo Data", systemImage: "arrow.clockwise")
                }
                Button(role: .destructive) {
                    isConfirmingClear = true
                } label: {
                    Label("Clear Local Data", systemImage: "trash")
                }
            }

            Section("About") {
                LabeledContent("Version", value: appVersion)
                LabeledContent("Build", value: "SpendWise")
            }
        }
        .disabled(model.isWorking)
        .overlay {
            if model.isWorking { LoadingView(message: "Working…") }
        }
        .confirmationDialog("Reset demo data?", isPresented: $isConfirmingReset, titleVisibility: .visible) {
            Button("Reset", role: .destructive) { Task { await model.resetDemoData() } }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This replaces your current data with the sample data set.")
        }
        .confirmationDialog("Clear all local data?", isPresented: $isConfirmingClear, titleVisibility: .visible) {
            Button("Clear", role: .destructive) { model.clearLocalData() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This permanently deletes everything on this device.")
        }
        .alert(
            "SpendWise",
            isPresented: Binding(
                get: { model.infoMessage != nil },
                set: { if !$0 { model.infoMessage = nil } }
            )
        ) {
            Button("OK", role: .cancel) { model.infoMessage = nil }
        } message: {
            Text(model.infoMessage ?? "")
        }
    }

    private var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        return version
    }
}

#Preview {
    NavigationStack {
        SettingsView().environment(AppEnvironment.preview())
    }
}
