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

        init(
            _ label: String,
            _ value: String?,
            note: String? = nil,
            style: Style = .tile,
            emphasis: Emphasis = .label,
            tone: TitheMicroLabel.Tone = .faint
        ) {
            self.label = label
            self.value = value
            self.note = note
            self.style = style
            self.emphasis = emphasis
            self.tone = tone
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
        tone: TitheMicroLabel.Tone = .faint
    ) {
        self.config = Config(label, value, note: note, style: style, emphasis: emphasis, tone: tone)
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
        HStack(alignment: .firstTextBaseline) {
            leadingBlock(value: value)
            Spacer(minLength: Metrics.gap)
            trailingBlock(value: value)
        }
        .padding(.vertical, Metrics.paddingVertical)
        .padding(.horizontal, config.style == .tile ? Metrics.paddingHorizontal : 0)
        .background(config.style == .tile ? tileFill : Color.clear)
        .clipShape(RoundedRectangle(cornerRadius: config.style == .tile ? Metrics.radius : 0))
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
            // CORRECTION to the diagnosis's named mechanism, measured this
            // session: the diagnosis proposed `.lineSpacing()` on these two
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
            // DOES work, measured: an explicit `.frame(minHeight:)` per
            // `Text` forces the CSS-spec line-box height directly (SwiftUI
            // sums child `Text` frame heights into the VStack, unlike
            // `.lineSpacing()`'s wrapped-line-only behavior) — rebuilt with
            // this lever, `startingSchedule` 2.75%->2.69%, `linkComplete`
            // 3.04%->3.05% (flat; see the phase report for `linkComplete`'s
            // own residual attribution), and a direct crop comparison
            // (`ref_cells.png` vs `shot_cells.png`, this session) shows the
            // three tile heights now visually match the reference almost
            // exactly, unlike the 65pt/78pt mismatch before this fix. Per
            // this file's own house convention (`ConvergenceContentBlocks`'
            // "removed rather than left as dead code"), `.lineSpacing()` is
            // not applied here — it would be inert.
            VStack(alignment: .leading, spacing: Metrics.labelNoteGap) {
                Text(config.label)
                    .font(TitheTypography.bodyMedium)
                    .frame(minHeight: Metrics.labelLineHeight, alignment: .leading)
                    .foregroundStyle(TitheColors.creamInk)
                if let note = config.note {
                    Text(note)
                        .font(TitheTypography.subtitleSmall)
                        .frame(minHeight: Metrics.noteLineHeight, alignment: .leading)
                        .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.faint))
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
            TitheMicroLabel(value, variant: .value, tone: config.tone)
        case .value:
            Text(value)
                .font(TitheTypography.bodyMedium)
                .foregroundStyle(TitheColors.creamInk)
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
        /// `Tithe Prototype.dc.html:358,360`'s own CSS `line-height` line
        /// boxes: label 17pt x 1.32 = 22.44pt, note 14pt x 1.4 = 19.6pt.
        /// Applied via `.frame(minHeight:)` on each `Text` — see the
        /// 2026-09-03 correction comment on `leadingBlock` above for why
        /// `.lineSpacing()` was tried first and measured to be a no-op.
        static let labelLineHeight: CGFloat = 22.44   // 17 x 1.32
        static let noteLineHeight: CGFloat = 19.6     // 14 x 1.4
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
