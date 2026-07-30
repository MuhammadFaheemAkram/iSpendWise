//
//  StateViews.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI

/// Every async surface in the app renders one of four states —
/// loading / success / empty / error. These reusable views cover the three
/// non-success states so features stay consistent and free of boilerplate.

// MARK: - Loading

struct LoadingView: View {
    var message: String = "Loading…"

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            ProgressView()
            Text(message)
                .font(Theme.Typography.caption)
                .foregroundStyle(Theme.Colors.secondaryText)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Empty

struct EmptyStateView: View {
    let systemImage: String
    let title: String
    var message: String?
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Image(systemName: systemImage)
                .font(.system(size: 48))
                .foregroundStyle(Theme.Colors.secondaryText)
            Text(title)
                .font(Theme.Typography.headline)
                .multilineTextAlignment(.center)
            if let message {
                Text(message)
                    .font(Theme.Typography.body)
                    .foregroundStyle(Theme.Colors.secondaryText)
                    .multilineTextAlignment(.center)
            }
            if let actionTitle, let action {
                SpendButton(actionTitle, action: action)
                    .fixedSize()
                    .padding(.top, Theme.Spacing.sm)
            }
        }
        .padding(Theme.Spacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Error

struct ErrorView: View {
    let message: String
    var retryAction: (() -> Void)?

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 48))
                .foregroundStyle(Theme.Colors.warning)
            Text("Something went wrong")
                .font(Theme.Typography.headline)
            Text(message)
                .font(Theme.Typography.body)
                .foregroundStyle(Theme.Colors.secondaryText)
                .multilineTextAlignment(.center)
            if let retryAction {
                SpendButton("Try Again", systemImage: "arrow.clockwise", action: retryAction)
                    .fixedSize()
                    .padding(.top, Theme.Spacing.sm)
            }
        }
        .padding(Theme.Spacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview("Empty") {
    EmptyStateView(
        systemImage: "tray",
        title: "No Transactions Yet",
        message: "Add your first transaction to get started.",
        actionTitle: "Add Transaction",
        action: {}
    )
}

#Preview("Error") {
    ErrorView(message: AppError.network.userMessage, retryAction: {})
}
