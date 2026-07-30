//
//  BudgetsView.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI

/// Tab root for monthly budgets: a month selector, per-category progress cards
/// with over-budget warnings, add/edit/delete, and a "More" menu to reach
/// Categories and Accounts management.
struct BudgetsView: View {
    @Environment(AppEnvironment.self) private var environment
    @Environment(Router.self) private var router
    @State private var model: BudgetsViewModel?
    @State private var editor: BudgetEditorView.Mode?

    var body: some View {
        Group {
            if let model {
                content(model: model)
            } else {
                LoadingView()
            }
        }
        .navigationTitle("Budgets")
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Menu {
                    Button {
                        router.push(.categories)
                    } label: {
                        Label("Manage Categories", systemImage: "tag")
                    }
                    Button {
                        router.push(.accounts)
                    } label: {
                        Label("Manage Accounts", systemImage: "creditcard")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
                .accessibilityLabel("More")
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button { editor = .add } label: { Image(systemName: "plus") }
                    .accessibilityLabel("Add Budget")
            }
        }
        .sheet(item: $editor) { mode in
            if let model {
                BudgetEditorView(
                    mode: mode,
                    month: model.selectedMonth,
                    currencyCode: model.currencyCode,
                    availableCategories: model.availableCategoriesForNewBudget,
                    categoryName: { model.category(for: $0)?.name },
                    onSave: { budget, isNew in model.save(budget, isNew: isNew) }
                )
            }
        }
        .task {
            let created = model ?? {
                let vm = BudgetsViewModel(environment: environment)
                self.model = vm
                return vm
            }()
            await created.observe()
        }
    }

    @ViewBuilder
    private func content(model: BudgetsViewModel) -> some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.md) {
                MonthSelector(month: Binding(
                    get: { model.selectedMonth },
                    set: { model.selectMonth($0) }
                ))

                if model.progress.isEmpty {
                    EmptyStateView(
                        systemImage: "chart.pie",
                        title: "No Budgets",
                        message: "Set a monthly budget for a category to track your spending against it.",
                        actionTitle: "Add Budget",
                        action: { editor = .add }
                    )
                    .frame(minHeight: 320)
                } else {
                    summaryHeader(model: model)
                    ForEach(model.progress) { item in
                        Button {
                            editor = .edit(item.budget)
                        } label: {
                            BudgetProgressCard(progress: item)
                        }
                        .buttonStyle(.plain)
                        .contextMenu {
                            Button(role: .destructive) {
                                model.delete(id: item.budget.id)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                }
            }
            .padding(Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .background(Theme.Colors.background)
        .alert(
            "Something went wrong",
            isPresented: Binding(
                get: { model.errorMessage != nil },
                set: { if !$0 { model.errorMessage = nil } }
            )
        ) {
            Button("OK", role: .cancel) { model.errorMessage = nil }
        } message: {
            Text(model.errorMessage ?? "")
        }
    }

    private func summaryHeader(model: BudgetsViewModel) -> some View {
        CardContainer {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Spent")
                        .font(Theme.Typography.caption)
                        .foregroundStyle(Theme.Colors.secondaryText)
                    Text(model.totalSpent.formatted)
                        .font(.headline)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("Budgeted")
                        .font(Theme.Typography.caption)
                        .foregroundStyle(Theme.Colors.secondaryText)
                    Text(model.totalLimit.formatted)
                        .font(.headline)
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        BudgetsView()
            .environment(AppEnvironment.preview())
            .environment(Router())
    }
}
