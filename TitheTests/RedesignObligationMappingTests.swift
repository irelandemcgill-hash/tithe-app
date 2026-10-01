import XCTest
@testable import Tithe

// MARK: - RedesignObligationMappingTests
//
// Obligation plan (2026-09-13), Task 1. Pins `RedesignObligationMapping`
// against the ledger's own five fixture rows and the edges named in the
// brief (P-5 through P-8), plus the fulfill rows, the attest-visibility rule,
// the debt values, and `ObDebtSettleScreen.Choice`'s deck-index mirror.
final class RedesignObligationMappingTests: XCTestCase {

    private let aug = { (d: Int) in
        Calendar(identifier: .gregorian).date(from: DateComponents(
            timeZone: .init(identifier: "America/New_York"), year: 2026, month: 8, day: d, hour: 12
        ))!
    }

    /// U-12 fix round 1 (reviewer). A pinned zone so `daysLeftToMoveLabel`'s calendar-day check
    /// (`isDate(_:inSameDayAs:)`) does not depend on whichever local time zone happens to run the
    /// suite — the exact flakiness `calendar` was made injectable to avoid.
    private var nyCalendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/New_York")!
        return calendar
    }

    /// A specific NY wall-clock moment, for the day-boundary table below (`aug`'s own shape,
    /// generalized past a fixed noon).
    private func ny(_ month: Int, _ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
        nyCalendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: hour, minute: minute))!
    }

    private func record(
        _ t: Date, method: TitheMethod = .future, amount: Double = 25, goal: FitnessGoalType? = nil,
        outcome: ConsequenceOutcome = .owed, settled: Date? = nil, claimed: Date? = nil, attested: Date? = nil
    ) -> ConsequenceRecord {
        ConsequenceRecord(
            id: UUID(), triggeredAt: t, method: method, amountOrGoal: amount, goalType: goal,
            outcome: outcome, settledAt: settled, claimedAt: claimed, attestedAt: attested
        )
    }

    func test_ledgerRowsReproduceTheFiveFixtureRowsInTheShippedOrder() {
        let now = aug(20).addingTimeInterval(2 * 3_600)
        let recs = [
            record(aug(2), claimed: aug(2)),                                              // lapsed
            record(aug(9), method: .cause, amount: 10, settled: aug(9), attested: aug(9)),
            record(aug(14), method: .wellbeing, amount: 1_500, goal: .steps, settled: aug(14)),
            record(aug(18), settled: aug(18), claimed: aug(18)),
            record(aug(20), claimed: aug(20)),                                            // pending, opened 2 h ago
        ]
        // Step 3, Task 16 (DATED CORRECTION 2026-09-30): destinations through the resolver, the
        // Fitness row reads P-113, and each row carries the board's ink tier.
        let rows = RedesignObligationMapping.ledgerRows(.init(records: recs, now: now) { method in
            DestinationNaming.destination(method: method, causeName: "American Red Cross",
                                          linkedAccountName: "Chase Savings", memberName: nil)
        })
        XCTAssertEqual(rows, RedesignLedgerRow.fixture)
    }

    /// Step 3, Task 16: every money row names the resolver's destination (never "savings" or a
    /// hard-coded path), and the tiers are the board's.
    ///
    /// *** NAMED MUTANT `b7-flat-tier`: every status answers `.open`; dies. ***
    func test_ledgerRowsNameTheResolversDestinationAndCarryTheBoardsTiers() {
        let future = record(aug(20))
        let named = RedesignObligationMapping.ledgerWords(record: future) { method in
            DestinationNaming.destination(method: method, causeName: nil, linkedAccountName: nil, memberName: nil)
        }
        XCTAssertEqual(named.destination, "to your financial future")
        XCTAssertEqual(RedesignObligationMapping.ledgerTier(status: "Outstanding"), .open)
        XCTAssertEqual(RedesignObligationMapping.ledgerTier(status: "Verified"), .open)
        XCTAssertEqual(RedesignObligationMapping.ledgerTier(status: "Carried"), .open)
        XCTAssertEqual(RedesignObligationMapping.ledgerTier(status: "Settled"), .settled)
        XCTAssertEqual(RedesignObligationMapping.ledgerTier(status: "On your word"), .settled)
        XCTAssertEqual(RedesignObligationMapping.ledgerTier(status: "Pending"), .quiet)
        XCTAssertEqual(RedesignObligationMapping.ledgerTier(status: "Lapsed"), .quiet)
        // B4 review (2026-09-30): the tiers are the ink tokens, not raw opacities.
        XCTAssertEqual(RedesignLedgerRow.Tier.open.ink, TitheDark.ink)
        XCTAssertEqual(RedesignLedgerRow.Tier.settled.ink, TitheDark.ink85)
        XCTAssertEqual(RedesignLedgerRow.Tier.quiet.ink, TitheDark.ink70)
    }

    func test_anUnclaimedMoneyRecordInsideItsWindowReadsOutstandingUntinted() {   // P-6
        let s = RedesignObligationMapping.ledgerStatus(record: record(aug(20)), now: aug(21))
        XCTAssertEqual(s.word, "Outstanding")
        XCTAssertFalse(s.isPending)
    }

    func test_fitnessRowsUseTheShippedWordsAndNativeUnits() {                       // P-7
        let open = record(aug(14), method: .wellbeing, amount: 1_500, goal: .steps)
        XCTAssertEqual(RedesignObligationMapping.ledgerStatus(record: open, now: aug(15)).word, "Carried")
        let words = RedesignObligationMapping.ledgerWords(record: open) { _ in "never read for Fitness" }
        XCTAssertEqual(words.amount, "1,500 steps")
        XCTAssertEqual(words.destination, "read from Apple Health")   // P-113
    }

    func test_theNoteIsRelativeUnderADayAndADateOtherwise() {                        // P-8
        XCTAssertEqual(
            RedesignObligationMapping.ledgerNote(record: record(aug(20)), now: aug(20).addingTimeInterval(2 * 3_600), locale: Locale(identifier: "en_US")),
            "Opened 2 hours ago"
        )
        XCTAssertEqual(
            RedesignObligationMapping.ledgerNote(record: record(aug(18)), now: aug(20), locale: Locale(identifier: "en_US")),
            "Aug 18"
        )
    }

    /// Step 2, Task 8b (DATED CORRECTION, 2026-09-29): her B4 sheet's rows are "Amount and From";
    /// D7 draws the Amount row alone when nothing is linked. Was From/Into and Amount/Into.
    func test_fulfillRowsFollowTheLinkStateAndTheAccountNames() {
        XCTAssertEqual(
            RedesignObligationMapping.fulfillRows(linkState: .linked, amount: "$25", source: "Chase Checking"),
            [.init("Amount", "$25"), .init("From", "Chase Checking")]
        )
        XCTAssertEqual(
            RedesignObligationMapping.fulfillRows(linkState: .notLinked, amount: "$25", source: nil),
            [.init("Amount", "$25")]
        )
    }

    // MARK: - Fix round 2, F5a

    /// *** NAMED MUTANT — swapping the fallback order dies here. ***
    /// Step 2 fix round 1: `fulfillRowValues` narrowed to `fulfillSourceLabel` with the Into row.
    func test_fulfillRowValuesFallBackWhenAnAccountIsMissing() {
        XCTAssertEqual(RedesignObligationMapping.fulfillSourceLabel(nil), "Checking")
        XCTAssertEqual(RedesignObligationMapping.fulfillSourceLabel("Chase Checking"), "Chase Checking")
    }

    /// 2026-09-20 (pre-release fixes Task 4, hunt #1): `attestVisible` gained a leading `method`
    /// parameter, so this rule is now stated for the path it was always about — the Future one.
    /// The cases below are otherwise unchanged.
    func test_attestIsVisibleOnlyWhereTheWitnessCannotOperate() {
        XCTAssertFalse(RedesignObligationMapping.attestVisible(method: .future, capability: nil, windowHasPassed: false))
        XCTAssertFalse(RedesignObligationMapping.attestVisible(method: .future, capability: .available, windowHasPassed: false))
        XCTAssertTrue(RedesignObligationMapping.attestVisible(method: .future, capability: .noDestination, windowHasPassed: false))
    }

    /// FD-123(b), PROPOSED 2026-09-19. Past the window no transfer can be
    /// witnessed, so the control the policy now allows must also be on screen —
    /// including when no check has run yet this foreground (`capability == nil`),
    /// which is the lapsed member's ordinary first render.
    ///
    /// *** NAMED MUTANT (b3) — ignore `windowHasPassed` here (keep the old
    /// capability-only rule): the policy would allow the word and the member
    /// would have nothing to tap. Dies on the two assertions below.
    func test_attestIsVisibleOnceTheWindowHasPassedWhateverTheCapability() {
        XCTAssertTrue(RedesignObligationMapping.attestVisible(method: .future, capability: .available, windowHasPassed: true))
        XCTAssertTrue(RedesignObligationMapping.attestVisible(method: .future, capability: nil, windowHasPassed: true))
    }

    func test_carriedLabelsGeneraliseTheFixtureTen() {                                // P-5
        XCTAssertEqual(RedesignObligationMapping.carriedEyebrow(days: 10), "Carried 10 days")
        XCTAssertEqual(RedesignObligationMapping.carriedEyebrow(days: 8), "Carried 8 days")
        XCTAssertEqual(RedesignObligationMapping.carriedWindowLabel(days: 10), "carried 10 days")
        XCTAssertEqual(RedesignObligationMapping.carriedWindowLabel(days: 1), "carried 1 day")
    }

    func test_debtValuesAreNativeUnitsAndTheSetTithe() {
        let debt = FitnessDebt(goalType: .steps, originalGoal: 1_500, completedProgress: 0, startDate: aug(4), weeklyBreakCount: 1, latestBreakDate: aug(4))
        let v = RedesignObligationMapping.debtValues(debt: debt, titheAmount: 25)
        XCTAssertEqual(v.carry, "1,500 steps")
        XCTAssertEqual(v.give, "$25")
    }

    func test_theChoiceMirrorsTheDeckOrder() {
        XCTAssertEqual(ObDebtSettleScreen.Choice(cardIndex: 0), .carryForward)
        XCTAssertEqual(ObDebtSettleScreen.Choice(cardIndex: 1), .giveInstead)
        XCTAssertEqual(ObDebtSettleScreen.Choice(cardIndex: 7), .carryForward)
    }

    // MARK: - Task 2, controller ruling R-b

    func test_accountLabelDropsTheMask() {
        XCTAssertEqual(RedesignObligationMapping.accountLabel(institution: "Chase", type: "checking"), "Chase Checking")
    }

    // MARK: - Pre-release fixes Task 4 (hunts #1 mapping half, #20)

    /// Hunt #1, the mapping half (2026-09-20). The FD-123(b) conversion the founder ruled for the
    /// FUTURE path also opened "Confirm on my word" on a PHILANTHROPY obligation: past day 7 one tap
    /// would close a gift no charity received. The policy guard is a founder proposal
    /// (`ObligationPolicy.swift:176-177`, digest-pinned); this is the control the finger reaches.
    ///
    /// CORRECTED 2026-09-20 under FD-130(b) item (b), option 1 (UX audit group 3, drawn/staged,
    /// not converted). This test used to assert the word is NEVER offered on a charity
    /// obligation, full stop. That is now false ON PURPOSE, past the window only: a gift whose
    /// `tithe://donation-complete` return link never fires had no route back except "Give now"
    /// again with the closure as it stood after Hunt #1. See
    /// `test_theWordReopensOnACharityObligationOnlyOnceTheWindowHasPassed` below for the current
    /// behaviour and the citation of both rows (FD-128(a), which this contradicts on purpose, and
    /// FD-130(b)). BEFORE the window Hunt #1's closure still holds, unchanged — asserted here.
    /// *** NAMED MUTANT (attest-offered-on-a-gift-before-the-window) — drop the `method == .future`
    ///     half of the pre-window guard: dies on the first assertion. ***
    func test_theWordIsNotOfferedOnACharityObligationBeforeTheWindow() {
        XCTAssertFalse(RedesignObligationMapping.attestVisible(method: .cause, capability: nil, windowHasPassed: false))
        XCTAssertFalse(RedesignObligationMapping.attestVisible(method: .cause, capability: .noDestination, windowHasPassed: false))
        // the Future rule is unchanged, case for case
        XCTAssertTrue(RedesignObligationMapping.attestVisible(method: .future, capability: nil, windowHasPassed: true))
        XCTAssertFalse(RedesignObligationMapping.attestVisible(method: .future, capability: nil, windowHasPassed: false))
        XCTAssertTrue(RedesignObligationMapping.attestVisible(method: .future, capability: .itemDisconnected, windowHasPassed: false))
        XCTAssertFalse(RedesignObligationMapping.attestVisible(method: .future, capability: .available, windowHasPassed: false))
    }

    /// FD-130(b) item (b), option 1 (UX audit group 3, PROPOSAL 2026-09-20, drawn/staged, not
    /// converted). CONTRADICTS FD-128(a) ON PURPOSE — see the dated correction on
    /// `RedesignObligationMapping.attestVisible` itself. `.wellbeing` never reaches this screen at
    /// all (a fitness record is never a money obligation, `ObligationPolicy.state`), so it stays
    /// false even past a "window" it has no reason to carry.
    /// *** NAMED MUTANT — drop the `windowHasPassed` reopening (revert to Hunt #1's unconditional
    ///     `guard method == .future else { return false }`): dies on the first two assertions. ***
    func test_theWordReopensOnACharityObligationOnlyOnceTheWindowHasPassed() {
        XCTAssertTrue(RedesignObligationMapping.attestVisible(method: .cause, capability: nil, windowHasPassed: true))
        XCTAssertTrue(RedesignObligationMapping.attestVisible(method: .cause, capability: .noDestination, windowHasPassed: true))
        XCTAssertFalse(RedesignObligationMapping.attestVisible(method: .cause, capability: .available, windowHasPassed: false),
                       "before the window, a charity obligation still shows nothing")
        XCTAssertFalse(RedesignObligationMapping.attestVisible(method: .wellbeing, capability: nil, windowHasPassed: true),
                       "fitness never reaches this screen and never gets the control")
    }

    /// Hunt #20. A charity obligation drew "Move it into your savings." / "From … Into …" /
    /// "I've made the transfer" and then opened Every.org. The shipped Home has branched on
    /// `.cause` since launch (`HomeView.swift:1144`, `:1433-1436`); the redesign's fulfil screen
    /// never did.
    /// *** NAMED MUTANT (fulfil-says-transfer-for-a-gift) — return the transfer CTA for `.cause`:
    ///     dies on the CTA assertion. ***
    /// *** NAMED MUTANT `p165-home-words` (the headline back on `giveInstruction`): dies on the
    ///     headline assertions. ***
    func test_aCharityObligationIsDescribedInGivingWords() {
        let cause = RedesignObligationMapping.fulfillCopy(method: .cause, amount: 25, destination: "American Red Cross")
        XCTAssertEqual(cause.cta, CopyBank.Obligation.giveCTA)
        // DATED CORRECTION 2026-10-01 (register section T addendum 51, P-165): the sheet states no
        // deadline the code never enforces (FD-129(c)); Home keeps `giveInstruction`
        // (CommitmentCopyTests pins it).
        XCTAssertEqual(cause.headline, "Give $25 to American Red Cross.")
        XCTAssertNotEqual(cause.headline, CopyBank.Obligation.giveInstruction(amount: 25, cause: "American Red Cross"))
        // DATED CORRECTION 2026-09-30 (step 3, Task 15, Q21): the gift says where it opens (P-142,
        // not the transfer's watching footnote) and names its cause in a "To" row (P-143); still no
        // From/Into account rows.
        XCTAssertEqual(cause.footnote, "The gift opens on Every.org. Tithe never touches it.")
        XCTAssertNil(cause.sub, "the link sentence states a fact a gift does not have")
        XCTAssertEqual(cause.rows.map(\.key), ["Amount", "To"], "no From/Into account rows on a gift")
        XCTAssertEqual(cause.rows.first?.value, "$25")
        XCTAssertEqual(cause.rows.last?.value, "American Red Cross")
        // Q20: a Future sheet with nothing linked leads with "Link the account" (P-141).
        let future = RedesignObligationMapping.fulfillCopy(method: .future, amount: 25, destination: "Savings", linkState: .linked)
        XCTAssertEqual(future.cta, FulfillScreen.Copy.cta, "the linked Future screen is untouched")
        XCTAssertEqual(RedesignObligationMapping.fulfillCopy(method: .future, amount: 25, destination: "Savings").cta,
                       "Link the account")
        XCTAssertNotNil(future.footnote)
    }

    /// P-165 (addendum 51): a gift has no days-left line on the sheet, and Home's note is unchanged.
    ///
    /// *** NAMED MUTANTS `p165-gift-days-left` (`windowLabel` for every money method) and
    /// `p165-home-moved` (Home's note on the sheet's words): each dies. ***
    func test_theGiftSheetStatesNoDeadlineAndHomeKeepsItsNote() throws {
        let flow = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/Integration/RedesignFulfillFlow.swift"))
        XCTAssertTrue(flow.contains("windowLabel: record.method == .future"), "a gift draws no days-left line")
        let home = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Home/HomeView.swift"))
        XCTAssertTrue(home.contains("note = CopyBank.Obligation.giveInstruction("), "Home is a follow-up, unchanged here")
        XCTAssertEqual(FulfillScreen.Copy.giftHeadlineFormat, "Give $%@ to %@.")   // P-165
    }

    /// Task 4's own scope guard (2026-09-20). Fitness is NOT in scope and the Future path is
    /// explicitly unchanged, so the new `method` branch is table-tested over all three methods:
    /// only `.cause` moves, and `.future`/`.wellbeing` answer exactly what `FulfillScreen.Copy`
    /// answered before the branch existed — including native units never becoming dollars
    /// (Do-NOT #12: a `.wellbeing` record's screen is not a money screen and this resolver must
    /// not invent one for it).
    /// *** NAMED MUTANT (the-branch-catches-fitness-too) — widen the guard to `method != .future`:
    ///     dies on the `.wellbeing` CTA assertion below. ***
    func test_theMethodBranchLeavesFutureAndFitnessByteIdentical() {
        for state in [FulfillScreen.LinkState.linked, .notLinked] {
            for method in [TitheMethod.future, .wellbeing] {
                let copy = RedesignObligationMapping.fulfillCopy(
                    method: method, amount: 25, destination: "Savings", linkState: state)
                // Step 2 (B4): the transfer arm's headline names the resolved destination; a caller
                // that passes none reads the rulings' fallback.
                XCTAssertEqual(copy.headline, FulfillScreen.Copy.headline(for: state, destination: DestinationNaming.noAccountFallback),
                               "\(method) \(state) headline")
                XCTAssertEqual(
                    RedesignObligationMapping.fulfillCopy(method: method, amount: 25, destination: "Savings",
                                                          linkState: state, transferDestination: "Chase Savings").headline,
                    FulfillScreen.Copy.headline(for: state, destination: "Chase Savings"), "\(method) \(state) resolved headline")
                XCTAssertEqual(copy.sub, FulfillScreen.Copy.sub(for: state), "\(method) \(state) sub")
                XCTAssertEqual(copy.rows, FulfillScreen.Copy.rows(for: state, amount: "$25"), "\(method) \(state) rows")
                XCTAssertEqual(copy.footnote, FulfillScreen.Copy.footnote, "\(method) \(state) footnote")
                // DATED CORRECTION 2026-09-30 (step 3, Task 15, Q20): a Future sheet with nothing
                // linked leads with P-141 "Link the account"; Fitness never moves.
                XCTAssertEqual(copy.cta, method == .future && state == .notLinked ? FulfillScreen.Copy.linkCTA : FulfillScreen.Copy.cta,
                               "\(method) \(state) cta")
            }
            let cause = RedesignObligationMapping.fulfillCopy(
                method: .cause, amount: 25, destination: "American Red Cross", linkState: state)
            XCTAssertNotEqual(cause.cta, FulfillScreen.Copy.cta, "\(state): only the gift moves")
        }
        // The same table on the word. `.future` keeps the shipped rule; `.cause` loses the
        // control (hunt #1); `.wellbeing` also answers false, which is not a Fitness regression —
        // a fitness record is never a money obligation (`ObligationPolicy.state`, `:81`:
        // `guard record.method != .wellbeing … else { return .notAnObligation }`), so it never
        // reaches this screen and has no transfer to confirm on anyone's word.
        XCTAssertTrue(RedesignObligationMapping.attestVisible(method: .future, capability: .noDestination, windowHasPassed: false))
        XCTAssertFalse(RedesignObligationMapping.attestVisible(method: .cause, capability: .noDestination, windowHasPassed: false))
        XCTAssertFalse(RedesignObligationMapping.attestVisible(method: .wellbeing, capability: .noDestination, windowHasPassed: false))
    }

    // MARK: - U-12 (UX audit group 3, PROPOSAL 2026-09-20, drawn/staged, not converted)

    /// "The 7-day deadline on a money obligation is never shown until it has passed."
    /// `daysLeftToMoveLabel` is pure over `(now, windowCloses)`, boundary-tested at exactly the
    /// values the drawing names: 7 days, 2 days, 1 day, same day (under 24h), and past the window
    /// (nil — `obLapsed` owns that state, this is not a fourth sentence for it). All pinned to the
    /// explicit NY calendar (fix round 1) so the same-day check cannot depend on the machine
    /// running the suite.
    ///
    /// Named mutant: change `daysLeft >= 2` to `daysLeft >= 1` (collapsing the 2-day and 1-day
    /// wording) — dies on the two-day assertion below, which would then read the singular.
    func test_daysLeftToMoveLabelAtEveryNamedBoundary() {
        let now = aug(1)
        // Exactly seven days out.
        XCTAssertEqual(
            RedesignObligationMapping.daysLeftToMoveLabel(now: now, windowCloses: now.addingTimeInterval(7 * 86_400), calendar: nyCalendar),
            "7 days left to move it.")
        // Exactly two days out.
        XCTAssertEqual(
            RedesignObligationMapping.daysLeftToMoveLabel(now: now, windowCloses: now.addingTimeInterval(2 * 86_400), calendar: nyCalendar),
            "2 days left to move it.")
        // Exactly one day out — the singular, not "1 days".
        XCTAssertEqual(
            RedesignObligationMapping.daysLeftToMoveLabel(now: now, windowCloses: now.addingTimeInterval(86_400), calendar: nyCalendar),
            "1 day left to move it.")
        // Under 24 hours, still before the close, SAME calendar day (noon to 1pm) — the last-day
        // wording.
        XCTAssertEqual(
            RedesignObligationMapping.daysLeftToMoveLabel(now: now, windowCloses: now.addingTimeInterval(3_600), calendar: nyCalendar),
            "Today is the last day to move it.")
        // Exactly at the close (remaining == 0) and past it: nil, both — obLapsed's state, not
        // this line's to describe.
        XCTAssertNil(RedesignObligationMapping.daysLeftToMoveLabel(now: now, windowCloses: now, calendar: nyCalendar))
        XCTAssertNil(RedesignObligationMapping.daysLeftToMoveLabel(now: now, windowCloses: now.addingTimeInterval(-1), calendar: nyCalendar))
    }

    /// CORRECTED 2026-09-20 (fix round 1, reviewer). P-60c used to fire for the whole final
    /// 24-hour BLOCK, not the calendar day: a record closing at 9:00am on day 7 said "today is
    /// the last day" starting at 9:00am on day 6, when the member still had all of day 6's
    /// afternoon/evening AND all of day 7 left. Table below is the reviewer's own four points,
    /// windowCloses fixed at Aug 7, 2026, 9:00am NY.
    ///
    /// Named mutant: drop the `calendar.isDate(now, inSameDayAs: windowCloses)` check (always
    /// return `.lastDay` once `daysLeft == 0`) — dies on the 9:01am-day-6 assertion, which would
    /// then read the last-day wording a full calendar day early.
    func test_lastDayWordingRespectsTheCalendarDayNotATwentyFourHourBlock() {
        let closes = ny(8, 7, 9, 0) // Aug 7, 2026, 9:00am NY

        // 9:01am Aug 6 — 23h59m before the close, but the day BEFORE the closing day.
        XCTAssertEqual(
            RedesignObligationMapping.daysLeftToMoveLabel(now: ny(8, 6, 9, 1), windowCloses: closes, calendar: nyCalendar),
            "1 day left to move it.")
        // 00:01 Aug 7 — under 24h, and now ON the closing day.
        XCTAssertEqual(
            RedesignObligationMapping.daysLeftToMoveLabel(now: ny(8, 7, 0, 1), windowCloses: closes, calendar: nyCalendar),
            "Today is the last day to move it.")
        // 8:59am Aug 7 — one minute before the close, same calendar day.
        XCTAssertEqual(
            RedesignObligationMapping.daysLeftToMoveLabel(now: ny(8, 7, 8, 59), windowCloses: closes, calendar: nyCalendar),
            "Today is the last day to move it.")
        // 9:00am Aug 7 — exactly at the close: nil, obLapsed's state.
        XCTAssertNil(RedesignObligationMapping.daysLeftToMoveLabel(now: ny(8, 7, 9, 0), windowCloses: closes, calendar: nyCalendar))
    }

    /// "One case across a DST change." US Eastern spring-forward is 2026-03-08 (clocks 2:00am →
    /// 3:00am, a 23-hour calendar day). `windowCloses` sits ON that short day; the two `now`
    /// points straddle it — one the day before (still 1 day left, even though the REAL elapsed
    /// time to the close is under 24h because of the skipped hour), one on the day itself (last
    /// day). `Date` arithmetic (`timeIntervalSince`) is always real-elapsed-seconds and DST-safe
    /// by construction; this proves the CALENDAR half (`isDate(_:inSameDayAs:)`) reads the short
    /// day correctly too, through the same injected zone.
    func test_lastDayWordingAcrossASpringForwardDstChange() {
        let closes = ny(3, 8, 21, 0) // March 8, 2026, 9:00pm NY — on the short (23h) DST day itself

        // March 7, 10:00pm NY: wall-clock span to the close is 23h (real elapsed time — the
        // spring-forward's skipped hour falls between these two moments), still under 24h, but
        // the day BEFORE the closing day.
        XCTAssertEqual(
            RedesignObligationMapping.daysLeftToMoveLabel(now: ny(3, 7, 22, 0), windowCloses: closes, calendar: nyCalendar),
            "1 day left to move it.")
        // March 8, 10:00am NY: same (short) calendar day as the close.
        XCTAssertEqual(
            RedesignObligationMapping.daysLeftToMoveLabel(now: ny(3, 8, 10, 0), windowCloses: closes, calendar: nyCalendar),
            "Today is the last day to move it.")
    }

    /// The function's only caller in the wild always gives it a REAL `ObligationPolicy.windowCloses(for:)`
    /// — this closes the loop from the record's own `triggeredAt` through the read-only policy
    /// call to the label, so the boundary test above is not proving a fact the wiring never uses.
    func test_daysLeftToMoveLabelAgreesWithTheRealObligationPolicyWindow() {
        let triggeredAt = aug(1)
        let record = record(triggeredAt)
        let windowCloses = ObligationPolicy.windowCloses(for: record)
        XCTAssertEqual(windowCloses, triggeredAt.addingTimeInterval(7 * 86_400))
        XCTAssertEqual(
            RedesignObligationMapping.daysLeftToMoveLabel(now: triggeredAt, windowCloses: windowCloses),
            "7 days left to move it.")
    }
}
