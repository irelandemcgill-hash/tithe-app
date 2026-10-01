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

            // R1 (step 3 picture fixes, T4, 2026-09-30): the days-left line and the footnote are
            // sentences, at 16.
            if let windowLabel, !windowLabel.isEmpty {
                Text(windowLabel)
                    .font(TitheTypography.bodySmall)
                    .foregroundStyle(TitheDark.ink70)
                    .titheLineBox(.bodySmall)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, Metrics.footnoteGap)
            }

            if footnoteVisible {
                Text(footnoteOverride ?? Copy.footnote)
                    .font(TitheTypography.bodySmall)
                    .foregroundStyle(TitheDark.ink70)
                    .titheLineBox(.bodySmall)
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
        /// P-165 (FINAL under her delegation, register section T addendum 51): the gift sheet's
        /// headline. No deadline: the code never lapses a gift (FD-129(c); `ObligationPolicy`), so
        /// the sheet states none and draws no days-left line. Home's `giveInstruction` is unchanged.
        static let giftHeadlineFormat = "Give $%@ to %@."
        static func giftHeadline(amount: Int, cause: String) -> String {
            String(format: giftHeadlineFormat, String(amount), cause)
        }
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

// MARK: - LedgerScreen (B7, Every Tithe)

/// Step 3, Task 16: B7 as the board draws it (`Session Loop Workbench.dc.html`, B7 Ledger, empty,
/// unreadable), one ledger for Home and Settings. The flat ground, an X at the board's `right:24px;
/// top:52px` (not a back chevron), the column at 110 (`gap:14px`; 18 on the empty and unreadable
/// states), "Every Tithe." (Bold 48 / 0.98 at -0.03em), then BARE rows, no tiles: the amount
/// (Medium 18) with "to Chase Savings" (Roman 18 at 70%), the note (Roman 14 at 55%), and the
/// status word on the right (Futura 12 caps at 70%). The row's ink is its tier: open at 100%,
/// settled at 85%, pending and lapsed at 70% (`RedesignLedgerRow.Tier`). STATUS IS A WORD: no
/// red, no green, no tint. The quiet-tone "Done" at the foot; unreadable adds the glass "Try
/// again" above it.
struct LedgerScreen: View {
    enum State: Equatable { case rows, unreadable }

    var rows: [RedesignLedgerRow] = RedesignLedgerRow.fixture
    var state: State = .rows
    var doneAction: () -> Void = {}
    /// Unreadable only: re-read the store once (read-only).
    var tryAgainAction: () -> Void = {}
    /// The empty ledger's line, P-145.
    var emptyLine: String = Copy.emptyLine
    /// The unreadable line: P-146 and the existing "Nothing is lost. It just can't be shown yet."
    var unreadableLine: String = Copy.unreadableLine

    var body: some View {
        ZStack(alignment: .topTrailing) {
            TitheExitGateFrame(contentTop: Metrics.top,
                               gap: state == .rows && !rows.isEmpty ? Metrics.rowsGap : Metrics.stateGap) {
                Text(Copy.headline)
                    .font(TitheTypography.displaySmall)
                    .tracking(Metrics.headlineTracking)
                    .foregroundStyle(TitheDark.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                if state == .unreadable {
                    stateLine(unreadableLine)
                } else if rows.isEmpty {
                    stateLine(emptyLine)
                } else {
                    // The frame's own column scrolls when a long record outgrows it (the old
                    // clipping defect, gap-audit row A8, stays closed).
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(rows) { row in rowView(row) }
                    }
                }
            } actions: {
                if state == .unreadable {
                    TithePillButton(Copy.tryAgain, style: .glass, action: tryAgainAction)
                }
                TithePillButton(Copy.cta, style: .quietTone, action: doneAction)
            }

            Button(action: doneAction) {
                Image(systemName: "xmark")
                    .font(.system(size: Metrics.closeGlyphSize, weight: .light))
                    .foregroundStyle(TitheDark.ink80)
                    .frame(width: Metrics.closeBox, height: Metrics.closeBox)
                    .padding(2)
                    .contentShape(Rectangle())
                    .padding(-2)
            }
            .padding(.trailing, Metrics.closeTrailing)
            .padding(.top, Metrics.closeTop)
            .ignoresSafeArea()
            .accessibilityLabel("Close")
        }
    }

    private func stateLine(_ line: String) -> some View {
        Text(line)
            .font(TitheTypography.subLarge)
            .foregroundStyle(TitheDark.ink75)
            // The board's 19 / 1.35 line, full column width: the 19pt box at 1.32.
            .titheLineBox(.labelLarge)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// One bare row (`padding:18px 0`): the amount and its destination over the note, the status
    /// word on the right. One VoiceOver stop.
    private func rowView(_ row: RedesignLedgerRow) -> some View {
        HStack(alignment: .center, spacing: Metrics.rowGap) {
            VStack(alignment: .leading, spacing: Metrics.rowLineGap) {
                (Text(row.amount)
                    .font(TitheTypography.labelMedium)
                    .foregroundColor(row.tier.ink)
                 + Text(row.destination.isEmpty ? "" : " " + row.destination)
                    .font(TitheTypography.bodyLarge)
                    .foregroundColor(TitheDark.ink70))
                    .fixedSize(horizontal: false, vertical: true)
                // R1 (T4, 2026-09-30): the note at 16 (the board's Roman 14).
                Text(row.note)
                    .font(TitheTypography.bodySmall)
                    .foregroundStyle(TitheDark.ink.opacity(TitheDark.inkQuietAlpha))
                    .titheLineBox(.bodySmall)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            TitheMicroLabel(row.status, variant: .value, tone: .flat, ink: TitheDark.ink70)
                .fixedSize()
        }
        .padding(.vertical, Metrics.rowPadding)
        .accessibilityElement(children: .combine)
    }

    enum Copy {
        static let headline = "Every Tithe."
        static let cta = "Done"
        /// FINAL ("Try again").
        static let tryAgain = "Try again"
        /// P-145 (FINAL, "Your Tithe" form): replaces the lowercase "Your tithes will appear here."
        static let emptyLine = "Your Tithes will appear here."
        /// P-146 (FINAL) and the existing unreadable sub (Clarity's and Habits' own words).
        static let unreadableLine = "We can't read your record right now. Nothing is lost. It just can't be shown yet."
    }

    enum Metrics {
        /// `padding:110px 28px 28px;gap:14px` (rows), `gap:18px` (empty, unreadable).
        static let top: CGFloat = 110
        static let rowsGap: CGFloat = 14
        static let stateGap: CGFloat = 18
        /// "Every Tithe." `letter-spacing:-0.03em` at 48.
        static let headlineTracking: CGFloat = -1.44
        /// Each row `padding:18px 0`, `gap:14px` between its two sides, `gap:4px` inside.
        static let rowPadding: CGFloat = 18
        static let rowGap: CGFloat = 14
        static let rowLineGap: CGFloat = 4
        /// The X: `right:24px;top:52px;width:40px;height:40px`, grown to 44 for the finger.
        static let closeTrailing: CGFloat = 24
        static let closeTop: CGFloat = 52
        static let closeBox: CGFloat = 40
        static let closeGlyphSize: CGFloat = 18
    }
}

// RETIRED 2026-09-30 (step 3, Task 16): `LedgerScrollFloor`, the overflow host of the Commit Flow
// ledger. B7 draws in `TitheExitGateFrame`, whose column scrolls when a long record outgrows it,
// so the clipping defect (gap-audit row A8) stays closed without a second scroll idiom.

/// One B7 row. Step 3, Task 16: the amount and the destination are drawn apart (the board sets
/// the destination at 70%), and the row carries its ink TIER, the board's opacity rule.
struct RedesignLedgerRow: Identifiable, Equatable {
    /// Open at 100%, settled at 85%, pending and lapsed at 70% (the board's B7 rule).
    enum Tier: Equatable {
        case open, settled, quiet
        /// The ink rung each tier draws in (`TitheDark.ink`, `ink85`, `ink70`).
        var ink: Color {
            switch self {
            case .open: return TitheDark.ink
            case .settled: return TitheDark.ink85
            case .quiet: return TitheDark.ink70
            }
        }
    }

    let id = UUID()
    /// "$40", or "8,000 steps" on a Fitness row.
    let amount: String
    /// "to Chase Savings" (the resolver's destination), or "read from Apple Health" (P-113) on a
    /// Fitness row.
    let destination: String
    /// The status WORD, drawn uppercase by `TitheMicroLabel`'s `.value` rung; the data stays
    /// sentence case, as the source writes it.
    let status: String
    let note: String
    /// Pending is the one status still moving (kept for the rule; the board draws no tint).
    let isPending: Bool
    let tier: Tier

    /// The row's words as one line ("$40 to Chase Savings"), for VoiceOver and the pins.
    var label: String { destination.isEmpty ? amount : amount + " " + destination }

    static func == (lhs: RedesignLedgerRow, rhs: RedesignLedgerRow) -> Bool {
        lhs.amount == rhs.amount && lhs.destination == rhs.destination && lhs.status == rhs.status
            && lhs.note == rhs.note && lhs.isPending == rhs.isPending && lhs.tier == rhs.tier
    }

    /// The board's B7 rows at the fixture figures (the destinations are the resolver's, the
    /// Fitness row reads P-113).
    static let fixture: [RedesignLedgerRow] = [
        .init(amount: "$25", destination: "to Chase Savings", status: "Pending", note: "Opened 2 hours ago", isPending: true, tier: .quiet),
        .init(amount: "$25", destination: "to Chase Savings", status: "Verified", note: "Aug 18", isPending: false, tier: .open),
        .init(amount: "1,500 steps", destination: "read from Apple Health", status: "Settled", note: "Aug 14", isPending: false, tier: .settled),
        .init(amount: "$10", destination: "to American Red Cross", status: "On your word", note: "Aug 9", isPending: false, tier: .settled),
        .init(amount: "$25", destination: "to Chase Savings", status: "Lapsed", note: "Aug 2", isPending: false, tier: .quiet),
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
