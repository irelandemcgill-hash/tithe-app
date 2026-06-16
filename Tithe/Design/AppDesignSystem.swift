import SwiftUI

// MARK: - Tithe Design System (2026-06 "heritage-luxury editorial" — Dev Handoff Part 1)
//
// Single source of truth for the production design language. Source: the
// "Tithe — Developer Handoff, Part 1" spec. This SUPERSEDES the prior "suede"
// tokens (TitheDesignSystem.swift) as screens are migrated; suede tokens remain
// only until every screen is converted, then they retire.
//
// HARD LAWS encoded here (see the handoff §5):
//   • No Color.black / #000 — all "black" is AppColor.ink (#271B1B).
//   • No Font.system / SF Pro — display = Archivo Black (bundled), body =
//     Helvetica Neue (iOS system). Every Text uses an AppFont token.
//   • One fixed warm-LIGHT identity. No dark mode. "Dark" surfaces are STATES
//     (deep-blue session) selected by app logic via the Temperature Wash.
//   • Elevation = hairlines (ink @14%) + surface tone, never drop shadows.
//   • Max ONE oxblood element per screen (the money/consequence focal point).
//
// `Color(hex:)` is NOT declared here — it already exists in Theme.swift and is
// reused (handles "#", 3/6/8-digit). Re-declaring would be a duplicate symbol.

// MARK: - Color

/// The one fixed palette. There is no dark-mode variant; surface tone is driven
/// by session state through the Temperature Wash, not by `colorScheme`.
enum AppColor {

    // ─ Surfaces (the temperature arc) ─
    static let mist     = Color(hex: "#EAF0F7") // working canvas — REPLACES #FFF everywhere
    static let blue     = Color(hex: "#A8C8E6") // "your world" / pre-session
    static let blueDeep = Color(hex: "#6F97BD") // focus / holding (multiply wash over cover)
    static let cream    = Color(hex: "#FFF6D0") // where value "lands" + type/hairlines on dark covers

    // ─ Ink (text) ─
    static let ink = Color(hex: "#271B1B") // primary text & solid dark fills — NEVER #000

    // ─ Accent / consequence ─
    static let oxblood = Color(hex: "#840016") // THE single accent — money moment only, 1 per screen
    static let red     = Color(hex: "#E62A1E") // "campaign" voice — onboarding Problem only, never in-app

    // ─ Ink ramps (use these; do not hand-write opacities at the call site) ─
    static let ink62 = ink.opacity(0.62) // secondary body copy
    static let ink40 = ink.opacity(0.40) // eyebrows, field labels, captions, inactive
    static let hair  = ink.opacity(0.14) // the ONLY elevation device on light surfaces

    // ─ Cream ramps (type / eyebrows / hairlines over dark or photographic covers) ─
    static let cream72 = cream.opacity(0.72)
    static let cream40 = cream.opacity(0.40)
    static let cream22 = cream.opacity(0.22)

    // ─ UI 2.0 grounds + accents (see .planning/audit-intake/TITHE-UI-2.0-SPEC-AND-GAP.md) ─
    // The 2.0 set adds a metallic "pearl" luxe surface, a cool "slate" cover, a warm
    // settlement "cream", a commitment-edge "sky", and "champagne" (the gold-cream the
    // logo + display type use on pearl/espresso grounds). "Paper" reuses `mist`;
    // "espresso" stays in CommitmentCover. Values are tuned against the PNG mockups.
    static let champagne = Color(hex: "#EFE4C2") // pale gold: display type on dark grounds (graphite/espresso)
    static let gold      = Color(hex: "#C9A24B") // antique gold: the logo mark on LIGHT grounds (pearl top)
    static let sky       = Color(hex: "#BCD4E8") // commitment-edge (exit warning / ready)
    static let creamWarm = Color(hex: "#EFE7D6") // settlement warmth (exit confirm)

    // Gradient stops — consumed by AppGradient, not used directly at call sites.
    static let pearlTop    = Color(hex: "#DCDEE2") // slightly darker/cooler so the gold mark reads
    static let pearlMid     = Color(hex: "#BFC1C6")
    static let pearlBottom = Color(hex: "#46413B")
    static let slateTop    = Color(hex: "#97A0AE")
    static let slateBottom = Color(hex: "#3D434E")
    static let silverCardTop    = Color(hex: "#CED1D6")
    static let silverCardBottom = Color(hex: "#3E3A35")
    static let redTop      = Color(hex: "#ED2F1E")
    static let redBottom   = Color(hex: "#C5160B")
    static let creamWarmTop    = Color(hex: "#F2ECDD")
    static let creamWarmBottom = Color(hex: "#E7DBC4")
    static let skyTop      = Color(hex: "#C7DBEC")
    static let skyBottom   = Color(hex: "#AEC9E0")
}

// MARK: - Gradient grounds (UI 2.0)

/// Full-bleed vertical gradients for the 2.0 immersive grounds. Apply with the
/// `.appGround(_:)` modifier (AppControls) so screens hold no gradient literals.
/// "Paper" = `AppColor.mist` (flat); "espresso" stays in `CommitmentCover`.
enum AppGradient {
    static let pearl = LinearGradient(
        stops: [
            .init(color: AppColor.pearlTop, location: 0.0),
            .init(color: AppColor.pearlMid, location: 0.55),
            .init(color: AppColor.pearlBottom, location: 1.0)
        ], startPoint: .top, endPoint: .bottom)

    static let slate = LinearGradient(
        colors: [AppColor.slateTop, AppColor.slateBottom],
        startPoint: .top, endPoint: .bottom)

    static let silverCard = LinearGradient(
        colors: [AppColor.silverCardTop, AppColor.silverCardBottom],
        startPoint: .top, endPoint: .bottom)

    static let campaignRed = LinearGradient(
        colors: [AppColor.redTop, AppColor.redBottom],
        startPoint: .top, endPoint: .bottom)

    static let creamWarm = LinearGradient(
        colors: [AppColor.creamWarmTop, AppColor.creamWarmBottom],
        startPoint: .top, endPoint: .bottom)

    static let sky = LinearGradient(
        colors: [AppColor.skyTop, AppColor.skyBottom],
        startPoint: .top, endPoint: .bottom)
}

// MARK: - Typography

/// Two families. Hierarchy comes from WEIGHT + CASE, never from mixing serif/sans.
/// Display = Archivo Black (bundled stand-in for Helvetica Neue Black), UPPERCASE,
/// tight. Plumbing = Helvetica Neue 400/500 (iOS system — no bundling).
///
/// Tracking (pt) and line-height (×) per the handoff table are documented on each
/// token and applied by components via `.tracking()` / `.lineSpacing()` — Font
/// alone cannot carry them. Display/numeral tokens must be Dynamic-Type-capped at
/// the call site (handoff Rule #10); body/label tokens scale and wrap freely.
enum AppFont {
    /// Bundled display face. Archivo Black ships as the Helvetica Neue Black
    /// stand-in (handoff-sanctioned). PostScript name of ArchivoBlack-Regular.ttf.
    static let blackFace  = "ArchivoBlack-Regular"
    static let mediumFace = "HelveticaNeue-Medium" // real iOS system name
    static let bodyFace   = "HelveticaNeue"        // real iOS system name

    // ─ DISPLAY (Black 900, UPPERCASE) ─ tracking/leading in trailing comments ─
    static let numeralHero   = Font.custom(blackFace, size: 72) // ×0.82, track −1.80, tabular — hero amount only
    static let displayHero   = Font.custom(blackFace, size: 46) // ×0.96, track −0.92, UPPER — cover headlines
    static let displayTitle  = Font.custom(blackFace, size: 30) // ×1.00, track −0.60, UPPER — screen titles
    static let displaySection = Font.custom(blackFace, size: 28) // ×1.02, track −0.50, UPPER — section/question headers
    static let numeralLedger = Font.custom(blackFace, size: 31) // ×1.00, track −0.31, tabular — running total

    // ─ BODY / PLUMBING (Helvetica Neue 400 / 500) ─
    static let labelStrong = Font.custom(mediumFace, size: 17,   relativeTo: .headline)   // ×1.10 — row/card names
    static let bodyLarge   = Font.custom(bodyFace,   size: 16.5, relativeTo: .body)       // ×1.50 — lead body
    static let body        = Font.custom(bodyFace,   size: 15,   relativeTo: .body)       // ×1.50 — body / reflective lines
    static let bodyMedium  = Font.custom(mediumFace, size: 15,   relativeTo: .body)       // body weight Medium — QuietAction ("Go back" / "Skip")
    static let bodySmall   = Font.custom(bodyFace,   size: 13.5, relativeTo: .footnote)   // ×1.50 — supporting / legal
    static let eyebrow     = Font.custom(mediumFace, size: 11,   relativeTo: .caption)    // track +2.20, UPPER — over-line label
    static let fieldLabel  = Font.custom(mediumFace, size: 12.5, relativeTo: .caption)    // track +0.38, UPPER — form labels
    static let ctaLabel    = Font.custom(mediumFace, size: 13,   relativeTo: .caption)    // track +2.34, UPPER — button labels

    // ─ Tracking constants (pt) — apply with `.tracking()` so views hold no raw values ─
    enum Track {
        static let numeralHero: CGFloat   = -1.80
        static let displayHero: CGFloat   = -0.92
        static let displayTitle: CGFloat  = -0.60
        static let displaySection: CGFloat = -0.50
        static let numeralLedger: CGFloat = -0.31
        static let eyebrow: CGFloat       = 2.20
        static let fieldLabel: CGFloat    = 0.38
        static let ctaLabel: CGFloat      = 2.34
    }
}

// MARK: - Spacing

/// A small, deliberate scale (points). Standard page container: horizontal `xl`,
/// top `top`, bottom `xxl`.
enum Space {
    static let xxs: CGFloat = 4   // label→value inner gap
    static let xs: CGFloat  = 8   // chip gaps, icon↔text, progress-dash gaps
    static let sm: CGFloat  = 14  // control gaps in a row
    static let md: CGFloat  = 18  // card inner padding, block separation
    static let lg: CGFloat  = 24  // paragraph → next block, section rhythm
    static let xl: CGFloat  = 28  // canonical horizontal page margin (26–30 band)
    static let xxl: CGFloat = 44  // screen bottom inset (above home indicator)
    static let top: CGFloat = 60  // screen top inset (56–64 band; prefer safeAreaInset)
}

// MARK: - Corner Radius

/// Pills are the button language — there are no rounded-rectangle buttons.
/// Use `Capsule()` for `pill`; `RoundedRectangle(cornerRadius:style:.continuous)`
/// for the rest (always `.continuous`, never the default circular arc).
enum Radius {
    static let chip: CGFloat  = 6   // checkboxes, scale chips, tiny tags
    static let icon: CGFloat  = 9   // 38×38 app/bank icon tiles
    static let card: CGFloat  = 12  // info / transparency blocks
    static let panel: CGFloat = 14  // larger composed cards
    static let pill: CGFloat  = 999 // all buttons/toggles/badges — use Capsule()
    static let hair: CGFloat  = 2   // progress / goal track ends
}

// MARK: - Elevation

/// The system has essentially NO shadows. Elevation = tone shifts + `AppColor.hair`
/// borders. `floatingControl` is the single sanctioned shadow in the whole app.
enum Elevation {
    /// The ONLY sanctioned shadow: a micro lift under the white circular control
    /// resting on the translucent glass nav-pill (Exit Warning). Nowhere else.
    static func floatingControl<V: View>(_ v: V) -> some View {
        v.shadow(color: AppColor.ink.opacity(0.12), radius: 3, x: 0, y: 1)
    }
}
