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
                        ForEach(Self.rows(node)) { row in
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
    ///
    /// IDENTIFIABLE BY IDENTITY, NEVER BY CONTENT — and this is not a
    /// precaution, it is a fix. The first build keyed the list
    /// `ForEach(rows, id: \.label)`, and `setHistory` carries "Deep work"
    /// TWICE (`:1510` and `:1512`, one 3h and one 38m). SwiftUI collapsed the
    /// two ids and rendered row 1 again in row 3's place: the build showed
    /// "Deep work / 3H RECLAIMED / Aug 25" where the reference shows "Deep work
    /// / 38M RECLAIMED / Aug 24, stepped away". **The diff read 1.00% and
    /// PASSED with that wrong row on screen** — 05-VISUAL-VERIFICATION §5's
    /// "a screen can be within threshold and still be built wrong", caught by
    /// reading the side-by-side, not by the number. Same shape as
    /// `RedesignLedgerRow`, whose own fixture repeats "$25 to savings" three
    /// times and which has always carried a UUID for exactly this reason.
    struct Row: Identifiable, Equatable {
        let id = UUID()
        let label: String
        /// The trailing word or phrase, sentence case as the source writes it.
        /// `TitheMicroLabel`'s `.value` rung applies the uppercase.
        let value: String
        let note: String

        /// Value equality over the CONTENT, so pins compare rows without
        /// caring about identity — the identity exists only for `ForEach`.
        static func == (lhs: Row, rhs: Row) -> Bool {
            lhs.label == rhs.label && lhs.value == rhs.value && lhs.note == rhs.note
        }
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

    /// `:1521` — `setData` was the only one of the four that carried a sub. None does now.
    ///
    /// *(DATED CORRECTION 2026-09-16 — copy test, Task 2, finding 46.) `setData`'s sub is CUT.
    /// It was the founder's "definition" pattern on a Settings screen: the headline directly
    /// above it already reads "Your data." and the four rows directly below it (`:229-242`) each
    /// state a label, a location and a limit, so the sub described the shape of the list the
    /// member was already looking at. The other three record screens carry no sub and read fine
    /// without one. The function and the `head` slot that consumes it (`:113-121`) are KEPT
    /// rather than deleted: the slot is node-generic, the three `XCTAssertNil` pins on the other
    /// nodes are the record that those screens carry no sub, and a later node may.*
    static func sub(_ node: Node) -> String? {
        nil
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
            // EMBEDDED BREAK at the reference's own point. `reference/setData.png`
            // wraps this note "…read when a / Tithe is carried"; CoreText breaks
            // it one word later, "…when a Tithe / is carried". The precedent set
            // by `problem` and repeated through Phases 8 and 9b: a wrap that
            // disagrees with the reference is a design difference whatever it
            // costs, and the pin asserts the string BOTH ways.
            .init(label: "Health activity", value: "On device",
                  note: "Steps and workouts, read when a\nTithe is carried"),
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

// MARK: - SettingsDeleteScreen (`setDelete`)

/// `Tithe Prototype.dc.html:1531-1538`. The one node in this section that is
/// not a record screen, and the derivation says why: it carries no block at
/// all, so `:764`'s `stmt` is TRUE for it and only it. That makes it a
/// STATEMENT screen — headline on the 38pt rung at `#F5F1EA`, head gap 16, sub
/// at 0.76 on the 1.5 line with a 30ch measure, content BOTTOM-anchored, CTA
/// block with no top padding. Its own row overrides three more things:
/// `gutter: '24px'`, `gap: '14px'`, `contentTop: '291px'`, `footnoteTight: true`.
///
/// DESTRUCTIVE BY DESIGN, AND TWO THINGS FOLLOW FROM THAT.
///
/// 1. THE FILL IS ROUGE, AND THE INK IS PAPER. `:1537` is
///    `ctaBg: '#D32929', ctaInk: '#FAF8F0'` and `reference/setDelete.png` shows
///    it: a solid rouge pill with cream-white lettering.
///    `screens/10-settings.md` agrees in words — "`#D32929` fill, `#FAF8F0`
///    ink. This is the second and last sanctioned rouge fill in the app."
///    **02-TOKENS §5's own Destructive row says the opposite** — "clear" fill
///    with `rouge` INK. The markup and the reference and the section file all
///    outvote the token table, so the table is the REPORTED divergence
///    (07-DECISIONS §1) and the pill is filled. Rouge appears nowhere else on
///    this screen or in this section.
///
/// 2. IT IS A HOLD, AND THE PROTOTYPE DOES NOT SAY SO. `10-settings.md`:
///    "Use `TitheHoldButton` semantics for the destructive action if the repo
///    already gates deletion behind a confirm; do not add a second confirmation
///    dialog on top of the hold." The repo does, and CLAUDE.md's animation
///    rules make it unconditional: "Hold-to-confirm gestures run 900ms with a
///    progress fill (step-away and destructive actions)." So the pill is a
///    `TitheHoldButton` — 900ms, progress fill, early release cancels — drawn
///    on top of `:1537`'s own resting colours.
///
///    The SWEEP colour is a build decision, and it is made from this node's own
///    two values rather than invented: the base is `ctaBg` (rouge) and the
///    sweep is `ctaInk` (`#FAF8F0`) at the primitive's own default 0.22, the
///    same alpha every other hold in the app uses. 00-SHELL's `hold` block
///    sweeps `rgba(211,41,41,0.5)` over a TRANSPARENT pill; here the pill is
///    already that rouge at full strength, so sweeping rouge over rouge would
///    be invisible and the pair is inverted. REPORTED: the prototype specifies
///    no hold for this node at all. At rest — which is the state the reference
///    captures — progress is 0 and the sweep draws nothing, so it costs the
///    diff exactly zero.
///
/// BOUNDARY: nothing here deletes anything. `onComplete` is a fixture closure,
/// and the pins scan this file for every deletion symbol the shipped app owns.
struct SettingsDeleteScreen: View {
    var deleteAction: () -> Void = {}
    var keepAction: () -> Void = {}
    var backAction: () -> Void = {}

    var body: some View {
        ZStack {
            TitheGroundScreen(
                ground: .dark,
                contentTop: .custom(Metrics.contentTop),
                gutter: .dense,
                justify: .bottom
            ) {
                VStack(alignment: .leading, spacing: Metrics.contentGap) {
                    VStack(alignment: .leading, spacing: Metrics.headGap) {
                        Text(Copy.headline)
                            .font(TitheTypography.statementHeadline)
                            .tracking(TitheTypography.RedesignTracking.statementHeadline)
                            .foregroundStyle(TitheColors.statementInk)
                            .titheLineBox(.statementHeadline)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(Copy.sub)
                            .font(TitheTypography.subLarge)
                            .tracking(TitheTypography.RedesignTracking.subLarge)
                            .foregroundStyle(TitheColors.statementInk.opacity(TitheOpacity.statementSub))
                            // `subLead: stmt ? '1.5' : '1.45'`.
                            .titheLineBox(.subLargeStatement)
                            .frame(maxWidth: TitheSubMeasure.statement.points, alignment: .leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    // `footnoteTight: true` -> `footnotePush: '0px'`, so the
                    // footnote sits in the column's own 14pt gap rather than
                    // being pushed to the bottom by an auto margin.
                    Text(Copy.footnote)
                        .font(TitheTypography.subtitleSmall)
                        .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.faint))
                        .titheLineBox(.subtitleSmall)
                        .fixedSize(horizontal: false, vertical: true)

                    VStack(spacing: Metrics.ctaBlockGap) {
                        TitheHoldButton(
                            Copy.primaryCTA,
                            baseFill: TitheColors.rouge,
                            fillColor: TitheColors.paper,
                            labelInk: TitheColors.paper,
                            onComplete: deleteAction
                        )
                        TitheQuietTextButton(title: Copy.secondaryCTA, action: keepAction)
                    }
                    // `ctaPad: stmt ? '0px' : '20px'` — zero here.
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            TitheSessionChrome(backAction: backAction)
        }
    }

    // MARK: - Copy, byte-identical (`Tithe Prototype.dc.html:1533-1537`)
    //
    // Account deletion is counsel-adjacent. Every string here is reproduced,
    // never paraphrased, and none of them carries a banned word.

    enum Copy {
        static let headline = "Delete your account."
        static let sub = "Your record, your schedule and your linked accounts are removed. "
            + "Open Tithes are not cancelled by deleting."
        static let footnote = "This cannot be undone."
        static let primaryCTA = "Delete everything"
        static let secondaryCTA = "Keep my account"
    }

    enum Metrics {
        /// The node's own `contentTop: '291px'`.
        static let contentTop: CGFloat = 291
        /// The node's own `gap: '14px'`.
        static let contentGap: CGFloat = 14
        /// `headGap: stmt ? '16px' : '11px'` — `stmt` is TRUE here.
        static let headGap: CGFloat = 16
        /// 00-SHELL's CTA block `gap:8px`.
        static let ctaBlockGap: CGFloat = 8
    }
}

#Preview("setHistory") { SettingsRecordScreen(node: .setHistory) }
#Preview("setData") { SettingsRecordScreen(node: .setData) }
#Preview("setDelete") { SettingsDeleteScreen() }
