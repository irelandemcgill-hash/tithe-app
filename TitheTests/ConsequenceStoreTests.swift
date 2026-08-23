import XCTest
@testable import Tithe

// MARK: - ConsequenceStoreTests
//
// Tests ConsequenceStore persistence using an isolated test UserDefaults suite.
// The real App Group is never touched during unit tests.

final class ConsequenceStoreTests: XCTestCase {

    var testDefaults: UserDefaults!
    var store: ConsequenceStore!

    override func setUp() {
        super.setUp()
        testDefaults = UserDefaults(suiteName: "test.consequence.store")
        testDefaults.removePersistentDomain(forName: "test.consequence.store")
        store = ConsequenceStore(defaults: testDefaults)
    }

    override func tearDown() {
        testDefaults.removePersistentDomain(forName: "test.consequence.store")
        testDefaults = nil
        store = nil
        super.tearDown()
    }

    // MARK: - Helpers

    private func makeRecord(
        method: TitheMethod = .future,
        amountOrGoal: Double = 5.0,
        outcome: ConsequenceOutcome = .pending
    ) -> ConsequenceRecord {
        ConsequenceRecord(
            id: UUID(),
            triggeredAt: Date(),
            method: method,
            amountOrGoal: amountOrGoal,
            goalType: nil,
            outcome: outcome
        )
    }

    // MARK: - Empty Store

    func testLoadAllReturnsEmptyArrayOnFreshStore() {
        let records = store.loadAll()
        XCTAssertTrue(records.isEmpty, "Fresh store should return empty array")
    }

    // MARK: - Append and Load

    func testAppendAndLoadSingleRecord() {
        let record = makeRecord()
        store.append(record)

        let loaded = store.loadAll()
        XCTAssertEqual(loaded.count, 1)
        XCTAssertEqual(loaded[0].id, record.id)
    }

    func testMultipleAppendsAccumulate() {
        let r1 = makeRecord(method: .future, amountOrGoal: 5.0)
        let r2 = makeRecord(method: .cause, amountOrGoal: 10.0)
        let r3 = makeRecord(method: .wellbeing, amountOrGoal: 8000)

        store.append(r1)
        store.append(r2)
        store.append(r3)

        let loaded = store.loadAll()
        XCTAssertEqual(loaded.count, 3, "Three appends should produce 3 records")
    }

    func testAppendPreservesFieldValues() {
        let record = ConsequenceRecord(
            id: UUID(),
            triggeredAt: Date(timeIntervalSince1970: 1_700_000_000),
            method: .cause,
            amountOrGoal: 25.0,
            goalType: .steps,
            outcome: .completed
        )
        store.append(record)

        let loaded = store.loadAll()
        XCTAssertEqual(loaded.count, 1)
        let r = loaded[0]
        XCTAssertEqual(r.id, record.id)
        XCTAssertEqual(r.method, .cause)
        XCTAssertEqual(r.amountOrGoal, 25.0, accuracy: 0.001)
        XCTAssertEqual(r.goalType, .steps)
        XCTAssertEqual(r.outcome, .completed)
    }

    // MARK: - Persistence (reload from same defaults)

    func testRecordsReloadFromSameDefaults() {
        let record = makeRecord()
        store.append(record)

        // Create a fresh ConsequenceStore pointing at the same test defaults
        let freshStore = ConsequenceStore(defaults: testDefaults)
        let loaded = freshStore.loadAll()
        XCTAssertEqual(loaded.count, 1)
        XCTAssertEqual(loaded[0].id, record.id)
    }

    // MARK: - Clear

    func testClearRemovesAllRecords() {
        store.append(makeRecord())
        store.append(makeRecord())
        store.clear()

        let loaded = store.loadAll()
        XCTAssertTrue(loaded.isEmpty, "clear() should remove all records")
    }

    func testClearThenAppendWorks() {
        store.append(makeRecord())
        store.clear()

        let newRecord = makeRecord(outcome: .owed)
        store.append(newRecord)

        let loaded = store.loadAll()
        XCTAssertEqual(loaded.count, 1)
        XCTAssertEqual(loaded[0].outcome, .owed)
    }

    // MARK: - Settlement Queries (Layer 1)

    func testOutstandingOwedReturnsOnlyOwedUnsettled() {
        store.append(makeRecord(outcome: .completed))
        store.append(makeRecord(outcome: .pending))
        store.append(makeRecord(outcome: .owed))
        store.append(makeRecord(method: .cause, outcome: .owed))

        let outstanding = store.outstandingOwed()
        XCTAssertEqual(outstanding.count, 2, "Only the two owed records are outstanding")
        XCTAssertTrue(outstanding.allSatisfy { $0.outcome == .owed && $0.settledAt == nil })
    }

    func testOutstandingExcludesSettledRecords() {
        let owed = makeRecord(amountOrGoal: 10, outcome: .owed)
        store.append(owed)
        // Settle it: outcome flips to .completed and settledAt is stamped.
        store.update(id: owed.id) { $0.markingSettled(at: Date()) }

        XCTAssertTrue(store.outstandingOwed().isEmpty, "A settled record is no longer outstanding")
        XCTAssertEqual(store.outstandingTotal(), 0, accuracy: 0.001)
    }

    func testOutstandingTotalSumsOwedAmounts() {
        store.append(makeRecord(amountOrGoal: 10, outcome: .owed))
        store.append(makeRecord(method: .cause, amountOrGoal: 5, outcome: .owed))
        store.append(makeRecord(amountOrGoal: 99, outcome: .completed)) // excluded

        XCTAssertEqual(store.outstandingTotal(), 15, accuracy: 0.001)
    }

    func testOutstandingOwedSortedOldestFirst() {
        let now = Date()
        let newer = ConsequenceRecord(id: UUID(), triggeredAt: now, method: .future,
                                      amountOrGoal: 5, goalType: nil, outcome: .owed)
        let older = ConsequenceRecord(id: UUID(), triggeredAt: now.addingTimeInterval(-3600), method: .future,
                                      amountOrGoal: 5, goalType: nil, outcome: .owed)
        store.append(newer)
        store.append(older)

        let outstanding = store.outstandingOwed()
        XCTAssertEqual(outstanding.first?.id, older.id, "Longest-standing obligation surfaces first")
    }

    // MARK: - Un-settlement (rail failure of a settled record)

    func testUpdatingTransferStatusPreservesSettledAtByDefault() {
        // Default behavior for fresh-tithe reconcile path must not touch settledAt.
        let original = ConsequenceRecord(
            id: UUID(),
            triggeredAt: Date(),
            method: .future,
            amountOrGoal: 10,
            goalType: nil,
            outcome: .pending,
            transferId: "txn-1",
            transferStatus: "pending",
            settledAt: nil
        )
        let updated = original.updatingTransferStatus("processed", outcome: .completed)
        XCTAssertNil(updated.settledAt, "Default reconcile path does not invent a settledAt")
        XCTAssertEqual(updated.transferStatus, "processed")
        XCTAssertEqual(updated.outcome, .completed)
    }

    func testUpdatingTransferStatusClearsSettledAtWhenRequested() {
        // Settlement-revert path: a previously settled record whose underlying
        // transfer later failed on the rail must revert to outstanding.
        let settled = ConsequenceRecord(
            id: UUID(),
            triggeredAt: Date(),
            method: .future,
            amountOrGoal: 10,
            goalType: nil,
            outcome: .completed,
            transferId: "txn-1",
            transferStatus: "pending",
            settledAt: Date()
        )
        let reverted = settled.updatingTransferStatus("failed", outcome: .owed, clearSettled: true)
        XCTAssertNil(reverted.settledAt, "Failed-on-rail settlement must clear settledAt")
        XCTAssertEqual(reverted.outcome, .owed)
        XCTAssertTrue(reverted.isOutstanding, "Reverted record is once again outstanding")
    }

    func testMarkingSettledIsBackwardCompatibleDecodable() {
        // A pre-Settlement record (no settledAt key) must decode with settledAt == nil.
        // method uses TitheMethod's rawValue ("Your Future"), not the case name.
        let legacyJSON = """
        {"id":"\(UUID().uuidString)","triggeredAt":0,"method":"Your Future","amountOrGoal":10,"outcome":"owed"}
        """.data(using: .utf8)!
        let decoded = try? JSONDecoder().decode(ConsequenceRecord.self, from: legacyJSON)
        XCTAssertNotNil(decoded, "Legacy record without settledAt should still decode")
        XCTAssertNil(decoded?.settledAt)
        XCTAssertTrue(decoded?.isOutstanding ?? false, "Legacy owed record is outstanding")
    }

    // MARK: - Settled Total (build 26 — build-25 walk, finding 4)

    /// The dashboard's "given"/"redirected" context values read this. They
    /// previously read outstandingTotal(), which INVERTS on settlement — a real
    /// $10 donation settled, outstanding dropped to zero, and the card said
    /// "$0 given".
    func testSettledTotalSumsOnlyCompletedRecordsOfTheMethod() {
        store.append(makeRecord(method: .cause, amountOrGoal: 10, outcome: .completed))
        store.append(makeRecord(method: .cause, amountOrGoal: 15, outcome: .completed))
        store.append(makeRecord(method: .cause, amountOrGoal: 20, outcome: .owed))       // still outstanding
        store.append(makeRecord(method: .future, amountOrGoal: 25, outcome: .completed)) // other method
        store.append(makeRecord(method: .wellbeing, amountOrGoal: 8000, outcome: .completed)) // step goal, not dollars

        XCTAssertEqual(store.settledTotal(for: .cause), 25,
                       "given total = fulfilled cause records only — not owed, not other methods")
        XCTAssertEqual(store.settledTotal(for: .future), 25,
                       "redirected total = fulfilled future records only")
        XCTAssertEqual(store.settledTotal(for: .cause) + store.settledTotal(for: .future), 50,
                       "wellbeing step goals must never be summed as dollars")
    }

    func testSettledTotalIsZeroWhenNothingHasSettled() {
        store.append(makeRecord(method: .cause, amountOrGoal: 10, outcome: .owed))
        XCTAssertEqual(store.settledTotal(for: .cause), 0)
    }

    // MARK: - P1: the ledger must not lie by omission (audit 2026-08-06)

    /// `loadAll()` returns [] on a decode failure, so every money surface rendered an
    /// empty ledger and "$0 unsettled" while real obligations sat on disk — a member
    /// shown a clean slate they do not have. `isUnreadable` lets callers tell
    /// "you owe nothing" apart from "we can't read it".
    func testIsUnreadable_distinguishesCorruptLedgerFromEmptyOne() {
        XCTAssertFalse(store.isUnreadable, "a fresh store is empty, not corrupt")

        testDefaults.set(Data("not json".utf8), forKey: "tithe.consequence.records")

        XCTAssertTrue(store.isUnreadable, "an undecodable blob must be reported, not silently read as empty")
        XCTAssertEqual(store.loadAll().count, 0, "precondition: it still reads as empty")
        XCTAssertEqual(store.outstandingTotal(), 0, "which is exactly why the flag is needed")
    }

    /// `.wellbeing` records store STEP GOALS in `amountOrGoal`. Summing them into the
    /// unsettled dollar line would render "8,000" as money — the guard `settledTotal`
    /// already had, now on its sibling.
    func testOutstandingTotal_excludesWellbeingStepGoals() {
        store.append(makeRecord(method: .cause, amountOrGoal: 10, outcome: .owed))
        store.append(makeRecord(method: .wellbeing, amountOrGoal: 8000, outcome: .owed))

        XCTAssertEqual(store.outstandingTotal(), 10,
                       "step goals must never be summed as dollars")
    }

    /// The unsettled line renders total and count in one sentence — "$10 unsettled
    /// across N sessions" — so the count must describe the population the total
    /// sums. An owed `.wellbeing` record contributes no dollars, so it must not
    /// inflate N and imply a second money obligation that does not exist.
    func testOutstandingDollarCount_countsOnlyTheRecordsTheTotalSums() {
        store.append(makeRecord(method: .cause, amountOrGoal: 10, outcome: .owed))
        store.append(makeRecord(method: .wellbeing, amountOrGoal: 8000, outcome: .owed))
        store.append(makeRecord(method: .future, amountOrGoal: 20, outcome: .pending))

        XCTAssertEqual(store.outstandingOwed().count, 2,
                       "precondition: both owed records are outstanding")
        XCTAssertEqual(store.outstandingDollarCount(), 1,
                       "only the cause record owes dollars")
        XCTAssertEqual(store.outstandingTotal(), 10, accuracy: 0.001,
                       "and it is the one the total sums")
    }

    // MARK: - Shared Predicate (task #36a)
    //
    // The wellbeing exclusion is now a pure static over records the caller
    // already holds, so LedgerView can apply the SAME guard without re-decoding
    // the blob to reach it. One decode AND one guard: the alternative is either
    // a reimplemented filter that drifts, or three decodes per reload.

    /// The M1-class mutant: delete the `.method != .wellbeing` filter from
    /// `outstandingDollarOwed(in:)`. It must fail here AND on the instance
    /// tests above, because both now run through this one implementation.
    func testStaticPredicateExcludesWellbeingGoalsFromTheDollarPopulation() {
        let records = [
            makeRecord(method: .cause, amountOrGoal: 10, outcome: .owed),
            makeRecord(method: .wellbeing, amountOrGoal: 8000, outcome: .owed),
            makeRecord(method: .future, amountOrGoal: 20, outcome: .pending),
        ]

        XCTAssertEqual(ConsequenceStore.outstandingDollarOwed(in: records).count, 1)
        XCTAssertEqual(ConsequenceStore.outstandingDollarCount(in: records), 1)
        XCTAssertEqual(ConsequenceStore.outstandingTotal(in: records), 10, accuracy: 0.001,
                       "a step goal is not a dollar obligation, whichever caller asks")
    }

    /// The statics and the instance accessors are the same answer by
    /// construction; this pins that so a future edit to one cannot silently
    /// diverge the ledger from the dashboard (spec §7).
    func testStaticAndInstanceAccessorsAgree() {
        store.append(makeRecord(method: .cause, amountOrGoal: 10, outcome: .owed))
        store.append(makeRecord(method: .wellbeing, amountOrGoal: 8000, outcome: .owed))
        store.append(makeRecord(method: .future, amountOrGoal: 30, outcome: .owed))

        let records = store.loadAll()

        XCTAssertEqual(ConsequenceStore.outstandingTotal(in: records), store.outstandingTotal())
        XCTAssertEqual(ConsequenceStore.outstandingDollarCount(in: records), store.outstandingDollarCount())
    }

    /// Oldest-first ordering is part of the predicate's contract — the ledger
    /// and settle flow surface the longest-standing obligation first.
    func testStaticPredicateSortsOldestFirst() {
        let older = ConsequenceRecord(
            id: UUID(), triggeredAt: Date(timeIntervalSince1970: 1_000),
            method: .future, amountOrGoal: 10, goalType: nil, outcome: .owed
        )
        let newer = ConsequenceRecord(
            id: UUID(), triggeredAt: Date(timeIntervalSince1970: 2_000),
            method: .future, amountOrGoal: 20, goalType: nil, outcome: .owed
        )

        let sorted = ConsequenceStore.outstandingDollarOwed(in: [newer, older])

        XCTAssertEqual(sorted.map(\.id), [older.id, newer.id])
    }

    // MARK: - Single-Decode Read (task #36a)

    func testLoadAllWithStatusReportsRecordsAndReadabilityFromOneRead() {
        store.append(makeRecord(method: .future, amountOrGoal: 12, outcome: .owed))

        let result = store.loadAllWithStatus()

        XCTAssertEqual(result.records.count, 1)
        XCTAssertFalse(result.isUnreadable)
    }

    /// The pair a corrupt store produces: zero records AND the unreadable flag.
    /// A caller that only read the records would render an empty ledger.
    func testLoadAllWithStatusFlagsACorruptBlobWhileStillReadingEmpty() {
        testDefaults.set(Data("not json".utf8), forKey: "tithe.consequence.records")

        let result = store.loadAllWithStatus()

        XCTAssertTrue(result.records.isEmpty, "precondition: it still decodes to nothing")
        XCTAssertTrue(result.isUnreadable, "and the caller is told why")
        XCTAssertEqual(result.isUnreadable, store.isUnreadable, "same answer as the standalone flag")
    }
}

// MARK: - Witness facts (Slice 4, Task 1)

final class ConsequenceRecordWitnessFactsTests: XCTestCase {

    private func baseRecord() -> ConsequenceRecord {
        ConsequenceRecord(id: UUID(), triggeredAt: Date(timeIntervalSince1970: 1_000_000),
                          method: .future, amountOrGoal: 25, goalType: nil, outcome: .owed)
    }

    func testARecordStoredBeforeTheWitnessDecodesWithNoWitnessFacts() throws {
        // The ledger blob written by every prior build has none of these keys.
        // Mutant that must die: decode() instead of decodeIfPresent() on any
        // new key — every existing member's ledger would fail to decode.
        let legacyJSON = Data("""
        {"id":"00000000-0000-0000-0000-000000000001","triggeredAt":1000000,
         "method":"Your Future","amountOrGoal":25,"outcome":"owed"}
        """.utf8)
        let record = try JSONDecoder().decode(ConsequenceRecord.self, from: legacyJSON)
        XCTAssertNil(record.claimedAt)
        XCTAssertNil(record.witnessedTransactionID)
        XCTAssertNil(record.witnessWasPending)
        XCTAssertNil(record.attestedAt)
        XCTAssertNil(record.lapsedAt)
    }

    func testTheWitnessFactsRoundTrip() throws {
        let stamped = ConsequenceRecord(
            id: UUID(), triggeredAt: Date(timeIntervalSince1970: 1_000_000),
            method: .future, amountOrGoal: 25, goalType: nil, outcome: .owed,
            claimedAt: Date(timeIntervalSince1970: 1_000_100),
            witnessedTransactionID: "txn-1", witnessWasPending: true,
            attestedAt: nil, lapsedAt: Date(timeIntervalSince1970: 1_700_000))
        let data = try JSONEncoder().encode(stamped)
        let decoded = try JSONDecoder().decode(ConsequenceRecord.self, from: data)
        XCTAssertEqual(decoded, stamped)
        XCTAssertEqual(decoded.witnessedTransactionID, "txn-1")
        XCTAssertEqual(decoded.witnessWasPending, true)
    }

    func testTheMemberwiseDefaultsAreNil() {
        let record = baseRecord()
        XCTAssertNil(record.claimedAt)
        XCTAssertNil(record.attestedAt)
    }
}
