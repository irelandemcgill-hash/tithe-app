import XCTest
@testable import Tithe

final class WitnessRuleTests: XCTestCase {

    func testACreditIsMoneyInAndADebitIsNot() {
        // Plaid's convention, preserved as received: POSITIVE is money OUT,
        // NEGATIVE is money IN. A credit into savings arrives negative.
        XCTAssertTrue(WitnessCandidate.fixture(amount: -25).isMoneyIn,
                      "a negative amount is money arriving — Plaid's convention, not intuition's")
        XCTAssertFalse(WitnessCandidate.fixture(amount: 25).isMoneyIn,
                       "a positive amount is money leaving; a withdrawal must never settle an obligation")
    }

    func testTheMagnitudeIsTheAmountWitnessedRegardlessOfSign() {
        XCTAssertEqual(WitnessCandidate.fixture(amount: -25).magnitude, 25, accuracy: 0.001)
    }

    func testACandidateKnowsWhetherItIsThePostedFormOfAnEarlierSighting() {
        XCTAssertNil(WitnessCandidate.fixture().pendingTransactionID)
        XCTAssertEqual(
            WitnessCandidate.fixture(pendingTransactionID: "pending-1").pendingTransactionID,
            "pending-1",
            "the posted form carries the id of the pending sighting it replaces — without it one transfer looks like two")
    }

    func testAMatchRecordsWhatWasWitnessedAndWhetherItHadSettled() {
        let match = WitnessMatch(obligationID: "ob-1", transactionID: "txn-1",
                                 amount: 25, wasPending: true)
        XCTAssertEqual(match.obligationID, "ob-1")
        XCTAssertEqual(match.transactionID, "txn-1")
        XCTAssertEqual(match.amount, 25, accuracy: 0.001)
        XCTAssertTrue(match.wasPending,
                      "a match on a pending sighting is provisional — the posted form can still contradict it")
    }

    // MARK: The window

    func testTheWindowIsSevenDaysAndLivesInOnePlace() {
        XCTAssertEqual(WitnessRule.windowDays, 7,
                       "founder-tunable: covers 'I'll do it this weekend' without widening the collision surface")
    }

    // MARK: Matching one candidate

    /// The obligation: $25, incurred at t=1_000_000.
    private static let incurred = Date(timeIntervalSince1970: 1_000_000)
    private static let obligation = 25.0

    private func matches(_ candidate: WitnessCandidate) -> Bool {
        WitnessRule.settles(candidate: candidate,
                            destinationAccountID: "acct-1",
                            obligationAmount: Self.obligation,
                            incurredAt: Self.incurred)
    }

    func testACreditOfTheRightAmountInsideTheWindowSettles() {
        XCTAssertTrue(matches(.fixture(amount: -25,
                                       date: Self.incurred.addingTimeInterval(3_600))))
    }

    func testACreditIntoADifferentAccountNeverSettles() {
        // Plaid returns transactions for EVERY account on the Item. A member
        // whose checking and savings are at the same bank has both here.
        XCTAssertFalse(matches(.fixture(accountID: "some-other-account", amount: -25,
                                        date: Self.incurred.addingTimeInterval(3_600))),
                       "money arriving in checking is not the member paying into savings")
    }

    func testADebitOfTheRightAmountNeverSettles() {
        XCTAssertFalse(matches(.fixture(amount: 25,
                                        date: Self.incurred.addingTimeInterval(3_600))),
                       "money leaving the account is not the member paying their stake")
    }

    func testAnAmountThatDoesNotMatchToTheCentNeverSettles() {
        XCTAssertFalse(matches(.fixture(amount: -24.99,
                                        date: Self.incurred.addingTimeInterval(3_600))))
        XCTAssertFalse(matches(.fixture(amount: -30,
                                        date: Self.incurred.addingTimeInterval(3_600))))
    }

    // AMENDED 2026-09-19 under FD-123(a) (PROPOSED — the founder has not ruled).
    // This pin used to read `incurred - 60`. That minute was exactly the defect:
    // Plaid dates are UTC midnight, so EVERY same-day transfer is "before" its
    // exit. The floor is now the calendar day before the exit's UTC day. Its
    // JS twin moves with it (backend/functions/__tests__/witnessRule.test.js).
    func testACreditDatedBeforeTheGraceFloorNeverSettles() {
        XCTAssertFalse(matches(.fixture(amount: -25,
                                        date: Self.incurred.addingTimeInterval(-2 * 86_400))),
                       "two days before the stake was incurred is not payment for it")
    }

    func testTheGraceFloorIsOneCalendarDayBeforeTheExitsUTCDay() {
        // FOUNDER-TUNABLE, in BOTH languages or neither.
        XCTAssertEqual(WitnessRule.graceDays, 1)
        let floor = WitnessRule.startOfUTCDay(Self.incurred)
            .addingTimeInterval(-Double(WitnessRule.graceDays) * 86_400)
        XCTAssertTrue(matches(.fixture(amount: -25, date: floor)))
        XCTAssertFalse(matches(.fixture(amount: -25, date: floor.addingTimeInterval(-1))))
    }

    // MARK: FD-123(a) — the member stories, in real wall-clock time
    //
    // The 1970-epoch pins above cannot see this defect: they compare two bare
    // instants. The defect lives in the UNITS — `candidate.date` is UTC
    // MIDNIGHT of Plaid's date-only field; `incurredAt` is the exit's full
    // timestamp (WitnessCheckService.payload sends `record.triggeredAt`).

    /// Plaid's date-only field, on the grid the sync layer puts it on.
    private static func plaidDate(_ yyyymmdd: String) -> Date {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withFullDate]
        f.timeZone = TimeZone(identifier: "UTC")
        return f.date(from: yyyymmdd)!
    }

    /// A wall-clock instant, the shape the callable receives as `incurredAt`.
    private static func instant(_ iso: String) -> Date {
        ISO8601DateFormatter().date(from: iso)!
    }

    private func settles(transferDated date: String, exit: String) -> Bool {
        WitnessRule.settles(candidate: .fixture(amount: -25, date: Self.plaidDate(date)),
                            destinationAccountID: "acct-1",
                            obligationAmount: Self.obligation,
                            incurredAt: Self.instant(exit))
    }

    func testExitThreePMEasternTransferTheSameAfternoonSettles() {
        // 15:00 EDT = 19:00 UTC the same day. The transfer posts with date
        // 2026-09-19, which is 00:00 UTC — nineteen hours "before" the exit
        // under the old comparison.
        XCTAssertTrue(settles(transferDated: "2026-09-19", exit: "2026-09-19T19:00:00Z"))
    }

    func testExitNinePMEasternTransferThatSameEveningSettles() {
        // 21:00 EDT = 2026-09-20 01:00 UTC. The exit has already crossed into
        // the next UTC day, so flooring `incurredAt` to its own UTC day is NOT
        // enough. This is the case the grace day exists for.
        XCTAssertTrue(settles(transferDated: "2026-09-19", exit: "2026-09-20T01:00:00Z"))
    }

    func testExitElevenThirtyPMPacificTransferThatSameNightSettles() {
        // 23:30 PDT = 2026-09-20 06:30 UTC. The widest US offset.
        XCTAssertTrue(settles(transferDated: "2026-09-19", exit: "2026-09-20T06:30:00Z"))
    }

    func testATransferDatedTwoDaysBeforeTheExitNeverSettles() {
        XCTAssertFalse(settles(transferDated: "2026-09-17", exit: "2026-09-19T19:00:00Z"))
    }

    func testATransferOnTheMembersSeventhDayStillSettles() {
        // The deadline needs no flooring: the date-only field discards the
        // hour, so an evening transfer on day seven carries the same epoch as
        // a morning one.
        XCTAssertTrue(settles(transferDated: "2026-09-26", exit: "2026-09-19T19:00:00Z"))
    }

    func testATransferOnTheNinthDayNeverSettles() {
        XCTAssertFalse(settles(transferDated: "2026-09-28", exit: "2026-09-19T19:00:00Z"))
    }

    func testACreditBeyondTheWindowNeverSettles() {
        let justPast = Self.incurred.addingTimeInterval(Double(WitnessRule.windowDays) * 86_400 + 1)
        XCTAssertFalse(matches(.fixture(amount: -25, date: justPast)))
    }

    func testTheWindowBoundaryIsInclusive() {
        let lastMoment = Self.incurred.addingTimeInterval(Double(WitnessRule.windowDays) * 86_400)
        XCTAssertTrue(matches(.fixture(amount: -25, date: lastMoment)),
                      "the final day of the window still counts — a member who pays on day seven has paid")
    }

    func testACreditAtTheExactMomentOfTheObligationSettles() {
        XCTAssertTrue(matches(.fixture(amount: -25, date: Self.incurred)))
    }

    // MARK: Choosing among candidates

    func testTheEarliestQualifyingCreditWins() {
        let early = WitnessCandidate.fixture(transactionID: "early", amount: -25,
                                             date: Self.incurred.addingTimeInterval(3_600))
        let late = WitnessCandidate.fixture(transactionID: "late", amount: -25,
                                            date: Self.incurred.addingTimeInterval(90_000))

        let match = WitnessRule.firstMatch(among: [late, early],
                                           destinationAccountID: "acct-1",
                                           obligationID: "ob-1",
                                           obligationAmount: Self.obligation,
                                           incurredAt: Self.incurred,
                                           alreadySpent: [])

        XCTAssertEqual(match?.transactionID, "early",
                       "the member's first qualifying transfer is the one that settled it")
    }

    func testATransactionThatAlreadySettledSomethingCannotSettleAnother() {
        let candidate = WitnessCandidate.fixture(transactionID: "txn-1", amount: -25,
                                                 date: Self.incurred.addingTimeInterval(3_600))

        XCTAssertNil(WitnessRule.firstMatch(among: [candidate],
                                            destinationAccountID: "acct-1",
                                            obligationID: "ob-2",
                                            obligationAmount: Self.obligation,
                                            incurredAt: Self.incurred,
                                            alreadySpent: ["txn-1"]),
                     "one transfer settles one obligation — otherwise a single $25 movement clears a whole backlog")
    }

    func testThePostedFormOfAnAlreadySpentPendingSightingCannotSettleAnother() {
        // The pending sighting "pending-1" already settled ob-1. Its posted form
        // arrives under a DIFFERENT transactionID — checking only that id would
        // let one transfer settle a second obligation.
        let posted = WitnessCandidate.fixture(transactionID: "posted-1",
                                              pendingTransactionID: "pending-1",
                                              amount: -25,
                                              date: Self.incurred.addingTimeInterval(3_600))

        XCTAssertNil(WitnessRule.firstMatch(among: [posted],
                                            destinationAccountID: "acct-1",
                                            obligationID: "ob-2",
                                            obligationAmount: Self.obligation,
                                            incurredAt: Self.incurred,
                                            alreadySpent: ["pending-1"]),
                     "the same transfer, seen twice, still settles once")
    }

    func testNoQualifyingCandidateProducesNoMatch() {
        XCTAssertNil(WitnessRule.firstMatch(among: [.fixture(amount: 25)],
                                            destinationAccountID: "acct-1",
                                            obligationID: "ob-1",
                                            obligationAmount: Self.obligation,
                                            incurredAt: Self.incurred,
                                            alreadySpent: []))
    }

    func testAMatchOnAPendingSightingIsMarkedProvisional() {
        let pending = WitnessCandidate.fixture(amount: -25,
                                               date: Self.incurred.addingTimeInterval(3_600),
                                               isPending: true)
        XCTAssertEqual(WitnessRule.firstMatch(among: [pending],
                                              destinationAccountID: "acct-1",
                                              obligationID: "ob-1",
                                              obligationAmount: Self.obligation,
                                              incurredAt: Self.incurred,
                                              alreadySpent: [])?.wasPending,
                       true)
    }

    // MARK: Pending becomes posted — one sighting, not two

    func testThePostedFormOfAKnownSightingUpdatesTheMatchRatherThanDuplicatingIt() {
        let existing = WitnessMatch(obligationID: "ob-1", transactionID: "pending-1",
                                    amount: 25, wasPending: true)
        let posted = WitnessCandidate.fixture(transactionID: "posted-1",
                                              pendingTransactionID: "pending-1",
                                              amount: -25, isPending: false)

        XCTAssertEqual(WitnessRule.reconcile(existing: existing, posted: posted),
                       .updated(WitnessMatch(obligationID: "ob-1", transactionID: "posted-1",
                                             amount: 25, wasPending: false)),
                       "the same transfer, now settled — it must not read as a second payment")
    }

    func testAPostedAmountThatNoLongerMatchesWithdrawsTheMatch() {
        let existing = WitnessMatch(obligationID: "ob-1", transactionID: "pending-1",
                                    amount: 25, wasPending: true)
        let posted = WitnessCandidate.fixture(transactionID: "posted-1",
                                              pendingTransactionID: "pending-1",
                                              amount: -19, isPending: false)

        XCTAssertEqual(WitnessRule.reconcile(existing: existing, posted: posted), .withdrawn,
                       "the obligation re-surfaces — the same integrity-bound pattern SettlementService already uses")
    }

    func testAPostedTransactionUnrelatedToTheMatchLeavesItAlone() {
        let existing = WitnessMatch(obligationID: "ob-1", transactionID: "pending-1",
                                    amount: 25, wasPending: true)
        let unrelated = WitnessCandidate.fixture(transactionID: "posted-9",
                                                 pendingTransactionID: "pending-9",
                                                 amount: -25, isPending: false)

        XCTAssertEqual(WitnessRule.reconcile(existing: existing, posted: unrelated), .unchanged)
    }
}

extension WitnessCandidate {
    static func fixture(
        transactionID: String = "txn-1",
        pendingTransactionID: String? = nil,
        accountID: String = "acct-1",
        amount: Double = -25,
        date: Date = Date(timeIntervalSince1970: 1_760_000_000),
        isPending: Bool = false
    ) -> WitnessCandidate {
        WitnessCandidate(transactionID: transactionID,
                         pendingTransactionID: pendingTransactionID,
                         accountID: accountID, amount: amount,
                         date: date, isPending: isPending)
    }
}
