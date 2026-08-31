import XCTest
@testable import Tithe

final class OnboardingStoreTests: XCTestCase {

    var store: OnboardingStore!

    // MARK: - Setup / Teardown

    override func setUp() {
        super.setUp()
        store = OnboardingStore()
        store.clear()
    }

    override func tearDown() {
        store.clear()
        store = nil
        super.tearDown()
    }

    // MARK: - isOnboardingComplete

    func test_saveLoad_isOnboardingComplete_true() {
        store.saveIsOnboardingComplete(true)
        XCTAssertTrue(store.loadIsOnboardingComplete())
    }

    func test_saveLoad_isOnboardingComplete_false() {
        store.saveIsOnboardingComplete(true)
        store.saveIsOnboardingComplete(false)
        XCTAssertFalse(store.loadIsOnboardingComplete())
    }

    func test_loadIsOnboardingComplete_emptyStore_returnsFalse() {
        XCTAssertFalse(store.loadIsOnboardingComplete())
    }

    // MARK: - selectedMethod

    func test_saveLoad_selectedMethod_future() {
        store.saveSelectedMethod(.future)
        XCTAssertEqual(store.loadSelectedMethod(), .future)
    }

    func test_saveLoad_selectedMethod_cause() {
        store.saveSelectedMethod(.cause)
        XCTAssertEqual(store.loadSelectedMethod(), .cause)
    }

    func test_saveLoad_selectedMethod_wellbeing() {
        store.saveSelectedMethod(.wellbeing)
        XCTAssertEqual(store.loadSelectedMethod(), .wellbeing)
    }

    func test_loadSelectedMethod_emptyStore_returnsNil() {
        XCTAssertNil(store.loadSelectedMethod())
    }

    func test_saveSelectedMethod_nil_removesValue() {
        store.saveSelectedMethod(.future)
        store.saveSelectedMethod(nil)
        XCTAssertNil(store.loadSelectedMethod())
    }

    // MARK: - titheAmount

    func test_saveLoad_titheAmount() {
        store.saveTitheAmount(10.0)
        XCTAssertEqual(store.loadTitheAmount(), 10.0)
    }

    func test_saveLoad_titheAmount_fractional() {
        // Above TitheAmountPolicy.floor so the round-trip isn't clamped —
        // sub-floor clamping has its own test in ProtectedDataGuardTests.
        store.saveTitheAmount(17.5)
        XCTAssertEqual(store.loadTitheAmount() ?? 0.0, 17.5, accuracy: 0.001)
    }

    func test_loadTitheAmount_emptyStore_returnsNil() {
        XCTAssertNil(store.loadTitheAmount())
    }

    // MARK: - TitheAmountPolicy — F2a cap pin

    /// Founder ruling F2a (re-ruled 2026-08-13): the cap is $200.
    ///
    /// THIS IS A CLIENT-ONLY CAP. There is deliberately no server ceiling to
    /// pin it against. The original F2a ruling required the backend's
    /// `MAX_TRANSFER_AMOUNT` to move in the same commit, but that symbol —
    /// and the entire Dwolla money rail it guarded — was deleted on
    /// 2026-08-06 (`7c93a00`). No callable accepts an amount as a parameter
    /// today; the one server surface that reads an amount at all —
    /// `onConsequenceRecord` (backend/functions/index.js:694-718) — validates
    /// only positivity and feeds community stats, gating no money. So there
    /// is no server-side CEILING this test could compare against, and a pin
    /// that named one would assert something false.
    ///
    /// When the verified self-transfer rail (plan D1, Decisions #23-#27)
    /// lands, its $200 ceiling becomes a landing requirement, and this test
    /// should be upgraded into a genuine two-file invariant naming the server
    /// file and line. Until then the honest statement is: nothing outside
    /// this process enforces the ceiling.
    func test_titheAmountPolicy_capIsTwoHundred_withNoServerMirrorToday() {
        XCTAssertEqual(TitheAmountPolicy.cap, 200, accuracy: 0.001)
        XCTAssertEqual(TitheAmountPolicy.floor, 10, accuracy: 0.001)
    }

    /// The single clamp both amount surfaces route through — the onboarding
    /// dial via `OnboardingStore`, and the schedule editor's free-typed field.
    ///
    /// $200 must be ADMITTED: before F2a the schedule editor carried its own
    /// `min(max(v, 1), 100)` literal that would have silently truncated it.
    /// $9 must be RAISED to the $10 floor: that same literal used a floor of
    /// $1, so a free-typed $9 stake used to persist below the product floor.
    func test_titheAmountPolicy_clamp_admitsTwoHundred_andRaisesNineToFloor() {
        XCTAssertEqual(TitheAmountPolicy.clamp(200), 200, accuracy: 0.001)
        XCTAssertEqual(TitheAmountPolicy.clamp(150), 150, accuracy: 0.001)
        XCTAssertEqual(TitheAmountPolicy.clamp(201), 200, accuracy: 0.001)

        // The schedule editor's old $1 floor is gone.
        XCTAssertEqual(TitheAmountPolicy.clamp(9), 10, accuracy: 0.001)
        XCTAssertEqual(TitheAmountPolicy.clamp(1), 10, accuracy: 0.001)
    }

    /// The schedule editor's INPUT clamp, pinned separately from the policy so
    /// that re-hardcoding a literal inside `clampTypedAmount` fails here even
    /// while `TitheAmountPolicy.clamp` stays correct.
    ///
    /// LIMIT, stated plainly: this pins the named helper, not the field
    /// binding that calls it. A literal written back inline in the view body,
    /// bypassing the helper entirely, would not be caught — testing a SwiftUI
    /// binding needs a view model this screen does not have. The ship-check
    /// grep guard covers that residual hole.
    ///
    /// A typed $9 becoming $10 is a REAL BEHAVIOR CHANGE: the editor's
    /// previous floor was $1, so a typed $9 stake used to persist below the
    /// product floor that every other surface enforces. It applies to input
    /// only — see the prefill test below.
    func test_scheduleEditor_typedAmount_admitsTwoHundred_raisesNineToFloor() {
        XCTAssertEqual(ScheduleEditorView.clampTypedAmount(200), 200, accuracy: 0.001)
        XCTAssertEqual(ScheduleEditorView.clampTypedAmount(250), 200, accuracy: 0.001)
        XCTAssertEqual(ScheduleEditorView.clampTypedAmount(9), 10, accuracy: 0.001)

        // The retired literal was min(max(v, 1), 100) — both of its bounds are
        // gone, and both directions are pinned here.
        XCTAssertEqual(ScheduleEditorView.clampTypedAmount(1), 10, accuracy: 0.001)
        XCTAssertEqual(ScheduleEditorView.clampTypedAmount(101), 101, accuracy: 0.001)
    }

    /// LOAD IS NOT CONSENT (F2a review, Critical). Opening an existing
    /// schedule — even to change only its start time — must not rewrite a
    /// stake the member chose under an older policy.
    ///
    /// A stored $5 is typeable on any build before F2a, when the editor's
    /// floor was $1 (`ScheduleServiceTests` registers exactly such a
    /// schedule). Routing prefill through the full clamp would silently
    /// promote it to $10 on the next save of ANY field.
    ///
    /// A stored 0 is worse in kind: `FocusSchedule.init` defaults
    /// `redirectAmount = 0`, and both `HomeView:480` and
    /// `StartingScheduleFlowView:429` use `> 0` as the "has a stake"
    /// sentinel — so a promoted 0 would give a no-stake schedule a $10 stake
    /// and start rendering it on Home.
    ///
    /// Only the cap is applied on load, because an over-cap stake cannot be
    /// honored.
    func test_scheduleEditor_prefill_preservesStoredFiveAndZero_clampsCapOnly() {
        // The two values that must survive prefill untouched.
        XCTAssertEqual(ScheduleEditorView.clampPrefilledAmount(5), 5, accuracy: 0.001)
        XCTAssertEqual(ScheduleEditorView.clampPrefilledAmount(0), 0, accuracy: 0.001)

        // Sub-floor values are preserved generally, not just these two.
        XCTAssertEqual(ScheduleEditorView.clampPrefilledAmount(1), 1, accuracy: 0.001)
        XCTAssertEqual(ScheduleEditorView.clampPrefilledAmount(9.99), 9.99, accuracy: 0.001)

        // In-range is untouched; only the cap is enforced on load.
        XCTAssertEqual(ScheduleEditorView.clampPrefilledAmount(150), 150, accuracy: 0.001)
        XCTAssertEqual(ScheduleEditorView.clampPrefilledAmount(250), 200, accuracy: 0.001)
    }

    /// LOAD IS NOT CONSENT, one layer down. `TextField(value:format:)` keeps
    /// its own text state and may re-commit the parsed value through the
    /// binding when editing ends even though the member typed nothing. That
    /// write must not be mistaken for member input, or a stored sub-floor
    /// stake would be raised to the floor by nothing more than a tap in and
    /// a tap away — the same defect `e7ea4a6` fixed, one layer down.
    func test_scheduleEditor_typedEdit_isIdempotent_soAFieldRewriteIsNotConsent() {
        XCTAssertNil(ScheduleEditorView.amountAfterTypedEdit(incoming: 5, current: 5),
                     "a field that re-commits the stored value is not member input")
        XCTAssertNil(ScheduleEditorView.amountAfterTypedEdit(incoming: 0, current: 0),
                     "the no-stake sentinel survives a focus round-trip")
        XCTAssertEqual(ScheduleEditorView.amountAfterTypedEdit(incoming: 9, current: 5), 10,
                       "changing the figure IS consent — the floor applies")
        XCTAssertEqual(ScheduleEditorView.amountAfterTypedEdit(incoming: 250, current: 25), 200,
                       "and so does the cap")
    }

    /// The store round-trips a $200 stake intact. Before F2a this clamped to
    /// $100 on both write and read.
    func test_saveLoad_titheAmount_atRaisedCap() {
        store.saveTitheAmount(200.0)
        XCTAssertEqual(store.loadTitheAmount() ?? 0.0, 200.0, accuracy: 0.001)
    }

    // MARK: - stepsBenchmark

    func test_saveLoad_stepsBenchmark() {
        store.saveStepsBenchmark(8000)
        XCTAssertEqual(store.loadStepsBenchmark(), 8000)
    }

    func test_loadStepsBenchmark_emptyStore_returnsNil() {
        XCTAssertNil(store.loadStepsBenchmark())
    }

    // FitnessGoalPolicy (founder ruling 2026-07-20): 8,000–30,000 steps,
    // 30–180 active minutes, clamped both directions like TitheAmountPolicy.

    func test_stepsBenchmark_clampsLegacyBelowFloor() {
        store.saveStepsBenchmark(2000)
        XCTAssertEqual(store.loadStepsBenchmark(), FitnessGoalPolicy.stepsFloor)
    }

    func test_stepsBenchmark_clampsAboveCap() {
        store.saveStepsBenchmark(45_000)
        XCTAssertEqual(store.loadStepsBenchmark(), FitnessGoalPolicy.stepsCap)
    }

    func test_activeMinutesBenchmark_clampsIntoPolicyRange() {
        store.saveActiveMinutesBenchmark(10)
        XCTAssertEqual(store.loadActiveMinutesBenchmark(), FitnessGoalPolicy.minutesFloor)
        store.saveActiveMinutesBenchmark(300)
        XCTAssertEqual(store.loadActiveMinutesBenchmark(), FitnessGoalPolicy.minutesCap)
    }

    // MARK: - caloriesBenchmark

    func test_saveLoad_caloriesBenchmark() {
        store.saveCaloriesBenchmark(300)
        XCTAssertEqual(store.loadCaloriesBenchmark(), 300)
    }

    func test_loadCaloriesBenchmark_emptyStore_returnsNil() {
        XCTAssertNil(store.loadCaloriesBenchmark())
    }

    // MARK: - Task 10 (OB-2) — FitnessGoalPolicy.range/step/defaultTarget
    //
    // Named mutant (task-10-report.md): "range floor wrong per unit → dies".
    // Pure — no AppGroup involvement, so no extra cleanup needed.

    func test_fitnessGoalPolicy_range_matchesTheFounderRuledBandPerUnit() {
        XCTAssertEqual(FitnessGoalPolicy.range(for: .steps), 8_000...30_000,
                       "steps: founder ruling 2026-07-20")
        XCTAssertEqual(FitnessGoalPolicy.range(for: .activeCalories), 100...1_500,
                       "calories: Build 24 recommended band")
        XCTAssertEqual(FitnessGoalPolicy.range(for: .exerciseMinutes), 30...180,
                       "minutes: founder ruling 2026-07-20")
        XCTAssertEqual(FitnessGoalPolicy.range(for: .specificWorkout), 1...5,
                       "workouts: Build 24 recommended band")
    }

    /// The named mutant, stated explicitly: swapping any two units' floor
    /// (e.g. steps reading the calories floor, 100, instead of 8,000) must
    /// fail — this test distinguishes every unit's floor from every OTHER
    /// unit's floor, not just from zero.
    func test_fitnessGoalPolicy_range_floorsAreDistinctPerUnit_killsASwappedFloorMutant() {
        let floors: [FitnessGoalType: Double] = [
            .steps: FitnessGoalPolicy.range(for: .steps).lowerBound,
            .activeCalories: FitnessGoalPolicy.range(for: .activeCalories).lowerBound,
            .exerciseMinutes: FitnessGoalPolicy.range(for: .exerciseMinutes).lowerBound,
            .specificWorkout: FitnessGoalPolicy.range(for: .specificWorkout).lowerBound,
        ]
        XCTAssertEqual(floors[.steps], 8_000)
        XCTAssertEqual(floors[.activeCalories], 100)
        XCTAssertEqual(floors[.exerciseMinutes], 30)
        XCTAssertEqual(floors[.specificWorkout], 1)
        XCTAssertEqual(Set(floors.values).count, 4, "all four floors must be distinct values")
    }

    func test_fitnessGoalPolicy_step_matchesTheScreen6RedirectDialIncrementsPerUnit() {
        XCTAssertEqual(FitnessGoalPolicy.step(for: .steps), 500)
        XCTAssertEqual(FitnessGoalPolicy.step(for: .activeCalories), 50)
        XCTAssertEqual(FitnessGoalPolicy.step(for: .exerciseMinutes), 5)
        XCTAssertEqual(FitnessGoalPolicy.step(for: .specificWorkout), 1)
    }

    func test_fitnessGoalPolicy_defaultTarget_isEachUnitsOwnRangeFloor() {
        for unit in FitnessGoalType.allCases {
            XCTAssertEqual(
                FitnessGoalPolicy.defaultTarget(for: unit),
                FitnessGoalPolicy.range(for: unit).lowerBound,
                "\(unit): the fitTarget dial must start at that unit's own floor, never another unit's"
            )
        }
    }

    // MARK: - Task 10 (OB-2) — OnboardingStore.saveSingleUnitFitnessGoal
    //
    // The onboarding fitGoal/fitTarget screens' single write path. Named
    // mutant (task-10-report.md): "unit dropped from consequence record →
    // dies" — traced back to its root cause here: if this function ever
    // fails to write `fitnessPrimaryType`, every downstream reader
    // (`CompoundFitnessGoal.fromOnboarding`, the consequence engine, the
    // unit-templated copy) silently falls back to `.steps` regardless of
    // what the member actually picked. `AppGroup.defaults` directly (not
    // an isolated suite) — `OnboardingStore`'s save/load functions are not
    // suite-injectable, matching every other test in this file — with
    // explicit cleanup of the Build 24 keys `store.clear()` does not reach
    // (a pre-existing gap, flagged in task-10-report.md, not fixed here to
    // keep this task's diff to what R-T10-1/R-T10-2 actually require).

    private func clearBuild24FitnessKeys() {
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.fitnessPrimaryType)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.workoutsBenchmark)
    }

    func test_saveSingleUnitFitnessGoal_steps_writesPrimaryTypeAndStepsBenchmark() {
        clearBuild24FitnessKeys()
        defer { clearBuild24FitnessKeys() }

        store.saveSingleUnitFitnessGoal(type: .steps, target: 12_000)

        XCTAssertEqual(store.loadPrimaryGoalType(), .steps)
        XCTAssertEqual(store.loadStepsBenchmark(), 12_000)
    }

    /// The mutant this kills directly: writing the target into the WRONG
    /// benchmark key for the chosen unit (e.g. a calories selection landing
    /// in `stepsBenchmark`) would pass a same-unit round trip but corrupt a
    /// cross-unit one. Exercises all four units so a single-case mapping
    /// slip cannot hide behind the others passing.
    func test_saveSingleUnitFitnessGoal_writesTheTargetIntoThatUnitsOwnBenchmarkKey() {
        clearBuild24FitnessKeys()
        defer { clearBuild24FitnessKeys() }

        store.saveSingleUnitFitnessGoal(type: .activeCalories, target: 400)
        XCTAssertEqual(store.loadPrimaryGoalType(), .activeCalories)
        XCTAssertEqual(store.loadCaloriesBenchmark(), 400)
        XCTAssertNotEqual(store.loadStepsBenchmark(), 400,
                          "a calories target must not land in the steps benchmark key")

        store.saveSingleUnitFitnessGoal(type: .exerciseMinutes, target: 60)
        XCTAssertEqual(store.loadPrimaryGoalType(), .exerciseMinutes)
        XCTAssertEqual(store.loadActiveMinutesBenchmark(), 60)

        store.saveSingleUnitFitnessGoal(type: .specificWorkout, target: 3)
        XCTAssertEqual(store.loadPrimaryGoalType(), .specificWorkout)
        XCTAssertEqual(store.loadWorkoutsBenchmark(), 3)
    }

    /// OB-2's retirement of the onboarding compound model, enforced at the
    /// write site: every save through this function clears
    /// `activeMinutesEnabled`, so a member who goes through the new
    /// fitGoal/fitTarget screens can never land with a live secondary goal
    /// — even if a stale `true` was already on disk from a prior save.
    func test_saveSingleUnitFitnessGoal_alwaysClearsActiveMinutesEnabled() {
        clearBuild24FitnessKeys()
        defer { clearBuild24FitnessKeys() }
        store.saveActiveMinutesEnabled(true)

        store.saveSingleUnitFitnessGoal(type: .steps, target: 9_000)

        XCTAssertFalse(store.loadActiveMinutesEnabled(),
                       "the single-unit write path must retire the compound secondary, not merely leave it alone")
    }

    /// Choosing `.exerciseMinutes` itself must not lose its own value —
    /// `activeMinutesBenchmark` is simultaneously THE benchmark being
    /// written for this unit and the field the compound-secondary path
    /// used to write. This is the case where "always clear the secondary"
    /// and "write this unit's own benchmark" could collide if implemented
    /// carelessly (clearing after writing).
    func test_saveSingleUnitFitnessGoal_exerciseMinutesAsPrimary_doesNotLoseItsOwnBenchmark() {
        clearBuild24FitnessKeys()
        defer { clearBuild24FitnessKeys() }

        store.saveSingleUnitFitnessGoal(type: .exerciseMinutes, target: 45)

        XCTAssertEqual(store.loadPrimaryGoalType(), .exerciseMinutes)
        XCTAssertEqual(store.loadActiveMinutesBenchmark(), 45,
                       "exerciseMinutes-as-primary must not be zeroed by the same call's activeMinutesEnabled clear")
        XCTAssertFalse(store.loadActiveMinutesEnabled())
    }

    // MARK: - clear

    func test_clear_removesAllValues() {
        store.saveIsOnboardingComplete(true)
        store.saveSelectedMethod(.future)
        store.saveTitheAmount(10.0)
        store.saveStepsBenchmark(8000)
        store.saveCaloriesBenchmark(300)

        store.clear()

        XCTAssertFalse(store.loadIsOnboardingComplete())
        XCTAssertNil(store.loadSelectedMethod())
        XCTAssertNil(store.loadTitheAmount())
        XCTAssertNil(store.loadStepsBenchmark())
        XCTAssertNil(store.loadCaloriesBenchmark())
    }

    /// Task #42 (Delete Account blast radius): the algorithm audit (founder
    /// ruling G2) is member data too. `clear()` itself has zero production
    /// callers — the LIVE deletion path is `OnboardingState.reset()`, pinned
    /// separately in `AuditResultStoreTests.testDeletingTheAccountPurgesTheSavedAudit`
    /// (see that test's comment for why pinning `clear()` alone would not
    /// have been enough). This test keeps `clear()`'s own inventory honest
    /// regardless, since this file's setUp/tearDown — and any future test —
    /// relies on `clear()` to leave a genuinely clean App Group suite.
    func test_clear_removesSavedAuditResult() {
        let auditStore = AuditResultStore()
        auditStore.save(AuditResult(selectedPlatforms: ["X"], ratings: [:], commitments: [], completedAt: Date()))
        store.clear()
        XCTAssertNil(auditStore.load(), "clear() must purge the saved audit alongside every other member-data key")
    }

    // MARK: - monthlyStandardHours (founder ruling R7, 2026-08-12)
    //
    // NEW COVERAGE. The app once shipped a Home progress bar against a
    // "60-hour standard" that no setting and no member ever chose. These pin
    // the storage half of the honest rebuild: absent means unset, unset never
    // becomes a number, and the member can get back to unset.

    /// The load-bearing one. A bare `double(forKey:)` returns 0 for an absent
    /// key, and a 0-hour standard puts every member at 100% of a bar nobody
    /// set — the fabricated 60 hours reborn with a different figure.
    func test_loadMonthlyStandardHours_emptyStore_returnsNil() {
        XCTAssertNil(store.loadMonthlyStandardHours(),
                     "an absent key must read as unset, never as a zero-hour standard")
    }

    func test_saveLoad_monthlyStandardHours_roundTrips() {
        store.saveMonthlyStandardHours(60)
        XCTAssertEqual(store.loadMonthlyStandardHours(), 60)
    }

    /// Clamped on save AND load, the TitheAmountPolicy pattern — so no surface
    /// can render an out-of-band standard even if a future write path skips
    /// the dial.
    func test_monthlyStandardHours_clampsIntoPolicyBand() {
        store.saveMonthlyStandardHours(0)
        XCTAssertEqual(store.loadMonthlyStandardHours(), MonthlyStandardPolicy.floorHours,
                       "zero is the dishonest end the floor exists to exclude")

        store.saveMonthlyStandardHours(-40)
        XCTAssertEqual(store.loadMonthlyStandardHours(), MonthlyStandardPolicy.floorHours)

        store.saveMonthlyStandardHours(10_000)
        XCTAssertEqual(store.loadMonthlyStandardHours(), MonthlyStandardPolicy.capHours,
                       "a month holds ~730 hours; a 10,000-hour bar can never be moved")
    }

    /// The clamp runs on the way OUT too, so a value written before the band
    /// existed still reads in range.
    func test_loadMonthlyStandardHours_clampsLegacyOutOfBandValue() {
        AppGroup.defaults.set(9_999.0, forKey: AppGroup.Keys.monthlyStandardHours)
        XCTAssertEqual(store.loadMonthlyStandardHours(), MonthlyStandardPolicy.capHours)
    }

    /// Whole hours only: the two rendered figures are whole-hour counts, so a
    /// stored 60.5 would be a precision the surface cannot show.
    func test_monthlyStandardHours_roundsToWholeHours() {
        store.saveMonthlyStandardHours(60.4)
        XCTAssertEqual(store.loadMonthlyStandardHours(), 60)
    }

    /// Removal is a first-class outcome, not an error path. A member who no
    /// longer wants a bar must end with NO bar, not the smallest one the dial
    /// can express.
    func test_saveMonthlyStandardHours_nil_returnsMemberToUnset() {
        store.saveMonthlyStandardHours(60)
        store.saveMonthlyStandardHours(nil)
        XCTAssertNil(store.loadMonthlyStandardHours())
    }

    /// Deletion inventory, task #42 (Delete Account blast radius). The
    /// standard is a figure the member typed; it goes out with the account.
    func test_clear_removesMonthlyStandard() {
        store.saveMonthlyStandardHours(60)
        store.clear()
        XCTAssertNil(store.loadMonthlyStandardHours())
    }

    /// The dial's arithmetic, extracted from the view so it can be tabled.
    /// The step matches the scale of the number — hour resolution under 24,
    /// five-hour steps above — and the lattice is symmetric on the values the
    /// buttons can actually produce.
    func test_monthlyStandardPolicy_stepLatticeIsSymmetricAndClamped() {
        let cases: [(from: Int, up: Int, down: Int)] = [
            (1,   2,   1),    // already at the floor: minus holds
            (23,  24,  22),
            (24,  29,  23),   // crossing the resolution change, both directions
            (29,  34,  24),
            (60,  65,  55),
            (300, 300, 295),  // already at the cap: plus holds
        ]
        for c in cases {
            XCTAssertEqual(MonthlyStandardPolicy.increment(c.from), c.up,
                           "increment from \(c.from)")
            XCTAssertEqual(MonthlyStandardPolicy.decrement(c.from), c.down,
                           "decrement from \(c.from)")
        }
    }

    // MARK: - destinationName (C2, staged)

    func test_saveLoad_destinationName_roundTripsSanitized() {
        store.saveDestinationName("  the   house  ")
        XCTAssertEqual(store.loadDestinationName(), "the house")
    }

    func test_saveDestinationName_emptyOrWhitespace_clears() {
        store.saveDestinationName("the house")
        store.saveDestinationName("   ")
        XCTAssertNil(store.loadDestinationName())
    }

    func test_saveDestinationName_nil_clears() {
        store.saveDestinationName("the house")
        store.saveDestinationName(nil)
        XCTAssertNil(store.loadDestinationName())
    }

    func test_clear_removesDestinationName() {
        store.saveDestinationName("the house")
        store.clear()
        XCTAssertNil(store.loadDestinationName())
    }

    func test_destinationNaming_capsAtMaxLength() {
        let long = String(repeating: "a", count: 60)
        XCTAssertEqual(DestinationNaming.sanitize(long)?.count, DestinationNaming.maxLength)
    }

    func test_destinationNaming_consequenceLine_usesCustomName() {
        XCTAssertEqual(
            DestinationNaming.consequenceLine(amount: 5, fallbackLabel: "savings", customName: "the house"),
            "$5 to the house if you break early"
        )
    }

    func test_destinationNaming_consequenceLine_fallsBackToShippedWording() {
        XCTAssertEqual(
            DestinationNaming.consequenceLine(amount: 5, fallbackLabel: "savings", customName: nil),
            "$5 to savings if you break early"
        )
    }
}

// MARK: - Charity-Picker Routing (build 23 — appended here, no new test file,
// matching the no-new-project-entries build-night rule)

@MainActor
final class CharityPickerRoutingTests: XCTestCase {

    /// The .cause flow inserts charityPicker between amount and what follows.
    /// Frozen-rawValue rule: the case is tail-appended, so FLOW position comes
    /// from nextScreen/previousScreen — which is exactly what these lock down.
    /// UPDATED 2026-08-12 (flow-permissions lane): the picker's exit is now the
    /// paywall — .notifications was orphaned when the Notifications ask moved
    /// into PermissionsSequenceView (see PermissionsRoutingTests).
    func testCauseFlow_amountToCharityPickerToPaywall_andBack() {
        let state = OnboardingState()
        state.selectedMethod = .cause
        state.currentScreen = .amount

        state.advance()
        XCTAssertEqual(state.currentScreen, .charityPicker,
                       ".cause: amount must route to the charity picker")
        state.advance()
        XCTAssertEqual(state.currentScreen, .paywall)

        state.goBack()
        XCTAssertEqual(state.currentScreen, .charityPicker,
                       "Back from the paywall on .cause returns to the picker")
        state.goBack()
        XCTAssertEqual(state.currentScreen, .amount)
    }

    /// Savings regression: .future still routes amount → linkAccounts,
    /// untouched by the picker insertion.
    func testFutureFlow_amountStillRoutesToLinkAccounts() {
        let state = OnboardingState()
        state.selectedMethod = .future
        state.currentScreen = .amount

        state.advance()
        XCTAssertEqual(state.currentScreen, .linkAccounts)
    }

    /// The tail-appended case must still get mid-flow chrome: progress bar
    /// (its rawValue falls outside the howItWorks…notifications range, so it is
    /// included explicitly), back button, and self-chromed app styling.
    func testCharityPickerChromeMembership() {
        XCTAssertTrue(OnboardingScreen.charityPicker.showsProgressBar)
        XCTAssertTrue(OnboardingScreen.charityPicker.showsBackButton)
        XCTAssertTrue(OnboardingScreen.charityPicker.usesAppChrome)
    }
}
