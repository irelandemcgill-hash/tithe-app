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
    static let cream = Color(hex: "FFF6D0")
    static let warmWhite = Color(hex: "FFFAF5")      // lightest — dark mode text

    // Espresso — dark backgrounds, light mode text.
    static let espresso = Color(hex: "2A2025")
    static let espressoDeep = Color(hex: "1E1515")   // deepest dark bg

    // Neutrals
    static let stone = Color(hex: "8E8B87")          // warm gray — secondary text
    static let parchment = Color(hex: "D8D0C4")      // light borders

    // Extended Palette (derived, documented for semantic token backing)
    static let creamDark = Color(hex: "F1F1EB")      // cream variant — light mode surface
    static let espressoMid = Color(hex: "2D2824")     // espresso variant — dark mode surface
    static let espressoDeepest = Color(hex: "151210") // deepest — immersive session bg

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
                ? UIColor(Color(hex: "1E1515"))   // espressoDeep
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
    /// Lighter wash ground — Act 3 (Your Tithe onward). The ground shift marks the act change.
    static let suedeWash = Color(hex: "D6E5F2")
    /// Deep slate-blue. CTA fill for low-stakes forward motion ("denim" in the design file).
    /// WCAG: design value #5C82A6 gave 3.61:1 with the bone label (fails AA for the
    /// 14.5pt CTA text); darkened ×0.85 to 4.76:1 while staying in family.
    static let denim = Color(hex: "4E6E8D")
    /// Near-white bone. Label color on denim/rouge CTAs; CTA fill on the stake screen.
    static let bone = Color(hex: "F4F2EC")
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

    // Body — Inter Regular (interface font, 18pt optical cut).
    static let bodyLarge = Font.custom(Face.roman, size: 18, relativeTo: .body)
    static let bodyMedium = Font.custom(Face.roman, size: 16, relativeTo: .body)
    static let bodySmall = Font.custom(Face.roman, size: 16, relativeTo: .subheadline)  // 16 = brand body minimum
    static let bodyXSmall = Font.custom(Face.roman, size: 14, relativeTo: .footnote)

    // Labels + Captions — Inter Regular.
    static let labelLarge = Font.custom(Face.roman, size: 17, relativeTo: .callout)
    static let labelMedium = Font.custom(Face.roman, size: 15, relativeTo: .subheadline)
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
    /// Your Tithe terms — Figtree SemiBold 24/1.34 (600; design says 600 = existing SemiBold).
    static let suedeYourTitheTerms = Font.custom(Face.bold, size: 24, relativeTo: .title2)
    /// Your Tithe close line — 26 ExtraBold.
    static let suedeYourTitheClose = Font.custom(Face.bold, size: 26, relativeTo: .title2)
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
    /// strings, not `Font`) is `TitheTabsTheme.tabLabelUIFont`, built from the
    /// same `Face.medium` and the same `TitheTabsTheme.TabBar.labelSize`.
    static let tabLabel = Font.custom(Face.medium, size: 12, relativeTo: .caption)

    /// Tracking (pt) for `tabLabel` — the comp's 0.06em × 12px.
    /// Mirrors `TitheTabsTheme.TabBar.labelKern`, which is what actually reaches
    /// the shipped bar; this is for any SwiftUI rendering of the same role.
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
        ("suedeTitleEmphatic", suedeTitleEmphatic), ("suedeYourTitheTerms", suedeYourTitheTerms),
        ("suedeYourTitheClose", suedeYourTitheClose), ("suedeStatHero", suedeStatHero),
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
    static let ground = Color(hex: "1A1211")
    /// Card / tile surface, one step up from `ground`.
    static let tile = Color(hex: "241A18")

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
    static let ink62 = ink.opacity(0.62)

    /// Hairline borders and dividers — ink at 15%. Its own named rung (not
    /// one of the four ladder steps above) built the same way.
    static let hairline = ink.opacity(0.15)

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

    /// `title34`-sized BOLD statement headline — 34pt (Task 18(c), dated
    /// scope addition 2026-09-01, from Task 16's review; two more consumers
    /// added in the Task 18 review fix round, same day). Every consumer is
    /// verified PER-CONSUMER against its own node before retargeting —
    /// the same discipline `ctaLabel15`/`ctaLabel17`'s split takes below,
    /// and for the same reason (bolding a call site this task never
    /// checked would repeat the exact mistake the §L.1 border ruling made).
    /// FOUR consumers today:
    ///
    /// `Screen13_Paywall.contentColumn` (`title34` originally): verified
    /// `700` directly against its own node (`node-paywall.html`
    /// `data-dc-tpl="79"`, `font-weight:700;font-size:34px` — the same node
    /// this screen's Task 16 rebuild already reads its headline copy and
    /// `Tracking.paywallHeadline34` from).
    ///
    /// `CommitReviewView.contentColumn` (`title34` originally): verified
    /// `700` against its own governing artifact, `Tithe Commit Flow.dc.html`
    /// 's `isReview` branch (the same file `factValue19`'s doc comment
    /// already cites for this screen's `reviewCells` styling) —
    /// `font-weight:700` on that branch's headline div, consistent across
    /// the 2026-08-28/-30/-31 drops. That branch's headline TEXT ("Two
    /// hours. Reclaim them.", rendered ALL-CAPS via that div's own
    /// `text-transform:uppercase`) and size (30px) differ from what ships
    /// (`CopyBank.CommitReview.headline` = "Your Tithe", sentence case,
    /// rendered at 34pt) — a pre-existing content/size/case divergence this
    /// task does not touch (out of scope: Task 18 corrects WEIGHT, not
    /// copy, size, or case) — but the WEIGHT signal itself (bold, not
    /// regular) is the one this token exists to fix, and it is unambiguous
    /// across every drop.
    ///
    /// `EarlyExitDecisionView.headlineText` and `ExitConfirmView
    /// .headlineText` (`statement38` originally — added in the Task 18
    /// review fix round, Finding 1, 2026-09-01): both verified `700` at
    /// 34pt directly against their own nodes (`node-exitPending.html`/
    /// `node-exitConfirm.html`, both `data-dc-tpl="79"`,
    /// `font-weight:700;font-size:34px;letter-spacing:-0.03em`) — the
    /// identical weight-and-size defect Task 18(a) found and fixed for
    /// sessionComplete's headline, surfaced by the review's spot-check of
    /// `statement38`'s two REAL direct consumers (see that token's own
    /// corrected doc comment for the topology this superseded).
    ///
    /// No paired `Tracking` constant on the Font itself: like `title34`
    /// itself, this token carries no built-in tracking — each call site
    /// applies its own named constant (`Tracking.paywallHeadline34`,
    /// `Tracking.exitPendingHeadline34`, `Tracking.exitConfirmHeadline34`)
    /// or stays untracked (`CommitReviewView`, unchanged from before this
    /// token existed).
    static let title34Bold = Font.custom("HelveticaNeue-Bold", size: 34, relativeTo: .title)

    /// The app-selection confirmation's terminal word ("Set.", Onboarding
    /// Redesign Task 8) — 52pt BOLD, `HelveticaNeue-Bold` (this dark
    /// scale's bold weight — the same face `title27`/`title29`/
    /// `pathCellName22` already use, per CL-2's "one dark type scale"
    /// rule). That confirmation beat is the shipped app's own copy
    /// (flagged CMO, not the 'appSelection' node's own grammar — the
    /// prototype's case carries no second screen at all), so this role
    /// exists to keep `Screen8_AppSelection` off the Handoff ramp's
    /// `AppFont.blackFace`/Neue Haas family it inherited before this
    /// task's TitheDark/TitheType restyle, not because any comp measures a
    /// 52pt bold word.
    static let terminalWord52 = Font.custom("HelveticaNeue-Bold", size: 52, relativeTo: .largeTitle)

    /// Regular-weight statement headline — 38pt. CORRECTED 2026-09-01 (Task
    /// 18 review, Finding 1): this comment previously read "The single
    /// weighted consequence line (commitUnlock/exitPending)" — both halves
    /// were wrong. `CommitUnlockView` never consumed this token (its
    /// headline renders `title27`, `CommitUnlockView.swift:140`); the claim
    /// was inherited verbatim from this exact stale comment rather than
    /// re-verified. `exitPending`/`ExitConfirmView` WERE real direct
    /// consumers until this same fix round retargeted both to
    /// `title34Bold` (see that token's doc comment) after their own nodes
    /// turned up the identical weight/size defect Task 18(a) found for
    /// sessionComplete. The real remaining consumer, after that retarget,
    /// is `StatementHeadline` (`StatementScreen.swift`) — a SHARED
    /// component fanning out to 11+ onboarding-statement screens (Thesis,
    /// Problem, Tagline, HowItWorks, PathConcrete, the fork, AppSelection,
    /// AuditFlowView, Celebration, ReAuthorizationModalView). None of that
    /// fan-out is verified against its own node by Task 18 or this fix
    /// round — deliberately out of scope (per the controller's explicit
    /// instruction: no blanket `statement38`/`StatementHeadline` change
    /// here); a broader statement38-vs-nodes audit is the re-gate walk's
    /// job, tracked in the ledger.
    static let statement38 = Font.custom(Face.regular, size: 38, relativeTo: .largeTitle)

    /// sessionComplete's own headline (Task 11, spec §4.8) — 38pt BOLD.
    /// Task 18(a) verification pass (2026-09-01): reading `node-
    /// sessionComplete.html` directly (`data-dc-tpl="77"`) against the
    /// shipped screen turned up a build gap the automated delta report never
    /// flagged — the node draws this headline at `font-weight:700`, not the
    /// `statement38` `Face.regular` it shipped with. Its own role rather
    /// than redefining `statement38` in place: that token's real remaining
    /// consumer set — `StatementHeadline`'s 11+-screen fan-out (see
    /// `statement38`'s own doc comment, corrected 2026-09-01 for the exact
    /// topology) — is NOT verified against its own nodes by this task, so
    /// bolding `statement38` itself would risk silently bolding a screen
    /// this task never checked — the identical mistake the §L.1 border
    /// ruling warns against for `ctaLabel15`.
    static let sessionCompleteHeadline38 = Font.custom("HelveticaNeue-Bold", size: 38, relativeTo: .largeTitle)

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

    /// Filled-PRIMARY-PILL CTA label (Task 18(b), §L.1/§L.2 correction,
    /// 2026-09-01) — 17pt BOLD, `letter-spacing:0.02em`
    /// (`Tracking.ctaLabel17` below), the "All Flows" drop's own uniform
    /// primary-pill grammar (`data-dc-tpl="261"`/"253", `font-weight:700;
    /// font-size:17px;letter-spacing:0.02em`, verified across every node
    /// this task retargets a consumer against). `Face` carries no bold
    /// alias in this scale (see `Face` above), so this is a literal-string
    /// bold `Font.custom`, the same convention `title27`/`title29`/
    /// `terminalWord52` already use.
    ///
    /// NOT a redefinition of `ctaLabel15` in place — `ctaLabel15` is
    /// overloaded across two roles (7 primary-filled-pill call sites, 3
    /// quiet-secondary-text-button call sites reusing the same token purely
    /// for size convenience: `CommitUnlockView.endNowCTA`,
    /// `ActiveSessionView.unlockOptions`, `ExitConfirmView.goBackCTA`), and
    /// the node's own quiet secondary actions render smaller and unbolded
    /// (e.g. `node-linkChecking.html`'s "I'll do this later",
    /// `data-dc-tpl="263"`, 16px/regular/untracked). Redefining `ctaLabel15`
    /// itself would have silently bolded those three secondary buttons too
    /// — the §L.1 border ruling's "TABS inherits by merge order" framing
    /// assumed a single-role token and is corrected here (§L.2 item 2):
    /// primary and secondary stay two separate tokens, and a screen adopts
    /// `ctaLabel17` only by an explicit retarget at its own call site.
    static let ctaLabel17 = Font.custom("HelveticaNeue-Bold", size: 17, relativeTo: .subheadline)

    /// commitReview's FactCell value line (spec §4.3, fix wave 2026-08-30) —
    /// 19pt MEDIUM weight, the v2 node's own `font-weight:500;font-size:
    /// 19px;letter-spacing:-0.02em` (`Tithe Commit Flow.dc.html`'s
    /// `isReview` branch, `reviewCells` row). Replaces an earlier `title32`
    /// (32pt) guess at this call site that rendered the triplet as three
    /// oversized, chunky tiles instead of the comp's measured, compact
    /// decision layout — see `factValue19`'s only call site,
    /// `FactCell` in `CoreLoopControls.swift`.
    static let factValue19 = Font.custom(Face.medium, size: 19, relativeTo: .body)

    /// The fork's path-cell name (Onboarding Redesign Task 6, OB-3) — 22pt
    /// BOLD, the node's own `font-weight:700;font-size:22px;letter-spacing:
    /// -0.02em` (`Tithe Prototype.dc.html`'s `fork` node, `pathCells` block —
    /// shared by both the selected and unselected cell states, only the ink
    /// color differs per state). Its own role rather than folding into
    /// `title27`/`title29`: this dark scale's other 20s-tier bold roles both
    /// carry POSITIVE tracking (+0.01em); the comp's own cell-name tracking
    /// is NEGATIVE (`Tracking.pathCellName22` below), so sharing either
    /// existing role would silently flip that sign for whichever screen
    /// reuses it next.
    static let pathCellName22 = Font.custom("HelveticaNeue-Bold", size: 22, relativeTo: .title3)

    /// The fork's SELECTED path-cell line (Onboarding Redesign Task 6,
    /// OB-3) — 14pt regular, the node's own selected-state `pathCells` style
    /// (no explicit weight/tracking in the comp, so both default). Its own
    /// role rather than reusing `fineprint14` (already scoped to ONE named
    /// line elsewhere, per this dark scale's per-usage convention —
    /// `small16`'s own doc comment states the same reasoning for a
    /// size-coincidence with `small15`).
    static let pathCellLineSelected14 = Font.custom(Face.regular, size: 14, relativeTo: .footnote)

    /// The paywall's plan-card name ("Annual"/"Monthly", Onboarding Redesign
    /// Task 16, §L.1, `node-paywall.html` `data-dc-tpl="222"`) — 18pt MEDIUM,
    /// the node's own `font-weight:500;font-size:18px`. No letter-spacing in
    /// the node for this role, so no paired `Tracking` constant (same
    /// no-tracking posture `title34` already takes at its own call site,
    /// `CommitReviewView.contentColumn`).
    static let planName18 = Font.custom(Face.medium, size: 18, relativeTo: .body)

    /// The paywall's plan-card detail/subtext line ("$6.67 a month, billed
    /// yearly" / "Billed every month", Task 16, `data-dc-tpl="223"`) — 14pt
    /// regular, the node's own `font-size:14px` on its body font stack. Its
    /// own role rather than `fineprint14` (already the named compliance
    /// fine-print role, see that token's own doc comment) or
    /// `pathCellLineSelected14` (a different screen's own named 14pt role) —
    /// this dark scale's per-usage convention names each distinct role even
    /// at a size coincidence, per `small16`'s own doc comment.
    static let planDetail14 = Font.custom(Face.regular, size: 14, relativeTo: .footnote)

    /// The paywall's plan-card price figure ("$79.99"/"$9.99", Task 16,
    /// `data-dc-tpl="224"`) — 26pt BOLD, the node's own
    /// `font-weight:700;font-size:26px;letter-spacing:-0.026em`. Its own
    /// role for the same reason `title27`/`title29`/`pathCellName22` are
    /// their own roles: a fresh size/weight/tracking triple in this scale's
    /// bold family. Apply `.monospacedDigit()` at the call site (live
    /// StoreKit `displayPrice` text, spec/task hard constraint: never a
    /// hardcoded price literal).
    static let planPrice26 = Font.custom("HelveticaNeue-Bold", size: 26, relativeTo: .title3)

    /// The audit's hairline checklist row name (Onboarding Redesign Task 7,
    /// spec §3 auditPlatforms/auditCommitments-now-WANTS) — 19pt MEDIUM,
    /// the node's own `font-weight:500;font-size:19px;letter-spacing:
    /// -0.015em` (`Tithe Prototype.dc.html`'s shared `hasChoices` row
    /// markup, used by both the platform list and the WANTS list — neither
    /// carries a per-choice line, so both fall to this same hairline-row
    /// treatment rather than the `blocks` card grammar, which needs
    /// `hasLine` on every choice and caps at 3 items). Distinct from
    /// `factValue19` (also 19pt medium, but −0.02em tracking and a
    /// different role, per that token's own doc comment on why sharing a
    /// near-match silently drifts a screen off its locked comp value).
    static let choiceRowName19 = Font.custom(Face.medium, size: 19, relativeTo: .body)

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
        /// Tracking (pt) for `ctaLabel17` (Task 18(b), §L.1/§L.2) — 0.02em ×
        /// 17pt, the "All Flows" drop's own primary-pill
        /// `letter-spacing:0.02em`.
        static let ctaLabel17: CGFloat = 0.02 * 17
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
        /// Tracking (pt) for `sessionCompleteHeadline38` — −0.038em × 38pt.
        /// CORRECTED 2026-09-01 (Task 18(a) verification pass) from the
        /// original −0.036em: reading `node-sessionComplete.html` directly
        /// (`data-dc-tpl="77"`, `letter-spacing:-0.038em`) against the
        /// shipped spec §4.8 value found the two off by 0.002em — a build
        /// gap the automated delta report did not flag (see this token's
        /// paired Font doc comment above for the weight half of the same
        /// finding).
        static let sessionCompleteHeadline38: CGFloat = -0.038 * 38
        /// Tracking (pt) for `pathCellName22` (Onboarding Redesign Task 6,
        /// OB-3) — −0.02em × 22pt, the fork node's own `pathCells` name
        /// style.
        static let pathCellName22: CGFloat = -0.02 * 22
        /// Tracking (pt) for `choiceRowName19` (Onboarding Redesign Task 7)
        /// — −0.015em × 19pt, the node's own hairline-row name style.
        static let choiceRowName19: CGFloat = -0.015 * 19
        /// Tracking (pt) for `title34` reused as the paywall headline
        /// (Onboarding Redesign Task 16, §L.1, `node-paywall.html`
        /// `data-dc-tpl="79"`) — −0.03em × 34pt, the node's own
        /// `letter-spacing:-0.03em`. Distinct from `title34`'s other call
        /// site (`CommitReviewView`, centered, no explicit tracking) —
        /// same "own tracking constant per reused-token call site"
        /// convention as `commitUnlockHeadline27`/`sessionCompleteHeadline38`.
        static let paywallHeadline34: CGFloat = -0.03 * 34
        /// Tracking (pt) for `planPrice26` (Task 16) — −0.026em × 26pt, the
        /// node's own `letter-spacing:-0.026em` on the plan-card price.
        static let planPrice26: CGFloat = -0.026 * 26
        /// Tracking (pt) for `title34Bold` reused as exitPending's headline
        /// (Task 18 review fix round, 2026-09-01) — −0.03em × 34pt, the
        /// node's own `letter-spacing:-0.03em` (`node-exitPending.html`
        /// `data-dc-tpl="79"`). Same numeric value as `paywallHeadline34`
        /// by coincidence of the node's own grammar, but its own named
        /// constant per this dark scale's "own tracking constant per
        /// reused-token call site" convention — see that token's doc
        /// comment.
        static let exitPendingHeadline34: CGFloat = -0.03 * 34
        /// Tracking (pt) for `title34Bold` reused as exitConfirm's headline
        /// (Task 18 review fix round, 2026-09-01) — −0.03em × 34pt, the
        /// node's own `letter-spacing:-0.03em` (`node-exitConfirm.html`
        /// `data-dc-tpl="79"`). Same reasoning as `exitPendingHeadline34`.
        static let exitConfirmHeadline34: CGFloat = -0.03 * 34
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
    @ViewBuilder
    func showThirds() -> some View {
        #if DEBUG
        self.modifier(ThirdsOverlay())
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
    static let card: CGFloat = 16
    /// Emphasized card radius for the recommended/selected card in a set
    /// (e.g. the recommended paywall plan). Replaces raw `18`.
    static let cardEmphasis: CGFloat = 18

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

    /// Faint but present — subtle fills/overlays that need more body than
    /// `light`. Tokenizes the raw `0.2` that recurred across views.
    static let faint: Double = 0.2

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
    static let minTapTarget: CGFloat = 44

    /// Hairline stroke for card borders and dividers. Tokenizes the 0.5 the
    /// Community surfaces already draw inline; new code uses this token
    /// (existing 0.5 call sites migrate opportunistically, not in bulk).
    static let hairline: CGFloat = 0.5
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
