import XCTest
@testable import Tithe

// MARK: - ConsequenceConfirmationViewTests (Tabs & Surfaces Task 7, §L.1)
//
// Targeted resolver test closing the recon's WIRING-FLAG Moderate: does
// dismissing the (rebuilt) conseqConfirm photo statement land Home on
// `.transferPending` by dismissal alone? Step 1 proves the gap is real —
// `ObligationSurface.resolve` needs `claimedAt` set, and nothing in the
// trigger flow sets it. Step 2 proves the fix —
// `ConsequenceService.claimJustRecordedIfOwed()` sets it, and is a no-op
// for the `.completed` outcome this task's rebuilt screen actually renders.

final class ConsequenceConfirmationViewTests: XCTestCase {

    var testDefaults: UserDefaults!
    var store: ConsequenceStore!

    override func setUp() {
        super.setUp()
        testDefaults = UserDefaults(suiteName: "test.conseqConfirm.resolver")
        testDefaults.removePersistentDomain(forName: "test.conseqConfirm.resolver")
        store = ConsequenceStore(defaults: testDefaults)
    }

    override func tearDown() {
        testDefaults.removePersistentDomain(forName: "test.conseqConfirm.resolver")
        super.tearDown()
    }

    private func makeService() async -> ConsequenceService {
        let s = store!
        return await MainActor.run { ConsequenceService(consequenceStore: s) }
    }

    private static let t0 = Date(timeIntervalSince1970: 1_800_000_000) // after witnessLaunchDate

    // MARK: - Step 1: the genuine finding (RED)

    /// A freshly triggered `.owed` money record, no `claimedAt` — exactly
    /// what `triggerSavings`/every failed-donation branch in
    /// `ConsequenceService` writes. `ObligationSurface.resolve` must NOT
    /// classify this `.pending` (obPending / `.transferPending`) purely
    /// because a consequence was recorded — a record needs `claimedAt` to
    /// become pending witness (`ObligationPolicy.state`). This is the
    /// dismissal-alone gap: recording a consequence is not the same act as
    /// claiming a transfer.
    func testAFreshUnclaimedOwedRecordResolvesOutstandingNotPending() {
        let record = ConsequenceRecord(
            id: UUID(), triggeredAt: Self.t0, method: .future,
            amountOrGoal: 25, goalType: nil, outcome: .owed
        )
        store.append(record)

        let surface = ObligationSurface.resolve(records: store.loadAll(), now: Self.t0)

        guard case .outstanding(let surfaced, _) = surface else {
            return XCTFail("expected .outstanding, got \(surface) — a fresh unclaimed record must gate, not read as pending")
        }
        XCTAssertEqual(surfaced.id, record.id)
    }

    // MARK: - Step 2: the real fix (GREEN)

    /// The same record, after `claimJustRecordedIfOwed()` runs — the
    /// function `dismissToTransferPending()` calls. This is what actually
    /// self-heals Home onto `.transferPending`.
    func testClaimJustRecordedIfOwedFlipsTheSameRecordToPending() async {
        let record = ConsequenceRecord(
            id: UUID(), triggeredAt: Self.t0, method: .future,
            amountOrGoal: 25, goalType: nil, outcome: .owed
        )
        store.append(record)
        let service = await makeService()

        await MainActor.run { service.claimJustRecordedIfOwed(now: Self.t0) }

        let surface = ObligationSurface.resolve(records: store.loadAll(), now: Self.t0)
        guard case .pending(let surfaced) = surface else {
            return XCTFail("expected .pending after claiming, got \(surface)")
        }
        XCTAssertEqual(surfaced.id, record.id)
        XCTAssertNotNil(surfaced.claimedAt)
    }

    /// MUTANT (plan Step 4): remove the `claimJustRecordedIfOwed()` call
    /// from `dismissToTransferPending()` → this exact assertion (an
    /// unclaimed `.owed` record staying `.outstanding` forever) is what
    /// `testAFreshUnclaimedOwedRecordResolvesOutstandingNotPending` above
    /// re-proves — the fix is load-bearing, not decorative: deleting the
    /// call reverts behavior to that RED test's own assertion.
    func testClaimJustRecordedIfOwedIsTheOnlyThingThatChangesTheOutcome() async {
        let record = ConsequenceRecord(
            id: UUID(), triggeredAt: Self.t0, method: .future,
            amountOrGoal: 25, goalType: nil, outcome: .owed
        )
        store.append(record)
        let service = await makeService()

        // Before the call: still outstanding (mirrors the RED test).
        XCTAssertEqual(
            ObligationSurface.resolve(records: store.loadAll(), now: Self.t0),
            .outstanding(record, othersCount: 0)
        )

        await MainActor.run { service.claimJustRecordedIfOwed(now: Self.t0) }

        // After: pending. The ONLY variable that changed is the claim call.
        if case .pending = ObligationSurface.resolve(records: store.loadAll(), now: Self.t0) {
            // pass
        } else {
            XCTFail("claim call did not change the resolved surface")
        }
    }

    // MARK: - Safety: a no-op for the outcome this task's screen actually renders

    /// `.completed` (the charity-success outcome the rebuilt photo
    /// statement renders) can never be `.owed` — `ObligationPolicy.state`
    /// classifies it `.notAnObligation` regardless of `claimedAt`. Calling
    /// the claim helper on a `.completed` record must change NOTHING —
    /// proving the helper cannot mislabel a genuinely-settled donation as
    /// still-pending money.
    func testClaimJustRecordedIfOwedIsANoOpForACompletedRecord() async {
        let record = ConsequenceRecord(
            id: UUID(), triggeredAt: Self.t0, method: .cause,
            amountOrGoal: 25, goalType: nil, outcome: .completed
        )
        store.append(record)
        let service = await makeService()

        await MainActor.run { service.claimJustRecordedIfOwed(now: Self.t0) }

        let reloaded = store.loadAll().first { $0.id == record.id }
        XCTAssertNil(reloaded?.claimedAt, "a .completed record must never be claimed — it is not an obligation")
        XCTAssertEqual(ObligationSurface.resolve(records: store.loadAll(), now: Self.t0), .none)
    }

    /// Idempotency: a second call must not re-stamp `claimedAt` (the
    /// auto-dismiss timer and a manual tap can race at the boundary, same
    /// guard `ConsequenceConfirmationView.dismissToTransferPending()`
    /// itself already carries at the phase level).
    func testClaimJustRecordedIfOwedDoesNotReclaimAnAlreadyClaimedRecord() async {
        let claimedAt = Self.t0.addingTimeInterval(3_600)
        let record = ConsequenceRecord(
            id: UUID(), triggeredAt: Self.t0, method: .future,
            amountOrGoal: 25, goalType: nil, outcome: .owed, claimedAt: claimedAt
        )
        store.append(record)
        let service = await makeService()

        await MainActor.run { service.claimJustRecordedIfOwed(now: Self.t0.addingTimeInterval(7_200)) }

        let reloaded = store.loadAll().first { $0.id == record.id }
        XCTAssertEqual(reloaded?.claimedAt, claimedAt, "an already-claimed record's claim moment must not move")
    }

    // MARK: - Headline template (house §8: never a fixed mock value)

    func testHeadlineTemplateRendersTheLiveAmountAndCause() {
        XCTAssertEqual(
            CopyBank.ConseqConfirm.headline(amount: 25, cause: "American Red Cross"),
            "$25 to American Red Cross."
        )
        XCTAssertEqual(
            CopyBank.ConseqConfirm.headline(amount: 40, cause: "savings"),
            "$40 to savings.",
            "the template must not hardcode a charity name — a savings destination renders identically"
        )
    }

    // MARK: - Headline tracking (fix round, review MEDIUM-1)

    /// `node-conseqConfirm.html` dc-tpl 77 AND `node-conseqCompleted.html`
    /// dc-tpl 77 both carry `letter-spacing:-0.038em` on their 38pt
    /// statement headline (byte-identical style strings) — this ONE token
    /// backs both screens' headline. Read per-node, not assumed equal to
    /// the pre-existing `sessionCompleteHeadline38` (-0.036em), which is a
    /// close but different value from a different node.
    func testConseqStatement38TrackingMatchesBothNodes() {
        XCTAssertEqual(TitheType.Tracking.conseqStatement38, -0.038 * 38, accuracy: 0.0001)
    }
}
