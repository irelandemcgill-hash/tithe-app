import SwiftUI

// MARK: - TitheHeroFigure
//
// Redesign primitive #3 (`_claude_code/03-PRIMITIVES.md` §3). The dominant
// number on a screen — `2h 30m`, `$25`, `42h 18m`, `7,000`. Never wraps;
// shrinks to 0.85 minimum scale factor instead.
struct TitheHeroFigure: View {

    enum Variant {
        /// `heroFigure` (68pt, tracking −3.06) — the default figure/carried hero.
        case figure
        /// `clockFigure` (76pt, tracking −3.42) — remaining time.
        case clock
        /// `amountFigure` (88pt, tracking −3.96) — the amount picker.
        case amount
        /// `recordFigure` (54pt, tracking −2.43) — the record-sheet figure
        /// (`homeIdle`'s "42h 18m", Clarity's "312h 40m"). Added Task 6:
        /// 03-PRIMITIVES §3 names `homeIdle`'s reclaimed figure as this
        /// primitive's job but did not enumerate a 54pt variant — the
        /// missing parameter this doc's own guidance says to add.
        case record
    }

    /// Micro label sits BELOW the figure with a 10pt gap on decision screens,
    /// ABOVE it on record screens (`homeIdle` has the figure over
    /// "RECLAIMED THIS MONTH").
    enum LabelPosition {
        case above, below
    }

    let value: String
    var label: String?
    var variant: Variant = .figure
    var labelPosition: LabelPosition = .below
    var ink: Color = TitheColors.creamInk
    /// Tone the label renders at. Default `.soft` per the original spec;
    /// `homeIdle`'s record-sheet figure ("RECLAIMED THIS MONTH") overrides
    /// to `.half` — see `TitheMicroLabel.Tone.half`'s doc comment.
    var labelTone: TitheMicroLabel.Tone = .soft
    /// Gap between the figure and its label. Default is the spec's 10pt
    /// (`Metrics.labelGap`); `homeIdle`'s record sheet overrides to 6pt to
    /// match `Tithe Commit Flow.dc.html:81`'s `gap:6px` exactly (added
    /// Task 6 — an "add the parameter" case per 03-PRIMITIVES' own guidance,
    /// not a hand-rolled bypass of the primitive).
    var labelGap: CGFloat = Metrics.labelGap

    init(
        _ value: String,
        label: String? = nil,
        variant: Variant = .figure,
        labelPosition: LabelPosition = .below,
        ink: Color = TitheColors.creamInk,
        labelTone: TitheMicroLabel.Tone = .soft,
        labelGap: CGFloat = Metrics.labelGap
    ) {
        self.value = value
        self.label = label
        self.variant = variant
        self.labelPosition = labelPosition
        self.ink = ink
        self.labelTone = labelTone
        self.labelGap = labelGap
    }

    var body: some View {
        VStack(spacing: labelGap) {
            if labelPosition == .above, let label {
                TitheMicroLabel(label, tone: labelTone, ink: ink)
            }
            Text(value)
                .font(Metrics.font(for: variant))
                .tracking(Metrics.tracking(for: variant))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(Metrics.minimumScaleFactor)
                .lineSpacing(0) // figures are single-line; 0.92 line-height is a no-op here
                .foregroundStyle(ink)
            if labelPosition == .below, let label {
                TitheMicroLabel(label, tone: labelTone, ink: ink)
            }
        }
    }

    // MARK: - Metrics
    enum Metrics {
        /// "10pt gap" between figure and label.
        static let labelGap: CGFloat = 10
        /// "shrink to 0.85 minimum scale factor rather than wrapping."
        static let minimumScaleFactor: CGFloat = 0.85
        /// Declared line height multiple (0.92) from the token table — noted
        /// for callers composing multi-line layouts around this primitive;
        /// the figure text itself is always single-line.
        static let lineHeightMultiple: CGFloat = 0.92

        static func font(for variant: Variant) -> Font {
            switch variant {
            case .figure: return TitheTypography.heroFigure
            case .clock: return TitheTypography.clockFigure
            case .amount: return TitheTypography.amountFigure
            case .record: return TitheTypography.recordFigure
            }
        }

        static func tracking(for variant: Variant) -> CGFloat {
            switch variant {
            case .figure: return TitheTypography.RedesignTracking.heroFigure
            case .clock: return TitheTypography.RedesignTracking.clockFigure
            case .amount: return TitheTypography.RedesignTracking.amountFigure
            case .record: return TitheTypography.RedesignTracking.recordFigure
            }
        }
    }
}

#Preview("Dark") {
    VStack(spacing: 40) {
        TitheHeroFigure("2h 30m", label: "STILL YOURS")
        TitheHeroFigure("42h 18m", label: "RECLAIMED THIS MONTH", variant: .clock, labelPosition: .above)
        TitheHeroFigure("$25", label: "AMOUNT", variant: .amount)
    }
    .padding(24)
    .background(TitheColors.ground)
}
