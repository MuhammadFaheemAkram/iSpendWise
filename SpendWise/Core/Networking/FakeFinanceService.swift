//
//  FakeFinanceService.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

/// A fake `FinanceService` backed by bundled JSON.
///
/// Simulates network latency with `Task.sleep` and exposes an easy error
/// toggle (disabled by default) so error states can be exercised. Because it
/// decodes from a resource and returns plain DTOs, it is fully deterministic
/// and testable.
final class FakeFinanceService: FinanceService {
    private let shouldThrowError: Bool
    private let bundle: Bundle
    private let latency: Duration

    init(
        shouldThrowError: Bool = false,
        bundle: Bundle = .main,
        latency: Duration = .milliseconds(600)
    ) {
        self.shouldThrowError = shouldThrowError
        self.bundle = bundle
        self.latency = latency
    }

    func seedData() async throws -> FinanceSeedDTO {
        try await Task.sleep(for: latency)
        if shouldThrowError { throw AppError.network }
        return try Self.decode("finance_seed", from: bundle)
    }

    /// Decodes a bundled JSON resource into a `FinanceSeedDTO`.
    static func decode(_ resource: String, from bundle: Bundle) throws -> FinanceSeedDTO {
        guard let url = bundle.url(forResource: resource, withExtension: "json") else {
            throw AppError.notFound
        }
        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return try decoder.decode(FinanceSeedDTO.self, from: data)
        } catch let error as AppError {
            throw error
        } catch {
            throw AppError.decoding
        }
    }
}
