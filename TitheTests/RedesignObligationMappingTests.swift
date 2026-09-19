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
        let rows = RedesignObligationMapping.ledgerRows(.init(records: recs, now: now, destinationName: nil, charityName: "American Red Cross"))
        XCTAssertEqual(rows, RedesignLedgerRow.fixture)
    }

    func test_anUnclaimedMoneyRecordInsideItsWindowReadsOutstandingUntinted() {   // P-6
        let s = RedesignObligationMapping.ledgerStatus(record: record(aug(20)), now: aug(21))
        XCTAssertEqual(s.word, "Outstanding")
        XCTAssertFalse(s.isPending)
    }

    func test_fitnessRowsUseTheShippedWordsAndNativeUnits() {                       // P-7
        let open = record(aug(14), method: .wellbeing, amount: 1_500, goal: .steps)
        XCTAssertEqual(RedesignObligationMapping.ledgerStatus(record: open, now: aug(15)).word, "Carried")
        XCTAssertEqual(RedesignObligationMapping.ledgerLabel(record: open, destinationName: nil, charityName: nil), "1,500 steps")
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

    func test_fulfillRowsFollowTheLinkStateAndTheAccountNames() {
        XCTAssertEqual(
            RedesignObligationMapping.fulfillRows(linkState: .linked, amount: "$25", source: "Chase Checking", destination: "Chase Savings"),
            [.init("From", "Chase Checking"), .init("Into", "Chase Savings")]
        )
        XCTAssertEqual(
            RedesignObligationMapping.fulfillRows(linkState: .notLinked, amount: "$25", source: nil, destination: nil),
            [.init("Amount", "$25"), .init("Into", "Not linked")]
        )
    }

    // MARK: - Fix round 2, F5a

    /// *** NAMED MUTANT — swapping the fallback order dies here. ***
    func test_fulfillRowValuesFallBackWhenAnAccountIsMissing() {
        let bothMissing = RedesignObligationMapping.fulfillRowValues(source: nil, destination: nil, destinationFallback: "Savings")
        XCTAssertEqual(bothMissing.from, "Checking")
        XCTAssertEqual(bothMissing.into, "Savings")

        let bothPresent = RedesignObligationMapping.fulfillRowValues(source: "Chase Checking", destination: "Chase Savings", destinationFallback: "Savings")
        XCTAssertEqual(bothPresent.from, "Chase Checking")
        XCTAssertEqual(bothPresent.into, "Chase Savings")

        let destinationMissing = RedesignObligationMapping.fulfillRowValues(source: "Chase Checking", destination: nil, destinationFallback: "Savings")
        XCTAssertEqual(destinationMissing.from, "Chase Checking")
        XCTAssertEqual(destinationMissing.into, "Savings")
    }

    func test_attestIsVisibleOnlyWhereTheWitnessCannotOperate() {
        XCTAssertFalse(RedesignObligationMapping.attestVisible(capability: nil, windowHasPassed: false))
        XCTAssertFalse(RedesignObligationMapping.attestVisible(capability: .available, windowHasPassed: false))
        XCTAssertTrue(RedesignObligationMapping.attestVisible(capability: .noDestination, windowHasPassed: false))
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
        XCTAssertTrue(RedesignObligationMapping.attestVisible(capability: .available, windowHasPassed: true))
        XCTAssertTrue(RedesignObligationMapping.attestVisible(capability: nil, windowHasPassed: true))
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
}
