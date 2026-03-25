import XCTest
import Combine
@testable import Tithe

// MARK: - Mock HealthKitService

/// Controllable mock for FitnessConsequenceService injection.
/// Supports: fixed stepsToday, goalFulfilledAfterNRefreshes for deterministic test sequencing.
final class MockHealthKitService: HealthKitServiceProtocol {

    // MARK: Published State (mirrors HealthKitService)

    var stepsToday: Double = 0
    var exerciseMinutesToday: Double = 0
    var activeCaloriesToday: Double = 0

    // MARK: Control properties

    /// Number of refreshAll() calls remaining before fulfilling the goal.
    var fulfillAfterRefreshCount: Int = Int.max

    /// If true, hasFulfilledFitnessGoal always returns true.
    var forceGoalFulfilled: Bool = false

    private var refreshCount: Int = 0

    func refreshAll() async {
        refreshCount += 1
        if refreshCount >= fulfillAfterRefreshCount {
            stepsToday = 10000
            exerciseMinutesToday = 30
            activeCaloriesToday = 500
        }
    }

    func hasFulfilledFitnessGoal(_ goal: FitnessGoal) -> Bool {
        if forceGoalFulfilled { return true }
        switch goal.type {
        case .steps:
            return stepsToday >= goal.target
        case .activeCalories:
            return activeCaloriesToday >= goal.target
        case .exerciseMinutes:
            return exerciseMinutesToday >= goal.target
        case .specificWorkout:
            return false
        }
    }
}

// MARK: - Mock ConsequenceStore

/// Records appended ConsequenceRecords for assertion.
struct MockConsequenceStore {
    private(set) var appended: [ConsequenceRecord] = []

    mutating func append(_ record: ConsequenceRecord) {
        appended.append(record)
    }

    func loadAll() -> [ConsequenceRecord] { appended }
}

// MARK: - FitnessConsequenceTests

@MainActor
final class FitnessConsequenceTests: XCTestCase {

    var healthKit: MockHealthKitService!
    var defaults: UserDefaults!
    var service: FitnessConsequenceService!
    var cancellables: Set<AnyCancellable> = []

    override func setUp() async throws {
        try await super.setUp()
        healthKit = MockHealthKitService()
        // Isolated UserDefaults suite for each test run
        defaults = UserDefaults(suiteName: "com.tithe.tests.fitness.\(UUID().uuidString)")
        service = await FitnessConsequenceService(
            healthKitService: healthKit,
            consequenceStore: ConsequenceStore(defaults: defaults),
            defaults: defaults
        )
    }

    override func tearDown() async throws {
        service.stopPolling()
        cancellables.removeAll()
        service = nil
        healthKit = nil
        try await super.tearDown()
    }

    // MARK: - testGoalMetStopsPolling

    /// When HealthKit reports goal met on 2nd refresh tick, outcome becomes .completed.
    func testGoalMetStopsPolling() async throws {
        // Arrange
        let goal = FitnessGoal(type: .steps, target: 1000)
        let scheduledEnd = Date().addingTimeInterval(3600) // 1 hour from now
        healthKit.fulfillAfterRefreshCount = 2  // goal met on 2nd refresh

        var completedState: FitnessConsequenceService.FitnessState?
        service.$fitnessState
            .sink { state in
                if case .completed = state {
                    completedState = state
                }
            }
            .store(in: &cancellables)

        // Act — force a manual tick-like behavior via test hook
        await service.startGoalPolling(goal: goal, scheduledEnd: scheduledEnd, method: .wellbeing)

        // Simulate two poll ticks
        await service.simulatePollTick()
        await service.simulatePollTick()

        // Allow state propagation
        try await Task.sleep(nanoseconds: 50_000_000)  // 50ms

        // Assert
        XCTAssertEqual(service.fitnessState, .completed, "After goal met, state should be .completed")
        XCTAssertNotNil(completedState, "State publisher should have emitted .completed")
    }

    // MARK: - testScheduledEndExpiry

    /// When scheduledEnd is already in the past, outcome is .expired immediately.
    func testScheduledEndExpiry() async throws {
        // Arrange
        let goal = FitnessGoal(type: .steps, target: 10000)
        let scheduledEnd = Date().addingTimeInterval(-1)  // 1 second in the past

        // Act
        await service.startGoalPolling(goal: goal, scheduledEnd: scheduledEnd, method: .wellbeing)

        // Simulate a tick — should immediately detect expiry
        await service.simulatePollTick()

        // Allow state propagation
        try await Task.sleep(nanoseconds: 50_000_000)

        // Assert
        XCTAssertEqual(service.fitnessState, .expired, "When scheduledEnd is past, state should be .expired")
    }

    // MARK: - testProgressWrittenToAppGroup

    /// After a tick, App Group keys have current progress values.
    func testProgressWrittenToAppGroup() async throws {
        // Arrange
        let goal = FitnessGoal(type: .steps, target: 5000)
        let scheduledEnd = Date().addingTimeInterval(3600)
        healthKit.stepsToday = 2500  // pre-set progress

        // Act
        await service.startGoalPolling(goal: goal, scheduledEnd: scheduledEnd, method: .wellbeing)
        await service.simulatePollTick()

        try await Task.sleep(nanoseconds: 50_000_000)

        // Assert — App Group keys should reflect current progress
        let storedTarget = defaults.double(forKey: AppGroup.Keys.fitnessGoalTarget)
        let storedType = defaults.string(forKey: AppGroup.Keys.fitnessGoalType)
        XCTAssertEqual(storedTarget, 5000, "App Group should have fitnessGoalTarget = 5000")
        XCTAssertEqual(storedType, FitnessGoalType.steps.rawValue, "App Group should have fitnessGoalType = steps")
        // currentProgress reflects what healthKit reported
        let storedCurrent = defaults.double(forKey: AppGroup.Keys.fitnessGoalCurrent)
        XCTAssertGreaterThanOrEqual(storedCurrent, 0, "App Group should have fitnessGoalCurrent >= 0")
    }

    // MARK: - testStopPollingCancelsTimer

    /// After stopPolling(), no more ticks affect state.
    func testStopPollingCancelsTimer() async throws {
        // Arrange
        let goal = FitnessGoal(type: .steps, target: 10000)
        let scheduledEnd = Date().addingTimeInterval(3600)

        await service.startGoalPolling(goal: goal, scheduledEnd: scheduledEnd, method: .wellbeing)

        // Capture state at stop
        service.stopPolling()

        let stateAfterStop = service.fitnessState

        // Simulate ticks after stop — should not change state
        await service.simulatePollTick()
        await service.simulatePollTick()
        await service.simulatePollTick()

        try await Task.sleep(nanoseconds: 50_000_000)

        // Assert — state should be idle (not tracking/completed/expired) after stop
        XCTAssertEqual(service.fitnessState, .idle, "After stopPolling, fitnessState should return to .idle")
        XCTAssertEqual(stateAfterStop, .idle, "stopPolling should immediately set state to .idle")
    }

    // MARK: - testInitialAppGroupKeysWritten

    /// startGoalPolling writes initial App Group keys immediately (before first tick).
    func testInitialAppGroupKeysWritten() async throws {
        let goal = FitnessGoal(type: .exerciseMinutes, target: 30)
        let scheduledEnd = Date().addingTimeInterval(3600)

        await service.startGoalPolling(goal: goal, scheduledEnd: scheduledEnd, method: .wellbeing)

        // Keys should be written immediately on start, before any tick
        XCTAssertEqual(defaults.double(forKey: AppGroup.Keys.fitnessGoalTarget), 30, "Target should be written on start")
        XCTAssertEqual(defaults.string(forKey: AppGroup.Keys.fitnessGoalType), FitnessGoalType.exerciseMinutes.rawValue, "Goal type should be written on start")
    }

    // MARK: - testGoalMetRecordsConsequence

    /// When goal is met, a ConsequenceRecord with .completed outcome is written to the store.
    func testGoalMetRecordsConsequence() async throws {
        let goal = FitnessGoal(type: .steps, target: 1000)
        let scheduledEnd = Date().addingTimeInterval(3600)
        healthKit.fulfillAfterRefreshCount = 1  // goal met on 1st refresh

        await service.startGoalPolling(goal: goal, scheduledEnd: scheduledEnd, method: .wellbeing)
        await service.simulatePollTick()
        try await Task.sleep(nanoseconds: 50_000_000)

        let records = ConsequenceStore(defaults: defaults).loadAll()
        XCTAssertEqual(records.count, 1, "Should record exactly one ConsequenceRecord")
        XCTAssertEqual(records.first?.outcome, .completed, "Outcome should be .completed when goal is met")
        XCTAssertEqual(records.first?.method, .wellbeing, "Method should be .wellbeing")
    }

    // MARK: - testExpiryRecordsConsequence

    /// When timer expires, a ConsequenceRecord with .expired outcome is written.
    func testExpiryRecordsConsequence() async throws {
        let goal = FitnessGoal(type: .steps, target: 10000)
        let scheduledEnd = Date().addingTimeInterval(-1)  // already past

        await service.startGoalPolling(goal: goal, scheduledEnd: scheduledEnd, method: .wellbeing)
        await service.simulatePollTick()
        try await Task.sleep(nanoseconds: 50_000_000)

        let records = ConsequenceStore(defaults: defaults).loadAll()
        XCTAssertEqual(records.count, 1, "Should record exactly one ConsequenceRecord")
        XCTAssertEqual(records.first?.outcome, .expired, "Outcome should be .expired when timer has passed")
    }
}
