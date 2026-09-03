import SwiftUI

// MARK: - TitheMicroLabel
//
// Redesign primitive #4 (`_claude_code/03-PRIMITIVES.md` §4). FuturaCyrillicBook
// 11pt uppercase, tracking 0.22em (eyebrows, figure labels, terms keys). The
// 12pt / 0.16em variant is used only for record-cell trailing values. This is
// the ONLY uppercase text in the app — `.textCase(.uppercase)` lives here and
// nowhere else.
struct TitheMicroLabel: View {

    /// `.label` — 11pt / 0.22em (eyebrows, figure labels, terms keys).
    /// `.value` — 12pt / 0.16em, record-cell trailing values only.
    enum Variant {
        case label, value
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
    enum Tone {
        case soft, faint, half, tabActive, tabInactive, strongDark, flat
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
            }
        }

        /// 02-TOKENS §3's Line column for the two micro rungs — both 1.20.
        static func lineBox(for variant: Variant) -> TitheTypography.LineBox {
            switch variant {
            case .label: return .microLabel
            case .value: return .microValue
            }
        }

        static func tracking(for variant: Variant) -> CGFloat {
            switch variant {
            case .label: return TitheTypography.RedesignTracking.microLabel
            case .value: return TitheTypography.RedesignTracking.microValue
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
