//
//  SpendButton.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI

/// The app's standard button, with primary and secondary styles.
///
/// Centralizing the button here keeps call sites terse and guarantees
/// consistent sizing, corner radius, and Dynamic Type behavior everywhere.
struct SpendButton: View {
    enum Style {
        case primary
        case secondary
    }

    let title: String
    var systemImage: String?
    var style: Style = .primary
    var isEnabled: Bool = true
    let action: () -> Void

    init(
        _ title: String,
        systemImage: String? = nil,
        style: Style = .primary,
        isEnabled: Bool = true,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.style = style
        self.isEnabled = isEnabled
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                if let systemImage {
                    Image(systemName: systemImage)
                }
                Text(title)
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, Theme.Spacing.md)
        }
        .foregroundStyle(foreground)
        .background(background)
        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.md, style: .continuous))
        .opacity(isEnabled ? 1 : 0.5)
        .disabled(!isEnabled)
    }

    private var foreground: Color {
        style == .primary ? .white : Theme.Colors.accent
    }

    private var background: Color {
        style == .primary ? Theme.Colors.accent : Theme.Colors.accent.opacity(0.12)
    }
}

#Preview {
    VStack(spacing: Theme.Spacing.md) {
        SpendButton("Save", systemImage: "checkmark") {}
        SpendButton("Cancel", style: .secondary) {}
        SpendButton("Disabled", isEnabled: false) {}
    }
    .padding()
}
