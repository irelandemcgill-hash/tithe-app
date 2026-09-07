import SwiftUI

// MARK: - Phase 10 · Settings sub-screens
//
// `_claude_code/screens/10-settings.md`. `Flow - Settings.dc.html` lays out six
// frames and imports every one of them from `Tithe Prototype` — the flow sheet
// itself draws nothing. The tab root `profile` is a Tabs-component screen and
// lives in `ProfileScreen.swift`; the five below are shared-shell screens whose
// node definitions are `Tithe Prototype.dc.html:1484-1538`.
//
// FOUR OF THE FIVE ARE ONE SCREEN. `setLinked`, `setPresets`, `setHistory` and
// `setData` differ only in headline, an optional sub, an optional footnote,
// their rows and their CTA pair — every one of them is `gutter: '24px'`,
// `gap: '20px'`, the shell's `rows` block, and nothing else. So they are one
// view with a case per node rather than four files that drift apart, which is
// exactly what `LedgerScreen` (`ObligationScreens.swift:418`) already is for
// the identically-shaped `ledger` node. `setDelete` is genuinely different —
// see its own header.
//
// WHY THEY ARE NOT STATEMENT SCREENS. `Tithe Prototype.dc.html:763-764` derives
// the treatment rather than flagging it: `hasBlock` is true when the node
// carries `rows`, and `stmt` is `!!d.statement || (dark && !hasBlock &&
// !!d.headline)`. All four carry rows, so `stmt` is FALSE: 34pt title headline
// (`isTitle`), head gap 11, content top-anchored at 124, CTA block padding-top
// 20, sub measure 33ch at line 1.45. `setDelete` carries no block at all, so
// `stmt` is TRUE for it and only it.
//
// BOUNDARY: router-only visual. "Relink" / "Unlink both" / "Export everything"
// / "Delete everything" are fixture closures. Nothing here links, unlinks,
// exports or deletes anything, and no file outside `Screens/Redesign`,
// `Components/Redesign`, `Debug/` and the design system is touched.

// MARK: - SettingsRecordScreen (`setLinked`, `setPresets`, `setHistory`, `setData`)

struct SettingsRecordScreen: View {

    /// One node each. The case carries no layout — every metric is shared —
    /// only the content the node's own `def()` case declares.
    enum Node: String, CaseIterable {
        case setLinked, setPresets, setHistory, setData
    }

    let node: Node
    var primaryAction: () -> Void = {}
    var secondaryAction: () -> Void = {}
    var backAction: () -> Void = {}

    var body: some View {
        ZStack {
            TitheGroundScreen(
                ground: .dark,
                contentTop: .standard,
                gutter: .dense,
                justify: .fill
            ) {
                VStack(alignment: .leading, spacing: 0) {
                    head

                    Spacer().frame(height: Metrics.contentGap)

                    VStack(spacing: Metrics.rowGap) {
                        ForEach(Self.rows(node), id: \.label) { row in
                            TitheFactCell(.init(
                                row.label,
                                row.value,
                                note: row.note,
                                style: .tile,
                                emphasis: .label,
                                tone: .soft
                            ))
                        }
                    }

                    // The shell's `rows` container is `flex:1` (`:354`), so it
                    // eats the free space and the footnote's and CTA's own
                    // `margin-top:auto` resolve to nothing. ONE flexible spacer
                    // reproduces all of it — `LedgerScreen`'s own measured
                    // finding, reused rather than re-derived.
                    Spacer(minLength: Metrics.contentGap)

                    if let footnote = Self.footnote(node) {
                        Text(footnote)
                            .font(TitheTypography.subtitleSmall)
                            .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.faint))
                            .titheLineBox(.subtitleSmall)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    VStack(spacing: Metrics.ctaBlockGap) {
                        TithePillButton(Self.cta(node), action: primaryAction)
                        if let secondary = Self.secondary(node) {
                            TitheQuietTextButton(title: secondary, action: secondaryAction)
                        }
                    }
                    .padding(.top, Metrics.ctaBlockTopPadding)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
            TitheSessionChrome(backAction: backAction)
        }
    }

    // MARK: - Head — headline, and a sub on `setData` alone

    private var head: some View {
        VStack(alignment: .leading, spacing: Metrics.headGap) {
            Text(Self.headline(node))
                .font(TitheTypography.headlineBold)
                .tracking(TitheTypography.RedesignTracking.headlineBold)
                .foregroundStyle(TitheColors.creamInk)
                .titheLineBox(.headlineBold)
                .fixedSize(horizontal: false, vertical: true)
            if let sub = Self.sub(node) {
                Text(sub)
                    .font(TitheTypography.subLarge)
                    .tracking(TitheTypography.RedesignTracking.subLarge)
                    .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.soft))
                    // `subLead: stmt ? '1.5' : '1.45'` — these nodes carry a
                    // block, so `stmt` is false and the sub takes 1.45.
                    .titheLineBox(.subLarge)
                    .frame(maxWidth: TitheSubMeasure.standard.points, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: - Content, verbatim (`Tithe Prototype.dc.html:1484-1530`)

    /// One row of the shell's `rows` block. A plain value type, non-DEBUG, for
    /// the same "must compile in Release" reason `RedesignLedgerRow` carries.
    struct Row: Equatable {
        let label: String
        /// The trailing word or phrase, sentence case as the source writes it.
        /// `TitheMicroLabel`'s `.value` rung applies the uppercase.
        let value: String
        let note: String
    }

    /// `:1486` / `:1497` / `:1508` / `:1520`.
    static func headline(_ node: Node) -> String {
        switch node {
        case .setLinked: return "Linked accounts."
        case .setPresets: return "Presets."
        case .setHistory: return "History."
        case .setData: return "Your data."
        }
    }

    /// `:1521` — `setData` is the only one of the four that carries a sub.
    static func sub(_ node: Node) -> String? {
        node == .setData ? "What Tithe holds, and where it sits." : nil
    }

    /// `:1490` — `setLinked` is the only one of the four that carries a
    /// footnote, and `10-settings.md` says why: "Unlinking is not destructive
    /// to obligations, and the footnote is the only place that is said."
    static func footnote(_ node: Node) -> String? {
        node == .setLinked
            ? "Unlinking removes the account Tithe watches. Open Tithes stay open."
            : nil
    }

    /// `:1491` / `:1502` / `:1515` / `:1528`.
    static func cta(_ node: Node) -> String {
        switch node {
        case .setLinked: return "Relink"
        case .setPresets: return "New preset"
        case .setHistory: return "Done"
        case .setData: return "Export everything"
        }
    }

    /// `:1491` / `:1528`. `setPresets` and `setHistory` have none —
    /// `10-settings.md` says "No secondary" for Presets in as many words.
    static func secondary(_ node: Node) -> String? {
        switch node {
        case .setLinked: return "Unlink both"
        case .setData: return "Delete account"
        case .setPresets, .setHistory: return nil
        }
    }

    static func rows(_ node: Node) -> [Row] {
        switch node {
        // `:1487-1489`.
        case .setLinked: return [
            .init(label: "Chase Checking", value: "Source", note: "Ending 4289"),
            .init(label: "Chase Savings", value: "Destination", note: "Ending 7714"),
        ]
        // `:1498-1501`. Durations read `1h 30m` / `3h` — never "90 min",
        // never "1.5 hours" (`10-settings.md`, and 02-TOKENS §3's own rule).
        case .setPresets: return [
            .init(label: "Morning routine", value: "1h 30m", note: "6 apps shielded"),
            .init(label: "Deep work", value: "3h", note: "14 apps shielded"),
            .init(label: "Gym", value: "1h", note: "8 apps shielded"),
        ]
        // `:1509-1513`. "A session that ended early still reports what was
        // reclaimed; the fact that it ended early is a note, not a verdict.
        // Never 'incomplete', never 'failed'." — the third row is that rule.
        case .setHistory: return [
            .init(label: "Deep work", value: "3h reclaimed", note: "Aug 25"),
            .init(label: "Morning routine", value: "1h 30m reclaimed", note: "Aug 25"),
            .init(label: "Deep work", value: "38m reclaimed", note: "Aug 24, stepped away"),
            .init(label: "Evening wind down", value: "1h 30m reclaimed", note: "Aug 23"),
        ]
        // `:1522-1526`. Each row states a location and a limit.
        case .setData: return [
            .init(label: "App usage and shield activity", value: "On device",
                  note: "Never leaves your iPhone"),
            .init(label: "Reclaimed time and history", value: "Synced",
                  note: "So your record survives a new phone"),
            .init(label: "Bank connection", value: "Read only",
                  note: "Balances and transfers in, nothing out"),
            .init(label: "Health activity", value: "On device",
                  note: "Steps and workouts, read when a Tithe is carried"),
        ]
        }
    }

    // MARK: - Metrics

    enum Metrics {
        /// Every one of the four nodes declares `gap: '20px'`.
        static let contentGap: CGFloat = 20
        /// `headGap: stmt ? '16px' : '11px'` — `stmt` is false here.
        static let headGap: CGFloat = 11
        /// `Tithe Prototype.dc.html:354` — the rows column's own `gap:9px`.
        static let rowGap: CGFloat = 9
        /// 00-SHELL's CTA block `gap:8px`.
        static let ctaBlockGap: CGFloat = 8
        /// `ctaPad: stmt ? '0px' : '20px'`.
        static let ctaBlockTopPadding: CGFloat = 20
    }
}

#Preview("setLinked") { SettingsRecordScreen(node: .setLinked) }
#Preview("setPresets") { SettingsRecordScreen(node: .setPresets) }
