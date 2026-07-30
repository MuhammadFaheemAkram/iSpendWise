//
//  Color+Hex.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI

extension Color {
    /// Creates a color from a hex string such as `#FF9500` or `FF9500`.
    ///
    /// Categories persist their color as a hex string, so the design system
    /// needs a reliable way to turn that back into a SwiftUI `Color`. Falls
    /// back to gray for malformed input rather than crashing.
    init(hex: String) {
        let sanitized = hex.trimmingCharacters(in: .alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: sanitized).scanHexInt64(&value)

        let r, g, b: Double
        switch sanitized.count {
        case 6:
            r = Double((value & 0xFF0000) >> 16) / 255
            g = Double((value & 0x00FF00) >> 8) / 255
            b = Double(value & 0x0000FF) / 255
        default:
            r = 0.5; g = 0.5; b = 0.5
        }
        self.init(.sRGB, red: r, green: g, blue: b, opacity: 1)
    }
}
