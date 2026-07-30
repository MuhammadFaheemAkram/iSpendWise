//
//  AppError.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

/// The single error type surfaced to the UI layer.
///
/// Lower layers (networking, persistence) map their concrete failures into
/// one of these cases so that views only ever reason about a small, stable
/// set of user-facing error states.
enum AppError: Error, Equatable, Sendable {
    case network
    case decoding
    case persistence
    case notFound
    case validation(String)
    case unknown

    /// A human-readable message suitable for display in an `ErrorView`.
    var userMessage: String {
        switch self {
        case .network:
            return "We couldn't reach the server. Please try again."
        case .decoding:
            return "Something went wrong while reading the data."
        case .persistence:
            return "We couldn't save your changes. Please try again."
        case .notFound:
            return "We couldn't find what you were looking for."
        case .validation(let message):
            return message
        case .unknown:
            return "An unexpected error occurred."
        }
    }
}
