import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

// MARK: - Hex Color Support

public extension Color {
    init(hex: String) {
        let sanitized = hex
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "#", with: "")

        var value: UInt64 = 0
        Scanner(string: sanitized).scanHexInt64(&value)

        let a, r, g, b: UInt64
        switch sanitized.count {
        case 3:
            (a, r, g, b) = (
                255,
                ((value >> 8) & 0xF) * 17,
                ((value >> 4) & 0xF) * 17,
                (value & 0xF) * 17
            )
        case 6:
            (a, r, g, b) = (
                255,
                (value >> 16) & 0xFF,
                (value >> 8) & 0xFF,
                value & 0xFF
            )
        case 8:
            (a, r, g, b) = (
                (value >> 24) & 0xFF,
                (value >> 16) & 0xFF,
                (value >> 8) & 0xFF,
                value & 0xFF
            )
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255.0,
            green: Double(g) / 255.0,
            blue: Double(b) / 255.0,
            opacity: Double(a) / 255.0
        )
    }
}

// MARK: - Serag Dual Palette (Dark Espresso & Gold / Light Warm Ivory & Antique Gold)

public struct SeragPalette: Sendable, Equatable {
    public let isDark: Bool

    public let canvas: Color
    public let card: Color
    public let secondarySurface: Color
    public let tertiarySurface: Color

    public let gold: Color
    public let softGold: Color
    public let warmBronze: Color
    public let emerald: Color

    public let primaryText: Color
    public let secondaryText: Color
    public let mutedText: Color

    public let glassTint: Color
    public let glassSelectedTint: Color
    public let hairline: Color
    public let specularHighlight: Color
    public let shadowColor: Color
    public let patternInk: Color

    /// Dark Mode — Deep Espresso & Royal Gold
    public static let dark = SeragPalette(
        isDark: true,
        canvas: Color(hex: "#1A0E08"),
        card: Color(hex: "#23150D"),
        secondarySurface: Color(hex: "#23150D"),
        tertiarySurface: Color(hex: "#2D1B12"),
        gold: Color(hex: "#D4AF37"),
        softGold: Color(hex: "#E7D4A0"),
        warmBronze: Color(hex: "#8B6A3E"),
        emerald: Color(hex: "#1E8A5A"),
        primaryText: Color(hex: "#F6F0E7"),
        secondaryText: Color(hex: "#D8C7AB"),
        mutedText: Color(hex: "#B59F82"),
        glassTint: Color(hex: "#2D1B12").opacity(0.46),
        glassSelectedTint: Color(hex: "#D4AF37").opacity(0.24),
        hairline: Color(hex: "#D4AF37").opacity(0.24),
        specularHighlight: Color(hex: "#E7D4A0").opacity(0.36),
        shadowColor: Color.black.opacity(0.42),
        patternInk: Color(hex: "#D4AF37")
    )

    /// Light Mode — Warm Ivory & Antique Gold
    public static let light = SeragPalette(
        isDark: false,
        canvas: Color(hex: "#FAF7F0"),
        card: Color(hex: "#FFFFFF"),
        secondarySurface: Color(hex: "#F5EFE4"),
        tertiarySurface: Color(hex: "#EDE4D4"),
        gold: Color(hex: "#C5A059"),
        softGold: Color(hex: "#E5CFA0"),
        warmBronze: Color(hex: "#5C4028"),
        emerald: Color(hex: "#1E7A56"),
        primaryText: Color(hex: "#2C2A29"),
        secondaryText: Color(hex: "#54402B"),
        mutedText: Color(hex: "#8A7358"),
        glassTint: Color(hex: "#FFFFFF").opacity(0.68),
        glassSelectedTint: Color(hex: "#C5A059").opacity(0.22),
        hairline: Color(hex: "#5C4028").opacity(0.14),
        specularHighlight: Color.white.opacity(0.88),
        shadowColor: Color(hex: "#5C4028").opacity(0.12),
        patternInk: Color(hex: "#C5A059")
    )

    public static func resolve(for colorScheme: ColorScheme) -> SeragPalette {
        colorScheme == .dark ? .dark : .light
    }

    public var goldGradient: LinearGradient {
        LinearGradient(
            colors: isDark
                ? [softGold, gold, Color(hex: "#A88424")]
                : [Color(hex: "#D8B66E"), gold, warmBronze],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    public var emeraldGradient: LinearGradient {
        LinearGradient(
            colors: [emerald, emerald.opacity(0.72)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    public var specularRimGradient: LinearGradient {
        LinearGradient(
            colors: isDark
                ? [specularHighlight, gold.opacity(0.20), Color.white.opacity(0.06)]
                : [specularHighlight, gold.opacity(0.30), warmBronze.opacity(0.08)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

// MARK: - Typography

public enum SeragFont: Sendable {
    public static func quran(size: CGFloat = 24) -> Font {
        .system(size: size, weight: .regular, design: .serif)
    }

    public static func hadith(size: CGFloat = 19) -> Font {
        .system(size: size, weight: .regular, design: .serif)
    }

    public static func calligraphicTitle(size: CGFloat = 26) -> Font {
        .system(size: size, weight: .bold, design: .serif)
    }

    public static func display(_ size: CGFloat = 28) -> Font {
        .system(size: size, weight: .bold, design: .rounded)
    }

    public static func title(_ size: CGFloat = 21) -> Font {
        .system(size: size, weight: .bold, design: .rounded)
    }

    public static func headline(_ size: CGFloat = 17) -> Font {
        .system(size: size, weight: .semibold, design: .rounded)
    }

    public static func subheadline(_ size: CGFloat = 15) -> Font {
        .system(size: size, weight: .medium, design: .rounded)
    }

    public static func body(_ size: CGFloat = 15) -> Font {
        .system(size: size, weight: .regular, design: .rounded)
    }

    public static func callout(_ size: CGFloat = 13) -> Font {
        .system(size: size, weight: .medium, design: .rounded)
    }

    public static func caption(_ size: CGFloat = 12) -> Font {
        .system(size: size, weight: .medium, design: .rounded)
    }
}

public enum SeragSpacing: Sendable {
    public static let xs: CGFloat = 8
    public static let sm: CGFloat = 12
    public static let md: CGFloat = 16
    public static let lg: CGFloat = 20
    public static let xl: CGFloat = 24
}

public enum SeragRadius: Sendable {
    public static let sm: CGFloat = 12
    public static let md: CGFloat = 16
    public static let lg: CGFloat = 22
    public static let xl: CGFloat = 28
}
