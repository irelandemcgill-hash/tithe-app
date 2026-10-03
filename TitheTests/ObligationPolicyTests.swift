import XCTest
@testable import Tithe

// ObligationPolicy — the consequence moment's decisions, pure. Slice 4.
// Every pin mutation-verified; the mutant is named before it is applied.

final class ObligationPolicyStateTests: XCTestCase {

    // An obligation incurred at t0, windowDays later is the boundary.
    static let t0 = Date(timeIntervalSince1970: 1_800_000_000)   // after witnessLaunchDate
    static let legacyT0 = Date(timeIntervalSince1970: 1_700_000_000) // before it
    static let day: TimeInterval = 86_400

    private func record(triggeredAt: Date = t0, outcome: ConsequenceOutcome = .owed,
                        method: TitheMethod = .future, settledAt: Date? = nil,
                        claimedAt: Date? = nil, witnessedTransactionID: String? = nil,
                        attestedAt: Date? = nil, lapsedAt: Date? = nil) -> ConsequenceRecord {
        ConsequenceRecord(id: UUID(), triggeredAt: triggeredAt, method: method,
                          amountOrGoal: 25, goalType: nil, outcome: outcome,
                          settledAt: settledAt, claimedAt: claimedAt,
                          witnessedTransactionID: witnessedTransactionID,
                          attestedAt: attestedAt, lapsedAt: lapsedAt)
    }

    func testTheWindowIsTheRulesWindowFromTheMomentIncurred() {
        // ONE clock. Mutant that must die: measure from claimedAt.
        let r = record(claimedAt: Self.t0.addingTimeInterval(3 * Self.day))
        XCTAssertEqual(ObligationPolicy.windowCloses(for: r),
                       Self.t0.addingTimeInterval(Double(WitnessRule.windowDays) * Self.day))
    }

    func testAnOwedUnclaimedRecordIsOutstanding() {
        XCTAssertEqual(ObligationPolicy.state(of: record(), now: Self.t0), .outstanding)
    }

    func testAClaimedRecordInsideTheWindowIsPendingWitness() {
        let r = record(claimedAt: Self.t0.addingTimeInterval(Self.day))
        XCTAssertEqual(ObligationPolicy.state(of: r, now: Self.t0.addingTimeInterval(2 * Self.day)),
                       .pendingWitness)
    }

    func testAClaimedRecordWhoseWindowClosedIsLapsed() {
        // Day 7 inclusive is still pending; day 7 + 1s has lapsed.
        let r = record(claimedAt: Self.t0.addingTimeInterval(Self.day))
        let boundary = Self.t0.addingTimeInterval(Double(WitnessRule.windowDays) * Self.day)
        XCTAssertEqual(ObligationPolicy.state(of: r, now: boundary), .pendingWitness)
        XCTAssertEqual(ObligationPolicy.state(of: r, now: boundary.addingTimeInterval(1)), .lapsed)
    }

    func testAWitnessedAndSettledRecordIsVerified() {
        let r = record(settledAt: Self.t0.addingTimeInterval(Self.day), witnessedTransactionID: "txn-1")
        XCTAssertEqual(ObligationPolicy.state(of: r, now: Self.t0.addingTimeInterval(30 * Self.day)), .verified)
    }

    func testAnAttestedRecordIsAttestedForever() {
        let r = record(settledAt: Self.t0.addingTimeInterval(Self.day), attestedAt: Self.t0.addingTimeInterval(Self.day))
        XCTAssertEqual(ObligationPolicy.state(of: r, now: Self.t0.addingTimeInterval(400 * Self.day)), .attested)
    }

    func testASettledRecordWithNeitherMatchNorAttestationIsStillVerified_LegacyCharity() {
        // Charity settles via deep link with no witness fields. It is settled;
        // it is not the witness's business. Treated as verified for gating.
        let r = record(outcome: .completed, method: .cause, settledAt: Self.t0)
        XCTAssertEqual(ObligationPolicy.state(of: r, now: Self.t0), .verified)
    }

    func testFitnessAndFreshCompletedRecordsAreNotObligations() {
        XCTAssertEqual(ObligationPolicy.state(of: record(outcome: .completed, method: .wellbeing), now: Self.t0),
                       .notAnObligation)
        XCTAssertEqual(ObligationPolicy.state(of: record(outcome: .expired, method: .wellbeing), now: Self.t0),
                       .notAnObligation)
    }
}

final class ObligationPolicyGateTests: XCTestCase {
    typealias S = ObligationPolicyStateTests

    private func owed(triggeredAt: Date = S.t0, method: TitheMethod = .future,
                      claimedAt: Date? = nil, settledAt: Date? = nil) -> ConsequenceRecord {
        ConsequenceRecord(id: UUID(), triggeredAt: triggeredAt, method: method,
                          amountOrGoal: 25, goalType: nil, outcome: .owed,
                          settledAt: settledAt, claimedAt: claimedAt)
    }

    func testAnOutstandingObligationGates() {
        XCTAssertTrue(ObligationPolicy.gatesNextSession(records: [owed()], now: S.t0))
    }

    func testAPendingClaimLiftsTheGate() {
        let r = owed(claimedAt: S.t0.addingTimeInterval(S.day))
        XCTAssertFalse(ObligationPolicy.gatesNextSession(records: [r], now: S.t0.addingTimeInterval(2 * S.day)))
    }

    func testALapsedClaimReEngagesTheGate() {
        // Mutant that must die: treat lapsed like pending.
        let r = owed(claimedAt: S.t0.addingTimeInterval(S.day))
        let afterWindow = S.t0.addingTimeInterval(Double(WitnessRule.windowDays) * S.day + 1)
        XCTAssertTrue(ObligationPolicy.gatesNextSession(records: [r], now: afterWindow))
    }

    func testCharityObligationsGateToo() {
        XCTAssertTrue(ObligationPolicy.gatesNextSession(records: [owed(method: .cause)], now: S.t0))
    }

    func testAGrandfatheredObligationNeverGates() {
        // Incurred before the witness shipped. Mutant that must die: drop the
        // grandfather check — testers are locked out on upgrade.
        XCTAssertTrue(S.legacyT0 < ObligationPolicy.witnessLaunchDate, "fixture must predate launch")
        XCTAssertFalse(ObligationPolicy.gatesNextSession(records: [owed(triggeredAt: S.legacyT0)], now: S.t0))
    }

    func testNoObligationsNoGate() {
        XCTAssertFalse(ObligationPolicy.gatesNextSession(records: [], now: S.t0))
    }
}

final class ObligationPolicyEligibilityTests: XCTestCase {

    func testAttestationIsRefusedWhereTheWitnessCanOperate() {
        // Ruling C as code. Mutant that must die: return true for .available.
        XCTAssertFalse(ObligationPolicy.canAttest(.available))
        XCTAssertTrue(ObligationPolicy.canAttest(.notConsented))
        XCTAssertTrue(ObligationPolicy.canAttest(.refreshUnsupported))
        XCTAssertTrue(ObligationPolicy.canAttest(.noDestination))
        XCTAssertTrue(ObligationPolicy.canAttest(.itemDisconnected))
    }

    func testOnlyVerifiedCountsTowardThePublicTotal() {
        let t = Date(timeIntervalSince1970: 1_800_000_000)
        let verified = ConsequenceRecord(id: UUID(), triggeredAt: t, method: .future, amountOrGoal: 25,
                                         goalType: nil, outcome: .owed, settledAt: t,
                                         witnessedTransactionID: "txn-1")
        let attested = ConsequenceRecord(id: UUID(), triggeredAt: t, method: .future, amountOrGoal: 25,
                                         goalType: nil, outcome: .owed, settledAt: t, attestedAt: t)
        let outstanding = ConsequenceRecord(id: UUID(), triggeredAt: t, method: .future, amountOrGoal: 25,
                                            goalType: nil, outcome: .owed)
        XCTAssertTrue(ObligationPolicy.countsTowardPublicTotal(verified, now: t))
        // Mutant that must die: count attested — one member's self-report
        // inflates a number shown to everyone (task #54).
        XCTAssertFalse(ObligationPolicy.countsTowardPublicTotal(attested, now: t))
        XCTAssertFalse(ObligationPolicy.countsTowardPublicTotal(outstanding, now: t))
    }
}

final class ObligationPolicyTransitionTests: XCTestCase {
    typealias S = ObligationPolicyStateTests

    private func owed() -> ConsequenceRecord {
        ConsequenceRecord(id: UUID(), triggeredAt: S.t0, method: .future,
                          amountOrGoal: 25, goalType: nil, outcome: .owed)
    }
    private func match(for r: ConsequenceRecord, pending: Bool) -> WitnessMatch {
        WitnessMatch(obligationID: r.id.uuidString, transactionID: "txn-1", amount: 25, wasPending: pending)
    }

    func testClaimStampsClaimedAtAndNothingElse() {
        let before = owed()
        let after = ObligationPolicy.claim(before, now: S.t0.addingTimeInterval(S.day))
        XCTAssertEqual(after.claimedAt, S.t0.addingTimeInterval(S.day))
        XCTAssertNil(after.settledAt, "a claim is a word; it never settles")
        XCTAssertEqual(after.id, before.id)
        XCTAssertNil(before.claimedAt, "immutable copy — the original is untouched")
    }

    func testApplyingAMatchSettlesAndRecordsTheWitness() {
        let r = ObligationPolicy.claim(owed(), now: S.t0)
        let settled = ObligationPolicy.apply(match(for: r, pending: true), to: r, now: S.t0.addingTimeInterval(S.day))
        XCTAssertEqual(settled.settledAt, S.t0.addingTimeInterval(S.day))
        XCTAssertEqual(settled.witnessedTransactionID, "txn-1")
        XCTAssertEqual(settled.witnessWasPending, true)
        XCTAssertEqual(settled.outcome, .completed)
        XCTAssertEqual(ObligationPolicy.state(of: settled, now: S.t0.addingTimeInterval(2 * S.day)), .verified)
    }

    func testLapseClearsTheClaimAndStampsLapsedAt() {
        let r = ObligationPolicy.claim(owed(), now: S.t0)
        let lapsed = ObligationPolicy.lapse(r, now: S.t0.addingTimeInterval(8 * S.day))
        XCTAssertNil(lapsed.claimedAt)
        XCTAssertEqual(lapsed.lapsedAt, S.t0.addingTimeInterval(8 * S.day))
        XCTAssertEqual(ObligationPolicy.state(of: lapsed, now: S.t0.addingTimeInterval(8 * S.day)), .outstanding)
    }

    func testWithdrawRevertsASettlementToOutstanding() {
        // The integrity-bound pattern: the posted form contradicted the match.
        let r = ObligationPolicy.claim(owed(), now: S.t0)
        let settled = ObligationPolicy.apply(match(for: r, pending: true), to: r, now: S.t0)
        let withdrawn = ObligationPolicy.withdraw(settled)
        XCTAssertNil(withdrawn.settledAt)
        XCTAssertNil(withdrawn.witnessedTransactionID)
        XCTAssertNil(withdrawn.claimedAt)
        XCTAssertEqual(withdrawn.outcome, .owed)
        XCTAssertEqual(ObligationPolicy.state(of: withdrawn, now: S.t0), .outstanding)
    }

    func testAttestSettlesOnlyWhereTheWitnessCannotOperate() {
        let r = owed()
        // Mutant that must die: attest regardless of capability.
        XCTAssertNil(ObligationPolicy.attest(r, capability: .available, now: S.t0))
        let attested = ObligationPolicy.attest(r, capability: .refreshUnsupported, now: S.t0)
        XCTAssertEqual(attested?.attestedAt, S.t0)
        XCTAssertEqual(attested?.settledAt, S.t0)
        XCTAssertNil(attested?.witnessedTransactionID, "an attestation is not a witness")
        XCTAssertEqual(ObligationPolicy.state(of: attested!, now: S.t0), .attested)
    }

    // MARK: - FD-123(b): once the window has passed, the member's word is the only route
    //
    // Founder ruling 2026-09-19 ("FD-123 a yes, b yes, c yes"): "Once the 7-day
    // window has passed, the member may confirm on their word (the existing
    // attest path)." PROPOSED here, NOT APPLIED.
    //
    // The boundary is the SAME one `state(of:)` uses, and the same one the
    // matching rule uses (`witnessRule.js` deadline `incurredAt + WINDOW_DAYS`).
    // Past it no transfer can ever be witnessed, so refusing the word leaves a
    // member with a working bank permanently locked out of their own app.

    private var pastWindow: Date { S.t0.addingTimeInterval(Double(WitnessRule.windowDays) * S.day + 1) }

    func testTheWindowBoundaryIsExactlyTheOneTheStateUses() {
        let r = owed()
        let closes = ObligationPolicy.windowCloses(for: r)
        XCTAssertFalse(ObligationPolicy.windowHasPassed(for: r, now: closes),
                       "day 7 inclusive is still open, as state(of:) reads it")
        XCTAssertTrue(ObligationPolicy.windowHasPassed(for: r, now: closes.addingTimeInterval(1)))
    }

    func testAttestIsAllowedOnceTheWindowHasPassedEvenWhereTheWitnessCanOperate() throws {
        // *** NAMED MUTANT (b1) — restore `guard canAttest(capability)` alone:
        // this returns nil and the member is locked out forever. Dies here.
        // XCTUnwrap, never a force unwrap: a mutant must fail this test, not
        // crash the runner out from under the rest of the suite.
        let r = ObligationPolicy.claim(owed(), now: S.t0)
        XCTAssertEqual(ObligationPolicy.state(of: r, now: pastWindow), .lapsed)
        let attested = try XCTUnwrap(ObligationPolicy.attest(r, capability: .available, now: pastWindow),
                                     "past the window the word is the only route left; it must not be refused")
        XCTAssertEqual(attested.attestedAt, pastWindow)
        XCTAssertEqual(attested.settledAt, pastWindow)
        XCTAssertNil(attested.witnessedTransactionID, "an attestation is still not a witness")
        XCTAssertEqual(ObligationPolicy.state(of: attested, now: pastWindow), .attested)
        XCTAssertFalse(ObligationPolicy.gatesNextSession(records: [attested], now: pastWindow),
                       "and the gate lifts — that is the whole point of the ruling")
    }

    func testAnUnclaimedObligationPastTheWindowCanAlsoBeAttested() {
        // The ruling is about the WINDOW, not about having claimed. A member who
        // never tapped "I've made the transfer" is `.outstanding`, not `.lapsed`,
        // and is just as unable to be witnessed on day 8.
        //
        // *** NAMED MUTANT (b2) — gate on `state(of:) == .lapsed` instead of on
        // the window: this returns nil for the never-claimed member. Dies here.
        let r = owed()
        XCTAssertEqual(ObligationPolicy.state(of: r, now: pastWindow), .outstanding)
        XCTAssertNotNil(ObligationPolicy.attest(r, capability: .available, now: pastWindow))
    }

    func testAttestIsStillRefusedInsideTheWindowWhereTheWitnessCanOperate() {
        // Ruling C is untouched for the window's own seven days: while the
        // witness can still see the transfer, the word is not offered.
        let r = owed()
        let insideWindow = S.t0.addingTimeInterval(6 * S.day)
        XCTAssertNil(ObligationPolicy.attest(r, capability: .available, now: insideWindow))
        XCTAssertFalse(ObligationPolicy.windowHasPassed(for: r, now: insideWindow))
    }

    func testCanAttestStillAnswersForCapabilityAlone() {
        // The capability rule itself is unchanged — nothing downstream that
        // asks only about capability has shifted under it.
        XCTAssertFalse(ObligationPolicy.canAttest(.available))
        XCTAssertTrue(ObligationPolicy.canAttest(.itemDisconnected))
    }
}

// MARK: - C-5: an answer about an obligation the check was NOT about (register §T addendum 60)

final class ObligationPolicyApplyOtherTests: XCTestCase {

    static let t0 = Date(timeIntervalSince1970: 1_800_000_000)
    private var now: Date { Self.t0.addingTimeInterval(3_600) }

    private func record(settledAt: Date? = nil, claimedAt: Date? = nil, txn: String? = nil,
                        wasPending: Bool? = nil, attestedAt: Date? = nil,
                        method: TitheMethod = .future) -> ConsequenceRecord {
        ConsequenceRecord(id: UUID(), triggeredAt: Self.t0, method: method, amountOrGoal: 25, goalType: nil,
                          outcome: settledAt == nil ? .owed : .completed,
                          settledAt: settledAt, claimedAt: claimedAt,
                          witnessedTransactionID: txn, witnessWasPending: wasPending, attestedAt: attestedAt)
    }
    private func heldOnPending() -> ConsequenceRecord {
        record(settledAt: Self.t0.addingTimeInterval(600), claimedAt: Self.t0.addingTimeInterval(300),
               txn: "pend-A", wasPending: true)
    }
    private func match(_ r: ConsequenceRecord, _ txn: String, pending: Bool = false) -> WitnessMatch {
        WitnessMatch(obligationID: r.id.uuidString, transactionID: txn, amount: 25, wasPending: pending)
    }

    func testAWithdrawalRevertsARecordHeldOnAPendingTransfer() {
        let next = ObligationPolicy.applyOther(.withdrawn, to: heldOnPending(), now: now)
        XCTAssertNotNil(next)
        XCTAssertEqual(next.map { ObligationPolicy.state(of: $0, now: now) }, .outstanding)
        XCTAssertNil(next?.witnessedTransactionID)
    }

    /// *** NAMED MUTANT (c5-withdraw-any) — return `withdraw(record)` for every `.withdrawn`:
    ///     the posted, attested and open records are reverted. Dies on the first nil. ***
    func testAWithdrawalTouchesNothingElse() {
        let posted = record(settledAt: Self.t0.addingTimeInterval(600), txn: "txn-1", wasPending: false)
        let attested = record(settledAt: Self.t0.addingTimeInterval(600), attestedAt: Self.t0.addingTimeInterval(600))
        let pendingWitness = record(claimedAt: Self.t0.addingTimeInterval(60))
        let outstanding = record()
        for r in [posted, attested, pendingWitness, outstanding] {
            XCTAssertNil(ObligationPolicy.applyOther(.withdrawn, to: r, now: now),
                         "\(ObligationPolicy.state(of: r, now: now)) is never reverted by another check")
        }
    }

    func testAMatchSettlesAnOpenRecord() {
        let lapsedNow = Self.t0.addingTimeInterval(Double(WitnessRule.windowDays + 1) * 86_400)
        let cases: [(ConsequenceRecord, Date)] = [
            (record(), now),                                                // outstanding
            (record(claimedAt: Self.t0.addingTimeInterval(60)), now),       // pending witness
            (record(claimedAt: Self.t0.addingTimeInterval(60)), lapsedNow), // lapsed
        ]
        for (r, at) in cases {
            let next = ObligationPolicy.applyOther(.match(match(r, "txn-C")), to: r, now: at)
            XCTAssertEqual(next?.witnessedTransactionID, "txn-C")
            XCTAssertEqual(next.map { ObligationPolicy.state(of: $0, now: at) }, .verified)
            // `updated` (a pending match whose answer was lost, now posted) settles an open record too.
            XCTAssertEqual(ObligationPolicy.applyOther(.updated(match(r, "txn-U")), to: r, now: at)?
                .witnessedTransactionID, "txn-U")
        }
    }

    /// *** NAMED MUTANT (c5-id-unchecked) — drop the obligationID guard: another obligation's
    ///     match settles this one. Dies here. ***
    func testAMatchNamingADifferentObligationIsIgnored() {
        let r = record()
        let other = WitnessMatch(obligationID: UUID().uuidString, transactionID: "txn-C", amount: 25, wasPending: false)
        XCTAssertNil(ObligationPolicy.applyOther(.match(other), to: r, now: now))
        XCTAssertNil(ObligationPolicy.applyOther(.updated(other), to: r, now: now))
    }

    /// *** NAMED MUTANT (c5-rematch-same) — drop the `!= witnessedTransactionID` guard: the
    ///     same transaction rewrites `settledAt`. Dies on the first nil. ***
    func testAHeldOnPendingRecordMovesOnlyToADifferentTransaction() {
        let held = heldOnPending()
        XCTAssertNil(ObligationPolicy.applyOther(.match(match(held, "pend-A", pending: true)), to: held, now: now))
        let moved = ObligationPolicy.applyOther(.updated(match(held, "txn-posted")), to: held, now: now)
        XCTAssertEqual(moved?.witnessedTransactionID, "txn-posted")
        XCTAssertEqual(moved?.witnessWasPending, false)
        let posted = record(settledAt: Self.t0.addingTimeInterval(600), txn: "txn-1", wasPending: false)
        XCTAssertNil(ObligationPolicy.applyOther(.match(match(posted, "txn-2")), to: posted, now: now),
                     "a posted settlement is never moved by another check")
    }

    func testOtherOutcomesAndNonSavingsRecordsChangeNothing() {
        for outcome: WitnessCheckResponse.Outcome in [.noMatch, .notConsented, .unknown("x")] {
            XCTAssertNil(ObligationPolicy.applyOther(outcome, to: heldOnPending(), now: now))
            XCTAssertNil(ObligationPolicy.applyOther(outcome, to: record(), now: now))
        }
        let cause = record(method: .cause)
        XCTAssertNil(ObligationPolicy.applyOther(.match(match(cause, "txn-C")), to: cause, now: now))
    }
}
