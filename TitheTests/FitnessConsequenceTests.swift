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

    /// Workouts logged today. Declared EXPLICITLY rather than inherited from the
    /// protocol's `0` default so that any test reading it through a
    /// `HealthKitServiceProtocol` reference is also testing that the requirement is
    /// dispatched dynamically — the trap `hasVerifiedReadAccess` fell into.
    var workoutsToday: Int = 0
    func workoutsCompletedToday() -> Int { workoutsToday }

    // MARK: Re-verification (2026-08-09)

    /// The service's standing answer to "can I read?". Declared EXPLICITLY rather than
    /// inherited from the protocol's optimistic `true` default, for the reason given at
    /// `workoutsCompletedToday()`: a test reading it through a
    /// `HealthKitServiceProtocol` reference is also testing that the requirement is
    /// dispatched dynamically. Defaults to `true`, which is what the extension used to
    /// supply, so every test written before this existed is unaffected.
    var verifiedReadAccess = true
    var hasVerifiedReadAccess: Bool { verifiedReadAccess }

    /// What a re-probe of HealthKit read access would find.
    ///
    /// `nil` — the default — models a probe that could not run at all: an unavailable
    /// health store. It writes NOTHING, exactly as `HealthKitService` does in that
    /// case, so every test written before re-verification existed keeps the behaviour
    /// it was written against.
    var probeVerdict: Bool?

    /// Counts `reverifyReadAccess()` calls, so a test can assert that the healthy path
    /// does NOT pay for a probe round trip it does not need.
    private(set) var reverifyCallCount = 0

    // MARK: R10 range fetch (2026-09-10 amendment)

    /// What `fetchTotal(for:from:to:)` returns per metric, so a compound-debt
    /// test can cover one metric while leaving the other short. Empty → 0 for
    /// every metric, matching the protocol extension's safe-zero default.
    ///
    /// Declared EXPLICITLY, like `workoutsCompletedToday()` and
    /// `hasVerifiedReadAccess` above and for the same reason: a test reading it
    /// through a `HealthKitServiceProtocol` reference is also testing that the
    /// requirement dispatches dynamically rather than resolving to the
    /// extension's always-0 default.
    var deliveredTotals: [FitnessGoalType: Double] = [:]

    /// Records every call's arguments so a test can assert the range passed
    /// was `[latestBreakDate, min(now, ceilingDate))`, not some other window.
    private(set) var fetchTotalCalls: [(type: FitnessGoalType, start: Date, end: Date)] = []

    /// Runs inside `fetchTotal`, before it returns. A test seam for the
    /// stale-debt re-read guard (R10 fix round, issue 1): a test can replace
    /// the stored debt with a merged, larger one from inside this hook to
    /// simulate a second break landing while the detector's fetch is in
    /// flight, and assert the detector leaves that larger debt untouched.
    var onFetch: (() -> Void)?

    func fetchTotal(for type: FitnessGoalType, from start: Date, to end: Date) async -> Double {
        fetchTotalCalls.append((type, start, end))
        onFetch?()
        return deliveredTotals[type] ?? 0
    }

    /// Declared EXPLICITLY, like `workoutsCompletedToday()` above and for the same
    /// reason: a test reading it through a `HealthKitServiceProtocol` reference is
    /// also testing that the requirement dispatches dynamically. Demote it to an
    /// extension-only member and this body becomes unreachable — the trap this
    /// codebase has now fallen into twice.
    ///
    /// The App Group write mirrors `HealthKitService.applyReadVerification(_:)`: the
    /// verdict has to land where `SessionService.chooseFitnessEarnBack` reads it,
    /// because that branch holds no reference to any service. A mock that only
    /// returned the verdict would let the tests pass while the real seam stayed broken.
    func reverifyReadAccess() async -> Bool {
        reverifyCallCount += 1
        guard let probeVerdict else { return hasVerifiedReadAccess }
        AppGroup.defaults.set(probeVerdict, forKey: AppGroup.Keys.healthReadsVerified)
        return probeVerdict
    }

    // MARK: Control properties

    /// Number of refreshAll() calls remaining before fulfilling the goal.
    var fulfillAfterRefreshCount: Int = Int.max

    /// If true, hasFulfilledFitnessGoal always returns true.
    var forceGoalFulfilled: Bool = false

    private var refreshCount: Int = 0

    /// Runs at the end of `refreshAll()`, while the caller is suspended on the read. Added
    /// 2026-10-01 (T3b, review P3-1) so a test can stop polling during the resume tick's read.
    var onRefresh: (() async -> Void)?

    func refreshAll() async {
        refreshCount += 1
        if refreshCount >= fulfillAfterRefreshCount {
            stepsToday = 10000
            exerciseMinutesToday = 30
            activeCaloriesToday = 500
        }
        await onRefresh?()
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
            // Mirrors the real rule at HealthKitService.hasFulfilledFitnessGoal —
            // `workoutsCompletedToday() >= Int(max(1, goal.target))`. A flat `false`
            // here meant a workout goal could never be fulfilled, so an earn-back
            // polling test with one would spin to its deadline and never release —
            // passing for the wrong reason, or hanging, depending on what it asserted.
            return workoutsCompletedToday() >= Int(max(1, goal.target))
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
        // 2026-10-01 (T3b, P1-B, register addendum 53): the resume now waits until Health is
        // readable, which production reads from `UIApplication`. Injected so every test decides
        // it, and a hosted test run's application state never does.
        service.healthReadableNow = { true }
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

    // MARK: - Task 10 (OB-2) — single-unit goal, engine boundary
    //
    // Named mutant (task-10-report.md): "unit dropped from consequence
    // record → dies". `FitnessConsequenceService.makeRecord` already reads
    // `goal.primary.type` directly (unchanged by this task), so this is a
    // REGRESSION pin at the full engine boundary — proving a member's
    // choice of a NON-steps single unit survives all the way from a
    // `CompoundFitnessGoal` through polling to the persisted
    // `ConsequenceRecord`, for all four units, with `secondaryGoalType`
    // correctly nil (single-unit, no compound).

    /// Runs every `FitnessGoalType` through the SAME goal-met path
    /// `testGoalMetRecordsConsequence` exercises for steps, and asserts
    /// the resulting record's `goalType` matches the CHOSEN unit — never
    /// silently falling back to `.steps`, which is exactly what dropping
    /// the unit on the way into the record would look like (the fallback
    /// default `OnboardingStore.loadPrimaryGoalType()` uses makes a
    /// silent `.steps` fallback plausible enough to need its own pin).
    func testEachSingleUnitGoalPreservesItsOwnTypeInTheConsequenceRecord() async throws {
        for unit in FitnessGoalType.allCases {
            healthKit.forceGoalFulfilled = true
            let goal = CompoundFitnessGoal(primary: FitnessGoal(type: unit, target: 42))

            await service.startGoalPolling(goal: goal, scheduledEnd: Date().addingTimeInterval(3600), method: .wellbeing)
            await service.simulatePollTick()
            try await Task.sleep(nanoseconds: 50_000_000)

            let records = ConsequenceStore(defaults: defaults).loadAll()
            let record = try XCTUnwrap(records.last, "\(unit): expected a recorded consequence")
            XCTAssertEqual(record.goalType, unit, "\(unit): the record must carry the CHOSEN unit, not a fallback")
            XCTAssertNil(record.secondaryGoalType, "\(unit): a single-unit selection must never carry a secondary")

            service.stopPolling()
        }

        let records = ConsequenceStore(defaults: defaults).loadAll()
        XCTAssertEqual(records.count, FitnessGoalType.allCases.count,
                       "one record per unit iterated — none dropped, none duplicated")
    }

    // MARK: - Task 10 (OB-2) — mid-session unit integrity
    //
    // Interrogation item (task-10-report.md): "mid-session unit integrity"
    // — once `startGoalPolling` captures a goal, a member's config change
    // elsewhere (Settings, or another in-flight write) must NOT retroactively
    // change what an ALREADY-POLLING session measures. The goal is held by
    // VALUE in `fitnessState`/the `performPollTick` closure, never re-read
    // from `OnboardingStore`/`AppGroup.defaults` per tick — this test proves
    // that invariant rather than merely asserting it in a comment.

    func testMidSessionConfigChangeDoesNotAlterAnAlreadyPollingGoal() async throws {
        // A steps session is already polling.
        let goal = CompoundFitnessGoal(primary: FitnessGoal(type: .steps, target: 10_000))
        healthKit.stepsToday = 3_000
        healthKit.exerciseMinutesToday = 5
        healthKit.fulfillAfterRefreshCount = Int.max

        await service.startGoalPolling(goal: goal, scheduledEnd: Date().addingTimeInterval(3600), method: .wellbeing)
        XCTAssertEqual(defaults.string(forKey: AppGroup.Keys.fitnessGoalType), FitnessGoalType.steps.rawValue)

        // The member (or another write path) changes the GOAL-CONFIG while
        // this session is already in flight — exactly what a Settings edit
        // mid-session would do.
        defaults.set(FitnessGoalType.activeCalories.rawValue, forKey: AppGroup.Keys.fitnessPrimaryType)
        defaults.set(500, forKey: AppGroup.Keys.caloriesBenchmark)

        // Tick — the poll must still evaluate the ORIGINAL steps goal, not
        // silently pick up the config change.
        await service.simulatePollTick()
        try await Task.sleep(nanoseconds: 50_000_000)

        XCTAssertEqual(defaults.string(forKey: AppGroup.Keys.fitnessGoalType), FitnessGoalType.steps.rawValue,
                       "an already-polling session's measured unit must not drift when config changes mid-session")
        if case .tracking(let trackedGoal, _) = service.fitnessState {
            XCTAssertEqual(trackedGoal.primary.type, .steps,
                           "fitnessState must keep holding the goal it started with, by value")
        } else {
            XCTFail("expected .tracking after a mid-flight config change — the session must not have terminated")
        }

        // Meeting the ORIGINAL steps goal still completes the session —
        // proof the engine kept measuring steps, not calories (which was
        // never fed a fulfilling value).
        healthKit.stepsToday = 12_000
        await service.simulatePollTick()
        try await Task.sleep(nanoseconds: 50_000_000)

        XCTAssertEqual(service.fitnessState, .completed)
        let record = ConsequenceStore(defaults: defaults).loadAll().first
        XCTAssertEqual(record?.goalType, .steps, "the completed record must still be the ORIGINAL steps goal")
    }

    // MARK: - Step 3, M4 (founder conversion, register section T addendum 45; addendum 51)

    /// A goal met after iOS ended the app counts as met, even with the end time passed (addendum 51).
    ///
    /// *** NAMED MUTANT `m4-expiry-first` (check the end before the goal in `performResumeTick`): dies. ***
    func testResumePastTheEndWithTheGoalMetCountsAsMet() async throws {
        healthKit.fulfillAfterRefreshCount = 1   // the resume tick's refresh brings 10,000 steps
        let goal = CompoundFitnessGoal(primary: FitnessGoal(type: .steps, target: 8_000))

        await service.resumeGoalPolling(goal: goal, scheduledEnd: Date().addingTimeInterval(-60), method: .wellbeing)

        XCTAssertEqual(service.fitnessState, .completed)
        XCTAssertNil(defaults.data(forKey: AppGroup.Keys.activeFitnessDebt), "nothing is carried")
        XCTAssertEqual(ConsequenceStore(defaults: defaults).loadAll().map(\.outcome), [.completed])
    }

    /// Unmet past the end: the debt carries what Health reports now, not the 0 a relaunched
    /// process holds in memory (F2).
    ///
    /// *** NAMED MUTANT `m4-no-fresh-progress` (skip the progress writes before the checks): the debt carries 0; dies. ***
    func testResumeUnmetPastTheEndCarriesTheHealthValue() async throws {
        healthKit.stepsToday = 3_000
        let goal = CompoundFitnessGoal(primary: FitnessGoal(type: .steps, target: 8_000))

        await service.resumeGoalPolling(goal: goal, scheduledEnd: Date().addingTimeInterval(-60), method: .wellbeing)

        XCTAssertEqual(service.fitnessState, .expired)
        guard let data = defaults.data(forKey: AppGroup.Keys.activeFitnessDebt),
              let debt = try? JSONDecoder().decode(FitnessDebt.self, from: data) else {
            return XCTFail("an unmet resume past the end carries a debt")
        }
        XCTAssertEqual(debt.completedProgress, 3_000, accuracy: 0.001)
    }

    /// C-4 (plan section 5, corrected 2026-10-01; controller decision under addendum 51): Health
    /// can read 0 at restore (a locked device during a background launch). The resumed progress
    /// is floored with the M2 baseline, so an unreadable total never carries more than the gap
    /// seen before the kill, for either metric.
    ///
    /// *** NAMED MUTANT `t2-no-baseline-floor` (read Health alone in `performResumeTick`): the debt
    /// carries 0 for both metrics; dies. ***
    func testResumeWithHealthUnreadableFloorsAtTheEarnBackBaseline() async throws {
        healthKit.stepsToday = 0
        healthKit.exerciseMinutesToday = 0
        defaults.set(5_000.0, forKey: AppGroup.Keys.fitnessEarnBackBaselineCurrent)
        defaults.set(12.0, forKey: AppGroup.Keys.fitnessEarnBackBaselineSecondaryCurrent)
        let goal = CompoundFitnessGoal(
            primary: FitnessGoal(type: .steps, target: 8_000),
            secondary: FitnessGoal(type: .exerciseMinutes, target: 30)
        )

        await service.resumeGoalPolling(goal: goal, scheduledEnd: Date().addingTimeInterval(-60), method: .wellbeing)

        XCTAssertEqual(service.fitnessState, .expired)
        guard let data = defaults.data(forKey: AppGroup.Keys.activeFitnessDebt),
              let debt = try? JSONDecoder().decode(FitnessDebt.self, from: data) else {
            return XCTFail("an unmet resume past the end carries a debt")
        }
        XCTAssertEqual(debt.completedProgress, 5_000, accuracy: 0.001, "the progress seen before the kill is the floor")
        XCTAssertEqual(debt.secondaryCompletedProgress ?? 0, 12, accuracy: 0.001, "the secondary is floored the same way")
    }

    /// Before the end, unmet: polling stays armed, the App Group holds the fresh value (not the
    /// zero `startGoalPolling` writes), and a later met tick releases.
    ///
    /// *** NAMED MUTANT `m4-not-armed` (never set `isPollingActive = true` in `resumeGoalPolling`): dies. ***
    func testResumeBeforeTheEndKeepsPollingWithTheFreshProgress() async throws {
        healthKit.stepsToday = 4_000
        let goal = CompoundFitnessGoal(primary: FitnessGoal(type: .steps, target: 8_000))
        let end = Date().addingTimeInterval(1_800)

        await service.resumeGoalPolling(goal: goal, scheduledEnd: end, method: .wellbeing)

        XCTAssertEqual(service.fitnessState, .tracking(goal: goal, scheduledEnd: end))
        XCTAssertEqual(defaults.double(forKey: AppGroup.Keys.fitnessGoalCurrent), 4_000)
        healthKit.forceGoalFulfilled = true
        await service.simulatePollTick()
        XCTAssertEqual(service.fitnessState, .completed)
    }

    /// The resumed window keeps its 30 s loop, and the resume never zeroes progress.
    ///
    /// *** NAMED MUTANTS `m4-no-loop` (delete the timer in `resumeGoalPolling`) and `m4-zeroes`
    /// (`goal.persist(to: defaults, primaryCurrent: 0, secondaryCurrent: 0)` added to it): each dies. ***
    func testResumeArmsTheLoopAndNeverZeroesProgress() throws {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Services/FitnessConsequenceService.swift"))
        let start = try XCTUnwrap(code.range(of: "func resumeGoalPolling("))
        let end = try XCTUnwrap(code.range(of: "private func performResumeTick(", range: start.upperBound..<code.endIndex))
        let body = String(code[start.upperBound..<end.lowerBound])
        XCTAssertTrue(body.contains("Timer.publish(every: 30, on: .main, in: .common)"))
        XCTAssertFalse(body.contains("primaryCurrent: 0"), "a resume never zeroes the progress on record")
    }

    // MARK: - T3b, P1-B and P3-1 (register addendum 53)

    /// A locked-phone background restore reads Health errors as 0 (`HealthKitService`'s `?? 0`).
    /// The decision waits for a readable Health: no terminal, no record, no debt, and the resume
    /// is held for the scene going active.
    ///
    /// *** NAMED MUTANT `m4-no-defer` (drop the guard in `resumeGoalPolling`): the unreadable 0 is
    /// carried past the end at once; dies. ***
    func testResumeWithHealthUnreadableDefersTheDecision() async throws {
        service.healthReadableNow = { false }
        healthKit.stepsToday = 0   // what an unreadable Health reports
        let goal = CompoundFitnessGoal(primary: FitnessGoal(type: .steps, target: 8_000))
        let end = Date().addingTimeInterval(-60)

        await service.resumeGoalPolling(goal: goal, scheduledEnd: end, method: .wellbeing)

        XCTAssertEqual(service.fitnessState, .tracking(goal: goal, scheduledEnd: end), "undecided")
        XCTAssertTrue(ConsequenceStore(defaults: defaults).loadAll().isEmpty, "nothing recorded")
        XCTAssertNil(defaults.data(forKey: AppGroup.Keys.activeFitnessDebt), "nothing carried")
        XCTAssertEqual(service.deferredResume?.0, goal)
        XCTAssertEqual(service.deferredResume?.1, end)
        XCTAssertEqual(service.deferredResume?.2, .wellbeing)
    }

    /// Once Health is readable (the scene went active), the held resume decides: a goal met past
    /// the end counts as met (addendum 51), once.
    func testResumeDeferredIfNeededDecidesOnceHealthIsReadable() async throws {
        service.healthReadableNow = { false }
        let goal = CompoundFitnessGoal(primary: FitnessGoal(type: .steps, target: 8_000))
        await service.resumeGoalPolling(goal: goal, scheduledEnd: Date().addingTimeInterval(-60), method: .wellbeing)

        service.healthReadableNow = { true }
        healthKit.stepsToday = 10_000
        await service.resumeDeferredIfNeeded()

        XCTAssertEqual(service.fitnessState, .completed)
        XCTAssertNil(service.deferredResume)
        XCTAssertNil(defaults.data(forKey: AppGroup.Keys.activeFitnessDebt), "nothing is carried")
        await service.resumeDeferredIfNeeded()
        XCTAssertEqual(ConsequenceStore(defaults: defaults).loadAll().map(\.outcome), [.completed], "decided once")
    }

    /// A stop before the held resume runs (the member left earn back) drops it.
    ///
    /// *** NAMED MUTANT `m4-stop-keeps-deferred` (`stopPolling` does not nil it): the held resume
    /// decides after the stop; dies. ***
    func testStopPollingBeforeTheDeferredResumeDecidesNothing() async throws {
        service.healthReadableNow = { false }
        let goal = CompoundFitnessGoal(primary: FitnessGoal(type: .steps, target: 8_000))
        await service.resumeGoalPolling(goal: goal, scheduledEnd: Date().addingTimeInterval(-60), method: .wellbeing)

        service.stopPolling()
        service.healthReadableNow = { true }
        healthKit.stepsToday = 10_000
        await service.resumeDeferredIfNeeded()

        XCTAssertEqual(service.fitnessState, .idle)
        XCTAssertNil(service.deferredResume)
        XCTAssertTrue(ConsequenceStore(defaults: defaults).loadAll().isEmpty)
    }

    /// Review P3-1: a stop while the resume tick awaits Health writes no progress afterwards.
    ///
    /// *** NAMED MUTANT `m4-no-recheck-after-read` (drop the `isPollingActive` guard after
    /// `refreshAll()` in `performResumeTick`): the stopped window's progress is written; dies. ***
    func testAStopDuringTheResumeReadWritesNothing() async throws {
        let svc: FitnessConsequenceService = service
        healthKit.fulfillAfterRefreshCount = 1
        healthKit.onRefresh = { await svc.stopPolling() }
        let goal = CompoundFitnessGoal(primary: FitnessGoal(type: .steps, target: 8_000))

        await service.resumeGoalPolling(goal: goal, scheduledEnd: Date().addingTimeInterval(1_800), method: .wellbeing)

        XCTAssertEqual(service.fitnessState, .idle)
        XCTAssertEqual(service.currentProgress, 0)
        XCTAssertNil(defaults.object(forKey: AppGroup.Keys.fitnessGoalCurrent), "no progress written after the stop")
        XCTAssertTrue(ConsequenceStore(defaults: defaults).loadAll().isEmpty)
    }

    // MARK: - FR, M-7 (2026-10-01, whole-branch review)

    /// Two `resumeDeferredIfNeeded()` at once (the root `.onAppear`, M4F-1, and the scene going
    /// active). The first holds Health's read open until the second has returned. The second finds
    /// nothing held, because `resumeGoalPolling` clears `deferredResume` before its first await, so
    /// the window is read once and decided once.
    ///
    /// *** NAMED MUTANT `m4-nil-after-await` (`deferredResume = nil` moved after
    /// `await performResumeTick`): the second call re-enters and reads Health a second time; dies
    /// on the read count. The record and terminal counts stay 1 under it, because the
    /// `isPollingActive` guards in the terminals absorb the second entry. ***
    func testTwoConcurrentDeferredResumesDecideOnce() async throws {
        service.healthReadableNow = { false }
        let goal = CompoundFitnessGoal(primary: FitnessGoal(type: .steps, target: 8_000))
        await service.resumeGoalPolling(goal: goal, scheduledEnd: Date().addingTimeInterval(-60), method: .wellbeing)
        XCTAssertNotNil(service.deferredResume, "precondition: a resume is held")
        service.healthReadableNow = { true }
        healthKit.stepsToday = 10_000

        let inRead = ResumeGate()
        let secondReturned = ResumeGate()
        let reads = ReadCounter()
        healthKit.onRefresh = {
            guard reads.next() == 1 else { return }
            inRead.open()
            await secondReturned.wait()   // the first read stays suspended until the second call is done
        }
        var terminals = 0
        service.$fitnessState
            .sink { state in if state == .completed || state == .expired { terminals += 1 } }
            .store(in: &cancellables)

        let svc: FitnessConsequenceService = service
        async let first: Void = svc.resumeDeferredIfNeeded()
        async let second: Void = Self.resumeOnceTheFirstIsReading(svc, inRead: inRead, then: secondReturned)
        _ = await (first, second)

        XCTAssertEqual(reads.count, 1, "Health is read once: the second call finds nothing held")
        XCTAssertEqual(terminals, 1, "one terminal")
        XCTAssertEqual(ConsequenceStore(defaults: defaults).loadAll().map(\.outcome), [.completed], "one record")
        XCTAssertEqual(service.fitnessState, .completed)
        XCTAssertNil(service.deferredResume)
    }

    private static func resumeOnceTheFirstIsReading(_ svc: FitnessConsequenceService,
                                                    inRead: ResumeGate, then done: ResumeGate) async {
        await inRead.wait()
        await svc.resumeDeferredIfNeeded()
        done.open()
    }

    // MARK: - M4F-2 (2026-10-01, T3b re-read P2-2)

    /// The production rule behind `healthReadableNow`: Health is readable only when protected data
    /// is available and the app is not in the background.
    ///
    /// *** NAMED MUTANT `m4f-no-background-clause` (drop `&& state != .background`): dies. ***
    func testHealthReadableTruthTable() {
        XCTAssertFalse(FitnessConsequenceService.healthReadable(protectedDataAvailable: false, state: .background))
        XCTAssertFalse(FitnessConsequenceService.healthReadable(protectedDataAvailable: true, state: .background))
        XCTAssertFalse(FitnessConsequenceService.healthReadable(protectedDataAvailable: false, state: .active))
        XCTAssertTrue(FitnessConsequenceService.healthReadable(protectedDataAvailable: true, state: .active))
        XCTAssertTrue(FitnessConsequenceService.healthReadable(protectedDataAvailable: true, state: .inactive))
    }

    /// Every other test injects `healthReadableNow`, so the default closure is pinned at the source:
    /// it calls `healthReadable(` with the live `UIApplication` values.
    ///
    /// *** NAMED MUTANT `m4f-default-true` (the default becomes `{ true }`): dies. ***
    func testHealthReadableNowDefaultsToTheProductionRule() throws {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Services/FitnessConsequenceService.swift"))
        let start = try XCTUnwrap(code.range(of: "var healthReadableNow: @MainActor () -> Bool = {"))
        let end = try XCTUnwrap(code.range(of: "static func healthReadable(", range: start.upperBound..<code.endIndex))
        let body = String(code[start.upperBound..<end.lowerBound])
        XCTAssertTrue(body.contains("FitnessConsequenceService.healthReadable("))
        XCTAssertTrue(body.contains("UIApplication.shared.isProtectedDataAvailable"))
        XCTAssertTrue(body.contains("UIApplication.shared.applicationState"))
    }

    // MARK: - Her handoff, E7 before the first read (register addendum 56, P-176)

    /// A restored earn back waits for the poller's first read. Subscribing reads nothing (the
    /// publisher's current value is not a read); a held resume reads nothing; the first tick is
    /// the first read.
    ///
    /// *** NAMED MUTANTS `efr-never-clears` (`noteRead()` empty) and `efr-initial-counts` (drop
    /// `.dropFirst()` in `observe`): each dies. ***
    func testTheFirstReadAfterARestoreEndsTheWait() async throws {
        let watch = EarnBackFirstRead()
        watch.restoreBegan()
        watch.observe(reads: service.$currentProgress)
        XCTAssertTrue(watch.isAwaitingFirstRead, "subscribing is not a read")
        service.healthReadableNow = { false }
        let goal = CompoundFitnessGoal(primary: FitnessGoal(type: .steps, target: 8_000))
        await service.resumeGoalPolling(goal: goal, scheduledEnd: Date().addingTimeInterval(1_800), method: .wellbeing)
        XCTAssertNotNil(service.deferredResume)
        XCTAssertTrue(watch.isAwaitingFirstRead, "a held resume has read nothing")
        service.healthReadableNow = { true }
        healthKit.stepsToday = 4_000
        await service.resumeDeferredIfNeeded()
        XCTAssertFalse(watch.isAwaitingFirstRead, "the first tick is the first read")
    }

    /// The wait belongs to one earn back: any phase but earn back clears it.
    ///
    /// *** NAMED MUTANT `efr-stale` (`phaseChanged` keeps the flag whatever the phase): dies. ***
    func testTheWaitEndsWhenThePhaseLeavesEarnBack() {
        let watch = EarnBackFirstRead()
        watch.restoreBegan()
        watch.phaseChanged(to: .fitnessConsequenceActive(scheduledEnd: Date().addingTimeInterval(600)))
        XCTAssertTrue(watch.isAwaitingFirstRead)
        watch.phaseChanged(to: .idle)
        XCTAssertFalse(watch.isAwaitingFirstRead)
        for phase: SessionPhase in [.fitnessConsequenceCompleted, .fitnessConsequenceExpired, .idle] {
            XCTAssertFalse(EarnBackFirstRead.keepsAwaiting(phase: phase))
        }
    }

    /// Fix round 1 (payments review): a poll tick with no wait set publishes nothing from the first-read
    /// signal, so E7's mount is not invalidated every 30 s for a flag that is already false.
    ///
    /// *** NAMED MUTANT `pay-noteread-unguarded` (`noteRead()` assigns whatever the flag): dies. ***
    func testANoteReadWithNoWaitSetChangesNothing() {
        let watch = EarnBackFirstRead()
        var changes = 0
        let sink = watch.objectWillChange.sink { changes += 1 }
        watch.noteRead()
        XCTAssertEqual(changes, 0, "no wait, no publish")
        watch.restoreBegan()
        changes = 0
        watch.noteRead()
        XCTAssertEqual(changes, 1, "the wait ending publishes once")
        XCTAssertFalse(watch.isAwaitingFirstRead)
        sink.cancel()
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

    /// Spec §4.1 (2026-08-07): the carried figure is the GAP split across the
    /// window. This test asserted 10,000 through build 27 — it pinned the bug.
    func testCarriedDailyGap_isTheGapSplitAcrossTheWindow() {
        let debt = FitnessDebt(
            goalType: .steps,
            originalGoal: 10_000,
            completedProgress: 4_000,
            startDate: Date(),
            weeklyBreakCount: 0
        )

        XCTAssertEqual(debt.remainingDeficit, 6_000, accuracy: 0.001,
                       "the gap is the whole consequence — it is what gets split, not a side record")
        XCTAssertEqual(debt.carriedDailyGap, 3_000, accuracy: 0.001,
                       "6,000 gap over a 2-day window is 3,000/day; returning 10,000 here asks for the member's whole goal every day (the build-27 bug)")
    }

    /// The spec's own worked example, verbatim: goal 10,000, broke at 7,000, gap
    /// 3,000, window 2 → 1,500/day. Kept separate from the 4,000 case because this
    /// is the number the founder ruling states, and it should fail by name if the
    /// arithmetic ever drifts back.
    func testCarriedDailyGap_matchesTheSpecWorkedExample() {
        let debt = FitnessDebt(
            goalType: .steps,
            originalGoal: 10_000,
            completedProgress: 7_000,
            startDate: Date(),
            weeklyBreakCount: 0
        )

        XCTAssertEqual(debt.carriedDailyGap, 1_500, accuracy: 0.001,
                       "spec §4.1: 'Goal 10,000, broke at 7,000 → gap 3,000 → 1,500/day for two days'")
    }

    /// A member who already met their goal has no gap, so nothing carries. This is
    /// the ARITHMETIC only: §4.3 ("already-met goals discharge the obligation" as a
    /// behavior — apps unlock, no debt is minted at all) is NOT implemented and is
    /// not covered here. What this pins is that the figure floors at zero instead of
    /// going negative, and that the old `originalGoal` answer — which billed a
    /// member 10,000/day for a goal they had already exceeded — cannot come back.
    func testCarriedDailyGap_isZeroWhenTheGoalWasAlreadyMet() {
        let debt = FitnessDebt(
            goalType: .steps,
            originalGoal: 10_000,
            completedProgress: 12_000,
            startDate: Date(),
            weeklyBreakCount: 0
        )

        XCTAssertEqual(debt.remainingDeficit, 0, accuracy: 0.001,
                       "progress past the goal must floor at zero, not become a negative gap")
        XCTAssertEqual(debt.carriedDailyGap, 0, accuracy: 0.001,
                       "no gap means nothing to carry — a member who exceeded their goal owes no movement")
    }

    /// Compound sessions: each metric's own gap is split across the same window.
    func testSecondaryCarriedDailyGap_splitsTheSecondaryGapToo() {
        let debt = FitnessDebt(
            goalType: .steps,
            originalGoal: 10_000,
            completedProgress: 7_000,
            secondaryGoalType: .exerciseMinutes,
            secondaryOriginalGoal: 30,
            secondaryCompletedProgress: 10,
            startDate: Date(),
            weeklyBreakCount: 0
        )

        XCTAssertEqual(debt.secondaryRemainingDeficit ?? -1, 20, accuracy: 0.001,
                       "the secondary gap is 30 − 10")
        XCTAssertEqual(debt.secondaryCarriedDailyGap ?? -1, 10, accuracy: 0.001,
                       "20 minutes over 2 days is 10/day; returning 30 repeats the member's whole secondary goal (the build-27 bug)")
        XCTAssertEqual(debt.carriedDailyGap, 1_500, accuracy: 0.001,
                       "the primary must split independently of the secondary, not inherit its treatment")
    }

    /// A single-metric debt has no secondary figure at all — nil, not zero. A zero
    /// would render "+ 0 minutes" on the compound surfaces.
    func testSecondaryCarriedDailyGap_isNilForASingleMetricDebt() {
        let debt = FitnessDebt(
            goalType: .steps,
            originalGoal: 10_000,
            completedProgress: 7_000,
            startDate: Date(),
            weeklyBreakCount: 0
        )

        XCTAssertNil(debt.secondaryCarriedDailyGap,
                     "no secondary metric means no secondary obligation; zero is a different claim from absent")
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
    /// read it first — while SessionCompleteView promised "the debt extends". (That
    /// line is gone as of the §4.6 voice pass, 2026-08-09; the screen now states what
    /// was delivered and what carries. The storage defect this test pins is unrelated
    /// to the wording and unchanged.)
    ///
    /// Both debts here have zero progress, so the larger goal is also the larger
    /// gap and the merge picks the same winner under either arithmetic. That is
    /// deliberate: this test is about NOT DESTROYING an open debt, and it should not
    /// double as a pin on what "larger" means. The case where the two orderings
    /// disagree — a nearly-finished big goal vs. an untouched small one — is
    /// `testSaveDebt_comparesOutstandingGapNotOriginalTarget`.
    func testSaveDebt_doesNotDestroyAnOpenDebt() {
        FitnessDebtManager.saveDebt(makeDebt(goal: 10_000))
        FitnessDebtManager.saveDebt(makeDebt(goal: 4_000))

        let stored = FitnessDebtManager.loadStoredDebt()
        XCTAssertEqual(stored?.originalGoal, 10_000,
                       "the larger open obligation must survive a second break")
        XCTAssertEqual(stored?.carriedDailyGap ?? -1, 5_000, accuracy: 0.001,
                       "10,000 untouched over a 2-day window carries 5,000/day — asserted so this reads the corrected figure, not the whole goal")
    }

    /// Documents, rather than blesses, a behavior change the §4.1 arithmetic fix
    /// carried into the merge rule without that line being edited.
    ///
    /// `saveDebt` picks the winner by comparing `carriedDailyGap`. That expression
    /// is unchanged, but what it returns is not: it used to be `originalGoal`, so
    /// the merge compared ORIGINAL TARGETS, and a member who broke a 10,000-step
    /// session at 9,500 (gap 500) outranked one who broke a 4,000-step session at 0
    /// (gap 4,000) — the smaller real obligation won. It now compares outstanding
    /// gaps, which is what `saveDebt`'s doc comment always claimed ("keeps whichever
    /// obligation is larger").
    ///
    /// This is believed to be a correction, not a policy decision, but merge
    /// behavior on the consequence path is founder-gated. The test states what the
    /// code now does so a ruling either ratifies it or fails here.
    func testSaveDebt_comparesOutstandingGapNotOriginalTarget() {
        let nearlyFinishedBigGoal = FitnessDebt(
            goalType: .steps,
            originalGoal: 10_000,
            completedProgress: 9_500,   // gap 500
            startDate: Calendar.current.startOfDay(for: Date().addingTimeInterval(86_400)),
            weeklyBreakCount: 1
        )
        let untouchedSmallGoal = FitnessDebt(
            goalType: .steps,
            originalGoal: 4_000,
            completedProgress: 0,       // gap 4,000
            startDate: Calendar.current.startOfDay(for: Date().addingTimeInterval(86_400)),
            weeklyBreakCount: 1
        )

        FitnessDebtManager.saveDebt(nearlyFinishedBigGoal)
        FitnessDebtManager.saveDebt(untouchedSmallGoal)

        let stored = FitnessDebtManager.loadStoredDebt()
        XCTAssertEqual(stored?.originalGoal, 4_000,
                       "the 4,000-step debt owes 4,000; the 10,000-step debt owes 500 — the merge must keep the bigger OUTSTANDING obligation, which the pre-§4.1 comparison got backwards")
        XCTAssertEqual(stored?.carriedDailyGap ?? -1, 2_000, accuracy: 0.001,
                       "4,000 gap over a 2-day window is 2,000/day")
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

// MARK: - FR, M-7 helpers (2026-10-01)

/// A one-shot gate on the main actor: `wait()` suspends until `open()`.
@MainActor
private final class ResumeGate {
    private var isOpen = false
    private var waiters: [CheckedContinuation<Void, Never>] = []

    func open() {
        isOpen = true
        waiters.forEach { $0.resume() }
        waiters.removeAll()
    }

    func wait() async {
        if isOpen { return }
        await withCheckedContinuation { waiters.append($0) }
    }
}

/// Counts Health reads on the main actor, so concurrent reads cannot race the count.
@MainActor
private final class ReadCounter {
    private(set) var count = 0

    func next() -> Int {
        count += 1
        return count
    }
}
