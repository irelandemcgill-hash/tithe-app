import XCTest
@testable import Tithe

/// SEAM: "the member already met their goal" → what the two fitness exit branches
/// (`SessionService.chooseFitnessDebt` / `chooseFitnessEarnBack`) do about it.
///
/// Spec §4.3: *"If a member has already hit their daily goal before breaking a
/// session, there is nothing to discharge and their apps unlock."*
///
/// This is the second time this line has been closed. An earlier P1 fix added the
/// `target > 0` guard to `chooseFitnessDebt` because a member with no goal keys on
/// record was handed "Carried forward: 0 steps per day" — recorded then as "not a
/// consequence, just a confusing line." §4.1 then made the carried figure the GAP
/// rather than the whole goal repeated, and that re-opened the identical line
/// through a different door: a member who had already met their goal now had a real
/// target, a zero gap, and the same empty debt. Two arithmetic routes, one wrong
/// outcome — so the guard added here is on the concept ("is there anything to
/// discharge?"), sharing one predicate with the sibling branch rather than sitting
/// beside the target guard as a second special case.
///
/// The sibling branch was worse and previously unpinned. `chooseFitnessEarnBack`
/// re-blocked the apps of a member who had ALREADY met every goal and entered
/// `.fitnessConsequenceActive`. `FitnessConsequenceService.startGoalPolling` runs no
/// immediate tick — its Combine timer first fires at +30s — and its opening
/// `goal.persist(primaryCurrent: 0, secondaryCurrent: 0)` zeroes the App Group
/// progress the shield extension renders. So the member met their goal, chose the
/// option labelled "Move to unlock now", and got their apps taken away again behind
/// a shield reading zero.
///
/// WHAT THIS DOES NOT COVER, stated plainly:
///
///   • It does not prove the progress figure is CURRENT. These tests write the App
///     Group values directly and therefore say nothing about where they came from.
///     That figure is made fresh by `refreshFitnessProgressForDecision` on entry to
///     the decision (spec §4.2), and `FitnessProgressFreshnessSeamTests` is where
///     that is pinned — including what happens when the refresh does not land.
///   • Nothing here tests a `.specificWorkout` goal, and these tests would still
///     pass if the workout routing were removed, because they write
///     `fitnessGoalCurrent` by hand and never ask where a workout member's count
///     comes from. The predicate itself has never cared about the metric type. What
///     used to make §4.3 inapplicable to workout goals — every writer of
///     `fitnessGoalCurrent` routing through `progress(for:)`, which reports
///     `.specificWorkout` as 0 by design — was closed by §4.2's refresh, and the
///     proof lives in `FitnessProgressFreshnessSeamTests`, not here.
///   • What `FitnessExitDecisionView` PRESENTS is covered only as far as a unit test
///     can reach. Founder ruling R1 (2026-08-09) stopped that screen offering "Carry
///     the gap forward" to an already-met member — a choice that resolved to nothing
///     happening — and gave them an acknowledgment and one action instead. Tests 7
///     and 8 pin the predicate → state mapping (`FitnessExitDecisionView.exitState`),
///     which is the seam the screen switches on. They do NOT construct the view or
///     assert that it renders one branch rather than the other: that needs a
///     view-hosting harness this suite does not have, so the render itself is
///     verified by review.
///   • It does not prove the member's apps are physically unblocked, only that
///     `clearShields()` was called and that the earn-back branch did not reapply.
///     Whether ManagedSettings honours that is out of reach of a unit test.
///   • Test 3 asserts a compound debt is CARRIED when the secondary is unmet. The
///     copy that renders it — which read "0 steps + 10 minutes per day" and now skips
///     the zero component — is pinned in `FitnessExitDecisionCopyTests`, not here.
@MainActor
final class AlreadyMetGoalSeamTests: XCTestCase {

    private var store: MockSessionStore!
    private var notifications: MockNotificationService!
    private var shields: MockShieldEnforcement!
    private var service: SessionService!

    override func setUp() {
        super.setUp()
        clearKeys()
        ConsequenceStore().clear()
        store = MockSessionStore()
        notifications = MockNotificationService()
        shields = MockShieldEnforcement()
        service = SessionService(store: store,
                                 notificationService: notifications,
                                 shieldService: shields)
    }

    override func tearDown() {
        clearKeys()
        ConsequenceStore().clear()
        service = nil
        store = nil
        notifications = nil
        shields = nil
        super.tearDown()
    }

    /// `SessionService`, `FitnessDebtManager` and `ConsequenceStore` all read the
    /// REAL App Group rather than an injected suite, so every key touched on these
    /// paths has to be purged around each test or a neighbouring suite decides the
    /// outcome. `selectedMethod` picks the wellbeing branch of `confirmEarlyExit`;
    /// `healthReadsVerified` is the P0-4 guard that `chooseFitnessEarnBack` consults
    /// before ours; `activeFitnessDebt` is what test 1 asserts stays absent, so a
    /// leftover from another suite would make it pass for the wrong reason.
    private func clearKeys() {
        for key in [
            AppGroup.Keys.fitnessGoalTarget,
            AppGroup.Keys.fitnessGoalCurrent,
            AppGroup.Keys.fitnessGoalType,
            AppGroup.Keys.fitnessGoalSecondaryTarget,
            AppGroup.Keys.fitnessGoalSecondaryCurrent,
            AppGroup.Keys.fitnessGoalSecondaryType,
            AppGroup.Keys.activeFitnessDebt,
            AppGroup.Keys.selectedMethod,
            AppGroup.Keys.healthReadsVerified,
            AppGroup.Keys.consequenceTriggeredSessionId,
            AppGroup.Keys.sessionScheduledEnd,
            AppGroup.Keys.sessionStartedAt,
            AppGroup.Keys.sessionActiveTargetSeconds,
            AppGroup.Keys.sessionIsActive,
            AppGroup.Keys.earlyExitRequested,
        ] {
            AppGroup.defaults.removeObject(forKey: key)
        }
    }

    /// Drives the real state machine to the fitness exit decision screen, then writes
    /// the goal figures.
    ///
    /// Order matters and is not cosmetic: `startSessionWithoutShields` calls
    /// `persistFitnessGoalForSessionStart()`, which overwrites the primary keys from
    /// onboarding floors and CLEARS the secondary keys. Goal values written before
    /// this call would be silently replaced, and every test below would run against
    /// a floor goal with zero progress — i.e. never already-met.
    private func reachExitDecision(target: Double,
                                   current: Double,
                                   secondaryTarget: Double? = nil,
                                   secondaryCurrent: Double? = nil) {
        AppGroup.defaults.set(TitheMethod.wellbeing.rawValue, forKey: AppGroup.Keys.selectedMethod)
        // The earn-back branch refuses to lock behind an unreadable goal (P0-4) and
        // would clear out for THAT reason, masking what these tests are about.
        AppGroup.defaults.set(true, forKey: AppGroup.Keys.healthReadsVerified)

        service.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        service.requestEarlyExit()
        service.confirmEarlyExit()
        XCTAssertEqual(service.phase, .fitnessExitDecision,
                       "precondition: these tests only mean anything from the fitness exit decision screen")

        AppGroup.defaults.set(target, forKey: AppGroup.Keys.fitnessGoalTarget)
        AppGroup.defaults.set(current, forKey: AppGroup.Keys.fitnessGoalCurrent)
        AppGroup.defaults.set(FitnessGoalType.steps.rawValue, forKey: AppGroup.Keys.fitnessGoalType)
        if let secondaryTarget, let secondaryCurrent {
            AppGroup.defaults.set(secondaryTarget, forKey: AppGroup.Keys.fitnessGoalSecondaryTarget)
            AppGroup.defaults.set(secondaryCurrent, forKey: AppGroup.Keys.fitnessGoalSecondaryCurrent)
            AppGroup.defaults.set(FitnessGoalType.exerciseMinutes.rawValue,
                                  forKey: AppGroup.Keys.fitnessGoalSecondaryType)
        }
    }

    private func wellbeingRecords() -> [ConsequenceRecord] {
        ConsequenceStore().loadAll().filter { $0.method == .wellbeing }
    }

    // MARK: - 1. Nothing to discharge → a plain early exit

    /// The §4.3 rule on the carry-forward branch. A member past their goal has no
    /// gap, and §4.1 made the gap the whole obligation — so there is nothing to
    /// carry and nothing to record.
    ///
    /// Four assertions because the phase alone would not show the harm. A debt left
    /// in the App Group re-targets the member for two days; a `.pending` wellbeing
    /// record puts a consequence they never owed into the ledger §4.5 is meant to
    /// total; and shields left up would keep their apps blocked after an exit the
    /// spec says unlocks them. The session record is asserted PRESENT — the member
    /// really did break the session, and discharging the obligation must not also
    /// erase the fact.
    func testAnAlreadyMetGoalMintsNoDebtAndClearsOut() {
        reachExitDecision(target: 10_000, current: 12_000)
        let clearsBefore = shields.clearCallCount

        service.chooseFitnessDebt()

        XCTAssertEqual(service.phase, .earlyExit,
                       "nothing to discharge means a plain early exit — the same terminal the no-goal guard beside it already produces")
        XCTAssertNil(FitnessDebtManager.loadStoredDebt(),
                     "a member who already met their goal owes nothing; a persisted debt here re-targets them for the next two days over a gap of zero")
        XCTAssertEqual(wellbeingRecords().count, 0,
                       "no obligation was incurred, so nothing may enter the consequence ledger — a 0-per-day pending record is the confusing line the earlier P1 fix removed, minted through a different door")
        XCTAssertGreaterThan(shields.clearCallCount, clearsBefore,
                             "spec §4.3 says their apps unlock; leaving shields up after the exit is the one outcome the rule forbids outright")
        XCTAssertEqual(store.recordedSessions.count, 1,
                       "the member did break the session — discharging the obligation must not also erase the record of the break")
    }

    // MARK: - 2. Control: an unmet goal is untouched

    /// Without this, "always clear out" passes tests 1 and 3's clear-out halves and
    /// destroys the feature: every carry-forward would silently become a free exit.
    ///
    /// The spec's worked example, so the figure is checked absolutely rather than
    /// just for non-emptiness — a debt minted at the wrong rate would satisfy a
    /// mere `XCTAssertNotNil`.
    func testAnUnmetGoalStillCarriesForward() {
        reachExitDecision(target: 10_000, current: 7_000)

        service.chooseFitnessDebt()

        XCTAssertEqual(service.phase, .earlyExit,
                       "carrying forward still ends the session — the phase is the same on both sides, which is exactly why the phase alone cannot be the test")
        guard let debt = FitnessDebtManager.loadStoredDebt() else {
            XCTFail("a 3,000-step gap is a real obligation and must be persisted; a guard that clears out here has turned every carry-forward into a free exit")
            return
        }
        XCTAssertEqual(debt.carriedDailyGap, 1_500, accuracy: 0.001,
                       "spec §4.1's worked example: a 3,000 gap over a 2-day window is 1,500/day")
        XCTAssertEqual(wellbeingRecords().count, 1,
                       "the debt IS the consequence — it must reach the ledger")
        XCTAssertEqual(wellbeingRecords().first?.amountOrGoal ?? -1, 1_500, accuracy: 0.001,
                       "the ledger must record the figure the member will actually be held to, not the original goal")
    }

    // MARK: - 3. Compound: "met" means every goal, not the primary

    /// The subtle case. A compound member met their steps but not their active
    /// minutes, so something DOES remain to discharge. A guard that asked only about
    /// the primary metric would clear them out and forgive a real 20-minute
    /// obligation — quietly, with no record anywhere that it happened.
    ///
    /// This is why the predicate is `FitnessRingProgress.isFullyMet` (compound AND)
    /// rather than a fresh comparison written at the guard.
    func testACompoundGoalWithItsSecondaryUnmetStillCarries() {
        reachExitDecision(target: 10_000, current: 12_000, secondaryTarget: 30, secondaryCurrent: 10)

        service.chooseFitnessDebt()

        guard let debt = FitnessDebtManager.loadStoredDebt() else {
            XCTFail("the secondary metric is 20 minutes short — something remains to discharge, so the debt must be minted; clearing out here forgives an obligation the member committed to")
            return
        }
        XCTAssertEqual(debt.secondaryCarriedDailyGap ?? -1, 10, accuracy: 0.001,
                       "a 20-minute gap over a 2-day window is 10/day — the metric that is actually outstanding")
        XCTAssertEqual(debt.carriedDailyGap, 0, accuracy: 0.001,
                       "the primary WAS met, so it contributes nothing; the carry exists solely because of the secondary")
        XCTAssertEqual(service.phase, .earlyExit,
                       "carrying forward ends the session either way")
    }

    // MARK: - 4. The sibling branch must not re-lock

    /// `chooseFitnessEarnBack` is the other half of the same decision, and locking
    /// someone behind a goal they have already satisfied is worse than handing them
    /// an empty debt: it takes their apps away.
    ///
    /// `reapplyCallCount` is the assertion that matters. The phase alone is not
    /// enough — `.fitnessConsequenceActive` with shields already reapplied is
    /// precisely the 30-second relock this closes, and a fix that set the phase
    /// without moving the shield call would leave the harm intact.
    func testEarnBackWithEveryGoalMetDoesNotRelockTheApps() {
        reachExitDecision(target: 10_000, current: 12_000)
        let clearsBefore = shields.clearCallCount

        service.chooseFitnessEarnBack()

        XCTAssertEqual(service.phase, .earlyExit,
                       "there is nothing left to earn back, so there is no earn-back window to enter")
        XCTAssertEqual(shields.reapplyCallCount, 0,
                       "re-blocking a member who already met every goal is the harm — the polling loop's first tick is 30 seconds out, so they lose their apps for that whole window before anything notices")
        XCTAssertEqual(shields.startMonitoringCallCount, 0,
                       "a DeviceActivity schedule outlives the process; starting one for a window that should never have opened can re-assert shields after the member has left the app")
        XCTAssertGreaterThan(shields.clearCallCount, clearsBefore,
                             "spec §4.3: their apps unlock")
    }

    // MARK: - 5. Control: the earn-back lock still works

    /// Test 4's control, in the same file, for the same reason test 2 exists. A
    /// `chooseFitnessEarnBack` that cleared out unconditionally would satisfy test 4
    /// while deleting the primary wellbeing path — "Move to unlock now" would become
    /// a free exit for everyone.
    func testEarnBackWithAnUnmetGoalStillLocks() {
        reachExitDecision(target: 10_000, current: 7_000)

        service.chooseFitnessEarnBack()

        guard case .fitnessConsequenceActive = service.phase else {
            XCTFail("a member 3,000 steps short must enter the earn-back window; got \(service.phase)")
            return
        }
        XCTAssertGreaterThan(shields.reapplyCallCount, 0,
                             "the earn-back is enforced by shields — a window with no blocking is not a consequence")
    }

    // MARK: - 6. An absent target is not a discharged obligation

    /// Pins the predicate's `guard target > 0 else { return false }`, which until this
    /// test was asserted only by a comment. A reviewer mutated that `false` to `true`
    /// and the entire suite still passed.
    ///
    /// It matters most here. `chooseFitnessDebt` has its own `target > 0` guard ahead
    /// of the predicate, so the branch is redundant on that path — but on the
    /// earn-back path this is the ONLY thing that reads `fitnessGoalTarget`
    /// (`CompoundFitnessGoal.fromOnboarding()` consults the onboarding benchmark keys
    /// and their floors, never this one). Flip it and a member with no target on
    /// record is handed a free exit instead of the lock they chose.
    ///
    /// `current` is left at a HIGH value on purpose. With the target key absent,
    /// `FitnessRingProgress` treats a zero target as vacuously met — so this test
    /// fails both against the `return true` mutant AND against deleting the guard
    /// outright. A zero `current` here would mask the second case.
    func testAnAbsentTargetStillLocksRatherThanCountingAsDischarged() {
        reachExitDecision(target: 10_000, current: 12_000)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.fitnessGoalTarget)

        service.chooseFitnessEarnBack()

        guard case .fitnessConsequenceActive = service.phase else {
            XCTFail("no target on record is a missing goal, not a met one — it must not buy the member a free exit from the earn-back they chose; got \(service.phase)")
            return
        }
        XCTAssertGreaterThan(shields.reapplyCallCount, 0,
                             "an absent target must still produce a real lock; treating 'nothing recorded' as 'nothing owed' unlocks every blocked app for free")
    }

    // MARK: - 7. The screen switches on the same predicate the buttons do

    /// Founder ruling R1 (2026-08-09). The harm this closes is not a crash: it is a
    /// member being offered "Move to unlock now" and "Carry the gap forward" when both
    /// resolve to the identical clear-out, with the second card subtitled with a
    /// figure they do not owe.
    ///
    /// The assertion that matters is the LAST one. A screen that computed its own
    /// "is anything met?" could drift from the branches behind its buttons in either
    /// direction — offering a dead choice, or hiding a live one — so the test pins
    /// that the state and the branch agree about one member, rather than pinning the
    /// state alone.
    func testTheExitScreenShowsTheDischargedStateWhenNothingIsOwed() {
        reachExitDecision(target: 10_000, current: 12_000)
        let p = SessionService.fitnessProgressSnapshot(AppGroup.defaults)

        let state = FitnessExitDecisionView.exitState(
            target: p.target, current: p.current,
            secondaryTarget: p.secondaryTarget, secondaryCurrent: p.secondaryCurrent
        )

        XCTAssertEqual(state, .discharged,
                       "a member past their goal has nothing to decide between — R1 replaces the two cards with one acknowledgment")

        service.chooseFitnessDebt()
        XCTAssertNil(FitnessDebtManager.loadStoredDebt(),
                     "the state and the branch must agree about the same member: the screen says nothing is owed, so the branch behind its button must mint nothing")
    }

    // MARK: - 8. Control: an outstanding gap still gets the decision

    /// Test 7's control. Without it, `exitState` returning `.discharged`
    /// unconditionally passes test 7 and deletes the decision screen for everyone —
    /// every fitness early exit would become a free unlock with no card to tap.
    ///
    /// The compound case is included because it is the one that separates a real
    /// predicate from a primary-only comparison: steps met, minutes short, something
    /// still outstanding.
    ///
    /// Both halves read the App Group through `SessionService.fitnessProgressSnapshot`
    /// rather than passing figures straight in — the snapshot's own `hasSecondary`
    /// rule (a secondary target counts only when a secondary metric TYPE is on
    /// record) is part of what the screen has to inherit, and a test that bypassed it
    /// would pass while the screen invented an obligation from a stale target.
    func testAnOutstandingGapStillGetsTheDecisionScreen() {
        reachExitDecision(target: 10_000, current: 7_000)
        let single = SessionService.fitnessProgressSnapshot(AppGroup.defaults)
        XCTAssertEqual(
            FitnessExitDecisionView.exitState(
                target: single.target, current: single.current,
                secondaryTarget: single.secondaryTarget, secondaryCurrent: single.secondaryCurrent
            ),
            .decision,
            "a 3,000-step gap is a real obligation; the member must still be given the choice about how to discharge it"
        )

        // Same member, primary now met, a compound secondary still short. Written
        // directly: `exitState` is pure over the snapshot, and re-driving the state
        // machine would be testing `startSessionWithoutShields`, not this.
        AppGroup.defaults.set(12_000.0, forKey: AppGroup.Keys.fitnessGoalCurrent)
        AppGroup.defaults.set(30.0, forKey: AppGroup.Keys.fitnessGoalSecondaryTarget)
        AppGroup.defaults.set(10.0, forKey: AppGroup.Keys.fitnessGoalSecondaryCurrent)
        AppGroup.defaults.set(FitnessGoalType.exerciseMinutes.rawValue,
                              forKey: AppGroup.Keys.fitnessGoalSecondaryType)
        let compound = SessionService.fitnessProgressSnapshot(AppGroup.defaults)
        XCTAssertEqual(
            FitnessExitDecisionView.exitState(
                target: compound.target, current: compound.current,
                secondaryTarget: compound.secondaryTarget, secondaryCurrent: compound.secondaryCurrent
            ),
            .decision,
            "the primary was met and the secondary is 20 minutes short — a screen that asked only about the primary would tell this member nothing is owed while the branch behind it mints a real debt"
        )
    }
}
