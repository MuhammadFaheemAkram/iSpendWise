//
//  FinanceService.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

/// The remote data source abstraction.
///
/// Modeled after a Retrofit-style API so a real `URLSession` implementation
/// could drop in later without changing callers. In SpendWise it only ever
/// *seeds* demo data — the SwiftData store remains the single source of truth.
protocol FinanceService: Sendable {
    func seedData() async throws -> FinanceSeedDTO
}
