//
//  Account.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

/// A wallet or account that holds money.
///
/// `balance` is a stored *starting* balance from the seed; the live balance
/// shown in the UI is derived by adding the net of the account's transactions
/// (a use case introduced in Phase 5), keeping derived figures out of storage.
struct Account: Identifiable, Sendable, Equatable, Hashable {
    let id: UUID
    var name: String
    var type: AccountType
    var balance: Money

    init(
        id: UUID = UUID(),
        name: String,
        type: AccountType,
        balance: Money
    ) {
        self.id = id
        self.name = name
        self.type = type
        self.balance = balance
    }
}
