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
    enum Tone {
        case soft, faint, half, tabActive, tabInactive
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
    }

    // MARK: - Metrics
    enum Metrics {
        static func font(for variant: Variant) -> Font {
            switch variant {
            case .label: return TitheTypography.microLabel
            case .value: return TitheTypography.microValue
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
