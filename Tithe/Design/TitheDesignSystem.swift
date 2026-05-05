import SwiftUI

// MARK: - Color Tokens

enum TitheColors {

    // MARK: Raw Palette (mode-invariant primitives)

    static let courtGreen = Color(hex: "1B3A2D")
    static let forest = Color(hex: "2D5A3F")
    static let deepOlive = Color(hex: "1C261A")
    static let chartreuse = Color(hex: "B3BE54")
    static let ink = Color(hex: "0F0F0E")
    static let charcoal = Color(hex: "2A2A28")
    static let warmWhite = Color(hex: "FAF8F4")
    static let cream = Color(hex: "F5F0E8")
    static let sage = Color(hex: "7A8F7A")
    static let parchmentBorder = Color(hex: "D4CFC4")
    static let cognac = Color(hex: "8B5E3C")

    /// Dark green used across all onboarding screens — background fills and accent text.
    /// Single token to swap on brand integration day.
    static let onboardingDark = Color(hex: "1E2517")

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
                ? UIColor(Color(hex: "B3BE54").opacity(0.25))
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

    // MARK: Immersive (active session, always dark)

    static let immersiveBackground = Color(hex: "0D1A14")
    static let immersiveSurface = Color(hex: "142419")
    static let immersiveText = Color(hex: "FAF8F4")
    static let immersiveSubtle = Color(hex: "7A8F7A").opacity(0.60)
    static let holdProgress = Color(hex: "B3BE54")  // chartreuse for progress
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
