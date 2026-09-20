import XCTest
@testable import Tithe

/// SEAM: "how fresh is the number the fitness exit decision is taken against?" →
/// `SessionService.refreshFitnessProgressForDecision`, started at the single entry to
/// `.fitnessExitDecision`.
///
/// Spec §4.2: *"The delivered-value surface reads the member's 24-hour HealthKit
/// total against their daily goal."* The measurements were already day-scoped —
/// `fetchStepsToday` and friends query from `startOfDay`. What was wrong was WHEN the
/// snapshot was taken: `fitnessGoalCurrent` was written once by
/// `persistFitnessGoalForSessionStart()` and thereafter only by the earn-back polling
/// loop, so a member who crossed their goal mid-session was invisible to §4.3's
/// already-met discharge, and a session spanning midnight decided against yesterday.
///
/// The second half is the one §4.3's review flagged and could not close. Every writer
/// of `fitnessGoalCurrent` routed through `HealthKitServiceProtocol.progress(for:)`,
/// which reports `.specificWorkout` as 0 by design. So a workout-goal member's
/// current was permanently 0, `fitnessObligationIsDischarged` never fired for them,
/// and the 30-second relock §4.3 closed was still live for that goal type. Tests 2
/// and 3 are the proof that it is closed: they are the reason this file exists.
///
/// THE INVARIANT UNDER TEST, stated as the implementation states it:
///
///     The figures shown to the member, the figures `fitnessObligationIsDischarged`
///     reads, and the figures a `FitnessDebt` is minted from are the SAME App Group
///     pair. The refresh has one write point.
///
/// These tests reach that pair the way the decision branches do — through
/// `AppGroup.defaults` — precisely because a test that asked the health service
/// directly would not notice the two drifting apart.
///
/// WHAT THIS FILE DOES NOT COVER, plainly:
///
///   • It does not test `FitnessExitDecisionView`. Test 1 asserts that
///     `fitnessProgressRevision` moved, which is the only signal that screen can
///     get — it reads `AppGroup.defaults` directly and `UserDefaults` publishes
///     nothing SwiftUI observes. That a published change actually re-renders a
///     SwiftUI body is Apple's contract, not something asserted here.
///   • It does not cover the member-taps-first race. `refreshFitnessProgressForDecision`
///     refuses to write once `phase` has left `.fitnessExitDecision`, so a member who
///     taps faster than HealthKit answers decides against the pre-refresh pair. No
///     test here forces that interleaving; that half of the guard is asserted only by
///     reading it. The other half — a superseded refresh — is pinned by test 8.
///   • It says nothing about a session crossing midnight, which is the one case where
///     the retained snapshot is HIGHER than the truth rather than lower. Tests 5 and
///     6 pin "stale is retained", which is safe within a day and is not safe across
///     one. The implementation says so; no test here proves either half.
///   • It does not prove apps are physically unblocked — only that `clearShields()`
///     was called and that the earn-back branch did not reapply.
@MainActor
final class FitnessProgressFreshnessSeamTests: XCTestCase {

    private var store: MockSessionStore!
    private var notifications: MockNotificationService!
    private var shields: MockShieldEnforcement!
    private var health: MockHealthKitService!
    private var service: SessionService!

    override func setUp() {
        super.setUp()
        clearKeys()
        ConsequenceStore().clear()
        store = MockSessionStore()
        notifications = MockNotificationService()
        shields = MockShieldEnforcement()
        health = MockHealthKitService()
        service = SessionService(store: store,
                                 notificationService: notifications,
                                 shieldService: shields)
    }

    override func tearDown() {
        clearKeys()
        ConsequenceStore().clear()
        service = nil
        health = nil
        store = nil
        notifications = nil
        shields = nil
        super.tearDown()
    }

    /// Everything on these paths reads the REAL App Group, so every key touched has
    /// to be purged around each test or a neighbouring suite decides the outcome.
    /// The onboarding keys are here too — unlike the `AlreadyMetGoalSeamTests`, these
    /// tests let `persistFitnessGoalForSessionStart()` write the goal from onboarding
    /// rather than hand-writing it afterwards, so a leftover benchmark would change
    /// the target under them.
    private func clearKeys() {
        for key in [
            AppGroup.Keys.fitnessGoalTarget,
            AppGroup.Keys.fitnessGoalCurrent,
            AppGroup.Keys.fitnessGoalType,
            AppGroup.Keys.fitnessGoalSecondaryTarget,
            AppGroup.Keys.fitnessGoalSecondaryCurrent,
            AppGroup.Keys.fitnessGoalSecondaryType,
            AppGroup.Keys.fitnessPrimaryType,
            AppGroup.Keys.stepsBenchmark,
            AppGroup.Keys.workoutsBenchmark,
            AppGroup.Keys.activeMinutesEnabled,
            AppGroup.Keys.activeMinutesBenchmark,
            AppGroup.Keys.activeFitnessDebt,
            AppGroup.Keys.selectedMethod,
            AppGroup.Keys.healthReadsVerified,
            AppGroup.Keys.consequenceTriggeredSessionId,
            AppGroup.Keys.sessionScheduledEnd,
            AppGroup.Keys.sessionStartedAt,
            AppGroup.Keys.sessionActiveTargetSeconds,
            AppGroup.Keys.sessionIsActive,
            AppGroup.Keys.earlyExitRequested,
            // Proposal 2026-09-20-fitness-settle-survives-a-kill: several tests below
            // call confirmEarlyExit() and end the test AT `.fitnessExitDecision`
            // (they are testing the decision-time refresh itself, not a further
            // exit), which now leaves this flag `true` in the real, shared App
            // Group suite. Without clearing it here, that `true` would leak into
            // the next test to call reconcile() from `.idle` — including in other
            // files — and misread as "still mid-decision".
            AppGroup.Keys.fitnessExitDecisionInFlight,
        ] {
            AppGroup.defaults.removeObject(forKey: key)
        }
    }

    // MARK: - Fixtures

    /// Configures a wellbeing member whose goal is `stepsBenchmark` steps and starts
    /// their session, letting the REAL seed path
    /// (`persistFitnessGoalForSessionStart`) write the goal and the starting
    /// progress. Nothing is hand-written into the goal keys — the seed being real is
    /// what makes "the refresh replaced the seed" a claim about production code.
    private func startStepsSession(target: Int, stepsAtStart: Double, wireHealth: Bool = true) {
        AppGroup.defaults.set(TitheMethod.wellbeing.rawValue, forKey: AppGroup.Keys.selectedMethod)
        AppGroup.defaults.set(FitnessGoalType.steps.rawValue, forKey: AppGroup.Keys.fitnessPrimaryType)
        AppGroup.defaults.set(target, forKey: AppGroup.Keys.stepsBenchmark)
        // The earn-back branch refuses to lock behind an unreadable goal (P0-4) and
        // would clear out for THAT reason, masking what these tests are about.
        AppGroup.defaults.set(true, forKey: AppGroup.Keys.healthReadsVerified)

        health.stepsToday = stepsAtStart
        if wireHealth { service.healthKitService = health }

        service.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        XCTAssertEqual(AppGroup.defaults.double(forKey: AppGroup.Keys.fitnessGoalTarget), Double(target),
                       "precondition: the session-start seed must have written the goal these tests are about")
        XCTAssertEqual(AppGroup.defaults.double(forKey: AppGroup.Keys.fitnessGoalCurrent), stepsAtStart,
                       "precondition: the seed writes what the member had done AT START — the stale figure every test below is measured against")
    }

    /// Same, for a member whose chosen metric is "Logged workouts" — the goal type
    /// §4.3 could not reach.
    private func startWorkoutSession(target: Int, workoutsAtStart: Int) {
        AppGroup.defaults.set(TitheMethod.wellbeing.rawValue, forKey: AppGroup.Keys.selectedMethod)
        AppGroup.defaults.set(FitnessGoalType.specificWorkout.rawValue, forKey: AppGroup.Keys.fitnessPrimaryType)
        AppGroup.defaults.set(target, forKey: AppGroup.Keys.workoutsBenchmark)
        AppGroup.defaults.set(true, forKey: AppGroup.Keys.healthReadsVerified)

        health.workoutsToday = workoutsAtStart
        service.healthKitService = health

        service.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        XCTAssertEqual(AppGroup.defaults.string(forKey: AppGroup.Keys.fitnessGoalType),
                       FitnessGoalType.specificWorkout.rawValue,
                       "precondition: the session must actually be running a workout goal, or this file proves nothing about the goal type §4.3 could not reach")
        XCTAssertEqual(AppGroup.defaults.double(forKey: AppGroup.Keys.fitnessGoalCurrent), 0,
                       "precondition, and the defect itself: the seed routes through progress(for:), which reports .specificWorkout as 0 — so this member starts at 0 no matter how many workouts they have logged")
    }

    /// Breaks the session and waits for the one refresh the decision gets.
    ///
    /// Production never awaits this. Tests do, so that "after entering the decision"
    /// is a defined moment rather than a sleep — which is also why the task is held
    /// on the service rather than being fire-and-forget-and-forgotten.
    private func breakSessionAndAwaitRefresh() async {
        service.requestEarlyExit()
        service.confirmEarlyExit()
        XCTAssertEqual(service.phase, .fitnessExitDecision,
                       "precondition: these tests only mean anything from the fitness exit decision screen")
        await service.fitnessProgressRefreshTask?.value
    }

    private func currentInAppGroup() -> Double {
        AppGroup.defaults.double(forKey: AppGroup.Keys.fitnessGoalCurrent)
    }

    private func wellbeingRecords() -> [ConsequenceRecord] {
        ConsequenceStore().loadAll().filter { $0.method == .wellbeing }
    }

    // MARK: - 1. The refresh happens at all

    /// The mechanical claim, with no discharge in sight: entering the decision
    /// replaces the session-start snapshot with what the health service reports NOW.
    ///
    /// The member is still short (9,000 of 10,000) on purpose. A test where the
    /// refreshed value also discharges the obligation would pass for two reasons at
    /// once and could not tell which one broke.
    ///
    /// `fitnessProgressRevision` is asserted because the member has to SEE the new
    /// figure. `FitnessExitDecisionView` reads the App Group directly and
    /// `UserDefaults` publishes nothing SwiftUI observes, so without that bump the
    /// screen keeps rendering a carried figure the decision would not honour — the
    /// exact "shown ≠ acted on" split the invariant forbids.
    func testEnteringTheExitDecisionRefreshesTheProgressPairFromTheHealthService() async {
        startStepsSession(target: 10_000, stepsAtStart: 4_000)

        health.stepsToday = 9_000
        await breakSessionAndAwaitRefresh()

        XCTAssertEqual(currentInAppGroup(), 9_000, accuracy: 0.001,
                       "the decision must be taken against today's total at the decision moment; 4,000 here means the member is still being judged on the snapshot taken when the session began")
        XCTAssertGreaterThan(service.fitnessProgressRevision, 0,
                             "the screen reads the App Group directly and cannot observe UserDefaults — without this bump it renders the stale pair while the decision uses the fresh one, which is the one thing the invariant forbids")
    }

    // MARK: - 2. The §4.3 closure, earn-back branch

    /// THE PROOF. A member whose goal is one logged workout, who has logged it,
    /// chooses "Move to unlock now" — and gets an unlock.
    ///
    /// Before the refresh routed `workoutsCompletedToday()` into the App Group, this
    /// member's current was 0 forever: every writer went through `progress(for:)`,
    /// which reports `.specificWorkout` as 0 by design. `isFullyMet` was therefore
    /// false, §4.3's guard never fired, and the member was re-blocked and entered
    /// `.fitnessConsequenceActive` — where `startGoalPolling` runs no immediate tick,
    /// so the first evaluation is 30 seconds out and its opening
    /// `persist(primaryCurrent: 0, …)` zeroes the shield's progress. They met their
    /// goal, chose the option named for unlocking, and watched their apps go back
    /// behind a shield reading zero.
    ///
    /// `reapplyCallCount` is the assertion that matters — the phase alone would let a
    /// fix that moved the label without moving the shield call pass.
    func testAnAlreadyLoggedWorkoutGoalUnlocksInsteadOfRelocking() async {
        startWorkoutSession(target: 1, workoutsAtStart: 1)
        let clearsBefore = shields.clearCallCount

        await breakSessionAndAwaitRefresh()

        XCTAssertEqual(currentInAppGroup(), 1, accuracy: 0.001,
                       "the workout count has to REACH the App Group pair — this is the routing §4.3's review found missing, and every assertion below is downstream of it")

        service.chooseFitnessEarnBack()

        XCTAssertEqual(service.phase, .earlyExit,
                       "the workout is logged, so there is nothing left to earn back and no window to enter")
        XCTAssertEqual(shields.reapplyCallCount, 0,
                       "re-blocking a member who already completed their workout is the harm §4.3 closed for every other metric — the polling loop's first tick is 30 seconds out, so they lose their apps for that whole window before anything notices")
        XCTAssertEqual(shields.startMonitoringCallCount, 0,
                       "a DeviceActivity schedule outlives the process; starting one for a window that should never have opened can re-assert shields after the member has left the app")
        XCTAssertGreaterThan(shields.clearCallCount, clearsBefore,
                             "spec §4.3: their apps unlock")
    }

    // MARK: - 3. The §4.3 closure, carry-forward branch

    /// The same member on the other branch. `chooseFitnessDebt` had been minting a
    /// debt for the FULL workout target against a current of 0 — a member who had
    /// done the thing, held to it again for two more days.
    func testAnAlreadyLoggedWorkoutGoalMintsNoDebt() async {
        startWorkoutSession(target: 1, workoutsAtStart: 1)

        await breakSessionAndAwaitRefresh()
        service.chooseFitnessDebt()

        XCTAssertEqual(service.phase, .earlyExit,
                       "nothing to discharge means a plain early exit")
        XCTAssertNil(FitnessDebtManager.loadStoredDebt(),
                     "the workout is logged — a debt here re-targets a member who already delivered the value, for the next two days, over a gap of zero")
        XCTAssertEqual(wellbeingRecords().count, 0,
                       "no obligation was incurred, so nothing may enter the consequence ledger")
        XCTAssertEqual(store.recordedSessions.count, 1,
                       "the member did break the session — discharging the obligation must not also erase the record of the break")
    }

    // MARK: - 4. Crossing the goal mid-session

    /// The staleness half of §4.2, on a numeric metric. The member started at 4,000
    /// steps and walked past 10,000 while the session ran. Judged on the seed they
    /// would carry a 6,000 gap — 3,000/day for two days — for a goal they have
    /// already hit.
    func testAMemberWhoCrossedTheGoalMidSessionDischarges() async {
        startStepsSession(target: 10_000, stepsAtStart: 4_000)

        health.stepsToday = 12_000
        await breakSessionAndAwaitRefresh()
        service.chooseFitnessDebt()

        XCTAssertNil(FitnessDebtManager.loadStoredDebt(),
                     "the member is past 10,000 steps right now; a debt here holds them to a shortfall that stopped existing during the session — judged against the moment they started rather than the moment they decided")
        XCTAssertEqual(service.phase, .earlyExit,
                       "nothing to discharge means a plain early exit")
        XCTAssertEqual(wellbeingRecords().count, 0,
                       "no obligation was incurred, so nothing may enter the consequence ledger")
    }

    // MARK: - 5. Failure direction: no service

    /// With no health service wired there is nothing to refresh FROM, and the rule is
    /// that the previous values stand rather than being replaced by a guess. Zero is
    /// a guess: it would inflate the carried gap to the whole goal, which is the
    /// audit-P1 harm the session-start seed was added to fix.
    ///
    /// The exact retained figure is asserted, not merely "still locked" — a refresh
    /// that wrote 0 would still lock, and would still be wrong.
    func testWithNoHealthServiceTheStaleFigureIsKeptAndTheMemberStaysLocked() async {
        startStepsSession(target: 10_000, stepsAtStart: 0, wireHealth: false)
        AppGroup.defaults.set(4_000, forKey: AppGroup.Keys.fitnessGoalCurrent)

        await breakSessionAndAwaitRefresh()

        XCTAssertEqual(currentInAppGroup(), 4_000, accuracy: 0.001,
                       "no service means no fresh reading, and a refresh that cannot read must leave the pair alone — writing 0 over a good figure carries the member's own steps forward as debt")

        service.chooseFitnessEarnBack()

        guard case .fitnessConsequenceActive = service.phase else {
            XCTFail("a member 6,000 steps short must still enter the earn-back window they chose; a refresh failure must never resolve as 'nothing owed'. got \(service.phase)")
            return
        }
        XCTAssertGreaterThan(shields.reapplyCallCount, 0,
                             "the earn-back is enforced by shields — a window with no blocking is not a consequence")
    }

    // MARK: - 6. Failure direction: reads unverified

    /// The sharper half of the same rule, and the reason the guard is a guard rather
    /// than a comment. The service is wired and reports 12,000 steps — enough to
    /// discharge — but HealthKit read access is on record as DENIED, so that number
    /// is not evidence of anything. An unverified service's totals are zeros dressed
    /// as data (audit P0-4), so the refresh declines to write at all.
    ///
    /// The member is therefore held to the 4,000 they were seeded with, and carries
    /// the real gap. Under-discharge, never false discharge — with the mock's 12,000
    /// there to make the failure visible if the guard is removed.
    func testWithUnverifiedReadsTheStaleFigureIsKeptEvenThoughTheServiceWouldDischarge() async {
        startStepsSession(target: 10_000, stepsAtStart: 4_000)
        AppGroup.defaults.set(false, forKey: AppGroup.Keys.healthReadsVerified)
        health.stepsToday = 12_000

        await breakSessionAndAwaitRefresh()

        XCTAssertEqual(currentInAppGroup(), 4_000, accuracy: 0.001,
                       "a service that cannot prove it can read must not be believed when it says the goal is met — accepting 12,000 here discharges a real obligation on the strength of a number HealthKit never confirmed")

        service.chooseFitnessDebt()

        guard let debt = FitnessDebtManager.loadStoredDebt() else {
            XCTFail("the member is 6,000 short on the only figure we can trust; clearing out here turns an unreadable HealthKit into a free exit")
            return
        }
        XCTAssertEqual(debt.carriedDailyGap, 3_000, accuracy: 0.001,
                       "the gap must come from the retained 4,000, not from the unverified 12,000 — 6,000 over a 2-day window is 3,000/day")
    }

    // MARK: - 7. Control: a refresh that lands short still carries

    /// Without this, "refresh to any large number" passes tests 1 through 4 and
    /// deletes the feature: every carry-forward becomes a free exit.
    ///
    /// It also pins the direction the other tests cannot. The member walked from
    /// 4,000 to 7,000 during the session — the refresh must MOVE the figure (the seed
    /// would give a 6,000 gap, i.e. 3,000/day) and must move it to the truth
    /// (7,000 → a 3,000 gap → 1,500/day, spec §4.1's worked example). Only the
    /// correct fresh value produces 1,500.
    func testAMemberStillShortAfterTheRefreshCarriesTheRefreshedGap() async {
        startStepsSession(target: 10_000, stepsAtStart: 4_000)

        health.stepsToday = 7_000
        await breakSessionAndAwaitRefresh()

        XCTAssertEqual(currentInAppGroup(), 7_000, accuracy: 0.001,
                       "the refreshed figure is the member's real total, not a value that happens to satisfy the goal")

        service.chooseFitnessDebt()

        guard let debt = FitnessDebtManager.loadStoredDebt() else {
            XCTFail("a 3,000-step gap is a real obligation and must be persisted; clearing out here has turned every carry-forward into a free exit")
            return
        }
        XCTAssertEqual(debt.carriedDailyGap, 1_500, accuracy: 0.001,
                       "spec §4.1's worked example, computed from the REFRESHED progress: a 3,000 gap over a 2-day window is 1,500/day. 3,000/day would mean the debt was minted from the session-start seed")
        XCTAssertEqual(wellbeingRecords().count, 1,
                       "the debt IS the consequence — it must reach the ledger")
    }

    // MARK: - 8. A superseded refresh reads, but does not write

    /// `startFitnessProgressRefreshForDecision` cancels its predecessor, and that
    /// cancel does NOT stop the work: `refreshAll()` neither throws nor observes
    /// cancellation, so a superseded refresh runs its HealthKit round trip to
    /// completion regardless. The guarantee is enforced at the single write point and
    /// nowhere else — a cancelled refresh may still read, but may not write the pair
    /// or bump the revision.
    ///
    /// This test IS the probe that found the claim inert. Before `!Task.isCancelled`
    /// joined the guard, a task cancelled before it even started ran through and wrote
    /// 9,999. The reachable shape is break → decision → "Continue session" → break
    /// again inside one round trip: two live refreshes, both admitted by the phase
    /// check, because that check tests which PHASE, not which DECISION.
    ///
    /// Harm is bounded within a session — day totals only climb, so a stale writer
    /// errs toward holding the member to their goal — but not across a metric-type
    /// change in Settings, where the predecessor writes the OLD metric's value under
    /// the NEW goal type. That is the case this closes.
    ///
    /// Cancelling before the first suspension is deliberate: it is the strictest form
    /// of the scenario, and the one the inert version demonstrably let through.
    func testASupersededRefreshMayReadButMayNotWrite() async {
        startStepsSession(target: 10_000, stepsAtStart: 4_000)

        service.requestEarlyExit()
        service.confirmEarlyExit()
        XCTAssertEqual(service.phase, .fitnessExitDecision,
                       "precondition: the refresh only runs from the decision screen")
        guard let task = service.fitnessProgressRefreshTask else {
            XCTFail("precondition: entering the decision must have started a refresh to supersede")
            return
        }
        let revisionBefore = service.fitnessProgressRevision

        task.cancel()
        health.stepsToday = 9_999
        await task.value

        XCTAssertEqual(currentInAppGroup(), 4_000, accuracy: 0.001,
                       "a superseded refresh must not land its read — 9,999 here means the loser of two concurrent refreshes still wrote the pair, which across a metric-type change writes the old metric's value under the new goal type")
        XCTAssertEqual(service.fitnessProgressRevision, revisionBefore,
                       "and it must not tell the decision screen to re-render for a write it was not allowed to make")
    }
}
