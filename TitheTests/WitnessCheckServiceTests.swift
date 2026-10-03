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

    // MARK: - C-5: the answer for every obligation the check carried (register §T addendum 60)

    func testC5_resultsDecodeOnePerObligation() {
        let response = decode([
            "outcome": "noMatch",
            "results": [
                "ob-B": ["outcome": "noMatch"],
                "ob-A": ["outcome": "withdrawn"],
                "ob-C": ["outcome": "match",
                         "match": ["obligationID": "ob-C", "transactionID": "txn-C",
                                   "amount": 25.0, "wasPending": false]],
            ],
        ])
        XCTAssertEqual(response.outcome, .noMatch, "the head is still the primary's answer")
        XCTAssertEqual(response.results["ob-B"], .noMatch)
        XCTAssertEqual(response.results["ob-A"], .withdrawn)
        XCTAssertEqual(response.results["ob-C"],
                       .match(WitnessMatch(obligationID: "ob-C", transactionID: "txn-C",
                                           amount: 25.0, wasPending: false)))
    }

    /// *** NAMED MUTANT (c5-results-trusting) — decode an entry's "match" without the head
    ///     decoder's payload check: the partial entry becomes a match. Dies on `ob-D`. ***
    func testC5_aMalformedEntryIsUnknownNeverAMatch() {
        let response = decode([
            "outcome": "noMatch",
            "results": [
                "ob-A": ["outcome": "match"],      // no payload
                "ob-B": "garbage",
                "ob-C": ["outcome": "settled-by-magic"],
                "ob-D": ["outcome": "match", "match": ["transactionID": "t"]],   // partial payload
            ],
        ])
        XCTAssertEqual(response.results["ob-A"], .unknown("match"))
        XCTAssertEqual(response.results["ob-B"], .unknown(""))
        XCTAssertEqual(response.results["ob-C"], .unknown("settled-by-magic"))
        XCTAssertEqual(response.results["ob-D"], .unknown("match"))
    }

    /// *** NAMED MUTANT (c5-results-dropped) — `decode` returns the head without `results`:
    ///     dies on the first test above; this one pins the absent case. ***
    func testC5_noResultsKeyMeansNoOtherAnswers() {
        XCTAssertEqual(decode(["outcome": "noMatch"]).results, [:])
        XCTAssertEqual(decode(["outcome": "noMatch", "results": "nope"]).results, [:])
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

    // MARK: - FD-123(c): the whole outstanding list rides one call
    //
    // PROPOSED 2026-09-19, NOT YET RULED. Obligations live on the device
    // (`ConsequenceStore`), so the server cannot enumerate them — the client
    // names every one it still owes, and the server resolves them all against
    // ONE drain before the sync cursor advances.

    private func record(_ id: UUID = UUID(), at seconds: TimeInterval, amount: Double = 25,
                        method: TitheMethod = .future,
                        outcome: ConsequenceOutcome = .owed,
                        claimedAt: Date? = nil, settledAt: Date? = nil) -> ConsequenceRecord {
        ConsequenceRecord(id: id, triggeredAt: Date(timeIntervalSince1970: seconds),
                          method: method, amountOrGoal: amount, goalType: nil,
                          outcome: outcome, settledAt: settledAt, claimedAt: claimedAt)
    }

    /// Anchored past `ObligationPolicy.witnessLaunchDate` so the grandfather
    /// filter is not what these pins are measuring.
    private var base: TimeInterval { 1_800_000_000 }

    func testThePayloadCarriesEveryOutstandingObligationWithThePrimaryFirst() {
        // *** NAMED MUTANT (c3) — send only the primary (drop `others` from the
        // payload): the list has one entry and the server is back to discarding
        // the other obligation's credit. Dies on the count and the order.
        let primary = record(at: base, amount: 25)
        let other = record(at: base + 86_400, amount: 40)
        let payload = WitnessCheckService.payload(for: primary, refresh: true, others: [other])

        let list = payload["obligations"] as? [[String: Any]]
        XCTAssertEqual(list?.count, 2)
        XCTAssertEqual(list?.first?["obligationID"] as? String, primary.id.uuidString,
                       "the primary leads the list — it is the one the legacy response answers for")
        XCTAssertEqual(list?.last?["obligationID"] as? String, other.id.uuidString)
        XCTAssertEqual(list?.last?["amount"] as? Double, 40)
        XCTAssertEqual(list?.last?["incurredAt"] as? Double, base + 86_400)
        // The legacy triple is still there, unchanged, so an installed build's
        // server (which has never heard of `obligations`) answers exactly as today.
        XCTAssertEqual(payload["obligationID"] as? String, primary.id.uuidString)
        XCTAssertEqual(payload["amount"] as? Double, 25)
    }

    func testWithNoOtherObligationsTheListIsJustThePrimary() {
        let primary = record(at: base)
        let list = WitnessCheckService.payload(for: primary, refresh: false)["obligations"] as? [[String: Any]]
        XCTAssertEqual(list?.count, 1)
        XCTAssertEqual(list?.first?["obligationID"] as? String, primary.id.uuidString)
    }

    func testOthersSelectsOnlyTheMemberOwnUnsettledMoneyObligationsOldestFirst() {
        // *** NAMED MUTANT (c4) — drop the `id != record.id` exclusion: the
        // primary appears twice in the list. Dies on the count.
        let now = Date(timeIntervalSince1970: base + 10 * 86_400)
        let primary = record(at: base + 5 * 86_400)
        let newer = record(at: base + 3 * 86_400)              // outstanding
        let older = record(at: base + 86_400, claimedAt: Date(timeIntervalSince1970: base + 86_400))
        let fitness = record(at: base + 2 * 86_400, method: .wellbeing)
        let settled = record(at: base + 2 * 86_400, outcome: .completed,
                             settledAt: Date(timeIntervalSince1970: base + 3 * 86_400))
        let grandfathered = record(at: 1_700_000_000)          // before the witness shipped

        let others = WitnessCheckService.others(
            besides: primary,
            in: [primary, newer, older, fitness, settled, grandfathered],
            now: now)

        XCTAssertEqual(others.map(\.id), [older.id, newer.id],
                       "oldest first, money only, unsettled only, never the primary itself")
    }

    // MARK: C-5: the records held on a pending transfer ride every check (register §T addendum 60)

    private func heldOnPending(at seconds: TimeInterval, txn: String = "pend-1") -> ConsequenceRecord {
        ConsequenceRecord(id: UUID(), triggeredAt: Date(timeIntervalSince1970: seconds),
                          method: .future, amountOrGoal: 25, goalType: nil, outcome: .completed,
                          settledAt: Date(timeIntervalSince1970: seconds + 600),
                          claimedAt: Date(timeIntervalSince1970: seconds + 300),
                          witnessedTransactionID: txn, witnessWasPending: true)
    }

    /// *** NAMED MUTANT (c5-list-omits-pending-held) — restore `.verified` to the excluded
    ///     arm: the pending-held record is missing. Dies on the ids. ***
    func testC5_aRecordHeldOnAPendingTransferRidesEveryCheckAfterTheLiveOnes() {
        let now = Date(timeIntervalSince1970: base + 10 * 86_400)
        let primary = record(at: base + 5 * 86_400)
        let live = record(at: base + 3 * 86_400)
        let heldOld = heldOnPending(at: base + 86_400)
        let posted = ConsequenceRecord(id: UUID(), triggeredAt: Date(timeIntervalSince1970: base + 2 * 86_400),
                                       method: .future, amountOrGoal: 25, goalType: nil, outcome: .completed,
                                       settledAt: Date(timeIntervalSince1970: base + 2 * 86_400 + 600),
                                       witnessedTransactionID: "txn-posted", witnessWasPending: false)
        let attested = ConsequenceRecord(id: UUID(), triggeredAt: Date(timeIntervalSince1970: base + 2 * 86_400),
                                         method: .future, amountOrGoal: 25, goalType: nil, outcome: .completed,
                                         settledAt: Date(timeIntervalSince1970: base + 9 * 86_400),
                                         attestedAt: Date(timeIntervalSince1970: base + 9 * 86_400))

        let others = WitnessCheckService.others(besides: primary,
                                                in: [primary, heldOld, posted, attested, live],
                                                now: now)

        XCTAssertEqual(others.map(\.id), [live.id, heldOld.id],
                       "live first; then the record the server can still take back; never a posted or attested one")
    }

    /// *** NAMED MUTANT (c5-cap-order) — one oldest-first sort for everything: thirty older
    ///     pending-held records fill the capped list and the live one is cut. Dies here. ***
    func testC5_theCapKeepsLiveObligationsBeforePendingHeldOnes() {
        let now = Date(timeIntervalSince1970: base + 10 * 86_400)
        let primary = record(at: base + 5 * 86_400)
        let held = (0..<30).map { heldOnPending(at: base + Double($0) * 60, txn: "pend-\($0)") }
        let live = record(at: base + 4 * 86_400)
        let others = WitnessCheckService.others(besides: primary, in: [primary] + held + [live], now: now)
        let sent = WitnessCheckService.payload(for: primary, refresh: false, others: others)["obligations"] as? [[String: Any]]
        XCTAssertEqual(sent?.count, WitnessCheckService.maxObligationsPerCall)
        XCTAssertTrue(sent?.contains { ($0["obligationID"] as? String) == live.id.uuidString } ?? false,
                      "a live obligation is never cut for a pending-held one")
    }

    func testTheListIsBoundedSoOneCallCannotGrowWithoutLimit() {
        // The server refuses more than 25 entries (its own boundary check); the
        // client must never build a request the server will reject outright.
        let primary = record(at: base)
        let many = (0..<40).map { record(at: base + Double($0)) }
        let list = WitnessCheckService.payload(for: primary, refresh: false, others: many)["obligations"] as? [[String: Any]]
        XCTAssertEqual(list?.count, 25)
    }

    // MARK: - F9 (whole-plan review W-1, 2026-09-19) — the twin constant
    //
    // The cap above is asserted against a hand-typed 25 on the Swift side only. The number that
    // actually decides the outcome lives TWICE: `WitnessCheckService.maxObligationsPerCall` and
    // `MAX_OBLIGATIONS_PER_CALL` in `backend/functions/index.js`, whose `onCall` handler throws
    // `invalid-argument` on a longer list. Founder-tunable in BOTH languages or neither — the
    // same discipline `WitnessRuleTests` states for `windowDays`/`graceDays`. Lowering the JS
    // cap alone would turn every over-cap member's check into a hard error with nothing failing
    // here first, so the number is read out of the JS file rather than restated.

    func testTheObligationsCapIsTheSameNumberInBothLanguages() throws {
        // Comment-stripped (wave re-review): read raw, this pin was satisfiable by a
        // COMMENTED-OUT declaration while the live one said something else, or was gone.
        // `codeOnly` handles `//` and `/* … */`, which is every comment form in this file.
        let js = RedesignSourceScan.codeOnly(
            try RedesignSourceScan.sourceFile("backend/functions/index.js"))
        let declaration = "const MAX_OBLIGATIONS_PER_CALL = "
        guard let start = js.range(of: declaration),
              let end = js.range(of: ";", range: start.upperBound..<js.endIndex),
              let serverCap = Int(js[start.upperBound..<end.lowerBound].trimmingCharacters(in: .whitespaces))
        else {
            return XCTFail("`\(declaration)<n>;` is no longer declared in backend/functions/index.js — the client's cap now has no twin to agree with")
        }
        XCTAssertEqual(serverCap, WitnessCheckService.maxObligationsPerCall,
                       "the obligations cap is founder-tunable in BOTH languages or neither: the client would build a list the callable rejects with invalid-argument")
    }

    // MARK: - Hunt #5(a) (2026-09-20) — the four silent `.unknown` arms

    /// `decode` has four `.unknown` arms (`:49-51`, `:58-62`, `:74-77`, `:80-82`) and logged none
    /// of them, so an undecodable server MATCH — after which the cursor has already advanced and
    /// the credit is consumed — left no trace anywhere. Log lines only: mapping `.unknown` to
    /// `.failed` lives in `SettlementService.swift:238`, which is digest-pinned and is a founder
    /// proposal, untouched here.
    ///
    /// Each arm is checked by looking BACKWARD from its own `outcome: .unknown(` for a nearby
    /// `logUnknown(` call — not forward, and not "anywhere in the file" — so the pin actually
    /// ties each arm to ITS OWN log call rather than being satisfiable by one log call anywhere.
    ///
    /// *** NAMED MUTANT (unknown-arm-silent) — delete the log call from the malformed-match arm
    ///     (`:58-62`): dies on that arm's own assertion (index 1), naming it. ***
    func test_everyUnknownDecodeArmLeavesATrace() throws {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Services/WitnessCheckService.swift"))
        let delimiter = "outcome: .unknown("
        var arms: [Range<String.Index>] = []
        var searchRange = code.startIndex..<code.endIndex
        while let found = code.range(of: delimiter, range: searchRange) {
            arms.append(found)
            searchRange = found.upperBound..<code.endIndex
        }
        XCTAssertEqual(arms.count, 4, "the premise: four arms answer unknown")
        for (i, armRange) in arms.enumerated() {
            let windowStart = code.index(armRange.lowerBound, offsetBy: -300, limitedBy: code.startIndex) ?? code.startIndex
            let window = code[windowStart..<armRange.lowerBound]
            XCTAssertTrue(window.contains("logUnknown("), "arm \(i) answers unknown in silence")
        }
        XCTAssertTrue(code.contains("private static func logUnknown("), "one named place, four callers")
        // No personal data: the log takes the outcome STRING and nothing from the payload.
        XCTAssertFalse(code.contains("logUnknown(dict"), "the payload never reaches the log")
        // Behaviour is unchanged — still `.unknown`, still safe.
        let r = decode(["outcome": "match"]) // malformed: no `match` key
        XCTAssertEqual(r.outcome, .unknown("match"))
        XCTAssertEqual(r.capability, .available)
    }

    /// F11 (whole-plan review, 2026-09-20). `logUnknown` interpolated the server-supplied
    /// `outcome` string at `privacy: .public`, so an arbitrary server-controlled string reached
    /// the unified log in the clear. Not verified as a closed server enum — default (private)
    /// interpolation is the safe assumption for any server-supplied string.
    /// *** NAMED MUTANT (witness-outcome-logged-public) — restore `privacy: .public` on the
    ///     `outcome` interpolation: dies on the assertion below. ***
    func test_theServerSuppliedOutcomeIsNotLoggedPublic() throws {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Services/WitnessCheckService.swift"))
        guard let range = code.range(of: "private static func logUnknown(") else {
            return XCTFail("logUnknown not found")
        }
        let body = String(code[range.upperBound...].prefix(400))
        XCTAssertFalse(body.contains("\\(outcome, privacy: .public)"),
                       "a server-supplied string must not be logged at public privacy")
    }
}
