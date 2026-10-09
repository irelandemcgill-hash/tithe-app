import SwiftUI
import UIKit
import Accessibility

// MARK: - Color Tokens

enum TitheColors {

    // MARK: Raw Palette — NVA Brand Identity (May 2026)
    //
    // Four-color system: Skye (blue), Rouge (red), Cream, Espresso (dark).
    // Base values aligned to the 2026 brand deck (Baby Blue #A8C8E6, Vibrant Red
    // #D32929, Warm Butter Cream #FFF6D0, Light Gray #F1F1EB, Deep Charcoal #1E1515).
    // Ramp/contrast helpers (skyeMid/Deep, rougeDark/Warm, espresso variants) are
    // derived for WCAG AA and re-verified against the new bases — every guaranteed
    // pairing still clears 4.5:1 (text) / 3:1 (UI). Adjust bases here only.
    // Replaces the previous green/chartreuse palette.

    // Skye — calm, confident blue. Primary brand color.
    static let skye = Color(hex: "A8C8E6")          // light — accent on dark, highlights
    static let skyeMid = Color(hex: "6F94B4")        // mid — tints, decorative
    static let skyeDeep = Color(hex: "3D5A73")       // deep — accent in light mode

    // Rouge — consequence, weight, action.
    static let rouge = Color(hex: "D32929")          // mid — primary red
    static let rougeDark = Color(hex: "69161D")      // deep — dark contexts
    // Lighter warm-coral variant of rouge, introduced for the dark-mode
    // destructive token. Standard rouge on espressoDeep gives ~1.83:1 —
    // failing the 3:1 UI-component minimum and unsafe for destructive
    // labels ("Sign out", "Delete account"). rougeWarm hits ~5:1 against
    // espressoDeep and stays inside the warm earth-tone family rather
    // than shifting toward system-red brightness.
    static let rougeWarm = Color(hex: "D5847A")      // light — dark-mode destructive

    // Cream — warmth, light backgrounds, body.
    static let cream = butter                        // alias — token migration Phase A, 2026-09-18. Same value (FFF6D0).
    static let warmWhite = Color(hex: "FFFAF5")      // lightest — dark mode text

    // Espresso — dark backgrounds, light mode text.
    static let espresso = Color(hex: "2E1F13")          // handoff surface (design_handoff_tithe_launch README, 2026-09-27; was 2A2025)
    static let espressoDeep = Color(hex: "22160C")   // handoff ground (README → Design tokens, 2026-09-27, register T addendum 27; was 1E1515)

    // Neutrals
    static let stone = Color(hex: "8E8B87")          // warm gray — secondary text
    static let parchment = Color(hex: "D8D0C4")      // light borders

    // Extended Palette (derived, documented for semantic token backing)
    static let creamDark = bone                      // alias — token migration Phase A, 2026-09-18. Same value (F1F1EB).
    static let espressoMid = Color(hex: "2E1F13")     // handoff surface (2026-09-27; was 2D2824)
    static let espressoDeepest = Color(hex: "22160C") // handoff ground: one ground everywhere (2026-09-27; was 151210)

    // MARK: Flow-board comp roles (2026-08-12 flow lanes)
    //
    // The founder's flow-board comps (Tithe Splash / Permissions / Sign In /
    // Manifesto, .dc.html intake) carry a cream family the palette above does
    // not: #F5F1EA is the comps' ink-on-espresso cream and #EDE7D3 their
    // secondary cream (the splash lane named the latter privately as
    // `indicatorCream`; centralized here so the flow lanes share one value).
    // #FAF8F0 is the comps' paper ground. MERGE ATTENTION: sibling flow lanes
    // (flow-splash, flow-signin, flow-manifesto) may add the same roles —
    // reconcile to one block on merge.
    /// Comp cream ink on espresso grounds (flow comps' `--tithe` cream text).
    static let flowCream = Color(hex: "F5F1EA")
    /// Comp secondary cream (splash indicator, permissions last-CTA table).
    static let flowCreamDark = Color(hex: "EDE7D3")
    /// Comp paper ground (the flow comps' `--paper`).
    static let flowPaper = Color(hex: "FAF8F0")
    /// Alert ink on paper alert washes (comps' red-700).
    static let flowAlertInkPaper = Color(hex: "8E1818")
    /// Alert ink on espresso alert washes (comps' rose).
    static let flowAlertInkEspresso = Color(hex: "F0B4B4")

    // MARK: Legacy Aliases (deprecated — migrate to canonical names)
    //
    // These map old green-palette names to new NVA names. Use the canonical
    // token listed in the comment when writing new code. Existing references
    // will be migrated in a future pass.

    /// Deprecated. Use `skyeDeep` instead.
    static let courtGreen = skyeDeep
    /// Deprecated. Use `skyeMid` instead.
    static let forest = skyeMid
    /// Deprecated. Use `espressoDeep` instead.
    static let deepOlive = espressoDeep
    /// Deprecated. Use `interactive` for accent/selection, or `skye` for the raw color.
    static let chartreuse = skye
    /// Deprecated. Use `espresso` instead.
    static let ink = espresso
    /// Deprecated. Use `espresso` with opacity, or define a semantic token.
    static let charcoal = Color(hex: "332D30")
    /// Deprecated. Use `stone` instead.
    static let sage = stone
    /// Deprecated. Use `parchment` instead.
    static let parchmentBorder = parchment
    /// Deprecated. Use `rouge` instead.
    static let cognac = rouge
    /// Deprecated. Use `espressoDeep` instead. Identical value.
    static let onboardingDark = espressoDeep

    // MARK: Semantic Tokens (adaptive, mode-aware)

    static var background: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(Color(hex: "22160C"))   // espressoDeep (handoff ground, 2026-09-27)
                : UIColor(Color(hex: "A8C8E6"))   // skye — grounds are skye or espresso, never cream (founder ruling 2026-07-19)
        })
    }

    static var surface: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(Color(hex: "2D2824"))    // espressoMid
                : UIColor(Color(hex: "F1F1EB"))    // creamDark
        })
    }

    static var primaryText: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(Color(hex: "FFFAF5"))    // warmWhite
                : UIColor(Color(hex: "2A2025"))    // espresso
        })
    }

    static var secondaryText: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(Color(hex: "8E8B87"))    // stone — 5.4:1 on espressoDeep ✓ AA
                : UIColor(Color(hex: "4A4744"))    // deep stone — 5.3:1 on skye ground, 11:1 on creamDark cards ✓ AA (re-verified for the skye ground, 2026-07-19)
        })
    }

    static var accent: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(Color(hex: "A8C8E6"))    // skye
                : UIColor(Color(hex: "2A2025"))    // espresso
        })
    }

    static var accentForeground: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(Color(hex: "2A2025"))    // espresso
                : UIColor(Color(hex: "FFF6D0"))    // cream
        })
    }

    /// Interactive accent for selections, CTA highlights, progress fills.
    /// Dark backgrounds: Skye. Light backgrounds: Rouge.
    static var interactive: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(Color(hex: "A8C8E6"))    // skye
                : UIColor(Color(hex: "69161D"))    // rougeDark — 6.9:1 on skye ground ✓ AA (rouge measured 3.0 on skye; rouge stays available as a FILL/large-graphic token)
        })
    }

    /// Text/icon color on interactive backgrounds.
    static var interactiveForeground: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(Color(hex: "2A2025"))    // espresso on skye
                : UIColor(Color(hex: "FFF6D0"))    // cream on rouge
        })
    }

    /// Destructive actions: delete, disconnect, cancel subscription.
    /// Dark mode uses rougeWarm (~5:1 on espressoDeep) so destructive labels
    /// meet WCAG AA 4.5:1 for text and well exceed the 3:1 UI minimum.
    /// Standard rouge sat at ~1.83:1 and rendered destructive copy near-illegible.
    static var destructive: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(Color(hex: "D5847A"))    // rougeWarm — readable on dark
                : UIColor(Color(hex: "69161D"))    // rougeDark — weight on light
        })
    }

    /// Success/completion state.
    static var success: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(Color(hex: "A8C8E6"))    // skye
                : UIColor(Color(hex: "3D5A73"))    // skyeDeep
        })
    }

    /// Warm-neutral token for the Settlement "settled" badge and adjacent
    /// receding surfaces. Per locked CMO Ruling 2, settled rows must
    /// **recede**, not flip green — green celebrates, and a fulfilled
    /// obligation is a closed chapter, not a win. The token sits between
    /// `secondaryText` and `border` in voice: present, readable, but
    /// visually downstream of an active item.
    static var settled: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(Color(hex: "D8D0C4").opacity(0.55))  // parchment, muted
                : UIColor(Color(hex: "8C7E68"))                // warm earth taupe
        })
    }

    /// Warm-neutral token for a fitness obligation that is CARRYING — a gap inside
    /// its earn-back window (founder ruling R2, 2026-08-09).
    ///
    /// It argues from `settled`'s thesis and lands on the opposite side of it. Settled
    /// recedes because a fulfilled obligation is a closed chapter; carried stays
    /// PRESENT because the chapter is open. So: the same warm-neutral family, at full
    /// presence instead of muted — a live commitment reads as current, not as an
    /// alarm and not as history.
    ///
    /// What it is deliberately NOT is `destructive`. Fitness rows used the money
    /// vocabulary and the destructive red together, which made a commitment inside
    /// its own window look like an overdue bill. The earn-back window resolves a
    /// carried gap; the ledger does not, and the color should not imply the member
    /// is late for something.
    ///
    /// Contrast, measured against `surface` (the ledger card the chip sits on):
    /// light #786A54 on creamDark → 4.64:1 ✓ AA; dark parchment @75% composited on
    /// espressoMid → 6.05:1 ✓ AA (and 7.04:1 on the espressoDeep page ground). For
    /// comparison `settled` sits at 3.50:1 / 3.95:1, which is the receded reading it
    /// is supposed to have.
    static var carried: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(Color(hex: "D8D0C4").opacity(0.75))  // parchment, present
                : UIColor(Color(hex: "786A54"))                // warm earth taupe, deepened
        })
    }

    static var border: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(Color(hex: "A8C8E6").opacity(0.20))  // skye 20%
                : UIColor(Color(hex: "D8D0C4"))               // parchment
        })
    }

    static var divider: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(Color(hex: "8E8B87").opacity(0.20))  // stone 20%
                : UIColor(Color(hex: "2A2025").opacity(0.08))  // espresso 8%
        })
    }

    // MARK: Dashboard module surfaces (raw-literal sweep, 2026-08-10)
    //
    // These roles exist to retire the raw `Color.black` / `Color.white` the
    // design-coherence audit found across Screens+Views (H7). Every one of them
    // reproduces the EXACT composite that shipped before — the sweep is inert by
    // construction, not a retune. What changed is that the call sites no longer
    // carry a freehand literal or their own `colorScheme` branch.
    //
    // INVENTORY OF RECORD — 18 raw literal sites, resolved as:
    //   15  replaced by the roles below (all appearance-identical, both modes)
    //    1  REMOVED — LedgerView's toast drop shadow, per the no-shadows law
    //    2  left in place — Screen3_SignIn.swift:159 (.white label) and :161
    //       (Color.black fill), the Sign in with Apple button, whose appearance
    //       Apple mandates. Two literal sites in ONE component; see the note at
    //       Screen3_SignIn.swift:143.
    // The commit message on b626443 says "16 / 1 / 1" — that is off by exactly
    // this split, having counted the Apple button as one site. 15 / 1 / 2 is
    // correct. Zero of the 18 were dark-mode bugs: each already sat inside a
    // correct light/dark branch, so there is no class-(b) fix list for H7.
    //
    // ⚠️ DRIFT PRESERVED DELIBERATELY. The light-mode card alpha was already
    // inconsistent across the four dashboard cards — 0.40 (stat tiles), 0.55
    // (habit card), 0.60 (audit + recap cards) — and the border alpha likewise
    // (0.04 / 0.06). Harmonising them is a VISIBLE change and a design ruling,
    // so each rung is preserved as its own role instead. Collapse these to one
    // fill + one border when the founder's screens land; that is the whole
    // reason they are named and adjacent rather than scattered.
    //
    // Light faces composite over the skye ground (`background`); dark faces over
    // espressoDeep. Measured, and unchanged from what shipped:
    //   statTile   light #CBDEF0 · dark #241C1D
    //   moduleCard light #D8E6F4 · dark #2D2824
    //   peerCard   light #DCE9F5 · dark #2D2824
    // Text still clears AA on all three: `primaryText` 11.45–12.78:1 light /
    // 14.05–16.08:1 dark. See the `secondaryText` caveat on `moduleCardFill`.

    /// Stat-tile face (DashboardView stat cards). The lightest rung.
    static var statTileFill: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(Color(hex: "A8C8E6").opacity(0.04))  // skye 4% on espressoDeep
                : UIColor(Color.white.opacity(0.40))           // translucent white on skye
        })
    }

    /// Stat-tile hairline. Dark mode deliberately carries NO border — the tile
    /// is separated by tone alone there, which is why this resolves to clear.
    static var statTileBorder: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(Color.clear)
                : UIColor(Color.black.opacity(0.04))
        })
    }

    /// Module-card face (DashboardHabitCard). Mid rung.
    ///
    /// CAVEAT, pre-existing and NOT introduced by this sweep: `secondaryText`
    /// on this face measures 4.30:1 in dark mode — just under AA's 4.5:1. It is
    /// left alone here because raising it is a visible change; the stat tile's
    /// lighter face gives 4.92:1 and passes. Worth a ruling when the dashboard
    /// is redesigned.
    static var moduleCardFill: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(Color(hex: "2D2824"))                // espressoMid
                : UIColor(Color.white.opacity(0.55))
        })
    }

    /// Module-card hairline. `strokeBorder` draws INSIDE the shape, so the
    /// hairline composites over the card FILL, not over the page ground —
    /// measure it that way. Composited: light #CBD8E5 on the #D8E6F4 face =
    /// 1.14:1; dark #322E2C on the #2D2824 face = 1.09:1. A decorative edge,
    /// not a state-bearing control, so WCAG 1.4.11's 3:1 does not bind.
    ///
    /// (Corrected 2026-08-10: the first pass composited this against the skye
    /// GROUND rather than the card face and reported 1.56:1, and carried
    /// `controlBorderUnselected`'s dark figure across by mistake. Method for the
    /// next recompute: src-over the stated alpha onto the face hex above,
    /// unrounded, then WCAG 2.x relative luminance.)
    static var moduleCardBorder: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(Color(hex: "A8C8E6").opacity(0.04))  // skye 4%
                : UIColor(Color.black.opacity(0.06))
        })
    }

    /// Peer-card face (DashboardAuditCard, weekly-recap card). Heaviest rung.
    static var peerCardFill: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(Color(hex: "2D2824"))                // espressoMid — matches `surface`
                : UIColor(Color.white.opacity(0.60))
        })
    }

    /// Peer-card hairline in its resting (non-due) state. The DUE state keeps
    /// its own `destructive` border at the call site — that one carries meaning.
    static var peerCardBorder: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(Color(hex: "A8C8E6").opacity(0.08))  // skye 8%
                : UIColor(Color.black.opacity(0.04))
        })
    }

    /// Hairline between rows inside a module card. 1.14:1 light / 1.20:1 dark
    /// against the card face — deliberately near-subliminal.
    static var rowSeparator: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(Color.white.opacity(0.06))
                : UIColor(Color.black.opacity(0.06))
        })
    }

    /// Stroke on an UNSELECTED checkbox / radio (habit checkbox, legal consent).
    ///
    /// CAVEAT, pre-existing and NOT introduced by this sweep: this measures
    /// 1.40:1 light / 1.59:1 dark against the card face, well under the 3:1 that
    /// WCAG 1.4.11 asks of a UI component boundary. The suede surfaces already
    /// solved this with `inkControl` (3.54:1) and carry a comment saying so; the
    /// adaptive branch never got the same treatment. Preserved as-is because
    /// fixing it is a visible change — but it is a real defect and should be
    /// ruled on, not inherited silently.
    static var controlBorderUnselected: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(Color(hex: "A8C8E6").opacity(0.20))  // skye 20%
                : UIColor(Color.black.opacity(0.15))
        })
    }

    /// The checkmark glyph sitting on a FILLED control (rouge in light, skye in
    /// dark). 5.10:1 on rouge / 10.29:1 on skye.
    ///
    /// Deliberately NOT `interactiveForeground`, which is the semantically
    /// adjacent token: it would render cream #FFF6D0 (4.70:1) and espresso
    /// #2A2025 (9.06:1) instead. Both pass, so this is purely a question of
    /// whether the glyph should be pure or warm — a design ruling, not a
    /// correctness one, so the shipped appearance is preserved and flagged.
    /// Fold this into `interactiveForeground` if the answer is "warm".
    static var controlCheckGlyph: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(Color(hex: "1E1515"))                // espressoDeep on skye
                : UIColor(Color.white)                         // white on rouge
        })
    }

    /// Modal/loading scrim. The one place pure black is the right answer in both
    /// modes: a scrim is a light-blocker, not a surface tone, and tinting it
    /// warm would read as a colour cast over whatever it dims. Mode-invariant by
    /// design — this is the only sanctioned use of `Color.black` in the DESIGN
    /// SYSTEM.
    ///
    /// One other black survives in the app, for a different reason and on a
    /// different authority: the Sign in with Apple button
    /// (Screen3_SignIn.swift:143) is black because Apple's guidelines require
    /// it, not because the system chose it. That one is a platform mandate; this
    /// one is a design decision. Neither licenses a third.
    static var scrim: Color {
        Color.black.opacity(0.30)
    }

    // MARK: Suede (onboarding retheme, always light — design reference 2026-06)
    //
    // The designer's coded canvas ("Tithe — All Screens" batch 1) moves onboarding
    // to textured light blue grounds with espressoDeep as the text color. These
    // are fixed (non-adaptive) like the immersive tokens: onboarding is always
    // light, the way the active session is always dark. Spec:
    // .planning/audit-intake/DESIGN-REFERENCE-SPEC.md

    /// Powder-blue ground — Acts 1–2 (Welcome through Path made concrete).
    static let suedePowder = Color(hex: "C2D5E6")
    /// Lighter wash ground — Act 3 (The deal onward). The ground shift marks the act change.
    static let suedeWash = Color(hex: "D6E5F2")
    /// Deep slate-blue. CTA fill for low-stakes forward motion ("denim" in the design file).
    /// WCAG: design value #5C82A6 gave 3.61:1 with the bone label (fails AA for the
    /// 14.5pt CTA text); darkened ×0.85 to 4.76:1 while staying in family.
    static let denim = Color(hex: "4E6E8D")
    /// Near-white bone. Label color on denim/rouge CTAs; CTA fill on the stake screen.
    static let suedeBone = Color(hex: "F4F2EC")  // pre-2026-09-18 "bone"; the shipped suede CTA label. Retires into bone in Phase D.
    /// Cream-tinted selected surface (audit pills, app rows).
    static let selectionCream = Color(hex: "FBF3D6")
    /// Card face for unselected options on suede grounds (white at varying alpha in views).
    static let suedeFace = Color(hex: "FFFDF7")
    /// Photo-screen bases (full-bleed photography sits over these).
    static let nightBase = Color(hex: "0C1118")   // Problem, Sign-in
    static let slateBase = Color(hex: "23282D")   // Intent

    /// Warm charcoal — the Welcome subline ink on the designer's artboard
    /// (independent of the rouge headline so the turn line stays grounded).
    static let espressoWarm = Color(hex: "3A2A2A")

    /// Stake-dial knob hairline — the design's dark-red ring around the rouge
    /// knob (rgba(120,16,16,.4)); apply `.opacity(0.4)` at the call site.
    static let stakeKnobBorder = Color(hex: "781010")

    /// Directional-sheen dark stop — the lower shadow of the suede sheen
    /// gradient (TitheSuedeBackground); apply `.opacity(0.32)` at the call site.
    static let suedeSheenShadow = Color(hex: "141E2D")
    /// Vignette ink — the bottom stop of the suede vignette
    /// (TitheSuedeBackground); apply `.opacity(0.55)` at the call site.
    static let suedeVignette = Color(hex: "2C3C52")

    // Ink ramp on suede grounds (espressoDeep at the design file's exact alphas).
    /// Hairline borders + progress track on suede.
    static let inkLine = Color(hex: "1E1515").opacity(0.12)
    /// Disabled / inactive ink.
    static let ink28 = Color(hex: "1E1515").opacity(0.28)
    /// Eyebrows, links, micro copy. WCAG: the design's 0.45 alpha composited to
    /// 2.69:1 on the powder ground — well below AA for the 11.5–13.5pt text this
    /// role carries. Raised to 0.65 (4.71:1 on powder, the worst ground); the
    /// micro tier stays subordinate via size, weight, and casing. Mirrors the
    /// dark theme's immersiveSubtle raise (audit B1).
    static let ink45 = Color(hex: "1E1515").opacity(0.65)
    /// Sub / body copy on suede.
    static let ink70 = Color(hex: "1E1515").opacity(0.66)
    /// Unselected control strokes (radio rings, checkbox boxes) — UI components
    /// need 3:1; ink28 gave 1.79:1. 0.55 composites to 3.54:1 on powder.
    static let inkControl = Color(hex: "1E1515").opacity(0.55)

    // MARK: Immersive (active session, always dark)

    static let immersiveBackground = Color(hex: "151210")  // espressoDeepest
    static let immersiveSurface = Color(hex: "1E1515")     // espressoDeep
    static let immersiveText = Color(hex: "FFFAF5")        // warmWhite
    // immersiveSubtle is the dominant secondary-text token in the active session,
    // early-exit, and fitness-exit views. At stone × 0.60 on espressoDeepest the
    // composited contrast was 4.07:1 — below WCAG AA's 4.5:1 minimum for normal
    // text and read as consequence-decision copy ("$10 moves to your savings.",
    // "Slide to confirm your exit"). Raised to 0.75 gives ~4.7:1 while preserving
    // the quiet visual restraint that distinguishes these screens.
    static let immersiveSubtle = Color(hex: "8E8B87").opacity(0.75) // stone 75%
    static let holdProgress = Color(hex: "A8C8E6")         // skye

    // MARK: Immersive state colors (fixed — the counterpart the family was missing)
    //
    // The immersive screens force a dark ground, but their SELECTION, ACCENT, and
    // WARNING colors were reaching for the adaptive semantic tokens above. Those
    // resolve against the SYSTEM color scheme, not the screen's — so in Light Mode
    // `interactive` became rougeDark (#69161D) on espressoDeepest (#151210) at
    // ~1.4:1, and the member could not see which exit option they had selected on
    // a consequence screen. `destructive` did the same to the repeat-break line,
    // and `accent` to the "Return" button on the completion screen (audit P0-7).
    //
    // Rule for any always-dark surface: pair `immersive*` grounds with `immersive*`
    // state colors. Never mix an adaptive token onto a fixed ground.
    static let immersiveInteractive = Color(hex: "A8C8E6")  // skye — the dark-ground selection color
    static let immersiveAccent = Color(hex: "F5EDE4")       // cream — CTA fill that reads on espresso
    static let immersiveAccentForeground = Color(hex: "1E1515") // espressoDeep — label on that fill
    /// Warning/consequence text on a dark ground. Oxblood at full strength is
    /// unreadable there; this is the brand rouge lifted to carry AA on espresso.
    static let immersiveDestructive = Color(hex: "E8908F")

    // MARK: - Redesign grounds (Sept 2026) — 02-TOKENS §2, values read from the
    // prototype source verbatim. `ground` intentionally reuses `espressoDeep`'s
    // hex (1E1515) under a new semantic name — the prototype calls out the app
    // default dark ground on its own terms, and the design linter
    // (.claude/hooks/tithe-design-linter.sh) has no duplicate-hex check, only a
    // hardcoded-`Color(hex:)`-outside-this-file guard, so the alias is inert
    // for lint purposes. Precedent for a deliberate same-hex alias in this file:
    // `deepOlive`/`onboardingDark` already alias `espressoDeep` (line 84/98),
    // though those reference the constant rather than re-declaring the literal;
    // this block matches 02-TOKENS' literal form instead, per the verbatim
    // instruction.
    // MARK: - Canonical primitives (02-TOKENS.md §3.1, 2026-09-18)
    static let butter       = Color(hex: "FFF6D0")
    static let bone         = Color(hex: "F1F1EB")  // founder ruling 2026-09-18
    static let espressoTile = Color(hex: "241A18")
    static let espressoInk  = Color(hex: "2B1F14")

    // MARK: - Deprecated aliases — same value, old name. Removed when uses outside this file reach zero (§9).
    //
    // NOT marked `@available(*, deprecated, renamed:)` (contra the task brief's default):
    // these four names have 644 call sites combined (325 creamInk, 279 ground, 36
    // inkLightMode, 4 groundTile per `grep -c "is deprecated"` on a trial build with the
    // attribute applied) — well into the brief's own "hundreds" threshold for dropping the
    // attribute in favour of a plain doc comment. The project does not treat warnings as
    // errors (no `SWIFT_TREAT_WARNINGS_AS_ERRORS`/`GCC_TREAT_WARNINGS_AS_ERRORS` in
    // `Tithe.xcodeproj/project.pbxproj`), so nothing would have failed the build, but a
    // 644-warning jump is its own build-hygiene defect. `TokenMigrationPinTests` (Task B1)
    // carries the migration-tracking role instead.
    /// Deprecated. Use `bone` instead. Same value (F1F1EB).
    static let creamInk     = bone
    /// Deprecated. Use `espressoTile` instead. Same value (241A18).
    static let groundTile   = espressoTile
    /// Deprecated. Use `espressoInk` instead. Same value (2B1F14).
    static let inkLightMode = espressoInk
    /// Deprecated. Use `espressoDeep` instead. Same value (1E1515).
    static let ground       = espressoDeep

    // MARK: - Redesign grounds (Sept 2026) — 02-TOKENS §2, untouched by Phase A
    static let scrimBase    = Color(hex: "140E0C")  // photo scrim gradient base
    static let paper        = Color(hex: "FAF8F0")  // warm paper ground (light screens)
    static let statementInk = Color(hex: "F5F1EA")  // statement headlines and block titles
    static let insightSlate = Color(hex: "1F2A31")  // Clarity insight surface
    static let pendingGold  = Color(hex: "E3C87E")  // transfer pending eyebrow / value

    // MARK: - Semantic colours (02-TOKENS.md §3.2) — what a colour DOES
    static let backgroundPrimary        = espressoDeep
    static let backgroundImmersive      = espressoDeepest
    static let backgroundPaper          = paper
    static let backgroundUtility        = bone
    static let surfaceSubtleDark        = espressoTile
    static let textPrimaryOnDark        = bone
    static let textSecondaryOnDark      = bone.opacity(TitheOpacity.soft)          // 0.66
    static let textTertiaryOnDark       = bone.opacity(TitheOpacity.faint)         // 0.58
    static let textStatementSubOnDark   = bone.opacity(TitheOpacity.statementSub)  // 0.76
    static let textPrimaryOnLight       = espressoInk
    static let textSecondaryOnLight     = espressoInk.opacity(TitheOpacity.softLight)   // 0.70
    static let textTertiaryOnLight      = espressoInk.opacity(TitheOpacity.faintLight)  // 0.68
    static let dividerSubtleOnDark      = bone.opacity(TitheOpacity.hairline)           // 0.14
    static let dividerSubtleOnLight     = espressoInk.opacity(0.12)
    static let borderStrongOnDark       = bone.opacity(TitheOpacity.hairlineStrong)     // 0.30
    static let borderStrongOnLight      = espressoInk.opacity(0.24)
    static let actionPrimaryFill        = skye
    static let actionPrimaryInk         = espressoDeep
    static let actionCritical           = rouge
    static let stateCritical            = rouge   // a critical state and a financial moment share a colour, not a meaning
    static let financialAccent          = rouge
    static let stateCarriedSurface      = butter
    static let stateSettlementSurface   = butter
}

// MARK: - Typography Tokens
//
// ── CORRECTED 2026-07-31 (audit, Area 3): the block below described a
// Figtree + Inter two-tier system that NO LONGER EXISTS in code. Every token
// in this struct resolves to Neue Haas Display (Bold ×21 / Mediu ×10 /
// Roman ×18) or FuturaCyrillicBook (×3) — verified by grep; there are ZERO
// Font.custom("Figtree…")/("Inter…") references anywhere in the app. The
// brand adopted Neue Haas + Futura (task #51: "Adopt Inter — SUPERSEDED by
// Neue Haas Display") and the tokens were migrated without this prose being
// updated.
//
// ── CONSOLIDATED 2026-08-10 (design-coherence lane, H6): this struct is now
// the app's ONE type layer. The face constants of record are `Face` below —
// they used to live in AppDesignSystem.swift, and were additionally repeated
// as raw string literals ×52 down this ramp. `AppFont` and `FocusHomeType`
// are now typealiases onto `Handoff` and `Focus` at the bottom of this struct,
// so all three former helpers are one declaration site with zero call-site
// churn. All three already resolved to the same four bundled faces, which is
// why this was a mechanical move and not a redesign: no face, size, weight or
// tracking changed anywhere.
//
// Extend THIS struct. Adding a fourth parallel helper is the thing the
// consolidation exists to prevent.
//
// ⚠️ CONSEQUENCE, still open (flagged, not fixed — pbxproj/Info.plist churn
// pre-launch): the Figtree + Inter files remain BUNDLED (Tithe/Fonts/ +
// Info.plist UIAppFonts) as dead weight. Unbundle at the next housekeeping
// pass, the way RomeluVomelu/RoyaleCouture were.
//
// The superseded description is kept below verbatim as the decision record
// it contains (Ireland's direction, 2026-06-02) — history, not current truth:
//
// TWO-TIER TYPE SYSTEM (Ireland's direction, 2026-06-02): [SUPERSEDED]
//   - DISPLAY TIER = Figtree — display / headline / title / CTA. Carries warmth
//     and brand character where type is seen big.
//   - TEXT + DATA TIER = Inter (Inter_18pt) — body / label / caption / subtitle
//     and every number that matters (ledger, money, timer digits). Chosen for
//     small-size legibility, Dynamic Type, and tabular figures (tnum) so amounts
//     stay aligned and unambiguous on a money app.
//   - SCRIPT accent = Inter Italic — quotes / celebration; the one italic role.
//
// RomeluVomelu, RoyaleCouture-Serif/Sans, and LuxuriousScript were removed
// (token refs migrated + font files unbundled from Info.plist/pbxproj).
//
// `relativeTo:` on every token preserves Dynamic Type (still true).

struct TitheTypography {

    // MARK: Faces — the bundled brand family (the ONE place face names live)
    //
    // Consolidated here 2026-08-10 (design-coherence lane, H6). These four
    // PostScript names were previously declared in `AppFont` (AppDesignSystem)
    // AND repeated as raw string literals ×52 across the ramp below. A wrong
    // name here fails loudly in `BrandFontTests`; a wrong name in a scattered
    // literal used to fail SILENTLY, because `Font.custom` falls back to the
    // system face without complaint.
    //
    // Note the Medium face's PostScript name is genuinely truncated inside the
    // font file itself: "NeueHaasDisplay-Mediu". That is not a typo.
    enum Face {
        /// 75 Bold — loud hero, key numerals, the suede display ramp.
        static let bold   = "NeueHaasDisplay-Bold"
        /// 65 Medium — standard headlines, strong labels, CTA.
        static let medium = "NeueHaasDisplay-Mediu"
        /// 55 Roman — calm sentence-case body, labels, captions.
        static let roman  = "NeueHaasDisplay-Roman"
        /// Futura Cyrillic — geometric caps for micro-labels (eyebrows,
        /// field labels, folios). Never headline or body per the handoff law.
        static let accent = "FuturaCyrillicBook"
    }

    // MARK: Icons — SF Symbol sizing (build-16 UI-consistency pass)
    // The text ramp below is fully token-enforced; the drift the audit found
    // was symbol-size literals repeated across screens. Fixed sizes (no
    // relativeTo) to match existing rendering exactly — Dynamic-Type-scaling
    // icons is a deliberate phase-3 question, not a cleanup side effect.
    /// Empty/error-state hero symbol (was `.system(size: 36, weight: .ultraLight)` ×2).
    static let iconHero = Font.system(size: 36, weight: .ultraLight)
    /// Inline symbol beside body text (checkmarks, status glyphs).
    static let iconInline = Font.system(size: 16)
    /// Small badge/row symbol (source markers, outcome glyphs).
    static let iconBadge = Font.system(size: 12, weight: .medium)
    /// Disclosure chevron.
    static let iconChevron = Font.system(size: 11, weight: .medium)

    // Display — Figtree SemiBold (hero numbers, feature titles). 64 > 56 > 48.
    static let displayLarge = Font.custom(Face.bold, size: 64, relativeTo: .largeTitle)  // 64 = brand special max
    static let displayMedium = Font.custom(Face.bold, size: 56, relativeTo: .largeTitle)
    static let displaySmall = Font.custom(Face.bold, size: 48, relativeTo: .largeTitle)

    // Headlines — Figtree Medium (section titles, screen headers).
    static let headlineLarge = Font.custom(Face.medium, size: 32, relativeTo: .title)
    static let headlineMedium = Font.custom(Face.medium, size: 28, relativeTo: .title2)
    static let headlineSmall = Font.custom(Face.medium, size: 24, relativeTo: .title3)
    // Was RomeluVomelu-Italic; now upright Figtree Medium (token kept for source compatibility).
    static let headlineItalic = Font.custom(Face.medium, size: 32, relativeTo: .title)

    // Titles — Figtree Medium (priming screens, sub-section headers).
    static let titleLarge = Font.custom(Face.medium, size: 26, relativeTo: .title2)

    // Subtitles — Inter Regular (descriptive, secondary emphasis). Upright now
    // (were RomeluVomelu-Italic).
    static let subtitleLarge = Font.custom(Face.roman, size: 17, relativeTo: .subheadline)
    static let subtitleMedium = Font.custom(Face.roman, size: 16, relativeTo: .subheadline)
    static let subtitleSmall = Font.custom(Face.roman, size: 14, relativeTo: .footnote)
    /// Phase 9 — Roman 13. `Tithe Habits.dc.html:149` draws the habit-row
    /// tenure column at `font-size:13px;line-height:1.4` with no
    /// `font-weight`, i.e. the root Roman. 02-TOKENS §3 has no 13pt row at
    /// all — a REPORTED table gap, named here rather than rounded up to
    /// `subtitleSmall`'s 14, which would widen the column and lift its box by
    /// 1.4pt. Its line box is `LineBox.caption13`.
    static let subtitleSmall13 = Font.custom(Face.roman, size: 13, relativeTo: .caption)

    // Body — Inter Regular (interface font, 18pt optical cut).
    static let bodyLarge = Font.custom(Face.roman, size: 18, relativeTo: .body)
    /// "Record cell label" (02-TOKENS §3). UPDATED 2026-09-02 — table wins per
    /// the redesign token-conflict resolution policy: was `size: 16`; the
    /// table specifies Roman 17pt (face unchanged, size only). `relativeTo`
    /// unchanged. KNOWN BLAST RADIUS (grep, 2026-09-02): 28 existing call
    /// sites (Theme.swift, PresetsManagementView, LedgerView,
    /// AuditHistoryView, AuditCheckInView, SessionHistoryView, AddHabitSheet,
    /// HomeView, SignInView, ScheduleMonthView, +18 more) — none are redesign
    /// screens and none have been visually re-verified against a reference
    /// PNG. Flagged for founder/dispatcher review in the Phase 0 Task 2
    /// report; `BrandFontTests.characterizationTable` updated in this commit.
    static let bodyMedium = Font.custom(Face.roman, size: 17, relativeTo: .body)
    static let bodySmall = Font.custom(Face.roman, size: 16, relativeTo: .subheadline)  // 16 = brand body minimum
    static let bodyXSmall = Font.custom(Face.roman, size: 14, relativeTo: .footnote)

    // Labels + Captions — Inter Regular.
    /// "Choice name, settle title" (02-TOKENS §3). UPDATED 2026-09-02 — table
    /// wins: was `Font.custom(Face.roman, size: 17, relativeTo: .callout)`;
    /// the table specifies Medium 19pt. `relativeTo` unchanged. KNOWN BLAST
    /// RADIUS (grep, 2026-09-02): 6 existing call sites (SignInView,
    /// CommunityFeedView, ScheduleOverviewRow, CommunityPieceReaderView,
    /// FitnessExitDecisionView, +1) — none re-verified visually. Flagged for
    /// founder/dispatcher review; `BrandFontTests.characterizationTable`
    /// updated in this commit.
    static let labelLarge = Font.custom(Face.medium, size: 19, relativeTo: .callout)
    /// "Terms value" (02-TOKENS §3). UPDATED 2026-09-02 — table wins: was
    /// `Font.custom(Face.roman, size: 15, relativeTo: .subheadline)`; the
    /// table specifies Medium 18pt. `relativeTo` unchanged. KNOWN BLAST
    /// RADIUS (grep, 2026-09-02): 23 existing call sites
    /// (PresetsManagementView, SettingsView, HomeView, AddHabitSheet,
    /// HabitsView, SessionHistoryView, ScheduleDayView, CommunityFeedView,
    /// CommunityView, InviteLinkView, +13 more) — none re-verified visually.
    /// Flagged for founder/dispatcher review; `BrandFontTests.characterizationTable`
    /// updated in this commit.
    static let labelMedium = Font.custom(Face.medium, size: 18, relativeTo: .subheadline)
    static let labelSmall = Font.custom(Face.roman, size: 14, relativeTo: .footnote)
    static let labelXSmall = Font.custom(Face.roman, size: 13, relativeTo: .footnote)
    static let captionLarge = Font.custom(Face.roman, size: 12, relativeTo: .caption)
    static let captionSmall = Font.custom(Face.roman, size: 12, relativeTo: .caption2)  // 12 = brand UI-scale floor

    // CTA — Figtree Medium (buttons and calls to action).
    static let ctaLarge = Font.custom(Face.medium, size: 22, relativeTo: .title3)
    static let ctaMedium = Font.custom(Face.medium, size: 20, relativeTo: .title3)

    // Script — Inter Italic (quotes, celebrations, sparingly). The one
    // expressive accent: real Inter italics carry the flourish LuxuriousScript
    // used to provide.
    static let scriptLarge = Font.custom(Face.accent, size: 28, relativeTo: .title2)
    static let scriptMedium = Font.custom(Face.accent, size: 22, relativeTo: .title3)
    static let scriptSmall = Font.custom(Face.accent, size: 18, relativeTo: .body)

    // Serif accent — Inter Regular (special labels). Was RoyaleCouture-Serif;
    // token name retained for source compatibility (no serif in use anymore).
    static let serifAccentLarge = Font.custom(Face.roman, size: 20, relativeTo: .callout)
    static let serifAccentMedium = Font.custom(Face.roman, size: 16, relativeTo: .subheadline)

    // MARK: Suede ramp (design reference 2026-06 — Figtree Bold/ExtraBold)
    //
    // The onboarding retheme leans on weights heavier than the original two-tier
    // system. Tracking values from the design file are applied at call sites via
    // .tracking() (em × size), since Font tokens can't carry letterSpacing.
    // Spec: .planning/audit-intake/DESIGN-REFERENCE-SPEC.md §A1.

    /// Welcome hero line ("Your attention has a price.") — 41/0.98.
    static let suedeHero = Font.custom(Face.bold, size: 41, relativeTo: .largeTitle)
    /// Moment-screen headline, large (Your tithe) — 40.
    static let suedeMomentLarge = Font.custom(Face.bold, size: 40, relativeTo: .largeTitle)
    /// Moment-screen headline (Permission) — 38.
    static let suedeMoment = Font.custom(Face.bold, size: 38, relativeTo: .largeTitle)
    /// Moment-screen headline, compact (Name apps) — 36.
    static let suedeMomentCompact = Font.custom(Face.bold, size: 36, relativeTo: .largeTitle)
    /// Terminal word ("Named.") — 46.
    static let suedeTerminal = Font.custom(Face.bold, size: 46, relativeTo: .largeTitle)
    /// Terminal phrase ("The door is held.") — 34.
    static let suedeTerminalPhrase = Font.custom(Face.bold, size: 34, relativeTo: .title)
    /// List-screen headline (Reclaim / How it works / Choose path) — 28/1.05.
    static let suedeTitle = Font.custom(Face.bold, size: 28, relativeTo: .title)
    /// Emphatic screen headline (Path made concrete) — 30/1.08.
    static let suedeTitleEmphatic = Font.custom(Face.bold, size: 30, relativeTo: .title)
    /// The Deal terms — Figtree SemiBold 24/1.34 (600; design says 600 = existing SemiBold).
    static let suedeDealTerms = Font.custom(Face.bold, size: 24, relativeTo: .title2)
    /// The Deal close line — 26 ExtraBold.
    static let suedeDealClose = Font.custom(Face.bold, size: 26, relativeTo: .title2)
    /// Problem stat hero — 118/0.84 tabular (apply .monospacedDigit() at call site).
    static let suedeStatHero = Font.custom(Face.bold, size: 118, relativeTo: .largeTitle)
    /// Stake amount — 92/0.9 tabular.
    static let suedeStakeAmount = Font.custom(Face.bold, size: 92, relativeTo: .largeTitle)
    /// Card/option title (path cards) — Figtree Bold 19.
    static let suedeCardTitle = Font.custom(Face.bold, size: 19, relativeTo: .headline)
    /// Selection pill label — Figtree SemiBold 18.
    static let suedePill = Font.custom(Face.bold, size: 18, relativeTo: .body)
    /// Tracked-uppercase CTA label — Inter SemiBold 14.5/.16em (track at call site: ~2.3).
    static let suedeCTA = Font.custom(Face.medium, size: 14.5, relativeTo: .callout)
    /// Kicker — Inter SemiBold 11.5/.28em uppercase (track ~3.2).
    static let suedeKicker = Font.custom(Face.medium, size: 11.5, relativeTo: .caption)
    /// Micro under CTA — Inter Regular 12.5/1.45.
    static let suedeMicro = Font.custom(Face.roman, size: 12.5, relativeTo: .caption)
    /// Sub / helper under headlines — Inter Regular 15.5/1.5 (sizes 14.5–16.5 in spec; one token).
    static let suedeSub = Font.custom(Face.roman, size: 15.5, relativeTo: .subheadline)
    /// Moment-screen body — Inter Regular 16 (roomier than suedeSub; pair with
    /// lineSpacing 8). The priming bodies (Permission, Select apps, Health,
    /// Notifications) share this role.
    static let suedeBody = Font.custom(Face.roman, size: 16, relativeTo: .body)
    /// Tertiary text link (Why this matters, Try again, Edit selection,
    /// Restore purchases…) — Inter Medium 13.5, one size for the link tier.
    static let suedeLink = Font.custom(Face.medium, size: 13.5, relativeTo: .footnote)
    /// Audit intro headline — Figtree ExtraBold 32 (sits between screenTitle 28
    /// and terminalPhrase 34 in the design file's ramp).
    static let suedeTitleHero = Font.custom(Face.bold, size: 32, relativeTo: .title)
    /// Audit question prompt — Figtree ExtraBold 24.
    static let suedeQuestionTitle = Font.custom(Face.bold, size: 24, relativeTo: .title2)
    /// Info-sheet title (SuedeInfoSheet) — Bold 24; same value as
    /// suedeQuestionTitle, kept as its own semantic role.
    static let suedeSheetTitle = Font.custom(Face.bold, size: 24, relativeTo: .title2)
    /// Audit selection-pill label (AuditPill) — Bold 17.5; sits just under
    /// suedePill (18) and stays 17.5 to match the shipped rendering exactly.
    static let suedeAuditPill = Font.custom(Face.bold, size: 17.5, relativeTo: .body)

    // MARK: Tab shell (founder's comp bridge, 2026-08-12)
    //
    // The ONE type role Slice A needs. The comp ("Tithe Tabs.dc.html") sets its
    // tab labels in Neue Haas at weight 500 — this app's `Face.medium` — at 12px
    // with 0.06em tracking. No other role is added here: the comp's remaining
    // type belongs to the screens (Slices B–F), and the Futura-vs-Neue-Haas
    // eyebrow question stays open with the founder. The tab bar has no eyebrows,
    // so this slice does not touch it.

    /// Tab-bar item label — comp weight 500 @ 12px. Track with
    /// `Tracking.tabLabel`. Its UIKit twin (`UITabBarAppearance` takes attributed
    /// strings, not `Font`) was `TitheTabsTheme.tabLabelUIFont`. Since D1
    /// (2026-09-29) the live bar's label is `TitheTabsTheme.TabBar.labelFont`,
    /// Futura 11, and this role no longer mirrors it (it still serves other rungs).
    static let tabLabel = Font.custom(Face.medium, size: 12, relativeTo: .caption)

    /// Tracking (pt) for `tabLabel` — the comp's 0.06em × 12px.
    /// No longer mirrors `TitheTabsTheme.TabBar.labelKern` (D1, 2026-09-29: the
    /// live bar tracks 0.12em at 11pt); kept for this role's other call sites.
    ///
    /// Named `Tracking`, NOT `Track`: `Handoff.Track` (below) predates this
    /// enum, and an outer `Track` would be shadowed inside `Handoff` — an
    /// unqualified `Track` there would silently resolve to the inner one.
    enum Tracking {
        static let tabLabel: CGFloat = 0.72
    }

    // MARK: Flow-board comp ramp (2026-08-12 flow lanes — permissions first)
    //
    // The founder's flow comps set headlines in Neue Haas Bold 34/-0.03em and
    // everything conversational — subs, CTA labels, footnotes, checklist rows —
    // in Futura Cyrillic Book (`Face.accent`), which is why these roles are
    // accent-faced rather than Roman. D13: the app already bundles both faces;
    // no new fonts.
    //
    // The permissions device VIGNETTE depicts an iPhone lock screen; the comp
    // sets that mock in -apple-system. In-app the mock renders in brand faces
    // instead (medium for SF-semibold, roman for SF-regular): the type system's
    // registry test forbids unregistered system-face text tokens, and the mock
    // is a decorative illustration, not OS chrome. Divergence flagged in the
    // lane report.

    /// Flow headline — comp 700 34/1.06/-0.03em. Track at call site (-1.02).
    static let flowHeadline = Font.custom(Face.bold, size: 34, relativeTo: .title)
    /// Flow body / sub / CTA / checklist row — comp Futura 17.
    static let flowBody = Font.custom(Face.accent, size: 17, relativeTo: .body)
    /// Flow footnote — comp Futura 14/1.5.
    static let flowFootnote = Font.custom(Face.accent, size: 14, relativeTo: .footnote)
    /// Flow denied-alert line — comp Futura 14.5/1.5.
    static let flowDenied = Font.custom(Face.accent, size: 14.5, relativeTo: .footnote)
    /// Flow secondary action (Not now) — comp Futura 16.
    static let flowSecondary = Font.custom(Face.accent, size: 16, relativeTo: .callout)
    /// Flow checklist state label — comp 500 12/0.08em uppercase.
    static let flowStateLabel = Font.custom(Face.medium, size: 12, relativeTo: .caption)
    /// Vignette lock-screen date — comp SF 13.
    static let flowMockDate = Font.custom(Face.roman, size: 13, relativeTo: .caption)
    /// Vignette lock-screen clock — comp SF Display 600 52/-0.02em.
    static let flowMockTime = Font.custom(Face.medium, size: 52, relativeTo: .largeTitle)
    /// Vignette notification title — comp SF 600 12.5.
    static let flowMockTitle = Font.custom(Face.medium, size: 12.5, relativeTo: .caption)
    /// Vignette notification body — comp SF 12/1.35.
    static let flowMockBody = Font.custom(Face.roman, size: 12, relativeTo: .caption)
    /// Vignette notification meta ("now") — comp SF 11.
    static let flowMockMeta = Font.custom(Face.roman, size: 11, relativeTo: .caption2)

    // MARK: - Redesign type scale (Sept 2026) — 02-TOKENS §3, swift block verbatim
    //
    // The exact set the prototype uses. Do not interpolate new sizes.

    static let amountFigure      = Font.custom(Face.bold,   size: 88, relativeTo: .largeTitle)
    static let clockFigure       = Font.custom(Face.bold,   size: 76, relativeTo: .largeTitle)
    static let heroFigure        = Font.custom(Face.bold,   size: 68, relativeTo: .largeTitle)
    static let displayHeadline   = Font.custom(Face.bold,   size: 44, relativeTo: .title)
    static let statementHeadline = Font.custom(Face.bold,   size: 38, relativeTo: .title)
    static let headlineBold      = Font.custom(Face.bold,   size: 34, relativeTo: .title)
    static let blockTitle        = Font.custom(Face.bold,   size: 22, relativeTo: .title3)
    static let subLarge          = Font.custom(Face.roman,  size: 19, relativeTo: .body)
    /// The pill label. CORRECTED 2026-09-29 (step 2, Task 12, controller ruling): Medium 17, was
    /// Bold 17 (02-TOKENS §3). The launch handoff is the binding spec: `design_handoff_tithe_launch/
    /// README.md:66`, "Pill label: 17px Medium", and every pill on the boards is
    /// `font-weight:500;font-size:17px`. Every `TithePillButton`, `TitheHoldButton` and the two
    /// onboarding labels that draw this token move together.
    static let ctaLabel          = Font.custom(Face.medium, size: 17, relativeTo: .body)
    /// Handoff type scale (`design_handoff_tithe_launch/README.md` → Design tokens): "Notice
    /// line: 15px" at Medium on the email sheet (board G2e: "15px Medium, cream at 100%").
    static let noticeMedium15    = Font.custom(Face.medium, size: 15, relativeTo: .subheadline)
    /// Handoff: "secondary text link 16px Medium at 70%".
    static let linkMedium16      = Font.custom(Face.medium, size: 16, relativeTo: .subheadline)
    /// Handoff: "Body / sub line: 20px or 19px Roman"; the email sheet's field text.
    static let fieldRoman20      = Font.custom(Face.roman,  size: 20, relativeTo: .body)
    static let microLabel        = Font.custom(Face.accent, size: 11, relativeTo: .caption)
    static let microValue        = Font.custom(Face.accent, size: 12, relativeTo: .caption)

    // MARK: Redesign type scale — remaining §3 table rows (not in the verbatim
    // swift block; `relativeTo` not specified by 02-TOKENS for these three, so
    // it is chosen here by the same size→TextStyle mapping `Focus.style(for:)`
    // already uses elsewhere in this file (25≤size<31 → .title, 21≤size<25 →
    // .title2, size<21 → .title3), for consistency with the rest of the ramp.

    /// Card price / deck value — 02-TOKENS §3 "Card price / deck value", Bold 26.
    static let priceFigure = Font.custom(Face.bold, size: 26, relativeTo: .title)
    /// Clock cell value — 02-TOKENS §3 "Clock cell value", Medium 24.
    static let cellFigure = Font.custom(Face.medium, size: 24, relativeTo: .title2)
    /// Step text, deal sentence — 02-TOKENS §3 gives a 20–21 range for this one
    /// role ("Step text, deal sentence | Medium | 20–21"); the token fixes 20pt
    /// as the base value. A call site needing the 21pt "deal sentence" variant
    /// applies its own `.font(.custom(Face.medium, size: 21, relativeTo: .title2))`
    /// until the handoff resolves the range to two named tokens.
    static let stepBody = Font.custom(Face.medium, size: 20, relativeTo: .title3)

    // MARK: Home Act I/II sizes (Sept 2026, Task 6) — NOT in 02-TOKENS §3's
    // table (which says "do not interpolate new sizes"), because these three
    // are read off the actual ground truth for `homeIdle` — the Commit Flow
    // component's `home` screen state (`Tithe Commit Flow.dc.html`, the
    // source `reference/homeIdle.png` was captured from) — rather than off
    // 02-TOKENS' own table, which does not enumerate them. Reported as a
    // 02-TOKENS gap, not resolved by inventing a "close enough" existing
    // token: matching the reference pixels is the hard gate.
    //
    // `recordFigure` (54pt) is NOT a one-off — the same 54px Bold −0.045em
    // figure also renders Clarity's "312h 40m" (same file, `isClarity`
    // block), confirming it as a real third rung on the hero-figure ladder
    // (68/76/88 already named; 54 was missing).
    /// Home's Commit-Flow hero headline — "Decide where your attention
    /// goes." (`Tithe Commit Flow.dc.html:68`, 42px Bold, tracking −0.038em).
    static let homeCommitHero = Font.custom(Face.bold, size: 42, relativeTo: .title)
    /// The record-sheet reclaimed figure — "42h 18m" (`Tithe Commit
    /// Flow.dc.html:82`, 54px Bold, tracking −0.045em) — and Clarity's
    /// "312h 40m" (`:303`, same size/weight/tracking).
    static let recordFigure = Font.custom(Face.bold, size: 54, relativeTo: .largeTitle)
    /// Home's Act I date line — "Thursday, Aug 28" (`Tithe Commit
    /// Flow.dc.html:65`, 14px Medium, no letter-spacing).
    static let homeDateLabel = Font.custom(Face.medium, size: 14, relativeTo: .footnote)
    /// Redesign Phase 5 (`_claude_code/screens/05-home.md`) — the 30px Bold
    /// headline shared by `homeActive` ("Your morning is protected until
    /// 11."), `homeSoon`'s name row, and `homeUnreadable` ("We can't read
    /// your Tithe history right now.") — `Tithe Tabs.dc.html`'s own
    /// `activeHeadline`/`nextName`/`hsUnreadable` rows, all `font-weight:700;
    /// font-size:30px;line-height:1.1;letter-spacing:-0.03em`. NOT in
    /// 02-TOKENS §3's table (same "read off the actual ground truth" gap
    /// `homeCommitHero`/`recordFigure` above already document) and NOT the
    /// same rung as `headlineBold` (34pt, −0.030em) — a real, distinct 30pt
    /// size the table does not enumerate.
    static let homeTitleHeadline = Font.custom(Face.bold, size: 30, relativeTo: .title2)
    /// Redesign Phase 5 — the 40px Bold headline `Tithe Tabs.dc.html`'s own
    /// `hsIdle`/`hsEmpty` rows share ("Your time is still yours." /
    /// "Start with what your attention is worth.",
    /// `font-weight:700;font-size:40px;line-height:1.02;letter-spacing:
    /// -0.038em`). Iteration 1 substituted `displayHeadline` (44pt, the
    /// nearest existing rung) for this role and it measurably changed the
    /// wrap: `homeEmpty`'s reference wraps "Start with what your / attention
    /// is worth." (two lines); at 44pt the same string wraps to three
    /// ("Start with what / your attention is / worth."), a real structural
    /// difference (extra line height, CTA/footer pushed down), not
    /// cross-renderer noise — closed by adding the correct 40pt token
    /// rather than fighting the wrap with a narrower frame.
    static let homeIdleHeadline = Font.custom(Face.bold, size: 40, relativeTo: .title)
    /// Step 2, Task 7 — the handoff's text-led Home statement, H1 "Screen Time access is off."
    /// (`design_handoff_tithe_launch/boards/Home Workbench.dc.html:56`: `font-weight:700;
    /// font-size:46px;line-height:0.98;letter-spacing:-0.03em`). Deliberately NO `LineBox`: 0.98 is
    /// under Neue Haas's 1.000em natural line, and a compressed box is a FIXED frame per line
    /// (`TitheLineBoxModifier`), which a wrapping statement at a larger text size would overflow.
    /// Drawn at its natural 1.0 line, 0.9pt per line taller than the markup.
    static let homeStatementHeadline = Font.custom(Face.bold, size: 46, relativeTo: .largeTitle)
    /// The opening (plan 2026-10-09; her board 01–05, register §T addenda 30, 67, 68): beat 1's
    /// headline, Bold 52, line 1.03.
    static let openingHeadlineFirst = Font.custom(Face.bold, size: 52, relativeTo: .largeTitle)
    /// The opening, beats 2–5: Bold 46, line 1.03.
    static let openingHeadline = Font.custom(Face.bold, size: 46, relativeTo: .largeTitle)
    /// 09 How it works (her board; register §T addendum 69): headline Bold 44, line 1.03.
    static let howItWorksHeadline = Font.custom(Face.bold, size: 44, relativeTo: .largeTitle)
    /// 09's step label (SET / PROTECT / REDIRECT): Bold 20.
    static let howItWorksStepLabel = Font.custom(Face.bold, size: 20, relativeTo: .title3)
    /// 09's step line: Roman 16, line 1.4.
    static let howItWorksStepLine = Font.custom(Face.roman, size: 16, relativeTo: .body)
    /// 09's step numeral: Futura 12, tracked 0.16em, skye.
    static let howItWorksNumeral = Font.custom(Face.accent, size: 12, relativeTo: .caption2)
    /// Step 2, Task 7 — the body line under that statement, H1's P-96 (`Home Workbench.dc.html:56`:
    /// `font-size:20px;line-height:1.35`; README "Body / sub line: 20px ... Roman, line-height 1.35").
    static let homeStatementBody = Font.custom(Face.roman, size: 20, relativeTo: .body)
    /// Step 2, Task 8 — the H2 / H2b hero figure ("1h 30m", "42h 18m"): Bold 64 at -0.04em,
    /// measured on the founder's v2 pictures (`rulings-v2/H2 Home.jpg`, `H2b Home.jpg`: 46pt digit
    /// ink, "42h 18m" 227pt wide at 402pt). Natural 1.0 line, so no `LineBox`.
    static let homeHeroFigure = Font.custom(Face.bold, size: 64, relativeTo: .largeTitle)
    /// Step 2, Task 9 — H3's countdown, "1h 27m" over "left to reclaim". Bold 84, measured on the
    /// founder's v2 picture (`rulings-v2/H3 Active.jpg` at 402pt: 58pt digit ink, the figure about
    /// 242pt wide). The board's 96 drew the retired clock form "1:27"; her durations rule replaced
    /// it with the duration, which she draws smaller. Tracking is the figure ladder's -0.045em
    /// (`clockFigure`, `heroFigure`, `amountFigure`). Natural 1.0 line, so no `LineBox`.
    static let homeActiveFigure = Font.custom(Face.bold, size: 84, relativeTo: .largeTitle)
    /// Step 2, Task 9 — H3's P-100 line, "Protected until 5:30 PM." (`Home Workbench.dc.html`, H3:
    /// `font-weight:500;font-size:22px`; the same 22 on her v2 picture).
    static let homeProtectedLine = Font.custom(Face.medium, size: 22, relativeTo: .title3)
    /// Step 2, Task 10 — H7's line under the figure, "reached Chase Savings" / "moved to Chase
    /// Savings" (`Home Workbench.dc.html`, H7: `font-size:22px;color:rgba(245,241,234,0.7)`, the root
    /// Roman). Its line box is `LineBox.homeSettledLine`.
    static let homeSettledLine = Font.custom(Face.roman, size: 22, relativeTo: .title3)
    /// Step 2, Task 12 — H11's record figure, "42h 18m" (`Home Workbench.dc.html`, H11:
    /// `font-weight:700;font-size:52px;letter-spacing:-0.03em;line-height:1`; her v2 `H11 Idle.jpg`
    /// draws it at the same scale). H11's one display number; the other record cards keep Bold 30.
    /// Natural 1.0 line, so no `LineBox`.
    static let homeRecordDisplayFigure = Font.custom(Face.bold, size: 52, relativeTo: .largeTitle)
    /// Step 3, Task 9 fix (E1 to E3 laid out as the board draws them): the exit gates' figures,
    /// "33m" (E1) and "$40" (E3) at `font-weight:700;font-size:80px;letter-spacing:-0.04em;
    /// line-height:0.95`, and E2's time left at 96 (`Session Loop Workbench.dc.html`, E1 to E3).
    /// Drawn at the natural 1.0 line (no `LineBox`: a compressed box is a fixed frame), 4pt per
    /// line taller than the markup.
    static let exitGateFigure = Font.custom(Face.bold, size: 80, relativeTo: .largeTitle)
    static let exitGateFigureLarge = Font.custom(Face.bold, size: 96, relativeTo: .largeTitle)
    /// E1's two tile values, "2h 12m" / "28h 36m" (`font-weight:700;font-size:24px;
    /// letter-spacing:-0.02em;line-height:1`).
    static let exitGateTileValue = Font.custom(Face.bold, size: 24, relativeTo: .title2)
    /// Step 2, Task 12 — H11's sub line, "And what it's worth." (`Home Workbench.dc.html`, H11:
    /// `font-size:22px;line-height:1.3;color:rgba(245,241,234,0.75)`), Roman 22. Its line box is
    /// `LineBox.homeSettledLine`'s Roman 22 at 1.20 (the board's 1.3 is a single line here).
    static var homeIdleSub: Font { homeSettledLine }
    /// Step 3, Task 4 — S6's headline, "2h reclaimed." (`Session Loop Workbench.dc.html`, S6:
    /// `font-weight:700;font-size:52px;letter-spacing:-0.03em`): the same face, size and tracking as
    /// `homeRecordDisplayFigure`, named for its role.
    static var sessionReclaimedHeadline: Font { homeRecordDisplayFigure }
    /// Step 3, Task 5 — S3's headline, "2h 30m. Reclaim them." (`Session Loop Workbench.dc.html`,
    /// S3: `font-weight:700;font-size:48px;line-height:0.98;letter-spacing:-0.03em`): `displaySmall`'s
    /// face and size, named for its role, at its own tracking.
    static var sessionReviewHeadline: Font { displaySmall }
    /// Step 3, Task 3 (controller ruling, 2026-09-30) — S5's time left, "1h 27m" over "left to
    /// reclaim", at the S5 frame's size (`Session Loop Workbench.dc.html`, S5:
    /// `font-weight:700;font-size:112px;letter-spacing:-0.045em;line-height:0.92`). The board drew
    /// the retired clock "1:27" at this size; the duration keeps the size and scales down to fit
    /// the column (`ShieldScreen.Metrics.figureMinimumScale`) rather than wrap. Natural line, so
    /// no `LineBox`.
    static let shieldTimeLeftFigure = Font.custom(Face.bold, size: 112, relativeTo: .largeTitle)
    /// Step 3, Task 7 — S1's stake, "$40" (`Session Loop Workbench.dc.html`, S1:
    /// `font-weight:700;font-size:80px;letter-spacing:-0.04em;line-height:0.95`), and a Fitness
    /// member's goal in its place (Q3). Natural line, so no `LineBox`.
    static let setupStakeFigure = Font.custom(Face.bold, size: 80, relativeTo: .largeTitle)
    /// Step 2, Task 12 — H11's insight line, "Tuesdays are your most focused day."
    /// (`Home Workbench.dc.html`, H11: `font-weight:500;font-size:22px;line-height:1.3;
    /// letter-spacing:-0.01em`). Medium 22, `homeProtectedLine`'s face and size.
    static var homeInsightLine: Font { homeProtectedLine }

    /// Phase 8 — the Tabs surfaces' tracked-caps eyebrow: **Neue Haas Medium**
    /// 11pt, not Futura. See `LineBox.tabEyebrow`'s doc comment for the eleven
    /// call sites, the two that ARE Futura, and the reference crop that
    /// confirms the two faces really are both on that screen. Its 12pt sibling
    /// is `tabLabel` above, already Medium at the same 0.16em the tab bar and
    /// these surfaces' value labels share. 02-TOKENS §3 has no Neue Haas 11pt
    /// row — reported table gap, not an amendment.
    static let tabEyebrow = Font.custom(Face.medium, size: 11, relativeTo: .caption)

    /// Phase 8 — the Tabs surfaces' degraded-state takeover headline, Bold 32
    /// (`Tithe Tabs.dc.html:340`, `:437`). The unreadable takeovers are 30 and
    /// reuse `homeTitleHeadline`. See `LineBox.takeoverHeadline`.
    static let takeoverHeadline = Font.custom(Face.bold, size: 32, relativeTo: .title)

    // MARK: Redesign tracking values (pt) — 02-TOKENS §3: "SwiftUI takes
    // tracking in points, not em: tracking(size × em)." Computed size × em for
    // every redesign token above; apply with `.tracking()` at the call site.
    enum RedesignTracking {
        static let amountFigure: CGFloat = -3.96      // 88 × -0.045
        static let clockFigure: CGFloat = -3.42       // 76 × -0.045
        static let heroFigure: CGFloat = -3.06        // 68 × -0.045
        static let displayHeadline: CGFloat = -1.672  // 44 × -0.038
        static let statementHeadline: CGFloat = -1.444 // 38 × -0.038 (doc's own worked example)
        static let headlineBold: CGFloat = -1.02      // 34 × -0.030
        static let priceFigure: CGFloat = -0.676      // 26 × -0.026
        static let cellFigure: CGFloat = -0.624       // 24 × -0.026
        static let blockTitle: CGFloat = -0.44        // 22 × -0.020
        static let stepBody: CGFloat = -0.40          // 20 × -0.020
        static let subLarge: CGFloat = -0.285         // 19 × -0.015
        /// §3's "Terms value | Medium | 18 | 1.32 | −0.015em | `labelMedium`"
        /// row. Added Phase 7 — `fulfill`'s `moveRows` value is the first call
        /// site in the redesign to need it (`Tithe Prototype.dc.html:331`,
        /// `font-weight:500;font-size:18px;line-height:1.32;
        /// letter-spacing:-0.015em`). Transcribed from §3, not minted.
        static let labelMedium: CGFloat = -0.27       // 18 × -0.015
        /// Fix plan A Task 2, fix round 1 (ruling R-AB). `Tithe Commit Flow.dc.html:116`'s
        /// upcoming-cell title is `font-size:17px;letter-spacing:-0.015em`. 02-TOKENS §3's
        /// ladder has a 17pt Roman row (`bodyMedium`) with its tracking unnamed and 19/18pt
        /// Medium rows at −0.015em, but no 17pt −0.015em rung — round 0 computed the number at
        /// its one call site rather than mint one. It is a rung, not a call-site constant, and
        /// it belongs here with the rest of the ladder. Transcribed (17 × −0.015), not invented.
        ///
        /// REPORTED, unresolved: the markup says `font-weight:500` (Medium) and
        /// `TitheTypography.bodyMedium` is Roman 17. The FACE divergence stands; only the
        /// tracking moved.
        static let bodyMedium: CGFloat = -0.255      // 17 × -0.015
        static let ctaLabel: CGFloat = 0.34           // 17 × 0.02
        static let microLabel: CGFloat = 2.42         // 11 × 0.22 (doc's own worked example)
        static let microValue: CGFloat = 1.92         // 12 × 0.16
        /// Phase 8 — `Tithe Tabs.dc.html:402`'s `letter-spacing:0.22em` on a
        /// Neue Haas Medium 11pt eyebrow (and the ten sibling sites listed on
        /// `LineBox.tabEyebrow`). Numerically `microLabel`, declared separately
        /// because it belongs to a different face's rung — the same separation
        /// `tabValue`/`microValue` below carry.
        static let tabEyebrow: CGFloat = 2.42         // 11 × 0.22
        /// Phase 8 — `Tithe Tabs.dc.html:413`'s `letter-spacing:0.16em` on a
        /// Neue Haas Medium 12pt tracked-caps value (SHIELDED, RULES, HISTORY,
        /// a history row's state, a feed item's member name, SHARE).
        static let tabValue: CGFloat = 1.92           // 12 × 0.16
        // Home Act I/II (Task 6) — see the doc comments on the fonts above.
        static let homeCommitHero: CGFloat = -1.596   // 42 × -0.038
        static let recordFigure: CGFloat = -2.43      // 54 × -0.045
        /// "Thursday, Aug 28" carries no `letter-spacing` in the source —
        /// named (not omitted) so a call site never guesses a nonzero value.
        static let homeDateLabel: CGFloat = 0
        /// Phase 5 — see `homeTitleHeadline`'s own doc comment.
        static let homeTitleHeadline: CGFloat = -0.9   // 30 × -0.030
        static let takeoverHeadline: CGFloat = -0.96  // 32 × -0.030
        /// Phase 5 — see `homeIdleHeadline`'s own doc comment.
        static let homeIdleHeadline: CGFloat = -1.52   // 40 × -0.038
        /// Step 2, Task 7 — see `homeStatementHeadline`'s own doc comment.
        static let homeStatementHeadline: CGFloat = -1.38   // 46 × -0.03
        /// The opening (plan 2026-10-09): her board's −0.035em headlines and −0.01em sub line.
        static let openingHeadlineFirst: CGFloat = -1.82   // 52 × -0.035
        static let openingHeadline: CGFloat = -1.61        // 46 × -0.035
        static let openingSub: CGFloat = -0.19             // 19 × -0.01
        /// 09 How it works (addendum 69).
        static let howItWorksHeadline: CGFloat = -1.54     // 44 × -0.035
        static let howItWorksStepLabel: CGFloat = -0.30    // 20 × -0.015
        static let howItWorksNumeral: CGFloat = 1.92       // 12 × 0.16
        /// Step 2, Task 8 — see `homeHeroFigure`'s own doc comment.
        static let homeHeroFigure: CGFloat = -2.56   // 64 × -0.04
        /// Step 2, Task 9 — see `homeActiveFigure`'s own doc comment.
        static let homeActiveFigure: CGFloat = -3.78   // 84 × -0.045
        /// Step 2, Task 9 — H3's two cell figures ("14 apps", "$40"): `Home Workbench.dc.html`, H3:
        /// `font-weight:700;font-size:30px;letter-spacing:-0.02em` (the record card's 30 is -0.03em).
        static let homeCellFigure: CGFloat = -0.6   // 30 × -0.02
        /// Step 2, Task 9 — H4's headline, "You start reclaiming in 12 minutes." (`Home
        /// Workbench.dc.html`, H4: `font-size:44px;letter-spacing:-0.03em`). `displayHeadline` is the
        /// same Bold 44 at the older -0.038em.
        static let homeSoonHeadline: CGFloat = -1.32   // 44 × -0.03
        /// Step 2, Task 10 — H6's and H7's figure, "$40" (`Home Workbench.dc.html`, H6 and H7:
        /// `font-weight:700;font-size:64px;letter-spacing:-0.03em;line-height:1`). The same Bold 64
        /// as `homeHeroFigure`, which H2 draws at the -0.04em measured on her v2.
        static let homeStatusFigure: CGFloat = -1.92   // 64 × -0.03
        /// Step 2, Task 10 — H6's P-104 headline (`font-weight:500;font-size:28px;
        /// letter-spacing:-0.02em;line-height:1.15`), drawn in `headlineMedium` (Medium 28).
        static let homeStatusHeadline: CGFloat = -0.56   // 28 × -0.02
        /// Step 2, Task 12 — see `homeRecordDisplayFigure`'s own doc comment.
        static let homeRecordDisplayFigure: CGFloat = -1.56   // 52 × -0.03
        /// Step 3, Task 4 — see `sessionReclaimedHeadline`'s own doc comment.
        static var sessionReclaimedHeadline: CGFloat { homeRecordDisplayFigure }
        /// Step 3, Task 5 — see `sessionReviewHeadline`'s own doc comment.
        static let sessionReviewHeadline: CGFloat = -1.44   // 48 × -0.03
        /// Step 3, Task 7 — see `setupStakeFigure`'s own doc comment.
        static let setupStakeFigure: CGFloat = -3.2   // 80 × -0.04
        /// Step 3, Task 3 — see `shieldTimeLeftFigure`'s own doc comment.
        static let shieldTimeLeftFigure: CGFloat = -5.04   // 112 × -0.045
        /// Step 2, Task 12 — H11's insight line (`letter-spacing:-0.01em`).
        static let homeInsightLine: CGFloat = -0.22   // 22 × -0.01
        /// Step 3, Task 9 fix — see `exitGateFigure`'s own doc comment.
        static let exitGateFigure: CGFloat = -3.2        // 80 × -0.04
        static let exitGateFigureLarge: CGFloat = -3.84  // 96 × -0.04
        static let exitGateTileValue: CGFloat = -0.48    // 24 × -0.02
    }

    // MARK: - Line boxes — 02-TOKENS §3 "Line" column (Sept 2026)
    //
    // WHY THIS EXISTS. The prototypes set `line-height` per role; CoreText lays
    // every line at the FACE's own ascent + descent regardless — 1.000 em for
    // all three Neue Haas Grotesk Display Pro faces, 1.282 em for
    // FuturaCyrillicBook (see `naturalEm(forFace:)` for the measurement). So a
    // build that carries only the SIZE is short by `(lineHeight − em) × size`
    // per line on every role whose box exceeds its face's natural line, and TALL
    // wherever the box is under it — the 0.92 hero figures on Neue Haas, and
    // both 1.20 Futura micro rungs. That sign flip is what makes
    // bottom-anchored blocks sit low.
    //
    // ⚠️ The em was written as a universal ≈1.0 until 2026-09-03; that held for
    // Neue Haas and was false for Futura, over-padding every micro label in the
    // app by 3.1pt at the 11pt rung. Corrected in Phase 8 Task 0a — full
    // derivation on `naturalEm(forFace:)` below.
    // Named in `fix6-geometry-report.md` §Mechanism 4, re-measured in Phase 5,
    // corroborated three more times with sign-correct predictions in
    // `phase6-report.md` §6.3. This is the design-system decision those three
    // rounds deferred: ONE house treatment, applied at every call site, rather
    // than per-screen `.lineSpacing()` nudges.
    //
    // This is NOT a design change. Every value below is `size × lineHeight`
    // where both come from `02-TOKENS.md` §3's own table (or, for the five
    // roles §3 does not enumerate, from the prototype line cited on the case).
    // No size is minted, no tracking / weight / colour is touched.
    enum LineBox: String, CaseIterable {
        // --- 02-TOKENS §3 table rows, in the table's own order ---
        /// Amount hero (`$25`, `1,500`) — Bold 88 / 0.92.
        case amountFigure
        /// Clock hero (remaining time) — Bold 76 / 0.92.
        case clockFigure
        /// Figure / carried hero — Bold 68 / 0.92.
        case heroFigure
        /// Deal money value — Bold 54 / 1.22. §3 gives no token ("inline on
        /// `dealCells`"); the box is named here so the call site has one.
        case dealMoneyValue
        /// Display headline — Bold 44 / 1.02.
        case displayHeadline
        /// Statement headline — Bold 38 / 1.02.
        case statementHeadline
        /// Title headline — Bold 34 / 1.10.
        case headlineBold
        /// Card price / deck value — Bold 26 / 1.16.
        case priceFigure
        /// Clock cell value — Medium 24 / 1.16.
        case cellFigure
        /// Block / path title — Bold 22 / 1.24.
        case blockTitle
        /// Step text, deal sentence — Medium 20–21 / 1.24. The token fixes 20,
        /// so this box does too (see `stepBody`'s own doc comment).
        case stepBody
        /// Sub / supporting sentence — Roman 19 / 1.45.
        case subLarge
        /// The same role on statement screens, where §3's Line column reads
        /// "1.45 (1.5 statement)" — Roman 19 / 1.50.
        case subLargeStatement
        /// Choice name, settle title — Medium 19 / 1.32.
        case labelLarge
        /// Terms value — Medium 18 / 1.32.
        case labelMedium
        /// Record cell label — Roman 17 / 1.32.
        case bodyMedium
        /// Secondary CTA, choice line — Roman 16 / 1.45.
        case bodySmall
        /// Footnote, caption, note, pill label — Roman 14 / 1.40.
        case subtitleSmall
        /// Micro label — eyebrow, figure label, terms key — Futura 11 / 1.20.
        case microLabel
        /// Micro label — record cell value — Futura 12 / 1.20.
        case microValue
        /// CTA label — Medium 17 / 1.20 (Bold until step 2, Task 12; the handoff's pill label).
        case ctaLabel

        // --- Roles later phases read off the markup; NOT in §3's table. Each
        // carries the prototype declaration it was read from, same standard the
        // font tokens above already hold themselves to. ---

        /// Home's Commit-Flow hero headline — Bold 42 / 1.02
        /// (`Tithe Commit Flow.dc.html`: `font-size:42px;line-height:1.02`).
        case homeCommitHero
        /// The record-sheet reclaimed figure and Clarity's total — Bold 54 /
        /// **0.92** (`Tithe Commit Flow.dc.html`:
        /// `font-size:54px;line-height:0.92`). NOTE this is a different role
        /// from §3's "Deal money value", which is also 54pt but 1.22 — two 54pt
        /// roles with two different line boxes, which is exactly why they are
        /// two cases here.
        case recordFigure
        /// Home's Act I date line — Medium 14 / 1.40
        /// (`Tithe Commit Flow.dc.html`: `font-size:14px;line-height:1.4`).
        case homeDateLabel
        /// The 30px Bold headline shared by `homeActive`/`homeSoon`/
        /// `homeUnreadable` — Bold 30 / 1.10 (`Tithe Tabs.dc.html`:
        /// `font-size:30px;line-height:1.1`).
        case homeTitleHeadline
        /// The 40px Bold headline `hsIdle`/`hsEmpty` share — Bold 40 / 1.02
        /// (`Tithe Tabs.dc.html`: `font-size:40px;line-height:1.02`).
        case homeIdleHeadline
        /// Step 2, Task 7 — H1's body line, Roman 20 / 1.35 (`Home Workbench.dc.html:56`).
        case homeStatementBody

        // --- Step 2, Task 9: the handoff board's `line-height:normal` rows. The board
        // (`Home Workbench.dc.html`) leaves these at the browser's `normal`, which for Neue Haas is
        // the face's hhea ascender + descender + line gap, 818 + 182 + 200 per 1000 = 1.20 em
        // (read off `Tithe/Fonts/NeueHaasDisplay*.ttf`). CoreText lays a line at 1.00 em without
        // the gap, so each of these is 0.2 em short per line without a box. Measured on the board
        // pictures: H3's two-line cell label is 36pt (2 x 15 x 1.2), the H4 and H5 record card
        // 131.4pt tall with the 17 and 15 rows at 1.2. ---

        /// H3's P-100 line — Medium 22 / 1.20 (`font-weight:500;font-size:22px`).
        case homeProtectedLine
        /// H3's "left to reclaim" under the figure — Roman 18 / 1.20 (`font-size:18px`).
        case homeFigureCaption
        /// The record card's "reclaimed this month" — Roman 17 / 1.20 (`font-size:17px`).
        case homeRecordLabel
        /// Home's quiet text links, "View terms" and "End early" — Medium 16 / 1.20
        /// (`font-weight:500;font-size:16px`).
        case homeLink
        /// H3's cell labels and the record card's P-108 line — Roman 15 / 1.20 (`font-size:15px`).
        case homeCellLabel

        // --- Step 2, Task 10: H6 and H7 (`Home Workbench.dc.html`, the two screens' markup). ---

        /// H6's P-104 headline — Medium 28 / 1.15 (`font-weight:500;font-size:28px;line-height:1.15`).
        case homeStatusHeadline
        /// H6's P-105 body — Roman 17 / 1.40 (`font-size:17px;line-height:1.4`).
        case homeStatusBody
        /// H6's two cell labels, "Attested" and "Verified" — Roman 14 / 1.20 (`font-size:14px`).
        case homeStatusCellLabel
        /// H6's two cell values — Medium 18 / 1.20 (`font-weight:500;font-size:18px`).
        case homeStatusCellValue
        /// H7's line, P-106 / P-115 — Roman 22 / 1.20 (`font-size:22px`).
        case homeSettledLine

        // --- Step 3, Task 18: U3 (`Universal States Workbench.dc.html`, U3 Active offline). ---

        /// S5's offline notice, P-152 — Roman 15 / 1.40 (`font-size:15px;line-height:1.4`).
        case shieldNotice

        // --- 2026-09-03 (Phase 7 Task 0d). The THREE roles
        // `lineheight-round-report.md` §Concerns 8 reported as 02-TOKENS §3
        // TABLE GAPS and therefore left without a box. They are still table
        // gaps — nothing here amends §3 — but each one's line-height is a
        // literal in the markup, read and cited below on the same standard the
        // five "read off the markup" rungs above already hold themselves to.
        // Reported for §3 rather than resolved into it. ---

        /// The Home alert card's action line, and every 15pt Medium row on the
        /// Tabs surfaces — Medium 15 / **1.40**? No: **1.45**
        /// (`Tithe Tabs.dc.html:236`, `font-weight:500;font-size:15px;
        /// line-height:1.45`, the "Keep it open, or settle it another way" row
        /// on `obDayTen`'s butter card; the same 15/1.45 pair repeats at
        /// `:66`, `:107`, `:108`, `:123`, `:178`, `:307`, `:328`, `:567`,
        /// `:580`, `:586`, `:605`, `:612`, `:846`, `:891` — fourteen further
        /// sites, all identical, so the rung is the file's own, not one
        /// element's accident). 02-TOKENS §3 has NO 15pt row at all.
        case bodyMedium15
        /// The standard tab bar's item label — Medium 12 / 1.20
        /// (`Tithe Tabs.dc.html:786`, `font-size:12px;line-height:1.2;
        /// font-weight:500;letter-spacing:0.16em`, and identically at `:790`,
        /// `:794`, `:798`, `:802` for the other four tabs). Numerically the
        /// same pair as `microValue` above and DELIBERATELY a separate case:
        /// `microValue` is a **Futura** record-cell value by its own doc
        /// comment, this is a **Neue Haas Medium** tab label, and merging them
        /// would make a change to one silently repaint the other. 02-TOKENS §3
        /// has no tab-label row.
        case tabLabel
        /// `theDeal`'s sentence rung on a deal cell — Medium 21 / **1.22**
        /// (`Tithe Prototype.dc.html:321`: the cell's value div is
        /// `line-height:1.22` for BOTH rungs its `vSize` can take, and `:1064`
        /// sets the sentence rung's `vSize: '21px'`; `:1063`'s money rung is
        /// the 54px one `dealMoneyValue` above already carries at the same
        /// 1.22). Previously borrowed `stepBody`'s 20 x 1.24 = 24.8pt box, a
        /// reported 1.24pt shortfall against 21 x 1.22 = 25.62
        /// (`lineheight-round-report.md` §PART A, "One knowingly-approximate
        /// application"). 02-TOKENS §3's "Step text, deal sentence" row fixes
        /// the size at 20, so the 21 is a table gap, not a size minted here.
        case dealSentence

        // --- 2026-09-03 (Phase 8). A FOURTH 02-TOKENS §3 table gap, and the
        // one with the largest visual consequence, because it is a FACE
        // difference rather than a metric one.
        //
        // §3 and 03-PRIMITIVES §4 both say the tracked-caps micro label is
        // FuturaCyrillicBook and that it is the only uppercase text in the
        // app. On the Tabs surfaces that is true of only SOME of them. Two
        // elements name the face explicitly — `Tithe Tabs.dc.html:497` (the
        // Clarity lens chips) and `:510` (the week-bar day letters) both carry
        // `font-family:'Futura Cyrillic',Helvetica,Arial,sans-serif`. Every
        // OTHER tracked-caps element on those surfaces carries NO
        // `font-family` at all and therefore inherits the frame root's
        // `font-family:'Neue Haas Grotesk Display Pro'` (`:31`): `:402`
        // (Schedule's agenda day label), `:413` (SHIELDED), `:424` (RULES),
        // `:490` (Clarity's AUGUST / ALL TIME scopes), `:526` (WHERE IT WENT),
        // `:621` (HISTORY), `:632` (a history row's state), `:640` (RECLAIMED
        // DAYS), `:673` (THIS WEEK), `:695` (a feed item's member name),
        // `:701` (SHARE).
        //
        // VERIFIED IN THE PICTURE, not only in the markup: a 4x crop of
        // `reference/clarNormal.png` across y 130-240pt shows "AUGUST"/"ALL
        // TIME" and "TIME"/"SESSIONS" one above the other in two visibly
        // different faces — the first pair with Neue Haas's spurred G and
        // flat-sided U, the second with Futura's geometric circles and pointed
        // M. Building all of them from `TitheMicroLabel` would have put Futura
        // on eleven elements the source draws in Neue Haas.
        //
        /// The Tabs surfaces' tracked-caps eyebrow — Medium 11 / **1.20** /
        /// 0.22em, Neue Haas, NOT Futura. Numerically identical to `microLabel`
        /// and a separate case for exactly the reason `tabLabel` is separate
        /// from `microValue`: same numbers, different face, and merging them
        /// would let a change to one repaint the other in the wrong typeface.
        /// 02-TOKENS §3 has no Neue Haas 11pt row — reported table gap.
        case tabEyebrow

        /// The Tabs surfaces' degraded-state takeover headline — Bold 32 /
        /// 1.10 / −0.03em (`Tithe Tabs.dc.html:340`, the "Calendar access is
        /// off." block, and identically at `:437` for Clarity's empty state).
        /// `screens/08-other-tabs.md` names the same 32.
        ///
        /// The UNREADABLE takeovers are a different size — `:349` and `:446`
        /// both draw 30 — and take `homeTitleHeadline` (Bold 30 / 1.10), which
        /// this file already carries. `08-other-tabs.md` describes all three
        /// degraded states as one shared 32pt block; the markup does not.
        /// Reported divergence, markup followed.
        /// 02-TOKENS §3 has no 32pt row — reported table gap.
        case takeoverHeadline

        /// The Schedule week strip's day letter — Roman 14 / **1.20** /
        /// 0.14em (`Tithe Tabs.dc.html:376`). 02-TOKENS §3's only 14pt row is
        /// `subtitleSmall` at 1.40, so this is the same size at a different
        /// line height, on the same face — a reported table gap, and a
        /// separate case because sharing `subtitleSmall`'s box would make the
        /// day strip 2.8pt taller per row than the source draws it.
        case dayLetter

        /// Clarity's two stat tiles, and Community's presence figure — Bold
        /// 28 / **1.16** / −0.026em (`Tithe Tabs.dc.html:545` and `:684`, the
        /// same rung in both places). 02-TOKENS §3's "Card price / deck value"
        /// row is Bold 26 at the same 1.16, so this is a size §3 does not
        /// carry — reported table gap, cited rather than rounded to 26.
        case statTile

        // --- 2026-09-03 (Phase 9a). One more §3 TABLE GAP, read off
        // `Tithe Habits.dc.html`. Every other rung the Habits component needs
        // already exists: 34/1.10 is `headlineBold`, 30/1.10 is
        // `homeTitleHeadline`, 32/1.10 is `takeoverHeadline`, 40/1.02 is
        // `homeIdleHeadline`, 22/1.24 is `blockTitle`, 17/1.32 is
        // `bodyMedium`, 16/1.45 is `bodySmall`, 15/1.45 is `bodyMedium15`,
        // 14/1.40 is `subtitleSmall`, 11/1.20 Futura is `microLabel`. ---

        /// The habit-row tenure column and the library's Add/Added pill —
        /// **13 / 1.40** (`Tithe Habits.dc.html:149`,
        /// `font-size:13px;line-height:1.4`, and `:326`,
        /// `font-weight:500;font-size:13px;line-height:1.4`). 02-TOKENS §3's
        /// smallest body rung is `subtitleSmall` at 14/1.40, so sharing it
        /// would make every one of these boxes 1.4pt too tall. Reported table
        /// gap, cited rather than rounded to 14.
        case caption13

        /// The role's point size — the same number its `Font` token carries.
        var size: CGFloat {
            switch self {
            case .amountFigure: return 88
            case .clockFigure: return 76
            case .heroFigure: return 68
            case .dealMoneyValue, .recordFigure: return 54
            case .displayHeadline: return 44
            case .homeCommitHero: return 42
            case .homeIdleHeadline: return 40
            case .statementHeadline: return 38
            case .headlineBold: return 34
            case .takeoverHeadline: return 32
            case .homeTitleHeadline: return 30
            case .priceFigure: return 26
            case .statTile, .homeStatusHeadline: return 28
            case .cellFigure: return 24
            case .blockTitle, .homeProtectedLine, .homeSettledLine: return 22
            case .dealSentence: return 21
            case .stepBody, .homeStatementBody: return 20
            case .subLarge, .subLargeStatement, .labelLarge: return 19
            case .labelMedium, .homeFigureCaption, .homeStatusCellValue: return 18
            case .bodyMedium, .ctaLabel, .homeRecordLabel, .homeStatusBody: return 17
            case .bodySmall, .homeLink: return 16
            case .bodyMedium15, .homeCellLabel, .shieldNotice: return 15
            case .subtitleSmall, .homeDateLabel, .dayLetter, .homeStatusCellLabel: return 14
            case .caption13: return 13
            case .microValue, .tabLabel: return 12
            case .microLabel, .tabEyebrow: return 11
            }
        }

        /// The prototype's `line-height` multiplier for the role.
        var lineHeight: CGFloat {
            switch self {
            case .amountFigure, .clockFigure, .heroFigure, .recordFigure: return 0.92
            case .homeStatementBody: return 1.35
            case .displayHeadline, .statementHeadline, .homeCommitHero, .homeIdleHeadline: return 1.02
            case .headlineBold, .homeTitleHeadline, .takeoverHeadline: return 1.10
            case .priceFigure, .cellFigure, .statTile: return 1.16
            case .dealMoneyValue, .dealSentence: return 1.22
            case .blockTitle, .stepBody: return 1.24
            case .microLabel, .microValue, .ctaLabel, .tabLabel, .tabEyebrow, .dayLetter: return 1.20
            case .homeProtectedLine, .homeFigureCaption, .homeRecordLabel, .homeLink, .homeCellLabel: return 1.20
            case .homeStatusCellLabel, .homeStatusCellValue, .homeSettledLine: return 1.20
            case .homeStatusHeadline: return 1.15
            case .labelLarge, .labelMedium, .bodyMedium: return 1.32
            case .subtitleSmall, .homeDateLabel, .caption13, .homeStatusBody, .shieldNotice: return 1.40
            case .subLarge, .bodySmall, .bodyMedium15: return 1.45
            case .subLargeStatement: return 1.50
            }
        }

        /// The pt height ONE line of this role occupies in the prototype.
        var height: CGFloat { size * lineHeight }

        /// The shipped face that lays this role out — the same PostScript name
        /// its `Font` token above passes to `Font.custom`.
        ///
        /// The line box depends on it. CoreText lays one line at the FACE's own
        /// ascent + descent, not at a universal 1.0 em, so the natural box is
        /// `size × naturalEm(face)` and only the three Neue Haas faces happen to
        /// make that `size × 1.0`. See `naturalEm(forFace:)`.
        var face: String {
            switch self {
            // FuturaCyrillicBook — the two micro rungs, and nothing else in the
            // app is Futura (03-PRIMITIVES §4: "This is the only uppercase text
            // in the app"). `tabLabel` is 12/1.20 like `microValue` but is Neue
            // Haas Medium, which is exactly why the two are separate cases.
            case .microLabel, .microValue:
                return Face.accent
            case .amountFigure, .clockFigure, .heroFigure, .dealMoneyValue,
                 .recordFigure, .displayHeadline, .homeCommitHero,
                 .homeIdleHeadline, .statementHeadline, .headlineBold,
                 .homeTitleHeadline, .priceFigure, .blockTitle,
                 .takeoverHeadline, .statTile:
                return Face.bold
            case .cellFigure, .stepBody, .dealSentence, .labelLarge,
                 .labelMedium, .bodyMedium15, .homeDateLabel, .tabLabel,
                 .tabEyebrow, .homeProtectedLine, .homeLink, .homeStatusHeadline, .homeStatusCellValue,
                 .ctaLabel:
                return Face.medium
            case .subLarge, .subLargeStatement, .bodyMedium, .bodySmall,
                 .subtitleSmall, .dayLetter, .caption13, .homeStatementBody,
                 .homeFigureCaption, .homeRecordLabel, .homeCellLabel, .homeStatusBody,
                 .homeStatusCellLabel, .homeSettledLine, .shieldNotice:
                return Face.roman
            }
        }

        /// The em height CoreText gives ONE line of `face` — its `ascent +
        /// descent`, which is what SwiftUI lays a single line at (it ignores the
        /// face's own `leading`, which is why a hosted two-line 38pt Neue Haas
        /// block measures ≈76pt and not 2 × 38 × 1.2).
        ///
        /// MEASURED, not assumed — `CTFontGetAscent` + `CTFontGetDescent` at
        /// 1000 upm directly against `Tithe/Fonts/*.ttf`:
        ///
        /// | Face | ascent | descent | ascent + descent |
        /// |---|---|---|---|
        /// | `NeueHaasDisplay-Bold`   | 0.818 | 0.182 | **1.000 em** |
        /// | `NeueHaasDisplay-Mediu`  | 0.818 | 0.182 | **1.000 em** |
        /// | `NeueHaasDisplay-Roman`  | 0.818 | 0.182 | **1.000 em** |
        /// | `FuturaCyrillicBook`     | 0.982 | 0.300 | **1.282 em** |
        ///
        /// ⚠️ 2026-09-03 CORRECTION (Phase 8 Task 0a). The treatment shipped in
        /// the line-height round assumed 1.0 em for EVERY face — see the
        /// "≈1.0em" premise in the `LineBox` header above, which the round
        /// verified on Neue Haas only. Futura is 1.282 em, so every micro label
        /// in the app was over-padded by `(H − 1)/2 × 2 × size` on top of a box
        /// that was ALREADY taller than the prototype's: at the 11pt rung,
        /// `11 × 1.282 + (13.2 − 11) = 16.30pt` against a prototype `13.20pt`,
        /// **3.10pt too tall per label**, and `.frame(minHeight: 13.2)` could
        /// never catch it because a floor does not shrink anything.
        /// `phase7-report.md` §4 predicted 3.1pt and measured the sign and order
        /// on `fulfill`. The table is a constant rather than a runtime CoreText
        /// read on purpose: `CTFontCreateWithName` substitutes a fallback face
        /// SILENTLY when a name is missing, which would re-introduce the same
        /// wrong number without a symptom.
        /// `RedesignTokenPinTests.testFaceNaturalEmTableMatchesTheShippedFontFiles`
        /// re-measures every row through CoreText at runtime, so a font-file
        /// swap fails loudly instead of quietly repadding the whole app.
        static func naturalEm(forFace face: String) -> CGFloat {
            switch face {
            case Face.accent: return 1.282
            case Face.bold, Face.medium, Face.roman: return 1.000
            default: return 1.000
            }
        }

        /// The pt height CoreText gives ONE line of this role unstyled.
        var naturalHeight: CGFloat { size * Self.naturalEm(forFace: face) }

        /// Leading to add so CoreText's own box grows to `height`. Zero wherever
        /// the prototype's box is SHORTER than the face's natural line —
        /// SwiftUI cannot shrink a line box, so those are handled by a fixed
        /// frame instead (see `TitheLineBoxModifier`).
        ///
        /// `size × (lineHeight − naturalEm)`, which is the general form of the
        /// `height − size` the round shipped: identical on the three 1.000 em
        /// Neue Haas faces, and the correction on Futura.
        var extraLeading: CGFloat { max(0, height - naturalHeight) }

        /// True where the prototype's box is SHORTER than the face's own line —
        /// the 0.92 hero figures on Neue Haas, and BOTH Futura micro rungs,
        /// whose 1.20 box sits under Futura's 1.282 em natural line.
        var isCompressed: Bool { height < naturalHeight }
    }

    // MARK: - Token registry
    //
    // ⚠️ APPEND WHEN YOU ADD A TOKEN. The suite walks these arrays to prove no
    // token in the ramp has silently fallen back to the system face — the
    // failure mode `Font.custom` hides, and the one the audit called the "gave
    // up on typography" tripwire. A token that is registered but not
    // characterised fails `testCharacterizationTableCoversExactlyTheRegistry`;
    // a registered token built on `Font.system` fails the face assertion.
    //
    // HONEST RESIDUAL: a token added and NOT registered here evades the guard.
    // Swift statics do not enumerate via Mirror, so there is no way to close
    // that hole from the test side. The mitigation is ADJACENCY — the registry
    // lives in this file, immediately after the declarations it lists, so
    // "append a line" is the local convention rather than remote bookkeeping.
    // This is a convention backed by a test, not a proof.

    /// Every fixed text token in this layer. These MUST resolve to a bundled
    /// brand face; `allIconTokens` is the only sanctioned exemption.
    static let allTextTokens: [(name: String, font: Font)] = [
        ("displayLarge", displayLarge), ("displayMedium", displayMedium),
        ("displaySmall", displaySmall), ("headlineLarge", headlineLarge),
        ("headlineMedium", headlineMedium), ("headlineSmall", headlineSmall),
        ("headlineItalic", headlineItalic), ("titleLarge", titleLarge),
        ("subtitleLarge", subtitleLarge), ("subtitleMedium", subtitleMedium),
        ("subtitleSmall", subtitleSmall), ("bodyLarge", bodyLarge), ("bodyMedium", bodyMedium),
        ("bodySmall", bodySmall), ("bodyXSmall", bodyXSmall), ("labelLarge", labelLarge),
        ("labelMedium", labelMedium), ("labelSmall", labelSmall), ("labelXSmall", labelXSmall),
        ("captionLarge", captionLarge), ("captionSmall", captionSmall), ("ctaLarge", ctaLarge),
        ("ctaMedium", ctaMedium), ("scriptLarge", scriptLarge), ("scriptMedium", scriptMedium),
        ("scriptSmall", scriptSmall), ("serifAccentLarge", serifAccentLarge),
        ("serifAccentMedium", serifAccentMedium), ("suedeHero", suedeHero),
        ("suedeMomentLarge", suedeMomentLarge), ("suedeMoment", suedeMoment),
        ("suedeMomentCompact", suedeMomentCompact), ("suedeTerminal", suedeTerminal),
        ("suedeTerminalPhrase", suedeTerminalPhrase), ("suedeTitle", suedeTitle),
        ("suedeTitleEmphatic", suedeTitleEmphatic), ("suedeDealTerms", suedeDealTerms),
        ("suedeDealClose", suedeDealClose), ("suedeStatHero", suedeStatHero),
        ("suedeStakeAmount", suedeStakeAmount), ("suedeCardTitle", suedeCardTitle),
        ("suedePill", suedePill), ("suedeCTA", suedeCTA), ("suedeKicker", suedeKicker),
        ("suedeMicro", suedeMicro), ("suedeSub", suedeSub), ("suedeBody", suedeBody),
        ("suedeLink", suedeLink), ("suedeTitleHero", suedeTitleHero),
        ("suedeQuestionTitle", suedeQuestionTitle), ("suedeSheetTitle", suedeSheetTitle),
        ("suedeAuditPill", suedeAuditPill), ("tabLabel", tabLabel),
        ("flowHeadline", flowHeadline), ("flowBody", flowBody),
        ("flowFootnote", flowFootnote), ("flowDenied", flowDenied),
        ("flowSecondary", flowSecondary), ("flowStateLabel", flowStateLabel),
        ("flowMockDate", flowMockDate), ("flowMockTime", flowMockTime),
        ("flowMockTitle", flowMockTitle), ("flowMockBody", flowMockBody),
        ("flowMockMeta", flowMockMeta),
        // Redesign type scale (Sept 2026) — 02-TOKENS §3.
        ("amountFigure", amountFigure), ("clockFigure", clockFigure),
        ("heroFigure", heroFigure), ("displayHeadline", displayHeadline),
        ("statementHeadline", statementHeadline), ("headlineBold", headlineBold),
        ("blockTitle", blockTitle), ("subLarge", subLarge), ("ctaLabel", ctaLabel),
        ("microLabel", microLabel), ("microValue", microValue),
        ("priceFigure", priceFigure), ("cellFigure", cellFigure), ("stepBody", stepBody),
        // Home Act I/II (Sept 2026, Task 6) — not in 02-TOKENS §3's table.
        ("homeCommitHero", homeCommitHero), ("recordFigure", recordFigure),
        ("homeDateLabel", homeDateLabel),
        // Home Phase 5 (Sept 2026) — not in 02-TOKENS §3's table.
        ("homeTitleHeadline", homeTitleHeadline), ("homeIdleHeadline", homeIdleHeadline),
        // Step 2, Task 7 (H1) — `design_handoff_tithe_launch/boards/Home Workbench.dc.html:56`.
        ("homeStatementHeadline", homeStatementHeadline), ("homeStatementBody", homeStatementBody),
        // Step 2, Task 8 (H2 / H2b hero) — measured on `rulings-v2/H2 Home.jpg`.
        ("homeHeroFigure", homeHeroFigure),
        // Step 2, Task 9 (H3) — measured on `rulings-v2/H3 Active.jpg`; the board's H3 markup.
        ("homeActiveFigure", homeActiveFigure), ("homeProtectedLine", homeProtectedLine),
        // Step 2, Task 10 (H7's line) — the board's H7 markup.
        ("homeSettledLine", homeSettledLine),
        // Step 2, Task 12 (H11) — the board's H11 markup.
        ("homeRecordDisplayFigure", homeRecordDisplayFigure),
        // Step 3, Task 3 (S5's time left) — the board's S5 frame.
        ("shieldTimeLeftFigure", shieldTimeLeftFigure),
        // Step 3, Task 7 (S1's stake) — the board's S1 frame.
        ("setupStakeFigure", setupStakeFigure),
        // Step 3, Task 9 fix (E1 to E3) — the board's exit-gate markup.
        ("exitGateFigure", exitGateFigure), ("exitGateFigureLarge", exitGateFigureLarge),
        ("exitGateTileValue", exitGateTileValue),
    ] + Handoff.allTextTokens.map { (name: "Handoff.\($0.name)", font: $0.font) }

    /// The ONLY tokens allowed to be `Font.system`. They size SF Symbols, not
    /// text. The suite asserts this list by name, so the exemption cannot grow
    /// by accident — a fifth system token has to be added here deliberately,
    /// and doing so fails the exemption test until the name is added there too.
    static let allIconTokens: [(name: String, font: Font)] = [
        ("iconHero", iconHero), ("iconInline", iconInline), ("iconBadge", iconBadge),
        ("iconChevron", iconChevron),
    ]

    // MARK: - Handoff ramp (was `AppFont` in AppDesignSystem.swift)
    //
    // Moved here 2026-08-10 (design-coherence lane, H6). `AppFont` is now a
    // typealias onto this enum, so every existing call site is unchanged and
    // provably resolves to the same values — an alias IS the type, so no
    // forwarding layer exists to drift.
    //
    // Kept as its OWN namespace rather than flattened into the ramp above,
    // because three role names genuinely COLLIDE across the two ramps and
    // render differently today. Flattening would silently repoint ~130 call
    // sites (see the divergence table in the consolidation commit):
    //
    //   bodyLarge   Handoff Roman 16.5/.body    vs  outer Roman 18/.body
    //   bodyMedium  Handoff MEDIUM 15/.body     vs  outer ROMAN 16/.body
    //   bodySmall   Handoff Roman 13.5/.footnote vs outer Roman 16/.subheadline
    //
    // Which ramp a surface should use is a design question the founder's
    // incoming screens answer. This consolidation does not pre-empt it.
    enum Handoff {

        // Face aliases under their original names — `AppFont.blackFace` and
        // friends are referenced directly at hero/numeral call sites.
        // `blackFace` keeps its historical name as the HEAVY display face.
        static let blackFace  = Face.bold
        static let mediumFace = Face.medium
        static let bodyFace   = Face.roman
        static let accentFace = Face.accent

        // ─ DISPLAY (UPPERCASE) ─ tracking/leading in trailing comments ─
        static let numeralHero   = Font.custom(blackFace, size: 72) // ×0.82, track −1.80, tabular — hero amount only
        static let displayHero   = Font.custom(blackFace, size: 46) // ×0.96, track −0.92, UPPER — cover headlines
        static let displayTitle  = Font.custom(mediumFace, size: 30) // Medium — standard screen titles (spec tier 2)
        static let displaySection = Font.custom(mediumFace, size: 28) // Medium — section / question headers (spec tier 2)
        static let numeralLedger = Font.custom(blackFace, size: 31) // ×1.00, track −0.31, tabular — running total

        // ─ BODY / PLUMBING ─
        static let labelStrong = Font.custom(mediumFace, size: 17,   relativeTo: .headline)   // ×1.10 — row/card names
        static let bodyLarge   = Font.custom(bodyFace,   size: 16.5, relativeTo: .body)       // ×1.50 — lead body
        static let body        = Font.custom(bodyFace,   size: 15,   relativeTo: .body)       // ×1.50 — body / reflective lines
        static let bodyMedium  = Font.custom(mediumFace, size: 15,   relativeTo: .body)       // body weight Medium — QuietAction ("Go back" / "Skip")
        static let bodySmall   = Font.custom(bodyFace,   size: 13.5, relativeTo: .footnote)   // ×1.50 — supporting / legal
        static let eyebrow     = Font.custom(accentFace, size: 11,   relativeTo: .caption)    // Futura — over-line label (eyebrow)
        static let fieldLabel  = Font.custom(accentFace, size: 12.5, relativeTo: .caption)    // Futura — form / category labels
        static let ctaLabel    = Font.custom(mediumFace, size: 13,   relativeTo: .caption)    // track +2.34, UPPER — button labels

        // ─ Sign-in threshold (comp `Tithe Sign In.dc.html`, flow board 02·Threshold) ─
        // The comp sets this surface's actions in Futura Cyrillic at 19/18
        // (pill / text action) and 17 (Back, about body). Only the Book weight
        // is bundled (`FuturaCyrillicBook`), so the comp's weight-500 sign-in
        // action unifies with the pill at Book 19 — one register instead of a
        // fake bold. Sentence case, deliberately NOT the ctaLabel tracked-caps
        // register: the comp draws these labels in sentence case.
        static let thresholdAction = Font.custom(accentFace, size: 19, relativeTo: .body)     // Futura — threshold pill + sign-in action
        static let thresholdMinor  = Font.custom(accentFace, size: 17, relativeTo: .callout)  // Futura — Back actions, about body

        /// Every fixed token in this ramp. APPEND WHEN YOU ADD A TOKEN — see the
        /// registry note on `TitheTypography.allTextTokens`.
        static let allTextTokens: [(name: String, font: Font)] = [
            ("numeralHero", numeralHero), ("displayHero", displayHero), ("displayTitle", displayTitle),
            ("displaySection", displaySection), ("numeralLedger", numeralLedger),
            ("labelStrong", labelStrong), ("bodyLarge", bodyLarge), ("body", body),
            ("bodyMedium", bodyMedium), ("bodySmall", bodySmall), ("eyebrow", eyebrow),
            ("fieldLabel", fieldLabel), ("ctaLabel", ctaLabel),
            ("thresholdAction", thresholdAction), ("thresholdMinor", thresholdMinor),
        ]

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

    // MARK: - FocusHome ramp (was `FocusHomeType` in FocusHome.swift)
    //
    // Moved here 2026-08-10 (design-coherence lane, H6). `FocusHomeType` is now
    // a typealias onto this enum. Parametric rather than a fixed token set: the
    // v2.1 dashboard sizes its type from the design file's px values and binds
    // each to the Font.TextStyle whose default size is closest, so UIFontMetrics
    // scales it on the curve its neighbours use. Ties resolve upward — the larger
    // style carries the gentler curve, so half-point sizes stay in proportion.
    //
    // This is a SURFACE-SPECIFIC ramp, preserved as a named role rather than
    // folded into the fixed ramps above: those carry no parametric entry point,
    // and collapsing the dashboard onto fixed rungs would change its rendering.
    enum Focus {
        static func display(_ size: CGFloat) -> Font {
            .custom(Face.bold, size: size, relativeTo: style(for: size))
        }
        static func medium(_ size: CGFloat) -> Font {
            .custom(Face.medium, size: size, relativeTo: style(for: size))
        }
        static func body(_ size: CGFloat) -> Font {
            .custom(Face.roman, size: size, relativeTo: style(for: size))
        }
        /// Futura Cyrillic at the surface's px sizes. Added for Slice B (Home):
        /// the founder's comp sets Home's caption tier and its tracked-cap
        /// micro-labels in Futura Cyrillic, and founder ruling R6 keeps Futura
        /// for micro-labels against the DS tokens' one-family note. Parametric
        /// like its three siblings; the fixed-token registry above deliberately
        /// does not enumerate parametric entry points (`HomeCopyTests` pins
        /// that this resolves to the bundled accent face).
        static func accent(_ size: CGFloat) -> Font {
            .custom(Face.accent, size: size, relativeTo: style(for: size))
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
}

// MARK: - Core Loop Dark Tokens (2026-08-29, core-loop rebuild — spec §5)
//
// The core-loop rebuild's dark screens (shield, the exit chain — commitUnlock/
// exitPending/exitConfirm — sessionComplete) get their own fixed (non-adaptive)
// palette, locked by the plan's Global Constraints. Deliberately its own
// namespace rather than folded into `TitheColors`: these grounds are ALWAYS
// dark the way `TitheColors.immersive*` are always dark for the existing active
// session, but the exact hex values here carry a different provenance (this
// slice's design spec, not the rouge/skye brand ramp) and are a fresh source of
// truth, not a restyle of `immersive*`. Extend THIS enum for later core-loop
// tasks — never start a second dark palette (§8: never a second design system).
enum TitheDark {

    /// Page ground.
    static let ground = Color(hex: "22160C")   // handoff ground (2026-09-27, addendum 27; was 1A1211)
    /// Card / tile surface, one step up from `ground`.
    static let tile = Color(hex: "2E1F13")     // handoff surface: cells, rows, notice module, sheets (2026-09-27; was 241A18)
    /// Redesign Phase 5 (`_claude_code/screens/05-home.md`) — the flat espresso
    /// ground painted behind Home's masked full-bleed photo on the eight
    /// "standard" Home states (`Tithe Tabs.dc.html`'s own `isHome` block,
    /// `background:#241A16`), distinct from `ground` (`#1A1211`) which is the
    /// Commit-Flow variant's OWN ground (`homeIdle`/`homeSoon`/`homeReclaimed`,
    /// `Tithe Commit Flow.dc.html`'s `isHomeish` block) — the two Home
    /// renderings use different flat grounds in the ground truth itself, not
    /// an inconsistency introduced here. Named separately per this file's own
    /// header rule ("extend this enum... never a second design system").
    static let homeGround = Color(hex: "22160C") // handoff: one ground (2026-09-27; was 241A16)
    /// 2026-09-03 primitive-fix round (`TitheTabBar`'s `.standard` variant,
    /// `phase5-report.md` §7.1): the translucent tab-bar ground the eight
    /// standard-variant Home states' own reference PNGs show —
    /// `Tithe Tabs.dc.html:783`'s `tabBarBg`, which resolves to
    /// `rgba(24,17,14,0.86)` specifically `tab === 'home'`
    /// (`Tithe Tabs.dc.html:1275`) — a DIFFERENT, darker base than
    /// `TitheDark.ground` (`#1A1211`, the Commit-Flow variant's own solid
    /// tab-bar fill). Applied at `.opacity(0.86)` at the call site, matching
    /// this file's own `homeGround`/`scrimBase` pattern of a base hex plus a
    /// call-site alpha rather than baking the alpha into the token.
    static let tabBarStandard = Color(hex: "22160C") // handoff ground (2026-09-27; was 18110E)

    // Ink opacity ladder — ONE base color at four alphas (1.0 / 0.80 / 0.70 /
    // 0.62). Use the named rung instead of hand-rolling `.opacity()` at the
    // call site, so the ladder can't drift out of the four locked steps.
    /// Full-strength ink — headlines, primary numerals. Alpha 1.0.
    // MERGE ATTENTION: same hex as `TitheColors.flowCream` ("F5F1EA") — cross-ref only, not a shared token (this enum's own provenance, see file header).
    static let ink = Color(hex: "F5F1EA")
    /// Secondary text. Alpha 0.80.
    static let ink80 = ink.opacity(0.80)
    /// Tertiary / supporting text. Alpha 0.70.
    static let ink70 = ink.opacity(0.70)
    /// Quaternary — the most-receded text still meant to read. Alpha 0.62.
    static let ink62 = ink.opacity(inkFaintestAlpha)
    /// `ink62`'s alpha as a `Double`, for the call sites that need the number
    /// rather than the colour (`TitheMicroLabel.Tone.surfaceFaintest`, which
    /// applies its own ink). One declaration, so the two cannot drift.
    /// 02-TOKENS §2's ink ladder has no 0.62 rung — reported gap; this is
    /// `THEME.espresso`'s `inkFaintest` (`Tithe Tabs.dc.html:1021`).
    static let inkFaintestAlpha: Double = 0.62

    // Step 2, Task 7 (H1): the handoff README's own two rungs (design_handoff_tithe_launch
    // README → Opacity / Type): "75% sub lines under a hero" and "Caption / cell label: 14px at
    // 60%". H1 draws its eyebrow at 0.6 and P-96 at 0.75 (`Home Workbench.dc.html:56`).
    /// A body or sub line under a statement. Alpha 0.75.
    static let ink75 = ink.opacity(0.75)
    /// Caption rung; H1's eyebrow. Alpha 0.60 (above the 55% floor).
    static let ink60 = ink.opacity(0.60)
    /// Step 2, Task 10 (H7): the receded settled figure, "figure at 85% cream" (`Home
    /// Workbench.dc.html`, H7: `color:rgba(245,241,234,0.85)`, and the board's note "Recedes:
    /// figure at 85% cream"). Alpha 0.85.
    static let ink85 = ink.opacity(0.85)
    /// Her E8c bar (register addendum 56): the delivered fill, cream at 45% on the 15% track.
    /// Never red or green: a passed window is a fact, not a judgment. The 55% text floor does not
    /// govern this bar; the 45% is her explicit cream.
    static let passedFill = ink.opacity(0.45)

    /// Step 2, Task 8 (B4): the sheet's top radius, "matching G2e" (`EmailAuthSheet`'s 28).
    static let sheetTopRadius: CGFloat = 28

    /// Hairline borders and dividers — ink at 15%. Its own named rung (not
    /// one of the four ladder steps above) built the same way.
    static let hairline = ink.opacity(0)   // handoff: "No hairlines" (Playbook, 2026-09-27; was 0.15). Token kept so call sites compile; it draws nothing.

    // MARK: - Handoff surface grammar (design_handoff_tithe_launch README → Design tokens, 2026-09-27)
    /// Glass blue fill: "the member acts". `rgba(168,200,230,0.20)`.
    static let glassFill = TitheColors.skye.opacity(0.20)
    /// Glass blue stroke, 1.5pt, the only stroked element on any screen. `rgba(168,200,230,0.70)`.
    static let glassStroke = TitheColors.skye.opacity(0.70)
    static let glassStrokeWidth: CGFloat = 1.5
    /// Quiet tone: "step away". Secondary and dismiss pills. `rgba(245,241,234,0.08)`, no stroke.
    static let quietTone = ink.opacity(0.08)
    /// Red accent only: a 3pt edge mark, app tile fills, a toggle fill, the earn-back track. Never a container.
    static let red = Color(hex: "D32929")
    /// Rouge, text only, on destructive confirms.
    static let rougeText = Color(hex: "E8706A")

    // MARK: - Phase 8 (Schedule / Clarity / Community) surface tints
    //
    // `Tithe Tabs.dc.html:1018-1030`'s `THEME.espresso` block, which is the
    // theme these nine nodes resolve to: they pass no `mode` prop and `:1175`
    // reads `p.mode === 'paper' ? paper : espresso`. Every rung below is one
    // literal from that block, named once here so no screen file carries a raw
    // `.opacity()` on a surface. Same status and same construction as `ink80`/
    // `ink70`/`ink62`/`hairline` above.
    /// `gridLine: 'rgba(245,241,234,0.10)'` (`:1022`) — the Schedule week
    /// grid's hour rules.
    static let gridLine = ink.opacity(0.10)
    /// `trackBg: 'rgba(245,241,234,0.14)'` (`:1022`) — the unfilled part of a
    /// progress track, and the empty bar in Clarity's week row.
    static let track = ink.opacity(0.14)
    /// `segTrack: 'rgba(245,241,234,0.08)'` (`:1023`) — the segmented
    /// control's own track, and the Schedule rules row / Community share row.
    static let segTrack = ink.opacity(0.08)
    /// `selCol: 'rgba(245,241,234,0.05)'` (`:1025`) — the selected day's
    /// column wash behind the Schedule week grid.
    static let selectedColumn = ink.opacity(0.05)
    /// `plainRail: 'rgba(245,241,234,0.30)'` (`:1027`).
    static let plainRail = ink.opacity(0.30)
    /// `plainBg: 'rgba(245,241,234,0.14)'` (`:1027`) — an unshielded event
    /// block in the week grid. Numerically `track`, and a separate name
    /// because it is a different role: a change to one must not repaint the
    /// other. Same reasoning `LineBox.tabLabel` vs `.microValue` already
    /// carries.
    static let plainBlock = ink.opacity(0.14)

    // MARK: - Phase 9 (Worthy Habits) surface tints
    //
    // `Tithe Habits.dc.html:390-398`'s `THEME.espresso` block, which is the
    // theme every `hab*` node resolves to (`Tithe Prototype.dc.html:801`,
    // `habitsMode: node === 'habViewLight' ? 'paper' : 'espresso'`). The block
    // shares `ground` / `sheetBg` / `ink` / `inkFaint` (0.70) / `inkFaintest`
    // (0.62) / `rail` (0.30) with the Tabs theme above, so those reuse the
    // rungs already declared. The three below are the ones the Tabs theme has
    // no rung for, named here for the same reason every rung above is named:
    // so no screen file carries a raw `.opacity()` on a surface.
    /// `inkQuiet: 'rgba(245,241,234,0.55)'` (`:394`) — the habits footnote,
    /// the tenure column, an inert CTA's label, a library group's rows.
    /// 02-TOKENS §2's ink ladder has no 0.55 rung — reported gap, same class
    /// as `inkFaintestAlpha`'s 0.62.
    static let ink55 = ink.opacity(inkQuietAlpha)
    /// `ink55`'s alpha as a `Double`, for the call sites that need the number
    /// rather than the colour (`TitheMicroLabel.Tone.surfaceQuiet`).
    static let inkQuietAlpha: Double = 0.55
    /// `cellBg: 'rgba(245,241,234,0.07)'` (`:396`) — a habit row, a proposal
    /// row, an unselected chip, the bind toggle row. NOT numerically any rung
    /// above; 02-TOKENS §2's `cellFill` is 0.06, which is the Tabs/onboarding
    /// value, and the Habits component draws 0.07. Reported divergence between
    /// two theme blocks in the ground truth, not one introduced here.
    static let habitCell = ink.opacity(0.07)
    /// `cellBgAlt: 'rgba(245,241,234,0.10)'` (`:395`) — the "In the terms"
    /// status cell, an inert CTA's fill, an "Added" library pill. Numerically
    /// `gridLine`, and a separate name for the same reason `plainBlock` is
    /// separate from `track`: different role, and a change to one must not
    /// repaint the other.
    static let habitCellAlt = ink.opacity(0.10)
    /// `scrim: 'rgba(10,7,6,0.58)'` (`:397`) — the dim behind the library
    /// sheet. A different base from `TitheColors.scrimBase` (`#140E0C`, the
    /// photography scrim); applied at 0.58 at the call site, matching this
    /// enum's own `homeGround`/`tabBarStandard` base-plus-call-site-alpha
    /// pattern.
    static let habitScrimBase = Color(hex: "0A0706")
    /// The custom-habit field's PLACEHOLDER (`Tithe Habits.dc.html:252` — the
    /// `<input placeholder="Take a 10-minute walk">`). The markup sets no
    /// placeholder colour at all, so what the reference shows is the browser's
    /// own UA default, NOT a design value: measured on
    /// `reference/habCustom.png` across the placeholder's thickest strokes,
    /// the brightest pixel is a NEUTRAL `rgb(117,117,117)` — neutral, where
    /// every real ink rung on this ground composites warm (the "60 left" row
    /// one line below it measures `rgb(147,140,136)`, exactly `ink55` over
    /// `#1A1211`). Carried as its own token with the measurement rather than
    /// snapped to `ink55`, which would render the placeholder 30 levels too
    /// bright, and REPORTED: a real field needs a design decision here.
    static let fieldPlaceholder = Color(white: 117.0 / 255.0)

    // MARK: - Phase 9b — `THEME.paper` (`Tithe Habits.dc.html:399-406`)
    //
    // The SECOND ground `Tithe Habits.dc.html` ships. `mode="paper"` swaps the
    // whole block; `Tithe Prototype.dc.html:801` sets it on exactly one node
    // (`habViewLight`), which is why these rungs live beside the espresso ones
    // rather than in a parallel file: they are the same eleven roles on a
    // different base, and `HabitsTheme` is what selects between them.
    //
    // NOT re-pointed at `TitheColors.paper`/`.inkLightMode` even where the hex
    // agrees — same MERGE ATTENTION convention the espresso rungs above use.
    /// `ground: '#FAF8F0'` (`:400`).
    // MERGE ATTENTION: same hex as `TitheColors.paper` ("FAF8F0") — cross-ref only.
    static let paperGround = Color(hex: "FAF8F0")
    /// `sheetBg: '#F1F1EB'` (`:400`) — the library sheet on paper.
    static let paperSheet = Color(hex: "F1F1EB")
    /// `ink: '#2B1F14'` (`:400`).
    // MERGE ATTENTION: same hex as `TitheColors.inkLightMode` ("2B1F14") — cross-ref only.
    static let paperInk = Color(hex: "2B1F14")
    /// `inkFaint: 'rgba(43,31,20,0.68)'` (`:401`). NOTE the espresso rung is
    /// 0.70 and this one is 0.68 — the two grounds are not one ladder, and the
    /// difference is the markup's, not a rounding here.
    static let paperInk68 = paperInk.opacity(0.68)
    /// `inkFaintest: 'rgba(43,31,20,0.62)'` (`:401`).
    static let paperInk62 = paperInk.opacity(inkFaintestAlpha)
    /// `inkQuiet: 'rgba(43,31,20,0.55)'` (`:402`).
    static let paperInk55 = paperInk.opacity(inkQuietAlpha)
    /// `rail: 'rgba(43,31,20,0.28)'` (`:402`) — 0.28, where espresso's is 0.30.
    static let paperRail = paperInk.opacity(0.28)
    /// `hair: 'rgba(43,31,20,0.14)'` (`:403`) — 0.14, where espresso's is 0.15.
    static let paperHairline = paperInk.opacity(0.14)
    /// `cellBg: 'rgba(43,31,20,0.06)'` (`:404`) — 0.06, where espresso's
    /// `habitCell` is 0.07.
    static let paperCell = paperInk.opacity(0.06)
    /// `cellBgAlt: 'rgba(43,31,20,0.10)'` (`:403`) — the one rung the two
    /// grounds share exactly.
    static let paperCellAlt = paperInk.opacity(0.10)
    /// `scrim: 'rgba(30,21,21,0.42)'` (`:405`).
    static let paperScrimBase = Color(hex: "1E1515")
    /// `:405`'s own alpha, so the call site does not carry the number.
    static let paperScrimAlpha: Double = 0.42

    /// Accent blue — selection, progress fills, links.
    // MERGE ATTENTION: same hex as `TitheColors.skye` ("A8C8E6") — cross-ref only, not a shared token (this enum's own provenance, see file header).
    static let blue = Color(hex: "A8C8E6")
    /// Text/icon color on the `blue` accent fill.
    // MERGE ATTENTION: same hex as `TitheColors.espressoDeep` ("1E1515") — cross-ref only, not a shared token (this enum's own provenance, see file header).
    static let inkOnBlue = Color(hex: "1E1515")
    /// Gold — the one warm accent on these screens.
    static let gold = Color(hex: "E3C87E")
    /// Slate — secondary dark surface / alternate ground.
    static let slate = Color(hex: "1F2A31")
    /// `futureKicker: 'rgba(245,241,234,0.56)'` (`Tithe Tabs.dc.html:1027`) —
    /// the "YOUR FUTURE" eyebrow inside `profile`'s slate card. 02-TOKENS §2's
    /// ink ladder has NO 0.56 rung (its neighbours are 0.55 and 0.58), and no
    /// pre-existing general-purpose `TitheOpacity` constant sits at this value
    /// either — so it is named HERE, once, with its own citation, exactly the
    /// way `inkFaintestAlpha` (0.62) and `inkQuietAlpha` (0.55) already are.
    /// REPORTED as a §2 ladder gap, not rounded to a neighbour: the card is
    /// the one slate surface in the app and its eyebrow is its own rung.
    static let insightKickerAlpha: Double = 0.56

    // MARK: - Phase 6 (session loop) grounds — `_claude_code/screens/06-session-loop.md`
    //
    // Additive only, same status as `homeGround`/`tabBarStandard` (Phase 5):
    // literal hexes read off the prototype source, named once here so no
    // screen file carries a `Color(hex:)`. Each cites its own source line.

    /// The session-loop frame ground — `Tithe Commit Flow.dc.html:514`
    /// (`frameBg: (s === 'paths' || 'review' || 'shield' || 'unlock') ?
    /// '#100B0A' : '#1A1211'`), and the `commitPaths` column's own
    /// `background:#100B0A` (`:141`).
    // MERGE ATTENTION: same hex as `photoGround` below ("100B0A"), which the
    // pre-redesign core-loop screens own. Named separately, following this
    // file's own `inkOnBlue` / `exitGround` precedent: that one is a
    // photo-backdrop ground with a brief-sanctioned exemption note attached;
    // this one is the session-loop frame. Cross-ref only, not a shared token.
    static let sessionFrame = Color(hex: "22160C")   // handoff ground (2026-09-27; was 100B0A)

    // The immersive radial ground —
    // `radial-gradient(130% 90% at 50% 0%, #342624 0%, #1A1211 56%, #0E0908 100%)`
    // (`Tithe Commit Flow.dc.html:167`, `:578`) — is ALREADY tokenised in this
    // enum by the T-fixwave 2026-08-30 extraction below: `radialTopEspresso`,
    // `radialTopUnlock`, `radialMid`, `radialBase`. Phase 6 reuses those four
    // rather than declaring a parallel set, and adds only the accurate
    // ELLIPTICAL renderer (`TitheRadialGround`) the CSS actually specifies —
    // see that view for why `radial(top:)`'s circular approximation was not
    // reused.

    /// `SetTermsADark.dc.html:385`'s own default `bg` (`p.bgColor || '#16100F'`)
    /// — the terms builder's ground, a fourth distinct dark in this family.
    static let termsGround = Color(hex: "16100F")
    /// That component's computed `sunkenBg`
    /// (`__mix(bg, '#F5F1EA', 0.07)`, `:392`) — the "From your calendar" card.
    /// Resolved arithmetically from the two hexes above, not eyeballed:
    /// rgb(22,16,15) mixed 7% toward rgb(245,241,234) = rgb(38,32,30).
    static let termsCard = Color(hex: "26201E")

    /// `fitnessExit`/`obDebtSettle` deck card fill — `Tithe Prototype.dc.html:934`
    /// (`bg: '#2A2420'`).
    static let deckCard = Color(hex: "2A2420")

    /// `shieldConfirm`'s cream confirmation pill and its knob —
    /// `Tithe Shield.dc.html:124-126`
    /// (`linear-gradient(180deg, #FBF6E3 0%, #EFE7CC 100%)`, knob `#241A16`).
    static let confirmPillTop = Color(hex: "FBF6E3")
    static let confirmPillBottom = Color(hex: "EFE7CC")
    static let confirmKnob = Color(hex: "241A16")

    /// Flat exit-chain gate ground (`EarlyExitDecisionView`, `ExitConfirmView`,
    /// spec §4.6/§4.7) — same hex as `inkOnBlue` ("1E1515") but a DISTINCT
    /// semantic token: this is a full-bleed screen ground, not text-on-blue.
    /// Named separately rather than routing those screens through `inkOnBlue`
    /// (T-fixwave 2026-08-30) so the two roles can't silently drift into
    /// implying a relationship that doesn't exist.
    static let gateGround = Color(hex: "1E1515")

    /// Flat espresso ground painted behind the photo layer on screens whose
    /// ground is a photograph rather than a radial (`ActiveSessionView`'s
    /// `isPhotoGround` branch, spec §4.4/CL-8) — the same flat value
    /// `CommitPathsView`'s screen-local `ground` constant uses, but shared
    /// across two screens now rather than truly one-screen, so it gets a
    /// real token here instead of a second private duplicate (T-fixwave
    /// 2026-08-30). `CommitPathsView` keeps its own local constant per its
    /// file header's brief-sanctioned exemption — left as-is, not migrated,
    /// by this fix wave.
    static let photoGround = Color(hex: "100B0A")

    // MARK: - Shared radial ground (spec §4.3/§4.4/§4.5)
    //
    // `CommitReviewView`, `ActiveSessionView`'s `espressoRadial`, and
    // `CommitUnlockView` each painted the SAME 3-stop radial — mid stop
    // `ground` (§0.56) and base stop `radialBase` (§1.0) locked identical
    // across every consumer; only the top stop (§0.0) varies per screen.
    // Extracted here as one shared builder (T-fixwave 2026-08-30) so the
    // triplication can't drift stop-by-stop again.

    /// Radial mid stop (location 0.56) — the SAME value as `ground`, reused
    /// rather than re-declared so the two can never drift apart.
    static let radialMid = ground
    /// Radial base stop (location 1.0).
    static let radialBase = Color(hex: "0E0908")
    /// Radial top stop (location 0.0) for `CommitReviewView` and
    /// `ActiveSessionView`'s `espressoRadial`.
    static let radialTopEspresso = Color(hex: "342624")
    /// Radial top stop (location 0.0) for `CommitUnlockView` — the one
    /// screen whose top stop differs from `radialTopEspresso`.
    static let radialTopUnlock = Color(hex: "2E2220")

    /// Builds the shared 3-stop radial ground — `top` at location 0.0,
    /// `radialMid` at 0.56, `radialBase` at 1.0, centered at the top edge,
    /// sized to the container via `GeometryReader`. Callers supply only the
    /// top stop; mid/base are locked identical across every consumer.
    static func radial(top: Color) -> some View {
        GeometryReader { geo in
            RadialGradient(
                gradient: Gradient(stops: [
                    .init(color: top, location: 0.0),
                    .init(color: radialMid, location: 0.56),
                    .init(color: radialBase, location: 1.0),
                ]),
                center: UnitPoint(x: 0.5, y: 0),
                startRadius: 0,
                endRadius: max(geo.size.width, geo.size.height) * 0.95
            )
        }
    }
}

// MARK: - Core Loop Type Scale (Helvetica Neue only, CL-2)
//
// The core-loop rebuild's dark screens drop the bundled Neue Haas + Futura
// family entirely per CL-2: "Helvetica Neue single-family for everything,
// including tracked-cap micro labels." This is a DELIBERATE parallel scale
// scoped to those screens — it does NOT retire `TitheTypography` (still the
// type layer everywhere else) and lives in its own namespace precisely so the
// two never silently merge (§8: never a second design system means never a
// second *dark* system either — this IS the one dark type scale).
//
// Every role scales via `Font.custom(_:size:relativeTo:)` per the Dynamic Type
// contract (spec §5): display figures relativeTo `.largeTitle`; eyebrows floor
// at the 11pt equivalent. The layout-fitting AX cap for display figures is
// per-screen work (later tasks) — this token only fixes the scaling curve, not
// the ceiling.
//
// FROZEN 2026-09-02 — CL-2 transcribed the prototype's fallback font; the
// redesign scale is TitheTypography (Neue Haas). No new consumers; retired
// screen-by-screen as phases rebuild. Register §M.
enum TitheType {

    /// Helvetica Neue PostScript names actually installed on iOS — no
    /// bundling needed, unlike the Neue Haas / Futura faces. `UIFont.familyName`
    /// resolves both to "Helvetica Neue" (with the space) regardless of
    /// weight; `CoreLoopDesignTokenTests` pins that as the CL-2 regression
    /// guard.
    enum Face {
        static let regular = "HelveticaNeue"
        static let medium = "HelveticaNeue-Medium"
    }

    /// Hero elapsed/remaining numerals (commitUnlock §4.5, shield §4.4,
    /// sessionComplete §4.8) — 68pt. First real consumer is commitUnlock's
    /// "Reclaimed so far" figure (Task 9) — the shield's own big figure
    /// lives inside `CountdownDial` instead (`dialFigure58`, its own role;
    /// see that token's doc comment for why). Apply `.monospacedDigit()` at
    /// the call site for the tabular figures the comp specifies —
    /// `Font.custom` alone can't bake that in.
    static let display68 = Font.custom(Face.regular, size: 68, relativeTo: .largeTitle)

    /// `CountdownDial`'s center "H:MM" figure (shield §4.4) — 58pt, tabular.
    /// A dedicated dial-figure role rather than reusing `display68` scaled
    /// down: the dial is a fixed 296×296 ring, so its center label has its
    /// own ceiling (how large the text can grow before it collides with the
    /// tick ring) independent of `display68`'s, which answers to a
    /// full-screen layout instead. Apply `.monospacedDigit()` at the call
    /// site, same as `display68`.
    static let dialFigure58 = Font.custom(Face.regular, size: 58, relativeTo: .largeTitle)

    /// Screen headline, standard weight — 32pt.
    static let title32 = Font.custom(Face.regular, size: 32, relativeTo: .title)

    /// Screen headline, slightly larger — 34pt.
    static let title34 = Font.custom(Face.regular, size: 34, relativeTo: .title)

    /// The single weighted consequence line (commitUnlock/exitPending) — 38pt.
    static let statement38 = Font.custom(Face.regular, size: 38, relativeTo: .largeTitle)

    /// sessionSetup's stake figure (spec §4.1) — 62pt tabular, tracked at
    /// −0.035em (`Tracking.stakeFigure62` below). Its own role rather than a
    /// scaled `display68`/`dialFigure58`: the setup hero answers to its own
    /// header layout, not the dial's fixed ring or the shield's full-screen
    /// display. Apply `.monospacedDigit()` at the call site for the
    /// `font-variant-numeric:tabular-nums` the comp specifies.
    static let stakeFigure62 = Font.custom(Face.regular, size: 62, relativeTo: .largeTitle)

    /// Body copy — 17pt.
    static let body17 = Font.custom(Face.regular, size: 17, relativeTo: .body)

    /// Supporting / fine-print copy — 12pt.
    static let caption = Font.custom(Face.regular, size: 12, relativeTo: .caption)

    /// Tracked-uppercase eyebrow label — medium weight, 11pt. Apply
    /// `.tracking(Tracking.eyebrow11)` and `.textCase(.uppercase)` at the call
    /// site — `Font` can't carry either.
    static let eyebrow11 = Font.custom(Face.medium, size: 11, relativeTo: .caption)

    /// commitPaths' band name (spec §4.2) — 27pt BOLD caps, bottom-left over
    /// the pathBand scrim. Its own role (not a scaled `title32`/`statement38`)
    /// because it is the one bold weight this dark type scale carries — every
    /// other role above is `Face.regular`/`Face.medium`. Apply
    /// `.textCase(.uppercase)` at the call site, same convention as
    /// `eyebrow11`.
    ///
    /// Reused (Task 9) for commitUnlock's own 27pt bold pieces — the
    /// headline ("This is what keeping it up looks like.") and the two tile
    /// figures (spec §4.5) — since the comp sets both at the exact same
    /// face/size/weight as commitPaths' band name. Only the TRACKING and
    /// case differ per use (`Tracking.commitUnlockHeadline27`/
    /// `Tracking.tileFigure27` below, sentence case for the headline, no
    /// `.textCase` at all for the tabular tile figures) — sharing this one
    /// `Font.custom` declaration keeps the dark scale from carrying two
    /// identical 27pt-Bold tokens that would silently drift apart.
    static let title27 = Font.custom("HelveticaNeue-Bold", size: 27, relativeTo: .title2)

    /// Secondary line under a band name (commitPaths' live destination, spec
    /// §4.2) — 15pt regular. Fills the gap between `caption` (12pt) and
    /// `body17` (17pt) for the comp's several 15px secondary-line roles.
    static let small15 = Font.custom(Face.regular, size: 15, relativeTo: .subheadline)

    /// commitPaths' live destination second line ONLY (spec §4.2, fix wave
    /// 2026-08-30) — 16pt regular, the v2 node's own `font-size:16px;
    /// line-height:1.35` (`Tithe Commit Flow.dc.html`'s `isPaths` branch,
    /// `p.dest`). A dedicated role rather than bumping `small15` itself:
    /// that token is shared with commitUnlock (`CommitUnlockView`) and the
    /// shield column (`ActiveSessionView`), and the v2 node does NOT bump
    /// either of those screens' own 15px secondary lines — resizing
    /// `small15` in place would silently move two out-of-scope screens off
    /// their locked comp value.
    static let small16 = Font.custom(Face.regular, size: 16, relativeTo: .subheadline)

    /// The single fine-print line above commitReview's `SlideToCommit` (spec
    /// §4.3's honesty line, "Nothing moves unless you end early.") — 14pt
    /// regular.
    static let fineprint14 = Font.custom(Face.regular, size: 14, relativeTo: .footnote)

    /// The shield's session-name caps (spec §4.4, Task 8) — 29pt BOLD, the
    /// comp's own `font-weight:700;font-size:29px;letter-spacing:0.01em`.
    /// Its own role for the same reason `title27` is its own role: this dark
    /// scale carries only two bold weights total, and this is the second.
    /// Apply `.textCase(.uppercase)` at the call site, same convention as
    /// `eyebrow11`/`title27`.
    static let title29 = Font.custom("HelveticaNeue-Bold", size: 29, relativeTo: .title2)

    /// Filled-pill CTA label (spec §4.4's "Stay focused", 15pt MEDIUM,
    /// `letter-spacing:0.1em`, uppercase) — the comp's own
    /// `font-weight:500;font-size:15px`. Distinct from `small15` (15pt
    /// REGULAR, an untracked secondary line) because the two comp roles
    /// diverge on both weight and tracking; folding them into one role would
    /// force a caller to override one or the other at every site.
    static let ctaLabel15 = Font.custom(Face.medium, size: 15, relativeTo: .subheadline)

    /// commitReview's FactCell value line (spec §4.3, fix wave 2026-08-30) —
    /// 19pt MEDIUM weight, the v2 node's own `font-weight:500;font-size:
    /// 19px;letter-spacing:-0.02em` (`Tithe Commit Flow.dc.html`'s
    /// `isReview` branch, `reviewCells` row). Replaces an earlier `title32`
    /// (32pt) guess at this call site that rendered the triplet as three
    /// oversized, chunky tiles instead of the comp's measured, compact
    /// decision layout — see `factValue19`'s only call site,
    /// `FactCell` in `CoreLoopControls.swift`.
    static let factValue19 = Font.custom(Face.medium, size: 19, relativeTo: .body)

    /// Tracking (pt) for `eyebrow11` — 0.18em × 11pt, expressed as kerning.
    enum Tracking {
        static let eyebrow11: CGFloat = 11 * 0.18
        /// Tracking (pt) for `factValue19` — −0.02em × 19pt (spec §4.3 v2
        /// node).
        static let factValue19: CGFloat = -0.02 * 19
        /// Tracking (pt) for `stakeFigure62` — −0.035em × 62pt (spec §4.1).
        static let stakeFigure62: CGFloat = -0.035 * 62
        /// Tracking (pt) for `title27` — 0.01em × 27pt (spec §4.2 comp).
        static let title27: CGFloat = 0.01 * 27
        /// Tracking (pt) for `title29` — 0.01em × 29pt (spec §4.4 comp).
        static let title29: CGFloat = 0.01 * 29
        /// Tracking (pt) for `ctaLabel15` — 0.1em × 15pt (spec §4.4 comp).
        static let ctaLabel15: CGFloat = 0.1 * 15
        /// Tracking (pt) for `display68` — −0.045em × 68pt (spec §4.5's
        /// commitUnlock hero figure; the comp's own
        /// `letter-spacing:-0.045em` on that node).
        static let display68: CGFloat = -0.045 * 68
        /// Tracking (pt) for `title27` reused as commitUnlock's headline
        /// (Task 9) — −0.026em × 27pt (spec §4.5 comp), distinct from
        /// `title27`'s own 0.01em (commitPaths reads outward/caps; this
        /// headline reads tighter/sentence-case).
        static let commitUnlockHeadline27: CGFloat = -0.026 * 27
        /// Tracking (pt) for `title27` reused as commitUnlock's tile
        /// figures (Task 9) — −0.03em × 27pt (spec §4.5 comp).
        static let tileFigure27: CGFloat = -0.03 * 27
        /// Tracking (pt) for `statement38` reused as sessionComplete's
        /// headline (Task 11) — −0.036em × 38pt (spec §4.8).
        static let sessionCompleteHeadline38: CGFloat = -0.036 * 38
    }

    /// Canonical duration formatter for the core-loop dark screens — the
    /// spec's own `fmtDur` vocabulary (§4.5, reused unmodified at §4.6's
    /// exitPending). "3h 20m" / "45m" / "0m" — the EXACT same arithmetic as
    /// `LedgerNarrative.formatDuration`, the pre-existing formatter every
    /// other session surface already renders through (`SessionCompleteView`,
    /// `HomeView`, `SessionHistoryView`), deliberately re-stated here rather
    /// than called: `TitheDesignSystem.swift` is compiled into BOTH the
    /// `Tithe` app target and the `TitheWidgets` extension target (the
    /// Ledger widget's own theme lives in this file), while
    /// `LedgerNarrative.swift` is main-app-only — calling it from here broke
    /// the widget extension build. `CoreLoopPhaseTests` pins this against
    /// `LedgerNarrative.formatDuration`'s own spec-example outputs, so the
    /// two staying in lockstep is a tested invariant, not just a comment.
    static func fmtDur(_ seconds: Int) -> String {
        let totalMinutes = seconds / 60
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60
        if hours == 0 && minutes == 0 { return "0m" }
        if hours == 0 { return "\(minutes)m" }
        if minutes == 0 { return "\(hours)h" }
        return "\(hours)h \(minutes)m"
    }
}

// MARK: - Line-box treatment (Sept 2026) — the house answer to 02-TOKENS §3's
// "Line" column. One modifier, applied at every redesign `Text` call site.
//
// THE ARITHMETIC, so a reader can check it rather than trust it. Write S for the
// role's point size, H for its `line-height`, E for its FACE's natural line in
// em (`ascent + descent`: 1.000 for the three Neue Haas faces, 1.282 for
// FuturaCyrillicBook), and L = (H − E)·S for the leading the prototype has and
// CoreText does not.
//
//   * H ≥ E (every body/headline rung). `.lineSpacing(L)` inserts L BETWEEN
//     wrapped lines — and only between them, which is why three earlier rounds
//     measured it as a no-op on single-line `Text`. An N-line block therefore
//     comes out N·S·E + (N−1)·L, still one L short of the prototype's N·S·H.
//     Adding `.padding(.vertical, L/2)` closes it for EVERY N at once:
//         N·S·E + (N−1)·L + 2·(L/2) = N·(S·E + L) = N·S·H     ✓ exact, any N
//     and it puts the glyphs where CSS puts them, because CSS `line-height`
//     splits its extra space half above and half below each line (half-leading).
//     Line i's glyph top lands at L/2 + i·S·H, which is the CSS position exactly.
//     The `minHeight` on top of that is the per-line floor: a block never
//     reports less than `lines × S × H`, whatever the text does.
//
//   * H < E. SwiftUI cannot shrink a line box — `.lineSpacing` has no negative
//     meaning — so the box is imposed from outside as a FIXED frame of S·H per
//     line with the glyphs vertically centred, which is again what CSS's
//     negative half-leading does. The glyphs overflow the frame by (E − H)·S/2
//     top and bottom; nothing clips them (no `.clipped()` here, and none may be
//     added downstream), and `.fixedSize(horizontal: false, vertical: true)`
//     stops the smaller frame from being read back as a compression/truncation
//     proposal.
//     This sign is the one that matters most: `phase6-report.md` §6.3 measured
//     `commitUnlock`'s 68pt figure rendering 4.9pt TALL against a predicted 5.4,
//     which is why bottom-anchored blocks below a hero read ≈9pt low.
//     Two groups land here, and until 2026-09-03 only the first was recognised:
//       - the 0.92 hero figures (88 / 76 / 68 / 54) against Neue Haas's 1.000;
//       - BOTH Futura micro rungs (11/1.20 and 12/1.20) against Futura's 1.282,
//         which the old `H < 1` test could never catch. `phase8-report.md` §Task
//         0a carries the program-wide re-diff this correction forced.
private struct TitheLineBoxModifier: ViewModifier {
    let box: TitheTypography.LineBox
    let lines: Int

    @ViewBuilder
    func body(content: Content) -> some View {
        if box.isCompressed {
            content
                .fixedSize(horizontal: false, vertical: true)
                .frame(height: box.height * CGFloat(lines), alignment: .center)
        } else {
            content
                .lineSpacing(box.extraLeading)
                .padding(.vertical, box.extraLeading / 2)
                .frame(minHeight: box.height * CGFloat(lines), alignment: .center)
        }
    }
}

extension View {
    /// Gives a `Text` the prototype's line box for its type role: exactly
    /// `lines × size × lineHeight` pt, with the glyphs where CSS's half-leading
    /// puts them. Apply it directly after the `.font(TitheTypography.<role>)`
    /// it matches; it replaces every ad-hoc `.lineSpacing(...)` /
    /// `.frame(minHeight:)` nudge earlier rounds used for the same purpose.
    ///
    /// `lines` sets the per-line floor (and, for the 0.92 hero figures, the
    /// fixed height). Leave it at 1 for text that wraps freely — the treatment
    /// is exact for any line count on those roles; set it only where a fixed
    /// reserved height is the point.
    func titheLineBox(_ box: TitheTypography.LineBox, lines: Int = 1) -> some View {
        modifier(TitheLineBoxModifier(box: box, lines: lines))
    }
}

// MARK: - Thirds (safe-area layout fractions)
//
// The core-loop comps place key content at two horizontal lines, expressed as
// fractions of the design reference frame's height (874pt) rather than fixed
// pixels — §8 refusal: never hardcode thirds pixels. Multiply a screen's own
// safe-area (or content) height by these fractions at the call site so the
// lines hold proportionally across device sizes.
enum Thirds {
    /// Upper third line.
    static let upper: CGFloat = 291.0 / 874.0
    /// Lower third line.
    static let lower: CGFloat = 583.0 / 874.0
}

#if DEBUG
/// Draws two 1px lines at `Thirds.upper`/`Thirds.lower` of the view's own
/// height, for visually checking a screen against the comp's grid on-device.
/// DEBUG-only by construction — never compiled into a release build.
private struct ThirdsOverlay: ViewModifier {
    func body(content: Content) -> some View {
        content.overlay(
            GeometryReader { proxy in
                let height = proxy.size.height
                let width = proxy.size.width
                Path { path in
                    path.move(to: CGPoint(x: 0, y: height * Thirds.upper))
                    path.addLine(to: CGPoint(x: width, y: height * Thirds.upper))
                    path.move(to: CGPoint(x: 0, y: height * Thirds.lower))
                    path.addLine(to: CGPoint(x: width, y: height * Thirds.lower))
                }
                .stroke(Color.red.opacity(0.7), lineWidth: 1)
                .allowsHitTesting(false)
            }
        )
    }
}
#endif

extension View {
    /// DEBUG-only overlay drawing 1px lines at `Thirds.upper`/`Thirds.lower`.
    /// A no-op in release builds.
    ///
    /// Fix plan A (2026-09-15), row A12 / ruling A-6. OPT-IN since this round. The overlay was
    /// applied unconditionally at eight session call sites, and DEBUG is the same configuration
    /// the redesign flag lives in, so every redesign build drew two `Color.red.opacity(0.7)`
    /// rules — the one banned colour — across screens the flag route still shows the member,
    /// among them the shipped terms builder `RedesignSetupFlow` renders at its `.setup` step
    /// (walk finding W7). The tool is kept and the eight call sites are kept (ruling R-K); it now
    /// waits to be asked for by `-titheShowThirds`, the same launch-argument convention the
    /// capture seeds use.
    @ViewBuilder
    func showThirds() -> some View {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-titheShowThirds") {
            self.modifier(ThirdsOverlay())
        } else {
            self
        }
        #else
        self
        #endif
    }
}

// MARK: - Spacing Tokens

enum TitheSpacing {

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

    // MARK: Redesign (Sept 2026) — 02-TOKENS §4. `sm`/`lg`/`xxxl` above
    // already match the table's tight/default/section stack gaps (8/16/32)
    // — verified 2026-09-02, no change needed there.
    /// Screen gutter, default screens.
    static let gutter: CGFloat = 34
    /// Screen gutter, dense/utility screens.
    static let gutterDense: CGFloat = 24
    /// Content bottom inset.
    static let contentBottom: CGFloat = 38

    // MARK: Corner Radii (forwarded from TitheRadius for compatibility)

    static var radiusSm: CGFloat { TitheRadius.sm }
    static var radiusMd: CGFloat { TitheRadius.md }
    static var radiusLg: CGFloat { TitheRadius.lg }
    static var radiusPill: CGFloat { TitheRadius.pill }
    static var radiusNone: CGFloat { TitheRadius.none }
}

// MARK: - Corner Radius Tokens

enum TitheRadius {
    static let none: CGFloat = 0
    /// Inner badge / chip radius (e.g. the ACH status badge in LedgerView).
    /// Tighter than `xs` (6pt) for small inset elements. Replaces raw
    /// `cornerRadius(4)` flagged by the design-system drift audit.
    static let xxs: CGFloat = 4
    /// Extra-small corner radius. Use for tight UI elements like checkbox
    /// indicators or compact pill backgrounds where `sm` (8pt) feels too
    /// pillowy. Referenced by `DashboardHabitCard` checkbox per the
    /// refactor agent's E3 sweep recommendation.
    static let xs: CGFloat = 6
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 20
    static let pill: CGFloat = 24
    static let circle: CGFloat = 9999

    /// Standard card surface radius. Unifies the raw `14` and `16` values
    /// that drifted across cards (Dashboard quote card, SessionComplete,
    /// Ledger groups, Upsell modal, non-recommended paywall plan). The
    /// design-system drift audit found these used interchangeably; this
    /// token standardizes them at 16.
    static let card: CGFloat = recordCell
    /// Emphasized card radius for the recommended/selected card in a set
    /// (e.g. the recommended paywall plan). Replaces raw `18`.
    static let cardEmphasis: CGFloat = 18

    // MARK: - Radius primitives (02-TOKENS.md §5.3, 2026-09-18)
    static let radius16: CGFloat = 16
    static let radius18: CGFloat = 18
    static let radius22: CGFloat = 22
    static let radius24: CGFloat = 24
    static let radiusCapsule: CGFloat = 9999

    // MARK: - Component aliases
    /// Record cell radius.
    static let recordCell = radius16
    /// Choice / block cell radius.
    static let choiceBlock = radius18
    /// Plan card radius.
    static let planCard = radius22
    /// Exit deck card radius.
    static let exitDeck = radius24
    /// CTA radius (fully rounded capsule).
    static let cta = radiusCapsule

    // MARK: Redesign (Sept 2026) — 02-TOKENS §4. Old flat names now alias
    // the component tokens above — same value, no pixel change.
    /// Block / path cell radius.
    static let block: CGFloat = choiceBlock
    /// Plan card radius.
    static let cardLarge: CGFloat = planCard
    /// Exit deck card radius.
    static let deck: CGFloat = exitDeck

    // MARK: Suede CTA generations (design reference 2026-06)
    /// Act-1 / photo-screen CTA: rectangular, h58.
    static let ctaRect: CGFloat = 14
    /// Acts 2–3 CTA: full pill on a minHeight-54 button.
    static let ctaPill: CGFloat = 27
}

// MARK: - Animation Tokens

enum TitheAnimation {

    // MARK: Durations (seconds)

    static let durationQuick: Double = 0.15
    static let durationDefault: Double = 0.2
    static let durationStandard: Double = 0.25
    static let durationSubtle: Double = 0.3
    static let durationSlow: Double = 0.4
    static let durationEntrance: Double = 0.6

    // MARK: Named Animations

    /// Button press, toggle, micro-interaction.
    static let quick = Animation.easeInOut(duration: durationQuick)

    /// Default for low-key state shifts that don't fit `quick` or
    /// `standard`. Filled the 0.15-to-0.25 gap that refactor agent's
    /// E2 sweep flagged as the most common unmatched value across the
    /// codebase (~15 sites used `.easeInOut(duration: 0.2)`).
    static let `default` = Animation.easeInOut(duration: durationDefault)

    /// Default for most transitions.
    static let standard = Animation.easeInOut(duration: durationStandard)

    /// Soft shift — visual feedback that wants to read as ambient rather
    /// than reactive. Filled the 0.25-to-0.4 gap (~8 sites used
    /// `.easeInOut(duration: 0.3)` per the refactor agent's E2 sweep).
    static let subtle = Animation.easeInOut(duration: durationSubtle)

    /// Content reveal, card expansion.
    static let slow = Animation.easeOut(duration: durationSlow)

    /// The house screen dissolve (about 400 ms ease-in-out; screen changes dissolve, never slide).
    /// Pair it with `.transition(.opacity)`: opacity only, so it is kept under Reduce Motion, where
    /// a cross-fade is the recommended substitute for movement. U2F (2026-10-01): S5 and U2 swap by it.
    static let dissolve = Animation.easeInOut(duration: durationSlow)

    /// Screen entrance, first appearance.
    static let entrance = Animation.easeOut(duration: durationEntrance)

    /// Spring for interactive drag, pull, bounce.
    static let spring = Animation.spring(response: 0.4, dampingFraction: 0.75)

    /// Gentle spring for subtle shifts.
    static let gentleSpring = Animation.spring(response: 0.5, dampingFraction: 0.85)

    // MARK: Reduce Motion

    /// Returns `base`, or `nil` when Reduce Motion is enabled — so the
    /// surrounding `withAnimation` collapses to an instant, motionless state
    /// change. Centralizes accessibility compliance for every imperative
    /// `withAnimation` call site.
    ///
    /// `withAnimation`'s animation argument is `Animation?`; passing `nil`
    /// performs the state change with no animation. Read the environment's
    /// `accessibilityReduceMotion` flag in the view and pass it here:
    ///
    /// ```swift
    /// @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// // ...
    /// withAnimation(TitheAnimation.motion(.standard, reduceMotion: reduceMotion)) {
    ///     isExpanded.toggle()
    /// }
    /// ```
    ///
    /// Prefer this over a bare `withAnimation(.standard)` everywhere so that
    /// new animations respect Reduce Motion by default and the half-wired
    /// state that the design audit found (E1) cannot recur.
    static func motion(_ base: Animation, reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : base
    }
}

// MARK: - Haptics

/// Centralized haptic vocabulary. Mirrors `AudioService`: every physical
/// feedback in the app routes through one place, so the *feel* is deliberate
/// and tunable in a single switch rather than ad hoc at ~34 call sites.
///
/// Voice match (same restraint as `AudioService`): haptics mark a state change
/// and let the user *feel* a real consequence — they never punish or celebrate
/// gratuitously. A tap is barely there; the break moment is weighty.
///
/// Map intent (`Feel`), not raw UIKit styles, so the whole app can be retuned
/// here. Gated on `tithe.haptics.enabled` (default `true`, registered in
/// `TitheApp.init`, surfaced in Settings beside "Session Sounds"). Generators
/// degrade silently on devices without a Taptic Engine.
enum TitheHaptics {

    /// Semantic feedback events. The previous raw style each replaced is noted
    /// so the migration is auditable.
    enum Feel {
        /// Moving between options in a set — pills, pickers, toggles. (was: `selectionChanged`)
        case selection
        /// Soft acknowledgment of a secondary tap. (was: `.light` impact)
        case tap
        /// A primary action / advancing the flow — CTAs, Continue. (was: `.medium` impact)
        case action
        /// A weighty, deliberate commitment — beginning a focus session. (was: `.heavy` impact)
        case commit
        /// The felt-cost moment — a real consequence landed, or the user is
        /// breaking a commitment early. (was: `.heavy` impact + `.warning` notification)
        case consequence
        /// Something completed well — session complete, celebration, results.
        case success
        /// Gentle caution.
        case warning
        /// A failure the user must notice.
        case error

        // MARK: Core Loop events (2026-08-29, core-loop rebuild — spec §5)
        //
        // Four distinct named events for the exit chain and its confirm
        // gestures: `.commit` above already covers "beginning a session"; the
        // three below are new. Each is a genuinely distinct UIKit generator
        // sequence — not a relabeled `.commit`/`.consequence` — so the exit
        // chain has its own felt vocabulary.

        /// Crossing a phase boundary in the exit chain (commitUnlock →
        /// exitPending → exitConfirm). A single `.rigid` impact — sharper and
        /// more textured than `.commit`'s `.heavy`, so a gate crossing never
        /// feels like starting a session.
        case gateCross
        /// A hold-to-confirm gesture (`HoldToConfirm`) reaching its completion
        /// threshold. A two-beat soft-then-medium impact — a "release"
        /// sensation distinct from a single discrete tap or press.
        case holdComplete
        /// The money moment lands (exitConfirm, §4.7) — the Tithe amount is
        /// confirmed and moving. A `.rigid` impact followed by a `.warning`
        /// notification: weighty like `.consequence`, but built on `.rigid`
        /// rather than `.heavy` so the two remain distinguishable.
        case moneyConfirm
    }

    /// Read the gate fresh at every call (the Settings toggle writes
    /// synchronously to `UserDefaults.standard`) — no publisher needed.
    private static var enabled: Bool {
        UserDefaults.standard.bool(forKey: HapticPreferenceKeys.enabled)
    }

    /// Fire a semantic haptic. No-op when haptics are disabled.
    static func play(_ feel: Feel) {
        guard enabled else { return }
        switch feel {
        case .selection:
            UISelectionFeedbackGenerator().selectionChanged()
        case .tap:
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        case .action:
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        case .commit:
            UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
        case .consequence:
            UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
        case .success:
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        case .warning:
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
        case .error:
            UINotificationFeedbackGenerator().notificationOccurred(.error)
        case .gateCross:
            UIImpactFeedbackGenerator(style: .rigid).impactOccurred()
        case .holdComplete:
            UIImpactFeedbackGenerator(style: .soft).impactOccurred()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            }
        case .moneyConfirm:
            UIImpactFeedbackGenerator(style: .rigid).impactOccurred()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
                UINotificationFeedbackGenerator().notificationOccurred(.warning)
            }
        }
    }

    // Convenience one-liners for the common call sites.
    static func selection() { play(.selection) }
    static func tap() { play(.tap) }
    static func action() { play(.action) }
    static func commit() { play(.commit) }
    static func consequence() { play(.consequence) }
    static func success() { play(.success) }
    static func warning() { play(.warning) }
    static func error() { play(.error) }
    static func gateCross() { play(.gateCross) }
    static func holdComplete() { play(.holdComplete) }
    static func moneyConfirm() { play(.moneyConfirm) }
}

// MARK: - Haptic Preferences

enum HapticPreferenceKeys {
    /// Bool — whether haptic feedback fires. Default `true`, registered via
    /// `UserDefaults.standard.register(defaults:)` in `TitheApp.init`.
    /// Surfaced in Settings as "Haptics". MUST be registered or the gate
    /// reads `false` and silently disables all haptics.
    static let enabled = "tithe.haptics.enabled"
}

// MARK: - Opacity Scale

enum TitheOpacity {

    /// Barely visible tint — surface overlays, subtle dividers.
    static let subtle: Double = 0.06

    /// Light wash — selection backgrounds, inactive states.
    static let light: Double = 0.15

    /// RENAMED 2026-09-02 (02-TOKENS §2 name collision): 02-TOKENS defines a
    /// NEW `faint` role at 0.58 (the redesign's ink-opacity ladder — see
    /// below) which collides with this pre-redesign name. This constant
    /// preserves the exact pre-redesign value (0.2, "subtle fills/overlays
    /// that need more body than `light`") under a new name so its one
    /// surviving call site (`HabitsView.swift:188`, the expanded-row
    /// indicator fill) keeps rendering byte-identically; that call site was
    /// repointed to `faintPreRedesign` in this same commit. Do not add new
    /// call sites — use `faint` (0.58) for redesign work.
    static let faintPreRedesign: Double = 0.2

    /// Softer than `medium`, audible but distinctly subordinate. Used for
    /// secondary text that is softer than `heavy` body copy but more
    /// present than `medium` UI accents. Filled by the refactor agent's
    /// E3 sweep — appeared frequently as a one-off opacity value.
    static let muted: Double = 0.35

    /// Visible but soft — secondary borders, muted elements.
    static let medium: Double = 0.3

    /// Standard disabled-state alpha for interactive elements (buttons,
    /// pills, list rows). Materially reduces visual weight without
    /// rendering text illegible. Used across 10+ sites per the refactor
    /// agent's E3 sweep, formerly inline as `.opacity(0.4)`.
    static let disabled: Double = 0.4

    /// Half — mid-emphasis scrims and overlays. Tokenizes the raw `0.5`,
    /// the most common loose literal per the design-system drift audit.
    static let half: Double = 0.5

    /// Clearly present — secondary text, placeholder content.
    static let heavy: Double = 0.6

    /// Strong — near-prominent overlays and high-contrast subtext on dark
    /// surfaces. Tokenizes the raw `0.7`.
    static let strong: Double = 0.7

    /// Intense — heaviest non-opaque tint (e.g. cream subtext on espresso).
    /// Tokenizes the raw `0.8`.
    static let intense: Double = 0.8

    /// Fully opaque.
    static let full: Double = 1.0

    // MARK: - Redesign ink-opacity ladder (Sept 2026) — 02-TOKENS §2
    //
    // The prototype's actual alphas. NOT symmetric between dark and light
    // grounds: 0.58 cream on espresso clears 6:1, while 0.58 espresso on
    // paper is only 3.98:1, so the light-mode values are deliberately
    // heavier (the `*Light` pair below). See the `faint` name-collision note
    // above `faintPreRedesign` — this `faint` is the NEW redesign value.

    /// Soft — supporting sentence, secondary CTA (on `creamInk`).
    static let soft: Double = 0.66
    /// Faint — labels, footnotes, captions (on `creamInk`). NOT the
    /// pre-redesign `faint` value (0.2) — see `faintPreRedesign`.
    static let faint: Double = 0.58
    /// Statement sub.
    static let statementSub: Double = 0.76
    /// Hairline / divider.
    static let hairline: Double = 0.14
    /// Hairline strong — selector ring, stepper border.
    static let hairlineStrong: Double = 0.30
    /// Cell fill.
    static let cellFill: Double = 0.06
    /// Soft, light-mode pair (on `inkLightMode`).
    static let softLight: Double = 0.70
    /// Faint, light-mode pair (on `inkLightMode`).
    static let faintLight: Double = 0.68

    // MARK: - Redesign button opacities (Sept 2026) — 02-TOKENS §5
    //
    // `light` (0.15) above already matches the Outline (on dark) border alpha
    // — verified 2026-09-02, reused as-is, no new token needed for that row.

    /// Quiet (secondary) button ink alpha — `creamInk @ 0.78`.
    static let quietButtonInk: Double = 0.78
    /// Outline (on paper) button border alpha — `espressoDeep @ 0.14`.
    static let outlineBorderPaper: Double = 0.14

    // MARK: - Home Act I/II/III (Sept 2026, Task 6) — read off `Tithe Commit
    // Flow.dc.html`'s `home` screen state, the source `reference/homeIdle.png`
    // was captured from. Not in 02-TOKENS §2's ladder table.

    /// The "+8h 12m from July" comparison line (`Tithe Commit
    /// Flow.dc.html:84`, `rgba(245,241,234,0.44)`). Does not fit the
    /// existing soft/faint/statementSub ladder rungs (0.66/0.58/0.76) —
    /// named here rather than approximated to the nearest existing rung, so
    /// a diff against the reference is never explained away by a rounded
    /// token.
    static let comparisonLine: Double = 0.44
}

// MARK: - Shadow Tokens

enum TitheShadow {

    /// Subtle lift — cards, input fields.
    static func sm(color: Color = TitheColors.espresso.opacity(0.08)) -> some View {
        EmptyView() // Use via .titheShadow(.sm) modifier below
    }

    /// Pronounced elevation — modals, floating actions.
    static func md(color: Color = TitheColors.espresso.opacity(0.12)) -> some View {
        EmptyView()
    }

    /// Strong shadow — popovers, overlays.
    static func lg(color: Color = TitheColors.espresso.opacity(0.16)) -> some View {
        EmptyView()
    }
}

extension View {
    /// Apply a design-system shadow.
    func titheShadow(_ level: TitheShadowLevel) -> some View {
        switch level {
        case .sm:
            return AnyView(self.shadow(
                color: TitheColors.espresso.opacity(0.08),
                radius: 4, x: 0, y: 2
            ))
        case .md:
            return AnyView(self.shadow(
                color: TitheColors.espresso.opacity(0.12),
                radius: 8, x: 0, y: 4
            ))
        case .lg:
            return AnyView(self.shadow(
                color: TitheColors.espresso.opacity(0.16),
                radius: 16, x: 0, y: 8
            ))
        case .none:
            return AnyView(self)
        }
    }
}

enum TitheShadowLevel {
    case none, sm, md, lg
}

// MARK: - Layout Constants

enum TitheLayout {
    /// Apple HIG minimum tap target. All interactive elements must meet this.
    /// Matches 02-TOKENS §4's "Min tap target 44" row — verified 2026-09-02,
    /// no change needed.
    static let minTapTarget: CGFloat = 44

    /// Hairline stroke for card borders and dividers. Tokenizes the 0.5 the
    /// Community surfaces already draw inline; new code uses this token
    /// (existing 0.5 call sites migrate opportunistically, not in bulk).
    static let hairline: CGFloat = 0.5

    /// Standard hairline width (02-TOKENS.md §5.4, 2026-09-18) — the border/
    /// divider width primitive.
    static let hairlineWidth: CGFloat = 1

    // MARK: - Redesign layout constants (Sept 2026) — 02-TOKENS §4

    /// CTA height.
    static let ctaHeight: CGFloat = 58
    /// Amount stepper height. Sanctioned exception: steppers are 52pt
    /// OUTLINE buttons, not 58pt filled pills — do not "fix" to `ctaHeight`.
    static let stepperHeight: CGFloat = 52
    /// Rating pill height.
    static let pillHeight: CGFloat = 40
    /// Content top inset — default screens.
    static let contentTopDefault: CGFloat = 124
    /// Content top inset — centered layout.
    static let contentTopCentered: CGFloat = 142
    /// Content top inset — low (bottom-anchored) layout.
    static let contentTopLow: CGFloat = 583
    /// Shield panel CTA width. Sanctioned exception: 272pt wide, NOT full
    /// width like every other CTA — do not "fix" to fill the gutter.
    static let shieldCTAWidth: CGFloat = 272

    /// Dial diameter on the Shield panel — `06-session-loop.md` §`shield`
    /// ("Dial: 296 x 296") and `Tithe Commit Flow.dc.html:216`
    /// (`width:296px;height:296px`).
    static let shieldDialSize: CGFloat = 296
    /// Tick count on that dial — `Tithe Commit Flow.dc.html:495` (`for (let
    /// i = 0; i < 60; i++)`), 6 degrees apart.
    static let shieldDialTickCount: Int = 60
}

// MARK: - TitheMeasure — CSS `ch` units resolved against the real font metrics
//
// Several prototype elements set their measure in `ch` rather than points
// (`Tithe Commit Flow.dc.html:279`'s `max-width:34ch` on `obPending`'s note is
// the first one this program hit). A `ch` is the advance width of the digit
// "0" in the element's OWN font at its OWN size, so it is not a transcribable
// pt constant — fix6-geometry-report.md §"Two further divergences" declined to
// guess at it for exactly that reason and reported it open.
//
// This resolves it properly: measure the glyph at runtime from the shipped
// font file, so the value is correct by construction on any face/size pair and
// stays correct if a face is ever re-cut. It lives here (not at the call site)
// because `TitheTypography.Face.*` are the only sanctioned font-name strings in
// the codebase — a screen file must never name a PostScript face itself.
//
// Measured value for the first call site, recorded so a reviewer can check the
// arithmetic without running anything: `NeueHaasDisplay-Roman` at 16pt has a
// "0" advance of **9.92pt** (CoreText `CTFontGetAdvancesForGlyphs`, horizontal,
// on `Tithe/Fonts/NeueHaasDisplayRoman.ttf`), so 34ch = **337.28pt**. That is
// 37.28pt wider than the literal `300` it replaces, and it fits inside
// `obPending`'s own 350pt content width (402 frame - 2 x 26pt gutter).
enum TitheMeasure {

    /// Width of `count` `ch` units for `face` at `size`, in points.
    /// Falls back to the system font at the same size when the custom face is
    /// unavailable (a font-registration failure must not collapse a measure to
    /// zero and make text render one word per line).
    static func ch(_ count: CGFloat, face: String, size: CGFloat) -> CGFloat {
        count * zeroAdvance(face: face, size: size)
    }

    /// The `1ch` unit itself — the "0" advance for `face` at `size`.
    static func zeroAdvance(face: String, size: CGFloat) -> CGFloat {
        let font = UIFont(name: face, size: size) ?? UIFont.systemFont(ofSize: size)
        return ("0" as NSString).size(withAttributes: [.font: font]).width
    }
}

// MARK: - TitheSubMeasure — the shell's own `max-width` on the supporting sentence
//
// `Tithe Prototype.dc.html:869` gives EVERY shell sub a measure:
//
//     subMeasure: stmt ? '30ch' : (centeredFlow ? '28ch' : '33ch')
//
// applied at `:133` as `max-width:{{ subMeasure }}` on the sub element, which
// is Roman **19pt** (`:133`'s own `font-size:19px`). Several screens carried no
// measure at all, so their subs could wrap differently from the reference —
// `lineheight-round-report.md` §Concerns 3 named this the round's top
// follow-up. Wired here (Phase 7 Task 0b) rather than as a literal pt constant
// per screen, because a `ch` is the "0" advance of the element's OWN font at
// its OWN size and is therefore not transcribable — `TitheMeasure` above
// resolves it from the shipped face.
//
// WHICH BRANCH A SCREEN GETS IS DERIVED, NOT CHOSEN. `stmt` is
// `!!d.statement || (dark && !hasBlock && !!d.headline)` (`:754`) — a screen
// with no `statement` key can still BE a statement screen — and `centeredFlow`
// is the literal ten-node array at `:748`. Each call site cites the derivation
// it read, not the flag it assumed; getting that backwards is exactly the
// error `lineheight-round-report.md` §PART A caught on two other screens.
//
// MEASURED, so a reader can check whether a given branch actually binds:
// `NeueHaasDisplay-Roman` at 19pt has a "0" advance of ~11.8pt, so
// 30ch ~ 353pt, 28ch ~ 330pt, 33ch ~ 389pt. A dense (24pt gutter) screen's
// content column is 402 - 48 = 354pt and a standard (34pt) one is 334pt — so
// `.centered` bites everywhere, `.statement` is at or just past the column edge,
// and `.standard` is wider than either column and is inert by construction. It
// is applied anyway, at every site the markup applies it: the shell's rule is
// the ground truth, and a measure that happens to be inert today is not a
// licence to omit it.
enum TitheSubMeasure {
    /// `stmt` true — 30ch.
    case statement
    /// `stmt` false and the node is in `:748`'s `centeredFlow` array — 28ch.
    case centered
    /// `stmt` false, not centered — 33ch.
    case standard

    /// The `ch` count the markup declares for this branch.
    var characters: CGFloat {
        switch self {
        case .statement: return 30
        case .centered: return 28
        case .standard: return 33
        }
    }

    /// The sub's own face and size — `Tithe Prototype.dc.html:133`,
    /// `font-family: 'Neue Haas Grotesk Display Pro' … font-weight:400;
    /// font-size:19px`, i.e. `TitheTypography.subLarge`'s Roman 19.
    static let face = TitheTypography.Face.roman
    static let size: CGFloat = 19

    /// The measure in points, resolved against the shipped face.
    var points: CGFloat {
        TitheMeasure.ch(characters, face: Self.face, size: Self.size)
    }
}

// MARK: - Redesign button motion (Sept 2026) — 02-TOKENS §5
//
// "Press: brightness(0.96) and a 1pt settle." Named constants for Task 3's
// primitives (TithePillButton etc.) to consume instead of hand-rolled
// literals. This enum holds motion values only; the fill/ink/border pairs
// per button style resolve to existing color + `TitheOpacity` tokens
// (`skye`/`espressoDeep`/`creamInk`/`rouge`, `TitheOpacity.quietButtonInk`,
// `.light`, `.outlineBorderPaper`) rather than a parallel token set.
enum TitheButtonMotion {
    /// Press-state brightness multiplier, passed to SwiftUI's
    /// `.brightness()` — the doc's "brightness(0.96)".
    static let pressBrightness: Double = 0.96
    /// Press-state vertical settle, in points — the doc's "a 1pt settle".
    static let pressSettle: CGFloat = 1
}

// MARK: - Accessibility

/// Centralized VoiceOver vocabulary — programmatic announcements route through
/// one seam (mirrors TitheHaptics: one place, deliberate voice). Use for state
/// changes that have no focusable element to carry them: toasts, interstitials,
/// async completions. Watch note: TitheWatchApp cannot compile this file (UIKit
/// import), so the wrist calls AccessibilityNotification directly.
enum TitheAccessibility {

    /// Posts a VoiceOver announcement. Harmless when VoiceOver is off — the
    /// system drops announcements with no assistive tech listening. Keep
    /// messages in the witness register: short, factual, already-shipped copy
    /// where one exists (e.g. the toast's own label).
    static func announce(_ message: String) {
        AccessibilityNotification.Announcement(message).post()
    }

    /// Auto-dismiss beats multiply by this when VoiceOver is running, so a
    /// spoken announcement finishes before its surface disappears out from
    /// under the member (2026-07-08 a11y batch, item 9).
    static let voiceOverDwellMultiplier: Double = 2
}

// MARK: - Text-size ceiling

extension View {
    /// The founder's text-size ceiling (ruling 2026-09-19: "i want to cap text at 100%").
    /// Presented content (sheets, full-screen covers) does not inherit the root's
    /// environment cap, so every presenter's content applies it too.
    func titheTypeCeiling() -> some View { dynamicTypeSize(...DynamicTypeSize.large) }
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
                .font(.custom("RomeluVomelu-Regular", size: size, relativeTo: .largeTitle))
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
            .animation(TitheAnimation.quick, value: configuration.isPressed)
    }
}
