import XCTest
@testable import Tithe

// ObligationSurface — Slice 5's pure presenter (spec §4). One surface from
// the store's records; gating first, oldest first, grandfather excluded,
// recede bounded. Every pin mutation-verified; mutants named before applied.
final class ObligationSurfaceTests: XCTestCase {

    static let t0 = Date(timeIntervalSince1970: 1_800_000_000)      // after witnessLaunchDate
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

    func testAnOutstandingRecordSurfaces() {
        let r = record()
        guard case .outstanding(let surfaced, let others) =
            ObligationSurface.resolve(records: [r], now: Self.t0) else { return XCTFail() }
        XCTAssertEqual(surfaced.id, r.id)
        XCTAssertEqual(others, 0)
    }

    func testTheOldestGatingObligationOwnsTheCard() {
        // Mutant that must die: sorted by newest first.
        let older = record(triggeredAt: Self.t0)
        let newer = record(triggeredAt: Self.t0.addingTimeInterval(Self.day))
        guard case .outstanding(let surfaced, let others) =
            ObligationSurface.resolve(records: [newer, older], now: Self.t0.addingTimeInterval(2 * Self.day))
        else { return XCTFail() }
        XCTAssertEqual(surfaced.id, older.id)
        XCTAssertEqual(others, 1)
    }

    func testALapsedRecordSurfacesAsLapsed() {
        // Claimed, window closed, nothing witnessed.
        let r = record(claimedAt: Self.t0.addingTimeInterval(Self.day))
        let after = Self.t0.addingTimeInterval(Double(WitnessRule.windowDays + 1) * Self.day)
        guard case .lapsed = ObligationSurface.resolve(records: [r], now: after) else { return XCTFail() }
    }

    func testGatingOutranksPending() {
        let pending = record(claimedAt: Self.t0.addingTimeInterval(3600))
        let outstanding = record(triggeredAt: Self.t0.addingTimeInterval(Self.day))
        guard case .outstanding(let surfaced, _) =
            ObligationSurface.resolve(records: [pending, outstanding], now: Self.t0.addingTimeInterval(2 * Self.day))
        else { return XCTFail() }
        XCTAssertEqual(surfaced.id, outstanding.id)
    }

    func testAPendingRecordSurfacesWhenNothingGates() {
        let r = record(claimedAt: Self.t0.addingTimeInterval(3600))
        guard case .pending(let surfaced) =
            ObligationSurface.resolve(records: [r], now: Self.t0.addingTimeInterval(Self.day))
        else { return XCTFail() }
        XCTAssertEqual(surfaced.id, r.id)
    }

    func testAFreshlyVerifiedRecordRecedes() {
        let now = Self.t0.addingTimeInterval(2 * Self.day)
        let r = record(settledAt: now.addingTimeInterval(-3600),
                       claimedAt: Self.t0, witnessedTransactionID: "txn")
        guard case .settledRecede(_, let attested) =
            ObligationSurface.resolve(records: [r], now: now) else { return XCTFail() }
        XCTAssertFalse(attested)
    }

    func testAFreshlyAttestedRecordRecedesOnItsWord() {
        let now = Self.t0.addingTimeInterval(2 * Self.day)
        let r = record(settledAt: now.addingTimeInterval(-3600), attestedAt: now.addingTimeInterval(-3600))
        guard case .settledRecede(_, let attested) =
            ObligationSurface.resolve(records: [r], now: now) else { return XCTFail() }
        XCTAssertTrue(attested)
    }

    func testTheRecedeWindowBoundsTheSettledCard() {
        // Mutant that must die: >= on the recede comparison.
        let now = Self.t0.addingTimeInterval(3 * Self.day)
        let r = record(settledAt: now.addingTimeInterval(-ObligationSurface.recedeWindow - 3600),
                       claimedAt: Self.t0, witnessedTransactionID: "txn")
        XCTAssertEqual(ObligationSurface.resolve(records: [r], now: now), .none)
    }

    func testAGrandfatheredRecordNeverSurfaces() {
        // Mutant that must die: drop the witnessLaunchDate filter.
        let r = record(triggeredAt: Self.legacyT0)
        XCTAssertEqual(ObligationSurface.resolve(records: [r], now: Self.t0), .none)
    }

    func testAFitnessRecordNeverSurfaces() {
        let r = record(method: .wellbeing)
        XCTAssertEqual(ObligationSurface.resolve(records: [r], now: Self.t0), .none)
    }

    func testACharityObligationSurfaces() {
        let r = record(method: .cause)
        guard case .outstanding(let surfaced, _) =
            ObligationSurface.resolve(records: [r], now: Self.t0) else { return XCTFail() }
        XCTAssertEqual(surfaced.method, .cause)
    }

    func testNoRecordsMeansNoSurface() {
        XCTAssertEqual(ObligationSurface.resolve(records: [], now: Self.t0), .none)
    }
}
