//
//  MoneyTests.swift
//  SpendWiseTests
//
//  Created by BitFuse on 30/07/2026.
//

import Testing
import Foundation
@testable import SpendWise

@Suite("Money value type")
struct MoneyTests {
    @Test("zero has a zero amount and given currency")
    func zero() {
        let money = Money.zero(currencyCode: "EUR")
        #expect(money.amount == 0)
        #expect(money.currencyCode == "EUR")
    }

    @Test("addition and subtraction keep the currency")
    func arithmetic() {
        let a = Money(amount: 100, currencyCode: "USD")
        let b = Money(amount: 40.50, currencyCode: "USD")
        #expect((a + b).amount == Decimal(string: "140.50"))
        #expect((a - b).amount == Decimal(string: "59.50"))
        #expect((a + b).currencyCode == "USD")
    }

    @Test("decimal amounts stay exact")
    func exactDecimals() {
        let sum = Money(amount: Decimal(string: "0.1")!)
            + Money(amount: Decimal(string: "0.2")!)
        #expect(sum.amount == Decimal(string: "0.3"))
    }

    @Test("formatted string is non-empty")
    func formatting() {
        #expect(!Money(amount: 1250, currencyCode: "USD").formatted.isEmpty)
    }
}
