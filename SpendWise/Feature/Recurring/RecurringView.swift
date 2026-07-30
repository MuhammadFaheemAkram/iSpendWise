//
//  RecurringView.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI

/// Manage recurring transactions: enable/disable, preview upcoming dates, and
/// add/edit/delete. Reached from Settings.
struct RecurringView: View {
    @Environment(AppEnvironment.self) private var environment
    @State private var model: RecurringViewModel?
    @State private var editor: RecurringEditorView.Mode?

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter
    }()

    var body: some View {
        Group {
            if let model {
                content(model: model)
            } else {
                LoadingView()
            }
        }
        .navigationTitle("Recurring")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { editor = .add } label: { Image(systemName: "plus") }
                    .accessibilityLabel("Add Recurring")
            }
        }
        .sheet(item: $editor) { mode in
            if let model {
                RecurringEditorView(
                    mode: mode,
                    currencyCode: model.currencyCode,
                    categories: model.categories(),
                    accounts: model.accounts(),
                    onSave: { recurring, isNew in model.save(recurring, isNew: isNew) }
                )
            }
        }
        .task {
            let created = model ?? {
                let vm = RecurringViewModel(environment: environment)
                self.model = vm
                return vm
            }()
            await created.observe()
        }
    }

    @ViewBuilder
    private func content(model: RecurringViewModel) -> some View {
        if model.items.isEmpty {
            EmptyStateView(
                systemImage: "arrow.triangle.2.circlepath",
                title: "No Recurring Transactions",
                message: "Set up weekly or monthly income and expenses to preview what's coming up.",
                actionTitle: "Add Recurring",
                action: { editor = .add }
            )
        } else {
            List {
                ForEach(model.items) { item in
                    Button {
                        editor = .edit(item)
                    } label: {
                        row(item, model: model)
                    }
                    .buttonStyle(.plain)
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            model.delete(id: item.id)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            }
        }
    }

    private func row(_ item: RecurringTransaction, model: RecurringViewModel) -> some View {
        let category = model.categoriesById[item.categoryId]
        let tint = Color(hex: category?.colorHex ?? "#8E8E93")
        let sign = item.type == .income ? "+" : "-"
        let next = model.upcoming(for: item, count: 1).first

        return VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack(spacing: Theme.Spacing.md) {
                ZStack {
                    Circle().fill(tint.opacity(0.15))
                    Image(systemName: category?.iconName ?? "arrow.triangle.2.circlepath").foregroundStyle(tint)
                }
                .frame(width: 36, height: 36)

                VStack(alignment: .leading, spacing: 2) {
                    Text(item.title).font(Theme.Typography.headline)
                    Text("\(item.frequency.title) • \(category?.name ?? "—")")
                        .font(Theme.Typography.caption)
                        .foregroundStyle(Theme.Colors.secondaryText)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text(sign + item.amount.formatted)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(item.type == .income ? Theme.Colors.income : Theme.Colors.primaryText)
                    Toggle("", isOn: Binding(
                        get: { item.isEnabled },
                        set: { _ in model.toggle(item) }
                    ))
                    .labelsHidden()
                }
            }

            if item.isEnabled, let next {
                Text("Next: \(Self.dateFormatter.string(from: next))")
                    .font(Theme.Typography.caption)
                    .foregroundStyle(Theme.Colors.accent)
            } else if !item.isEnabled {
                Text("Paused")
                    .font(Theme.Typography.caption)
                    .foregroundStyle(Theme.Colors.secondaryText)
            }
        }
        .padding(.vertical, Theme.Spacing.xs)
    }
}

#Preview {
    NavigationStack {
        RecurringView().environment(AppEnvironment.preview())
    }
}
