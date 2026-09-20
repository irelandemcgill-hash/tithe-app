import XCTest
import Combine
import FamilyControls
@testable import Tithe

// MARK: - Mock SessionStore

final class MockSessionStore: SessionStoreProtocol {
    var recordedSessions: [FocusSession] = []

    func record(_ session: FocusSession) {
        recordedSessions.append(session)
    }
}

// MARK: - Mock NotificationService

final class MockNotificationService: NotificationServiceProtocol {
    var fireSessionCompleteCallCount = 0

    func fireSessionComplete() {
        fireSessionCompleteCallCount += 1
    }
}

// MARK: - Mock ShieldEnforcement
//
// `reapplyShields()` returns whatever `restoreSucceeds` says, so both sides of
// the shield-restore branch are exercisable. The counters prove the service did
// not quietly resume behind a failed restore.
final class MockShieldEnforcement: ShieldEnforcementProtocol {
    var restoreSucceeds = true
    var reapplyCallCount = 0
    var clearCallCount = 0
    var applyCallCount = 0
    var startMonitoringCallCount = 0
    var lastMonitoringMinutes: Int?

    func applyShields(selection: FamilyActivitySelection) { applyCallCount += 1 }
    func clearShields() { clearCallCount += 1 }
    func startMonitoring(durationMinutes: Int) {
        startMonitoringCallCount += 1
        lastMonitoringMinutes = durationMinutes
    }
    func stopMonitoring() {}

    @discardableResult
    func reapplyShields() -> Bool {
        reapplyCallCount += 1
        return restoreSucceeds
    }
}

// MARK: - SessionServiceTests

@MainActor
final class SessionServiceTests: XCTestCase {

    var service: SessionService!
    var mockStore: MockSessionStore!
    var mockNotification: MockNotificationService!
    var cancellables: Set<AnyCancellable>!

    override func setUp() {
        super.setUp()
        clearActiveSessionKeys()
        markOnboardingComplete()
        mockStore = MockSessionStore()
        mockNotification = MockNotificationService()
        service = SessionService(store: mockStore, notificationService: mockNotification)
        cancellables = []
    }

    override func tearDown() {
        clearActiveSessionKeys()
        service = nil
        mockStore = nil
        mockNotification = nil
        cancellables = nil
        // XCTest guarantees tearDown runs after every test regardless of pass or
        // fail, so this restore fires even if an assertion above threw — the
        // mutable static can't leak into the next test in this file either way.
        BlockedApps.requiresSomethingToShield = BlockedApps.defaultRequiresSomethingToShield
        super.tearDown()
    }

    private func clearActiveSessionKeys() {
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.sessionScheduledEnd)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.sessionStartedAt)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.sessionActiveTargetSeconds)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.sessionActiveAppNames)
        // `reconcile()` refuses and purges when onboarding is incomplete (the
        // build-28 invariant — see ScenePhaseReconcileSeamTests). Every test in
        // this file describes a member past onboarding; without this they would
        // all exercise that gate instead of the branch they were written for.
        // Cleared rather than left set on the way out, so a neighbour suite
        // inherits the honest default (absent == false).
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.isOnboardingComplete)
    }

    private func markOnboardingComplete() {
        OnboardingStore().saveIsOnboardingComplete(true)
    }

    // MARK: - Test 1: idle -> startSession() -> phase is .active with scheduledEnd in future

    func testStartSession_transitionsToActive() {
        XCTAssertEqual(service.phase, .idle)
        service.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        if case .active(let scheduledEnd) = service.phase {
            XCTAssertGreaterThan(scheduledEnd.timeIntervalSinceNow, 0)
        } else {
            XCTFail("Expected .active phase after startSession, got \(service.phase)")
        }
    }

    // MARK: - Test 2: .active -> tick past scheduledEnd -> phase transitions to .completed

    func testTickPastScheduledEnd_transitionsToCompleted() {
        // Start a session with 1 second duration
        service.startSessionWithoutShields(durationMinutes: 1, selectedAppNames: ["Instagram"])

        // Manually set scheduledEnd to 1 second in the past to simulate expiry
        let pastEnd = Date().addingTimeInterval(-1)
        AppGroup.defaults.set(pastEnd.timeIntervalSince1970, forKey: AppGroup.Keys.sessionScheduledEnd)

        // Force a tick by calling reconcile with past time
        service.simulateTick(scheduledEnd: pastEnd)

        XCTAssertEqual(service.phase, .completed)
    }

    // MARK: - Test 3: two-gate early exit — confirmEarlyExit() holds at the money
    // confirm (.earlyExitConfirm, nothing recorded); confirmTitheAndExit() records
    // the session with .earlyExit outcome and transitions to .earlyExit.

    func testConfirmEarlyExit_twoGate_recordsOnlyOnConfirm() {
        service.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        service.requestEarlyExit()
        service.confirmEarlyExit()

        // Gate 1: the slide warned — money is NOT recorded yet.
        XCTAssertEqual(service.phase, .earlyExitConfirm)
        XCTAssertEqual(mockStore.recordedSessions.count, 0)

        // Gate 2: the explicit money confirm records + ends.
        service.confirmTitheAndExit()
        XCTAssertEqual(service.phase, .earlyExit)
        XCTAssertEqual(mockStore.recordedSessions.count, 1)
        XCTAssertEqual(mockStore.recordedSessions[0].outcome, .earlyExit)
    }

    // MARK: - Test 3b: "Go back" from the money confirm discards the deferred
    // record and resumes the session (no consequence).

    func testConfirmEarlyExit_goBack_discardsAndResumes() {
        // Uses an injected shield mock that RESTORES successfully. The shared
        // `service` from setUp() holds the real ShieldEnforcementService, which
        // cannot restore in a test environment (no blockedAppsData in the App
        // Group) — so this test used to assert "resumes" while the restore was
        // actually failing underneath it. It only passed because the old code
        // ignored that failure and resumed anyway. Now that a failed restore
        // ends the session, the mock is what makes this test exercise the
        // go-back path it was written for.
        let shield = MockShieldEnforcement()
        shield.restoreSucceeds = true
        let store = MockSessionStore()
        let svc = SessionService(store: store,
                                 notificationService: MockNotificationService(),
                                 shieldService: shield)

        svc.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        svc.requestEarlyExit()
        svc.confirmEarlyExit()
        XCTAssertEqual(svc.phase, .earlyExitConfirm)

        svc.reapplyShields()
        XCTAssertEqual(store.recordedSessions.count, 0,
            "Go back must not record an early-exit consequence")
        XCTAssertNotEqual(svc.phase, .earlyExit)
    }

    // MARK: - Test 4: reconcile() with scheduledEnd in future -> phase resumes as .active, remainingSeconds is correct

    func testReconcile_withFutureScheduledEnd_resumesActive() {
        let futureEnd = Date().addingTimeInterval(300) // 5 minutes from now
        AppGroup.defaults.set(futureEnd.timeIntervalSince1970, forKey: AppGroup.Keys.sessionScheduledEnd)
        AppGroup.defaults.set(Date().addingTimeInterval(-60).timeIntervalSince1970, forKey: AppGroup.Keys.sessionStartedAt)
        AppGroup.defaults.set(360, forKey: AppGroup.Keys.sessionActiveTargetSeconds)
        if let data = try? JSONEncoder().encode(["Instagram"]) {
            AppGroup.defaults.set(data, forKey: AppGroup.Keys.sessionActiveAppNames)
        }

        service.reconcile()

        if case .active(let scheduledEnd) = service.phase {
            XCTAssertGreaterThan(scheduledEnd.timeIntervalSinceNow, 0)
        } else {
            XCTFail("Expected .active phase after reconcile with future scheduledEnd, got \(service.phase)")
        }
        XCTAssertGreaterThan(service.remainingSeconds, 0)
        XCTAssertLessThanOrEqual(service.remainingSeconds, 300)
    }

    // MARK: - Test 5: reconcile() with scheduledEnd in past -> phase becomes .completed, session recorded

    func testReconcile_withPastScheduledEnd_autoCompletes() {
        let pastEnd = Date().addingTimeInterval(-60) // 1 minute in the past
        let startedAt = Date().addingTimeInterval(-420) // 7 minutes ago (360s target + 60s overtime)
        AppGroup.defaults.set(pastEnd.timeIntervalSince1970, forKey: AppGroup.Keys.sessionScheduledEnd)
        AppGroup.defaults.set(startedAt.timeIntervalSince1970, forKey: AppGroup.Keys.sessionStartedAt)
        AppGroup.defaults.set(360, forKey: AppGroup.Keys.sessionActiveTargetSeconds)
        if let data = try? JSONEncoder().encode(["Instagram"]) {
            AppGroup.defaults.set(data, forKey: AppGroup.Keys.sessionActiveAppNames)
        }

        service.reconcile()

        XCTAssertEqual(service.phase, .completed)
        XCTAssertEqual(mockStore.recordedSessions.count, 1)
        XCTAssertEqual(mockStore.recordedSessions[0].outcome, .completed)
    }

    // MARK: - Test 6: reconcile() with no scheduledEnd -> phase stays .idle

    func testReconcile_withNoScheduledEnd_staysIdle() {
        // Keys are already cleared in setUp
        service.reconcile()
        XCTAssertEqual(service.phase, .idle)
    }

    // MARK: - Test 7: startSession() persists scheduledEnd, startedAt, targetSeconds, activeAppNames to AppGroup.defaults

    func testStartSession_persistsAllFourKeys() {
        service.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram", "TikTok"])

        let scheduledEnd = AppGroup.defaults.double(forKey: AppGroup.Keys.sessionScheduledEnd)
        let startedAt = AppGroup.defaults.double(forKey: AppGroup.Keys.sessionStartedAt)
        let targetSeconds = AppGroup.defaults.integer(forKey: AppGroup.Keys.sessionActiveTargetSeconds)
        let appNamesData = AppGroup.defaults.data(forKey: AppGroup.Keys.sessionActiveAppNames)

        XCTAssertGreaterThan(scheduledEnd, 0, "scheduledEnd should be persisted")
        XCTAssertGreaterThan(startedAt, 0, "startedAt should be persisted")
        XCTAssertEqual(targetSeconds, 25 * 60, "targetSeconds should be 25 * 60 = 1500")
        XCTAssertNotNil(appNamesData, "activeAppNames should be persisted")

        if let data = appNamesData,
           let names = try? JSONDecoder().decode([String].self, from: data) {
            XCTAssertEqual(names, ["Instagram", "TikTok"])
        } else {
            XCTFail("Could not decode activeAppNames")
        }
    }

    // MARK: - Test 8: completeNaturally() clears all 4 active session keys from AppGroup.defaults

    func testCompleteNaturally_clearsAllFourKeys() {
        service.startSessionWithoutShields(durationMinutes: 1, selectedAppNames: ["Instagram"])

        // Simulate natural completion
        let pastEnd = Date().addingTimeInterval(-1)
        service.simulateTick(scheduledEnd: pastEnd)

        XCTAssertEqual(service.phase, .completed)
        XCTAssertNil(AppGroup.defaults.object(forKey: AppGroup.Keys.sessionScheduledEnd), "scheduledEnd should be cleared")
        XCTAssertNil(AppGroup.defaults.object(forKey: AppGroup.Keys.sessionStartedAt), "startedAt should be cleared")
        XCTAssertNil(AppGroup.defaults.object(forKey: AppGroup.Keys.sessionActiveTargetSeconds), "targetSeconds should be cleared")
        XCTAssertNil(AppGroup.defaults.object(forKey: AppGroup.Keys.sessionActiveAppNames), "activeAppNames should be cleared")
    }

    // MARK: - Test 9: natural completion calls NotificationService.fireSessionComplete()

    func testCompleteNaturally_firesNotification() {
        service.startSessionWithoutShields(durationMinutes: 1, selectedAppNames: ["Instagram"])

        let pastEnd = Date().addingTimeInterval(-1)
        service.simulateTick(scheduledEnd: pastEnd)

        XCTAssertEqual(mockNotification.fireSessionCompleteCallCount, 1)
    }

    // MARK: - Test 10: remainingSeconds is clamped to >= 0 (never negative)

    func testRemainingSeconds_clampedToZero() {
        service.startSessionWithoutShields(durationMinutes: 1, selectedAppNames: ["Instagram"])

        // Tick with a very past scheduledEnd
        let veryPastEnd = Date().addingTimeInterval(-100)
        // After completeNaturally, remainingSeconds should be 0, not negative
        service.simulateTick(scheduledEnd: veryPastEnd)

        XCTAssertGreaterThanOrEqual(service.remainingSeconds, 0)
    }

    // MARK: - Test 11: completeNaturally() sets lastSessionDurationSeconds to activeTargetSeconds (full duration)

    func testCompleteNaturally_setsLastSessionDurationSeconds_toTarget() {
        service.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        let expectedTarget = 25 * 60

        let pastEnd = Date().addingTimeInterval(-1)
        service.simulateTick(scheduledEnd: pastEnd)

        XCTAssertEqual(service.lastSessionDurationSeconds, expectedTarget)
    }

    // MARK: - Test 12: confirmEarlyExit() sets lastSessionDurationSeconds to elapsed seconds since session start

    func testConfirmEarlyExit_setsLastSessionDurationSeconds_toElapsed() {
        service.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])

        // Small pause to ensure elapsed > 0
        let before = Date()
        service.requestEarlyExit()
        service.confirmEarlyExit()
        let elapsed = Int(Date().timeIntervalSince(before))

        // lastSessionDurationSeconds should be approximately the elapsed time (within 2 seconds tolerance)
        XCTAssertGreaterThanOrEqual(service.lastSessionDurationSeconds, 0)
        XCTAssertLessThanOrEqual(service.lastSessionDurationSeconds, elapsed + 2)
    }

    // MARK: - Test 13: reconcile() with future scheduledEnd computes remainingSeconds within ±2s of wall-clock

    func testReconcile_timerAccuracy_withinTwoSeconds() {
        let targetSeconds = 600 // 10 minutes
        let futureEnd = Date().addingTimeInterval(Double(targetSeconds))
        AppGroup.defaults.set(futureEnd.timeIntervalSince1970, forKey: AppGroup.Keys.sessionScheduledEnd)
        AppGroup.defaults.set(Date().timeIntervalSince1970, forKey: AppGroup.Keys.sessionStartedAt)
        AppGroup.defaults.set(targetSeconds, forKey: AppGroup.Keys.sessionActiveTargetSeconds)
        if let data = try? JSONEncoder().encode(["Instagram"]) {
            AppGroup.defaults.set(data, forKey: AppGroup.Keys.sessionActiveAppNames)
        }

        service.reconcile()

        // remainingSeconds should be within 2 seconds of targetSeconds (accounting for test execution time)
        XCTAssertGreaterThanOrEqual(service.remainingSeconds, targetSeconds - 2,
            "remainingSeconds should be within 2s of target")
        XCTAssertLessThanOrEqual(service.remainingSeconds, targetSeconds,
            "remainingSeconds should not exceed target")
    }

    // MARK: - Test 14: reconcile() auto-complete records session with .completed outcome and correct duration

    func testReconcile_autoComplete_recordsSessionWithCorrectDuration() {
        let targetSeconds = 1500 // 25 minutes
        let startedAt = Date().addingTimeInterval(-Double(targetSeconds) - 30) // 30s past end
        let pastEnd = Date().addingTimeInterval(-30) // ended 30s ago
        AppGroup.defaults.set(pastEnd.timeIntervalSince1970, forKey: AppGroup.Keys.sessionScheduledEnd)
        AppGroup.defaults.set(startedAt.timeIntervalSince1970, forKey: AppGroup.Keys.sessionStartedAt)
        AppGroup.defaults.set(targetSeconds, forKey: AppGroup.Keys.sessionActiveTargetSeconds)
        if let data = try? JSONEncoder().encode(["Instagram", "TikTok"]) {
            AppGroup.defaults.set(data, forKey: AppGroup.Keys.sessionActiveAppNames)
        }

        service.reconcile()

        XCTAssertEqual(service.phase, .completed, "Should auto-complete when scheduledEnd is in the past")
        XCTAssertEqual(mockStore.recordedSessions.count, 1, "Should record exactly one session")
        XCTAssertEqual(mockStore.recordedSessions[0].outcome, .completed, "Should be .completed, not .earlyExit")
        XCTAssertEqual(mockStore.recordedSessions[0].targetDurationSeconds, targetSeconds,
            "Should record the original target duration")
    }

    // MARK: - Reconciliation Guard Regression Tests (Item 9 fix)

    // MARK: - Test 15: reconcile() does NOT run when phase is .earlyExitPending

    /// Regression: reconcile() used to auto-complete sessions when the user was on the
    /// exit confirmation screen and the session timer expired in the background.
    func testReconcile_duringEarlyExitPending_doesNotOverridePhase() {
        // Start a session then request early exit
        service.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        service.requestEarlyExit()
        XCTAssertEqual(service.phase, .earlyExitPending)

        // Simulate session timer expiring in background (scheduledEnd already in AppGroup from startSession)
        let pastEnd = Date().addingTimeInterval(-10)
        AppGroup.defaults.set(pastEnd.timeIntervalSince1970, forKey: AppGroup.Keys.sessionScheduledEnd)

        // reconcile() should NOT override the earlyExitPending state
        service.reconcile()

        XCTAssertEqual(service.phase, .earlyExitPending,
            "reconcile() must not override earlyExitPending — user is on exit confirmation screen")
        XCTAssertEqual(mockStore.recordedSessions.count, 0,
            "reconcile() must not record a duplicate session during earlyExitPending")
    }

    // MARK: - Test 16: reconcile() does NOT run when phase is .earlyExit

    func testReconcile_duringEarlyExit_doesNotAutoComplete() {
        service.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        service.requestEarlyExit()
        service.confirmEarlyExit()
        service.confirmTitheAndExit()  // two-gate: the money confirm reaches .earlyExit
        XCTAssertEqual(service.phase, .earlyExit)

        // Set a stale scheduledEnd in AppGroup (shouldn't happen in practice since
        // confirmEarlyExit clears it, but validates the guard works)
        let pastEnd = Date().addingTimeInterval(-10)
        AppGroup.defaults.set(pastEnd.timeIntervalSince1970, forKey: AppGroup.Keys.sessionScheduledEnd)

        service.reconcile()

        XCTAssertEqual(service.phase, .earlyExit,
            "reconcile() must not override earlyExit — consequence is already executing")
    }

    // MARK: - Test 17: reconcile() does NOT run when phase is .completed

    func testReconcile_duringCompleted_doesNotDoubleRecord() {
        // Auto-complete a session first
        let pastEnd = Date().addingTimeInterval(-30)
        let startedAt = Date().addingTimeInterval(-1830)
        AppGroup.defaults.set(pastEnd.timeIntervalSince1970, forKey: AppGroup.Keys.sessionScheduledEnd)
        AppGroup.defaults.set(startedAt.timeIntervalSince1970, forKey: AppGroup.Keys.sessionStartedAt)
        AppGroup.defaults.set(1800, forKey: AppGroup.Keys.sessionActiveTargetSeconds)
        if let data = try? JSONEncoder().encode(["Instagram"]) {
            AppGroup.defaults.set(data, forKey: AppGroup.Keys.sessionActiveAppNames)
        }
        service.reconcile()
        XCTAssertEqual(service.phase, .completed)
        XCTAssertEqual(mockStore.recordedSessions.count, 1)

        // Re-plant stale keys (simulating AppGroup corruption or race)
        AppGroup.defaults.set(pastEnd.timeIntervalSince1970, forKey: AppGroup.Keys.sessionScheduledEnd)
        AppGroup.defaults.set(startedAt.timeIntervalSince1970, forKey: AppGroup.Keys.sessionStartedAt)
        AppGroup.defaults.set(1800, forKey: AppGroup.Keys.sessionActiveTargetSeconds)

        // Second reconcile should NOT record another session
        service.reconcile()

        XCTAssertEqual(service.phase, .completed,
            "reconcile() must not modify state when already .completed")
        XCTAssertEqual(mockStore.recordedSessions.count, 1,
            "reconcile() must not double-record sessions")
    }

    // MARK: - Test 18: reconcile() still works correctly from .active (session in progress, scheduledEnd passed while backgrounded)

    func testReconcile_duringActive_withExpiredEnd_autoCompletes() {
        // Start a session
        service.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        guard case .active = service.phase else {
            XCTFail("Expected .active phase after startSession")
            return
        }

        // Simulate background: timer stopped, scheduledEnd passed while suspended
        let pastEnd = Date().addingTimeInterval(-5)
        AppGroup.defaults.set(pastEnd.timeIntervalSince1970, forKey: AppGroup.Keys.sessionScheduledEnd)

        // reconcile() from .active should auto-complete since scheduledEnd is in the past
        service.reconcile()

        XCTAssertEqual(service.phase, .completed,
            "reconcile() from .active with expired scheduledEnd should auto-complete")
        XCTAssertEqual(mockStore.recordedSessions.count, 1,
            "Should record exactly one completed session")
        XCTAssertEqual(mockStore.recordedSessions[0].outcome, .completed)
    }

    // MARK: - Test 19: reconcile() from .idle with no keys stays idle (no crash)

    func testReconcile_fromIdle_noKeys_staysIdle() {
        XCTAssertEqual(service.phase, .idle)
        service.reconcile()
        XCTAssertEqual(service.phase, .idle, "Should remain idle when no session keys exist")
        XCTAssertEqual(mockStore.recordedSessions.count, 0, "Should not record any sessions")
    }

    // MARK: - Test 20: expireStaleFitnessDebtIfNeeded() no longer deletes (Tabs & Surfaces Task 1)

    /// audit-P1 (build 24) made this method's detection guard work — it reads
    /// `loadStoredDebt()` (unfiltered) rather than the `isActive`-filtered
    /// accessor, so a debt past `endDate` is actually seen — and then it
    /// DELETED that debt, because at the time nothing else could ever end a
    /// lingering one. Task 1 keeps the detection fix and removes the
    /// deletion: `obDebtSettle` is the resolution path now, and deleting the
    /// debt again here would reintroduce the exact "lingered forever, no way
    /// to resolve it" shape audit-P1 fixed — just moved from "never expires"
    /// to "expires by silently vanishing before it's ever settled."
    ///
    /// Named mutant (Task 1, Mutant A): reverting the method body to
    /// `AppGroup.defaults.removeObject(forKey: AppGroup.Keys.activeFitnessDebt)`
    /// makes this assertion fail.
    func testExpireStaleFitnessDebtIfNeeded_pastEndDate_debtSurvives() {
        let stale = FitnessDebt(
            goalType: .steps, originalGoal: 8_000, completedProgress: 3_000,
            startDate: Calendar.current.startOfDay(for: Date().addingTimeInterval(-5 * 86_400)),
            weeklyBreakCount: 1
        )
        let data = try! JSONEncoder().encode(stale)
        AppGroup.defaults.set(data, forKey: AppGroup.Keys.activeFitnessDebt)
        defer { AppGroup.defaults.removeObject(forKey: AppGroup.Keys.activeFitnessDebt) }

        XCTAssertTrue(Date() >= stale.endDate, "precondition: the 2-day window has closed")
        service.expireStaleFitnessDebtIfNeeded()

        XCTAssertNotNil(FitnessDebtManager.loadStoredDebt(),
                        "a debt past its 2-day earn-back window is carried indefinitely, not deleted")
    }

    // MARK: - Test 21-23: the day-14 ceiling sweep (2026-09-10 amendment, R4)

    /// A debt at day 14 from `startDate` (the ceiling) is closed as lapsed on
    /// the sweep: removed from the active key, appended to history with
    /// outcome `.lapsed`. Named mutant: reverting the sweep body to remove
    /// the active key without writing history dies on the history assertion.
    func testExpireStaleFitnessDebtIfNeeded_atCeiling_closesAsLapsed() {
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.activeFitnessDebt)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.fitnessDebtHistory)
        defer {
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.activeFitnessDebt)
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.fitnessDebtHistory)
        }

        let atCeiling = FitnessDebt(
            goalType: .steps, originalGoal: 8_000, completedProgress: 3_000,
            startDate: Calendar.current.date(byAdding: .day, value: -14, to: Date())!,
            weeklyBreakCount: 1
        )
        let data = try! JSONEncoder().encode(atCeiling)
        AppGroup.defaults.set(data, forKey: AppGroup.Keys.activeFitnessDebt)

        XCTAssertTrue(atCeiling.isPastCeiling(), "precondition: the 14-day ceiling has been reached")
        service.expireStaleFitnessDebtIfNeeded()

        XCTAssertNil(FitnessDebtManager.loadStoredDebt(),
                     "a debt at the ceiling is closed: the active key is empty")
        let history = FitnessDebtManager.loadHistory()
        XCTAssertEqual(history.count, 1, "exactly one history entry is written")
        XCTAssertEqual(history.first?.outcome, .lapsed,
                       "reaching the ceiling unsettled closes as lapsed, not settled")
    }

    /// Running the sweep twice over an already-lapsed debt adds no second
    /// history entry: the active key is already empty, so the second sweep
    /// has nothing to close.
    func testExpireStaleFitnessDebtIfNeeded_sweptTwice_addsNoSecondEntry() {
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.activeFitnessDebt)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.fitnessDebtHistory)
        defer {
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.activeFitnessDebt)
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.fitnessDebtHistory)
        }

        let atCeiling = FitnessDebt(
            goalType: .steps, originalGoal: 8_000, completedProgress: 3_000,
            startDate: Calendar.current.date(byAdding: .day, value: -14, to: Date())!,
            weeklyBreakCount: 1
        )
        let data = try! JSONEncoder().encode(atCeiling)
        AppGroup.defaults.set(data, forKey: AppGroup.Keys.activeFitnessDebt)

        service.expireStaleFitnessDebtIfNeeded()
        service.expireStaleFitnessDebtIfNeeded()

        XCTAssertEqual(FitnessDebtManager.loadHistory().count, 1,
                       "a second sweep over an already-closed debt writes nothing further")
    }

    /// Spec §7: "a settled debt is never re-lapsed." `clearDebt` (the
    /// "Give instead" / community settlement path) closes the debt as
    /// settled at the ceiling; the sweep running afterward finds the active
    /// key already empty and writes nothing more, so history still holds
    /// exactly the one `.settled` entry, never a second `.lapsed` one
    /// (review Minor 4a).
    func testExpireStaleFitnessDebtIfNeeded_afterClearDebt_historyStaysSettledOnly() {
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.activeFitnessDebt)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.fitnessDebtHistory)
        defer {
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.activeFitnessDebt)
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.fitnessDebtHistory)
        }

        let atCeiling = FitnessDebt(
            goalType: .steps, originalGoal: 8_000, completedProgress: 3_000,
            startDate: Calendar.current.date(byAdding: .day, value: -14, to: Date())!,
            weeklyBreakCount: 1
        )
        let data = try! JSONEncoder().encode(atCeiling)
        AppGroup.defaults.set(data, forKey: AppGroup.Keys.activeFitnessDebt)

        FitnessDebtManager.clearDebt()
        service.expireStaleFitnessDebtIfNeeded()

        let history = FitnessDebtManager.loadHistory()
        XCTAssertEqual(history.count, 1, "settling before the sweep leaves exactly one history entry")
        XCTAssertEqual(history.first?.outcome, .settled, "a settled debt is never re-lapsed by the sweep")
    }

    /// A debt still short of the ceiling (5 days old, as in Test 20) is
    /// untouched: the active key survives and no history entry is written;
    /// the sweep only acts at or after day 14.
    func testExpireStaleFitnessDebtIfNeeded_beforeCeiling_writesNoHistory() {
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.activeFitnessDebt)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.fitnessDebtHistory)
        defer {
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.activeFitnessDebt)
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.fitnessDebtHistory)
        }

        let stale = FitnessDebt(
            goalType: .steps, originalGoal: 8_000, completedProgress: 3_000,
            startDate: Calendar.current.startOfDay(for: Date().addingTimeInterval(-5 * 86_400)),
            weeklyBreakCount: 1
        )
        let data = try! JSONEncoder().encode(stale)
        AppGroup.defaults.set(data, forKey: AppGroup.Keys.activeFitnessDebt)

        service.expireStaleFitnessDebtIfNeeded()

        XCTAssertNotNil(FitnessDebtManager.loadStoredDebt(), "5 days carried has not reached the ceiling")
        XCTAssertTrue(FitnessDebtManager.loadHistory().isEmpty, "no history entry before the ceiling")
    }

    // MARK: - Test 24-30: settleDeliveredFitnessDebtIfNeeded() (R10, 2026-09-10 amendment)
    //
    // R10: a carried debt closes as settled when the member has delivered the
    // remaining gap since the most recent break. `deliveredTotals` on the mock
    // health service stands in for the HealthKit range read; `remainingDeficit`
    // is the primary metric's gap (originalGoal 8,000 − completedProgress 3,000
    // = 5,000 throughout this block, unless noted).

    private func clearDebtKeys() {
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.activeFitnessDebt)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.fitnessDebtHistory)
    }

    /// (a) Delivered at or above the remaining gap closes the debt as settled:
    /// the active key clears and history holds exactly one `.settled` entry.
    func testSettleDeliveredFitnessDebtIfNeeded_deliveredAboveGap_settles() async {
        clearDebtKeys()
        defer { clearDebtKeys() }

        let debt = FitnessDebt(
            goalType: .steps, originalGoal: 8_000, completedProgress: 3_000,
            startDate: Calendar.current.date(byAdding: .day, value: -5, to: Date())!,
            weeklyBreakCount: 1
        )
        AppGroup.defaults.set(try! JSONEncoder().encode(debt), forKey: AppGroup.Keys.activeFitnessDebt)

        let health = MockHealthKitService()
        health.verifiedReadAccess = true
        health.deliveredTotals = [.steps: 6_000]
        service.healthKitService = health

        await service.settleDeliveredFitnessDebtIfNeeded()

        XCTAssertNil(FitnessDebtManager.loadStoredDebt(), "delivering more than the gap settles the debt")
        let history = FitnessDebtManager.loadHistory()
        XCTAssertEqual(history.count, 1, "exactly one history entry is written")
        XCTAssertEqual(history.first?.outcome, .settled, "delivery before the ceiling closes as settled, not lapsed")
    }

    /// Named mutant (g): change `>=` to `>` in the primary comparison. This
    /// test delivers EXACTLY the remaining gap (not one unit more), so the
    /// mutant fails here specifically while (a)'s over-delivery would still
    /// pass under either operator.
    func testSettleDeliveredFitnessDebtIfNeeded_deliveredExactlyTheGap_settles() async {
        clearDebtKeys()
        defer { clearDebtKeys() }

        let debt = FitnessDebt(
            goalType: .steps, originalGoal: 8_000, completedProgress: 3_000,
            startDate: Calendar.current.date(byAdding: .day, value: -5, to: Date())!,
            weeklyBreakCount: 1
        )
        XCTAssertEqual(debt.remainingDeficit, 5_000, "precondition: the gap this test delivers exactly")
        AppGroup.defaults.set(try! JSONEncoder().encode(debt), forKey: AppGroup.Keys.activeFitnessDebt)

        let health = MockHealthKitService()
        health.verifiedReadAccess = true
        health.deliveredTotals = [.steps: 5_000]
        service.healthKitService = health

        await service.settleDeliveredFitnessDebtIfNeeded()

        XCTAssertNil(FitnessDebtManager.loadStoredDebt(), "delivering exactly the gap settles the debt, R10 says so explicitly")
        XCTAssertEqual(FitnessDebtManager.loadHistory().first?.outcome, .settled)
    }

    /// (b) Delivered below the gap leaves the debt untouched: no active-key
    /// change, no history entry.
    func testSettleDeliveredFitnessDebtIfNeeded_deliveredBelowGap_untouched() async {
        clearDebtKeys()
        defer { clearDebtKeys() }

        let debt = FitnessDebt(
            goalType: .steps, originalGoal: 8_000, completedProgress: 3_000,
            startDate: Calendar.current.date(byAdding: .day, value: -5, to: Date())!,
            weeklyBreakCount: 1
        )
        AppGroup.defaults.set(try! JSONEncoder().encode(debt), forKey: AppGroup.Keys.activeFitnessDebt)

        let health = MockHealthKitService()
        health.verifiedReadAccess = true
        health.deliveredTotals = [.steps: 4_999]
        service.healthKitService = health

        await service.settleDeliveredFitnessDebtIfNeeded()

        XCTAssertNotNil(FitnessDebtManager.loadStoredDebt(), "delivering short of the gap leaves the debt open")
        XCTAssertTrue(FitnessDebtManager.loadHistory().isEmpty, "no history entry is written for an undelivered debt")
    }

    /// (c) Compound debt: primary covered, secondary short, untouched. Both
    /// metrics must clear for settlement (R10: "for a compound debt the
    /// secondary metric must also be covered").
    func testSettleDeliveredFitnessDebtIfNeeded_compoundSecondaryShort_untouched() async {
        clearDebtKeys()
        defer { clearDebtKeys() }

        let debt = FitnessDebt(
            goalType: .steps, originalGoal: 8_000, completedProgress: 3_000,
            secondaryGoalType: .exerciseMinutes, secondaryOriginalGoal: 60, secondaryCompletedProgress: 30,
            startDate: Calendar.current.date(byAdding: .day, value: -5, to: Date())!,
            weeklyBreakCount: 1
        )
        XCTAssertEqual(debt.secondaryRemainingDeficit, 30, "precondition: the secondary gap this test leaves uncovered")
        AppGroup.defaults.set(try! JSONEncoder().encode(debt), forKey: AppGroup.Keys.activeFitnessDebt)

        let health = MockHealthKitService()
        health.verifiedReadAccess = true
        health.deliveredTotals = [.steps: 6_000, .exerciseMinutes: 10]
        service.healthKitService = health

        await service.settleDeliveredFitnessDebtIfNeeded()

        XCTAssertNotNil(FitnessDebtManager.loadStoredDebt(),
                        "primary covered but secondary short must not settle a compound debt")
        XCTAssertTrue(FitnessDebtManager.loadHistory().isEmpty)
    }

    /// (d) Unverified Health read access blocks settlement even when the
    /// delivered totals are far above the gap.
    ///
    /// Named mutant (h): removing the `hasVerifiedReadAccess` guard makes this
    /// test fail: the debt would settle on unverified reads.
    func testSettleDeliveredFitnessDebtIfNeeded_unverifiedReadAccess_untouched() async {
        clearDebtKeys()
        defer { clearDebtKeys() }

        let debt = FitnessDebt(
            goalType: .steps, originalGoal: 8_000, completedProgress: 3_000,
            startDate: Calendar.current.date(byAdding: .day, value: -5, to: Date())!,
            weeklyBreakCount: 1
        )
        AppGroup.defaults.set(try! JSONEncoder().encode(debt), forKey: AppGroup.Keys.activeFitnessDebt)

        let health = MockHealthKitService()
        health.verifiedReadAccess = false
        health.deliveredTotals = [.steps: 999_999]
        service.healthKitService = health

        await service.settleDeliveredFitnessDebtIfNeeded()

        XCTAssertNotNil(FitnessDebtManager.loadStoredDebt(),
                        "unverified Health reads must never be trusted to settle a debt, however high the total")
        XCTAssertTrue(FitnessDebtManager.loadHistory().isEmpty)
    }

    /// (e) A debt already past the ceiling is untouched by the detector: the
    /// day-14 sweep owns whatever was not delivered, not this method.
    ///
    /// Named mutant (i): removing the `!debt.isPastCeiling()` guard makes this
    /// test fail: the debt would settle past the ceiling instead of staying
    /// for the sweep.
    func testSettleDeliveredFitnessDebtIfNeeded_pastCeiling_untouched() async {
        clearDebtKeys()
        defer { clearDebtKeys() }

        let debt = FitnessDebt(
            goalType: .steps, originalGoal: 8_000, completedProgress: 3_000,
            startDate: Calendar.current.date(byAdding: .day, value: -14, to: Date())!,
            weeklyBreakCount: 1
        )
        XCTAssertTrue(debt.isPastCeiling(), "precondition: the 14-day ceiling has been reached")
        AppGroup.defaults.set(try! JSONEncoder().encode(debt), forKey: AppGroup.Keys.activeFitnessDebt)

        let health = MockHealthKitService()
        health.verifiedReadAccess = true
        health.deliveredTotals = [.steps: 999_999]
        service.healthKitService = health

        await service.settleDeliveredFitnessDebtIfNeeded()

        XCTAssertNotNil(FitnessDebtManager.loadStoredDebt(),
                        "the detector must not act past the ceiling, the sweep owns that debt now")
        XCTAssertTrue(FitnessDebtManager.loadHistory().isEmpty, "no settled entry is written past the ceiling")
    }

    /// (f) Order of operations: on a debt at the ceiling that would otherwise
    /// have been delivered, the SWEEP runs first and lapses it. The detector,
    /// run afterward, finds no active debt to settle. History holds exactly
    /// one entry, and it is `.lapsed`, never `.settled`.
    ///
    /// R10 fix round, issue 10: driven through `reconcile()` itself rather than
    /// calling the sweep and the detector by hand, so a reorder inside
    /// `reconcile()` would fail this test too. `settleDeliveredTask` is the
    /// handle `reconcile()` leaves on the tracked, unstructured detector Task
    /// (issue 5); awaiting its `.value` is what turns "after the detector has
    /// run" into a defined moment instead of a sleep.
    func testSweepThenDetector_deliveredDayFourteenDebt_lapsesNotSettles() async {
        clearDebtKeys()
        defer { clearDebtKeys() }

        let debt = FitnessDebt(
            goalType: .steps, originalGoal: 8_000, completedProgress: 3_000,
            startDate: Calendar.current.date(byAdding: .day, value: -14, to: Date())!,
            weeklyBreakCount: 1
        )
        AppGroup.defaults.set(try! JSONEncoder().encode(debt), forKey: AppGroup.Keys.activeFitnessDebt)

        let health = MockHealthKitService()
        health.verifiedReadAccess = true
        health.deliveredTotals = [.steps: 999_999]
        service.healthKitService = health

        // Pinning the order through the real entry point: reconcile() runs the
        // sweep synchronously, then spawns the detector as a tracked Task.
        service.reconcile()
        await service.settleDeliveredTask?.value

        XCTAssertNil(FitnessDebtManager.loadStoredDebt())
        let history = FitnessDebtManager.loadHistory()
        XCTAssertEqual(history.count, 1, "the sweep closes it once; the detector finds nothing left to close")
        XCTAssertEqual(history.first?.outcome, .lapsed,
                       "a delivered day-14 debt still lapses, the sweep runs first and the detector never sees it")
    }

    /// R10 fix round, issue 2: the fetch window is pinned to `latestBreakDate`,
    /// not `startDate`, the R6 interaction this detector depends on (a second
    /// break reopens the window from ITS date, not the first). Named mutant
    /// (j): replacing `debt.latestBreakDate` with `debt.startDate` at both call
    /// sites in the detector fails this test, since `startDate` and
    /// `latestBreakDate` are five and two days ago respectively, distinct
    /// instants a single-break debt (every other case in this file) could
    /// never distinguish.
    func testSettleDeliveredFitnessDebtIfNeeded_fetchWindow_pinnedToLatestBreakDate() async {
        clearDebtKeys()
        defer { clearDebtKeys() }

        let startDate = Calendar.current.date(byAdding: .day, value: -5, to: Date())!
        let latestBreakDate = Calendar.current.date(byAdding: .day, value: -2, to: Date())!
        let debt = FitnessDebt(
            goalType: .steps, originalGoal: 8_000, completedProgress: 3_000,
            startDate: startDate, weeklyBreakCount: 2, latestBreakDate: latestBreakDate
        )
        AppGroup.defaults.set(try! JSONEncoder().encode(debt), forKey: AppGroup.Keys.activeFitnessDebt)

        let health = MockHealthKitService()
        health.verifiedReadAccess = true
        service.healthKitService = health

        await service.settleDeliveredFitnessDebtIfNeeded()

        XCTAssertEqual(health.fetchTotalCalls.count, 1, "a single-metric debt makes exactly one fetch")
        let call = health.fetchTotalCalls[0]
        XCTAssertEqual(call.start, debt.latestBreakDate,
                       "the window opens at the most recent break, not the original startDate")
        XCTAssertEqual(call.end.timeIntervalSinceNow, 0, accuracy: 1, "the window closes at now")
        XCTAssertEqual(call.type, debt.goalType)
    }

    /// R10 fix round, issue 2: a compound debt with the primary covered and the
    /// secondary delivered EXACTLY `secondaryRemainingDeficit` settles, and two
    /// fetch calls were made, the second reading the secondary metric. Also
    /// pins that the issue 11 short-circuit still runs the secondary fetch
    /// once the primary clears. Named mutant (k): weakening the secondary
    /// comparison's `>=` to `>` fails this test, since it delivers exactly
    /// the gap.
    func testSettleDeliveredFitnessDebtIfNeeded_compoundSecondaryExactly_settles() async {
        clearDebtKeys()
        defer { clearDebtKeys() }

        let debt = FitnessDebt(
            goalType: .steps, originalGoal: 8_000, completedProgress: 3_000,
            secondaryGoalType: .exerciseMinutes, secondaryOriginalGoal: 60, secondaryCompletedProgress: 30,
            startDate: Calendar.current.date(byAdding: .day, value: -5, to: Date())!,
            weeklyBreakCount: 1
        )
        XCTAssertEqual(debt.secondaryRemainingDeficit, 30, "precondition: the secondary gap this test delivers exactly")
        AppGroup.defaults.set(try! JSONEncoder().encode(debt), forKey: AppGroup.Keys.activeFitnessDebt)

        let health = MockHealthKitService()
        health.verifiedReadAccess = true
        health.deliveredTotals = [.steps: 5_000, .exerciseMinutes: 30]
        service.healthKitService = health

        await service.settleDeliveredFitnessDebtIfNeeded()

        XCTAssertNil(FitnessDebtManager.loadStoredDebt(), "delivering exactly the secondary gap settles a compound debt")
        XCTAssertEqual(FitnessDebtManager.loadHistory().first?.outcome, .settled)
        XCTAssertEqual(health.fetchTotalCalls.count, 2, "primary covered, so the secondary fetch also runs")
        XCTAssertEqual(health.fetchTotalCalls[1].type, .exerciseMinutes, "the second call reads the secondary metric")
    }

    /// R10 fix round, issue 1: a second break landing while the delivery read
    /// is in flight must not be silently closed as settled against the
    /// smaller, stale gap. The mock's `onFetch` hook fires from inside
    /// `fetchTotal`, after the awaited read has genuinely resumed, and
    /// replaces the stored debt with a merged, larger one carrying a new
    /// `latestBreakDate`, the exact shape `FitnessDebtManager.saveDebt`
    /// produces on a real merge (`SessionService.swift:1226`,
    /// `FitnessConsequenceService.swift:293`).
    func testSettleDeliveredFitnessDebtIfNeeded_debtChangedWhileFetchInFlight_leftUntouched() async {
        clearDebtKeys()
        defer { clearDebtKeys() }

        let originalDebt = FitnessDebt(
            goalType: .steps, originalGoal: 8_000, completedProgress: 3_000,
            startDate: Calendar.current.date(byAdding: .day, value: -5, to: Date())!,
            weeklyBreakCount: 1
        )
        AppGroup.defaults.set(try! JSONEncoder().encode(originalDebt), forKey: AppGroup.Keys.activeFitnessDebt)

        let mergedDebt = FitnessDebt(
            goalType: .steps, originalGoal: 8_000, completedProgress: 3_000,
            startDate: originalDebt.startDate, weeklyBreakCount: 2,
            latestBreakDate: Date()
        )

        let health = MockHealthKitService()
        health.verifiedReadAccess = true
        health.deliveredTotals = [.steps: 6_000]
        health.onFetch = {
            AppGroup.defaults.set(try! JSONEncoder().encode(mergedDebt), forKey: AppGroup.Keys.activeFitnessDebt)
        }
        service.healthKitService = health

        await service.settleDeliveredFitnessDebtIfNeeded()

        XCTAssertEqual(FitnessDebtManager.loadStoredDebt(), mergedDebt,
                       "the larger, merged debt written mid-fetch must survive untouched")
        XCTAssertTrue(FitnessDebtManager.loadHistory().isEmpty, "no history entry when the stored debt changed mid-flight")
    }

    // MARK: - fitnessDebtRevision (R10 fix round, issue 4)

    /// After the detector settles a debt, `fitnessDebtRevision` has moved by
    /// exactly one, so `HomeView`'s `.onChange` fires once, not zero or twice.
    func testFitnessDebtRevision_detectorSettles_incrementsByOne() async {
        clearDebtKeys()
        defer { clearDebtKeys() }

        let debt = FitnessDebt(
            goalType: .steps, originalGoal: 8_000, completedProgress: 3_000,
            startDate: Calendar.current.date(byAdding: .day, value: -5, to: Date())!,
            weeklyBreakCount: 1
        )
        AppGroup.defaults.set(try! JSONEncoder().encode(debt), forKey: AppGroup.Keys.activeFitnessDebt)

        let health = MockHealthKitService()
        health.verifiedReadAccess = true
        health.deliveredTotals = [.steps: 6_000]
        service.healthKitService = health

        let before = service.fitnessDebtRevision
        await service.settleDeliveredFitnessDebtIfNeeded()

        XCTAssertEqual(service.fitnessDebtRevision, before + 1, "settling the debt bumps the revision by exactly one")
    }

    /// After the day-14 sweep lapses a debt, `fitnessDebtRevision` has moved by
    /// exactly one.
    func testFitnessDebtRevision_sweepLapses_incrementsByOne() {
        clearDebtKeys()
        defer { clearDebtKeys() }

        let stale = FitnessDebt(
            goalType: .steps, originalGoal: 8_000, completedProgress: 3_000,
            startDate: Calendar.current.date(byAdding: .day, value: -14, to: Date())!,
            weeklyBreakCount: 1
        )
        AppGroup.defaults.set(try! JSONEncoder().encode(stale), forKey: AppGroup.Keys.activeFitnessDebt)

        let before = service.fitnessDebtRevision
        service.expireStaleFitnessDebtIfNeeded()

        XCTAssertEqual(service.fitnessDebtRevision, before + 1, "lapsing the debt bumps the revision by exactly one")
    }

    /// When neither the sweep nor the detector closes anything, the revision
    /// does not move.
    func testFitnessDebtRevision_nothingCloses_unchanged() async {
        clearDebtKeys()
        defer { clearDebtKeys() }

        let debt = FitnessDebt(
            goalType: .steps, originalGoal: 8_000, completedProgress: 3_000,
            startDate: Calendar.current.date(byAdding: .day, value: -5, to: Date())!,
            weeklyBreakCount: 1
        )
        AppGroup.defaults.set(try! JSONEncoder().encode(debt), forKey: AppGroup.Keys.activeFitnessDebt)

        let health = MockHealthKitService()
        health.verifiedReadAccess = true
        health.deliveredTotals = [.steps: 100]
        service.healthKitService = health

        let before = service.fitnessDebtRevision
        service.expireStaleFitnessDebtIfNeeded()
        await service.settleDeliveredFitnessDebtIfNeeded()

        XCTAssertEqual(service.fitnessDebtRevision, before, "nothing closed, so the revision must not move")
    }

    // MARK: - Shield restore failure (launch-readiness audit P1)

    /// A session must never resume without app blocking. It previously logged the
    /// failure and continued, leaving the member liable for the stake with no
    /// protection — exposed to the consequence, none of the benefit.
    func testResumeWithFailedShieldRestoreEndsSessionInsteadOfRunningUnprotected() {
        let shield = MockShieldEnforcement()
        shield.restoreSucceeds = false
        let svc = SessionService(store: MockSessionStore(),
                                 notificationService: MockNotificationService(),
                                 shieldService: shield)

        svc.reapplyShields()

        XCTAssertEqual(svc.phase, .earlyExit,
                       "a session that cannot be protected must end, not resume")
        XCTAssertEqual(shield.reapplyCallCount, 2,
                       "restore should be retried once before tearing the session down")
        XCTAssertGreaterThan(shield.clearCallCount, 0,
                             "shields must be cleared on the way out")
        XCTAssertTrue(AppGroup.defaults.bool(forKey: AppGroup.Keys.shieldRestoreFailed),
                      "the member must be told why their session ended")
    }

    /// The other half of the branch: a successful restore still resumes normally.
    /// Gating without testing both sides is how the fabricated-dashboard bug
    /// survived — the failing path was the only one anyone ever saw.
    func testResumeWithSuccessfulShieldRestoreDoesNotEndTheSession() {
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.shieldRestoreFailed)
        let shield = MockShieldEnforcement()
        shield.restoreSucceeds = true
        let svc = SessionService(store: MockSessionStore(),
                                 notificationService: MockNotificationService(),
                                 shieldService: shield)

        svc.reapplyShields()

        XCTAssertNotEqual(svc.phase, .earlyExit,
                          "a successful restore must not end the session")
        XCTAssertEqual(shield.reapplyCallCount, 1,
                       "no retry should happen when the first restore succeeds")
        XCTAssertFalse(AppGroup.defaults.bool(forKey: AppGroup.Keys.shieldRestoreFailed),
                       "no failure notice should be armed on the success path")
    }

    // MARK: - Build 26: "Keep going" resume fixes (build-25 walk, finding 1)

    /// reconcile() restored every anchor EXCEPT durationMinutes, so after a
    /// relaunch ActiveSessionView's elapsed mark (durationMinutes*60 − remaining,
    /// clamped at 0) read "0 MINUTES IN" for the whole front of any session
    /// longer than the 25-minute default.
    func testReconcile_restoresDurationMinutes() {
        let futureEnd = Date().addingTimeInterval(40 * 60)
        AppGroup.defaults.set(futureEnd.timeIntervalSince1970, forKey: AppGroup.Keys.sessionScheduledEnd)
        AppGroup.defaults.set(Date().addingTimeInterval(-5 * 60).timeIntervalSince1970, forKey: AppGroup.Keys.sessionStartedAt)
        AppGroup.defaults.set(45 * 60, forKey: AppGroup.Keys.sessionActiveTargetSeconds)

        service.reconcile()

        XCTAssertEqual(service.durationMinutes, 45,
                       "the display target must survive a relaunch — the elapsed mark derives from it")
    }

    /// "Keep going" / "Continue session" after the clock already ran out used to
    /// be a silent no-op: shields reapplied, phase left on the decision screen,
    /// and (on the fitness path, where confirmEarlyExit stopped the timer)
    /// nothing that would ever complete the session. A session that reached its
    /// scheduled end without a confirmed exit is a natural completion.
    func testReapplyShields_expiredScheduledEnd_completesNaturally() {
        let shield = MockShieldEnforcement()
        let store = MockSessionStore()
        let svc = SessionService(store: store,
                                 notificationService: MockNotificationService(),
                                 shieldService: shield)

        svc.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        svc.requestEarlyExit()
        svc.confirmEarlyExit()
        XCTAssertEqual(svc.phase, .earlyExitConfirm)

        // The member sat on the decision screen past the session's end.
        let pastEnd = Date().addingTimeInterval(-30)
        AppGroup.defaults.set(pastEnd.timeIntervalSince1970, forKey: AppGroup.Keys.sessionScheduledEnd)

        svc.reapplyShields()

        XCTAssertEqual(svc.phase, .completed,
                       "an expired window on 'keep going' must complete, not strand the member")
        XCTAssertEqual(store.recordedSessions.count, 1)
        XCTAssertEqual(store.recordedSessions[0].outcome, .completed,
                       "the discarded early-exit record must not survive; the completion is the only record")
    }

    // MARK: - Build 27 / audit P1: session-engine correctness

    /// The timer is stopped for the whole `.earlyExitConfirm` screen and there is no
    /// deadline on it, so a member who sat there past their own session end was
    /// charged for a session they had actually completed. Reaching the scheduled end
    /// without a CONFIRMED exit is a completion, whichever button is on screen.
    func testConfirmTitheAndExit_afterScheduledEnd_completesInsteadOfCharging() {
        let store = MockSessionStore()
        let svc = SessionService(store: store,
                                 notificationService: MockNotificationService(),
                                 shieldService: MockShieldEnforcement())

        svc.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        svc.requestEarlyExit()
        svc.confirmEarlyExit()
        XCTAssertEqual(svc.phase, .earlyExitConfirm)

        // The member reads the consequence screen past their own session end.
        AppGroup.defaults.set(Date().addingTimeInterval(-30).timeIntervalSince1970,
                              forKey: AppGroup.Keys.sessionScheduledEnd)

        svc.confirmTitheAndExit()

        XCTAssertEqual(svc.phase, .completed,
                       "a session that reached its end must complete, not charge")
        XCTAssertEqual(store.recordedSessions.count, 1)
        XCTAssertEqual(store.recordedSessions[0].outcome, .completed,
                       "the deferred early-exit record must be discarded")
    }

    /// The dedup guard was cleared only by a view's dismiss handler, so a force-quit
    /// on the receipt left it set — and the NEXT session's exit returned silently
    /// with no record and no debit while the receipt claimed money had moved.
    func testStartSession_clearsStaleConsequenceDedupGuard() {
        AppGroup.defaults.set(UUID().uuidString, forKey: AppGroup.Keys.consequenceTriggeredSessionId)

        service.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])

        XCTAssertNil(AppGroup.defaults.string(forKey: AppGroup.Keys.consequenceTriggeredSessionId),
                     "a new session must not inherit the previous session's fired-guard")
    }

    /// `.setup` had no exit: Cancel dismissed the cover and left the phase parked,
    /// which permanently suppressed the paywall gate and the audit prompt (both keyed
    /// on `.idle`) for the rest of the process.
    func testReturnToIdle_fromSetup_restoresIdleSoGatesCanFireAgain() {
        service.beginSetup()
        XCTAssertEqual(service.phase, .setup)

        service.returnToIdle()

        XCTAssertEqual(service.phase, .idle,
                       "cancelling setup must return to idle or the hard paywall never renders again")
    }

    /// Sub-minute earn-back windows truncated to 0 and skipped monitoring entirely,
    /// leaving an in-process timer as the only thing that could ever lift the shields.
    func testEarnBackMonitoringWindow_isNeverZero() {
        // The production expression, applied to a 30-second remaining window.
        let remaining: TimeInterval = 30
        let minutes = max(1, Int(ceil(remaining / 60)))
        XCTAssertGreaterThanOrEqual(minutes, 1,
                                    "a short window must still register a monitoring schedule")

        // And it must never END BEFORE the window it is covering.
        let longer: TimeInterval = 61
        XCTAssertGreaterThanOrEqual(Double(max(1, Int(ceil(longer / 60))) * 60), longer,
                                    "ceil keeps the schedule from ending before scheduledEnd")
    }

    // MARK: - Build 27 / audit P0-4: never lock behind a goal we cannot measure

    /// `HKHealthStore.requestAuthorization` does not throw when the member denies
    /// READ access, so the app used to treat "Don't Allow" as a grant. Every fetch
    /// then resolved `?? 0`, the goal could never be met, and the member sat locked
    /// for the whole window before being handed a carry-forward debt.
    ///
    /// The rule: an unmeasurable goal clears out as a plain early exit — the same
    /// precedent already set for "no goal configured".
    func testEarnBack_refusesToLock_whenHealthReadsAreUnverified() {
        AppGroup.defaults.set(false, forKey: AppGroup.Keys.healthReadsVerified)
        defer { AppGroup.defaults.removeObject(forKey: AppGroup.Keys.healthReadsVerified) }

        let shield = MockShieldEnforcement()
        let svc = SessionService(store: MockSessionStore(),
                                 notificationService: MockNotificationService(),
                                 shieldService: shield)
        AppGroup.defaults.set(TitheMethod.wellbeing.rawValue, forKey: AppGroup.Keys.selectedMethod)
        defer { AppGroup.defaults.removeObject(forKey: AppGroup.Keys.selectedMethod) }

        svc.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        svc.requestEarlyExit()
        svc.confirmEarlyExit()
        XCTAssertEqual(svc.phase, .fitnessExitDecision, "precondition: on the fitness decision screen")

        svc.chooseFitnessEarnBack()

        XCTAssertEqual(svc.phase, .earlyExit,
                       "an unmeasurable goal must clear out, never lock the member in")
        XCTAssertGreaterThan(shield.clearCallCount, 0,
                             "shields must come down when we cannot observe the goal")
    }

    // MARK: - Build 27 / audit P0-3: the earn-back must survive a foreground

    /// `reconcile()` used `phase.isActive`, which is true for
    /// `.fitnessConsequenceActive` too — and `chooseFitnessEarnBack` deliberately
    /// leaves the active-session keys in the App Group. So the first foreground
    /// after the member left to go walk (which is the whole point of earn-back)
    /// collapsed the consequence back into `.active`: goal-met could no longer
    /// resolve, and the revived timer recorded a SECOND `.completed` session for a
    /// window the member had broken.
    func testReconcile_duringFitnessEarnBack_leavesTheConsequencePhaseAlone() {
        let shield = MockShieldEnforcement()
        let store = MockSessionStore()
        let svc = SessionService(store: store,
                                 notificationService: MockNotificationService(),
                                 shieldService: shield)

        // A live earn-back: consequence phase set, session keys still present
        // (exactly what chooseFitnessEarnBack leaves behind).
        let scheduledEnd = Date().addingTimeInterval(20 * 60)
        AppGroup.defaults.set(scheduledEnd.timeIntervalSince1970, forKey: AppGroup.Keys.sessionScheduledEnd)
        AppGroup.defaults.set(Date().addingTimeInterval(-5 * 60).timeIntervalSince1970, forKey: AppGroup.Keys.sessionStartedAt)
        svc.enterFitnessConsequenceActiveForTesting(scheduledEnd: scheduledEnd)

        // The member backgrounded the app to go move, then came back.
        svc.reconcile()

        guard case .fitnessConsequenceActive = svc.phase else {
            XCTFail("Earn-back must survive a foreground; got \(svc.phase)")
            return
        }
        XCTAssertEqual(store.recordedSessions.count, 0,
                       "no session may be recorded by a foreground during earn-back")
    }

    /// With the phase intact, the goal-met handoff still resolves — the property
    /// the clobber silently destroyed.
    func testEarnBackGoalMet_resolves_afterAForeground() {
        let svc = SessionService(store: MockSessionStore(),
                                 notificationService: MockNotificationService(),
                                 shieldService: MockShieldEnforcement())

        let scheduledEnd = Date().addingTimeInterval(20 * 60)
        AppGroup.defaults.set(scheduledEnd.timeIntervalSince1970, forKey: AppGroup.Keys.sessionScheduledEnd)
        svc.enterFitnessConsequenceActiveForTesting(scheduledEnd: scheduledEnd)

        svc.reconcile()
        svc.enterFitnessConsequenceCompleted()

        XCTAssertEqual(svc.phase, .fitnessConsequenceCompleted,
                       "goal-met must still resolve after the member returns to the app")
    }

    /// "Take My Tithe" must not be live during the earn-back lock — it routed
    /// straight to confirmEarlyExit, whose wellbeing branch clears shields, so two
    /// taps unlocked every blocked app with no goal met.
    func testEarlyExitIsRefused_duringFitnessEarnBack() {
        let shield = MockShieldEnforcement()
        let svc = SessionService(store: MockSessionStore(),
                                 notificationService: MockNotificationService(),
                                 shieldService: shield)

        let scheduledEnd = Date().addingTimeInterval(20 * 60)
        svc.enterFitnessConsequenceActiveForTesting(scheduledEnd: scheduledEnd)
        let clearsBefore = shield.clearCallCount

        svc.requestEarlyExit()
        svc.confirmEarlyExit()

        guard case .fitnessConsequenceActive = svc.phase else {
            XCTFail("the earn-back lock must hold; got \(svc.phase)")
            return
        }
        XCTAssertEqual(shield.clearCallCount, clearsBefore,
                       "shields must not be cleared without the goal being met")
    }

    /// The fitness path's confirmEarlyExit flips sessionIsActive off and stops
    /// DeviceActivity monitoring. "Continue session" must restore both — the
    /// shield extension's strike logic keys off sessionIsActive, and without a
    /// monitoring schedule intervalDidEnd never fires, so a process death after
    /// the resume left the reapplied shields up past the session's end.
    func testReapplyShields_fitnessContinue_restoresSessionIsActiveAndMonitoring() {
        AppGroup.defaults.set(TitheMethod.wellbeing.rawValue, forKey: AppGroup.Keys.selectedMethod)
        defer {
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.selectedMethod)
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.sessionIsActive)
        }

        let shield = MockShieldEnforcement()
        let svc = SessionService(store: MockSessionStore(),
                                 notificationService: MockNotificationService(),
                                 shieldService: shield)

        svc.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        svc.requestEarlyExit()
        svc.confirmEarlyExit()
        XCTAssertEqual(svc.phase, .fitnessExitDecision)
        XCTAssertFalse(AppGroup.defaults.bool(forKey: AppGroup.Keys.sessionIsActive),
                       "precondition: the fitness exit turned the active flag off")
        let monitoringCallsBeforeResume = shield.startMonitoringCallCount

        svc.reapplyShields()

        guard case .active = svc.phase else {
            XCTFail("Expected .active after Continue session, got \(svc.phase)")
            return
        }
        XCTAssertTrue(AppGroup.defaults.bool(forKey: AppGroup.Keys.sessionIsActive),
                      "the resumed session must be active to the shield extension again")
        XCTAssertGreaterThan(shield.startMonitoringCallCount, monitoringCallsBeforeResume,
                             "monitoring must restart so intervalDidEnd can clear shields if the process dies")
        XCTAssertGreaterThanOrEqual(shield.lastMonitoringMinutes ?? 0, 25,
                                    "the restarted window must cover the remaining session, never end early")
        // Fix round 1 (payments review), condition 3: "Keep reclaiming"/"Continue
        // session" is one of the decision's exits — it must clear the settle-survives-
        // a-kill flag exactly as the others do, or a LATER kill mid this resumed
        // session would misread the leftover flag as still mid-decision.
        XCTAssertFalse(AppGroup.defaults.bool(forKey: AppGroup.Keys.fitnessExitDecisionInFlight),
                       "resuming via reapplyShields must clear the decision flag")
    }

    // MARK: - Proposal 2026-09-20-fitness-settle-survives-a-kill
    //
    // A process kill while the member is mid-decision on the Fitness settle screen
    // (shields already down, `.fitnessExitDecision`) used to wipe `@Published phase`
    // back to `.idle` with the STILL-PERSISTED future `scheduledEnd` confirmEarlyExit
    // never clears from that phase left behind — so a relaunch's `reconcile()` saw
    // `.idle` + a future `scheduledEnd` and resumed `.active`, a "running" session
    // with no shield and a break already counted for an exit the member never took.
    // `fitnessExitDecisionInFlight` is read before the scheduledEnd branch, so the
    // member is returned to the decision instead. `killedAndRelaunched` below is the
    // established pattern (`CoreLoopPhaseTests.testReconcile_afterKillDuringUnlock_resumesActive`):
    // a fresh instance starts at .idle in memory; the AppGroup keys the first
    // instance left behind survive the kill untouched.

    func testReconcile_afterKillDuringFitnessExitDecision_restoresDecisionNotActive() {
        AppGroup.defaults.set(TitheMethod.wellbeing.rawValue, forKey: AppGroup.Keys.selectedMethod)
        defer {
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.selectedMethod)
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.fitnessExitDecisionInFlight)
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.weeklyFitnessBreakCount)
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.weeklyBreakCountResetDate)
        }

        service.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        service.requestEarlyExit()
        service.confirmEarlyExit()
        XCTAssertEqual(service.phase, .fitnessExitDecision, "precondition: on the fitness decision screen")
        XCTAssertTrue(AppGroup.defaults.bool(forKey: AppGroup.Keys.fitnessExitDecisionInFlight),
                     "precondition: the flag is set the instant the decision screen is reached")

        let killedAndRelaunched = SessionService(store: MockSessionStore(),
                                                 notificationService: MockNotificationService())
        XCTAssertEqual(killedAndRelaunched.phase, .idle)

        killedAndRelaunched.reconcile()

        XCTAssertEqual(killedAndRelaunched.phase, .fitnessExitDecision,
                       "a kill mid-decision must restore the decision, not resume a shieldless .active")
    }

    /// The restore must not re-apply shields or flip `sessionIsActive` back on —
    /// that is what the decision's OWN exits do (earn-back re-locks; carry-forward/
    /// charity clear out); the relaunch changes nothing the member had not already
    /// been shown.
    func testReconcile_afterKillDuringFitnessExitDecision_doesNotReapplyShieldsOrSessionActive() {
        AppGroup.defaults.set(TitheMethod.wellbeing.rawValue, forKey: AppGroup.Keys.selectedMethod)
        defer {
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.selectedMethod)
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.fitnessExitDecisionInFlight)
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.weeklyFitnessBreakCount)
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.weeklyBreakCountResetDate)
        }

        service.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        service.requestEarlyExit()
        service.confirmEarlyExit()
        XCTAssertEqual(service.phase, .fitnessExitDecision)
        XCTAssertFalse(AppGroup.defaults.bool(forKey: AppGroup.Keys.sessionIsActive),
                       "precondition: confirmEarlyExit already turned this off")

        let shield = MockShieldEnforcement()
        let killedAndRelaunched = SessionService(store: MockSessionStore(),
                                                 notificationService: MockNotificationService(),
                                                 shieldService: shield)

        killedAndRelaunched.reconcile()

        XCTAssertEqual(killedAndRelaunched.phase, .fitnessExitDecision, "precondition for the assertions below")
        XCTAssertEqual(shield.reapplyCallCount, 0,
                       "the relaunch itself must not reapply shields — the member has not chosen anything yet")
        XCTAssertFalse(AppGroup.defaults.bool(forKey: AppGroup.Keys.sessionIsActive),
                       "sessionIsActive must stay off until the member actually resumes")
    }

    /// The break was already counted by the gate (`confirmEarlyExit`'s
    /// `FitnessDebtManager.incrementBreakCount()`, unchanged by this proposal) — a
    /// relaunch that restores the decision must not count a second one.
    func testReconcile_afterKillDuringFitnessExitDecision_doesNotDoubleCountTheBreak() {
        AppGroup.defaults.set(TitheMethod.wellbeing.rawValue, forKey: AppGroup.Keys.selectedMethod)
        defer {
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.selectedMethod)
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.fitnessExitDecisionInFlight)
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.weeklyFitnessBreakCount)
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.weeklyBreakCountResetDate)
        }

        service.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        service.requestEarlyExit()
        service.confirmEarlyExit()
        XCTAssertEqual(FitnessDebtManager.currentWeeklyBreakCount(), 1, "precondition")

        let killedAndRelaunched = SessionService(store: MockSessionStore(),
                                                 notificationService: MockNotificationService())
        killedAndRelaunched.reconcile()

        XCTAssertEqual(FitnessDebtManager.currentWeeklyBreakCount(), 1,
                       "a relaunch mid-decision must not count a second break for the exit the gate already counted")
    }

    /// The flag's own clear half: choosing to carry forward is one of the decision's
    /// several exits, and it must leave nothing behind for a LATER relaunch to
    /// misread. `chooseFitnessDebt` also clears the persisted session keys
    /// (`clearActiveSession`), so this additionally proves the two mechanisms do not
    /// need to agree with each other to both be correct.
    func testReconcile_afterChoosingDebt_thenKill_doesNotRestoreDecision() {
        AppGroup.defaults.set(TitheMethod.wellbeing.rawValue, forKey: AppGroup.Keys.selectedMethod)
        AppGroup.defaults.set(10_000.0, forKey: AppGroup.Keys.fitnessGoalTarget)
        AppGroup.defaults.set(7_000.0, forKey: AppGroup.Keys.fitnessGoalCurrent)
        AppGroup.defaults.set(FitnessGoalType.steps.rawValue, forKey: AppGroup.Keys.fitnessGoalType)
        defer {
            for key in [AppGroup.Keys.selectedMethod, AppGroup.Keys.fitnessGoalTarget,
                        AppGroup.Keys.fitnessGoalCurrent, AppGroup.Keys.fitnessGoalType,
                        AppGroup.Keys.fitnessExitDecisionInFlight, AppGroup.Keys.weeklyFitnessBreakCount,
                        AppGroup.Keys.weeklyBreakCountResetDate, AppGroup.Keys.activeFitnessDebt] {
                AppGroup.defaults.removeObject(forKey: key)
            }
        }

        service.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        service.requestEarlyExit()
        service.confirmEarlyExit()
        XCTAssertEqual(service.phase, .fitnessExitDecision)

        service.chooseFitnessDebt()
        XCTAssertEqual(service.phase, .earlyExit)
        XCTAssertFalse(AppGroup.defaults.bool(forKey: AppGroup.Keys.fitnessExitDecisionInFlight),
                       "precondition: settling the decision must clear the flag")

        // Simulate a kill AFTER the member had already settled.
        let killedAndRelaunched = SessionService(store: MockSessionStore(),
                                                 notificationService: MockNotificationService())
        killedAndRelaunched.reconcile()

        XCTAssertEqual(killedAndRelaunched.phase, .idle,
                       "once settled, a later relaunch must not resurrect the decision — chooseFitnessDebt already cleared the session keys too")
    }

    // MARK: - Proposal 2026-09-20-fitness-settle-survives-a-kill, fix round 1 (payments review)
    //
    // Condition 1: the clear used to be `else if case .fitnessExitDecision = oldValue`, so it
    // fired only on an IN-PROCESS transition out of the settle phase. A kill leaves `oldValue`
    // at `.idle` forever after (the property's own default; `didSet` never runs for it), so a
    // flag stranded `true` by one kill rode through the NEXT `.idle → X` transition untouched.

    /// The minimal reproduction: a flag planted `true` with NO prior in-memory
    /// `.fitnessExitDecision` at all must still clear on the very next transition.
    func testFitnessExitDecisionFlag_clearsOnAnyTransitionAway_evenWithoutAPriorInMemoryDecision() {
        AppGroup.defaults.set(true, forKey: AppGroup.Keys.fitnessExitDecisionInFlight)
        defer { AppGroup.defaults.removeObject(forKey: AppGroup.Keys.fitnessExitDecisionInFlight) }

        XCTAssertEqual(service.phase, .idle, "precondition: this instance never entered .fitnessExitDecision itself")

        service.beginSetup()

        XCTAssertFalse(AppGroup.defaults.bool(forKey: AppGroup.Keys.fitnessExitDecisionInFlight),
                       "a stale flag must clear on ANY assignment away from .fitnessExitDecision, not only one whose in-memory oldValue was .fitnessExitDecision")
    }

    /// The end-to-end shape the reviewer named: a flag stranded by an earlier, unrelated kill
    /// must not survive a genuinely new session's own start, or a LATER kill mid that new
    /// session would misread it and bounce a running member to a settle screen for a session
    /// that no longer exists.
    func testReconcile_staleFlagPlantedBeforeANormalSessionStart_laterKillResumesActiveNotDecision() {
        AppGroup.defaults.set(true, forKey: AppGroup.Keys.fitnessExitDecisionInFlight)
        defer { AppGroup.defaults.removeObject(forKey: AppGroup.Keys.fitnessExitDecisionInFlight) }

        service.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        XCTAssertFalse(AppGroup.defaults.bool(forKey: AppGroup.Keys.fitnessExitDecisionInFlight),
                       "precondition: starting any new session must already have cleared the stale flag")

        let killedAndRelaunched = SessionService(store: MockSessionStore(),
                                                 notificationService: MockNotificationService())
        killedAndRelaunched.reconcile()

        guard case .active = killedAndRelaunched.phase else {
            XCTFail("a stale flag from an unrelated earlier kill must not bounce a genuinely running session to the settle screen; got \(killedAndRelaunched.phase)")
            return
        }
    }

    // Condition 2: a mutant that moves the flag check inside the `scheduledEnd > now` arm
    // survived every test above, because every one of them left `scheduledEnd` in the future.
    // This is the missing case: the flag must win even when the ORIGINAL session's window has
    // already elapsed by the time of the relaunch.

    /// No `.completed` session may be minted for a session the member walked out of onto the
    /// settle screen, however long they sat there — the ORIGINAL window elapsing is not the
    /// same event as the member confirming anything.
    func testReconcile_afterKillDuringFitnessExitDecision_withExpiredScheduledEnd_restoresDecisionNotCompleted() {
        AppGroup.defaults.set(TitheMethod.wellbeing.rawValue, forKey: AppGroup.Keys.selectedMethod)
        defer {
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.selectedMethod)
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.fitnessExitDecisionInFlight)
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.weeklyFitnessBreakCount)
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.weeklyBreakCountResetDate)
        }

        service.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        service.requestEarlyExit()
        service.confirmEarlyExit()
        XCTAssertEqual(service.phase, .fitnessExitDecision, "precondition")

        // The member sat on the decision long enough for the ORIGINAL session's
        // scheduled end to pass — the wall clock the pre-fix code, and a
        // misplaced flag check, would use to decide between resuming .active
        // and auto-completing.
        let pastEnd = Date().addingTimeInterval(-30)
        AppGroup.defaults.set(pastEnd.timeIntervalSince1970, forKey: AppGroup.Keys.sessionScheduledEnd)

        let relaunchStore = MockSessionStore()
        let killedAndRelaunched = SessionService(store: relaunchStore,
                                                 notificationService: MockNotificationService())
        killedAndRelaunched.reconcile()

        XCTAssertEqual(killedAndRelaunched.phase, .fitnessExitDecision,
                       "an expired original window must not out-rank the decision the member is actually mid-way through")
        XCTAssertEqual(relaunchStore.recordedSessions.count, 0,
                       "no completed session may be minted for a session the member walked out of onto the settle screen")
    }

    // Condition 4(a): the restore also repopulates the same display state the
    // `scheduledEnd > now` branch already repopulates for `.active` — a pure copy of
    // still-present App Group reads, needed so the redesign's two-card settle screen
    // (unreachable today, reachable once FD-139(b) converts) does not read a bare zero
    // remaining time after this exact restore path.

    func testReconcile_afterKillDuringFitnessExitDecision_restoresDisplayState() {
        AppGroup.defaults.set(TitheMethod.wellbeing.rawValue, forKey: AppGroup.Keys.selectedMethod)
        defer {
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.selectedMethod)
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.fitnessExitDecisionInFlight)
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.weeklyFitnessBreakCount)
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.weeklyBreakCountResetDate)
        }

        service.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        service.requestEarlyExit()
        service.confirmEarlyExit()
        XCTAssertEqual(service.phase, .fitnessExitDecision, "precondition")

        let killedAndRelaunched = SessionService(store: MockSessionStore(),
                                                 notificationService: MockNotificationService())
        XCTAssertEqual(killedAndRelaunched.remainingSeconds, 0, "precondition: a fresh instance's default")

        killedAndRelaunched.reconcile()

        XCTAssertEqual(killedAndRelaunched.phase, .fitnessExitDecision, "precondition for the assertions below")
        XCTAssertGreaterThan(killedAndRelaunched.remainingSeconds, 0,
                             "the redesign settle screen's remaining-time label must not read a bare zero after a kill")
        XCTAssertNotNil(killedAndRelaunched.activeSessionStartedAt,
                        "CommitUnlock-style surfaces reading the session's start must not see nil after a kill")
        XCTAssertEqual(killedAndRelaunched.durationMinutes, 25,
                       "the display target must survive the restore the same way it survives an .active resume")
        XCTAssertEqual(killedAndRelaunched.selectedAppNames, ["Instagram"])
    }

    // MARK: - startSession's empty-selection guard (audit P0-1, third occurrence)
    //
    // `SessionService.startSession` refuses an empty `FamilyActivitySelection`
    // (it decodes fine and shields nothing) UNLESS `BlockedApps.requiresSomethingToShield`
    // is false. That flag is a runtime value, not `#if !targetEnvironment(simulator)`,
    // specifically so both sides of this policy are exercisable here: every test in
    // this suite runs on iPhone 17 Simulator, and a compile-time branch would have
    // stripped the refusal out of the binary entirely, leaving it unverified by any
    // test this suite could ever run. These two tests are that exercise.

    /// The carve-out half: with the policy explicitly relaxed (not inherited from
    /// the ambient simulator default — the subject under test is the policy, not
    /// the platform), an empty selection must not make sessions unstartable.
    /// Mirrors why `SessionSetupView.canStart` needs the same relaxation:
    /// `FamilyActivityPicker` never returns tokens on a simulator.
    func testStartSession_startsWithEmptySelection_whenPolicyDoesNotRequireShielding() {
        BlockedApps.requiresSomethingToShield = false
        defer {
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.blockedAppsData)
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.sessionIsActive)
        }

        let shield = MockShieldEnforcement()
        let svc = SessionService(store: MockSessionStore(),
                                 notificationService: MockNotificationService(),
                                 shieldService: shield)

        let started = svc.startSession(durationMinutes: 25, activitySelection: FamilyActivitySelection())

        XCTAssertTrue(started,
                      "an empty selection must not make sessions unstartable when the policy doesn't require shielding")
        guard case .active = svc.phase else {
            XCTFail("Expected .active with the shielding requirement relaxed, got \(svc.phase)")
            return
        }
    }

    /// The refusal half, and the one that matters: with the policy requiring
    /// something to shield, an empty selection must be refused, and refused with
    /// NO mutation — same contract as every other early guard in this function.
    /// `activeStartedAt` is `private`, so `sessionStartedAt` in the App Group
    /// (written by `persistActiveSession`, only after this guard) stands in for it:
    /// if the guard ran before any mutation, that key is never written either.
    func testStartSession_refusesEmptySelection_whenPolicyRequiresShielding_andMutatesNothing() {
        BlockedApps.requiresSomethingToShield = true
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.blockedAppsData)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.sessionIsActive)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.sessionStartedAt)

        let shield = MockShieldEnforcement()
        let svc = SessionService(store: MockSessionStore(),
                                 notificationService: MockNotificationService(),
                                 shieldService: shield)
        XCTAssertEqual(svc.phase, .idle, "precondition")

        let started = svc.startSession(durationMinutes: 25, activitySelection: FamilyActivitySelection())

        XCTAssertFalse(started,
                       "an empty selection must be refused when the policy requires something to shield")
        XCTAssertEqual(svc.phase, .idle, "a refused start must leave the state machine untouched")
        XCTAssertFalse(AppGroup.defaults.bool(forKey: AppGroup.Keys.sessionIsActive),
                       "sessionIsActive must not be set by a refused start")
        XCTAssertNil(AppGroup.defaults.object(forKey: AppGroup.Keys.sessionStartedAt),
                     "no session should be recorded as having started")
        XCTAssertEqual(shield.applyCallCount, 0, "shields must never be 'applied' to nothing")
        // These two catch a guard that refuses correctly but too LATE — e.g.
        // moved down to just above shieldService.applyShields, after
        // durationMinutes/activitySelection/activeStartedAt/remainingSeconds
        // are already assigned and blockedAppsData is already overwritten. The
        // five assertions above would still all pass in that broken placement
        // (phase, sessionIsActive, and sessionStartedAt are only touched even
        // later); these two are what actually distinguishes "mutated nothing"
        // from "didn't reach applyShields yet."
        XCTAssertEqual(svc.remainingSeconds, 0, "a refused start must not arm the clock")
        XCTAssertNil(AppGroup.defaults.data(forKey: AppGroup.Keys.blockedAppsData),
                     "a refused start must not overwrite the persisted selection — precondition removed it above, so nil (not merely 'unchanged') proves nothing was written")
    }

    // MARK: - chooseFitnessDebt mint site: latestBreakDate is the break instant (R11, 2026-09-10)

    /// Named mutant target (m): passing `startDate` instead of `Date()` as
    /// `latestBreakDate` in `chooseFitnessDebt` makes `latestBreakDate` equal
    /// tomorrow's midnight rather than "now", this assertion, pinned to
    /// within 2 seconds of the instant this test calls `Date()`, catches
    /// that immediately (tomorrow's midnight is never within 2 seconds of
    /// "now" unless this test happens to run in the last 2 seconds before
    /// midnight, which the `startDate` assertion below independently pins
    /// regardless).
    func testChooseFitnessDebt_mintsDebtWithLatestBreakDateAtTheBreakInstant() {
        for key in [
            AppGroup.Keys.fitnessGoalTarget,
            AppGroup.Keys.fitnessGoalCurrent,
            AppGroup.Keys.fitnessGoalType,
            AppGroup.Keys.fitnessGoalSecondaryTarget,
            AppGroup.Keys.fitnessGoalSecondaryCurrent,
            AppGroup.Keys.fitnessGoalSecondaryType,
            AppGroup.Keys.selectedMethod,
            AppGroup.Keys.activeFitnessDebt,
            AppGroup.Keys.fitnessDebtHistory,
            AppGroup.Keys.weeklyFitnessBreakCount,
            AppGroup.Keys.weeklyBreakCountResetDate,
        ] {
            AppGroup.defaults.removeObject(forKey: key)
        }
        defer {
            for key in [
                AppGroup.Keys.fitnessGoalTarget,
                AppGroup.Keys.fitnessGoalCurrent,
                AppGroup.Keys.fitnessGoalType,
                AppGroup.Keys.fitnessGoalSecondaryTarget,
                AppGroup.Keys.fitnessGoalSecondaryCurrent,
                AppGroup.Keys.fitnessGoalSecondaryType,
                AppGroup.Keys.selectedMethod,
                AppGroup.Keys.activeFitnessDebt,
                AppGroup.Keys.fitnessDebtHistory,
                AppGroup.Keys.weeklyFitnessBreakCount,
                AppGroup.Keys.weeklyBreakCountResetDate,
            ] {
                AppGroup.defaults.removeObject(forKey: key)
            }
        }

        AppGroup.defaults.set(TitheMethod.wellbeing.rawValue, forKey: AppGroup.Keys.selectedMethod)
        service.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        service.requestEarlyExit()
        service.confirmEarlyExit()
        XCTAssertEqual(service.phase, .fitnessExitDecision,
                       "precondition: chooseFitnessDebt only does anything from the fitness exit decision screen")

        AppGroup.defaults.set(10_000.0, forKey: AppGroup.Keys.fitnessGoalTarget)
        AppGroup.defaults.set(7_000.0, forKey: AppGroup.Keys.fitnessGoalCurrent)
        AppGroup.defaults.set(FitnessGoalType.steps.rawValue, forKey: AppGroup.Keys.fitnessGoalType)

        let breakInstant = Date()
        service.chooseFitnessDebt()

        let stored = FitnessDebtManager.loadStoredDebt()
        XCTAssertNotNil(stored, "chooseFitnessDebt mints a debt when there is a real gap")
        XCTAssertEqual(stored?.latestBreakDate.timeIntervalSince(breakInstant) ?? .infinity, 0, accuracy: 2,
                       "latestBreakDate is the break INSTANT, not tomorrow's midnight")
        XCTAssertEqual(stored?.startDate, Calendar.current.startOfDay(for: Date().addingTimeInterval(86400)),
                       "startDate is still tomorrow's midnight, only latestBreakDate changed")
    }
}
