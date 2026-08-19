import XCTest
@testable import Tithe

// MARK: - WitnessCheckServiceTests
//
// Witness Slice 3, Task 5 — the client seam. The service wraps the
// witnessCheck callable; everything it DECIDES is the decode, and the decode
// is pure, so it is pinned here without Firebase.
//
// The pin that matters most: an outcome this client does not recognize is
// named `.unknown` — NEVER a crash, and NEVER a match. Defaulting to match
// would be the lie that settles unpaid obligations from a server typo.

final class WitnessCheckServiceTests: XCTestCase {

    private func decode(_ raw: Any?) -> WitnessCheckResponse {
        WitnessCheckResponse.decode(raw)
    }

    // MARK: The three server outcomes

    func testAMatchDecodesWithItsPayload() {
        let response = decode([
            "outcome": "match",
            "refreshUnsupported": false,
            "match": ["obligationID": "ob-1", "transactionID": "txn-1",
                      "amount": 25.0, "wasPending": true],
        ])
        XCTAssertEqual(response.outcome,
                       .match(WitnessMatch(obligationID: "ob-1", transactionID: "txn-1",
                                           amount: 25.0, wasPending: true)))
        XCTAssertFalse(response.refreshUnsupported)
    }

    func testNoMatchAndNotConsentedDecode() {
        XCTAssertEqual(decode(["outcome": "noMatch"]).outcome, .noMatch)
        XCTAssertEqual(decode(["outcome": "notConsented"]).outcome, .notConsented)
    }

    func testRefreshUnsupportedDefaultsFalseAndDecodesTrue() {
        XCTAssertFalse(decode(["outcome": "noMatch"]).refreshUnsupported)
        XCTAssertTrue(decode(["outcome": "noMatch", "refreshUnsupported": true]).refreshUnsupported)
    }

    // MARK: The safety floor

    func testAnUnrecognizedOutcomeIsNamedUnknownNeverAMatch() {
        // Mutant that must die: default to .match — the lie that settles
        // unpaid obligations.
        let response = decode(["outcome": "settledEverythingTrustMe"])
        XCTAssertEqual(response.outcome, .unknown("settledEverythingTrustMe"))
    }

    func testAMatchOutcomeWithAMalformedPayloadIsUnknownNotAFabricatedMatch() {
        // The server said match but the payload cannot be read — the client
        // must not invent one.
        let response = decode(["outcome": "match", "match": ["amount": "not-a-number"]])
        XCTAssertEqual(response.outcome, .unknown("match"))
    }

    func testGarbageNeverCrashes() {
        XCTAssertEqual(decode(nil).outcome, .unknown(""))
        XCTAssertEqual(decode("a string").outcome, .unknown(""))
        XCTAssertEqual(decode([:] as [String: Any]).outcome, .unknown(""))
        XCTAssertEqual(decode(["outcome": 42]).outcome, .unknown(""))
    }
}
