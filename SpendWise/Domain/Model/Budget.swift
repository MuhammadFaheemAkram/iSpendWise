//
//  Budget.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

/// A monthly spending limit for a single category.
///
/// `limit` is stored; `spent` is a *derived* figure computed from the month's
/// transactions (Phase 5) and defaults to zero when a budget is read straight
/// from storage. `month` is a `yyyy-MM` key (see `Date.monthKey`).
struct Budget: Identifiable, Sendable, Equatable, Hashable {
    let id: UUID
    var categoryId: UUID
    var month: String
    var limit: Money
    var spent: Money

    init(
        id: UUID = UUID(),
        categoryId: UUID,
        month: String,
        limit: Money,
        spent: Money? = nil
    ) {
        self.id = id
        self.categoryId = categoryId
        self.month = month
        self.limit = limit
        self.spent = spent ?? Money.zero(currencyCode: limit.currencyCode)
    }
}
