//
//  StoreNotifier.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import Foundation

/// A tiny main-actor broadcaster that lets SwiftData-backed repositories push
/// change notifications to their `AsyncStream` subscribers.
///
/// All repositories share one notifier, so any write (from any repository)
/// re-emits every open stream. This is what makes derived views — the
/// dashboard summary, budget progress, account balances — stay in sync with
/// a single source of truth without each layer polling.
@MainActor
final class StoreNotifier {
    private var handlers: [UUID: @MainActor () -> Void] = [:]

    /// Registers a change handler and returns a token used to remove it.
    func subscribe(_ handler: @escaping @MainActor () -> Void) -> UUID {
        let token = UUID()
        handlers[token] = handler
        return token
    }

    func unsubscribe(_ token: UUID) {
        handlers[token] = nil
    }

    /// Notifies all current subscribers that the store changed.
    func notify() {
        for handler in handlers.values {
            handler()
        }
    }
}
