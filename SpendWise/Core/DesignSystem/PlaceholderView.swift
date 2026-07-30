//
//  PlaceholderView.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI

/// A simple "coming soon" screen used by feature roots and pushed routes
/// during the foundation phase, before each feature is implemented.
struct PlaceholderView: View {
    let title: String
    var systemImage: String = "hammer"
    var subtitle: String = "This feature arrives in a later phase."

    var body: some View {
        EmptyStateView(
            systemImage: systemImage,
            title: title,
            message: subtitle
        )
        .background(Theme.Colors.background)
        .navigationTitle(title)
    }
}

#Preview {
    NavigationStack {
        PlaceholderView(title: "Dashboard", systemImage: "square.grid.2x2")
    }
}
