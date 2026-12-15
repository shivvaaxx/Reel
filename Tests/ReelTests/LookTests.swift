import AppKit
import SwiftUI
import Testing
@testable import Reel

@Suite("Look colors")
struct LookTests {
    @Test func studioColorsMatchBothAppearances() throws {
        let cases: [(Color, UInt, CGFloat)] = [
            (Look.Colors.canvas(dark: false), 0xECE5D6, 1), (Look.Colors.canvas(dark: true), 0x18181A, 1),
            (Look.Colors.elevated(dark: false), 0xE3DBC9, 1), (Look.Colors.elevated(dark: true), 0x202023, 1),
            (Look.Colors.ink(dark: false), 0x18181A, 1), (Look.Colors.ink(dark: true), 0xECE5D6, 1),
            (Look.Colors.mutedInk(dark: false), 0x4C4A45, 1), (Look.Colors.mutedInk(dark: true), 0xB9B3A6, 1),
            (Look.Colors.accentText(dark: false), 0xB51A0D, 1), (Look.Colors.accentText(dark: true), 0xFF695B, 1),
            (Look.Colors.field(dark: false), 0xF6F1E5, 0.78), (Look.Colors.field(dark: true), 0x000000, 0.24),
            (Look.Colors.wash(dark: false), 0x3C2D14, 0.065), (Look.Colors.wash(dark: true), 0xECE5D6, 0.055),
        ]
        for (color, hex, alpha) in cases {
            let rgb = try #require(NSColor(color).usingColorSpace(.sRGB))
            #expect(abs(rgb.redComponent - CGFloat((hex >> 16) & 255) / 255) < 0.001)
            #expect(abs(rgb.greenComponent - CGFloat((hex >> 8) & 255) / 255) < 0.001)
            #expect(abs(rgb.blueComponent - CGFloat(hex & 255) / 255) < 0.001)
            #expect(abs(rgb.alphaComponent - alpha) < 0.001)
        }
    }
}
