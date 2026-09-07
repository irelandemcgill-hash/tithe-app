import SwiftUI

// MARK: - TitheMicroLabel
//
// Redesign primitive #4 (`_claude_code/03-PRIMITIVES.md` §4). FuturaCyrillicBook
// 11pt uppercase, tracking 0.22em (eyebrows, figure labels, terms keys). The
// 12pt / 0.16em variant is used only for record-cell trailing values. This is
// the ONLY uppercase text in the app in the Tithe TYPE VOICE —
// `.textCase(.uppercase)` in the ramp lives here and
// nowhere else.
struct TitheMicroLabel: View {

    /// `.label` — Futura 11pt / 0.22em (eyebrows, figure labels, terms keys).
    /// `.value` — Futura 12pt / 0.16em, record-cell trailing values only.
    ///
    /// 2026-09-03 (Phase 8) — two NEUE HAAS MEDIUM variants, and a dated
    /// narrowing of this file's own header claim.
    ///
    /// The header says the tracked-caps micro label is Futura, full stop. On
    /// the Tabs surfaces (`Tithe Tabs.dc.html`) that holds for exactly two
    /// elements, both of which name the face explicitly: the Clarity lens
    /// chips (`:497`) and the week-bar day letters (`:510`). Eleven other
    /// tracked-caps elements on those same surfaces name NO family and inherit
    /// the frame root's Neue Haas (`:31`) — the agenda day label, SHIELDED,
    /// RULES, AUGUST / ALL TIME, WHERE IT WENT, HISTORY, a history row's
    /// state, RECLAIMED DAYS, THIS WEEK, a feed item's member name, SHARE.
    /// A 4x crop of `reference/clarNormal.png` shows the two faces stacked one
    /// above the other, so this is visible in the picture and not only in the
    /// markup. Full citation list on `TitheTypography.LineBox.tabEyebrow`.
    ///
    /// `.surfaceEyebrow` — Medium 11pt / 0.22em.
    /// `.surfaceValue` — Medium 12pt / 0.16em.
    ///
    /// The header's OTHER claim — that `.textCase(.uppercase)` lives here and
    /// nowhere else — is unaffected by THIS change: these are still uppercase,
    /// still here.
    ///
    /// 2026-09-07 DATED CORRECTION (M-3, whole-branch review): that claim was
    /// NEVER TRUE as an absolute. Seven other sites apply
    /// `.textCase(.uppercase)` — `ShieldPhaseScreens.swift`,
    /// `CommitFlowSessionScreens.swift` (x2) and
    /// `SessionLoopContentBlocks.swift` at display weights the markup itself
    /// asks for, `SignInScreen.swift` (x2) at a Medium 13 / 0.16em rung
    /// `02-TOKENS §3` does not carry, and `PermissionsScreen.swift` inside its
    /// mock OS dialog, which is San Francisco and not a Tithe face at all. A
    /// reviewer who trusted this header and grepped only this file would have
    /// missed all seven, which is exactly what happened. The truth is now held
    /// executably, with a reason per site, by
    /// `RedesignDesignLinterTests.testUppercaseIsConfinedToItsAllowList` —
    /// this comment is a pointer to it, not the record itself.
    enum Variant {
        case label, value, surfaceEyebrow, surfaceValue
    }

    /// Ink alpha: `.soft` (0.66) or `.faint` (0.58) per row. Task 6 adds
    /// three more, all reusing already-named `TitheOpacity` rungs rather
    /// than inventing new numbers: `.half` (0.5 — "RECLAIMED THIS MONTH" on
    /// `homeIdle`'s record sheet AND the home-indicator opacity, both
    /// `02-TOKENS §2`'s named "Home indicator" row), `.tabActive` (1.0) and
    /// `.tabInactive` (0.4, `TitheTabBar`'s ground truth — 03-PRIMITIVES'
    /// own prose says the inactive tab label is `.faint` (0.58); the
    /// shipped Commit-Flow markup and `reference/homeIdle.png` use 0.4
    /// instead — reported divergence, ground truth wins).
    ///
    /// 2026-09-03 (phase5-report.md §7.2 / cross-screen-diagnosis.md): adds
    /// `.strongDark` — `homeFailure`'s "NOTHING IS SHIELDED" eyebrow is
    /// `rgba(245,241,234,0.70)` (`Tithe Tabs.dc.html:196`, confirmed by
    /// direct read this session), but the redesign ink-opacity ladder
    /// (`02-TOKENS §2`) only names 0.70 for the LIGHT-ground pair
    /// (`.softLight`, scoped to `inkLightMode` by its own doc comment) —
    /// the nearest dark-ground rung is `.soft` at 0.66, a real 4-point gap.
    /// REPORTED ladder mismatch, not silently resolved: 0.70 on a dark
    /// ground has no §2 name. Rather than mint a new numeric literal, this
    /// reuses `TitheOpacity.strong` (0.70) — a pre-redesign, general-purpose
    /// rung already documented as "near-prominent overlays and high-contrast
    /// subtext on dark surfaces," a semantic match (unlike the mismatched-
    /// scope reuse `TithePlanCard.Metrics.selectedNoteOpacity`'s own comment
    /// warns against — that token was scoped to a different ink).
    /// 2026-09-03 (Phase 6 carry-in, fix6-geometry-report.md §"Two further
    /// divergences" item 1): adds `.flat` — an eyebrow whose ground truth
    /// carries NO alpha at all. `Tithe Commit Flow.dc.html:274` sets
    /// `obPending`'s eyebrow `color:#E3C87E` flat; the build passed `.faint`
    /// (0.58) and measured `rgb(143,124,80)` against the reference's
    /// full-strength `rgb(227,200,126)`. Reuses `TitheOpacity.full` (1.0)
    /// rather than minting a number. Distinct from `.tabActive`, which is
    /// also 1.0 but is scoped by its own doc comment to the tab bar's active
    /// item — a semantic collision, not a shared role, and merging them would
    /// make a tab-bar opacity change silently repaint a gold eyebrow.
    /// 2026-09-03 (Phase 8): adds `.surfaceFaintest` — `THEME.espresso`'s
    /// `inkFaintest: 'rgba(245,241,234,0.62)'` (`Tithe Tabs.dc.html:1021`),
    /// the alpha the Tabs surfaces give a receded tracked-caps value
    /// (a history row's state at `:632`, an unshielded agenda row's at
    /// `:413`). 0.62 has no rung in 02-TOKENS §2's ink ladder at all —
    /// a REPORTED gap, same class as `.strongDark`'s 0.70 above. Unlike that
    /// one there is no pre-existing general-purpose `TitheOpacity` constant at
    /// this value to reuse, so it resolves through `TitheDark.ink62`, which
    /// is `TitheDark`'s own named fourth ladder step for exactly this alpha —
    /// a named rung, not a literal minted here.
    enum Tone {
        case soft, faint, half, tabActive, tabInactive, strongDark, flat
        case surfaceFaintest
        /// Phase 9 — `Tithe Habits.dc.html:394`'s `inkQuiet` (ink @ 0.55), the
        /// tone the proposal row's category eyebrow (`:113`), the custom
        /// screen's "Where it belongs" (`:259`) and every library group
        /// heading (`:322`) are drawn at. 02-TOKENS §2's ladder has no 0.55
        /// rung — a REPORTED gap of the same class as `.surfaceFaintest`'s
        /// 0.62, and resolved the same way, through `TitheDark`'s own named
        /// rung rather than a literal minted here.
        case surfaceQuiet
        /// Phase 10 — `Tithe Tabs.dc.html:1027`'s `futureKicker`
        /// (`rgba(245,241,234,0.56)`), the "YOUR FUTURE" eyebrow on `profile`'s
        /// slate card. Another 02-TOKENS §2 ladder gap of the same class as
        /// `.surfaceFaintest` (0.62) and `.surfaceQuiet` (0.55), resolved the
        /// same way — through a named rung on `TitheDark`, never a literal
        /// minted at a call site.
        case surfaceInsightKicker
    }

    let text: String
    var variant: Variant = .label
    var tone: Tone = .faint
    var ink: Color = TitheColors.creamInk

    init(
        _ text: String,
        variant: Variant = .label,
        tone: Tone = .faint,
        ink: Color = TitheColors.creamInk
    ) {
        self.text = text
        self.variant = variant
        self.tone = tone
        self.ink = ink
    }

    var body: some View {
        Text(text)
            .font(Metrics.font(for: variant))
            .tracking(Metrics.tracking(for: variant))
            .textCase(.uppercase)
            .foregroundStyle(ink.opacity(Metrics.opacity(for: tone)))
            .titheLineBox(Metrics.lineBox(for: variant))
    }

    // MARK: - Metrics
    enum Metrics {
        static func font(for variant: Variant) -> Font {
            switch variant {
            case .label: return TitheTypography.microLabel
            case .value: return TitheTypography.microValue
            case .surfaceEyebrow: return TitheTypography.tabEyebrow
            case .surfaceValue: return TitheTypography.tabLabel
            }
        }

        /// 02-TOKENS §3's Line column for the two Futura micro rungs — both
        /// 1.20 — and, for the two Neue Haas surface rungs, the markup's own
        /// `line-height:1.2` at every one of the eleven sites cited on
        /// `LineBox.tabEyebrow`. All four are 1.20; only the FACE differs, and
        /// that is exactly why they are four cases and not two.
        static func lineBox(for variant: Variant) -> TitheTypography.LineBox {
            switch variant {
            case .label: return .microLabel
            case .value: return .microValue
            case .surfaceEyebrow: return .tabEyebrow
            case .surfaceValue: return .tabLabel
            }
        }

        static func tracking(for variant: Variant) -> CGFloat {
            switch variant {
            case .label: return TitheTypography.RedesignTracking.microLabel
            case .value: return TitheTypography.RedesignTracking.microValue
            case .surfaceEyebrow: return TitheTypography.RedesignTracking.tabEyebrow
            case .surfaceValue: return TitheTypography.RedesignTracking.tabValue
            }
        }

        static func opacity(for tone: Tone) -> Double {
            switch tone {
            case .soft: return TitheOpacity.soft
            case .faint: return TitheOpacity.faint
            case .half: return TitheOpacity.half
            case .tabActive: return TitheOpacity.full
            case .tabInactive: return TitheOpacity.disabled
            case .strongDark: return TitheOpacity.strong
            case .flat: return TitheOpacity.full
            case .surfaceFaintest: return TitheDark.inkFaintestAlpha
            case .surfaceQuiet: return TitheDark.inkQuietAlpha
            case .surfaceInsightKicker: return TitheDark.insightKickerAlpha
            }
        }
    }
}

#Preview("Dark") {
    VStack(alignment: .leading, spacing: 12) {
        TitheMicroLabel("STILL YOURS", tone: .soft)
        TitheMicroLabel("TRANSFER PENDING", tone: .faint)
        TitheMicroLabel("shielded", variant: .value, tone: .faint)
    }
    .padding(24)
    .background(TitheColors.ground)
}
