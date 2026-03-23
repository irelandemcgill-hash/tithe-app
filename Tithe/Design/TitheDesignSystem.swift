import SwiftUI

// MARK: - Color Tokens

enum TitheColors {

    // MARK: Raw Palette (mode-invariant primitives)

    static let courtGreen = Color(hex: "1B3A2D")
    static let forest = Color(hex: "2D5A3F")
    static let deepOlive = Color(hex: "1C261A")
    static let heritageGold = Color(hex: "C5A55A")
    static let ink = Color(hex: "0F0F0E")
    static let charcoal = Color(hex: "2A2A28")
    static let warmWhite = Color(hex: "FAF8F4")
    static let cream = Color(hex: "F5F0E8")
    static let sage = Color(hex: "7A8F7A")
    static let parchmentBorder = Color(hex: "D4CFC4")
    static let cognac = Color(hex: "8B5E3C")
    static let titheChartreuse = Color(hex: "B3BE54")

    // MARK: Semantic Tokens (adaptive, mode-aware)

    static var background: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(Color(hex: "1C261A"))
                : UIColor(Color(hex: "F5F0E8"))
        })
    }

    static var surface: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(Color(hex: "2D5A3F"))
                : UIColor(Color(hex: "F0EDE7"))
        })
    }

    static var primaryText: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(Color(hex: "FAF8F4"))
                : UIColor(Color(hex: "0F0F0E"))
        })
    }

    static var secondaryText: Color {
        Color(hex: "7A8F7A")
    }

    static var accent: Color {
        Color(hex: "1B3A2D")
    }

    static var accentForeground: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(Color(hex: "FAF8F4"))
                : UIColor(Color(hex: "F5F0E8"))
        })
    }

    static var border: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(Color(hex: "C5A55A").opacity(0.25))
                : UIColor(Color(hex: "D4CFC4"))
        })
    }

    static var divider: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(Color(hex: "7A8F7A").opacity(0.20))
                : UIColor(Color(hex: "0F0F0E").opacity(0.08))
        })
    }

    static let immersiveBackground = Color(hex: "0D1A14")
    static let immersiveSurface = Color(hex: "142419")
    static let immersiveText = Color(hex: "FAF8F4")
    static let immersiveSubtle = Color(hex: "7A8F7A").opacity(0.60)
    static let holdProgress = Color(hex: "C5A55A")
}

// MARK: - Typography Tokens

struct TitheTypography {
    static let displayLarge = Font.custom("CormorantGaramond-SemiBold", size: 72)
    static let displayMedium = Font.custom("CormorantGaramond-SemiBold", size: 48)
    static let headlineLarge = Font.custom("CormorantGaramond-SemiBold", size: 32)
    static let headlineMedium = Font.custom("CormorantGaramond-SemiBold", size: 28)
    static let headlineSmall = Font.custom("CormorantGaramond-SemiBold", size: 24)
    static let headlineLight = Font.custom("CormorantGaramond-Light", size: 32)
    static let bodyLarge = Font.custom("Inter-Regular", size: 18)
    static let bodyMedium = Font.custom("Inter-Regular", size: 16)
    static let bodySmall = Font.custom("Inter-Regular", size: 15)
    static let bodyXSmall = Font.custom("Inter-Regular", size: 14)
    static let labelLarge = Font.custom("Inter-Medium", size: 17)
    static let labelMedium = Font.custom("Inter-Medium", size: 15)
    static let labelSmall = Font.custom("Inter-Medium", size: 14)
    static let labelXSmall = Font.custom("Inter-Medium", size: 13)
    static let captionLarge = Font.custom("Inter-Medium", size: 12)
    static let ctaLarge = Font.custom("CormorantGaramond-SemiBold", size: 22)
    static let ctaMedium = Font.custom("CormorantGaramond-SemiBold", size: 20)
}

// MARK: - Spacing & Layout Tokens

enum TitheSpacing {

    // MARK: Spacing

    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 20
    static let xxl: CGFloat = 24
    static let xxxl: CGFloat = 32
    static let bottom: CGFloat = 40
    static let safeBottom: CGFloat = 48
    static let onboardingHorizontal: CGFloat = 40
    static let onboardingBottom: CGFloat = 60

    // MARK: Corner Radii

    static let radiusSm: CGFloat = 8
    static let radiusMd: CGFloat = 12
    static let radiusLg: CGFloat = 20
    static let radiusPill: CGFloat = 24
    static let radiusNone: CGFloat = 0
}

// MARK: - Button Styles

struct TithePrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .opacity(configuration.isPressed ? 0.9 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}
