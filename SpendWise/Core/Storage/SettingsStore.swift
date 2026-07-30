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
/// The properties are *stored* (not computed) so the `@Observable` macro tracks
/// them and SwiftUI re-renders on change; each `didSet` persists to
/// `UserDefaults`. Initial values are loaded once in `init` (where `didSet`
/// does not fire).
@Observable
@MainActor
final class SettingsStore {
    @ObservationIgnored private let defaults: UserDefaults

    private enum Keys {
        static let appearance = "settings.appearance"
        static let currencyCode = "settings.currencyCode"
        static let monthStartDay = "settings.monthStartDay"
        static let notificationsEnabled = "settings.notificationsEnabled"
    }

    var appearance: AppearanceMode {
        didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) }
    }

    var currencyCode: String {
        didSet { defaults.set(currencyCode, forKey: Keys.currencyCode) }
    }

    /// Day of the month a budgeting period begins on (1–28).
    var monthStartDay: Int {
        didSet { defaults.set(monthStartDay, forKey: Keys.monthStartDay) }
    }

    var notificationsEnabled: Bool {
        didSet { defaults.set(notificationsEnabled, forKey: Keys.notificationsEnabled) }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.appearance = AppearanceMode(rawValue: defaults.string(forKey: Keys.appearance) ?? "") ?? .system
        self.currencyCode = defaults.string(forKey: Keys.currencyCode) ?? "USD"
        let storedDay = defaults.integer(forKey: Keys.monthStartDay)
        self.monthStartDay = storedDay == 0 ? 1 : storedDay
        self.notificationsEnabled = defaults.bool(forKey: Keys.notificationsEnabled)
    }
}
