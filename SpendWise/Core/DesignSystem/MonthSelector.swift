//
//  MonthSelector.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI

/// A stepper for moving between months. Binds to a `yyyy-MM` key and prevents
/// navigating into the future (there's no data there to show).
struct MonthSelector: View {
    @Binding var month: String

    var body: some View {
        HStack {
            button(systemImage: "chevron.left") {
                month = MonthKey.adding(-1, to: month)
            }

            Spacer()

            Text(month.monthKeyDisplayName)
                .font(Theme.Typography.headline)
                .foregroundStyle(Theme.Colors.primaryText)
                .contentTransition(.numericText())

            Spacer()

            button(systemImage: "chevron.right") {
                month = MonthKey.adding(1, to: month)
            }
            .disabled(MonthKey.isCurrentOrFuture(month))
            .opacity(MonthKey.isCurrentOrFuture(month) ? 0.3 : 1)
        }
        .padding(.horizontal, Theme.Spacing.sm)
    }

    private func button(systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.Colors.accent)
                .frame(width: 44, height: 44)
        }
    }
}

#Preview {
    MonthSelector(month: .constant("2026-07"))
        .padding()
}
