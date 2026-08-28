import SwiftUI
import FionaKit

extension Color {
    /// Hex string ("2563EB" or "#2563EB") to Color.
    /// Falls back to gray on malformed input rather than trapping — a bad
    /// brand hex should not crash a financial dashboard.
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        guard Scanner(string: cleaned).scanHexInt64(&value), cleaned.count == 6 else {
            self = .gray
            return
        }
        self.init(
            .sRGB,
            red: Double((value >> 16) & 0xFF) / 255,
            green: Double((value >> 8) & 0xFF) / 255,
            blue: Double(value & 0xFF) / 255,
            opacity: 1
        )
    }
}

enum Theme {
    // Palette lifted from the FIONA mockups.
    static let primary = Color(hex: "2563EB")
    static let primaryDark = Color(hex: "1D4ED8")
    static let primaryLight = Color(hex: "DBEAFE")

    static let positive = Color(hex: "10B981")
    static let negative = Color(hex: "EF4444")
    static let warning = Color(hex: "F59E0B")

    static let background = Color(hex: "F4F7FE")
    static let surface = Color.white
    static let surfaceAlt = Color(hex: "F8FAFC")

    static let textPrimary = Color(hex: "0F172A")
    static let textSecondary = Color(hex: "64748B")
    static let textTertiary = Color(hex: "94A3B8")
    static let separator = Color(hex: "E2E8F0")

    static let cardRadius: CGFloat = 18
    static let controlRadius: CGFloat = 14

    /// Colour for a signed figure: green for gains, red for losses.
    static func tint(for amount: Money) -> Color {
        amount.amount > 0 ? positive : (amount.amount < 0 ? negative : textSecondary)
    }

    static func tint(forPercent value: Double) -> Color {
        value > 0 ? positive : (value < 0 ? negative : textSecondary)
    }
}

// MARK: - Reusable modifiers

struct CardStyle: ViewModifier {
    var padding: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.surface)
            .clipShape(RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
            .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 4)
    }
}

extension View {
    func cardStyle(padding: CGFloat = 16) -> some View {
        modifier(CardStyle(padding: padding))
    }

    /// Full-bleed screen background matching the mockups.
    func screenBackground() -> some View {
        background(Theme.background.ignoresSafeArea())
    }
}
