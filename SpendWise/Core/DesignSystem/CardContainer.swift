//
//  CardContainer.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI

/// A rounded surface used to group related content into a card.
///
/// Feature cards (balance, summaries, budget progress) build on top of this
/// so padding, background, and corner radius stay consistent app-wide.
struct CardContainer<Content: View>: View {
    var padding: CGFloat = Theme.Spacing.md
    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.Colors.surface)
            .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.lg, style: .continuous))
    }
}

#Preview {
    CardContainer {
        VStack(alignment: .leading) {
            Text("Balance").font(Theme.Typography.caption)
            Text("$1,250.00").font(Theme.Typography.amount)
        }
    }
    .padding()
    .background(Theme.Colors.background)
}
