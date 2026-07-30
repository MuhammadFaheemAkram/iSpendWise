//
//  CategoryChip.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI

/// A small pill showing a category's icon and name in its own color. Used in
/// filters and category pickers.
struct CategoryChip: View {
    let name: String
    let iconName: String
    let colorHex: String
    var isSelected: Bool = false

    private var tint: Color { Color(hex: colorHex) }

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Image(systemName: iconName)
            Text(name)
                .lineLimit(1)
        }
        .font(.subheadline.weight(.medium))
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
        .foregroundStyle(isSelected ? .white : tint)
        .background(isSelected ? tint : tint.opacity(0.12))
        .clipShape(Capsule())
    }
}

#Preview {
    HStack {
        CategoryChip(name: "Food", iconName: "fork.knife", colorHex: "#FF9500")
        CategoryChip(name: "Salary", iconName: "dollarsign.circle.fill", colorHex: "#34C759", isSelected: true)
    }
    .padding()
}
