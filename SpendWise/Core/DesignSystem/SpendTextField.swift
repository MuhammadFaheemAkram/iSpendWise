//
//  SpendTextField.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI

/// A labeled text field that shows an inline validation error beneath it.
/// Designed to sit inside a `Form` row.
struct SpendTextField: View {
    let title: String
    @Binding var text: String
    var placeholder: String = ""
    var error: String?
    var axis: Axis = .horizontal

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            TextField(placeholder.isEmpty ? title : placeholder, text: $text, axis: axis)
                .textInputAutocapitalization(.sentences)
            if let error {
                Text(error)
                    .font(Theme.Typography.caption)
                    .foregroundStyle(Theme.Colors.expense)
            }
        }
    }
}

#Preview {
    Form {
        SpendTextField(title: "Title", text: .constant(""), placeholder: "e.g. Groceries")
        SpendTextField(title: "Title", text: .constant("x"), error: "Title is required")
    }
}
