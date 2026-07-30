//
//  SettingsStore.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI
import Observation

/// User-facing appearance preference. Backed by a raw string so it can persist
/// in `UserDefaults` and map cleanly to a SwiftUI `ColorScheme`.
enum AppearanceMode: String, CaseIterable, Identifiable, Sendable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: return "System"
        case .light: return "Light"
        case .dark: return "Dark"
        }
    }

    /// `nil` means "follow the system", which is what SwiftUI expects.
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

/// A single, observable home for simple preferences.
///
/// Views never touch `UserDefaults` directly (per the architecture rules) —
/// they read and mutate this store, which is injected through `AppEnvironment`.
/// It is `@Observable` so SwiftUI re-renders when a preference changes.
@Observable
@MainActor
final class SettingsStore {
    private let defaults: UserDefaults

    private enum Keys {
        static let appearance = "settings.appearance"
        static let currencyCode = "settings.currencyCode"
        static let monthStartDay = "settings.monthStartDay"
        static let notificationsEnabled = "settings.notificationsEnabled"
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    var appearance: AppearanceMode {
        get {
            AppearanceMode(rawValue: defaults.string(forKey: Keys.appearance) ?? "")
                ?? .system
        }
        set { defaults.set(newValue.rawValue, forKey: Keys.appearance) }
    }

    var currencyCode: String {
        get { defaults.string(forKey: Keys.currencyCode) ?? "USD" }
        set { defaults.set(newValue, forKey: Keys.currencyCode) }
    }

    /// Day of the month that a budgeting period begins on (1–28).
    var monthStartDay: Int {
        get {
            let stored = defaults.integer(forKey: Keys.monthStartDay)
            return stored == 0 ? 1 : stored
        }
        set { defaults.set(newValue, forKey: Keys.monthStartDay) }
    }

    var notificationsEnabled: Bool {
        get { defaults.bool(forKey: Keys.notificationsEnabled) }
        set { defaults.set(newValue, forKey: Keys.notificationsEnabled) }
    }
}
