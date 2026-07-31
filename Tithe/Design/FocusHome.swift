import SwiftUI

// MARK: - FocusHome design tokens
//
// Ported from the v2.1 worktree proof (`FocusHomeProof.swift`) on 2026-07-27
// as part of the pre-YC dashboard visual refresh. Founder rulings from the
// earlier design sessions are already baked in: blue-50 ground, espresso-800
// hero card, accessibility-corrected muted / chart tiers. See the proof file
// for the measured contrast rationales.
//
// These live in Design/ next to `AppDesignSystem.swift` so they share the same
// import path. The shipped tokens (`AppColor`, `AppFont`, `Space`, `Radius`)
// stay authoritative for the app at large; these tokens extend that system
// with the specific rungs and metrics the v2.1 dashboard needs and the base
// system doesn't yet carry.

// MARK: - Palette

enum FocusHomePalette {
    static let espresso900 = Color(hex: "#120C0C")
    static let espresso800 = Color(hex: "#1E1515")
    static let espresso700 = Color(hex: "#332525")
    static let espresso600 = Color(hex: "#514040")
    /// espresso-500 replaces the design system's espresso-400 on this surface:
    /// espresso-400 measured 3.00:1 on blue-50 / 2.94:1 on the card and failed
    /// WCAG 1.4.3 while carrying two of the most-read lines on the dashboard.
    /// This value is the ramp's missing 500 rung, derived by OKLCH interpolation.
    static let espresso500 = Color(hex: "#756464")
    static let espresso400 = Color(hex: "#9C8A8A")
    static let espresso300 = Color(hex: "#C2B6B2")

    static let blue50      = Color(hex: "#EEF6FD")
    static let blue100     = Color(hex: "#D7EBFA")
    static let blue500     = Color(hex: "#588AB4")
    static let blue600     = Color(hex: "#3E709D")

    static let butter100   = Color(hex: "#FFFBEC")
    static let butter200   = Color(hex: "#FFF6D0")

    static let red300      = Color(hex: "#B77068")

    static let bone100     = Color(hex: "#F1F1EB")
    static let bone200     = Color(hex: "#E7E6DC")
    static let paper       = Color(hex: "#FAF8F0")

    // Semantic derivations of espresso-800.
    static let borderSubtle = espresso800.opacity(0.10)
    static let hairline     = espresso800.opacity(0.14)

    // Text tiers, named by role so callers don't reach for ramp rungs directly.
    static let textPrimary   = espresso800
    static let textSecondary = espresso600
    static let textMuted     = espresso500

    // On-espresso tiers (the hero card, unlock, settled ground).
    static let creamMuted = butter200.opacity(0.55)
    static let creamBody  = butter200.opacity(0.72)
    static let creamRule  = butter200.opacity(0.14)
}

// MARK: - Metrics

enum FocusHomeMetrics {
    static let scrollTopPad: CGFloat = 2
    static let scrollHPad: CGFloat = 22
    static let scrollBottomPad: CGFloat = 24
    static let moduleGap: CGFloat = 14
    static let heroRadius: CGFloat = 26
    static let cardRadius: CGFloat = 22
    static let heroPadding: CGFloat = 22
    static let tabBarHeight: CGFloat = 64
    /// Tracking values: em × size.
    static let heroTracking: CGFloat = -3.24      // -.045em × 72
    static let milestoneTracking: CGFloat = -0.27 // -.015em × 18
    static let carriedTracking: CGFloat = -0.40   // -.02em  × 20
    static let quickTracking: CGFloat = -0.17     // -.01em  × 17
}

// MARK: - Type
//
// Built on the shipped face constants (`AppFont.blackFace / mediumFace /
// bodyFace`). Every token binds to the Font.TextStyle whose default size is
// closest to the design's px value, so UIFontMetrics scales it on the curve
// its neighbours use. Ties resolve upward — the larger style carries the
// gentler curve, and half-point sizes therefore stay in proportion.

enum FocusHomeType {
    static func display(_ size: CGFloat) -> Font {
        .custom(AppFont.blackFace, size: size, relativeTo: style(for: size))
    }
    static func medium(_ size: CGFloat) -> Font {
        .custom(AppFont.mediumFace, size: size, relativeTo: style(for: size))
    }
    static func body(_ size: CGFloat) -> Font {
        .custom(AppFont.bodyFace, size: size, relativeTo: style(for: size))
    }

    static func style(for size: CGFloat) -> Font.TextStyle {
        switch size {
        case ..<11.5:  return .caption2
        case ..<12.5:  return .caption
        case ..<14.0:  return .footnote
        case ..<15.5:  return .subheadline
        case ..<16.5:  return .callout
        case ..<18.5:  return .body
        case ..<21.0:  return .title3
        case ..<25.0:  return .title2
        case ..<31.0:  return .title
        default:       return .largeTitle
        }
    }
}
