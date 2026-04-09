import XCTest
@testable import Tithe

// MARK: - Mock Dependencies

/// Tracks which dispatch method was called on ConsequenceService.
final class MockConsequenceDispatcher {
    var savingsCallCount = 0
    var charityCallCount = 0
    var fitnessCallCount = 0
    var lastSavingsAmount: Double?
    var lastCharityAmount: Double?
    var lastFitnessGoal: FitnessGoal?
}

// MARK: - ConsequenceServiceTests

final class ConsequenceServiceTests: XCTestCase {

    var testDefaults: UserDefaults!
    var consequenceStore: ConsequenceStore!
    var dispatcher: MockConsequenceDispatcher!
    var service: ConsequenceService!

    override func setUp() async throws {
        try await super.setUp()
        testDefaults = UserDefaults(suiteName: "test.consequence.service")
        testDefaults.removePersistentDomain(forName: "test.consequence.service")
        // Clear dedup guard from AppGroup so each test starts with a clean slate
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.consequenceTriggeredSessionId)
        consequenceStore = ConsequenceStore(defaults: testDefaults)
        dispatcher = MockConsequenceDispatcher()

        let d = dispatcher!
        let store = consequenceStore!
        service = await MainActor.run {
            ConsequenceService(
                consequenceStore: store,
                onTriggerSavings: { amount in
                    d.savingsCallCount += 1
                    d.lastSavingsAmount = amount
                },
                onTriggerCharity: { amount in
                    d.charityCallCount += 1
                    d.lastCharityAmount = amount
                },
                onTriggerFitness: { goal, _ in
                    d.fitnessCallCount += 1
                    d.lastFitnessGoal = goal
                }
            )
        }
    }

    override func tearDown() async throws {
        testDefaults.removePersistentDomain(forName: "test.consequence.service")
        testDefaults = nil
        consequenceStore = nil
        dispatcher = nil
        service = nil
        try await super.tearDown()
    }

    // MARK: - Routing Tests

    func testTriggerFutureRoutsToSavings() async {
        await service.trigger(
            method: .future,
            titheAmount: 5.0,
            fitnessGoal: nil,
            sessionScheduledEnd: Date(),
            userId: "test-user"
        )
        XCTAssertEqual(dispatcher.savingsCallCount, 1, ".future should call savings handler once")
        XCTAssertEqual(dispatcher.charityCallCount, 0)
        XCTAssertEqual(dispatcher.fitnessCallCount, 0)
        XCTAssertEqual(dispatcher.lastSavingsAmount ?? 0, 5.0, accuracy: 0.001)
    }

    func testTriggerCauseRoutsToCharity() async {
        await service.trigger(
            method: .cause,
            titheAmount: 10.0,
            fitnessGoal: nil,
            sessionScheduledEnd: Date(),
            userId: "test-user"
        )
        XCTAssertEqual(dispatcher.charityCallCount, 1, ".cause should call charity handler once")
        XCTAssertEqual(dispatcher.savingsCallCount, 0)
        XCTAssertEqual(dispatcher.fitnessCallCount, 0)
        XCTAssertEqual(dispatcher.lastCharityAmount ?? 0, 10.0, accuracy: 0.001)
    }

    func testTriggerWellbeingRoutsToFitness() async {
        let goal = FitnessGoal(type: .steps, target: 8000)
        await service.trigger(
            method: .wellbeing,
            titheAmount: 0,
            fitnessGoal: goal,
            sessionScheduledEnd: Date(),
            userId: "test-user"
        )
        XCTAssertEqual(dispatcher.fitnessCallCount, 1, ".wellbeing should call fitness handler once")
        XCTAssertEqual(dispatcher.savingsCallCount, 0)
        XCTAssertEqual(dispatcher.charityCallCount, 0)
        XCTAssertEqual(dispatcher.lastFitnessGoal?.type, .steps)
        XCTAssertEqual(dispatcher.lastFitnessGoal?.target ?? 0, 8000, accuracy: 0.001)
    }

    func testTriggerNilMethodRecordsOwedAndDoesNotCrash() async {
        // Should not crash and should NOT call any dispatch handler
        await service.trigger(
            method: nil,
            titheAmount: 5.0,
            fitnessGoal: nil,
            sessionScheduledEnd: Date(),
            userId: "test-user"
        )
        XCTAssertEqual(dispatcher.savingsCallCount, 0)
        XCTAssertEqual(dispatcher.charityCallCount, 0)
        XCTAssertEqual(dispatcher.fitnessCallCount, 0)
    }

    // MARK: - Record Persistence

    func testTriggerFutureCreatesRecordInStore() async {
        await service.trigger(
            method: .future,
            titheAmount: 5.0,
            fitnessGoal: nil,
            sessionScheduledEnd: Date(),
            userId: "test-user"
        )
        let records = consequenceStore.loadAll()
        XCTAssertFalse(records.isEmpty, "trigger() should write a record to the store")
    }

    func testTriggerNilMethodRecordsOwedOutcome() async {
        await service.trigger(
            method: nil,
            titheAmount: 5.0,
            fitnessGoal: nil,
            sessionScheduledEnd: Date(),
            userId: "test-user"
        )
        let records = consequenceStore.loadAll()
        XCTAssertEqual(records.count, 1)
        XCTAssertEqual(records[0].outcome, .owed, "nil method should record .owed outcome")
    }

    func testTriggerCauseRecordsMethodInStore() async {
        await service.trigger(
            method: .cause,
            titheAmount: 12.0,
            fitnessGoal: nil,
            sessionScheduledEnd: Date(),
            userId: "test-user"
        )
        let records = consequenceStore.loadAll()
        XCTAssertEqual(records.count, 1)
        XCTAssertEqual(records[0].method, .cause)
        XCTAssertEqual(records[0].amountOrGoal, 12.0, accuracy: 0.001)
    }

    // MARK: - Last Outcome

    func testLastOutcomeUpdatesAfterTrigger() async {
        await service.trigger(
            method: .future,
            titheAmount: 5.0,
            fitnessGoal: nil,
            sessionScheduledEnd: Date(),
            userId: "test-user"
        )
        let outcome = await service.lastOutcome
        XCTAssertNotNil(outcome)
    }

    func testLastOutcomeIsOwedForNilMethod() async {
        await service.trigger(
            method: nil,
            titheAmount: 5.0,
            fitnessGoal: nil,
            sessionScheduledEnd: Date(),
            userId: "test-user"
        )
        let outcome = await service.lastOutcome
        XCTAssertEqual(outcome, .owed)
    }
}
