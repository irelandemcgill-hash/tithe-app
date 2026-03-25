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
}
