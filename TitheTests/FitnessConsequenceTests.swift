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
        await service.startGoalPolling(goal: CompoundFitnessGoal(primary: goal), scheduledEnd: scheduledEnd, method: .wellbeing)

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
        await service.startGoalPolling(goal: CompoundFitnessGoal(primary: goal), scheduledEnd: scheduledEnd, method: .wellbeing)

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
        await service.startGoalPolling(goal: CompoundFitnessGoal(primary: goal), scheduledEnd: scheduledEnd, method: .wellbeing)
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

        await service.startGoalPolling(goal: CompoundFitnessGoal(primary: goal), scheduledEnd: scheduledEnd, method: .wellbeing)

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

        await service.startGoalPolling(goal: CompoundFitnessGoal(primary: goal), scheduledEnd: scheduledEnd, method: .wellbeing)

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

        await service.startGoalPolling(goal: CompoundFitnessGoal(primary: goal), scheduledEnd: scheduledEnd, method: .wellbeing)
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

        await service.startGoalPolling(goal: CompoundFitnessGoal(primary: goal), scheduledEnd: scheduledEnd, method: .wellbeing)
        await service.simulatePollTick()
        try await Task.sleep(nanoseconds: 50_000_000)

        let records = ConsequenceStore(defaults: defaults).loadAll()
        XCTAssertEqual(records.count, 1, "Should record exactly one ConsequenceRecord")
        XCTAssertEqual(records.first?.outcome, .expired, "Outcome should be .expired when timer has passed")
    }

    // MARK: - Compound Goal (steps AND active minutes)

    /// A compound goal must NOT complete when only the primary metric is met —
    /// shields stay up until EVERY metric is met (compound AND).
    func testCompoundGoalRequiresBothMetrics() async throws {
        let goal = CompoundFitnessGoal(
            primary: FitnessGoal(type: .steps, target: 1000),
            secondary: FitnessGoal(type: .exerciseMinutes, target: 30)
        )
        let scheduledEnd = Date().addingTimeInterval(3600)
        // Primary met, secondary NOT met. fulfillAfterRefreshCount = .max so
        // refreshAll() never overwrites these hand-set values.
        healthKit.stepsToday = 5000
        healthKit.exerciseMinutesToday = 10
        healthKit.fulfillAfterRefreshCount = Int.max

        await service.startGoalPolling(goal: goal, scheduledEnd: scheduledEnd, method: .wellbeing)
        await service.simulatePollTick()
        try await Task.sleep(nanoseconds: 50_000_000)

        if case .completed = service.fitnessState {
            XCTFail("Compound goal must not complete when only the primary metric is met")
        }

        // Meet the secondary too — now both are satisfied.
        healthKit.exerciseMinutesToday = 35
        await service.simulatePollTick()
        try await Task.sleep(nanoseconds: 50_000_000)

        XCTAssertEqual(service.fitnessState, .completed, "Both metrics met → .completed")
    }

    /// startGoalPolling writes secondary keys on start, and ticks write secondary progress.
    func testCompoundSecondaryKeysWritten() async throws {
        let goal = CompoundFitnessGoal(
            primary: FitnessGoal(type: .steps, target: 5000),
            secondary: FitnessGoal(type: .exerciseMinutes, target: 30)
        )
        healthKit.stepsToday = 2500
        healthKit.exerciseMinutesToday = 12
        healthKit.fulfillAfterRefreshCount = Int.max

        await service.startGoalPolling(goal: goal, scheduledEnd: Date().addingTimeInterval(3600), method: .wellbeing)

        XCTAssertEqual(defaults.double(forKey: AppGroup.Keys.fitnessGoalSecondaryTarget), 30, "Secondary target written on start")
        XCTAssertEqual(defaults.string(forKey: AppGroup.Keys.fitnessGoalSecondaryType), FitnessGoalType.exerciseMinutes.rawValue)

        await service.simulatePollTick()
        try await Task.sleep(nanoseconds: 50_000_000)

        XCTAssertEqual(defaults.double(forKey: AppGroup.Keys.fitnessGoalSecondaryCurrent), 12, accuracy: 0.001, "Tick writes secondary progress")
    }

    /// A single-goal session clears any stale secondary keys left by a prior compound session.
    func testSingleGoalClearsStaleSecondaryKeys() async throws {
        defaults.set(30.0, forKey: AppGroup.Keys.fitnessGoalSecondaryTarget)
        defaults.set(FitnessGoalType.exerciseMinutes.rawValue, forKey: AppGroup.Keys.fitnessGoalSecondaryType)
        defaults.set(5.0, forKey: AppGroup.Keys.fitnessGoalSecondaryCurrent)

        let goal = CompoundFitnessGoal(primary: FitnessGoal(type: .steps, target: 5000))  // no secondary
        await service.startGoalPolling(goal: goal, scheduledEnd: Date().addingTimeInterval(3600), method: .wellbeing)

        XCTAssertNil(defaults.string(forKey: AppGroup.Keys.fitnessGoalSecondaryType), "Stale secondary type must be cleared")
        XCTAssertEqual(defaults.double(forKey: AppGroup.Keys.fitnessGoalSecondaryTarget), 0, "Stale secondary target must be cleared")
    }

    /// When the earn-back window expires unmet, a compound carry-forward debt is
    /// persisted so the deficit carries (each metric independently).
    func testExpiryPersistsCompoundCarryForwardDebt() async throws {
        let goal = CompoundFitnessGoal(
            primary: FitnessGoal(type: .steps, target: 10000),
            secondary: FitnessGoal(type: .exerciseMinutes, target: 30)
        )
        let scheduledEnd = Date().addingTimeInterval(-1)  // already past

        await service.startGoalPolling(goal: goal, scheduledEnd: scheduledEnd, method: .wellbeing)
        await service.simulatePollTick()
        try await Task.sleep(nanoseconds: 50_000_000)

        XCTAssertEqual(service.fitnessState, .expired)

        guard let data = defaults.data(forKey: AppGroup.Keys.activeFitnessDebt),
              let debt = try? JSONDecoder().decode(FitnessDebt.self, from: data) else {
            return XCTFail("Expiry must persist a carry-forward debt")
        }
        XCTAssertEqual(debt.goalType, .steps)
        XCTAssertEqual(debt.originalGoal, 10000, accuracy: 0.001)
        XCTAssertEqual(debt.secondaryGoalType, .exerciseMinutes)
        XCTAssertEqual(debt.secondaryOriginalGoal ?? 0, 30, accuracy: 0.001)
    }

    /// The completed record captures both the primary and secondary metric.
    func testCompoundRecordCapturesSecondaryOnGoalMet() async throws {
        let goal = CompoundFitnessGoal(
            primary: FitnessGoal(type: .steps, target: 1000),
            secondary: FitnessGoal(type: .exerciseMinutes, target: 30)
        )
        healthKit.forceGoalFulfilled = true  // both met immediately

        await service.startGoalPolling(goal: goal, scheduledEnd: Date().addingTimeInterval(3600), method: .wellbeing)
        await service.simulatePollTick()
        try await Task.sleep(nanoseconds: 50_000_000)

        let record = ConsequenceStore(defaults: defaults).loadAll().first
        XCTAssertEqual(record?.outcome, .completed)
        XCTAssertEqual(record?.goalType, .steps)
        XCTAssertEqual(record?.secondaryGoalType, .exerciseMinutes)
        XCTAssertEqual(record?.secondaryAmountOrGoal ?? 0, 30, accuracy: 0.001)
    }

    // MARK: - Carry-Forward Debt Math
    //
    // This math was entirely uncovered until 2026-07-31 — no test constructed a
    // FitnessDebt or asserted on its computed goals, which is how the divisor came
    // to be duplicated in FitnessExitDecisionView without anything failing.

    /// The day count is a founder ruling, not an implementation detail. If someone
    /// changes it, this test fails and forces the decision back to the founder
    /// instead of silently altering what a broken wellbeing session costs.
    func testCarryForwardDaysIsTwo_founderRuling() {
        XCTAssertEqual(
            FitnessDebt.carryForwardDays, 2,
            "Founder ruling 2026-07-31: two days. Changing this changes the consequence — get a ruling, don't edit the test."
        )
    }

    /// Founder ruling 2026-08-03: NO deficit surcharge — the carried daily goal is
    /// simply the original goal, for each day of the window.
    func testCarriedDailyGoal_isOriginalGoalUnmodified() {
        let debt = FitnessDebt(
            goalType: .steps,
            originalGoal: 10_000,
            completedProgress: 4_000,
            startDate: Date(),
            weeklyBreakCount: 0
        )

        XCTAssertEqual(debt.remainingDeficit, 6_000, accuracy: 0.001,
                       "Deficit is still recorded for history/analytics")
        XCTAssertEqual(debt.elevatedDailyGoal, 10_000, accuracy: 0.001,
                       "No surcharge: the goal carries unmodified (ruling 2026-08-03)")
    }

    /// A member who completed more than the goal owes nothing extra — the deficit
    /// floors at zero rather than going negative and *lowering* the daily bar.
    func testElevatedDailyGoal_noDeficitLeavesGoalUnchanged() {
        let debt = FitnessDebt(
            goalType: .steps,
            originalGoal: 10_000,
            completedProgress: 12_000,
            startDate: Date(),
            weeklyBreakCount: 0
        )

        XCTAssertEqual(debt.remainingDeficit, 0, accuracy: 0.001)
        XCTAssertEqual(debt.elevatedDailyGoal, 10_000, accuracy: 0.001)
    }

    /// Compound sessions: the secondary metric carries unmodified as well.
    func testSecondaryCarriedDailyGoal_isOriginalGoal() {
        let debt = FitnessDebt(
            goalType: .steps,
            originalGoal: 10_000,
            completedProgress: 4_000,
            secondaryGoalType: .exerciseMinutes,
            secondaryOriginalGoal: 30,
            secondaryCompletedProgress: 10,
            startDate: Date(),
            weeklyBreakCount: 0
        )

        XCTAssertEqual(debt.secondaryRemainingDeficit ?? -1, 20, accuracy: 0.001)
        XCTAssertEqual(debt.secondaryElevatedDailyGoal ?? -1, 30, accuracy: 0.001,
                       "Secondary carries unmodified too (ruling 2026-08-03)")
    }

    /// The debt window closes `carryForwardDays` after it opens.
    func testEndDate_isCarryForwardDaysAfterStart() {
        let start = Date()
        let debt = FitnessDebt(
            goalType: .steps,
            originalGoal: 10_000,
            completedProgress: 4_000,
            startDate: start,
            weeklyBreakCount: 0
        )

        let expected = Calendar.current.date(
            byAdding: .day, value: FitnessDebt.carryForwardDays, to: start
        )
        XCTAssertEqual(debt.endDate, expected)

        let days = Calendar.current.dateComponents([.day], from: start, to: debt.endDate).day
        XCTAssertEqual(days, 2, "Two days from the ruling — not three")
    }
}

// MARK: - P1 batch (audit 2026-08-06): debt lifecycle + repeat-break copy

@MainActor
final class FitnessDebtLifecycleTests: XCTestCase {

    override func setUp() {
        super.setUp()
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.activeFitnessDebt)
    }

    override func tearDown() {
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.activeFitnessDebt)
        super.tearDown()
    }

    private func makeDebt(goal: Double, startingDaysFromNow: Int = 1) -> FitnessDebt {
        FitnessDebt(
            goalType: .steps,
            originalGoal: goal,
            completedProgress: 0,
            secondaryGoalType: nil,
            secondaryOriginalGoal: nil,
            secondaryCompletedProgress: nil,
            startDate: Calendar.current.startOfDay(
                for: Date().addingTimeInterval(Double(startingDaysFromNow) * 86_400)
            ),
            weeklyBreakCount: 1
        )
    }

    /// A second break used to ERASE the first debt — one storage slot, no writer
    /// read it first — while SessionCompleteView promised "the debt extends".
    func testSaveDebt_doesNotDestroyAnOpenDebt() {
        FitnessDebtManager.saveDebt(makeDebt(goal: 10_000))
        FitnessDebtManager.saveDebt(makeDebt(goal: 4_000))

        let stored = FitnessDebtManager.loadStoredDebt()
        XCTAssertEqual(stored?.elevatedDailyGoal, 10_000,
                       "the larger open obligation must survive a second break")
    }

    /// `expireStaleFitnessDebtIfNeeded` read through `loadActiveDebt`, which filters
    /// on isActive — so an expired debt came back nil and the guard could never fire.
    /// Debts were never removed and survived method switches.
    func testLoadStoredDebt_seesExpiredDebtsThatLoadActiveDebtHides() {
        // A debt whose window has already closed.
        let expired = FitnessDebt(
            goalType: .steps,
            originalGoal: 8_000,
            completedProgress: 0,
            secondaryGoalType: nil,
            secondaryOriginalGoal: nil,
            secondaryCompletedProgress: nil,
            startDate: Calendar.current.startOfDay(for: Date().addingTimeInterval(-10 * 86_400)),
            weeklyBreakCount: 1
        )
        if let data = try? JSONEncoder().encode(expired) {
            AppGroup.defaults.set(data, forKey: AppGroup.Keys.activeFitnessDebt)
        }

        XCTAssertNil(FitnessDebtManager.loadActiveDebt(),
                     "precondition: the active accessor hides it")
        XCTAssertNotNil(FitnessDebtManager.loadStoredDebt(),
                        "expiry needs to SEE the stale debt in order to remove it")
    }

    /// The repeat-break line hardcoded "second" for every break past the first, on
    /// the one screen whose job is being factual about the pattern.
    func testBreakOrdinal_reflectsTheRealCount() {
        XCTAssertEqual(FitnessExitDecisionView.breakOrdinal(2), "second")
        XCTAssertEqual(FitnessExitDecisionView.breakOrdinal(3), "third")
        XCTAssertEqual(FitnessExitDecisionView.breakOrdinal(5), "fifth")
        XCTAssertEqual(FitnessExitDecisionView.breakOrdinal(9), "9th",
                       "past fifth, a numeric ordinal beats a word that sounds like a milestone")
    }
}
