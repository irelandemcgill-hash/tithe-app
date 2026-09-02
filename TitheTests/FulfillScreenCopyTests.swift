import XCTest
@testable import Tithe

// MARK: - FulfillScreenCopyTests (Tabs & Surfaces Task 9, fulfill)
//
// FulfillSheet's presentation logic lives behind four pure, static
// `LedgerView` functions (the file's own "static for testability"
// convention, same shape `LedgerView.displayState`/`.groupByDate`/
// `.outcomeLabel` already use) so the screen's rebuilt copy is pinned
// without a render pass — same house pattern `LapsedObligationViewTests`
// holds for Task 8's sibling screen.

final class FulfillScreenCopyTests: XCTestCase {

    private let t0 = Date(timeIntervalSince1970: 1_800_000_000)

    private func record(method: TitheMethod = .future, amount: Double = 25) -> ConsequenceRecord {
        ConsequenceRecord(id: UUID(), triggeredAt: t0, method: method,
                          amountOrGoal: amount, goalType: nil, outcome: .owed,
                          settledAt: nil, claimedAt: nil,
                          witnessedTransactionID: nil, attestedAt: nil, lapsedAt: nil)
    }

    // MARK: - Node copy pins (byte-verbatim against node-fulfill.html)

    func testFulfillCopyIsPinnedVerbatimToTheNode() {
        XCTAssertEqual(CopyBank.Obligation.fulfillUnlinkedHeadline, "Link the account you put it into.")
        XCTAssertEqual(CopyBank.Obligation.fulfillUnlinkedSub, "Tithe cannot see it arrive until the account is linked.")
        XCTAssertEqual(CopyBank.Obligation.fulfillFootnote, "Tithe checks once each time you open it. It cannot move the money for you.")
        XCTAssertEqual(CopyBank.Obligation.fulfillNotLinkedValue, "Not linked")
        XCTAssertEqual(CopyBank.Obligation.fulfillAmountRowLabel, "Amount")
        XCTAssertEqual(CopyBank.Obligation.fulfillIntoRowLabel, "Into")
    }

    func testFulfillCopyHonorsTheVoiceAvoidList() {
        let all = [CopyBank.Obligation.fulfillUnlinkedHeadline,
                   CopyBank.Obligation.fulfillUnlinkedSub,
                   CopyBank.Obligation.fulfillFootnote].joined(separator: " ")
        XCTAssertFalse(all.contains("—"))
        XCTAssertFalse(all.contains("!"))
    }

    // MARK: - fulfillAmountText

    func testFulfillAmountTextWholeDollarHasNoCents() {
        XCTAssertEqual(LedgerView.fulfillAmountText(25), "$25")
    }

    /// Named mutant: hardcoding the `%.0f` branch unconditionally (dropping
    /// the `truncatingRemainder` check) would make this fail — the cents
    /// must survive a fractional stake.
    func testFulfillAmountTextFractionalKeepsCents() {
        XCTAssertEqual(LedgerView.fulfillAmountText(25.5), "$25.50")
    }

    // MARK: - fulfillIntoValue

    func testFulfillIntoValueUnlinkedFutureReadsNotLinked() {
        XCTAssertEqual(
            LedgerView.fulfillIntoValue(method: .future, isLinked: false, destinationName: "Ally Savings", charityName: nil),
            CopyBank.Obligation.fulfillNotLinkedValue
        )
    }

    func testFulfillIntoValueLinkedFutureUsesDestinationName() {
        XCTAssertEqual(
            LedgerView.fulfillIntoValue(method: .future, isLinked: true, destinationName: "Ally Savings", charityName: nil),
            "Ally Savings"
        )
    }

    func testFulfillIntoValueLinkedFutureFallsBackWithoutADestinationName() {
        XCTAssertEqual(
            LedgerView.fulfillIntoValue(method: .future, isLinked: true, destinationName: nil, charityName: nil),
            "Your savings"
        )
    }

    func testFulfillIntoValueCauseUsesCharityName() {
        XCTAssertEqual(
            LedgerView.fulfillIntoValue(method: .cause, isLinked: true, destinationName: nil, charityName: "Red Cross"),
            "Red Cross"
        )
    }

    func testFulfillIntoValueCauseFallsBackWithoutACharityName() {
        XCTAssertEqual(
            LedgerView.fulfillIntoValue(method: .cause, isLinked: true, destinationName: nil, charityName: nil),
            "Charity"
        )
    }

    /// Named mutant: routing the unlinked check on `isLinked` alone (instead
    /// of gating it behind `method == .future` first) would make a charity
    /// row read "Not linked" whenever `isLinked` happens to be false — a
    /// charity record's own `isLinked` flag is meaningless (charity never
    /// checks a savings destination), so the method switch must win first.
    func testFulfillIntoValueCauseIgnoresIsLinked() {
        XCTAssertEqual(
            LedgerView.fulfillIntoValue(method: .cause, isLinked: false, destinationName: nil, charityName: "Red Cross"),
            "Red Cross"
        )
    }

    // MARK: - fulfillHeadlineSub

    func testFulfillHeadlineSubUnlinkedFutureIsNodeVerbatim() {
        let copy = LedgerView.fulfillHeadlineSub(method: .future, isLinked: false, amountOrGoal: 25, destinationName: nil, charityName: nil)
        XCTAssertEqual(copy.headline, CopyBank.Obligation.fulfillUnlinkedHeadline)
        XCTAssertEqual(copy.sub, CopyBank.Obligation.fulfillUnlinkedSub)
    }

    /// Named mutant: dropping the `guard isLinked else` (always returning
    /// the unlinked pair for `.future`) would make this fail — a linked
    /// savings record must NOT show "Link the account you put it into."
    func testFulfillHeadlineSubLinkedFutureReusesPutInstructionWithNoSub() {
        let copy = LedgerView.fulfillHeadlineSub(method: .future, isLinked: true, amountOrGoal: 25, destinationName: "Ally Savings", charityName: nil)
        XCTAssertEqual(copy.headline, CopyBank.Obligation.putInstruction(amount: 25, destination: "Ally Savings"))
        XCTAssertNil(copy.sub)
    }

    func testFulfillHeadlineSubCauseReusesGiveInstructionWithNoSub() {
        let copy = LedgerView.fulfillHeadlineSub(method: .cause, isLinked: true, amountOrGoal: 25, destinationName: nil, charityName: "Red Cross")
        XCTAssertEqual(copy.headline, CopyBank.Obligation.giveInstruction(amount: 25, cause: "Red Cross"))
        XCTAssertNil(copy.sub)
    }

    // MARK: - fulfillPrimaryCTALabel

    func testFulfillPrimaryCTALabelDefaultIsClaimCTA() {
        XCTAssertEqual(LedgerView.fulfillPrimaryCTALabel(failed: false, awaitingWitness: false), CopyBank.Obligation.claimCTA)
    }

    func testFulfillPrimaryCTALabelFailedIsTryAgain() {
        XCTAssertEqual(LedgerView.fulfillPrimaryCTALabel(failed: true, awaitingWitness: false), "try again")
    }

    /// Named mutant: checking `failed` before `awaitingWitness` (instead of
    /// the reverse) would make a failed-then-latched screen read "try
    /// again" instead of "watching for your transfer" — the latch must win.
    func testFulfillPrimaryCTALabelAwaitingWitnessWinsOverFailed() {
        XCTAssertEqual(LedgerView.fulfillPrimaryCTALabel(failed: true, awaitingWitness: true), "watching for your transfer")
    }

    // MARK: - Record fixture sanity (guards the fixture itself stays a
    // genuinely outstanding money record, since FulfillSheet is reachable
    // only when `record.isOutstanding`)

    func testFixtureRecordIsOutstanding() {
        XCTAssertTrue(record().isOutstanding)
    }
}
