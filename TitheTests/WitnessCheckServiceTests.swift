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

    // MARK: - Slice 4: capability + reconcile outcomes

    func testCapabilityDecodesAndDefaultsToAvailable() {
        // Safe default: .available means attestation is NOT offered.
        // Mutant that must die: default to .notConsented — attestation leaks
        // to members whose bank can be witnessed.
        XCTAssertEqual(decode(["outcome": "noMatch", "capability": "refreshUnsupported"]).capability, .refreshUnsupported)
        XCTAssertEqual(decode(["outcome": "noMatch"]).capability, .available)
        XCTAssertEqual(decode(["outcome": "noMatch", "capability": "somethingNew"]).capability, .available)
    }

    func testWithdrawnAndUpdatedDecode() {
        XCTAssertEqual(decode(["outcome": "withdrawn"]).outcome, .withdrawn)
        let updated = decode(["outcome": "updated",
                              "match": ["obligationID": "ob-1", "transactionID": "post-1",
                                        "amount": 25.0, "wasPending": false]])
        XCTAssertEqual(updated.outcome,
                       .updated(WitnessMatch(obligationID: "ob-1", transactionID: "post-1", amount: 25.0, wasPending: false)))
        // An updated outcome with a malformed payload is unknown — never a match.
        XCTAssertEqual(decode(["outcome": "updated", "match": ["amount": "x"]]).outcome, .unknown("updated"))
    }

    func testTheRequestPayloadCarriesTheObligationAndTheFlag() {
        let record = ConsequenceRecord(id: UUID(), triggeredAt: Date(timeIntervalSince1970: 1_800_000_000),
                                       method: .future, amountOrGoal: 25, goalType: nil, outcome: .owed)
        let payload = WitnessCheckService.payload(for: record, refresh: false)
        XCTAssertEqual(payload["obligationID"] as? String, record.id.uuidString)
        XCTAssertEqual(payload["amount"] as? Double, 25)
        XCTAssertEqual(payload["incurredAt"] as? Double, 1_800_000_000)
        XCTAssertEqual(payload["refresh"] as? Bool, false)
        XCTAssertNil(payload["windowDays"], "the window is the server's law; the client never sends one")
    }
}
