import SwiftUI

// MARK: - Phase 7 — Obligation (4 screens)
//
// `_claude_code/screens/07-obligation.md`. Four nodes, all on
// `Tithe Prototype.dc.html`'s own `isNew` shell (`:532-535` list them as
// `'NEW'`); node definitions at `:1429-1483`.
//
// VOICE. Nothing here scolds and nothing here is a fine. (`obLapsed` moved to Home's card in
// step 2 Task 8, and states its consequence as a fact there.) `ledger`
// carries status in the WORD, never in colour: lapsed is not red, settled is
// not green, and only PENDING is tinted, because pending is the only status
// still moving. Every string below is byte-identical to the prototype.
//
// BOUNDARY: router-only visual, exactly like Phases 1-6. Nothing in this file
// imports, reads or writes `ObligationService`, `ConsequenceService`,
// `LinkedAccountStore`, Dwolla, Plaid or StoreKit; every action is a fixture
// callback that moves nothing. `obDebtSettle` renders the member's OWN set
// Tithe amount as a fixture value and wires no routing — the FD-6 question
// (whether "Give instead" may route a Future Tithe to a cause) is founder-
// gated and is NOT answered here. Pinned, not asserted, by
// `ObligationScreensPinTests.testPhase7NeverTouchesTheMoneyPathOrTheObligationEngine`.

// MARK: - `obLapsed` (retired as a screen, step 2 Task 8)
//
// The founder's v2 (`rulings-v2/H2b Home.jpg`, rulings 2026-09-29): "Same pattern as H2 ... The
// old full-screen headline and the "View details" button are removed; the details are now in the
// sheet." H2b is `RedesignHomeScreen`'s `.actionOutstanding` card with `outstandingIsLapsed`; its
// P-99 body moved to `RedesignHomeScreen.Copy.lapsedBody`. The `obLapsed` router node draws that.

// MARK: - ObDebtSettleScreen (`obDebtSettle`)

/// `Tithe Prototype.dc.html:1429-1445`: `back: true`, `gap: '20px'`, eyebrow
/// "Carried 10 days", headline "Choose how to settle it.", a two-card
/// `swipeCards` deck, CTA "Continue".
///
/// GUTTER 34, NOT 24 — a reported spec/markup divergence.
/// `07-obligation.md` says "All four screens use gutter 24". The node sets NO
/// `gutter` key, so the shell's own default applies (`gutter: d.gutter ||
/// '34px'`, `:855`), and `reference/obDebtSettle.png` agrees: its CTA pill
/// spans x 34.0-367.5pt where the other three screens' pills span
/// 24.0-377.5pt (measured this session on the shipped reference PNGs, not
/// inferred). Ground truth wins per `07-DECISIONS.md` §1; the doc line is
/// reported for correction, not silently followed.
///
/// STATEMENT BY DERIVATION, same as `obLapsed`: `swipeCards` is not one of
/// `:754`'s nine `hasBlock` blocks, so `stmt` is true — 38pt headline, head
/// gap 16, eyebrow ink `rgba(245,241,234,0.62)` (`:860`), CTA block with no
/// top padding. The node IS in `:748`'s `centeredFlow` array, so the head is
/// centred and the content top is 142.
///
/// FD-6 IS NOT ANSWERED HERE. "Give instead" shows the member's own set Tithe
/// ($25, the fixture) because that is what the markup renders. Whether that
/// routing is permitted is founder-gated; this view wires nothing and the
/// deck's selection is local visual state.
struct ObDebtSettleScreen: View {
    /// The deck's two cards, in the deck's own order — same shape plan 5 gave
    /// `FitnessExitScreen.Choice`, so the parent learns which one "Continue"
    /// applies to without this screen naming an engine type.
    enum Choice: Int, CaseIterable {
        case carryForward = 0
        case giveInstead = 1

        init(cardIndex: Int) { self = Choice(rawValue: cardIndex) ?? .carryForward }
    }

    let carryValue: String
    let giveValue: String
    var eyebrow: String = Copy.eyebrow
    var continueAction: (Choice) -> Void = { _ in }
    var backAction: () -> Void = {}

    @State private var selected = 0

    var body: some View {
        ZStack {
            TitheGroundScreen(
                ground: .dark,
                contentTop: .centered,
                gutter: .standard,
                justify: .fill
            ) {
                VStack(spacing: 0) {
                    VStack(spacing: Metrics.headGap) {
                        TitheMicroLabel(
                            eyebrow,
                            tone: .flat,
                            ink: TitheColors.statementInk.opacity(Metrics.eyebrowOpacity)
                        )
                        Text(Copy.headline)
                            .font(TitheTypography.statementHeadline)
                            .tracking(TitheTypography.RedesignTracking.statementHeadline)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(TitheColors.statementInk)
                            .titheLineBox(.statementHeadline)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity)

                    Spacer().frame(height: Metrics.gap)

                    TitheSwipeDeck(cards: Copy.cards(carry: carryValue, give: giveValue), onSettle: { selected = $0 })
                        .frame(maxHeight: .infinity)

                    Spacer().frame(height: Metrics.gap)

                    TithePillButton(Copy.cta, action: { continueAction(Choice(cardIndex: selected)) })
                        .padding(.top, Metrics.ctaBlockTopPadding)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
            TitheSessionChrome(backAction: backAction)
        }
    }

    /// Byte-identical to `:1429-1445`.
    enum Copy {
        static let eyebrow = "Carried 10 days"
        static let headline = "Choose how to settle it."
        static let cta = "Continue"

        /// EXACTLY TWO, in the source's own order. The carry card shows NATIVE
        /// UNITS (`this.group(s.target) + ' ' + s.unit`) — a Fitness
        /// obligation never shows dollars. "Give instead" exists ONLY at ten
        /// days carried (`07-obligation.md`'s own acceptance line); it must not
        /// appear on `fitnessExit`, and `FitnessExitScreen.Copy.cards` — the
        /// only other deck in the app — offers "Keep reclaiming" instead,
        /// verified by reading it, not assumed.
        static func cards(carry: String, give: String) -> [TitheSwipeDeck.Card] {
            [
                .init(
                    name: "Carry it forward",
                    value: carry,
                    line: "Stays open. No deadline changes.",
                    icon: .carry
                ),
                .init(
                    name: "Give instead",
                    value: give,
                    line: "Settled now, to a cause of your choosing.",
                    icon: .give
                ),
            ]
        }
    }

    enum Metrics {
        /// `headGap: stmt ? '16px' : '11px'` — stmt derives true.
        static let headGap: CGFloat = 16
        /// The node's own `gap: '20px'`.
        static let gap: CGFloat = 20
        /// `ctaPad: stmt ? '0px' : '20px'`.
        static let ctaBlockTopPadding: CGFloat = 0
        /// `eyebrowInk: stmt ? 'rgba(245,241,234,0.62)' : inkFaint` (`:860`).
        static let eyebrowOpacity: Double = 0.62
    }
}

// MARK: - FulfillScreen (`fulfill`, B4)

/// The transfer sheet, B4 (step 2, Task 8b; the founder's v2 `rulings-v2/H2 sheet.jpg` and
/// `H2b sheet.jpg`, rulings 2026-09-29): "Large detent only. Espresso surface #2E1F13 with a 28pt
/// top radius, matching G2e. Headline "Move it into %@." Rows: Amount and From. Footnote: "Tithe
/// checks once each time you open it. It cannot move the money for you." Pill: "I've made the
/// transfer". "Confirm on my word" shows only where B4 already shows it today."
///
/// `HomeView` presents it as a sheet from the H2 / H2b card's pill, and only from there (the one
/// DEBUG capture seed aside). The sheet's grabber dismisses it, so the screen draws no back
/// chevron. Left-aligned at the handoff's 28pt column, top to bottom: the headline, the not-linked
/// sub (D7), the rows separated by air (D8: no lines), the footnote, then the glass pill and the
/// quiet link at the foot.
///
/// D7 (accepted): with nothing linked the headline names the resolver's destination ("Move it into
/// your financial future." when no name is on record), today's not-linked sub stays because it
/// says why no check can run, and only the Amount row is drawn (there is no From to show, and an
/// empty row is never drawn).
///
/// ATTESTED IS NOT VERIFIED. "I've made the transfer" produces a PENDING record (`-> obPending`);
/// "Confirm on my word" produces an attested one that is never presented as verified. Both are
/// callbacks here and settle nothing; `RedesignFulfillFlow` owns the two shipped calls.
struct FulfillScreen: View {

    /// Whether a destination account is linked, from `settlementService.hasLinkedDestination`
    /// through `RedesignObligationMapping.fulfillLinkState`.
    enum LinkState: Equatable {
        case linked, notLinked
    }

    var linkState: LinkState = .notLinked
    let amount: String
    /// The member's real rows (`RedesignObligationMapping.fulfillRows`). `nil` (the fixture
    /// route's default) draws `Copy.rows(for:amount:)`.
    var rows: [TitheMoveRows.Row]? = nil
    var transferAction: () -> Void = {}
    var attestAction: () -> Void = {}
    /// The shipped rule (`RedesignObligationMapping.attestVisible`): the quiet "Confirm on my word"
    /// link renders only where the witness cannot operate, or once the seven days have passed.
    /// Defaults true so the fixture route draws it; the flow supplies the live answer.
    var attestVisible: Bool = true
    /// Non-nil while `RedesignFulfillFlow` awaits the shipped `settle`/`attestWithLiveCapability`
    /// call: the VoiceOver label the shipped `FulfillSheet` already uses for the same wait
    /// (`Tithe/Screens/LedgerView.swift:740`, "Checking for your transfer"), not new copy.
    var workingLabel: String? = nil
    /// Fix round 1 (review finding 8): true while the check runs. Only the pill shows it, at the
    /// 55% "inert CTA" rung (fix round 2); nothing else on the sheet dims.
    var working: Bool = false
    /// Fix round 1 (controller ruling A): the refused state. P-98, handed in by the flow after a
    /// failed check, drawn once above the pill while the pill stays enabled. `nil` draws nothing.
    var notice: String? = nil
    /// Hunt #20 (2026-09-20). A charity obligation is not a bank transfer: the gift's words come
    /// in from `RedesignObligationMapping.fulfillCopy` (its gift arm, unchanged in step 2), which
    /// omits the sub and the footnote rather than replacing them. Every default is the Future
    /// screen's own.
    var headlineOverride: String? = nil
    var subVisible: Bool = true
    var footnoteVisible: Bool = true
    /// Step 3, Task 15 (Q21): the gift's own footnote, P-142 "The gift opens on Every.org. Tithe
    /// never touches it."; nil draws the transfer's `Copy.footnote`.
    var footnoteOverride: String? = nil
    var ctaOverride: String? = nil
    /// U-12 (P-60, final 2026-09-22). "N days left to move it." for a Future record inside its
    /// window, drawn as a fine-print line above the footnote; `nil` omits it (Do-NOT #8). Her v2
    /// sheet does not draw it; it is kept and raised in the Task 8 report.
    var windowLabel: String? = nil
    /// The one resolved destination the headline names (`DestinationNaming.destination`, through
    /// `RedesignObligationMapping.fulfillCopy`). The default is the rulings' own fallback, never a
    /// bank's name (Task 4b/5 review).
    var destination: String = DestinationNaming.noAccountFallback

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(headlineOverride ?? Copy.headline(for: linkState, destination: destination))
                .font(TitheTypography.homeIdleHeadline)
                .tracking(TitheTypography.RedesignTracking.homeIdleHeadline)
                .foregroundStyle(TitheDark.ink)
                .titheLineBox(.homeIdleHeadline)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)

            // Copy test, Task 3 (FD-85): `.linked` carries no sub; the footnote states the
            // cadence. `.notLinked` keeps its sub (D7): it says why no check can run.
            if subVisible, let sub = Copy.sub(for: linkState) {
                Text(sub)
                    .font(TitheTypography.bodySmall)
                    .foregroundStyle(TitheDark.ink75)
                    .titheLineBox(.bodySmall)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, Metrics.subGap)
            }

            VStack(alignment: .leading, spacing: 0) {
                ForEach(rows ?? Copy.rows(for: linkState, amount: amount)) { row in
                    sheetRow(row)
                }
            }
            .padding(.top, Metrics.rowsGap)

            if let windowLabel, !windowLabel.isEmpty {
                Text(windowLabel)
                    .font(TitheTypography.subtitleSmall)
                    .foregroundStyle(TitheDark.ink70)
                    .titheLineBox(.subtitleSmall)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, Metrics.footnoteGap)
            }

            if footnoteVisible {
                Text(footnoteOverride ?? Copy.footnote)
                    .font(TitheTypography.subtitleSmall)
                    .foregroundStyle(TitheDark.ink70)
                    .titheLineBox(.subtitleSmall)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, Metrics.footnoteGap)
            }

            Spacer(minLength: Metrics.ctaMinimumGap)

            if let notice, !notice.isEmpty {
                Text(notice)
                    .font(TitheTypography.Handoff.labelStrong)
                    .foregroundStyle(TitheDark.ink)
                    .titheLineBox(.bodyMedium)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.bottom, Metrics.noticeGap)
                    .accessibilityLabel(notice)
                    .onAppear { AccessibilityNotification.Announcement(notice).post() }
            }

            // Step 3, Task 15 (Q22): the check in flight is said on the sheet, not only to
            // VoiceOver: P-144 above the dimmed pill, as the board's B4 Checking draws it.
            if working {
                Text(Copy.checkingLine)
                    .font(TitheTypography.linkMedium16)
                    .foregroundStyle(TitheDark.ink70)
                    .titheLineBox(.homeLink)
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, Metrics.noticeGap)
                    .accessibilityHidden(true)   // the pill's own label already says it
            }

            VStack(spacing: Metrics.ctaBlockGap) {
                // Ruling A-3's de-duplication: `RedesignFulfillFlow.claim` plays
                // `TitheHaptics.action()` on this tap inside its double-tap latch, so the pill
                // defers. `attestAction` rides a `TitheQuietLink`, which plays nothing of its own.
                // Fix round 2 (measured): `enabled: false` stacks SwiftUI's own disabled dimming on
                // the pill's 55% ink (the label read ~32% on the tile), under the floor. So the pill
                // stays enabled and the checking state is the "inert CTA" rung, `inkQuietAlpha`
                // (0.55), on the pill alone; taps are held by the flow's `allowsHitTesting(!working)`
                // and `claim()`'s own `working` guard.
                TithePillButton(ctaOverride ?? Copy.cta, style: .glass, haptic: .none, action: transferAction)
                    .opacity(working ? TitheDark.inkQuietAlpha : 1)
                    // 2026-09-20 (hunt #20): the fallback is the SIGHTED label, which is
                    // `ctaOverride` wherever one is supplied.
                    .accessibilityLabel(workingLabel ?? ctaOverride ?? Copy.cta)
                if attestVisible {
                    // Fix plan A Task 2 (ruling R-A). `RedesignFulfillFlow.attest` plays
                    // `action()` into this closure; the link defers.
                    TitheQuietLink(Copy.secondary, haptic: .none, action: attestAction)
                }
            }
            .frame(maxWidth: .infinity)
        }
        .padding(.horizontal, Metrics.gutter)
        .padding(.top, Metrics.contentTop)
        .padding(.bottom, Metrics.bottomPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        // At AX5 the column is taller than the sheet; `TitheAccessibilitySizeFallback` scrolls it
        // there and is a no-op at every standard size.
        .titheAccessibilitySizeFallback()
        .background(TitheDark.tile.ignoresSafeArea())
        .preferredColorScheme(.dark)
    }

    /// One row: the key at 16 / 75% on the left, the value on the right, the Amount's value at
    /// Bold 30 (the Home card's amount rung) and every other value at Medium 16. D8: rows are
    /// separated by air (`Metrics.rowPadding` above and below), never by a line.
    private func sheetRow(_ row: TitheMoveRows.Row) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            Text(row.key)
                .font(TitheTypography.bodySmall)
                .foregroundStyle(TitheDark.ink75)
                .titheLineBox(.bodySmall)
            Spacer(minLength: Metrics.rowKeyValueGap)
            if row.key == Copy.amountKey {
                Text(row.value)
                    .font(TitheTypography.homeTitleHeadline)
                    .tracking(TitheTypography.RedesignTracking.homeTitleHeadline)
                    .foregroundStyle(TitheDark.ink)
                    .titheLineBox(.homeTitleHeadline)
            } else {
                Text(row.value)
                    .font(TitheTypography.linkMedium16)
                    .foregroundStyle(TitheDark.ink)
                    .multilineTextAlignment(.trailing)
                    .titheLineBox(.bodySmall)
            }
        }
        .padding(.vertical, Metrics.rowPadding)
        .accessibilityElement(children: .combine)
    }

    enum Copy {
        static let footnote = "Tithe checks once each time you open it. It cannot move the money for you."
        static let cta = "I've made the transfer"
        /// Step 3, Task 15. P-141 (FINAL): the not-linked sheet's primary opens the link flow.
        static let linkCTA = "Link the account"
        /// P-142 (FINAL): the gift's footnote.
        static let giftFootnote = "The gift opens on Every.org. Tithe never touches it."
        /// P-143 (FINAL): the gift's cause row.
        static let toKey = "To"
        /// P-144 (FINAL): the check in flight, drawn (it was VoiceOver only).
        static let checkingLine = "Checking for your transfer"
        static let secondary = "Confirm on my word"
        /// The row keys, the fixture route's and the mapping's (`RedesignObligationMapping
        /// .fulfillRows`): one declaration each, so the Amount row's figure styling cannot drift
        /// from the word that names it.
        static let amountKey = "Amount"
        static let fromKey = "From"

        /// B4 (step 2 rulings, addendum 36): "Move it into %@.", filled by
        /// `DestinationNaming.destination`. D7 (accepted): the not-linked sheet reads the same
        /// headline, so with no name on record it reads "Move it into your financial future.".
        static let linkedHeadlineFormat = "Move it into %@."

        /// The same words for both link states since D7; `state` stays in the signature beside
        /// `sub(for:)` and `rows(for:amount:)`, which do differ.
        static func headline(for state: LinkState, destination: String) -> String {
            String(format: linkedHeadlineFormat, destination)
        }

        /// Copy test, Task 3 (FD-85, 2026-09-16): `.linked` carries no sub; the footnote states
        /// the cadence. `.notLinked` keeps its sentence (D7): it states why no check can run.
        static func sub(for state: LinkState) -> String? {
            switch state {
            case .linked: return nil
            case .notLinked: return "Tithe cannot see it arrive until the account is linked."
            }
        }

        /// Her sheet's rows (v2): Amount, then From. D7: not linked draws the Amount row alone.
        /// The fixture's "Chase Checking" is her sheet's own From.
        static func rows(for state: LinkState, amount: String) -> [TitheMoveRows.Row] {
            switch state {
            case .linked:
                return [.init(amountKey, amount), .init(fromKey, "Chase Checking")]
            case .notLinked:
                return [.init(amountKey, amount)]
            }
        }
    }

    /// Measured at 402pt on `rulings-v2/H2 sheet.jpg` and `H2b sheet.jpg` (2026-09-29): the sheet
    /// starts at 66pt, the headline's ink at 133pt, rows 63 and 53pt tall, the footnote's ink at
    /// 385pt, the pill's foot 41pt above the screen's foot.
    enum Metrics {
        /// The handoff's column.
        static let gutter: CGFloat = 28
        /// Sheet top to the headline's line top.
        static let contentTop: CGFloat = 62
        static let subGap: CGFloat = 14
        /// The headline's last line to the first row.
        static let rowsGap: CGFloat = 20
        /// Each row's air above and below (D8: no lines between rows).
        static let rowPadding: CGFloat = 15
        static let rowKeyValueGap: CGFloat = 16
        static let footnoteGap: CGFloat = 20
        static let ctaMinimumGap: CGFloat = 24
        /// 00-SHELL CTA block `gap:8px`.
        static let ctaBlockGap: CGFloat = 8
        /// P-98 to the pill (the refused state).
        static let noticeGap: CGFloat = 16
        /// The pill's foot to the sheet's safe-area foot.
        static let bottomPadding: CGFloat = 8
    }
}

// MARK: - LedgerScreen (`ledger`)

/// `Tithe Prototype.dc.html:1471-1483`: `gutter: '24px'`, `gap: '20px'`,
/// headline "Every Tithe.", five `rows`, CTA "Done".
///
/// NOT a statement screen (`rows` is a `hasBlock` block): 34pt title headline,
/// head gap 11 — there is no sub here — content top-anchored at 124, CTA block
/// padding-top 20.
///
/// STATUS IS A WORD, NOT A COLOUR. Five distinct statuses render — Pending,
/// Verified, Settled, On your word, Lapsed — and only PENDING is tinted
/// (`tone: '#A8C8E6'`), because pending is the only one still moving. Lapsed
/// is NOT red; settled is NOT green. "On your word" is the attested status and
/// never reads "Verified": they are two different rows in the source and two
/// different words here.
///
/// The `rows` block is `TitheFactCell(style: .tile, emphasis: .label)` — the
/// same primitive `linkComplete`/`startingSchedule` already use for this exact
/// markup (`:353-368`), extended this phase with a `valueInk` parameter for
/// the one tinted row rather than forked.
struct LedgerScreen: View {
    var rows: [RedesignLedgerRow] = RedesignLedgerRow.fixture
    var doneAction: () -> Void = {}
    var backAction: () -> Void = {}
    /// Fix plan A Task 2 (gap-audit row A8). The empty ledger's one line, passed in as DATA:
    /// this file is router-only visual and `ObligationScreensPinTests
    /// .testPhase7NeverTouchesTheMoneyPathOrTheObligationEngine` bans `CopyBank` here, so
    /// `RedesignLedgerFlow` (Integration, where shipped types are allowed) supplies the shipped
    /// `CopyBank.Ledger.empty`. Empty on the fixture route, which has rows and never reads it.
    var emptyLine: String = ""

    var body: some View {
        ZStack {
            TitheGroundScreen(
                ground: .dark,
                contentTop: .standard,
                gutter: .dense,
                justify: .fill
            ) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(Copy.headline)
                        .font(TitheTypography.headlineBold)
                        .tracking(TitheTypography.RedesignTracking.headlineBold)
                        .foregroundStyle(TitheColors.creamInk)
                        .titheLineBox(.headlineBold)
                        .fixedSize(horizontal: false, vertical: true)

                    Spacer().frame(height: Metrics.gap)

                    // Fix plan A Task 2 (gap-audit row A8). Two defects, one shape.
                    //
                    // 1. The rows sat in a `TitheGroundScreen` with no scroll of its own, so a
                    //    member with more Tithes than fit the column simply could not see the
                    //    rest of their own record — it clipped, silently.
                    // 2. An EMPTY ledger drew the headline over nothing at all, while
                    //    `CopyBank.Ledger.empty` ("Your tithes will appear here.") sat unused on
                    //    the redesign route. Do-NOT #9: the empty state is its own state.
                    //
                    // CORRECTED 2026-09-15 (fix round 1, ruling R-U). The comment that stood here
                    // claimed "no row and no control moved" and read the pair's 3,786 differing
                    // pixels as antialiasing inside a scroll layer. Half of that was false and is
                    // recorded as such: the pair's max channel delta is 207, not 1 — whole glyph
                    // edges appear in one capture and not the other — and the best-fit vertical
                    // shift is −0.45 device px. The rows really did move, sub-pixel.
                    //
                    // MEASURED, twice. Ruling R-U named plan 8's shape (`GeometryReader` →
                    // `ScrollView` → a floor `Layout` reporting `max(natural, regionHeight)`;
                    // `HabitsContentBlocks.swift:1015-1032`). Applied here it changed NOTHING:
                    // the pair still differed in exactly 3,786 px, best-fit dy still 0. That
                    // identifies the cause, and it is not the proposal the column resolves
                    // against — it is the scroll layer itself. A `ScrollView` hosts its content
                    // in its own rasterised layer, and text laid out at a fractional y renders
                    // one sub-pixel differently there than it does drawn straight into the
                    // column. No floor can fix that, because the floor is inside the layer.
                    //
                    // So the scroll is GATED ON OVERFLOW rather than always present.
                    // `ViewThatFits(in: .vertical)` measures the first candidate's ideal height
                    // against the space the column actually has: a record that FITS renders the
                    // shipped shape exactly — the same rows column, the same
                    // `Spacer(minLength: gap)` that reproduced the shell's `flex:1`, no scroll
                    // view anywhere in the tree, `ledger` byte-identical by `cmp` — and a record
                    // that does not fit falls through to plan 8's shape, which is where the floor
                    // earns its keep. One structure, two regimes, and the regime a member with
                    // five Tithes sees is the one the reference PNG holds.
                    if rows.isEmpty {
                        Text(emptyLine)
                            .font(TitheTypography.bodyMedium)
                            .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.soft))
                            .titheLineBox(.bodyMedium)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: Metrics.gap)
                    } else {
                        ViewThatFits(in: .vertical) {
                            VStack(alignment: .leading, spacing: 0) {
                                rowsColumn
                                // The `rows` container is `flex:1` in the shell (`:354`), so it
                                // eats the free space and the CTA's own `margin-top:auto`
                                // resolves to nothing. ONE flexible spacer reproduces both at
                                // once; its `minLength` is the column's own `gap`. Verbatim the
                                // pre-Task-2 shape, which is why this arm is byte-identical.
                                Spacer(minLength: Metrics.gap)
                            }
                            GeometryReader { proxy in
                                ScrollView(.vertical) {
                                    LedgerScrollFloor(regionHeight: proxy.size.height) { rowsColumn }
                                }
                                .scrollIndicators(.hidden)
                                .scrollBounceBehavior(.basedOnSize)
                            }
                        }
                    }

                    TithePillButton(Copy.cta, action: doneAction)
                        .padding(.top, Metrics.ctaBlockTopPadding)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
            TitheSessionChrome(backAction: backAction)
        }
    }

    /// The rows themselves, extracted so the two `ViewThatFits` candidates above render ONE
    /// column rather than two transcriptions of it.
    private var rowsColumn: some View {
        VStack(spacing: Metrics.rowGap) {
            ForEach(rows) { row in
                TitheFactCell(.init(
                    row.label,
                    row.status,
                    note: row.note,
                    style: .tile,
                    emphasis: .label,
                    tone: row.isPending ? .flat : .soft,
                    valueInk: row.isPending ? TitheColors.skye : nil
                ))
            }
        }
    }

    enum Copy {
        static let headline = "Every Tithe."
        static let cta = "Done"
    }

    enum Metrics {
        /// The node's own `gap: '20px'`.
        static let gap: CGFloat = 20
        /// `:354` — the rows column's own `gap:9px`.
        static let rowGap: CGFloat = 9
        /// `ctaPad: stmt ? '0px' : '20px'`.
        static let ctaBlockTopPadding: CGFloat = 20
    }
}

/// **Fix plan A Task 2, fix round 1 (ruling R-U).** The one-subview host between `LedgerScreen`'s
/// scroll view and its rows column, on the OVERFLOWING arm only.
///
/// CORRECTED 2026-09-15 (fix round 2, ruling R-AF). The comment that stood here credited this
/// host with the fixture's byte-identity — "five fixture rows therefore resolve identically to
/// before (`ledger` byte-identical by `cmp`)". That is not what happens and the measurement says
/// so: with this host in place the pair still differed in 3,786 px at max channel delta 207,
/// exactly as it had without it. The five fixture rows FIT, so they take `ViewThatFits`'s FIRST
/// candidate and never reach this host at all — that is what makes `ledger` byte-identical, and
/// this type has nothing to do with it.
///
/// What it does do is keep a record that does NOT fit honest. A `ScrollView` proposes an
/// UNBOUNDED height to its content, so a column inside one is asked "how tall do you want to be?"
/// rather than "here is the region, fit in it". This host proposes the region height and reports
/// whichever is taller — the region, or the height the rows insisted on because they could not
/// fit — so an overflowing column is exactly as tall as its content and scrolls through it.
///
/// A SIBLING of `HabitsScrollFloor` (`HabitsContentBlocks.swift:1015-1032`), not an import of it:
/// `ObligationScreensPinTests` keeps this file clear of the other phases' symbols, and the two
/// hosts are eight lines each. Same shape, same reason, stated twice on purpose.
struct LedgerScrollFloor: Layout {
    let regionHeight: CGFloat

    /// The natural height is measured against an UNBOUNDED height, not against `regionHeight`.
    /// That is the one place this differs from `HabitsScrollFloor`, and it is measured, not a
    /// transcription slip: a ledger row's label WRAPS (`$10 to American Red Cross` is two lines),
    /// and a `VStack` handed a height smaller than its content compresses the compressible
    /// children to fit — so measuring against the region made that row truncate to
    /// `$10 to American Red Cro…` inside the scroll, where it wrapped outside it. Seen in the
    /// 15-row diagnostic capture, fixed here.
    ///
    /// CORRECTED 2026-09-16 (whole-plan fix wave, ruling W-4). This closed with "The Habits
    /// column has no wrapping child and never hit it", which Task 4b then measured and
    /// disproved: its 15-row diagnostic gave the Habits arms wrapping children on every row
    /// (the habit label, the proposal label, the two-line cue) and NOTHING truncated
    /// (`t4b-overflow-diag-habView.png`, `t4b-overflow-diag-habProposal.png`). The reason is
    /// the mechanism, not the absence of wrapping: `HabitsScrollFloor`'s subview is
    /// `HabitsFlexColumn`, which measures every `.content` child with
    /// `ProposedViewSize(width: width, height: nil)` — UNBOUNDED — and places it at exactly that
    /// natural height, so the region height it receives is spent on its own spacer arithmetic
    /// and never reaches a text child. This host's subview is a bare `VStack`, with nothing in
    /// between to do that, which is why the measurement has to be unbounded HERE. Two distinct
    /// scroll idioms, not one idiom with a lucky exception.
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 0
        let natural = subviews.first?
            .sizeThatFits(ProposedViewSize(width: width, height: nil)).height ?? 0
        return CGSize(width: width, height: max(natural, regionHeight))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let view = subviews.first else { return }
        view.place(at: CGPoint(x: bounds.minX, y: bounds.minY),
                   anchor: .topLeading,
                   proposal: ProposedViewSize(width: bounds.width, height: bounds.height))
    }
}

/// One ledger row. A plain, non-DEBUG value type — same "must compile in
/// Release" reasoning `RedesignScheduleRow` already established; the fixture
/// VALUES live on `fixture` below, which mirrors the prototype's own literal
/// array rather than reaching into `ScreenFixtures` for numbers the markup
/// states directly.
struct RedesignLedgerRow: Identifiable, Equatable {
    let id = UUID()
    let label: String
    /// The status WORD. Rendered uppercase by `TitheMicroLabel`'s `.value`
    /// rung, matching the markup's own `text-transform:uppercase` — the data
    /// stays sentence case, as the source writes it.
    let status: String
    let note: String
    /// Only pending is tinted. Modelled as a flag rather than a stored colour
    /// so the "one status is still moving" rule lives in one place and a row
    /// cannot be given an arbitrary hue at a call site.
    let isPending: Bool

    static func == (lhs: RedesignLedgerRow, rhs: RedesignLedgerRow) -> Bool {
        lhs.label == rhs.label && lhs.status == rhs.status
            && lhs.note == rhs.note && lhs.isPending == rhs.isPending
    }

    /// `Tithe Prototype.dc.html:1474-1478` verbatim, in the source's own
    /// order. Note the third row is a FITNESS obligation and shows native
    /// units ("1,500 steps"), never a dollar amount — `05-VISUAL-
    /// VERIFICATION.md`'s own checklist line and CLAUDE.md's Do-NOT #12.
    static let fixture: [RedesignLedgerRow] = [
        .init(label: "$25 to savings", status: "Pending", note: "Opened 2 hours ago", isPending: true),
        .init(label: "$25 to savings", status: "Verified", note: "Aug 18", isPending: false),
        .init(label: "1,500 steps", status: "Settled", note: "Aug 14", isPending: false),
        .init(label: "$10 to American Red Cross", status: "On your word", note: "Aug 9", isPending: false),
        .init(label: "$25 to savings", status: "Lapsed", note: "Aug 2", isPending: false),
    ]
}

// `#Preview` is NOT implicitly DEBUG-only — it expands in Release too, so a preview
// that names the `#if DEBUG` `ScreenFixtures` breaks the Release build exactly the way
// a property default did. The previews stay fixture-driven; the fence is what keeps
// them out of Release (integration plan Part 1, Task 1).
#if DEBUG
#Preview("obDebtSettle") {
    ObDebtSettleScreen(carryValue: ScreenFixtures.fitnessStepTargetLabel,
                       giveValue: ScreenFixtures.futureAmountLabel)
}
#Preview("fulfill, not linked") {
    FulfillScreen(linkState: .notLinked, amount: ScreenFixtures.futureAmountLabel)
}
#Preview("fulfill, linked") {
    FulfillScreen(linkState: .linked, amount: ScreenFixtures.futureAmountLabel)
}
#Preview("ledger") { LedgerScreen() }
#endif
