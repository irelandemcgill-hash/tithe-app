import SwiftUI

// MARK: - Color Hex Initializer

extension Color {
    /// Initialize a Color from a hex string (e.g. "1B3A2D" or "#1B3A2D").
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a: UInt64
        let r: UInt64
        let g: UInt64
        let b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Legacy Color Aliases (bridge to TitheColors)
// These exist for backward compatibility with onboarding screens.
// New code should use TitheColors directly.

extension Color {
    static let titheGreen = TitheColors.skyeDeep     // legacy → deep blue
    static let titheBrown = TitheColors.rouge         // legacy → rouge red
    static let titheCream = TitheColors.cream
    static let titheWarmCream = TitheColors.warmWhite
    static let titheChartreuse = TitheColors.skye     // legacy → Skye blue
    static let titheGold = TitheColors.skye           // legacy → Skye blue
    static let titheCreamMuted = TitheColors.cream.opacity(0.6)
}

// MARK: - Legacy Typography (bridge to TitheTypography)
// New code should use TitheTypography directly.

struct TitheFont {
    /// Display serif for headlines — Romelu Vomelu
    static func serif(_ size: CGFloat) -> Font {
        Font.custom("RomeluVomelu-Regular", size: size)
    }

    /// Clean sans for body — Royale Couture Sans
    static func body(_ size: CGFloat) -> Font {
        Font.custom("RoyaleCouture-Sans", size: size)
    }

    /// Sans at medium weight (Royale Couture Sans — single weight, same as body)
    static func medium(_ size: CGFloat) -> Font {
        Font.custom("RoyaleCouture-Sans", size: size)
    }

    /// Italic display — Romelu Vomelu Italic
    static func light(_ size: CGFloat) -> Font {
        Font.custom("RomeluVomelu-Italic", size: size)
    }

    /// Sans for emphasis (Royale Couture Sans)
    static func semibold(_ size: CGFloat) -> Font {
        Font.custom("RoyaleCouture-Sans", size: size)
    }

    /// Script for quotes and celebrations — Luxurious Script
    static func script(_ size: CGFloat) -> Font {
        Font.custom("LuxuriousScript-Regular", size: size)
    }

    /// Serif accent — Royale Couture Serif
    static func serifAccent(_ size: CGFloat) -> Font {
        Font.custom("RoyaleCouture-Serif", size: size)
    }
}

// MARK: - Shared Components

struct TitheContinueButton: View {
    let title: String
    var style: ButtonStyle = .primary
    let action: () -> Void

    enum ButtonStyle {
        case primary
        case secondary
        case subtle
    }

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(TitheFont.body(17))
                .tracking(1.5)
                .textCase(.uppercase)
                .foregroundColor(foregroundColor)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(backgroundColor)
                .cornerRadius(0)
                .overlay(
                    Rectangle()
                        .strokeBorder(borderColor, lineWidth: style == .secondary ? 1 : 0)
                )
        }
    }

    private var foregroundColor: Color {
        switch style {
        case .primary: return TitheColors.courtGreen
        case .secondary: return TitheColors.cream
        case .subtle: return TitheColors.cream.opacity(0.6)
        }
    }

    private var backgroundColor: Color {
        switch style {
        case .primary: return TitheColors.cream
        case .secondary: return .clear
        case .subtle: return .clear
        }
    }

    private var borderColor: Color {
        switch style {
        case .secondary: return TitheColors.cream.opacity(0.3)
        default: return .clear
        }
    }
}

struct ProgressDots: View {
    let total: Int
    let current: Int

    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<total, id: \.self) { index in
                Circle()
                    .fill(index == current ? TitheColors.cream : TitheColors.cream.opacity(0.25))
                    .frame(width: 6, height: 6)
                    .animation(.easeInOut(duration: 0.3), value: current)
            }
        }
    }
}
