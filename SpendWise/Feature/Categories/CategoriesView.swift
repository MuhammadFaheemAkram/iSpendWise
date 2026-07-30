//
//  CategoriesView.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI

/// Manage categories: grouped by type, add/edit via a sheet, delete via swipe
/// (blocked with a message when the category is in use). Reached from the
/// Budgets "More" menu.
struct CategoriesView: View {
    @Environment(AppEnvironment.self) private var environment
    @State private var model: CategoriesViewModel?
    @State private var editor: CategoryEditorView.Mode?

    var body: some View {
        Group {
            if let model {
                content(model: model)
            } else {
                LoadingView()
            }
        }
        .navigationTitle("Categories")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { editor = .add } label: { Image(systemName: "plus") }
                    .accessibilityLabel("Add Category")
            }
        }
        .sheet(item: $editor) { mode in
            CategoryEditorView(mode: mode) { category, isNew in
                model?.save(category, isNew: isNew)
            }
        }
        .task {
            let created = model ?? {
                let vm = CategoriesViewModel(environment: environment)
                self.model = vm
                return vm
            }()
            await created.observe()
        }
    }

    @ViewBuilder
    private func content(model: CategoriesViewModel) -> some View {
        Group {
            if model.categories.isEmpty {
                EmptyStateView(
                    systemImage: "tag",
                    title: "No Categories",
                    message: "Add a category to organize your spending.",
                    actionTitle: "Add Category",
                    action: { editor = .add }
                )
            } else {
                List {
                    section(title: "Expense", categories: model.expenseCategories, model: model)
                    section(title: "Income", categories: model.incomeCategories, model: model)
                }
            }
        }
        .alert(
            "Can't Delete",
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

    @ViewBuilder
    private func section(title: String, categories: [Category], model: CategoriesViewModel) -> some View {
        if !categories.isEmpty {
            Section(title) {
                ForEach(categories) { category in
                    Button {
                        editor = .edit(category)
                    } label: {
                        row(category)
                    }
                    .buttonStyle(.plain)
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            model.delete(id: category.id)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            }
        }
    }

    private func row(_ category: Category) -> some View {
        let tint = Color(hex: category.colorHex)
        return HStack(spacing: Theme.Spacing.md) {
            ZStack {
                Circle().fill(tint.opacity(0.15))
                Image(systemName: category.iconName).foregroundStyle(tint)
            }
            .frame(width: 36, height: 36)
            Text(category.name)
            Spacer()
        }
    }
}

#Preview {
    NavigationStack {
        CategoriesView().environment(AppEnvironment.preview())
    }
}
