//
//  CategoryStyle.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI

/// Curated icon and color choices for the category editor, plus small pickers
/// that present them as selectable grids.
enum CategoryStyle {
    static let icons: [String] = [
        "fork.knife", "cart.fill", "bag.fill", "car.fill", "fuelpump.fill",
        "house.fill", "bolt.fill", "wifi", "phone.fill", "cross.case.fill",
        "heart.fill", "pills.fill", "gamecontroller.fill", "film.fill", "music.note",
        "airplane", "gift.fill", "pawprint.fill", "graduationcap.fill", "dumbbell.fill",
        "dollarsign.circle.fill", "briefcase.fill", "laptopcomputer", "creditcard.fill", "banknote.fill"
    ]

    static let colors: [String] = [
        "#FF3B30", "#FF9500", "#FFCC00", "#34C759", "#30D158",
        "#5AC8FA", "#007AFF", "#5856D6", "#AF52DE", "#FF2D55",
        "#A2845E", "#8E8E93"
    ]
}

/// A grid of SF Symbol choices for a category.
struct IconPickerGrid: View {
    @Binding var selection: String
    var tint: Color = Theme.Colors.accent

    private let columns = Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.sm), count: 6)

    var body: some View {
        LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
            ForEach(CategoryStyle.icons, id: \.self) { icon in
                Button {
                    selection = icon
                } label: {
                    Image(systemName: icon)
                        .font(.system(size: 18))
                        .frame(width: 40, height: 40)
                        .foregroundStyle(selection == icon ? .white : Theme.Colors.primaryText)
                        .background(selection == icon ? tint : Theme.Colors.separator.opacity(0.25))
                        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.sm, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
    }
}

/// A grid of color swatches for a category.
struct ColorPickerGrid: View {
    @Binding var selection: String

    private let columns = Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.sm), count: 6)

    var body: some View {
        LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
            ForEach(CategoryStyle.colors, id: \.self) { hex in
                Button {
                    selection = hex
                } label: {
                    Circle()
                        .fill(Color(hex: hex))
                        .frame(width: 36, height: 36)
                        .overlay {
                            if selection == hex {
                                Image(systemName: "checkmark")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(.white)
                            }
                        }
                        .overlay(
                            Circle().strokeBorder(Theme.Colors.primaryText.opacity(selection == hex ? 0.4 : 0), lineWidth: 2)
                        )
                }
                .buttonStyle(.plain)
            }
        }
    }
}
