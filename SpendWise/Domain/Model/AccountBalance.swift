//
//  AccountBalance.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

/// An account paired with its *derived* live balance: the stored starting
/// balance plus the net of every transaction on the account.
struct AccountBalance: Identifiable, Sendable, Equatable {
    let account: Account
    let balance: Money

    var id: UUID { account.id }
}
