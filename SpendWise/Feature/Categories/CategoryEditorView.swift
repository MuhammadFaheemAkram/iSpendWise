//
//  CategoryEditorView.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI

/// Add/edit form for a category: name, type, icon, and color. Collects input
/// and hands the built `Category` back via `onSave`; the parent view model
/// owns persistence.
struct CategoryEditorView: View {
    @Environment(\.dismiss) private var dismiss

    enum Mode: Identifiable {
        case add
        case edit(Category)
        var id: String {
            switch self {
            case .add: return "add"
            case .edit(let category): return "edit-\(category.id)"
            }
        }
    }

    let mode: Mode
    let onSave: (Category, Bool) -> Void

    @State private var name: String
    @State private var type: TransactionType
    @State private var iconName: String
    @State private var colorHex: String
    @State private var nameError: String?

    private let editingId: UUID?

    init(mode: Mode, onSave: @escaping (Category, Bool) -> Void) {
        self.mode = mode
        self.onSave = onSave
        switch mode {
        case .add:
            _name = State(initialValue: "")
            _type = State(initialValue: .expense)
            _iconName = State(initialValue: CategoryStyle.icons.first ?? "tag.fill")
            _colorHex = State(initialValue: CategoryStyle.colors.first ?? "#FF3B30")
            editingId = nil
        case .edit(let category):
            _name = State(initialValue: category.name)
            _type = State(initialValue: category.type)
            _iconName = State(initialValue: category.iconName)
            _colorHex = State(initialValue: category.colorHex)
            editingId = category.id
        }
    }

    private var tint: Color { Color(hex: colorHex) }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Spacer()
                        CategoryChip(name: name.isEmpty ? "Preview" : name, iconName: iconName, colorHex: colorHex, isSelected: true)
                        Spacer()
                    }
                    .listRowBackground(Color.clear)
                }

                Section("Details") {
                    SpendTextField(
                        title: "Name",
                        text: $name,
                        placeholder: "e.g. Groceries",
                        error: nameError
                    )
                    Picker("Type", selection: $type) {
                        ForEach(TransactionType.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Icon") {
                    IconPickerGrid(selection: $iconName, tint: tint)
                        .padding(.vertical, Theme.Spacing.xs)
                }

                Section("Color") {
                    ColorPickerGrid(selection: $colorHex)
                        .padding(.vertical, Theme.Spacing.xs)
                }
            }
            .navigationTitle(editingId == nil ? "New Category" : "Edit Category")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save).fontWeight(.semibold)
                }
            }
        }
    }

    private func save() {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            nameError = "Name is required"
            return
        }
        let category = Category(
            id: editingId ?? UUID(),
            name: trimmed,
            type: type,
            iconName: iconName,
            colorHex: colorHex
        )
        onSave(category, editingId == nil)
        dismiss()
    }
}

#Preview {
    CategoryEditorView(mode: .add) { _, _ in }
}
