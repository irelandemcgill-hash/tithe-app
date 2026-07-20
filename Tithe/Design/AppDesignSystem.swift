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
//   • No Font.system / SF Pro — ONE bundled brand family, Neue Haas Display
//     (Bold / Medium / Roman), carries every headline, numeral and body line;
//     Futura Cyrillic is the accent for micro-labels ONLY. Every Text uses an
//     AppFont token. (Replaces Archivo Black + Helvetica Neue, 2026-06.)
//   • Light is the default, primary identity — the current design system
//     below is built exclusively against it and stays the baseline. Founder
//     decision (2026-07, task #78): a true dark MODE (user-toggleable, not
//     just the existing dark session STATES below) is an accepted future
//     direction, not built here — it needs Daniel to design a dark palette
//     first. Until that exists, treat every color/token below as light-only;
//     do not invent dark variants speculatively.
//   • Separate from the above: "Dark" surfaces already exist today as STATES
//     (deep-blue session) selected by app logic via the Temperature Wash —
//     this is not the user-facing dark mode toggle and predates this decision.
//   • Elevation = hairlines (ink @14%) + surface tone, never drop shadows.
//   • Max ONE oxblood element per screen (the money/consequence focal point).
//
// `Color(hex:)` is NOT declared here — it already exists in Theme.swift and is
// reused (handles "#", 3/6/8-digit). Re-declaring would be a duplicate symbol.

// MARK: - Color

/// The one fixed palette. There is no dark-mode variant; surface tone is driven
/// by session state through the Temperature Wash, not by `colorScheme`.
enum AppColor {

    // ─ THE BRAND PALETTE (2026 brand spec) — the five primary colors. ─
    static let babyBlue     = Color(hex: "#A8C8E6") // FOUNDATION — the dominant ground (trust, calm)
    static let butterCream  = Color(hex: "#FFF6D0") // warm neutral — settlement + type/logo on dark
    static let vibrantRed   = Color(hex: "#D32929") // THE single accent — money moment + key CTAs
    static let lightGray    = Color(hex: "#F1F1EB") // calm base for dense / utility screens
    static let deepEspresso = Color(hex: "#271B1B") // contrast anchor — primary text + dark covers (NEVER #000)

    // ─ Legacy aliases — transitional; repointed to brand values 2026-06 so the whole
    //   app realigned in one move. A follow-up pass renames call sites and deletes these.
    static let blue     = babyBlue
    static let cream    = butterCream
    static let ink      = deepEspresso
    static let mist     = babyBlue       // was cool grey #EAF0F7 → baby-blue ground (dominant)
    static let oxblood  = vibrantRed     // was deep blood-red #840016 → the brand accent
    static let red      = vibrantRed     // was campaign red #E62A1E → unified into the one red
    static let blueDeep = Color(hex: "#6F97BD") // kept: derived deeper baby-blue for the focus wash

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
    static let champagne = butterCream  // type/logo on dark → cream (was pale gold #EFE4C2)
    static let gold      = deepEspresso // logo on light → espresso (was antique gold #C9A24B)
    static let sky       = babyBlue     // commitment-edge → baby blue (was #BCD4E8)
    static let creamWarm = butterCream  // settlement → cream (was #EFE7D6)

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
    /// Radial highlight at the center of the mist instrument ground
    /// (AuditMistGround) — a lighter mist that falls off to `mist`.
    static let mistLight   = Color(hex: "#DDE7F4")
    /// CommitmentCover 168° espresso gradient, top stop (mid stop = `deepEspresso`).
    static let espressoCoverTop    = Color(hex: "#34251F")
    /// CommitmentCover espresso gradient, bottom stop.
    static let espressoCoverBottom = Color(hex: "#1D1413")
}

// MARK: - Gradient grounds (UI 2.0)

/// Full-bleed vertical gradients for the 2.0 immersive grounds. Apply with the
/// `.appGround(_:)` modifier (AppControls) so screens hold no gradient literals.
/// "Paper" = `AppColor.mist` (flat); "espresso" stays in `CommitmentCover`.
enum AppGradient {
    // Realigned 2026-06 to the brand palette. The metallic/silver/graphite grounds
    // are retired; grounds are now FLAT brand colors (kept as single-stop gradients
    // so call sites that do `.ignoresSafeArea()` on a gradient still compile).
    static let pearl = LinearGradient(colors: [AppColor.babyBlue, AppColor.babyBlue],
                                      startPoint: .top, endPoint: .bottom)       // brand: flat baby blue
    static let slate = LinearGradient(colors: [AppColor.deepEspresso, AppColor.deepEspresso],
                                      startPoint: .top, endPoint: .bottom)       // brand: flat deep espresso
    static let silverCard = LinearGradient(colors: [AppColor.lightGray, AppColor.lightGray],
                                           startPoint: .top, endPoint: .bottom)  // brand: flat light-gray card
    static let campaignRed = LinearGradient(colors: [AppColor.vibrantRed, AppColor.vibrantRed],
                                            startPoint: .top, endPoint: .bottom) // brand: flat vibrant red
    static let creamWarm = LinearGradient(colors: [AppColor.butterCream, AppColor.butterCream],
                                          startPoint: .top, endPoint: .bottom)   // brand: flat butter cream
    static let sky = LinearGradient(colors: [AppColor.babyBlue, AppColor.babyBlue],
                                    startPoint: .top, endPoint: .bottom)         // brand: flat baby blue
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
    /// Neue Haas Display — the single brand family (display + body). One family
    /// carries every headline, numeral and line of body; hierarchy is weight +
    /// case + size, never mixed typefaces. PostScript names verified from the
    /// bundled .ttf files. `blackFace` keeps its name as the HEAVY display face —
    /// now Neue Haas Bold (75) — the loud hero + key numerals (also referenced
    /// directly by per-screen hero/numeral call sites).
    static let blackFace  = "NeueHaasDisplay-Bold"   // 75 Bold — loud hero + key numerals
    static let mediumFace = "NeueHaasDisplay-Mediu"  // 65 Medium — standard headlines + strong labels
    static let bodyFace   = "NeueHaasDisplay-Roman"  // 55 Roman — calm sentence-case body
    /// Accent — Futura Cyrillic, geometric caps, generously tracked. ONLY micro-
    /// labels: eyebrows, categories, folios, the index line. Never headline or body.
    static let accentFace = "FuturaCyrillicBook"

    // ─ DISPLAY (Black 900, UPPERCASE) ─ tracking/leading in trailing comments ─
    static let numeralHero   = Font.custom(blackFace, size: 72) // ×0.82, track −1.80, tabular — hero amount only
    static let displayHero   = Font.custom(blackFace, size: 46) // ×0.96, track −0.92, UPPER — cover headlines
    static let displayTitle  = Font.custom(mediumFace, size: 30) // Medium — standard screen titles (spec tier 2)
    static let displaySection = Font.custom(mediumFace, size: 28) // Medium — section / question headers (spec tier 2)
    static let numeralLedger = Font.custom(blackFace, size: 31) // ×1.00, track −0.31, tabular — running total

    // ─ BODY / PLUMBING (Helvetica Neue 400 / 500) ─
    static let labelStrong = Font.custom(mediumFace, size: 17,   relativeTo: .headline)   // ×1.10 — row/card names
    static let bodyLarge   = Font.custom(bodyFace,   size: 16.5, relativeTo: .body)       // ×1.50 — lead body
    static let body        = Font.custom(bodyFace,   size: 15,   relativeTo: .body)       // ×1.50 — body / reflective lines
    static let bodyMedium  = Font.custom(mediumFace, size: 15,   relativeTo: .body)       // body weight Medium — QuietAction ("Go back" / "Skip")
    static let bodySmall   = Font.custom(bodyFace,   size: 13.5, relativeTo: .footnote)   // ×1.50 — supporting / legal
    static let eyebrow     = Font.custom(accentFace, size: 11,   relativeTo: .caption)    // Futura — over-line label (eyebrow)
    static let fieldLabel  = Font.custom(accentFace, size: 12.5, relativeTo: .caption)    // Futura — form / category labels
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

// MARK: - Motion (UI 2.0)

/// The motion language for the 2.0 system — distilled from Emil Kowalski's
/// design-engineering principles (animations.dev), translated to SwiftUI. This
/// SUPERSEDES the legacy `TitheAnimation` tokens as screens migrate, the same way
/// `AppColor` supersedes the suede palette.
///
/// THE LAWS (why these values, not arbitrary ones):
///   • Enter/exit → a STRONG ease-out. The built-in `.easeInOut` starts slow,
///     which reads as sluggish at the exact moment the user is watching most.
///   • Never `.easeIn` for UI — it delays the first frame, the worst place to.
///   • Every UI animation stays < 300ms (`sheet` is the ceiling). Faster *feels*
///     faster: a 180ms reveal out-responds a 400ms one even at identical work.
///   • Frequency gate: actions repeated dozens of times/day (chip toggles, list
///     taps) get the shortest curve or none. First-time / rare beats may add delight.
///   • Match motion to mood: the active-session "holding" beat is deliberately
///     slower + softer (`cover`); crisp transactional UI uses `dropdown`/`popover`.
///   • Springs survive interruption (a flick reversed mid-motion stays smooth);
///     keyframes restart from zero. Use springs for anything draggable/alive.
///   • Always pass movement through `gated(_:reduceMotion:)` so it collapses to
///     opacity-only / instant when the user requests Reduce Motion.
enum AppMotion {

    // ─ Durations (seconds) — Emil's table; all < 0.30 except deliberate beats ─
    enum Duration {
        static let press: Double    = 0.13  // button press/release feedback (100–160ms)
        static let popover: Double  = 0.18  // tooltips, small popovers (125–200ms)
        static let dropdown: Double = 0.22  // selects, chips, segmented (150–250ms)
        static let sheet: Double    = 0.30  // modals, drawers — the UI ceiling
        static let cover: Double    = 0.45  // session covers / emotional beats (mood > speed)
        static let reveal: Double   = 0.60  // first-appearance content reveal
    }

    // ─ Curves — strong custom béziers (the CSS/SwiftUI built-ins are too weak) ─
    /// Strong ease-out for anything ENTERING or EXITING. cubic-bezier(0.23,1,0.32,1).
    static func easeOut(_ d: Double) -> Animation { .timingCurve(0.23, 1, 0.32, 1, duration: d) }
    /// Strong ease-in-out for elements MOVING / MORPHING in place. cubic-bezier(0.77,0,0.175,1).
    static func easeInOut(_ d: Double) -> Animation { .timingCurve(0.77, 0, 0.175, 1, duration: d) }
    /// iOS sheet/drawer curve (Ionic). cubic-bezier(0.32,0.72,0,1) — covers + slide-to-act.
    static func drawer(_ d: Double) -> Animation { .timingCurve(0.32, 0.72, 0, 1, duration: d) }

    // ─ Ready-made tokens (the common cases — reach for these first) ─
    static let press    = easeOut(Duration.press)     // press / release feedback
    static let popover  = easeOut(Duration.popover)
    static let dropdown = easeOut(Duration.dropdown)  // chip select, segmented, small state
    static let sheet    = drawer(Duration.sheet)      // modal / drawer present
    static let cover    = drawer(Duration.cover)      // session cover transition
    static let reveal   = easeOut(Duration.reveal)    // content first-appearance

    // ─ Springs — for "alive" / gesture elements (interruptible; keyframes are not) ─
    /// Drag / flick interactions (slide-to-act, drawer drag). Apple-style params.
    static let gesture  = Animation.spring(duration: 0.5, bounce: 0.2)
    /// Snap-back after a released / cancelled gesture — fast, barely bouncy.
    static let snapBack = Animation.spring(duration: 0.32, bounce: 0.12)
    /// Gentle settle for ambient / decorative shifts (no bounce).
    static let gentle   = Animation.spring(duration: 0.6, bounce: 0.0)

    // ─ Stagger — cascade list/grid entrances ─
    /// Per-item entrance delay unit (used by Screen5B, ReceiptView).
    static let staggerStep: Double = 0.05

    // ─ Reduce Motion gate ─
    /// Returns nil when Reduce Motion is on, so callers fall back to no movement.
    static func gated(_ base: Animation, reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : base
    }
    /// Reduced-motion-safe entrance: the movement curve, or a plain quick fade.
    static func enter(reduceMotion: Bool, _ d: Double = Duration.reveal) -> Animation {
        reduceMotion ? .easeOut(duration: 0.2) : easeOut(d)
    }
}
