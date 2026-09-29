import SwiftUI

// MARK: - HomeRedirectsModule (step 2, Task 12)
//
// H11's "Where it redirects" (`design_handoff_tithe_launch/boards/Home Workbench.dc.html`, H11;
// the founder's v2 `rulings-v2/H11 Idle.jpg`). Her words: "two money cells, Verified (P-109) and
// Pending (P-110), each with the destination underneath (P-112). A third cell, Delivered (P-111),
// shows steps with "read from Apple Health" (P-113). A cell shows only when it has a record, and
// zeros are never drawn. With no records, the module is absent. The figures are read from records
// and never entered by hand."
//
// The cells arrive as data (`RedesignHomeMapping.redirects`, read-only over the consequence
// records `HomeView` already holds); this view formats nothing and decides nothing. Surface
// grammar: the solid surface, "Tithe reports" (`TitheDark.tile`, no stroke, no chevron: nothing
// here is a control). Pending figures sit at 70% cream, verified at 100% (the board's own note:
// "Pending, attested, not yet: same cell, figure at 70% cream. Verified at 100%.").

/// One cell of the module: which kind, the figure, and the line under it. Built only by
/// `RedesignHomeMapping.redirects`; a cell exists only when its figure is above zero.
struct RedirectCell: Equatable, Identifiable {
    enum Kind: Equatable {
        /// Money settled by a matched transfer this month (P-109).
        case verified
        /// Money claimed and not yet matched this month, and money settled on the member's word
        /// with no match (P-110; her P-105, "Only a matched transfer reads as verified").
        case pending
        /// A Fitness goal delivered this month, in its own unit (P-111).
        case delivered
    }

    let kind: Kind
    /// "$120", or "24,000 steps".
    let figure: String
    /// The destination (P-112) under a money figure; "read from Apple Health" (P-113) under steps.
    let line: String

    var id: String { "\(kind)|\(line)|\(figure)" }
    var label: String { HomeRedirectsModule.label(for: kind) }
    var spansBothColumns: Bool { kind == .delivered }
}

struct HomeRedirectsModule: View {
    let cells: [RedirectCell]

    var body: some View {
        if !cells.isEmpty {
            VStack(alignment: .leading, spacing: Metrics.sectionGap) {
                HomeMicroCaption(text: Copy.heading)
                    .accessibilityAddTraits(.isHeader)
                ForEach(Array(Self.rows(of: cells).enumerated()), id: \.offset) { _, row in
                    HStack(alignment: .top, spacing: Metrics.cellGap) {
                        ForEach(row) { cell in
                            cellView(cell)
                        }
                        // A lone money cell keeps its half width (CSS grid, `1fr 1fr`).
                        if row.count == 1, !row[0].spansBothColumns {
                            Color.clear.frame(maxWidth: .infinity, maxHeight: 0)
                        }
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func cellView(_ cell: RedirectCell) -> some View {
        VStack(alignment: .leading, spacing: Metrics.lineGap) {
            Text(cell.label)
                .font(TitheTypography.subtitleSmall)
                .foregroundStyle(TitheDark.ink60)
                .titheLineBox(.homeStatusCellLabel)
            Text(cell.figure)
                .font(TitheTypography.homeTitleHeadline)
                .tracking(TitheTypography.RedesignTracking.homeCellFigure)
                .foregroundStyle(cell.kind == .pending ? TitheDark.ink70 : TitheDark.ink)
                .lineLimit(1)
                .minimumScaleFactor(Metrics.figureMinimumScale)
            Text(cell.line)
                .font(TitheTypography.Handoff.body)
                .foregroundStyle(TitheDark.ink75)
                .titheLineBox(.homeCellLabel)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(Metrics.cellPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(RoundedRectangle(cornerRadius: Metrics.cellRadius).fill(TitheDark.tile))
        .accessibilityElement(children: .combine)
    }

    /// The board's layout: money cells two to a row (`grid-template-columns:1fr 1fr`), each
    /// Delivered cell on its own full-width row after them. Pure, so it pins without a render.
    static func rows(of cells: [RedirectCell]) -> [[RedirectCell]] {
        let money = cells.filter { !$0.spansBothColumns }
        var rows = stride(from: 0, to: money.count, by: 2).map { Array(money[$0..<min($0 + 2, money.count)]) }
        rows += cells.filter(\.spansBothColumns).map { [$0] }
        return rows
    }

    static func label(for kind: RedirectCell.Kind) -> String {
        switch kind {
        case .verified: return Copy.verified
        case .pending: return Copy.pending
        case .delivered: return Copy.delivered
        }
    }

    // MARK: - Copy

    enum Copy {
        /// The eyebrow, the existing shipped string (`CopyBank.Home.redirectsHeading`, drawn by
        /// the shipped `HomeDestinations`; "Where it redirects" is final in the copy register,
        /// `.planning/audits/2026-09-14-copy-and-docs-audit/copy-register.md:299`). Named, not
        /// re-typed.
        static var heading: String { CopyBank.Home.redirectsHeading }
        /// P-109 (step 2 rulings, addendum 36; H11 module). Moved here from `HomeIdleScreen` in
        /// Task 12, when the module was built.
        static let verified = "Verified"
        /// P-110 (step 2 rulings, addendum 36; H11 module).
        static let pending = "Pending"
        /// P-111 (step 2 rulings, addendum 36; H11 module).
        static let delivered = "Delivered"
        /// P-112 (step 2 rulings, addendum 36; H11 module, the destination under each money
        /// figure, from `DestinationNaming.destination`). Retires the provisional "your savings".
        static let destinationFormat = "%@"
        /// P-113 (step 2 rulings, addendum 36; H11 module, under steps). Retires the provisional
        /// "Fitness, read from Apple Health" (the path name removed).
        static let stepsSource = "read from Apple Health"
    }

    // MARK: - Metrics (`Home Workbench.dc.html`, H11)

    enum Metrics {
        /// The eyebrow to the grid, and the column's `gap:12px`.
        static let sectionGap: CGFloat = 12
        /// `grid-template-columns:1fr 1fr;gap:12px`.
        static let cellGap: CGFloat = 12
        /// `border-radius:18px;padding:18px;gap:6px`.
        static let cellRadius: CGFloat = 18
        static let cellPadding: CGFloat = 18
        static let lineGap: CGFloat = 6
        /// At accessibility sizes a one-line figure scales down rather than wrap.
        static let figureMinimumScale: CGFloat = 0.5
    }
}
