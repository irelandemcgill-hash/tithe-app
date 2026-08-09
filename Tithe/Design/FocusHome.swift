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
    //
    // ADAPTIVE since build 27 (audit P0-7). These are painted onto the dashboard,
    // whose ground is the adaptive `TitheColors.background` — espressoDeep
    // (#1E1515) in Dark Mode. `textPrimary` was the FIXED `espresso800`, the SAME
    // #1E1515: the milestone rule ("Ten hours back. Nine sessions held.") rendered
    // at 1.0:1 and disappeared outright, and appearance follows the system by
    // default, so any member on a dark phone lost the dashboard's anchor line.
    //
    // Inverting the ramp in dark keeps every call site unchanged and preserves the
    // three-tier hierarchy on both grounds.
    static let textPrimary   = adaptive(light: espresso800, dark: Color(hex: "#F5EDE4"))
    static let textSecondary = adaptive(light: espresso600, dark: Color(hex: "#C2B6B2"))
    static let textMuted     = adaptive(light: espresso500, dark: Color(hex: "#9C8A8A"))

    /// Resolves per color scheme at render time. Kept private to the palette so
    /// every adaptive decision on this surface lives in one place.
    private static func adaptive(light: Color, dark: Color) -> Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark ? UIColor(dark) : UIColor(light)
        })
    }

    /// Card fill for the module layer. Was a hardcoded `Color.white.opacity(0.55)`
    /// at the call site, which inverted to light-on-dark glass in Dark Mode.
    static let cardFill = adaptive(
        light: Color.white.opacity(0.55),
        dark: Color(hex: "#2A2025").opacity(0.55)
    )

    /// Hero card ground. The espresso card sits on the adaptive dashboard ground,
    /// which is this exact espresso in Dark Mode — the card lost its edges entirely
    /// (1.0:1 against the ground it sat on).
    ///
    /// espresso600 in dark: 1.84:1 against the ground, so the card reads as a
    /// distinct surface, while cream body copy on it still measures 8.97:1 — well
    /// clear of AA. espresso700 was tried first and gave only 1.22:1, a card edge
    /// you had to hunt for.
    static let heroFill = adaptive(light: espresso800, dark: espresso600)

    // On-espresso tiers (the hero card, unlock, settled ground).
    static let creamMuted = butter200.opacity(0.55)
    static let creamBody  = butter200.opacity(0.72)
    static let creamRule  = butter200.opacity(0.14)

    // MARK: On-hero text roles (reclaimed surface, 2026-08-09)
    //
    // Named by ROLE for the same reason the textPrimary/Secondary/Muted tier
    // above is: the hero card was reaching into the ramp for `paper` and
    // `espresso300` directly and mixing in freehand `Color.white.opacity(…)`,
    // which is how one card ended up carrying three token systems.
    //
    // These are deliberately NOT adaptive. `heroFill` already adapts underneath
    // them (espresso800 light / espresso600 dark), and a cream-on-espresso pair
    // that clears AA on BOTH of those grounds needs no second variant — adding
    // one would be theater. Measured against `heroFill` in each mode:

    /// The hero numeral and any figure the member is meant to read first.
    /// paper on espresso800 → 16.83:1 ✓ AAA; on espresso600 → 9.15:1 ✓ AAA.
    static let heroTextPrimary = paper

    /// Hero labels, kickers, and the reclaimed line beneath the numeral.
    /// espresso300 on espresso800 → 9.06:1 ✓ AAA; on espresso600 → 4.92:1 ✓ AA.
    static let heroTextSecondary = espresso300

    /// Delta-chip ground. A cream wash at the same 14% as `creamRule`, so the
    /// chip and the hairline sit on one overlay tier. Composited it reads
    /// #3E342F on espresso800 and #695954 on espresso600 — 1.48:1 / 1.46:1
    /// against their own card (a legible surface edge, matched across modes),
    /// with `heroTextPrimary` on top at 11.37:1 / 6.25:1 ✓ AAA / AA.
    ///
    /// (Corrected 2026-08-09: the first pass blended this as a neutral gray and
    /// dropped butter200's #D0 blue channel, which understated all three
    /// figures. The wash is warm, not gray.)
    static let heroChipFill = butter200.opacity(0.14)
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
