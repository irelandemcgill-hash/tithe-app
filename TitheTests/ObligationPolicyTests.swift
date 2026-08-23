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
}
