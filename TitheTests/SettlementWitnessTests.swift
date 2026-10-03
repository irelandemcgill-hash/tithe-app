import XCTest
@testable import Tithe

/// The witness is the savings rail (Slice 4, Task 8). Everything through
/// the closure-injected seam; no network, no Keychain.
@MainActor
final class SettlementWitnessTests: XCTestCase {

    private var store: ConsequenceStore!
    private let t0 = Date(timeIntervalSince1970: 1_800_000_000)

    override func setUp() {
        super.setUp()
        let suite = UserDefaults(suiteName: "SettlementWitnessTests-\(UUID().uuidString)")!
        store = ConsequenceStore(defaults: suite)   // the store's injectable defaults, as ConsequenceStoreTests uses
    }

    private func owed() -> ConsequenceRecord {
        let r = ConsequenceRecord(id: UUID(), triggeredAt: t0, method: .future,
                                  amountOrGoal: 25, goalType: nil, outcome: .owed)
        store.append(r)
        return r
    }

    private func service(now: Date? = nil,
                         witness: @escaping (ConsequenceRecord, Bool) async throws -> WitnessCheckResponse)
    -> SettlementService {
        SettlementService(consequenceStore: store, now: { now ?? self.t0.addingTimeInterval(3_600) },
                          hasLinkedAccount: { true }, onWitnessCheck: witness)
    }

    func testAMatchSettlesTheRecordAndRecordsTheWitness() async {
        let r = owed()
        let match = WitnessMatch(obligationID: r.id.uuidString, transactionID: "txn-1", amount: 25, wasPending: false)
        let s = service { _, refresh in
            XCTAssertTrue(refresh, "the manual check is the billed one")
            return WitnessCheckResponse(outcome: .match(match), refreshUnsupported: false, capability: .available)
        }
        let result = await s.settle(record: r, userId: "u1")
        guard case .settled(let settled) = result else { return XCTFail("\(result)") }
        XCTAssertEqual(settled.witnessedTransactionID, "txn-1")
        XCTAssertNotNil(store.loadAll()[0].settledAt)
    }

    func testNoMatchClaimsAndStaysPending_GateLifted() async {
        let r = owed()
        let s = service { _, _ in WitnessCheckResponse(outcome: .noMatch, refreshUnsupported: false, capability: .available) }
        let result = await s.settle(record: r, userId: "u1")
        XCTAssertEqual(result, .pendingWitness)
        let stored = store.loadAll()[0]
        XCTAssertNotNil(stored.claimedAt)
        XCTAssertNil(stored.settledAt, "never settled on a word alone")
        XCTAssertFalse(ObligationPolicy.gatesNextSession(records: [stored], now: t0.addingTimeInterval(3_600)))
    }

    /// FIX 1 — the durable no-re-bill guard. The member's tap is what spends
    /// the ONE billed check for the window. A second tap on a record that is
    /// already `.pendingWitness` must reach the witness FREE (refresh: false)
    /// and must not re-stamp the claim: the claim's moment is a fact of the
    /// window, not something a second tap rewrites. The UI's `awaitingWitness`
    /// latch dies with the sheet; this guard is what survives it.
    func testASecondSettleOnAPendingRecordDoesNotReBillAndKeepsTheFirstClaim() async {
        let r = owed()
        var clock = t0.addingTimeInterval(3_600)
        var refreshes: [Bool] = []
        let s = SettlementService(consequenceStore: store, now: { clock },
                                  hasLinkedAccount: { true },
                                  onWitnessCheck: { _, refresh in
            refreshes.append(refresh)
            return WitnessCheckResponse(outcome: .noMatch, refreshUnsupported: false, capability: .available)
        })

        let first = await s.settle(record: r, userId: "u1")
        XCTAssertEqual(first, .pendingWitness)
        let firstClaim = store.loadAll()[0].claimedAt
        XCTAssertEqual(firstClaim, t0.addingTimeInterval(3_600))

        // A later tap, still inside the open window — and deliberately handed
        // the ORIGINAL pre-claim snapshot. LedgerView's `records` @State
        // reloads only on onAppear/scenePhase, so a swipe-dismissed sheet
        // leaves the row holding exactly this stale record; the next tap hands
        // it straight back to settle. The guard must read the store, not the
        // argument, or the stale snapshot bills again.
        clock = t0.addingTimeInterval(7_200)
        let second = await s.settle(record: r, userId: "u1")
        XCTAssertEqual(second, .pendingWitness)

        // Mutant that must die: flip the guard (or drop it) and the second tap
        // bills again and re-stamps the claim.
        XCTAssertEqual(refreshes, [true, false], "only the first tap is billed")
        XCTAssertEqual(store.loadAll()[0].claimedAt, firstClaim, "the claim keeps its first moment")
    }

    func testNotConsentedWithAvailableCapabilityDoesNotSettleOrAttest() async {
        let r = owed()
        let s = service { _, _ in WitnessCheckResponse(outcome: .notConsented, refreshUnsupported: false, capability: .notConsented) }
        let result = await s.settle(record: r, userId: "u1")
        XCTAssertEqual(result, .needsRelink)   // the D1 prompt path
        XCTAssertNil(store.loadAll()[0].settledAt)
    }

    func testAttestIsRefusedWhereTheWitnessCanOperate() {
        let r = owed()
        let s = service { _, _ in fatalError("not called") }
        XCTAssertEqual(s.attest(record: r, capability: .available), .attestationRefused)
        XCTAssertNil(store.loadAll()[0].settledAt)
    }

    /// FD-123(b), PROPOSED 2026-09-19. The service asks the policy and treats a
    /// nil as THE refusal — so the window rule reaches the rail with no change
    /// to `SettlementService` at all. Pinned here because that is the claim.
    func testAttestIsAllowedOnceTheWindowHasPassedEvenWithAWorkingWitness() {
        let r = owed()
        let past = t0.addingTimeInterval(Double(WitnessRule.windowDays) * 86_400 + 1)
        let s = service(now: past) { _, _ in fatalError("not called") }
        guard case .attested(let a) = s.attest(record: r, capability: .available) else {
            return XCTFail("the member with a working bank is still locked out past the window")
        }
        XCTAssertEqual(a.attestedAt, past)
        XCTAssertNotNil(store.loadAll()[0].settledAt, "the store carries it, not just the return value")
        XCTAssertFalse(ObligationPolicy.gatesNextSession(records: store.loadAll(), now: past))
    }

    func testAttestSettlesUnverifiedWhereItCannot() {
        let r = owed()
        let s = service { _, _ in fatalError("not called") }
        guard case .attested(let a) = s.attest(record: r, capability: .refreshUnsupported) else { return XCTFail() }
        XCTAssertNotNil(a.attestedAt)
        XCTAssertFalse(ObligationPolicy.countsTowardPublicTotal(a, now: t0.addingTimeInterval(3_600)))
    }

    func testMaintenanceLapsesAnExpiredClaimAndAutoChecksALiveOne() async {
        let expired = owed()
        store.update(id: expired.id) { ObligationPolicy.claim($0, now: self.t0) }
        let live = ConsequenceRecord(id: UUID(), triggeredAt: t0.addingTimeInterval(6 * 86_400), method: .future,
                                     amountOrGoal: 25, goalType: nil, outcome: .owed)
        store.append(live)
        store.update(id: live.id) { ObligationPolicy.claim($0, now: self.t0.addingTimeInterval(6 * 86_400)) }

        var checked: [(UUID, Bool)] = []
        let now = t0.addingTimeInterval(Double(WitnessRule.windowDays) * 86_400 + 60)
        let s = service(now: now) { record, refresh in
            checked.append((record.id, refresh))
            return WitnessCheckResponse(outcome: .noMatch, refreshUnsupported: false, capability: .available)
        }
        await s.runWitnessMaintenance()

        let records = Dictionary(uniqueKeysWithValues: store.loadAll().map { ($0.id, $0) })
        XCTAssertNotNil(records[expired.id]?.lapsedAt, "the closed window lapsed")
        XCTAssertNil(records[expired.id]?.claimedAt)
        // Mutant that must die: auto-check with refresh:true — every foreground bills.
        XCTAssertEqual(checked.map { $0.0 }, [live.id])
        XCTAssertEqual(checked.map { $0.1 }, [false])
    }

    func testWithdrawnRevertsASettledRecord() async {
        let r = owed()
        store.update(id: r.id) { ObligationPolicy.apply(WitnessMatch(obligationID: r.id.uuidString, transactionID: "pend-1", amount: 25, wasPending: true), to: $0, now: self.t0) }
        let s = service { _, _ in WitnessCheckResponse(outcome: .withdrawn, refreshUnsupported: false, capability: .available) }
        await s.runWitnessMaintenance()
        // Maintenance re-checks verified-while-pending records too; withdrawn reverts.
        let stored = store.loadAll()[0]
        XCTAssertNil(stored.settledAt)
        XCTAssertEqual(ObligationPolicy.state(of: stored, now: t0), .outstanding)

        // FIX 3: and when the member's own tap surfaces the withdrawal, the
        // result NAMES it. `.pendingWitness` would be a lie — nothing is
        // pending; the obligation is owed and unclaimed again.
        let direct = await s.settle(record: stored, userId: "u1")
        XCTAssertEqual(direct, .withdrawn)
    }

    // MARK: - Fresh-transform (fix round 1, finding 1)
    //
    // Every store write must transform the record as it exists NOW, never
    // replace it with a snapshot the service captured earlier. `transferStatus`
    // is the canary: no ObligationPolicy transition touches it, so if it
    // survives, the write was a mutation and not a wholesale replacement.

    /// A concurrent writer landing DURING the awaited witness call — e.g.
    /// `ConsequenceService.checkPendingTransfers()` on the same foreground —
    /// must not be clobbered by the settlement that follows.
    func testAConcurrentWriteDuringTheBilledCheckSurvivesTheSettlement() async {
        let r = owed()
        let match = WitnessMatch(obligationID: r.id.uuidString, transactionID: "txn-1", amount: 25, wasPending: false)
        let s = service { record, _ in
            self.store.update(id: record.id) { $0.updatingTransferStatus("reconciled", outcome: $0.outcome) }
            return WitnessCheckResponse(outcome: .match(match), refreshUnsupported: false, capability: .available)
        }
        let result = await s.settle(record: r, userId: "u1")
        guard case .settled = result else { return XCTFail("\(result)") }
        let stored = store.loadAll()[0]
        XCTAssertEqual(stored.transferStatus, "reconciled", "a write landing during the check is not clobbered")
        XCTAssertEqual(stored.witnessedTransactionID, "txn-1")
        XCTAssertNotNil(stored.settledAt)
    }

    /// The caller's `record` is a snapshot that may already be stale by the
    /// time they tap. The claim must transform the stored record, not replace it.
    func testTheClaimDoesNotClobberAWriteSinceTheCallersSnapshot() async {
        let r = owed()
        store.update(id: r.id) { $0.updatingTransferStatus("reconciled", outcome: $0.outcome) }
        let s = service { _, _ in
            WitnessCheckResponse(outcome: .noMatch, refreshUnsupported: false, capability: .available)
        }
        let result = await s.settle(record: r, userId: "u1")
        XCTAssertEqual(result, .pendingWitness)
        let stored = store.loadAll()[0]
        XCTAssertEqual(stored.transferStatus, "reconciled", "the claim is a mutation, not a replacement")
        XCTAssertNotNil(stored.claimedAt)
    }

    /// Same discipline on the Ruling C path.
    func testAttestDoesNotClobberAWriteSinceTheCallersSnapshot() {
        let r = owed()
        store.update(id: r.id) { $0.updatingTransferStatus("reconciled", outcome: $0.outcome) }
        let s = service { _, _ in fatalError("not called") }
        guard case .attested = s.attest(record: r, capability: .refreshUnsupported) else { return XCTFail() }
        let stored = store.loadAll()[0]
        XCTAssertEqual(stored.transferStatus, "reconciled", "the attestation is a mutation, not a replacement")
        XCTAssertNotNil(stored.attestedAt)
    }

    /// And on the integrity-bound revert, whose write also follows an await.
    func testWithdrawDoesNotClobberAConcurrentWrite() async {
        let r = owed()
        store.update(id: r.id) { ObligationPolicy.apply(WitnessMatch(obligationID: r.id.uuidString, transactionID: "pend-1", amount: 25, wasPending: true), to: $0, now: self.t0) }
        let s = service { record, _ in
            self.store.update(id: record.id) { $0.updatingTransferStatus("reconciled", outcome: $0.outcome) }
            return WitnessCheckResponse(outcome: .withdrawn, refreshUnsupported: false, capability: .available)
        }
        await s.runWitnessMaintenance()
        let stored = store.loadAll()[0]
        XCTAssertEqual(stored.transferStatus, "reconciled", "the revert is a mutation, not a replacement")
        XCTAssertNil(stored.settledAt)
        XCTAssertEqual(ObligationPolicy.state(of: stored, now: t0), .outstanding)
    }

    // MARK: - F3 (whole-plan review W-1, 2026-09-19) — the PRODUCTION closure
    //
    // Every test above injects `onWitnessCheck`, so all of them pass with the DEFAULT closure
    // deleted outright. That default (`SettlementService.swift:119-126`) is the only place the
    // shipping app builds `others:` from the store, and it is what makes FD-123(c) true in
    // production: without it every call carries one obligation and the sync cursor discards the
    // credit that settles the rest. Nothing pinned it. This does.
    //
    // A source pin rather than a behavioural one because the default closure calls
    // `WitnessCheckService().check(...)`, which calls a Firebase callable — the whole reason the
    // seam is injectable. The body is sliced by BRACE MATCHING, not a fixed-length prefix, so it
    // cannot pass vacuously on an empty closure or stop reading before the argument it is about.

    func testTheDefaultWitnessClosureCarriesTheOtherObligationsFromTheStore() throws {
        let source = RedesignSourceScan.codeOnly(
            try RedesignSourceScan.sourceFile("Tithe/Services/SettlementService.swift"))
        let body = try Self.braceBody(after: "self.onWitnessCheck = onWitnessCheck ?? { record, refresh in",
                                      in: source)

        XCTAssertFalse(body.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                       "the default witness closure has no body — the shipping app would send no check at all")
        XCTAssertTrue(body.contains("WitnessCheckService().check("),
                      "the default closure must reach the witness callable; anything else is a different rail")
        XCTAssertTrue(body.contains("others:"),
                      "the default closure must pass `others:` — without it production sends ONE obligation per call and the sync cursor drains the credit that settles the others (FD-123(c))")
        XCTAssertTrue(body.contains("consequenceStore.loadAll()"),
                      "`others:` must be built from the STORE: obligations live only on the device, so a list built from anything else is empty in production")
        XCTAssertTrue(body.contains("WitnessCheckService.others(besides: record"),
                      "the list must come from the pure filter that excludes the primary obligation, not a hand-rolled one at the call site")
    }

    /// The body of a brace block, from just after `needle`'s own opening `{` to its MATCHING
    /// closing `}`. A fixed-length prefix would either run past the block into unrelated code or
    /// go vacuous the moment the body outgrows it; `needle` must itself end inside the opening
    /// brace whose body is wanted. Deliberately a local copy of the same helper
    /// `ScheduleAdoptionTests` carries (no test-utilities target in this project).
    private static func braceBody(after needle: String, in source: String) throws -> String {
        guard let found = source.range(of: needle) else {
            throw NSError(domain: "SettlementWitnessTests", code: 1,
                          userInfo: [NSLocalizedDescriptionKey: "not in source: \(needle)"])
        }
        var depth = 1
        var index = found.upperBound
        while index < source.endIndex, depth > 0 {
            if source[index] == "{" { depth += 1 }
            if source[index] == "}" { depth -= 1 }
            if depth > 0 { index = source.index(after: index) }
        }
        return String(source[found.upperBound..<index])
    }
}

/// Slice 5, Task 3: attest only off a live capability; billed checks stamped.
@MainActor
final class SettlementLiveAttestTests: XCTestCase {

    private var store: ConsequenceStore!
    private var suite: UserDefaults!
    private let t0 = Date(timeIntervalSince1970: 1_800_000_000)

    override func setUp() {
        super.setUp()
        let name = "SettlementLiveAttestTests-\(UUID().uuidString)"
        suite = UserDefaults(suiteName: name)!
        store = ConsequenceStore(defaults: suite)
    }

    private func owed() -> ConsequenceRecord {
        let r = ConsequenceRecord(id: UUID(), triggeredAt: t0, method: .future,
                                  amountOrGoal: 25, goalType: nil, outcome: .owed)
        store.append(r)
        return r
    }

    private func service(witness: @escaping (ConsequenceRecord, Bool) async throws -> WitnessCheckResponse)
    -> SettlementService {
        SettlementService(consequenceStore: store, appGroupDefaults: suite,
                          now: { self.t0.addingTimeInterval(3_600) },
                          hasLinkedAccount: { true }, onWitnessCheck: witness)
    }

    func testAttestWithLiveCapabilityRunsAFreeCheckFirst() async {
        let r = owed()
        var sawRefresh: Bool?
        let s = service { _, refresh in
            sawRefresh = refresh
            return WitnessCheckResponse(outcome: .noMatch, refreshUnsupported: false, capability: .noDestination)
        }
        let result = await s.attestWithLiveCapability(record: r, userId: "u1")
        XCTAssertEqual(sawRefresh, false, "the attest pre-check is never billed")
        guard case .attested = result else { return XCTFail("\(result)") }
        XCTAssertNotNil(store.loadAll()[0].attestedAt)
    }

    func testAttestRefusedWhenLiveCapabilityIsAvailable() async {
        // Ruling C: a cached capability must be impossible by construction —
        // only the response of the check just run decides.
        let r = owed()
        let s = service { _, _ in
            WitnessCheckResponse(outcome: .noMatch, refreshUnsupported: false, capability: .available)
        }
        let result = await s.attestWithLiveCapability(record: r, userId: "u1")
        XCTAssertEqual(result, .attestationRefused)
        XCTAssertNil(store.loadAll()[0].attestedAt)
    }

    func testAttestFailsClosedWhenTheCheckThrows() async {
        struct Boom: Error {}
        let r = owed()
        let s = service { _, _ in throw Boom() }
        let result = await s.attestWithLiveCapability(record: r, userId: "u1")
        guard case .failed = result else { return XCTFail("\(result)") }
        XCTAssertNil(store.loadAll()[0].attestedAt)
    }

    func testAttestPreCheckThatFindsTheMatchSettlesInstead() async {
        // The witness wins over the word whenever it can.
        let r = owed()
        let match = WitnessMatch(obligationID: r.id.uuidString, transactionID: "txn-9", amount: 25, wasPending: false)
        let s = service { _, _ in
            WitnessCheckResponse(outcome: .match(match), refreshUnsupported: false, capability: .notConsented)
        }
        let result = await s.attestWithLiveCapability(record: r, userId: "u1")
        guard case .settled(let settled) = result else { return XCTFail("\(result)") }
        XCTAssertEqual(settled.witnessedTransactionID, "txn-9")
        XCTAssertNil(store.loadAll()[0].attestedAt)
    }

    func testBilledCheckStampsAndMaintenanceClears() async {
        let r = owed()
        let s = service { _, _ in
            WitnessCheckResponse(outcome: .noMatch, refreshUnsupported: false, capability: .available)
        }
        XCTAssertFalse(s.hasRecentBilledCheck(r))
        _ = await s.settle(record: r, userId: "u1")          // billed claim
        XCTAssertTrue(s.hasRecentBilledCheck(r), "the billed check stamps the record")
        let pending = store.loadAll()[0]
        _ = await s.settle(record: pending, userId: "u1")    // free re-check
        XCTAssertTrue(s.hasRecentBilledCheck(r), "a free re-check neither stamps nor clears")
        await s.runWitnessMaintenance()                      // the foreground boundary
        XCTAssertFalse(s.hasRecentBilledCheck(r), "maintenance clears the stamps")
    }

    // MARK: - C-5: the answers for the obligations a check was not about (register §T addendum 60)

    private func stored(_ id: UUID) -> ConsequenceRecord { store.loadAll().first { $0.id == id }! }

    private func heldOnPending(at offset: TimeInterval = 0) -> ConsequenceRecord {
        let r = ConsequenceRecord(id: UUID(), triggeredAt: t0.addingTimeInterval(offset), method: .future,
                                  amountOrGoal: 20, goalType: nil, outcome: .completed,
                                  settledAt: t0.addingTimeInterval(offset + 600),
                                  claimedAt: t0.addingTimeInterval(offset + 300),
                                  witnessedTransactionID: "pend-A", witnessWasPending: true)
        store.append(r)
        return r
    }

    /// The C-5 case itself: B's check drained the removal of A's pending transfer.
    /// *** NAMED MUTANT (c5-seam-skips-others) — `checkWitness` returns without
    ///     `applyOtherResults`: A stays settled. Dies here. ***
    func testC5_aWithdrawalReportedForAnotherObligationRevertsIt() async {
        let a = heldOnPending()
        let b = owed()
        let s = service { record, _ in
            XCTAssertEqual(record.id, b.id)
            return WitnessCheckResponse(outcome: .noMatch, refreshUnsupported: false, capability: .available,
                                        results: [b.id.uuidString: .noMatch, a.id.uuidString: .withdrawn])
        }
        let result = await s.settle(record: b, userId: "u1")
        XCTAssertEqual(result, .pendingWitness, "the primary's own answer is unchanged")
        let at = t0.addingTimeInterval(3_600)
        XCTAssertEqual(ObligationPolicy.state(of: stored(a.id), now: at), .outstanding)
        XCTAssertNil(stored(a.id).witnessedTransactionID)
        XCTAssertTrue(ObligationPolicy.gatesNextSession(records: store.loadAll(), now: at),
                      "the re-surfaced obligation gates the next session, as a maintenance withdrawal does")
    }

    func testC5_aMatchReportedForAnotherObligationSettlesIt() async {
        let b = owed()
        let c = owed()
        let m = WitnessMatch(obligationID: c.id.uuidString, transactionID: "txn-C", amount: 25, wasPending: false)
        let s = service { _, _ in
            WitnessCheckResponse(outcome: .noMatch, refreshUnsupported: false, capability: .available,
                                 results: [c.id.uuidString: .match(m)])
        }
        _ = await s.settle(record: b, userId: "u1")
        XCTAssertEqual(stored(c.id).witnessedTransactionID, "txn-C")
        XCTAssertEqual(ObligationPolicy.state(of: stored(c.id), now: t0.addingTimeInterval(3_600)), .verified)
    }

    /// *** NAMED MUTANT (c5-primary-twice) — drop `id != primaryID`: the primary's `results`
    ///     entry overrides its own head answer. Dies here. ***
    func testC5_thePrimarysOwnEntryInResultsIsNeverApplied() async {
        let b = owed()
        let m = WitnessMatch(obligationID: b.id.uuidString, transactionID: "txn-X", amount: 25, wasPending: false)
        let s = service { _, _ in
            WitnessCheckResponse(outcome: .noMatch, refreshUnsupported: false, capability: .available,
                                 results: [b.id.uuidString: .match(m)])
        }
        let result = await s.settle(record: b, userId: "u1")
        XCTAssertEqual(result, .pendingWitness)
        XCTAssertNil(stored(b.id).settledAt, "the head is the primary's answer; results never overrides it")
    }

    func testC5_theAttestPreCheckAppliesTheOthersToo() async {
        let a = heldOnPending()
        let b = owed()
        let s = service { _, _ in
            WitnessCheckResponse(outcome: .noMatch, refreshUnsupported: false, capability: .notConsented,
                                 results: [a.id.uuidString: .withdrawn])
        }
        _ = await s.attestWithLiveCapability(record: b, userId: "u1")
        XCTAssertNil(stored(a.id).settledAt)
    }

    /// *** NAMED MUTANT (c5-maintenance-snapshot) — iterate the snapshot without the fresh read:
    ///     A, already reverted by B's check, is checked again. Dies on the call list. ***
    func testC5_maintenanceDecidesEachRecordFromTheStoreAsItIsNow() async {
        let b = ConsequenceRecord(id: UUID(), triggeredAt: t0, method: .future, amountOrGoal: 25,
                                  goalType: nil, outcome: .owed, claimedAt: t0.addingTimeInterval(60))
        store.append(b)                                   // pending witness, first in the store
        let a = heldOnPending(at: 120)                    // held on pending, second
        var calls: [UUID] = []
        let s = service { record, _ in
            calls.append(record.id)
            return WitnessCheckResponse(outcome: .noMatch, refreshUnsupported: false, capability: .available,
                                        results: record.id == b.id ? [a.id.uuidString: .withdrawn] : [:])
        }
        await s.runWitnessMaintenance()
        XCTAssertEqual(calls, [b.id], "A was reverted by B's check; it is not re-checked as held on pending")
        XCTAssertNil(stored(a.id).settledAt)
    }

    /// The second stale-snapshot hazard (Swift review, C-5 fix round): B's check settles A, which
    /// the loop's snapshot still holds as lapsed. Lapsing it would write `claimedAt: nil` and
    /// `lapsedAt` onto a settled record.
    /// *** NAMED MUTANT (c5-maintenance-snapshot) dies here too: A is lapsed after settling. ***
    func testC5_maintenanceNeverLapsesARecordASiblingsAnswerJustSettled() async {
        let b = ConsequenceRecord(id: UUID(), triggeredAt: t0, method: .future, amountOrGoal: 25,
                                  goalType: nil, outcome: .owed, claimedAt: t0.addingTimeInterval(60))
        store.append(b)                                   // pending witness, first in the store
        let pastWindow = Double(WitnessRule.windowDays + 1) * 86_400
        let a = ConsequenceRecord(id: UUID(), triggeredAt: t0.addingTimeInterval(-pastWindow), method: .future,
                                  amountOrGoal: 25, goalType: nil, outcome: .owed,
                                  claimedAt: t0.addingTimeInterval(-pastWindow + 60))
        store.append(a)                                   // lapsed, second
        let m = WitnessMatch(obligationID: a.id.uuidString, transactionID: "txn-A", amount: 25, wasPending: false)
        let s = service { record, _ in
            WitnessCheckResponse(outcome: .noMatch, refreshUnsupported: false, capability: .available,
                                 results: record.id == b.id ? [a.id.uuidString: .match(m)] : [:])
        }
        await s.runWitnessMaintenance()
        XCTAssertEqual(stored(a.id).witnessedTransactionID, "txn-A")
        XCTAssertNil(stored(a.id).lapsedAt, "a record a sibling's answer settled is never lapsed")
        XCTAssertNotNil(stored(a.id).claimedAt)
    }

    /// *** NAMED MUTANT (c5-bypass) — call `onWitnessCheck(` directly at any site: count 2. ***
    func testC5_everyWitnessCallGoesThroughTheOneSeam() throws {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Services/SettlementService.swift"))
        XCTAssertEqual(code.components(separatedBy: "await onWitnessCheck(").count - 1, 1,
                       "one call to the witness, inside checkWitness, so no check can skip the others' answers")
    }
}
