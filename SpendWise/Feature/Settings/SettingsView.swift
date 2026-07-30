//
//  SettingsView.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI

/// Tab root for app settings.
///
/// Phase 1 shows a placeholder; Phase 6 adds appearance, currency, month
/// start day, notifications, and destructive data actions — all backed by
/// the injected `SettingsStore`.
struct SettingsView: View {
    var body: some View {
        PlaceholderView(
            title: "Settings",
            systemImage: "gearshape",
            subtitle: "Appearance, currency, and data options will appear here."
        )
        .navigationTitle("Settings")
    }
}

#Preview {
    NavigationStack { SettingsView() }
}
