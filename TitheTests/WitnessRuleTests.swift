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

    func testACreditBeforeTheObligationExistedNeverSettles() {
        XCTAssertFalse(matches(.fixture(amount: -25,
                                        date: Self.incurred.addingTimeInterval(-60))),
                       "a transfer made before the stake was incurred cannot be payment for it")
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
