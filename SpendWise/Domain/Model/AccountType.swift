//
//  AccountType.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

/// The kind of account a balance is held in.
enum AccountType: String, CaseIterable, Identifiable, Sendable {
    case cash
    case bank
    case wallet

    var id: String { rawValue }

    var title: String {
        switch self {
        case .cash: return "Cash"
        case .bank: return "Bank"
        case .wallet: return "Wallet"
        }
    }

    var iconName: String {
        switch self {
        case .cash: return "banknote"
        case .bank: return "building.columns"
        case .wallet: return "wallet.pass"
        }
    }
}
