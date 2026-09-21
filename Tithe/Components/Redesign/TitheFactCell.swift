import SwiftUI

// MARK: - TitheFactCell
//
// Redesign primitive #5 (`_claude_code/03-PRIMITIVES.md` §5). The terms/facts
// row: a label and a value, hairline-separated pairs or tile cells. A cell
// with no truthful value is NOT rendered — no "—", no "$0", no "N/A".
struct TitheFactCell: View {

    /// Tile (default on dark) — filled surface, radius `TitheRadius.card`.
    /// Hairline — no fill, 1pt top hairline; cells read as a list of terms.
    enum Style {
        case tile, hairline
    }

    /// `.label` — label is primary (Roman 17), value trails as a micro value
    /// (the `Amount` / `Into` shape). `.value` — value is primary, label
    /// leads as a soft caption (the `14 apps` / `shielded` shape).
    enum Emphasis {
        case label, value
    }

    /// One row's content, decoupled from the view so arrays of cells can be
    /// built with terse call-site literals (`.init("Amount", "$25")`).
    struct Config {
        let label: String
        let value: String?
        var note: String?
        var style: Style
        var emphasis: Emphasis
        var tone: TitheMicroLabel.Tone
        /// Trailing-value ink, when the row's own `tone` is a HUE rather than
        /// an alpha of cream. Added Phase 7 (`ledger`) as an "add the
        /// parameter" case per 03-PRIMITIVES' own guidance, not a second cell
        /// type: `Tithe Prototype.dc.html:1471-1479` gives each ledger row its
        /// own `tone`, and four of the five are `rgba(245,241,234,0.72)` (an
        /// alpha, which `tone` already covers) while the PENDING row is
        /// `#A8C8E6` flat — a different colour, not a different alpha. `nil`
        /// keeps every existing call site on `creamInk` exactly as before.
        ///
        /// This is the section's own semantic rule, not decoration:
        /// "only pending is tinted, because it is the only status that is
        /// still moving" (`07-obligation.md`). Lapsed is NOT red and settled
        /// is NOT green — status is carried by the word.
        var valueInk: Color?

        init(
            _ label: String,
            _ value: String?,
            note: String? = nil,
            style: Style = .tile,
            emphasis: Emphasis = .label,
            tone: TitheMicroLabel.Tone = .faint,
            valueInk: Color? = nil
        ) {
            self.label = label
            self.value = value
            self.note = note
            self.style = style
            self.emphasis = emphasis
            self.tone = tone
            self.valueInk = valueInk
        }
    }

    let config: Config

    init(_ config: Config) {
        self.config = config
    }

    init(
        label: String,
        value: String?,
        note: String? = nil,
        style: Style = .tile,
        emphasis: Emphasis = .label,
        tone: TitheMicroLabel.Tone = .faint,
        valueInk: Color? = nil
    ) {
        self.config = Config(label, value, note: note, style: style, emphasis: emphasis, tone: tone, valueInk: valueInk)
    }

    var body: some View {
        // "A cell with no truthful value is not rendered." — `value` may be
        // present-but-empty from an upstream formatter; treat both as absent.
        if let value = config.value, !value.isEmpty {
            row(value: value)
        }
    }

    @ViewBuilder
    private func row(value: String) -> some View {
        // 2026-09-03 (Phase 7, `ledger`). The row was
        // `HStack { leading; Spacer(minLength: 16); trailing }`, which lets
        // SwiftUI negotiate BOTH columns' widths. `Tithe Prototype.dc.html:355`
        // does not: the row is `display:flex;gap:16px` with the label column
        // `flex:1;min-width:0` (`:356`) and the trailing value `flex:none`
        // (`:363`) — the value takes its intrinsic width and the label column
        // gets everything else, exactly.
        //
        // `.frame(maxWidth: .infinity)` is the `flex:1` and `.fixedSize()` is
        // the `flex:none`; the gap moves onto the `HStack` itself, which is
        // where the markup puts it.
        //
        // MEASURED NO-OP, AND WHAT IT RULED OUT (kept, because the finding is
        // worth more than the line). This change was made to close `ledger`'s
        // one wrap divergence: the reference breaks its longest label
        // "$10 to American Red / Cross" and the build breaks it
        // "$10 to American / Red Cross". It did not close it — `ledger`
        // re-diffed 1.16% before and after, and so did `linkComplete` (1.92%)
        // and `startingSchedule` (1.60%), the two other call sites.
        //
        // A runtime `GeometryReader` probe on that exact row (printed to
        // `simctl launch --console-pty`, the same technique
        // `fix6-geometry-report.md` §Mechanism 2 used, removed before the
        // final build) says the layout is already RIGHT:
        //     PROBE leading=190.33  label=$10 to American Red Cross
        //     PROBE trailing=111.67 value=On your word
        // 190.33pt is what CSS gives it too (317.7 content - 16 gap - 111.7),
        // and "$10 to American Red" measures ~150pt in this face — it FITS.
        // SwiftUI splits it 113/73 anyway, i.e. it BALANCES the two lines
        // where Chromium breaks greedily. `.layoutPriority(1)` on the trailing
        // and `.fixedSize(horizontal: false, vertical: true)` on the label
        // were both built and measured: neither moved it. Reported as a
        // text-engine divergence with no available lever, not chased further.
        // The flex expression stays because it is what the markup says.
        HStack(alignment: .firstTextBaseline, spacing: Metrics.gap) {
            leadingBlock(value: value)
                .frame(maxWidth: .infinity, alignment: .leading)
            trailingBlock(value: value)
                .fixedSize()
        }
        .padding(.vertical, Metrics.paddingVertical)
        .padding(.horizontal, config.style == .tile ? Metrics.paddingHorizontal : 0)
        .background(config.style == .tile ? tileFill : Color.clear)
        .clipShape(RoundedRectangle(cornerRadius: config.style == .tile ? Metrics.radius : 0))
        // VoiceOver fix wave 2026-09-21 (G4): the label and its figure are one fact, one stop.
        .accessibilityElement(children: .combine)
        .overlay(alignment: .top) {
            if config.style == .hairline {
                Rectangle()
                    .fill(TitheColors.creamInk.opacity(TitheOpacity.hairline))
                    .frame(height: Metrics.hairlineWidth)
            }
        }
    }

    @ViewBuilder
    private func leadingBlock(value: String) -> some View {
        switch config.emphasis {
        case .label:
            // 2026-09-03 cross-screen-diagnosis.md Part A: VStack gap 2->4
            // matches `Tithe Prototype.dc.html:357`'s literal `gap:4px` (the
            // label/note column, distinct from the row's own outer
            // `gap:16px`).
            //
            // CORRECTION to the diagnosis's named mechanism, measured
            // 2026-09-03: the diagnosis proposed `.lineSpacing()` on these two
            // `Text`s to close the CSS line-height gap (target 22.44pt /
            // 19.6pt line boxes). Built and diffed against
            // `reference/startingSchedule.png` / `reference/linkComplete.png`
            // — `.lineSpacing()` alone moved the diff by <0.02pp on both
            // screens (2.75%->2.74%, 3.04%->3.05%, within noise), i.e. no
            // measurable effect. This independently reproduces
            // `ConvergenceContentBlocks.swift`'s own dated finding on
            // `TithePlanCard` ("`.lineSpacing()` on `name`/`note` had NO
            // effect — both are single-line `Text`, and `.lineSpacing()`
            // only inserts space BETWEEN wrapped lines within one `Text`,
            // never around it") — same primitive family, same mechanism,
            // confirmed a second time rather than assumed. The lever that
            // DOES work, measured: an explicit per-`Text` frame forces the
            // CSS-spec line-box height directly.
            //
            // SUPERSEDED 2026-09-03 (line-height round), the finding kept
            // because it is still true: both halves of it — "`.lineSpacing()`
            // is between-lines only" and "an explicit frame is the lever" —
            // are now the two halves of the ONE house treatment,
            // `.titheLineBox(_:)`. The local `Metrics.labelLineHeight` /
            // `noteLineHeight` constants (22.44 / 19.6) are gone: they were
            // hand-computed copies of `LineBox.bodyMedium.height` and
            // `LineBox.subtitleSmall.height`, which are the same two numbers
            // derived from 02-TOKENS §3 instead of transcribed.
            VStack(alignment: .leading, spacing: Metrics.labelNoteGap) {
                Text(config.label)
                    .font(TitheTypography.bodyMedium)
                    .foregroundStyle(TitheColors.creamInk)
                    .titheLineBox(.bodyMedium)
                if let note = config.note {
                    Text(note)
                        .font(TitheTypography.subtitleSmall)
                        .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.faint))
                        .titheLineBox(.subtitleSmall)
                }
            }
        case .value:
            TitheMicroLabel(config.label, tone: config.tone)
        }
    }

    @ViewBuilder
    private func trailingBlock(value: String) -> some View {
        switch config.emphasis {
        case .label:
            TitheMicroLabel(
                value,
                variant: .value,
                tone: config.tone,
                ink: config.valueInk ?? TitheColors.creamInk
            )
        case .value:
            Text(value)
                .font(TitheTypography.bodyMedium)
                .foregroundStyle(TitheColors.creamInk)
                .titheLineBox(.bodyMedium)
        }
    }

    private var tileFill: Color {
        TitheColors.creamInk.opacity(TitheOpacity.cellFill)
    }

    // MARK: - Metrics
    enum Metrics {
        static let radius: CGFloat = TitheRadius.card
        static let paddingVertical: CGFloat = 16
        static let paddingHorizontal: CGFloat = 18
        static let gap: CGFloat = TitheSpacing.lg // 16 — cells laid out with `gap`
        static let hairlineWidth: CGFloat = 1
        static let fillOpacity: Double = TitheOpacity.cellFill
        // REMOVED 2026-09-03 (line-height round): `labelLineHeight` (22.44 =
        // 17 x 1.32) and `noteLineHeight` (19.6 = 14 x 1.4) were local copies
        // of `Tithe Prototype.dc.html:358,360`'s line boxes. Both now come
        // from `TitheTypography.LineBox.bodyMedium` / `.subtitleSmall` via
        // `.titheLineBox(_:)` — same numbers, one source. Removed rather than
        // left as dead code, per this file's own convention.
        /// `Tithe Prototype.dc.html:357`'s literal `gap:4px` — the label/
        /// note column's own gap, distinct from `Metrics.gap` (16, the
        /// row's outer label-block-to-trailing-value gap). Was `2` before
        /// this fix.
        static let labelNoteGap: CGFloat = 4
    }
}

extension TitheFactCell {
    /// A cell with no truthful value renders nothing. Exposed as a pure
    /// function so the "no dash, no $0, no N/A" rule is pinnable without
    /// instantiating a view.
    static func isRendered(value: String?) -> Bool {
        guard let value else { return false }
        return !value.isEmpty
    }
}

#Preview("Dark") {
    VStack(spacing: TitheFactCell.Metrics.gap) {
        TitheFactCell(.init("Amount", "$25"))
        TitheFactCell(.init("Into", "Future"))
        TitheFactCell(.init("14 apps", "shielded", emphasis: .value))
        TitheFactCell(.init("Reason", nil)) // renders nothing
    }
    .padding(24)
    .background(TitheColors.ground)
}
