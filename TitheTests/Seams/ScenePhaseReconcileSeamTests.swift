import XCTest
@testable import Tithe

/// SEAM: iOS scene phase (`.active`) → `SessionService.reconcile()` → the App
/// Group's session keys.
///
/// Audit P0-3 lived here, in the agreement between three parties that each
/// behaved correctly alone:
///
///   1. `reconcile()` guarded on `phase.isActive` — "are shields up?"
///   2. `SessionPhase.isActive` answered TRUE for `.fitnessConsequenceActive`,
///      because during an earn-back the member's apps genuinely are blocked.
///   3. `chooseFitnessEarnBack` deliberately LEAVES `sessionScheduledEnd` and
///      friends in the App Group for the duration of the earn-back window.
///
/// Put together: a member breaks a session, chooses to earn it back, and leaves
/// to go walk. Walking means backgrounding the app — guaranteed; it is the whole
/// point of the feature. The first foreground found `isActive == true` and a
/// live `sessionScheduledEnd`, and collapsed the earn-back into `.active`. From
/// there `enterFitnessConsequenceCompleted()` — which guards on the phase that
/// had just been destroyed — could no longer resolve the goal-met handoff, and
/// the revived clock ran on to record the broken window as a `.completed`
/// session.
///
/// The fix is `SessionPhase.isRunningFocusSession`, which asks the narrower
/// question `reconcile()` actually meant: "is a focus session still running
/// against its own clock?" This file pins the seam so the two questions cannot
/// be conflated again.
///
/// RELATIONSHIP TO `SessionServiceTests` — stated plainly, because two of these
/// four would otherwise claim credit they have not earned:
///
///   • Test 1 EXTENDS `testReconcile_duringFitnessEarnBack_leavesTheConsequencePhaseAlone`.
///     That test uses a FUTURE `scheduledEnd`, so under the old predicate it
///     exercised only reconcile's resume branch. This one uses a PAST
///     `scheduledEnd` — the member walked past the original session's end, which
///     is the common case for a long earn-back — and therefore covers the other,
///     worse branch: the one that reaches `autoComplete` and mints a false
///     `.completed` record. Different branch, different harm, previously unpinned.
///     The `sessionActiveTargetSeconds` write is equally load-bearing, not
///     scenery: without it `autoComplete`'s target guard refuses regardless of
///     the clock, and this test would pass against the broken predicate.
///   • Test 2 EXTENDS `testEarnBackGoalMet_resolves_afterAForeground` by adding
///     the key-clearing assertion. The phase assertion alone is killed by the
///     same mutant as test 1 and adds nothing; the key assertion is killed by a
///     mutant nothing else in the suite catches (see its doc comment).
///   • Test 3 DUPLICATES `testReconcile_withFutureScheduledEnd_resumesActive` and
///     is kept here on purpose as this file's control. Without it, a mutant that
///     makes `reconcile()` return unconditionally passes tests 1, 2, and 4 — the
///     "never reconcile" degenerate fix. A control has to live beside the thing
///     it controls to do its job.
///   • Test 4 is new ground; nothing else sets up a session key set with no
///     recorded target.
///   • Tests 5 and 6 are the build-28 pair. 5 is the founder's device walk
///     verbatim; 6 is its control, and the only thing standing between the fix
///     and "purge the session keys on every foreground", which would satisfy 5
///     while destroying every relaunch mid-session.
///
/// THE TWO STALE SHAPES, and why the file pins both — they are different
/// debris left by different events, and each one gets past a guard the other
/// one trips:
///
///   • NO-TARGET (test 4): `sessionScheduledEnd` in the past, no
///     `sessionActiveTargetSeconds`. What is left after `clearActiveSession`
///     is interrupted, or by a partial write. `autoComplete`'s target guard
///     catches this shape on its own — that guard IS the build-27 fix.
///   • FULL MID-SESSION (test 5): past `scheduledEnd` + `startedAt` + a real
///     target, i.e. a session that was genuinely running when the process
///     stopped. The target guard passes, because the target is real. Nothing
///     about this shape is malformed; what makes it debris is the CONTEXT —
///     onboarding is not complete, so no member could have started it. The
///     shape survives because App Group state outlives what a member reads as
///     starting over. Two VERIFIED routes: `OnboardingState.reset()` (Delete
///     Account) clears the onboarding flag and leaves these keys, and the DEBUG
///     `TITHE_START_SCREEN` override does the same (`OnboardingState.swift:302`,
///     persisted by the `didSet` at `:179`) — DEBUG-only, so it cannot explain a
///     TestFlight walk. One UNVERIFIED route, asserted by the original bug
///     report and not confirmed here: an App Group container outliving a
///     delete/reinstall — which sits awkwardly with the onboarding flag living
///     in the same suite and so surviving alongside the keys. The gate does not
///     depend on which route ran. Only the pre-onboarding gate at the top of
///     `reconcile()` catches this shape.
///
/// LIMITATION: this file drives `reconcile()` directly. It does not prove that
/// `.onChange(of: scenePhase)` in `TitheApp` actually calls it, nor that iOS
/// delivers `.active` when the member returns from a walk. Those two links are
/// covered only by walking the app — `.planning/QA-RUNSHEET-BUILD27.md`.
@MainActor
final class ScenePhaseReconcileSeamTests: XCTestCase {

    private var store: MockSessionStore!
    private var notifications: MockNotificationService!
    private var shields: MockShieldEnforcement!
    private var service: SessionService!

    override func setUp() {
        super.setUp()
        clearSessionKeys()
        // Tests 1–4 and 6 all describe a member who is PAST onboarding — that is
        // the only state in which reconcile is allowed to act at all, and leaving
        // it unset would have every one of them exercise the pre-onboarding gate
        // instead of the branch they were written for. Test 5 clears it again.
        OnboardingStore().saveIsOnboardingComplete(true)
        store = MockSessionStore()
        notifications = MockNotificationService()
        shields = MockShieldEnforcement()
        service = SessionService(store: store,
                                 notificationService: notifications,
                                 shieldService: shields)
    }

    override func tearDown() {
        clearSessionKeys()
        service = nil
        store = nil
        notifications = nil
        shields = nil
        super.tearDown()
    }

    /// `SessionService` reads the REAL App Group, not an injected store, so every
    /// key `reconcile()` touches has to be purged around each test or a neighbour
    /// suite decides our outcome.
    ///
    /// Beyond the three session keys: `sessionActiveAppNames` and
    /// `sessionActiveSource` are read by both the resume and auto-complete
    /// branches; `activeFitnessDebt` is swept by `expireStaleFitnessDebtIfNeeded()`
    /// on the very first line of `reconcile()`; `selectedMethod` decides which
    /// early-exit branch the service takes; and `consequenceTriggeredSessionId` is
    /// the dedup guard that silently no-ops a consequence when it survives from
    /// another test.
    private func clearSessionKeys() {
        for key in [
            AppGroup.Keys.sessionScheduledEnd,
            AppGroup.Keys.sessionStartedAt,
            AppGroup.Keys.sessionActiveTargetSeconds,
            AppGroup.Keys.sessionActiveAppNames,
            AppGroup.Keys.sessionActiveSource,
            AppGroup.Keys.sessionIsActive,
            AppGroup.Keys.earlyExitRequested,
            AppGroup.Keys.activeFitnessDebt,
            AppGroup.Keys.selectedMethod,
            AppGroup.Keys.consequenceTriggeredSessionId,
            // The pre-onboarding gate reads this one. Absent means false, which
            // is the honest default for a neighbour suite to inherit.
            AppGroup.Keys.isOnboardingComplete,
        ] {
            AppGroup.defaults.removeObject(forKey: key)
        }
    }

    /// Writes exactly what `chooseFitnessEarnBack` leaves in the App Group: the
    /// original session's keys, untouched, for the length of the earn-back window.
    private func persistSessionKeys(scheduledEnd: Date, targetSeconds: Int) {
        AppGroup.defaults.set(scheduledEnd.timeIntervalSince1970,
                              forKey: AppGroup.Keys.sessionScheduledEnd)
        AppGroup.defaults.set(scheduledEnd.addingTimeInterval(-Double(targetSeconds)).timeIntervalSince1970,
                              forKey: AppGroup.Keys.sessionStartedAt)
        AppGroup.defaults.set(targetSeconds, forKey: AppGroup.Keys.sessionActiveTargetSeconds)
    }

    // MARK: - 1. The earn-back must survive a foreground

    /// THE invariant. A member broke a 25-minute session, chose to earn it back,
    /// and walked for long enough that the original clock expired while they were
    /// out — the ordinary case, not an edge one. Coming back into the app must
    /// change nothing at all.
    ///
    /// Under the old `phase.isActive` predicate this ran straight past the guard,
    /// found an expired `scheduledEnd`, and called `autoComplete` — which cleared
    /// the shields the earn-back depends on, recorded the broken window as
    /// `.completed`, and played the completion sound. All four of those are
    /// asserted, because the phase alone would not have shown the record.
    func testForegroundingAfterTheClockExpiredDuringEarnBackChangesNothing() {
        let expiredEnd = Date().addingTimeInterval(-90)
        persistSessionKeys(scheduledEnd: expiredEnd, targetSeconds: 25 * 60)
        service.enterFitnessConsequenceActiveForTesting(scheduledEnd: expiredEnd)

        // The member backgrounded the app to go move, then came back.
        service.reconcile()

        XCTAssertEqual(service.phase, .fitnessConsequenceActive(scheduledEnd: expiredEnd),
                       "a foreground during the earn-back must leave the consequence phase exactly as it found it — collapsing it into .active is audit P0-3")
        XCTAssertEqual(store.recordedSessions.count, 0,
                       "the member BROKE this session; a foreground must never record it, least of all as .completed")
        XCTAssertEqual(notifications.fireSessionCompleteCallCount, 0,
                       "the completion sound tells the member they finished — it must not fire for a window they are still earning back")
        XCTAssertEqual(shields.clearCallCount, 0,
                       "the earn-back is enforced by shields; a foreground that lifts them hands back every blocked app for free")
    }

    // MARK: - 2. Goal-met still resolves after a foreground

    /// The property the clobber destroyed. `enterFitnessConsequenceCompleted()`
    /// guards on `.fitnessConsequenceActive`, so once `reconcile()` had overwritten
    /// the phase the watch's goal-met report hit that guard and returned in
    /// silence — the member finished their walk and nothing happened.
    ///
    /// The phase assertion here is killed by test 1's mutant and earns its place
    /// only as the setup for the second: goal-met must also CLEAR the session keys.
    /// `chooseFitnessEarnBack` left them behind on purpose, so if resolution does
    /// not remove them, the very next foreground finds an expired `scheduledEnd`
    /// with a valid target and auto-completes — a phantom `.completed` record
    /// minted moments after the member legitimately earned their way back in.
    /// Nothing else in the suite asserts what `enterFitnessConsequenceCompleted()`
    /// CLEARS — `SessionServiceTests.testEarnBackGoalMet_resolves_afterAForeground`
    /// calls it, but checks only the phase.
    func testGoalMetResolvesAndClearsTheSessionKeysAfterAForeground() {
        let scheduledEnd = Date().addingTimeInterval(20 * 60)
        persistSessionKeys(scheduledEnd: scheduledEnd, targetSeconds: 25 * 60)
        service.enterFitnessConsequenceActiveForTesting(scheduledEnd: scheduledEnd)

        service.reconcile()                     // foregrounded mid-walk
        service.enterFitnessConsequenceCompleted()  // the goal came in

        XCTAssertEqual(service.phase, .fitnessConsequenceCompleted,
                       "goal-met must still resolve after the member returns to the app — the handoff P0-3 orphaned")
        XCTAssertNil(AppGroup.defaults.object(forKey: AppGroup.Keys.sessionScheduledEnd),
                     "resolving the earn-back must clear the scheduledEnd it deliberately left behind, or the next foreground auto-completes a session the member already settled")
        XCTAssertNil(AppGroup.defaults.object(forKey: AppGroup.Keys.sessionActiveTargetSeconds),
                     "the recorded target is what lets autoComplete mint a record — it must not outlive the earn-back either")
    }

    // MARK: - 3. Control: a real running session still resumes

    /// The other side of the branch, and this file's control.
    ///
    /// Tests 1, 2, and 4 all assert that `reconcile()` does NOT act. A fix that
    /// simply never reconciled would satisfy every one of them while breaking the
    /// feature outright: a member who backgrounds Tithe mid-session comes back to a
    /// dead timer and no shields. This test is what makes "never reconcile" fail.
    ///
    /// DUPLICATES `SessionServiceTests.testReconcile_withFutureScheduledEnd_resumesActive`
    /// by design — a control has to sit next to what it controls.
    func testARealRunningSessionStillResumesOnForeground() {
        let scheduledEnd = Date().addingTimeInterval(10 * 60)
        persistSessionKeys(scheduledEnd: scheduledEnd, targetSeconds: 25 * 60)

        service.reconcile()

        guard case .active(let resumedEnd) = service.phase else {
            XCTFail("a genuinely running session must resume on foreground; got \(service.phase)")
            return
        }
        XCTAssertEqual(resumedEnd.timeIntervalSince1970, scheduledEnd.timeIntervalSince1970, accuracy: 1,
                       "the resumed session must run to its ORIGINAL scheduled end, not a fresh one")
        XCTAssertGreaterThan(service.remainingSeconds, 0,
                             "a resumed session with time left must show time left — a zero here is a dead timer wearing a running session's phase")
        XCTAssertEqual(store.recordedSessions.count, 0,
                       "resuming is not finishing; nothing may be recorded here")
    }

    // MARK: - 4. Stale keys are not a completed session

    /// A build-27 walk finding, not a theoretical one: after onboarding, a member
    /// who had never started a session got the completion sound and a "Complete."
    /// screen. A `scheduledEnd` in the past with no recorded target is the shape
    /// stale keys take — a partial key set left by an earlier run, a migration, or
    /// onboarding itself. It is not a session; it is debris.
    ///
    /// `autoComplete` now refuses when no target is on record and sweeps the keys
    /// instead. Both halves of the harm are asserted: the phantom record in the
    /// member's history, and the completion sound and screen that told them they
    /// had finished something they never began.
    func testStaleSessionKeysAreNotReadAsACompletedSession() {
        AppGroup.defaults.set(Date().addingTimeInterval(-3600).timeIntervalSince1970,
                              forKey: AppGroup.Keys.sessionScheduledEnd)
        AppGroup.defaults.set(Date().addingTimeInterval(-7200).timeIntervalSince1970,
                              forKey: AppGroup.Keys.sessionStartedAt)
        // No sessionActiveTargetSeconds — that absence IS the stale shape.

        service.reconcile()

        XCTAssertEqual(store.recordedSessions.count, 0,
                       "a key set with no target never described a real session — recording it puts a session the member never ran into their history")
        XCTAssertNotEqual(service.phase, .completed,
                          "reaching .completed is what raises the 'Complete.' screen for a member who never started anything")
        XCTAssertEqual(notifications.fireSessionCompleteCallCount, 0,
                       "the completion sound firing on a fresh install is the exact symptom this was found by")
    }

    // MARK: - 5. Onboarding incomplete: a session cannot exist, so nothing may act on one

    /// The founder's build-28 device walk, verbatim. Delete the app, reinstall,
    /// walk onboarding, never start a session — and "Complete." / "1 minutes of
    /// focus earned back." / "That time is yours." arrives on its own.
    ///
    /// This is the SECOND time this bug family has shipped, and the shape is why
    /// build 27's fix did not hold. Build 27 answered the no-target shape (test 4)
    /// and swept at onboarding COMPLETION. Neither reaches here: the keys below
    /// are a complete, well-formed mid-session set — a real session that was
    /// running when the previous life ended — so `autoComplete`'s
    /// `persistedTarget > 0` guard is satisfied and lets it through; and
    /// `reconcile()` runs from `TitheApp`'s `.onAppear` and every scenePhase
    /// `.active`, both of which fire while the member is still INSIDE onboarding,
    /// so the completion-time sweep always arrives after the damage.
    ///
    /// What makes these keys debris is not their shape but their context:
    /// onboarding is not complete, so no member can have started the session they
    /// describe. That is the invariant, and it is the only thing that catches
    /// this shape. All four harms are asserted separately because each one is a
    /// different thing the member sees: the screen, the sound, the record in
    /// their history, and the keys that would do it all again next foreground.
    func testOnboardingIncompleteSessionKeysArePurgedAndNothingIsCompleted() {
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.isOnboardingComplete)
        persistSessionKeys(scheduledEnd: Date().addingTimeInterval(-60), targetSeconds: 1500)

        service.reconcile()

        XCTAssertEqual(service.phase, .idle,
                       "a member still inside onboarding has no session; reaching any phase but .idle is the 'Complete.' screen arriving unbidden")
        XCTAssertEqual(store.recordedSessions.count, 0,
                       "recording here writes a session the member never ran into the history of an account that does not exist yet")
        XCTAssertEqual(notifications.fireSessionCompleteCallCount, 0,
                       "the completion sound is what the founder heard on a device where nothing had ever been started")
        XCTAssertNil(AppGroup.defaults.object(forKey: AppGroup.Keys.sessionScheduledEnd),
                     "refusing without purging leaves the same phantom armed for the next foreground — the gate has to remove the debris, not step around it")
        XCTAssertNil(AppGroup.defaults.object(forKey: AppGroup.Keys.sessionActiveTargetSeconds),
                     "the target is what let this shape past autoComplete's guard; leaving it behind leaves the loaded half of the gun")
        XCTAssertNil(AppGroup.defaults.object(forKey: AppGroup.Keys.sessionStartedAt),
                     "a startedAt with no session is the same debris by another name")
    }

    // MARK: - 6. Control: the same keys, past onboarding, still auto-complete

    /// The control for test 5, and the reason the fix could not have been
    /// "purge the session keys whenever reconcile finds them expired."
    ///
    /// These are byte-for-byte the keys test 5 purges. The single difference is
    /// that onboarding is complete — so they describe exactly what they appear
    /// to: a real session that was running when the app was killed, whose clock
    /// ran out while the process was gone. That member has earned the record and
    /// the completion screen, and a gate that took them away would be a worse bug
    /// than the one it fixed.
    func testTheSameKeysStillAutoCompleteOnceOnboardingIsComplete() {
        persistSessionKeys(scheduledEnd: Date().addingTimeInterval(-60), targetSeconds: 1500)

        service.reconcile()

        XCTAssertEqual(service.phase, .completed,
                       "a real session whose clock ran out while the app was gone must still complete — purging unconditionally is not a fix, it is a second bug")
        XCTAssertEqual(store.recordedSessions.count, 1,
                       "the member ran this session; it belongs in their history")
        XCTAssertEqual(store.recordedSessions.first?.outcome, .completed,
                       "the clock ran to its scheduled end with no exit — that is a completion, not an early exit")
        XCTAssertEqual(notifications.fireSessionCompleteCallCount, 1,
                       "the completion sound is the member's confirmation; suppressing it for a session they actually finished is the mirror-image harm")
    }
}
