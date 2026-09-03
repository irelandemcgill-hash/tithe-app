import SwiftUI

// MARK: - Obligation content blocks (Phase 7)
//
// `_claude_code/screens/07-obligation.md`. One shell content block this
// section is the first to need: `moveRows`. Declared here rather than in a
// screen file for the same reason `SessionLoopContentBlocks`/
// `ConvergenceContentBlocks` exist — it is a shell block from
// `Tithe Prototype.dc.html`'s own `isNew` template, not a one-screen private
// view, and 00-SHELL treats it as such.
//
// `swipeCards` is NOT here: `TitheSwipeDeck` (Phase 6,
// `SessionLoopContentBlocks.swift`) already builds that exact block from the
// same `:224-258` markup, and `obDebtSettle` reuses it unchanged.
//
// BOUNDARY: visual only. Nothing in this file reads or writes an obligation,
// a linked account, or any money-path type.

// MARK: - TitheMoveRows

/// The shell's `moveRows` block — `Tithe Prototype.dc.html:327-337`:
///
///     <div style="flex:none;display:flex;flex-direction:column;margin-top:2px">
///       (per row) display:flex;row;align-items:baseline;
///                 justify-content:space-between;gap:16px;padding:15px 0;
///                 border-top:1px solid <hair>
///         key   — Futura 11 / 1.2 / 0.22em uppercase, inkFaint
///         value — Medium 18 / 1.32 / -0.015em, ink, text-align:right
///       <div style="height:1px;background:<hair>"></div>   <- closing rule
///
/// The CLOSING hairline is why this is a block and not a repeated cell: the
/// group draws N+1 rules for N rows, which no per-row view can express on its
/// own. It is also why `TitheFactCell(style: .hairline)` is not reused here —
/// that primitive draws a top rule per row and stops, and its own pairing is
/// Roman 17 label / Futura 12 value (the `rows` block's shape), a different
/// type pairing from this one's Futura 11 key / Medium 18 value.
///
/// Hairline ink: the markup's `hair` is `rgba(245,241,234,0.14)`. Rendered as
/// `TitheColors.creamInk.opacity(TitheOpacity.hairline)`, the same expression
/// `TitheFactCell` already uses for the identical literal — `creamInk`
/// (`#F1F1EB`) rather than `statementInk` (`#F5F1EA`) at 14% alpha is a
/// sub-one-value difference per channel on a hairline, and matching the
/// existing primitive matters more than re-deriving it.
struct TitheMoveRows: View {

    /// One key/value pair. `Identifiable` on the key so the list is a plain
    /// `ForEach` — the shell's own rows are keyed by their label
    /// (`From`/`Into`/`Amount`), which is unique within a render.
    struct Row: Identifiable, Equatable {
        let key: String
        let value: String
        var id: String { key }

        init(_ key: String, _ value: String) {
            self.key = key
            self.value = value
        }
    }

    let rows: [Row]

    init(_ rows: [Row]) {
        self.rows = rows
    }

    var body: some View {
        VStack(spacing: 0) {
            ForEach(rows) { row in
                // `justify-content:space-between` with `gap:16px`: the two
                // ends are pushed apart and 16 is the FLOOR between them, not
                // an addition to it. `spacing: 0` on the stack plus
                // `Spacer(minLength:)` is that; `spacing: Metrics.gap` here
                // AND a `minLength` spacer would make the floor 48.
                HStack(alignment: .firstTextBaseline, spacing: 0) {
                    TitheMicroLabel(row.key, tone: .faint)
                    Spacer(minLength: Metrics.gap)
                    Text(row.value)
                        .font(TitheTypography.labelMedium)
                        .tracking(TitheTypography.RedesignTracking.labelMedium)
                        .multilineTextAlignment(.trailing)
                        .foregroundStyle(TitheColors.creamInk)
                        .titheLineBox(.labelMedium)
                }
                .padding(.vertical, Metrics.rowVerticalPadding)
                .overlay(alignment: .top) { rule }
            }
            rule
        }
        .padding(.top, Metrics.blockTopMargin)
    }

    private var rule: some View {
        Rectangle()
            .fill(TitheColors.creamInk.opacity(TitheOpacity.hairline))
            .frame(height: Metrics.hairlineWidth)
    }

    enum Metrics {
        /// `margin-top:2px` on the block itself.
        static let blockTopMargin: CGFloat = 2
        /// `padding:15px 0` — NOT `TitheFactCell`'s 16; this is a different
        /// block with its own literal.
        static let rowVerticalPadding: CGFloat = 15
        /// `gap:16px` between key and value.
        static let gap: CGFloat = TitheSpacing.lg // 16
        static let hairlineWidth: CGFloat = 1
    }
}

#Preview("Not linked") {
    VStack {
        TitheMoveRows([.init("Amount", "$25"), .init("Into", "Not linked")])
    }
    .padding(24)
    .background(TitheColors.ground)
}

#Preview("Linked") {
    VStack {
        TitheMoveRows([.init("From", "Chase Checking"), .init("Into", "Chase Savings")])
    }
    .padding(24)
    .background(TitheColors.ground)
}
