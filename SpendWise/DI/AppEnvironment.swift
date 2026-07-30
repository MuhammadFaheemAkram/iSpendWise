//
//  AppEnvironment.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI
import Observation

/// The single composition root for SpendWise.
///
/// `AppEnvironment` is where concrete implementations are wired together and
/// handed to the UI via SwiftUI's `@Environment`. It follows protocol-based
/// constructor injection: features depend on abstractions, and this type
/// decides which real (or fake) implementations satisfy them.
///
/// In Phase 1 it owns the `SettingsStore`. Later phases add repositories and
/// use cases here (backed by SwiftData and the fake finance service) without
/// changing how features reach for their dependencies.
@Observable
@MainActor
final class AppEnvironment {
    let settingsStore: SettingsStore

    init(settingsStore: SettingsStore) {
        self.settingsStore = settingsStore
    }

    /// The production composition used by the running app.
    static func live() -> AppEnvironment {
        AppEnvironment(settingsStore: SettingsStore())
    }

    /// An isolated composition for previews and tests (in-memory defaults).
    static func preview() -> AppEnvironment {
        let defaults = UserDefaults(suiteName: "preview.spendwise") ?? .standard
        return AppEnvironment(settingsStore: SettingsStore(defaults: defaults))
    }
}
