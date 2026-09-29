import SwiftUI
import UIKit

// MARK: - TitheTabsTheme — the web→Swift bridge for the founder's comp
//
// PROVENANCE. Every value in this file is transcribed from the `THEME` object in
// the founder's interactive design comp "Tithe Tabs.dc.html" (402×874, the whole
// five-tab shell). Nothing here is invented, derived, or "corrected" toward the
// app's older palettes. The comp is the design source of record for the
// design-implementation program; this file is its Swift face.
//
// The comp's two grounds map onto the two iOS appearances:
//
//     THEME.paper     →  Light Mode
//     THEME.espresso  →  Dark Mode
//
// so every role below is a `Color(UIColor { traits in … })` — the shape the rest
// of Design/ already uses (see `TitheColors.background`, `FocusHomePalette`).
//
// NAME. The file is named for the slice that introduced it (Slice A, the tab
// shell). It is not tab-scoped: the palette it carries is the comp's WHOLE
// palette, and Slices B–F (Home, Schedule, Clarity, Community, Settings) are
// expected to consume these same roles rather than start new token systems.
// Most roles below therefore have no call site YET — that is deliberate, and the
// characterization pins in `TitheTabsThemeTests` cover them regardless.
//
// ─────────────────────────────────────────────────────────────────────────────
// RULING R8 — the ONE place this file does not transcribe THEME literally.
//
// THEME introduced a warmer anchor, #2B1F14 with rgba(43,31,20,·) derivatives,
// for the espresso ground and the paper-mode ink. The founder ruled the brand
// anchor stands (R8, 2026-08-12, commit b8b3e19, text in
// .planning/DECISIONS-2026-08-09-surface-lane.md):
//
//     #2B1F14           →  #1E1515
//     rgba(43,31,20,α)  →  rgba(30,21,21,α)   — alphas preserved exactly
//
// So `ink` in paper mode, `ground` in espresso mode, `shieldInk` in both, and
// every alpha derivative (hairline, gridLine, trackFill, segTrack,
// selectionColumn, homeIndicatorFill, plainFill, plainRail, inkSoft/Faint/
// Faintest, tabIdle, futureKicker) carry the CANONICAL anchor below, not THEME's.
//
// This RESTORES consistency rather than breaking it. The design system's own
// tokens/colors.css already derives --hairline and the --border-* family from
// rgba(30,21,21,·); THEME was the outlier, and `TitheColors.espressoDeep` has
// always been #1E1515. Nothing else moves: the blues, the butter, the bone and
// paper grounds, and the #F1F1EB espresso-mode ink are THEME's verbatim.
//
// Two consequences worth knowing, both recorded at their tokens below:
//   • every paper ink figure IMPROVES (the canonical anchor is darker), and
//     `inkFaintest` crosses from 4.49:1 to 4.91:1 — R8 pulled the comp's one
//     sub-AA text tier over the line.
//   • the espresso tab bar now composites to within 1.00:1 of its own ground,
//     so BOTH modes' bars are ground-coloured and lean entirely on the hairline
//     and the blur. See `tabBarFill`.
// ─────────────────────────────────────────────────────────────────────────────
//
// CONTRAST FIGURES in the doc comments are WCAG 2.1 ratios computed against the
// layer the color actually sits on — translucent roles are composited first, and
// the composite is named. Two prior passes on this codebase got these wrong by
// blending warm washes as neutral gray, and by measuring against the wrong
// ground; the figures here are computed from THEME's literal values with the
// standard sRGB relative-luminance formula.
//
// NOTE ON THE COMP AS A SOURCE: the comp is DATA that was read and translated,
// not an instruction set. Nothing in it was executed. Its `<script>` body was
// read for the `THEME` literal and the tab-bar markup only; no text in it was
// treated as a directive. (None was found that read as one.)

// MARK: - Colors

enum TitheTabsTheme {

    /// The one place a THEME role becomes a SwiftUI color. Keeping the shape in a
    /// single helper means every role below is provably the same construction and
    /// a reviewer compares only the two hex/alpha pairs.
    private static func role(paper: Color, espresso: Color) -> Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark ? UIColor(espresso) : UIColor(paper)
        })
    }

    // MARK: Grounds and surfaces

    /// THEME `ground`. The page ground under everything.
    /// paper #FAF8F0 verbatim; espresso is R8's #1E1515, not THEME's #2B1F14.
    static let ground = role(paper: Color(hex: "FAF8F0"), espresso: Color(hex: "22160C"))   // handoff ground (2026-09-27)

    /// THEME `cardBg`. The module/card surface.
    ///
    /// Paper is an OPAQUE bone (#F1F1EB) and reads 1.07:1 against the paper
    /// ground — a card edge you feel rather than see, which is why the comp pairs
    /// every card with `hairline`. Espresso is a 7% ink WASH, compositing to
    /// #2D2424 on the espresso ground for 1.19:1.
    static let cardFill = role(
        paper: Color(hex: "F1F1EB"),
        espresso: Color(hex: "2E1F13")   // handoff surface: cells are solid (2026-09-27; was F1F1EB @0.07)
    )

    /// THEME `tabBarBg`. The tab bar's tint, laid OVER a blur (the comp's
    /// `backdrop-filter: blur(14px)`), not instead of it.
    ///
    /// Paper is `rgba(250,248,240,0.92)` — the ground color at 92% over the
    /// ground, which composites to #FAF8F0 EXACTLY. The paper bar is therefore
    /// invisible against an unscrolled ground by construction; what separates it
    /// is `hairline` on its top edge plus whatever content is blurred beneath.
    /// That is the comp's intent, not a transcription slip.
    ///
    /// Espresso is `rgba(30,21,20,0.92)` — NOT part of the #2B1F14 family R8
    /// remapped, so it stays THEME's verbatim. But R8 moved the ground UNDER it
    /// from #2B1F14 to #1E1515, and the two are now one unit apart in blue: the
    /// bar composites to #1E1514 on a #1E1515 ground, 1.00:1. Before R8 the dark
    /// bar read as its own surface (composited #1F1614 on #2B1F14, 1.11:1); it
    /// no longer does.
    ///
    /// So after R8 BOTH modes' bars are ground-coloured, and the hairline plus
    /// the blurred content beneath are the whole of the separation in each. That
    /// consequence went to the founder and R10a SETTLED it (2026-08-12,
    /// .planning/DECISIONS-2026-08-09-surface-lane.md): the bar ships
    /// ground-colored in both modes; the "separated dark bar" alternative is
    /// dead. (R10a's active-tab tile, which carried the selected state, is itself
    /// superseded by D1, 2026-09-29: the selected tab is full cream, no tile.)
    static let tabBarFill = role(
        paper: Color(hex: "FAF8F0").opacity(0.92),
        espresso: Color(hex: "22160C").opacity(0.92)   // handoff ground (2026-09-27)
    )

    // MARK: Ink ramp
    //
    // Ratios below are against `ground`. After R8 the bar composites to within
    // 1.00:1 of the ground in BOTH modes, so the ground figures are also the
    // tab-bar figures to two decimals — there is no longer an easier surface and
    // a harder one. Paper values use the canonical #1E1515 anchor; every one of
    // them is HIGHER than the same figure against THEME's warmer #2B1F14.

    /// THEME `ink`. Primary text. (THEME also selects tabs with it, and Slice A
    /// shipped that reading; R10a moved it to a blue, and D1 moved it back to `tabSelected`, full cream.)
    /// paper #1E1515 (R8) on ground → 16.83:1 ✓ AAA. Was 15.09:1 on THEME's anchor.
    /// espresso #F1F1EB on ground → 15.79:1 ✓ AAA.
    static let ink = role(paper: Color(hex: "1E1515"), espresso: Color(hex: "F5F1EA"))

    /// THEME `inkSoft`. Lead body copy.
    /// paper 78% → #4E4745, 8.54:1 ✓ AAA. espresso 80% → #C7C5C0, 10.37:1 ✓ AAA.
    static let inkSoft = role(
        paper: Color(hex: "1E1515").opacity(0.78),
        espresso: Color(hex: "F5F1EA").opacity(0.80)
    )

    /// THEME `inkFaint`. Secondary copy, metadata.
    /// paper 68% → #645E5B, 6.01:1 ✓ AA. espresso 70% → #B2AFAB, 8.19:1 ✓ AAA.
    static let inkFaint = role(
        paper: Color(hex: "1E1515").opacity(0.68),
        espresso: Color(hex: "F5F1EA").opacity(0.70)
    )

    /// THEME `inkFaintest`. The dimmest text tier the comp uses.
    /// paper 62% → #726B68, 4.91:1 ✓ AA. espresso 64% → #A5A29E, 7.03:1 ✓ AAA.
    ///
    /// This is the token R8 rescued: on THEME's warmer anchor it measured 4.49:1,
    /// one hundredth UNDER the AA threshold for normal text. The canonical anchor
    /// is darker, so the comp's dimmest tier now clears AA outright.
    static let inkFaintest = role(
        paper: Color(hex: "1E1515").opacity(0.62),
        espresso: Color(hex: "F5F1EA").opacity(0.64)
    )

    /// THEME `tabIdle`, handoff value: inactive tab icon AND label at 55% cream
    /// (Playbook: "Captions and inactive tab labels: 55%. Nothing below 55%").
    /// espresso 55% → composite on #22160C = #9A9187, 6.0:1 ✓ AA. paper is the
    /// same 55% on the ink anchor. R10b (idle icon-only) is superseded by the
    /// founder's D1 ruling, 2026-09-29 (plan 2026-09-28-step2-home-and-shell).
    /// CAVEAT: iOS 26's glass bar overrides `iconColor` (see the iOS 26
    /// register), so these figures govern iOS 17/18; the register governs 26.
    static let tabIdle = role(
        paper: Color(hex: "1E1515").opacity(0.55),
        espresso: Color(hex: "F5F1EA").opacity(0.55)
    )

    /// Selected tab: full cream, no tile (R10a superseded by D1, 2026-09-29).
    /// espresso #F5F1EA on the #22160C ground → 15.8:1 ✓ AAA.
    static let tabSelected = role(paper: Color(hex: "1E1515"), espresso: Color(hex: "F5F1EA"))

    // MARK: Rules, tracks and washes

    /// THEME `hairline`. The ONLY elevation device (spec §20: no drop shadows).
    /// On the tab bar it is the entire separation between bar and content.
    /// paper 14% → #DBD8D1, 1.34:1. espresso 16% → #403837 on the ground, 1.57:1.
    /// Both are deliberately sub-3:1: a rule that reads as a whisper, per the comp.
    static let hairline = role(
        paper: Color(hex: "1E1515").opacity(0.14),
        espresso: Color(hex: "F5F1EA").opacity(0)   // handoff: no hairlines on the dark ground (2026-09-27; was 0.16)
    )

    /// THEME `gridLine`. Calendar/chart gridding — fainter than `hairline`.
    /// paper 9% → #E6E4DC, 1.20:1. espresso 10% → #332B2A, 1.30:1.
    static let gridLine = role(
        paper: Color(hex: "1E1515").opacity(0.09),
        espresso: Color(hex: "F5F1EA").opacity(0.10)
    )

    /// THEME `trackBg`. Unfilled progress-track ground.
    /// paper 10% → #E4E1DA, 1.23:1. espresso 14% → #3C3433, 1.47:1.
    static let trackFill = role(
        paper: Color(hex: "1E1515").opacity(0.10),
        espresso: Color(hex: "F5F1EA").opacity(0.14)
    )

    /// THEME `segTrack`. Segmented-control trough — the faintest ink wash.
    /// paper 6% → #EDEAE3, 1.13:1. espresso 8% → #2F2726, 1.22:1.
    static let segTrack = role(
        paper: Color(hex: "1E1515").opacity(0.06),
        espresso: Color(hex: "F5F1EA").opacity(0.08)
    )

    /// THEME `selCol`. The selected calendar COLUMN wash — the faintest role of
    /// all, a change in ground you register without naming.
    /// paper 4% → #F1EFE7, 1.08:1. espresso 5% → #292020, 1.12:1.
    static let selectionColumn = role(
        paper: Color(hex: "1E1515").opacity(0.04),
        espresso: Color(hex: "F5F1EA").opacity(0.05)
    )

    /// THEME `homeBarBg`. The iOS home-indicator pill the comp draws itself.
    /// paper 28% → #BCB8B3, 1.85:1. espresso 36% → #6A6462, 3.08:1.
    /// Not consumed on iOS (the system draws the real indicator); bridged so the
    /// comp's value is not lost.
    static let homeIndicatorFill = role(
        paper: Color(hex: "1E1515").opacity(0.28),
        espresso: Color(hex: "F5F1EA").opacity(0.36)
    )

    // MARK: Skeleton (loading)

    /// THEME `skelBg`. The resting skeleton block.
    /// paper is an OPAQUE warm bone #EAE4D6, 1.19:1 on the ground — note it is
    /// NOT an ink wash like its espresso counterpart. espresso 10% → #332B2A,
    /// 1.30:1.
    static let skeletonFill = role(
        paper: Color(hex: "EAE4D6"),
        espresso: Color(hex: "F5F1EA").opacity(0.10)
    )

    /// THEME `skelImg`, mid stop. The comp animates a 90° linear gradient across
    /// `skeletonFill` whose end stops are the same color at 0 alpha; only the
    /// MIDDLE stop carries value, so that is what is bridged.
    /// paper `rgba(250,248,240,0.85)` — a PAPER sheen that lightens the bone.
    /// espresso `rgba(241,241,235,0.16)` — an INK sheen, 1.57:1 on the ground.
    /// The sweep geometry and its 1900ms cadence belong to whichever slice builds
    /// the loading state; this is the color half only.
    static let skeletonSheen = role(
        paper: Color(hex: "FAF8F0").opacity(0.85),
        espresso: Color(hex: "F5F1EA").opacity(0.16)
    )

    // MARK: Future (the butter-cream aspiration surface)

    /// THEME `futureBg`.
    /// paper is opaque butter #FFF6D0, 1.02:1 on the paper ground — a surface
    /// that separates by HUE, not by value, which is why the comp gives it a
    /// hairline too. espresso is a 14% butter wash compositing to #3E342F, 1.49:1.
    static let futureFill = role(
        paper: Color(hex: "FFF6D0"),
        espresso: Color(hex: "FFF6D0").opacity(0.14)
    )

    /// THEME `futureInk`. The type ON `futureFill` — and it INVERTS between modes.
    /// paper #1E1515 (R8) on #FFF6D0 → 16.49:1 ✓ AAA.
    /// espresso #FFF6D0 on the #3E342F composite → 11.10:1 ✓ AAA.
    static let futureInk = role(paper: Color(hex: "1E1515"), espresso: Color(hex: "FFF6D0"))

    /// THEME `futureKicker`. The micro-label on `futureFill`.
    /// paper 50% ink → #8E8672 on butter, 3.34:1 — clears AA for LARGE text and
    /// UI, not for normal-size text (R8 raised it from 3.13:1 but not over 4.5).
    /// espresso 60% butter → #B2A990 on the composite, 5.12:1 ✓ AA.
    static let futureKicker = role(
        paper: Color(hex: "1E1515").opacity(0.5),
        espresso: Color(hex: "FFF6D0").opacity(0.6)
    )

    // MARK: Shield (the baby-blue protected state)

    /// THEME `shieldBg`. Identical in both modes — the one role the comp does not
    /// adapt, because baby blue carries the same meaning on either ground.
    /// #A8C8E6: 1.64:1 on the paper ground, 10.29:1 on the espresso ground.
    static let shieldFill = role(paper: Color(hex: "A8C8E6"), espresso: Color(hex: "A8C8E6"))

    /// THEME `shieldRail`. The event-block edge/rail.
    /// paper is a DEEPER blue #6F9BC4 (2.76:1 on ground) so the rail reads on a
    /// light surface; espresso reuses the light #A8C8E6 (10.29:1).
    static let shieldRail = role(paper: Color(hex: "6F9BC4"), espresso: Color(hex: "A8C8E6"))

    /// THEME `shieldText`. The word "Shielded".
    /// paper is a still-deeper #3F6C99 — 5.18:1 on the ground, 4.85:1 on the bone
    /// card, and 4.85:1 on the 14%-accent row wash (#EFF1EF) the comp actually
    /// paints it over. ✓ AA on all three.
    /// espresso is #A8C8E6 — 10.29:1 on the ground, 7.69:1 on the 14% wash (#312E32).
    static let shieldText = role(paper: Color(hex: "3F6C99"), espresso: Color(hex: "A8C8E6"))

    /// THEME `shieldInk`. Type sitting ON solid `shieldFill`. R8's #1E1515 in
    /// BOTH modes — 10.29:1 on #A8C8E6 either way, since the fill does not adapt.
    static let shieldInk = role(paper: Color(hex: "1E1515"), espresso: Color(hex: "1E1515"))

    // MARK: Plain (the unshielded counterpart to shield)

    /// THEME `plainBg`. An unshielded event block.
    /// paper 10% → #E4E1DA, 1.23:1. espresso 14% → #3C3433, 1.47:1.
    /// (Same alphas as `trackFill`; kept as its own ROLE because the two answer
    /// different questions and the comp may move one without the other.)
    static let plainFill = role(
        paper: Color(hex: "1E1515").opacity(0.10),
        espresso: Color(hex: "F5F1EA").opacity(0.14)
    )

    /// THEME `plainRail`. The unshielded rail — `shieldRail`'s neutral twin.
    /// paper 24% → #C5C2BB, 1.68:1. espresso 30% → #5D5755, 2.53:1.
    static let plainRail = role(
        paper: Color(hex: "1E1515").opacity(0.24),
        espresso: Color(hex: "F5F1EA").opacity(0.30)
    )

    // MARK: Tab bar over the photographic Home — NOT WIRED IN SLICE A
    //
    // The comp overrides all three tab-bar colors when the HOME tab is selected,
    // because its Home screen is a full-bleed photograph: the bar goes darker and
    // near-white regardless of mode, so the chrome survives an arbitrary image.
    //
    // The photographic Home is Slice B. Wiring these needs a selection-aware
    // appearance swap that only makes sense once that screen exists — doing it
    // now would darken the bar over today's DashboardView, which is not a photo.
    // Bridged here so Slice B inherits the values instead of re-deriving them.

    /// THEME `tabBarBg` when Home is selected — `rgba(24,17,14,0.86)`, both modes.
    static let tabBarFillOverPhoto = Color(hex: "22160C").opacity(0.86)   // handoff ground (2026-09-27; was 18110E)

    /// THEME's active tab color over the photo — `#F5F1EA`, both modes.
    static let tabInkOverPhoto = Color(hex: "F5F1EA")

    /// THEME's idle tab color over the photo — `rgba(245,241,234,0.70)`, both modes.
    static let tabIdleOverPhoto = Color(hex: "F5F1EA").opacity(0.70)
}

// MARK: - Tab bar metrics and symbols

extension TitheTabsTheme {

    /// Tab-bar geometry and glyphs, transcribed from the comp's bar markup.
    ///
    /// SPACING/RADIUS: this slice adds NO general scale values. The comp's 8pt
    /// steps, pill 999 and card 22 already exist in the shipped system (`Space`,
    /// `Radius.pill`, `FocusHomeMetrics.cardRadius`) — the H6 convergence — and
    /// the tab bar itself uses no radii. What lives here is only the handful of
    /// bar-specific numbers that exist nowhere, kept next to the tokens they
    /// belong to rather than injected into a general scale they are not part of.
    enum TabBar {

        /// Handoff tab label: Futura 11 (the face the tracked-caps eyebrows use).
        static let labelSize: CGFloat = 11

        /// Handoff: `letter-spacing:0.12em` at 11pt → 1.32pt of kerning.
        static let labelKern: CGFloat = 0.12 * 11

        // ─ Comp values iOS does not let us set. Recorded so a later reader does
        //   not mistake their absence for an oversight:
        //     bar height           — UIKit owns tab-bar height (≈49pt + safe area);
        //       `height` below is the handoff's 92, held for a later custom bar
        //     item height, top padding 12px, item gap — likewise
        //     icon 23px, stroke-width 1.5 — SF Symbols in a SwiftUI `.tabItem`
        //       render at the system's tab metrics; there is no symbol
        //       configuration hook on `UITabBarItem` through SwiftUI.
        //       R10b's "idle icons may take ~26pt" rides on the same missing
        //       hook: neither `UITabBarAppearance` nor SwiftUI's `.tabItem`
        //       exposes a per-state icon point size, so idle icons KEEP the
        //       system size — the ruling's own fallback ("if UIKit fights
        //       you, keep current size and note it"). Noted here.
        //     transition: color 200ms ease — the comp crossfades a tab item's
        //       color on (de)selection; UIKit swaps the normal/selected
        //       appearance immediately and `UITabBarAppearance` exposes no
        //       animation hook for it.
        //   See the limitation note on `makeTabBarAppearance()`.

        /// SF Symbol names for the five tabs, in tab order. D2 (founder ruling,
        /// 2026-09-29, register T addendum 36): "Apple symbols at light weight,
        /// with the eye for Clarity." The handoff draws Lucide glyphs; these are
        /// the nearest SF Symbols.
        static let homeSymbol = "house"
        static let scheduleSymbol = "calendar"
        static let claritySymbol = "eye"                 // D2: nearest SF Symbol to Lucide's eye
        static let communitySymbol = "person.2"
        static let settingsSymbol = "slider.horizontal.3"

        /// Lucide's 1.5px stroke, nearest SF weight.
        static let symbolWeight: UIImage.SymbolWeight = .light

        /// Handoff icon size, pt. Drawn with `symbolWeight` via `symbolImage`.
        static let symbolPointSize: CGFloat = 24

        /// The tab glyph at `symbolPointSize` in `symbolWeight`, as a template
        /// image. A SwiftUI `.font` on an `Image(systemName:)` inside `.tabItem`
        /// is NOT honoured (probed on iOS 26.2, 2026-09-29: the glyph drew at the
        /// system's heavy fill weight), so the configuration is carried by the
        /// `UIImage` itself.
        static func symbolImage(_ name: String) -> Image {
            let configuration = UIImage.SymbolConfiguration(pointSize: symbolPointSize, weight: symbolWeight)
            guard let image = UIImage(systemName: name, withConfiguration: configuration) else {
                return Image(systemName: name)
            }
            return Image(uiImage: image.withRenderingMode(.alwaysTemplate))
        }

        /// README: tab bar 92 tall, 12 top padding.
        static let height: CGFloat = 92

        /// All five, in tab order — walked by the suite so a symbol name that
        /// stops resolving fails loudly instead of rendering an empty tab.
        static let allSymbols = [
            homeSymbol, scheduleSymbol, claritySymbol, communitySymbol, settingsSymbol,
        ]

        /// Handoff: every label shown (D1, 2026-09-29). The conditional title of
        /// R10b is gone; the seam stays so `TitheTabShell` keeps one place that
        /// decides what a tab's title is.
        ///
        /// ACCESSIBILITY (review C1, 2026-08-12): the `.accessibilityLabel` on the
        /// tab roots NEVER reaches the `UITabBarItem`. The VoiceOver names are
        /// carried by `TabBarItemAccessibilityWriter` in TitheTabShell.swift,
        /// which writes the live items directly and is pinned by
        /// `TabShellAccessibilityTests`.
        static func title(_ title: String, isSelected: Bool) -> String { title }

        /// The tab label's face: Futura Cyrillic Book (`TitheTypography.Face.accent`,
        /// the face the tracked-caps eyebrows use) at 11pt. Declared as a UIFont
        /// because `UITabBarAppearance` takes attributed-string attributes, not
        /// SwiftUI `Font`s. Returns nil rather than falling back to the system
        /// face: a silent fallback is the exact failure `BrandFontTests` exists to
        /// catch, so the caller is made to decide in the open.
        static var labelFont: UIFont? {
            UIFont(name: TitheTypography.Face.accent, size: labelSize)
        }
    }

    /// Builds the handoff tab bar as a `UITabBarAppearance`.
    ///
    /// WHY APPEARANCE AND NOT A CUSTOM BAR. The bar is a translucent ground-tinted
    /// surface over a blur with per-state icon and label colors, and
    /// `UITabBarAppearance` expresses all of that: `configureWithDefaultBackground()`
    /// supplies the system blur, `backgroundColor` lays the tint over it,
    /// `shadowColor` is the top rule (drawn at zero alpha: the handoff has no
    /// hairlines), and the item appearances carry `tabIdle` vs `tabSelected` and
    /// the label's Futura 11 face with 0.12em kern. A hand-built bar would buy only
    /// the bar height, at the cost of re-implementing selection, accessibility,
    /// Dynamic Type, VoiceOver ordering and the safe-area contract.
    ///
    /// D1 (founder ruling, 2026-09-29, register T addendum 36): "the handoff's bar
    /// replaces R10a and R10b. All five labels show; the selected one is full
    /// cream, the others dimmed, with no raised tile." So: no selection-indicator
    /// tile, and the idle label is `tabIdle`, never clear.
    ///
    /// WHAT THIS CANNOT REPRODUCE (the honest list):
    ///   • bar height — the handoff's 92; UIKit owns it (`TabBar.height` holds it).
    ///   • the exact blur radius — `.systemChromeMaterial` is UIKit's.
    ///   • the selection crossfade — UIKit applies the selected appearance at once.
    ///   • the handoff draws labels in caps; `UITabBarAppearance` has no text-case
    ///     hook, so the labels read in the sentence case the copy bank holds.
    ///
    /// iOS 26 (LIQUID GLASS) REGISTER — measured on the iPhone 17 simulator
    /// (iOS 26.2, 2026-08-12), before D1. The glass bar HONORS the title FONTS
    /// and therefore the face/size/kern; it IGNORES `backgroundColor` and
    /// `shadowColor` (a floating glass capsule, not a full-width tinted bar),
    /// `iconColor` and the title `.foregroundColor` in BOTH states, and
    /// `selectionIndicatorImage`. On iOS 26 the item colors come from SwiftUI
    /// `.tint` (selected, `tabSelected` via TitheApp) and a system vibrant color
    /// (idle). The 55% idle figures therefore govern iOS 17/18 only. The Mac
    /// carries only the iOS 26.2 runtime, so the iOS 17/18 rendering of this
    /// appearance has never been seen; that gap is tracked in
    /// .planning/PRE-SHIP-CHECKLIST.md.
    ///
    /// Pure and separate from `applyTabBarAppearance()` so the suite can assert
    /// what it produces without touching global appearance state.
    static func makeTabBarAppearance() -> UITabBarAppearance {
        let appearance = UITabBarAppearance()

        // Default background = the system blur, with the tint laid OVER it.
        appearance.configureWithDefaultBackground()
        appearance.backgroundColor = UIColor(tabBarFill)
        appearance.shadowColor = UIColor(hairline)

        // D1: no tile behind the selected item.
        appearance.selectionIndicatorImage = nil

        // D1: every label shows. Idle = `tabIdle` (55%), selected = `tabSelected`
        // (full cream); same face and kern in both states.
        var normalAttributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: UIColor(tabIdle),
            .kern: TabBar.labelKern,
        ]
        var selectedAttributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: UIColor(tabSelected),
            .kern: TabBar.labelKern,
        ]
        if let font = TabBar.labelFont {
            normalAttributes[.font] = font
            selectedAttributes[.font] = font
        }

        for item in [
            appearance.stackedLayoutAppearance,
            appearance.inlineLayoutAppearance,
            appearance.compactInlineLayoutAppearance,
        ] {
            item.normal.iconColor = UIColor(tabIdle)
            item.normal.titleTextAttributes = normalAttributes
            item.selected.iconColor = UIColor(tabSelected)
            item.selected.titleTextAttributes = selectedAttributes
        }

        return appearance
    }

    /// Installs the comp's bar on every tab bar in the app.
    ///
    /// `standardAppearance` and `scrollEdgeAppearance` get the SAME object on
    /// purpose. iOS 15+ falls back to a transparent scroll-edge bar when content
    /// is not scrolled under it, which would drop the tint and the hairline on
    /// exactly the short screens where the bar most needs its own edge. The comp
    /// draws one bar in one treatment; so does this.
    ///
    /// Called from `TitheApp.init()`, which runs before any tab bar is created —
    /// `UITabBar.appearance()` only reaches instances built after it is set.
    static func applyTabBarAppearance() {
        let appearance = makeTabBarAppearance()
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
}
