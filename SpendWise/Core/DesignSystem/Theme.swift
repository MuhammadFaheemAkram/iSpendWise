//
//  Theme.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI

/// Central design tokens for SpendWise.
///
/// Keeping colors, spacing, radii, and typography in one namespace means the
/// whole app shares a single visual language and light/dark support comes for
/// free by leaning on system semantic colors where possible.
enum Theme {

    // MARK: - Colors

    enum Colors {
        /// Primary brand / accent color (mirrors the asset-catalog AccentColor).
        static let accent = Color.accentColor

        /// Semantic colors for financial direction.
        static let income = Color.green
        static let expense = Color.red
        static let warning = Color.orange

        /// Surfaces & text — resolved from system colors for automatic
        /// light/dark adaptation.
        static let background = Color(.systemGroupedBackground)
        static let surface = Color(.secondarySystemGroupedBackground)
        static let primaryText = Color(.label)
        static let secondaryText = Color(.secondaryLabel)
        static let separator = Color(.separator)
    }

    // MARK: - Spacing

    enum Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
    }

    // MARK: - Corner Radius

    enum Radius {
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
    }

    // MARK: - Typography

    enum Typography {
        static let largeTitle = Font.largeTitle.weight(.bold)
        static let title = Font.title2.weight(.semibold)
        static let headline = Font.headline
        static let body = Font.body
        static let caption = Font.caption
        static let amount = Font.system(.title, design: .rounded).weight(.bold)
    }
}
