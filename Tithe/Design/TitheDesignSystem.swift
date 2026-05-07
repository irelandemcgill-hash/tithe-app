import SwiftUI

// MARK: - Color Tokens

enum TitheColors {

    // MARK: Raw Palette — NVA Brand Identity (May 2026)
    //
    // Four-color system: Skye (blue), Rouge (red), Cream, Espresso (dark).
    // Replaces the previous green/chartreuse palette.

    // Skye — calm, confident blue. Primary brand color.
    static let skye = Color(hex: "C8D4E5")          // light — accent on dark, highlights
    static let skyeMid = Color(hex: "6F94B4")        // mid — tints, decorative
    static let skyeDeep = Color(hex: "3D5A73")       // deep — accent in light mode

    // Rouge — consequence, weight, action.
    static let rouge = Color(hex: "9B332A")          // mid — primary red
    static let rougeDark = Color(hex: "69161D")      // deep — dark contexts

    // Cream — warmth, light backgrounds, body.
    static let cream = Color(hex: "FAF6EE")
    static let warmWhite = Color(hex: "FFFAF5")      // lightest — dark mode text

    // Espresso — dark backgrounds, light mode text.
    static let espresso = Color(hex: "2A2025")
    static let espressoDeep = Color(hex: "1E1A17")   // deepest dark bg

    // Neutrals
    static let stone = Color(hex: "8E8B87")          // warm gray — secondary text
    static let parchment = Color(hex: "D8D0C4")      // light borders

    /// Dark background used across all onboarding screens.
    static let onboardingDark = Color(hex: "1E1A17")

    // MARK: Legacy Aliases (map old names → new palette)
    // Preserves compatibility with screens that reference the old token names.

    static let courtGreen = skyeDeep
    static let forest = skyeMid
    static let deepOlive = espressoDeep
    static let chartreuse = skye
    static let ink = espresso
    static let charcoal = Color(hex: "332D30")
    static let sage = stone
    static let parchmentBorder = parchment
    static let cognac = rouge

    // MARK: Semantic Tokens (adaptive, mode-aware)

    static var background: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(Color(hex: "1E1A17"))
                : UIColor(Color(hex: "FAF6EE"))
        })
    }

    static var surface: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(Color(hex: "2D2824"))
                : UIColor(Color(hex: "F0EDE7"))
        })
    }

    static var primaryText: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(Color(hex: "FFFAF5"))
                : UIColor(Color(hex: "2A2025"))
        })
    }

    static var secondaryText: Color {
        Color(hex: "8E8B87")
    }

    static var accent: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(Color(hex: "C8D4E5"))
                : UIColor(Color(hex: "2A2025"))
        })
    }

    static var accentForeground: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(Color(hex: "2A2025"))
                : UIColor(Color(hex: "FAF6EE"))
        })
    }

    static var border: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(Color(hex: "C8D4E5").opacity(0.20))
                : UIColor(Color(hex: "D8D0C4"))
        })
    }

    static var divider: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(Color(hex: "8E8B87").opacity(0.20))
                : UIColor(Color(hex: "2A2025").opacity(0.08))
        })
    }

    // MARK: Immersive (active session, always dark)

    static let immersiveBackground = Color(hex: "151210")
    static let immersiveSurface = Color(hex: "1E1A17")
    static let immersiveText = Color(hex: "FFFAF5")
    static let immersiveSubtle = Color(hex: "8E8B87").opacity(0.60)
    static let holdProgress = Color(hex: "C8D4E5")  // Skye for progress
}

// MARK: - Typography Tokens

struct TitheTypography {
    // Display — Romelu Vomelu (hero numbers, feature titles)
    static let displayLarge = Font.custom("RomeluVomelu-Regular", size: 72)
    static let displayMedium = Font.custom("RomeluVomelu-Regular", size: 48)
    static let displaySmall = Font.custom("RomeluVomelu-Regular", size: 56)

    // Headlines — Romelu Vomelu (section titles, screen headers)
    static let headlineLarge = Font.custom("RomeluVomelu-Regular", size: 32)
    static let headlineMedium = Font.custom("RomeluVomelu-Regular", size: 28)
    static let headlineSmall = Font.custom("RomeluVomelu-Regular", size: 24)
    static let headlineItalic = Font.custom("RomeluVomelu-Italic", size: 32)

    // Titles — Romelu Vomelu (priming screens, sub-section headers)
    static let titleLarge = Font.custom("RomeluVomelu-Regular", size: 26)

    // Subtitles — Romelu Vomelu Italic (descriptive, secondary emphasis)
    static let subtitleLarge = Font.custom("RomeluVomelu-Italic", size: 17)
    static let subtitleMedium = Font.custom("RomeluVomelu-Italic", size: 16)
    static let subtitleSmall = Font.custom("RomeluVomelu-Italic", size: 14)

    // Body — Royale Couture Sans
    static let bodyLarge = Font.custom("RoyaleCouture-Sans", size: 18)
    static let bodyMedium = Font.custom("RoyaleCouture-Sans", size: 16)
    static let bodySmall = Font.custom("RoyaleCouture-Sans", size: 15)
    static let bodyXSmall = Font.custom("RoyaleCouture-Sans", size: 14)

    // Labels — Royale Couture Sans (same family, used at label sizes)
    static let labelLarge = Font.custom("RoyaleCouture-Sans", size: 17)
    static let labelMedium = Font.custom("RoyaleCouture-Sans", size: 15)
    static let labelSmall = Font.custom("RoyaleCouture-Sans", size: 14)
    static let labelXSmall = Font.custom("RoyaleCouture-Sans", size: 13)
    static let captionLarge = Font.custom("RoyaleCouture-Sans", size: 12)
    static let captionSmall = Font.custom("RoyaleCouture-Sans", size: 11)

    // CTA — Romelu Vomelu (for buttons and calls to action)
    static let ctaLarge = Font.custom("RomeluVomelu-Regular", size: 22)
    static let ctaMedium = Font.custom("RomeluVomelu-Regular", size: 20)

    // Script — Luxurious Script (quotes, celebrations, sparingly)
    static let scriptLarge = Font.custom("LuxuriousScript-Regular", size: 28)
    static let scriptMedium = Font.custom("LuxuriousScript-Regular", size: 22)
    static let scriptSmall = Font.custom("LuxuriousScript-Regular", size: 18)

    // Serif accent — Royale Couture Serif (available for special labels)
    static let serifAccentLarge = Font.custom("RoyaleCouture-Serif", size: 20)
    static let serifAccentMedium = Font.custom("RoyaleCouture-Serif", size: 16)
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

// MARK: - Tithe Logo View

/// Displays the Tithe logo — uses the asset catalog image if available,
/// otherwise falls back to a styled text wordmark with glow.
struct TitheLogo: View {
    var size: CGFloat = 48
    var color: Color = TitheColors.cream

    var body: some View {
        if let _ = UIImage(named: "TitheLogo") {
            Image("TitheLogo")
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .foregroundColor(color)
                .frame(height: size * 0.67)
        } else {
            Text("TITHE")
                .font(.custom("RomeluVomelu-Regular", size: size))
                .tracking(size * 0.12)
                .foregroundColor(color)
                .shadow(color: color.opacity(0.3), radius: size * 0.25, x: 0, y: 0)
        }
    }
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
