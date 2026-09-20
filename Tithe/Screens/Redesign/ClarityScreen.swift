import SwiftUI

// MARK: - RedesignClarityScreen (`clarNormal` / `clarEmpty` / `clarUnread`)
//
// Redesign Phase 8 (`_claude_code/screens/08-other-tabs.md`, the Clarity
// section). Ground truth `Tithe Tabs.dc.html:432-668` — its `isClarity` block.
//
// TWO REPORTED DIVERGENCES between `08-other-tabs.md`'s prose and the markup,
// both resolved on the markup per 07-DECISIONS §1, neither resolved in the
// Swift:
//
//  1. The doc describes a `#241A18` header panel 291pt tall with a micro label
//     "RECLAIMED SINCE MARCH", a Bold 54 "312h 40m", and a SIX-MONTH bar row
//     with a blank track for a monthless month. The markup draws none of it.
//     `:494-524` is a 22pt-radius card holding two lens chips, a Bold 38
//     figure with a caption beside it, and a SEVEN-DAY bar row (`recBars`,
//     `:1455-1460`, `'SMTWTFS'`). `reference/clarNormal.png` shows the
//     markup's version. The doc's "month with no data is a blank track, not a
//     zero bar" survives in spirit: `:1456` gives a zero-height bar
//     `fill: t.trackBg` and a 4pt floor, i.e. a track, not a bar.
//  2. The doc says the standard track appears "when the lens is Time and the
//     scope is Month". `:1462` agrees (`showStandard: lens === 'time' &&
//     scope === 'month'`) — and the component's initial `scope` is `'all'`
//     (`:1103`), so the track is ABSENT on `clarNormal`'s capture. That is the
//     acceptance line satisfied, not skipped.
//
// The scroll container is `:433` — `padding:30px 30px 180px`. This screen
// renders it as a static column clipped to the content region, which is what a
// screenshot of an unscrolled surface is; the 180pt bottom inset is carried so
// the column's own length matches the source's.
//
// BOUNDARY: router-only visual. Lens and scope are fixed at the component's
// own initial state; nothing reads a live record.
struct RedesignClarityScreen: View {

    enum State: String {
        case normal, empty, unreadable
    }

    let state: State

    /// Other tabs plan (2026-09-13), Task 1. `.fixture` renders byte-identical to the screen's
    /// own `Fixture`/`Copy` literals below; `RedesignClarityMapping`'s functions supply the live
    /// values, assembled by the Task 2 container.
    var content: RedesignClarityContent = .fixture
    /// `clarEmpty`'s "Start reclaiming" — the cross-tab start intent (ruling T5). No-op by
    /// default.
    var emptyAction: () -> Void = {}
    var retryAction: () -> Void = {}
    /// The Audit card's "Retake" — pushes the shipped `AuditRetakeView` (Task 2).
    var retakeAuditAction: () -> Void = {}
    /// Worthy Habits plan (2026-09-14), Task 0. The card's own three triggers, argument
    /// closures with no-op defaults so every capture route is unchanged: a row's mark (by
    /// row id), the "All habits" link, and the unset card's "Take the values quiz".
    var markHabitAction: (String) -> Void = { _ in }
    var allHabitsAction: () -> Void = {}
    var takeQuizAction: () -> Void = {}
    /// Plan 7 Task 2, same shape as plans 4/6's screens.
    var showsTabBar: Bool = true
    var respectsBottomInset: Bool = false

    // MARK: - Phase 9a — the Worthy Habits card and the record's own tail
    //
    // `Tithe Tabs.dc.html:559-628` continues the record column past the stat
    // tiles Phase 8 stopped at: a 48pt gap, the Worthy Habits card, another
    // 48, the insights block, another 48, The Audit card. `clarHabits` /
    // `clarHabitsUnset` are that same column SCROLLED so the card leads.
    //
    // DIVERGENCE (reported, markup followed): `screens/09-worthy-habits.md`
    // §"Where it plugs in" says the card sits "between the insights block and
    // The Audit card". `:560` puts it BEFORE the insights, and
    // `reference/clarHabitsUnset.png` shows the markup's order — card,
    // insights, then The Audit.

    /// `Tithe Prototype.dc.html:1309-1310` — `clarHabits` and
    /// `clarHabitsUnset` both pass `clarityFocus: 'habits'`, which
    /// `Tithe Tabs.dc.html:1088-1094` turns into a scroll:
    /// `sc.scrollTop = max(0, el.offsetTop - 18)`.
    enum Focus { case none, habits }

    /// `Tithe Tabs.dc.html:1500-1508` — `habitsState` picks the card's body.
    /// `chosen` is the default; `unset` replaces the rows with one sentence
    /// and drops the count and the footnote entirely (never "0", never
    /// "Not set up"). `bound` (Phase 9b) keeps the rows and the count and
    /// swaps ONLY the footnote (`:1502-1504`) — a state of the same card,
    /// which is why the two predicates below read "not unset" rather than
    /// "is chosen".
    enum HabitsState { case chosen, unset, bound }

    var focus: Focus = .none
    var habitsState: HabitsState = .chosen

    /// `Tithe Tabs.dc.html:1507` — the count is the EMPTY STRING when unset, so
    /// the header simply has no trailing value. Not "0", not "Not set up":
    /// 03-PRIMITIVES §5's "a cell with no truthful value is not rendered",
    /// applied to a header. Pure and static so the rule is pinnable without
    /// rendering the card.
    static func showsHabitsCount(_ state: HabitsState) -> Bool { state != .unset }

    /// `:1503`/`:583` — "Marked on your word. Never verified." belongs to a
    /// card that is listing habits. The unset card has none to attest to and
    /// carries no footnote at all.
    static func showsHabitsFootnote(_ state: HabitsState) -> Bool { state != .unset }

    /// `:1502-1504` — the ONE thing binding changes on this card. Not the
    /// count, not the rows, not the link: the sentence that says how the
    /// shield behaves. Pure and static, so the swap is pinnable without
    /// rendering the card.
    static func habitsFootnote(_ state: HabitsState) -> String {
        state == .bound ? Copy.habitsBoundFootnote : Copy.habitsFootnote
    }

    /// Where the card's top sits inside the record column when the surface is
    /// focused on it — `:1093`'s own `- 18`, applied inside the column's own
    /// `padding:30px` (`:433`), and CHECKED against the references rather than
    /// taken on the markup's word.
    ///
    /// MEASURED (row scan for the first full-width non-ground row across
    /// x 60-340, each reference cropped to its own frame border box first):
    /// `reference/clarHabits.png` 111.00pt, `reference/clarHabitsUnset.png`
    /// 112.00pt. The card is a 20pt-radius rounded rectangle, so its actual
    /// top edge is ~1pt above the first full-width row — 110 and 111.
    ///
    /// The arithmetic that has to land on 110: the tab surface's content
    /// region starts at 62, `Metrics.columnTop` is `:433`'s own 30, and this
    /// constant is `:1093`'s 18. 62 + 30 + 18 = 110. `clarHabitsUnset`'s extra
    /// 1pt is inside tolerance and is NOT nudged.
    static let habitsFocusInset: CGFloat = 18

    /// `Tithe Tabs.dc.html:1462` — `showStandard: lens === 'time' && scope ===
    /// 'month'`. `:1103-1104`'s initial state is `lens: 'time'`, `scope: 'all'`,
    /// so this is FALSE on `clarNormal`'s capture. Pure, so the acceptance line
    /// is pinned on the derivation rather than on a rendered tree.
    ///
    /// Final review (Important 4): the no-argument `showsStandardTrack` overload that answered
    /// off `Copy` is DELETED. It was what `OtherTabsPinTests` asserted while the body called the
    /// two-argument form over `content` — a pin on a rule nothing rendered. The pin now calls
    /// this one with `Copy.activeLens` / `Copy.activeScope` itself, so there is one rule.
    ///
    /// *(DATED CORRECTION 2026-09-16 — copy test, Task 2, finding 33.) The predicate carried the
    /// month scope's literal a SECOND time, and the scope chip that named it is cut above
    /// (`Copy.scopes`). `Copy.scopes` is now the single-element active scope, and both routes
    /// resolve `scope` to it — the fixture through `Copy.activeScope` (`:662`) and the live tab
    /// through `RedesignClarityTab.swift:195`, which passes the same constant. So NO value this
    /// surface can carry satisfies the month arm, and the honest form of the rule is that it is
    /// false for every input. This is a behaviour-preserving change: the arm was already dead on
    /// both routes, exercised only inside `OtherTabsPinTests`. The standard track's own copy
    /// (`Copy.standardLabel` / `Copy.standardPct`) is NOT touched here; it now has no route to
    /// the screen until a scope control is wired, which is a founder call, not a copy cut.*
    static func showsStandardTrack(lens: String, scope: String) -> Bool {
        false
    }

    /// `Tithe Prototype.dc.html:820` — every `clar*` node is the clarity tab.
    static let activeTab: TitheTabBar.Tab = .clarity

    var body: some View {
        TitheTabSurface(activeTab: Self.activeTab, showsTabBar: showsTabBar, respectsBottomInset: respectsBottomInset) {
            switch state {
            case .normal:
                record
            case .empty:
                TitheDegradedBlock(
                    headline: Copy.emptyHeadline,
                    sub: Copy.emptySub,
                    action: .filled(Copy.emptyCta),
                    tap: emptyAction
                )
            case .unreadable:
                // U-1 (2026-09-20 UX heuristic audit): `anchor` defaults to `.bottom` — the
                // deleted `.lowTop` used to put "Try again" past the content region's own clip.
                TitheDegradedBlock(
                    headline: Copy.unreadableHeadline,
                    sub: Copy.unreadableSub,
                    action: .outline(Copy.unreadableCta),
                    tap: retryAction
                )
            }
        }
    }

    // MARK: - The record column (`:479-637`, the `clarityReady` branch)

    private var record: some View {
        // TWO groups, not one column: `FocusScrollColumn` scrolls by placing
        // the first group's bottom edge at the focus inset, which it can only
        // do if the focused block starts the second group.
        FocusScrollColumn(focusInset: focus == .habits ? Self.habitsFocusInset : nil) {
            VStack(alignment: .leading, spacing: 0) {
                subTabs
                Spacer().frame(height: Metrics.subTabsGap)
                scopes
                Spacer().frame(height: Metrics.scopesGap)
                lensCard
                // Ruling T7: `FocusSession` carries no per-path hours, so a live member has
                // nothing to show here — the module disappears rather than zero-filling
                // (Do-NOT #8). The fixture keeps its three rows and this stays shown.
                if !content.splits.isEmpty {
                    Spacer().frame(height: Metrics.sectionGap)
                    whereItWent
                }
                Spacer().frame(height: Metrics.statsGap)
                statTiles
                Spacer().frame(height: Metrics.tailGap)
            }
            VStack(alignment: .leading, spacing: 0) {
                habitsCard
                // G14, plan 7 Task 2 fix (ruling R-e): the engine can yield NO insight
                // (`RedesignClarityMapping.insights(patternLine:)` returns `[]`), and both
                // 48pt spacers around the block must disappear with it — exactly the
                // `whereItWent`/`content.splits` pattern above — rather than leaving a
                // 96pt gap shaped like a module that isn't there.
                if !content.insights.isEmpty {
                    Spacer().frame(height: Metrics.tailGap)
                    insights
                }
                Spacer().frame(height: Metrics.tailGap)
                auditCard
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(.top, Metrics.columnTop)
        .padding(.horizontal, Metrics.gutter)
        // A focused column starts ABOVE its own bounds. `:433`'s scroll
        // container clips; so does this.
        .clipped()
    }

    // MARK: - The Worthy Habits card (`:560-589`)

    private var habitsCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                Text(Copy.habitsTitle)
                    .font(Metrics.boldCardTitle)
                    .tracking(TitheTypography.RedesignTracking.labelMedium)
                    .foregroundStyle(TitheColors.statementInk)
                    .titheLineBox(.labelMedium)
                    .frame(maxWidth: .infinity, alignment: .leading)
                // `:1507` — the count is the EMPTY STRING when unset. Not
                // "0", not "Not set up": the row simply has no trailing value,
                // which is 03-PRIMITIVES §5's "a cell with no truthful value
                // is not rendered" applied to a header.
                if Self.showsHabitsCount(habitsState) {
                    Text(content.habitsCount)
                        .font(TitheTypography.subtitleSmall)
                        .monospacedDigit()
                        .foregroundStyle(TitheDark.ink62)
                        .titheLineBox(.subtitleSmall)
                }
            }

            switch habitsState {
            case .unset:
                Spacer().frame(height: Metrics.habitsUnsetGap)
                Text(Copy.habitsUnsetLine)
                    .font(Metrics.mediumRow)
                    .foregroundStyle(TitheDark.ink70)
                    .titheLineBox(.bodyMedium15)
                    .frame(maxWidth: Metrics.habitsUnsetMeasure, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
                habitsLink(Copy.habitsUnsetLink, topPadding: Metrics.habitsUnsetLinkTop,
                           action: takeQuizAction)
            case .chosen, .bound:
                Spacer().frame(height: Metrics.habitsRowsGap)
                VStack(spacing: 0) {
                    ForEach(content.habitRows) { row in
                        Button(action: { markHabitAction(row.id) }) {
                            habitsCardRow(row)
                        }
                        .buttonStyle(.plain)
                        // R-5: the same treatment `HabitsHabitRow` carries, and the shipped
                        // card's own value strings (`DashboardHabitCard.swift:106-108`), so
                        // the three habit surfaces read the same to a screen reader.
                        // C-1: the cue is announced WITH the habit — this modifier overrides
                        // the children, so the drawn sub-line is otherwise silent. The value
                        // strings stay the shipped card's.
                        .accessibilityLabel(HabitsHabitRow.announcement(label: row.label, cue: row.cue))
                        .accessibilityValue(row.marked ? "Completed" : "Not completed")
                        .accessibilityAddTraits(row.marked ? .isSelected : [])
                    }
                }
                if Self.showsHabitsFootnote(habitsState) {
                    Spacer().frame(height: Metrics.habitsFootnoteGap)
                    Text(Self.habitsFootnote(habitsState))
                        .font(TitheTypography.subtitleSmall)
                        .foregroundStyle(TitheDark.ink62)
                        .titheLineBox(.subtitleSmall)
                        .fixedSize(horizontal: false, vertical: true)
                }
                habitsLink(Copy.habitsLink, topPadding: Metrics.habitsLinkTop,
                           action: allHabitsAction)
            }
        }
        .padding(Metrics.cardPad)
        .frame(maxWidth: .infinity, alignment: .leading)
        // `:560` and `:602` carry `border:1px solid hairline` on an
        // auto-height box and set no `box-sizing`, so the border ADDS 2pt to
        // the card. A SwiftUI `.strokeBorder` overlay does not. Measured on
        // `clarHabits`: the card was 366.3pt against the reference's 370.0.
        .padding(Metrics.hairlineWidth)
        .background(
            RoundedRectangle(cornerRadius: Metrics.tailCardRadius)
                .fill(TitheDark.tile)
        )
        .overlay(
            RoundedRectangle(cornerRadius: Metrics.tailCardRadius)
                .strokeBorder(TitheDark.hairline, lineWidth: Metrics.hairlineWidth)
        )
    }

    /// `Tithe Tabs.dc.html:576` — the card's own row: a 26pt mark and the label, and NO
    /// tenure column (the habits view's row has one, this one does not).
    ///
    /// R-1 (FD-57): a non-empty cue draws as a sub-line under the label at `TitheDark.ink62`.
    /// Empty draws nothing, which is every fixture row.
    private func habitsCardRow(_ row: RedesignHabitRowContent) -> some View {
        HStack(spacing: Metrics.habitsRowGap) {
            HabitsMarkCircle(
                marked: row.marked,
                size: Metrics.habitsCircle,
                glyph: Metrics.habitsCheckGlyph
            )
            VStack(alignment: .leading, spacing: HabitsMetrics.cueGap) {
                Text(row.label)
                    .font(Metrics.mediumRow)
                    .foregroundStyle(row.marked ? TitheDark.ink62 : TitheColors.statementInk)
                    .titheLineBox(.bodyMedium15)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if !row.cue.isEmpty {
                    Text(row.cue)
                        .font(HabitsMetrics.romanCue135)
                        .foregroundStyle(TitheDark.ink62)
                        .titheLineBox(.caption13)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(.vertical, Metrics.habitsRowPadV)
    }

    /// `:586` / `:570` — a quiet link plus a 14pt forward arrow at gap 7.
    ///
    /// Plan 7's final-review lesson, applied here: an element that NAVIGATES is a `Button`,
    /// never a drawn row with a tap gesture — a bare row announced as static text with no
    /// activation and no Full Keyboard Access focus. `.plain` keeps the drawn styling and
    /// `.contentShape` makes the whole row, gap included, the hit target.
    private func habitsLink(_ label: String, topPadding: CGFloat,
                            action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: Metrics.habitsLinkGap) {
                Text(label)
                    .font(Metrics.mediumRow)
                    .foregroundStyle(TitheDark.ink80)
                    .titheLineBox(.bodyMedium15)
                HabitsForwardArrow()
                    .stroke(TitheDark.ink80,
                            style: StrokeStyle(lineWidth: Metrics.arrowStroke, lineCap: .round, lineJoin: .round))
                    .frame(width: Metrics.habitsArrow, height: Metrics.habitsArrow)
            }
            .padding(.top, topPadding)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Insights (`:592-598`) and The Audit card (`:601-627`)

    @ViewBuilder
    private var insights: some View {
        // G14: "one insight maximum, absent without meaningful data" — the whole block
        // disappears rather than rendering nothing-shaped.
        if !content.insights.isEmpty {
            VStack(alignment: .leading, spacing: Metrics.insightGap) {
                ForEach(content.insights, id: \.line) { insight in
                    VStack(alignment: .leading, spacing: Metrics.insightTextGap) {
                        Text(insight.line)
                            .font(Metrics.boldInsight)
                            .tracking(TitheTypography.RedesignTracking.stepBody)
                            .foregroundStyle(TitheColors.statementInk)
                            .titheLineBox(.stepBody)
                            .frame(maxWidth: Metrics.insightMeasure, alignment: .leading)
                            .fixedSize(horizontal: false, vertical: true)
                        if let sub = insight.sub {
                            Text(sub)
                                .font(TitheTypography.subtitleMedium)
                                .foregroundStyle(TitheDark.ink70)
                                .titheLineBox(.bodySmall)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }
        }
    }

    private var auditCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                Text(Copy.auditTitle)
                    .font(Metrics.boldCardTitle)
                    .tracking(TitheTypography.RedesignTracking.labelMedium)
                    .foregroundStyle(TitheColors.statementInk)
                    .titheLineBox(.labelMedium)
                    .frame(maxWidth: .infinity, alignment: .leading)
                // Final review (Important 3): a Button, not a bare `.onTapGesture` — the tap
                // opens the shipped `AuditRetakeView`, and VoiceOver read it as static text with
                // no trait, no activation and no Full Keyboard Access focus. `.plain` keeps the
                // drawn styling; the 44pt minimum is the hit target, and the HStack's
                // `.firstTextBaseline` alignment keeps the drawn text on the title's baseline.
                Button(action: retakeAuditAction) {
                    Text(Copy.auditRetake)
                        .font(Metrics.mediumRow)
                        .foregroundStyle(TitheDark.ink80)
                        .titheLineBox(.bodyMedium15)
                        .padding(.vertical, Metrics.auditRetakePadV)
                        .frame(minHeight: Metrics.auditRetakeHitHeight)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            Spacer().frame(height: Metrics.auditHeadGap)
            VStack(alignment: .leading, spacing: Metrics.auditRowGap) {
                ForEach(content.auditRows, id: \.key) { row in
                    HStack(alignment: .firstTextBaseline, spacing: Metrics.auditKeyGap) {
                        Text(row.key)
                            .font(TitheTypography.subtitleSmall)
                            .foregroundStyle(TitheDark.ink70)
                            .titheLineBox(.subtitleSmall)
                            .frame(width: Metrics.auditKeyWidth, alignment: .leading)
                        Text(row.value)
                            .font(Metrics.mediumRow)
                            .foregroundStyle(TitheColors.statementInk)
                            .titheLineBox(.bodyMedium15)
                    }
                }
            }
            if let auditTaken = content.auditTaken {
                Spacer().frame(height: Metrics.auditTakenGap)
                Text(auditTaken)
                    .font(TitheTypography.subtitleSmall)
                    .foregroundStyle(TitheDark.ink62)
                    .titheLineBox(.subtitleSmall)
            }
        }
        .padding(Metrics.cardPad)
        .frame(maxWidth: .infinity, alignment: .leading)
        // `:560` and `:602` carry `border:1px solid hairline` on an
        // auto-height box and set no `box-sizing`, so the border ADDS 2pt to
        // the card. A SwiftUI `.strokeBorder` overlay does not. Measured on
        // `clarHabits`: the card was 366.3pt against the reference's 370.0.
        .padding(Metrics.hairlineWidth)
        .background(
            RoundedRectangle(cornerRadius: Metrics.tailCardRadius)
                .fill(TitheDark.tile)
        )
        .overlay(
            RoundedRectangle(cornerRadius: Metrics.tailCardRadius)
                .strokeBorder(TitheDark.hairline, lineWidth: Metrics.hairlineWidth)
        )
    }

    /// `:481-485` — the record sub-tab, Bold 22 / 1.24 / −0.02em, at full ink.
    ///
    /// *(DATED CORRECTION 2026-09-16 — copy test, Task 2, finding 31.) This read
    /// `"The record" / "Days", … the active one at full ink and the other at `inkFaintest``.
    /// The second sub-tab is cut, so the `inkFaintest` arm of the ternary below no longer has
    /// an input on any route. The ternary is KEPT, not flattened: it is the rule that says the
    /// active sub-tab is the full-ink one, and it is the thing a second sub-tab would need if
    /// the control is ever wired.*
    private var subTabs: some View {
        HStack(spacing: Metrics.subTabGap) {
            ForEach(Copy.subTabs, id: \.self) { name in
                Text(name)
                    .font(TitheTypography.blockTitle)
                    .tracking(TitheTypography.RedesignTracking.blockTitle)
                    .foregroundStyle(name == Copy.activeSubTab ? TitheColors.statementInk : TitheDark.ink62)
                    .titheLineBox(.blockTitle)
            }
        }
    }

    /// `:488-492` — ALL TIME. Neue Haas Medium 11 / 0.22em (`:490`
    /// names no family), NOT Futura; the lens chips two rows below it ARE
    /// Futura, and the reference shows both faces. `:1103`'s initial `scope`
    /// is `'all'`, so ALL TIME is the active one.
    ///
    /// *(DATED CORRECTION 2026-09-16 — copy test, Task 2, finding 32.) The first line read
    /// `AUGUST / ALL TIME`; the month chip is cut. The `.surfaceFaintest` arm below keeps its
    /// place for the same reason the sub-tab ternary does.*
    private var scopes: some View {
        HStack(spacing: Metrics.subTabGap) {
            ForEach(Copy.scopes, id: \.self) { name in
                TitheMicroLabel(name, variant: .surfaceEyebrow,
                                tone: name == content.scope ? .flat : .surfaceFaintest,
                                ink: TitheColors.statementInk)
            }
        }
    }

    /// `:494-524` — the 22pt-radius card.
    private var lensCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: Metrics.lensGap) {
                ForEach(Copy.lenses, id: \.self) { name in
                    let isOn = name == content.lens
                    // FUTURA, explicitly: `:497` names
                    // `font-family:'Futura Cyrillic'` on this chip.
                    TitheMicroLabel(name, tone: isOn ? .flat : .strongDark,
                                    ink: isOn ? TitheDark.ground : TitheColors.statementInk)
                        .padding(.vertical, Metrics.lensPadV)
                        .padding(.horizontal, Metrics.lensPadH)
                        .background(
                            Capsule().fill(isOn ? TitheColors.statementInk : TitheDark.segTrack)
                        )
                }
            }

            Spacer().frame(height: Metrics.lensToFigureGap)

            HStack(alignment: .lastTextBaseline, spacing: Metrics.figureGap) {
                Text(content.figure)
                    .font(TitheTypography.statementHeadline)
                    .tracking(TitheTypography.RedesignTracking.statementHeadline)
                    .monospacedDigit()
                    .lineLimit(1)
                    .foregroundStyle(TitheColors.statementInk)
                    .titheLineBox(.statementHeadline)
                Text(content.figureCaption)
                    .font(TitheTypography.subtitleSmall)
                    .foregroundStyle(TitheDark.ink62)
                    .titheLineBox(.subtitleSmall)
            }

            Spacer().frame(height: Metrics.figureToBarsGap)

            barRow
            if Self.showsStandardTrack(lens: content.lens, scope: content.scope),
               let standardFraction = content.standardFraction, let standardLabel = content.standardLabel {
                standardTrack(fraction: standardFraction, label: standardLabel)
            }
        }
        .padding(Metrics.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: Metrics.cardRadius)
                .fill(TitheDark.tile)
        )
    }

    /// `:506-513` — `height:104px; align-items:flex-end`, 14pt-wide bars with
    /// a 7pt radius, each over a Futura 11 / 0.22em day letter (`:510` names
    /// the face). A zero day is a 4pt TRACK, not a zero bar — the acceptance
    /// line's own rule, in the source's own `Math.max(h, 4)` and its
    /// `fill: h ? accent : trackBg`.
    private var barRow: some View {
        HStack(alignment: .bottom, spacing: Metrics.barGap) {
            ForEach(Array(content.bars.enumerated()), id: \.offset) { _, bar in
                VStack(spacing: Metrics.barLabelGap) {
                    Spacer(minLength: 0)
                    Capsule()
                        .fill(bar.height > 0 ? TitheDark.blue : TitheDark.track)
                        .frame(width: Metrics.barWidth, height: max(bar.height, Metrics.barMinHeight))
                    TitheMicroLabel(bar.day, tone: .surfaceFaintest, ink: TitheColors.statementInk)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .frame(height: Metrics.barRowHeight, alignment: .bottom)
    }

    /// `:514-523` — a 6pt track at `standardPct` with `standardLabel` on the
    /// left and the value on the right. Rendered only under Time + Month; on
    /// `clarNormal` the scope is All time, so it is absent.
    @ViewBuilder
    private func standardTrack(fraction: CGFloat, label: String) -> some View {
        Spacer().frame(height: Metrics.standardGap)
        VStack(alignment: .leading, spacing: Metrics.standardRowGap) {
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(TitheDark.track)
                    Capsule().fill(TitheDark.blue)
                        .frame(width: proxy.size.width * fraction)
                }
            }
            .frame(height: Metrics.standardTrackHeight)
            HStack(spacing: 0) {
                Text(label)
                    .font(TitheTypography.subtitleSmall)
                    .foregroundStyle(TitheDark.ink62)
                    .titheLineBox(.subtitleSmall)
                Spacer(minLength: 0)
                Text(Self.standardPercentText(fraction))
                    .font(TitheTypography.subtitleSmall)
                    .monospacedDigit()
                    .foregroundStyle(TitheColors.statementInk)
                    .titheLineBox(.subtitleSmall)
            }
        }
    }

    /// `:1463`'s own `standardPct: '84%'`, derived from the fraction rather than carried as a
    /// second literal that could drift from it. `0.84 -> "84%"`, matching `Copy.standardPct`
    /// exactly for the fixture's own fraction.
    static func standardPercentText(_ fraction: CGFloat) -> String {
        "\(Int((fraction * 100).rounded()))%"
    }

    /// `:526-540` — the eyebrow, then Future / Fitness / Philanthropy in that
    /// order and never another, each a label/value row over an 8pt track.
    private var whereItWent: some View {
        VStack(alignment: .leading, spacing: 0) {
            TitheMicroLabel(Copy.whereItWent, variant: .surfaceEyebrow, tone: .strongDark,
                            ink: TitheColors.statementInk)
            Spacer().frame(height: Metrics.whereHeadGap)
            VStack(alignment: .leading, spacing: Metrics.splitGap) {
                ForEach(content.splits, id: \.label) { split in
                    VStack(alignment: .leading, spacing: Metrics.splitRowGap) {
                        HStack(alignment: .lastTextBaseline, spacing: 0) {
                            Text(split.label)
                                .font(Metrics.mediumBody)
                                .foregroundStyle(TitheColors.statementInk)
                                .titheLineBox(.bodySmall)
                            Spacer(minLength: 0)
                            Text(split.value)
                                .font(TitheTypography.bodySmall)
                                .foregroundStyle(TitheDark.ink70)
                                .titheLineBox(.bodySmall)
                        }
                        GeometryReader { proxy in
                            ZStack(alignment: .leading) {
                                Capsule().fill(TitheDark.track)
                                Capsule().fill(split.fill)
                                    .frame(width: proxy.size.width * split.fraction)
                            }
                        }
                        .frame(height: Metrics.trackHeight)
                    }
                }
            }
        }
    }

    /// `:542-549` — two 18pt-radius tiles with a 1pt hairline border.
    private var statTiles: some View {
        HStack(spacing: Metrics.tileGap) {
            ForEach(content.stats, id: \.label) { stat in
                VStack(alignment: .leading, spacing: Metrics.tileTextGap) {
                    Text(stat.value)
                        .font(Metrics.boldTile)
                        .tracking(Metrics.boldTileTracking)
                        .foregroundStyle(TitheColors.statementInk)
                        .titheLineBox(.statTile)
                    Text(stat.label)
                        .font(TitheTypography.subtitleSmall)
                        .foregroundStyle(TitheDark.ink70)
                        .titheLineBox(.subtitleSmall)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, Metrics.tilePadV)
                .padding(.horizontal, Metrics.tilePadH)
                .background(
                    RoundedRectangle(cornerRadius: Metrics.tileRadius)
                        .fill(TitheDark.tile)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: Metrics.tileRadius)
                        .strokeBorder(TitheDark.hairline, lineWidth: Metrics.hairlineWidth)
                )
            }
        }
    }

    // MARK: - Copy (verbatim — `Tithe Tabs.dc.html`)

    enum Copy {
        /// `:1433` — the sub-tabs, `record` active by initial state (`:1105`).
        ///
        /// *(DATED CORRECTION 2026-09-16 — copy test, Task 2, finding 31.) The prototype's
        /// second sub-tab is CUT. `subTabs` (`:454-464`) is a `ForEach` of `Text`: no
        /// `Button`, no gesture, and `RedesignClarityTab` wires nothing either. The inactive
        /// label named a view the member cannot open. The ACTIVE label stays — it is the one
        /// thing on this row that tells the member which view they are reading.*
        static let subTabs = ["The record"]
        static let activeSubTab = "The record"
        /// `:1483` — the scopes; `:1103`'s initial `scope` is `'all'`.
        ///
        /// *(DATED CORRECTION 2026-09-16 — copy test, Task 2, finding 32.) The inactive month
        /// scope is CUT, for the same reason and against the same inert `ForEach` (`:468-478`).
        /// The active scope is what names the figure's window, so it stays. `showsStandardTrack`
        /// (`:134-141`) carried the same literal a second time and is corrected with it.*
        static let scopes = ["All time"]
        static let activeScope = "All time"
        /// `:1442` — the lenses; `:1104`'s initial `lens` is `'time'`.
        ///
        /// *(DATED CORRECTION 2026-09-16 — copy test, Task 2, finding 34.) The inactive lens is
        /// CUT. It was drawn as a filled capsule chip — the strongest control affordance on the
        /// card — over nothing (`:483-496`). The active lens stays.*
        static let lenses = ["Time"]
        static let activeLens = "Time"
        /// `:1447-1453` — Time lens at the all-time scope.
        static let figure = "186h 40m"
        static let figureCaption = "reclaimed all time"
        static let whereItWent = "Where it went"
        /// `:1463-1464` — the standard track's own label and value.
        static let standardLabel = "of your 50h standard"
        static let standardPct = "84%"

        static let emptyHeadline = "Your first session starts the record."
        static let emptySub = "What you reclaim, and where it goes, will show here."
        static let emptyCta = "Start reclaiming"

        static let unreadableHeadline = "We can't read your Tithe history right now."
        static let unreadableSub = "Nothing is lost. It just can't be shown yet."
        static let unreadableCta = "Try again"

        // --- Phase 9a: the record's tail (`:560-627`) ---
        /// `:562`, `:1508` (2 of 5 marked, 5 habits), `:1503`, `:586`.
        static let habitsTitle = "Worthy Habits"
        static let habitsCount = "2 of 5 today"
        static let habitsFootnote = "Marked on your word. Never verified."
        /// `Tithe Tabs.dc.html:1503` — the bound card's footnote. The card's
        /// count, rows and link are untouched; this sentence is the whole of
        /// what binding changes here.
        static let habitsBoundFootnote =
            "In the terms. The shield holds past the time until all five are marked."
        static let habitsLink = "All habits"
        /// `:567`, `:568` — the unset card. No count, no footnote.
        static let habitsUnsetLine = "Three questions, and Tithe proposes a few. You keep what fits."
        static let habitsUnsetLink = "Take the values quiz"
        /// `:604`, `:605`, `:615`.
        static let auditTitle = "The Audit"
        static let auditRetake = "Retake"
        static let auditTaken = "Taken 12 July"
    }

    // MARK: - Fixture (the prototype's own `recBars` / `splits` / `subStats`)

    enum Fixture {
        struct Bar {
            let height: CGFloat
            let day: String
        }

        /// `:1455-1460` — the Time lens's own seven heights over `'SMTWTFS'`.
        static let bars: [Bar] = zip([26, 0, 54, 38, 0, 88, 62], Array("SMTWTFS")).map {
            Bar(height: CGFloat($0.0), day: String($0.1))
        }

        struct Split {
            let label: String
            let value: String
            let fraction: CGFloat
            let fill: Color
        }

        /// `:1489-1493` — the all-time scope's own three rows, in the
        /// Future -> Fitness -> Philanthropy order the brand law fixes.
        /// `fill` is `accent` / `A(inkBase, 0.62)` / `A(inkBase, 0.30)`.
        static let splits: [Split] = [
            .init(label: "Future", value: "54h", fraction: 0.43, fill: TitheDark.blue),
            .init(label: "Fitness", value: "41h", fraction: 0.33, fill: TitheDark.ink62),
            .init(label: "Philanthropy", value: "31h", fraction: 0.24, fill: TitheDark.plainRail),
        ]

        struct Stat {
            let value: String
            let label: String
        }

        /// `:1463`'s `standardPct: '84%'` as a fraction.
        static let standardFraction: CGFloat = 0.84

        struct Insight {
            let line: String
            let sub: String
        }

        /// `:1520-1524` — the three insight pairs, in the source's order.
        static let insights: [Insight] = [
            .init(line: "Your attention is clearest before noon.",
                  sub: "18h 34m reclaimed before noon this month."),
            .init(line: "Instagram takes the most from your evenings.",
                  sub: "11 of 14 evening sessions shield it."),
            .init(line: "Your mornings stay yours more often than your evenings.",
                  sub: "9 of 10 mornings ran to the end."),
        ]

        struct AuditRow {
            let key: String
            let value: String
        }

        /// `:1525-1529`.
        static let auditRows: [AuditRow] = [
            .init(key: "Most vulnerable", value: "Evenings, after 9"),
            .init(key: "Where it goes", value: "Instagram, TikTok"),
            .init(key: "What matters", value: "Writing, the early hours"),
        ]

        /// `:1544-1547`.
        static let stats: [Stat] = [
            .init(value: "6h 10m", label: "redirected this week"),
            .init(value: "112h 40m", label: "reclaimed all time"),
        ]
    }

    enum Metrics {
        /// `:433` — `padding:30px 30px 180px`.
        static let columnTop: CGFloat = 30
        static let gutter: CGFloat = 30
        static let subTabGap: CGFloat = 20
        static let subTabsGap: CGFloat = 24
        static let scopesGap: CGFloat = 28
        // Lens card (`:494-524`)
        static let cardRadius: CGFloat = 22
        static let cardPadding: CGFloat = 20
        static let lensGap: CGFloat = 6
        static let lensPadV: CGFloat = 8
        static let lensPadH: CGFloat = 14
        static let lensToFigureGap: CGFloat = 24
        static let figureGap: CGFloat = 10
        static let figureToBarsGap: CGFloat = 18
        // Bar row (`:506-512`)
        static let barRowHeight: CGFloat = 104
        static let barGap: CGFloat = 4
        static let barWidth: CGFloat = 14
        static let barLabelGap: CGFloat = 8
        /// `Math.max(h, 4)` — a monthless day is a 4pt track, never a zero bar.
        static let barMinHeight: CGFloat = 4
        /// `:515-517` — a 22pt spacer, then an 8pt column over a 6pt track.
        static let standardGap: CGFloat = 22
        static let standardRowGap: CGFloat = 8
        static let standardTrackHeight: CGFloat = 6
        // Where it went (`:525-540`)
        static let sectionGap: CGFloat = 44
        static let whereHeadGap: CGFloat = 18
        static let splitGap: CGFloat = 18
        static let splitRowGap: CGFloat = 9
        static let trackHeight: CGFloat = 8
        // Stat tiles (`:541-548`)
        static let statsGap: CGFloat = 34
        static let tileGap: CGFloat = 10
        static let tileRadius: CGFloat = 18
        static let tilePadV: CGFloat = 18
        static let tilePadH: CGFloat = 16
        static let tileTextGap: CGFloat = 6
        static let hairlineWidth: CGFloat = 1

        /// Medium 16 / 1.45 (`:532`) — see `RedesignScheduleScreen.Metrics
        /// .mediumBody` for the same reported §3 table gap.
        static let mediumBody = Font.custom(TitheTypography.Face.medium, size: 16, relativeTo: .subheadline)
        /// Bold 28 / 1.16 / −0.026em (`:545`). 02-TOKENS §3's nearest rung is
        /// `priceFigure` at 26; 28 is a reported table gap, so the font is
        /// inline through §3's own escape hatch and the box is named.
        static let boldTile = Font.custom(TitheTypography.Face.bold, size: 28, relativeTo: .title)
        static let boldTileTracking: CGFloat = -0.728 // 28 × -0.026

        // --- Phase 9a: the record's tail (`:559-627`) ---
        /// `:559`, `:591`, `:600` — the three 48pt spacers.
        static let tailGap: CGFloat = 48
        /// `:560`, `:602` — `padding:20px;border-radius:20px`, 1pt hairline.
        static let cardPad: CGFloat = 20
        static let tailCardRadius: CGFloat = 20
        /// `:572`, `:574`, `:583`, `:586`.
        static let habitsRowsGap: CGFloat = 8
        static let habitsRowPadV: CGFloat = 11
        static let habitsRowGap: CGFloat = 13
        static let habitsFootnoteGap: CGFloat = 12
        static let habitsLinkTop: CGFloat = 12
        /// `:576-577` — the card's circle is 26pt with a 13pt check, one step
        /// smaller than the habits view's 28/14.
        static let habitsCircle: CGFloat = 26
        static let habitsCheckGlyph: CGFloat = 13
        /// `:566`, `:568` — the unset body's own gaps.
        static let habitsUnsetGap: CGFloat = 10
        static let habitsUnsetLinkTop: CGFloat = 14
        /// `:567` — `max-width:30ch` on the unset sentence, resolved against
        /// its own Roman 15.
        static var habitsUnsetMeasure: CGFloat {
            TitheMeasure.ch(30, face: TitheTypography.Face.roman, size: 15)
        }
        /// `:586` — the link's `gap:7` and its 14pt arrow at stroke 1.8.
        static let habitsLinkGap: CGFloat = 7
        static let habitsArrow: CGFloat = 14
        static let arrowStroke: CGFloat = 1.8
        /// `:592`, `:594`, `:595`.
        static let insightGap: CGFloat = 26
        static let insightTextGap: CGFloat = 6
        static let insightMeasure: CGFloat = 310
        /// `:605`, `:607`, `:609`, `:613`, `:614`.
        static let auditRetakePadV: CGFloat = 6
        /// Final review (Important 3). The drawn label is a 21.75pt `.bodyMedium15` box plus
        /// 2 x 6pt — 33.75pt, under the 44pt minimum. The frame raises the HIT TARGET only; the
        /// text keeps its baseline (the row aligns `.firstTextBaseline`) and the card sits below
        /// the at-rest fold on every capture route, so no reference moves.
        static let auditRetakeHitHeight: CGFloat = 44
        static let auditHeadGap: CGFloat = 14
        static let auditRowGap: CGFloat = 11
        static let auditKeyGap: CGFloat = 14
        static let auditKeyWidth: CGFloat = 128
        static let auditTakenGap: CGFloat = 16

        /// Bold 18 / 1.32 / −0.015em — "Worthy Habits" (`:562`) and "The
        /// Audit" (`:604`). §3's 18pt row is `labelMedium`, Medium at the same
        /// 1.32, whose box this borrows (both faces measure 1.000 em).
        /// Reported §3 table gap.
        static let boldCardTitle = Font.custom(TitheTypography.Face.bold, size: 18, relativeTo: .headline)
        /// Bold 20 / 1.24 / −0.02em — an insight line (`:595`). §3's 20pt row
        /// is `stepBody`, Medium at the same 1.24. Reported table gap.
        static let boldInsight = Font.custom(TitheTypography.Face.bold, size: 20, relativeTo: .title3)
        /// Medium 15 / 1.45 — every 15pt row on the card, the link, the audit
        /// value. Box `.bodyMedium15`.
        static let mediumRow = Font.custom(TitheTypography.Face.medium, size: 15, relativeTo: .subheadline)
    }
}

// MARK: - The focus scroll
//
// `Tithe Tabs.dc.html:1088-1094` scrolls the record column so the Worthy
// Habits card leads: `sc.scrollTop = max(0, el.offsetTop - 18)`.
//
// WHY A `Layout` AND NOT A GeometryReader. The first implementation of this
// measured the card's top through a `PreferenceKey` and applied the result as
// an `.offset` from `@State`. It measured correctly and the offset never
// reached the rendered frame: `clarHabits` and `clarHabitsUnset` captured
// BYTE-IDENTICAL, both showing the column's unscrolled top, and both scored
// ~10% against references that show the card at 110pt. A two-pass measurement
// that has to survive a preference round trip is a mechanism with a way to
// silently do nothing; a `Layout` is single-pass and has none.
//
// The scroll is expressed as placement rather than as an offset: the group
// above the focused block is placed so that its BOTTOM edge lands on the focus
// inset, which puts the focused block's top exactly there. Unfocused, the two
// groups stack normally. No state, no round trip, nothing to settle.
private struct FocusScrollColumn: Layout {
    /// `nil` = unscrolled (`clarNormal`). Otherwise the point at which the
    /// second group's top edge is placed, measured inside this container.
    let focusInset: CGFloat?

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 0
        let height = subviews.reduce(CGFloat(0)) {
            $0 + $1.sizeThatFits(ProposedViewSize(width: width, height: nil)).height
        }
        return CGSize(width: width, height: proposal.height ?? height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let width = bounds.width
        let heights = subviews.map {
            $0.sizeThatFits(ProposedViewSize(width: width, height: nil)).height
        }
        // `max(0, …)` is `:1093`'s own clamp: a column short enough that the
        // focused block already sits at or below the inset does not scroll.
        let above = heights.first ?? 0
        var y = bounds.minY
        if let focusInset { y -= max(0, above - focusInset) }
        for (index, view) in subviews.enumerated() {
            view.place(at: CGPoint(x: bounds.minX, y: y),
                       proposal: ProposedViewSize(width: width, height: heights[index]))
            y += heights[index]
        }
    }
}

#Preview("clarNormal") { RedesignClarityScreen(state: .normal) }
#Preview("clarHabits") { RedesignClarityScreen(state: .normal, focus: .habits) }
#Preview("clarHabitsUnset") { RedesignClarityScreen(state: .normal, focus: .habits, habitsState: .unset) }
#Preview("clarEmpty") { RedesignClarityScreen(state: .empty) }
#Preview("clarUnread") { RedesignClarityScreen(state: .unreadable) }
