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
