//
//  TransactionsView.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI

/// Tab root for the transactions list.
///
/// Phase 1 shows a placeholder; Phase 3 adds the list, search, filter, sort,
/// and swipe-to-delete, with a `+` entry into the add-transaction flow.
struct TransactionsView: View {
    var body: some View {
        PlaceholderView(
            title: "Transactions",
            systemImage: "list.bullet.rectangle",
            subtitle: "All your income and expenses will be listed and searchable here."
        )
        .navigationTitle("Transactions")
    }
}

#Preview {
    NavigationStack { TransactionsView() }
}
