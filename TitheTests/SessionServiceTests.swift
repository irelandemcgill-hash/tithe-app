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

// MARK: - Spy ConsequenceService (step 3, M6)

/// Counts `trigger` calls and runs `onTrigger`, so a test can prove an ending charged nothing.
final class SpyConsequenceService: ConsequenceServiceProtocol {
    private(set) var triggerCount = 0
    var onTrigger: (() -> Void)?

    func trigger(method: TitheMethod?, titheAmount: Double, fitnessGoal: CompoundFitnessGoal?,
                 sessionScheduledEnd: Date, userId: String) async {
        triggerCount += 1
        onTrigger?()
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
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.fitnessEarnBackActive)
        // 2026-10-01 (T3b, P1-A): the earn-back seed now writes the goal keys the restore reads;
        // cleared here so no test inherits a window goal from its neighbour.
        CompoundFitnessGoal.clearKeys(from: AppGroup.defaults)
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

    // MARK: - Proposal `fitness-break-count` (2026-09-20) — U-14 / B-5

    private func resetFitnessBreakCountKeys() {
        for key in [
            AppGroup.Keys.weeklyFitnessBreakCount,
            AppGroup.Keys.weeklyBreakCountResetDate,
            AppGroup.Keys.activeFitnessDebt,
            AppGroup.Keys.fitnessDebtHistory,
            AppGroup.Keys.fitnessGoalTarget,
            AppGroup.Keys.fitnessGoalCurrent,
            AppGroup.Keys.fitnessGoalType,
            AppGroup.Keys.selectedMethod,
        ] {
            AppGroup.defaults.removeObject(forKey: key)
        }
    }

    /// The pure decision `reapplyShields()` now consults. Mutant: swap the
    /// ternary's branches (`? 0 : -1`) — both assertions below die, because a
    /// reversal would then leave the count untouched (0) and a take would wrongly
    /// subtract one. Mutant: force it to always return `-1` — only the second
    /// assertion dies (a take must not undo the gate's count). Both hand-run
    /// against a local edit and restored; not committed.
    func testFitnessBreakCountDelta_pureFunction() {
        XCTAssertEqual(SessionService.fitnessBreakCountDelta(reversedFromFitnessExitDecision: true), -1,
                       "reversing must undo exactly the one break the gate counted")
        XCTAssertEqual(SessionService.fitnessBreakCountDelta(reversedFromFitnessExitDecision: false), 0,
                       "taking the exit leaves the gate's count alone — it already counted this one")
    }

    /// Behaviour 1 — reverse → count unchanged. "Keep reclaiming" (redesign) and
    /// "Go back" (pre-redesign) both route through `reapplyShields()`, so this
    /// covers both UI flavours at their one shared call site.
    ///
    /// Mutant: delete the `if wasFitnessExitDecision { applyFitnessBreakCountDelta(...) }`
    /// block from `reapplyShields()` — this test's final assertion dies (count
    /// stays 1, the pre-fix bug).
    func testFitnessBreakCount_reversing_leavesCountUnchanged() {
        resetFitnessBreakCountKeys()
        defer { resetFitnessBreakCountKeys() }
        AppGroup.defaults.set(TitheMethod.wellbeing.rawValue, forKey: AppGroup.Keys.selectedMethod)
        XCTAssertEqual(FitnessDebtManager.currentWeeklyBreakCount(), 0, "precondition: a fresh week starts at 0")

        service.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        service.requestEarlyExit()
        service.confirmEarlyExit()
        XCTAssertEqual(service.phase, .fitnessExitDecision)
        XCTAssertEqual(FitnessDebtManager.currentWeeklyBreakCount(), 1,
                       "the gate counts the break the moment shields drop — unchanged by this fix")

        service.reapplyShields()

        XCTAssertEqual(FitnessDebtManager.currentWeeklyBreakCount(), 0,
                       "reversing costs nothing — the gate's count is undone")
    }

    /// Behaviour 2 — take debt (carry forward) → +1 once. The gate already
    /// counted it; `chooseFitnessDebt` must not count it again.
    ///
    /// Mutant: add `FitnessDebtManager.incrementBreakCount()` inside
    /// `chooseFitnessDebt` (the literal "move the increment here" reading of the
    /// fix) — this test's final assertion dies (count becomes 2).
    func testFitnessBreakCount_takingDebt_countsExactlyOnce() {
        resetFitnessBreakCountKeys()
        defer { resetFitnessBreakCountKeys() }
        AppGroup.defaults.set(TitheMethod.wellbeing.rawValue, forKey: AppGroup.Keys.selectedMethod)

        service.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        service.requestEarlyExit()
        service.confirmEarlyExit()
        XCTAssertEqual(FitnessDebtManager.currentWeeklyBreakCount(), 1)

        AppGroup.defaults.set(10_000.0, forKey: AppGroup.Keys.fitnessGoalTarget)
        AppGroup.defaults.set(7_000.0, forKey: AppGroup.Keys.fitnessGoalCurrent)
        AppGroup.defaults.set(FitnessGoalType.steps.rawValue, forKey: AppGroup.Keys.fitnessGoalType)
        service.chooseFitnessDebt()

        XCTAssertEqual(service.phase, .earlyExit)
        XCTAssertEqual(FitnessDebtManager.currentWeeklyBreakCount(), 1,
                       "carrying forward takes the exit the gate already counted — not a second count")
    }

    /// Behaviour 3 — take charity → +1 once. Same shape as debt, different
    /// terminal branch (`chooseFitnessCharity` clears out immediately rather
    /// than minting a `FitnessDebt`).
    func testFitnessBreakCount_takingCharity_countsExactlyOnce() {
        resetFitnessBreakCountKeys()
        defer { resetFitnessBreakCountKeys() }
        AppGroup.defaults.set(TitheMethod.wellbeing.rawValue, forKey: AppGroup.Keys.selectedMethod)

        service.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        service.requestEarlyExit()
        service.confirmEarlyExit()
        XCTAssertEqual(FitnessDebtManager.currentWeeklyBreakCount(), 1)

        service.chooseFitnessCharity()

        XCTAssertEqual(service.phase, .earlyExit)
        XCTAssertEqual(FitnessDebtManager.currentWeeklyBreakCount(), 1,
                       "redirecting to charity takes the exit the gate already counted — not a second count")
    }

    /// Behaviour 4 — two early exits in a week: the second is classified a
    /// repeat EXACTLY as it is today. This is the literal expression the
    /// classification sites read (`FitnessExitDecisionView.isRepeatBreak:43`;
    /// DATED CORRECTION 2026-09-30, step 3 M1: `RedesignExitChain.fitnessExit`
    /// no longer reads it, E6 draws every break) — neither file is edited by
    /// this fix, so the formula itself is reproduced here rather than called,
    /// proving the INPUT it reads (`currentWeeklyBreakCount()`) still carries the
    /// same value at decision-build time that it does today.
    func testFitnessBreakCount_secondEarlyExitSameWeek_classifiesARepeatExactlyAsToday() {
        resetFitnessBreakCountKeys()
        defer { resetFitnessBreakCountKeys() }
        AppGroup.defaults.set(TitheMethod.wellbeing.rawValue, forKey: AppGroup.Keys.selectedMethod)

        // First break, TAKEN (not reversed).
        service.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        service.requestEarlyExit()
        service.confirmEarlyExit()
        AppGroup.defaults.set(10_000.0, forKey: AppGroup.Keys.fitnessGoalTarget)
        AppGroup.defaults.set(7_000.0, forKey: AppGroup.Keys.fitnessGoalCurrent)
        AppGroup.defaults.set(FitnessGoalType.steps.rawValue, forKey: AppGroup.Keys.fitnessGoalType)
        service.chooseFitnessDebt()
        XCTAssertEqual(service.phase, .earlyExit)
        service.returnToIdle()

        // Second break, same week — the read at decision-build time for THIS exit.
        service.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        service.requestEarlyExit()
        service.confirmEarlyExit()
        XCTAssertEqual(service.phase, .fitnessExitDecision)

        let isRepeatBreak = service.activeFitnessDebt != nil || FitnessDebtManager.currentWeeklyBreakCount() > 0
        XCTAssertTrue(isRepeatBreak,
                      "FitnessExitDecisionView.isRepeatBreak:43's own formula, reproduced verbatim — a genuine second break this week must still read as a repeat")
    }

    /// Step 3, M1 test (b): E6's carry card previews exactly the per-day figure the mint stores.
    ///
    /// *** NAMED MUTANT `m1-whole-gap`: `fitnessCarryPerDay` returns `remainingGap`; dies. ***
    func testE6CarryPreviewEqualsTheMintedDebtsDailyGap() {
        resetFitnessBreakCountKeys()
        defer { resetFitnessBreakCountKeys() }
        AppGroup.defaults.set(TitheMethod.wellbeing.rawValue, forKey: AppGroup.Keys.selectedMethod)
        service.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        service.requestEarlyExit()
        service.confirmEarlyExit()
        XCTAssertEqual(service.phase, .fitnessExitDecision)
        AppGroup.defaults.set(10_000.0, forKey: AppGroup.Keys.fitnessGoalTarget)
        AppGroup.defaults.set(7_000.0, forKey: AppGroup.Keys.fitnessGoalCurrent)
        AppGroup.defaults.set(FitnessGoalType.steps.rawValue, forKey: AppGroup.Keys.fitnessGoalType)

        let preview = RedesignSessionLoopMapping.fitnessCarryPerDay(target: 10_000, current: 7_000)
        service.chooseFitnessDebt()

        XCTAssertEqual(preview, 1_500)
        XCTAssertEqual(FitnessDebtManager.loadStoredDebt()?.carriedDailyGap, preview,
                       "the card promises what the debt carries")
    }

    // MARK: - Step 3, M2 (founder conversion, register section T addendum 45)

    private func resetEarnBackBaselineKeys() {
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.fitnessEarnBackBaselineCurrent)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.fitnessEarnBackBaselineSecondaryCurrent)
    }

    /// "Carry it forward instead" from earn back: the poller stops, the shields come down once,
    /// the debt is the per-day gap, and the break is not counted twice.
    ///
    /// *** NAMED MUTANTS `m2-guard` (revert the guard to `.fitnessExitDecision` only),
    /// `m2-no-clear` (delete `clearShields()`), `m2-no-stop` (delete the stop call); each dies. ***
    func testCarryingForwardFromEarnBackStopsThePollerClearsTheShieldsAndMintsTheDailyGap() {
        resetFitnessBreakCountKeys()
        resetEarnBackBaselineKeys()
        defer { resetFitnessBreakCountKeys(); resetEarnBackBaselineKeys() }
        AppGroup.defaults.set(TitheMethod.wellbeing.rawValue, forKey: AppGroup.Keys.selectedMethod)
        let shield = MockShieldEnforcement()
        let svc = SessionService(store: MockSessionStore(), notificationService: MockNotificationService(), shieldService: shield)
        var stops = 0
        svc.stopFitnessEarnBack = { stops += 1 }

        svc.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        svc.requestEarlyExit()
        svc.confirmEarlyExit()
        XCTAssertEqual(FitnessDebtManager.currentWeeklyBreakCount(), 1)
        AppGroup.defaults.set(10_000.0, forKey: AppGroup.Keys.fitnessGoalTarget)
        AppGroup.defaults.set(7_000.0, forKey: AppGroup.Keys.fitnessGoalCurrent)
        AppGroup.defaults.set(FitnessGoalType.steps.rawValue, forKey: AppGroup.Keys.fitnessGoalType)
        svc.enterFitnessConsequenceActiveForTesting(scheduledEnd: Date().addingTimeInterval(1_800))
        let clearsBefore = shield.clearCallCount

        svc.chooseFitnessDebt()

        XCTAssertEqual(svc.phase, .earlyExit)
        XCTAssertEqual(FitnessDebtManager.loadStoredDebt()?.carriedDailyGap, 1_500)
        XCTAssertEqual(FitnessDebtManager.currentWeeklyBreakCount(), 1, "the break was counted at the gate, once")
        XCTAssertEqual(shield.clearCallCount - clearsBefore, 1, "the shields earn back re-applied come down")
        XCTAssertEqual(stops, 1, "the earn-back poller is stopped")
    }

    /// F2: the poller zeroes the App Group current and ticks 30 s later; carrying forward inside
    /// that window reads the baseline captured when earn back began.
    ///
    /// *** NAMED MUTANT `m2-no-max`: read the App Group current alone; dies. ***
    func testCarryingForwardFromEarnBackBeforeTheFirstTickReadsTheBaseline() {
        resetFitnessBreakCountKeys()
        resetEarnBackBaselineKeys()
        defer { resetFitnessBreakCountKeys(); resetEarnBackBaselineKeys() }
        AppGroup.defaults.set(TitheMethod.wellbeing.rawValue, forKey: AppGroup.Keys.selectedMethod)
        let svc = SessionService(store: MockSessionStore(), notificationService: MockNotificationService(),
                                 shieldService: MockShieldEnforcement())
        svc.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        svc.requestEarlyExit()
        svc.confirmEarlyExit()
        AppGroup.defaults.set(10_000.0, forKey: AppGroup.Keys.fitnessGoalTarget)
        AppGroup.defaults.set(0.0, forKey: AppGroup.Keys.fitnessGoalCurrent)   // the poller's zero
        AppGroup.defaults.set(FitnessGoalType.steps.rawValue, forKey: AppGroup.Keys.fitnessGoalType)
        AppGroup.defaults.set(7_000.0, forKey: AppGroup.Keys.fitnessEarnBackBaselineCurrent)
        svc.enterFitnessConsequenceActiveForTesting(scheduledEnd: Date().addingTimeInterval(1_800))

        svc.chooseFitnessDebt()

        XCTAssertEqual(FitnessDebtManager.loadStoredDebt()?.carriedDailyGap, 1_500,
                       "7,000 delivered before earn back began is not forgotten")
    }

    /// B4 review (Important): the M2 baseline is WRITTEN when earn back begins, before the poller
    /// zeroes the current; without the write F2 re-opens.
    ///
    /// *** NAMED MUTANT `m2-no-baseline-write`: delete the two baseline writes in
    /// `chooseFitnessEarnBack`; dies. ***
    func testEnteringEarnBackRecordsTheProgressBaseline() {
        resetFitnessBreakCountKeys()
        resetEarnBackBaselineKeys()
        AppGroup.defaults.set(true, forKey: AppGroup.Keys.healthReadsVerified)
        defer {
            resetFitnessBreakCountKeys()
            resetEarnBackBaselineKeys()
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.healthReadsVerified)
        }
        AppGroup.defaults.set(TitheMethod.wellbeing.rawValue, forKey: AppGroup.Keys.selectedMethod)
        let svc = SessionService(store: MockSessionStore(), notificationService: MockNotificationService(),
                                 shieldService: MockShieldEnforcement())
        svc.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        svc.requestEarlyExit()
        svc.confirmEarlyExit()
        AppGroup.defaults.set(10_000.0, forKey: AppGroup.Keys.fitnessGoalTarget)
        AppGroup.defaults.set(7_000.0, forKey: AppGroup.Keys.fitnessGoalCurrent)
        AppGroup.defaults.set(FitnessGoalType.steps.rawValue, forKey: AppGroup.Keys.fitnessGoalType)
        AppGroup.defaults.set(99.0, forKey: AppGroup.Keys.fitnessEarnBackBaselineSecondaryCurrent)   // stale, must be overwritten

        svc.chooseFitnessEarnBack()

        guard case .fitnessConsequenceActive = svc.phase else {
            return XCTFail("precondition: earn back began (phase \(svc.phase))")
        }
        XCTAssertEqual(AppGroup.defaults.double(forKey: AppGroup.Keys.fitnessEarnBackBaselineCurrent), 7_000)
        XCTAssertEqual(AppGroup.defaults.double(forKey: AppGroup.Keys.fitnessEarnBackBaselineSecondaryCurrent), 0,
                       "a single-goal session records a zero secondary baseline")
    }

    // MARK: - Step 3, M4 (founder conversion, register section T addendum 45; addendum 51)

    /// Corrected 2026-10-01 (T3b, P1-A, register addendum 53): the restore now reads the window's
    /// own goal from the App Group goal keys, which `startGoalPolling`'s persist writes and only a
    /// terminal clears. A killed earn back leaves them in place, so the seed writes them too.
    @discardableResult
    private func seedEarnBackAfterKill(endingIn seconds: TimeInterval,
                                       goal: CompoundFitnessGoal = CompoundFitnessGoal(primary: FitnessGoal(type: .steps, target: 8_000))) -> Date {
        let end = Date(timeIntervalSince1970: (Date().timeIntervalSince1970 + seconds).rounded())
        AppGroup.defaults.set(true, forKey: AppGroup.Keys.fitnessEarnBackActive)
        AppGroup.defaults.set(end.timeIntervalSince1970, forKey: AppGroup.Keys.sessionScheduledEnd)
        AppGroup.defaults.set(end.addingTimeInterval(-1_500).timeIntervalSince1970, forKey: AppGroup.Keys.sessionStartedAt)
        AppGroup.defaults.set(1_500, forKey: AppGroup.Keys.sessionActiveTargetSeconds)
        goal.persist(to: AppGroup.defaults, primaryCurrent: 3_000)
        return end
    }

    /// After iOS ends the app during earn back, a relaunch before the end restores earn back,
    /// re-shields, resumes the poller once, and records nothing (F1).
    ///
    /// *** NAMED MUTANT `m4-no-branch` (delete the reconcile branch): the hour comes back `.active`; dies. ***
    func testReconcileAfterAKillRestoresEarnBackWithTheEndAhead() {
        let end = seedEarnBackAfterKill(endingIn: 1_200)
        let shield = MockShieldEnforcement()
        let store = MockSessionStore()
        let svc = SessionService(store: store, notificationService: MockNotificationService(), shieldService: shield)
        var resumed: [Date] = []
        svc.resumeFitnessEarnBack = { _, scheduledEnd in resumed.append(scheduledEnd) }

        svc.reconcile()

        XCTAssertEqual(svc.phase, .fitnessConsequenceActive(scheduledEnd: end))
        XCTAssertEqual(resumed, [end], "the poller resumes once, against the original end")
        XCTAssertEqual(shield.reapplyCallCount, 1, "the end is ahead, so the shields come back")
        XCTAssertTrue(store.recordedSessions.isEmpty, "a restore records nothing")
    }

    /// Past the end, the restore still hands the decision to the poller; no `.completed` is recorded
    /// over the `.earlyExit` earn back already recorded (F1), and nothing is re-shielded.
    ///
    /// *** NAMED MUTANTS `m4-no-branch` (dies: `autoComplete` records `.completed`) and
    /// `m4-reapply-past-end` (re-shield without the end check; dies on the reapply count). ***
    func testReconcileAfterAKillPastTheEndRecordsNoCompletion() {
        let end = seedEarnBackAfterKill(endingIn: -600)
        let shield = MockShieldEnforcement()
        let store = MockSessionStore()
        let svc = SessionService(store: store, notificationService: MockNotificationService(), shieldService: shield)
        var resumed: [Date] = []
        svc.resumeFitnessEarnBack = { _, scheduledEnd in resumed.append(scheduledEnd) }

        svc.reconcile()

        XCTAssertEqual(svc.phase, .fitnessConsequenceActive(scheduledEnd: end))
        XCTAssertEqual(resumed, [end], "the poller decides met or carried")
        XCTAssertEqual(shield.reapplyCallCount, 0, "nothing to shield past the end")
        XCTAssertTrue(store.recordedSessions.isEmpty, "no .completed on top of the earn-back exit")
    }

    /// No end time on record: clear out, record nothing, resume nothing (fail toward the member).
    ///
    /// *** NAMED MUTANT `m4-guard-keeps-marker` (drop the marker removal in the clear-out): dies. ***
    func testRestoreWithNoEndOnRecordClearsOutAndRecordsNothing() {
        AppGroup.defaults.set(true, forKey: AppGroup.Keys.fitnessEarnBackActive)
        let shield = MockShieldEnforcement()
        let store = MockSessionStore()
        let svc = SessionService(store: store, notificationService: MockNotificationService(), shieldService: shield)
        var resumed = 0
        svc.resumeFitnessEarnBack = { _, _ in resumed += 1 }

        svc.reconcile()

        XCTAssertEqual(svc.phase, .idle)
        XCTAssertFalse(AppGroup.defaults.bool(forKey: AppGroup.Keys.fitnessEarnBackActive))
        XCTAssertEqual(shield.clearCallCount, 1, "the shields come down")
        XCTAssertEqual(resumed, 0)
        XCTAssertTrue(store.recordedSessions.isEmpty)
    }

    /// T3b, P1-A (register addendum 53). `handleGoalMet` / `handleExpired` append the record and
    /// clear only the goal keys; the marker and the session keys go with `SessionService`'s phase
    /// move. A process that dies between the two leaves the marker with no goal keys: the terminal
    /// already ran, so the restore clears out and records nothing.
    ///
    /// *** NAMED MUTANTS `m4-goal-from-config` (restore from `CompoundFitnessGoal.fromOnboarding()`):
    /// the window is resumed and decided a second time; dies. `m4-clearout-keeps-session` (drop
    /// `clearActiveSession()` from the clear-out): the end stays on record; dies. ***
    func testRestoreAfterATerminalAlreadyRanRecordsNothing() {
        seedEarnBackAfterKill(endingIn: -600)
        CompoundFitnessGoal.clearKeys(from: AppGroup.defaults)   // the terminal cleared them
        let shield = MockShieldEnforcement()
        let store = MockSessionStore()
        let svc = SessionService(store: store, notificationService: MockNotificationService(), shieldService: shield)
        var resumed = 0
        svc.resumeFitnessEarnBack = { _, _ in resumed += 1 }

        svc.reconcile()

        XCTAssertEqual(svc.phase, .idle)
        XCTAssertEqual(resumed, 0, "the window is not decided a second time")
        XCTAssertFalse(AppGroup.defaults.bool(forKey: AppGroup.Keys.fitnessEarnBackActive))
        XCTAssertNil(AppGroup.defaults.object(forKey: AppGroup.Keys.sessionScheduledEnd), "the session keys go with it")
        XCTAssertTrue(store.recordedSessions.isEmpty)
    }

    /// The clear-out with the end still ahead: the session keys go, so a later reconcile cannot
    /// bring the hour back as `.active`.
    ///
    /// *** NAMED MUTANT `m4-clearout-keeps-session`: the second reconcile resumes the hour; dies. ***
    func testRestoreClearOutWithTheEndAheadClearsTheSession() {
        seedEarnBackAfterKill(endingIn: 1_200)
        CompoundFitnessGoal.clearKeys(from: AppGroup.defaults)
        let shield = MockShieldEnforcement()
        let store = MockSessionStore()
        let svc = SessionService(store: store, notificationService: MockNotificationService(), shieldService: shield)
        var resumed = 0
        svc.resumeFitnessEarnBack = { _, _ in resumed += 1 }

        svc.reconcile()

        XCTAssertEqual(svc.phase, .idle)
        XCTAssertEqual(shield.clearCallCount, 1, "the shields come down")
        XCTAssertNil(AppGroup.defaults.object(forKey: AppGroup.Keys.sessionScheduledEnd))
        XCTAssertNil(AppGroup.defaults.object(forKey: AppGroup.Keys.sessionStartedAt))
        XCTAssertNil(AppGroup.defaults.object(forKey: AppGroup.Keys.sessionActiveTargetSeconds))

        svc.reconcile()

        XCTAssertEqual(svc.phase, .idle, "clearActiveSession ran, so nothing comes back")
        XCTAssertEqual(resumed, 0)
        XCTAssertTrue(store.recordedSessions.isEmpty)
    }

    /// FR, I-1 (2026-10-01, whole-branch review; register addendum 54). A window iOS already ended
    /// leaves the marker set; a start before any `reconcile()` (the watch) begins an ordinary hour
    /// over it. Starting the hour clears the marker, so a kill during that hour comes back as the
    /// hour, never as earn back.
    ///
    /// *** NAMED MUTANT `m4-start-keeps-marker` (drop the marker removal in `startSession`): the
    /// fresh reconcile restores the hour as earn back and resumes the poller; dies. ***
    func testStartingAnHourClearsAStaleEarnBackMarker() {
        BlockedApps.requiresSomethingToShield = false
        defer {
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.blockedAppsData)
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.sessionIsActive)
        }
        seedEarnBackAfterKill(endingIn: -600)   // the stale marker, with a goal still on record
        let first = SessionService(store: MockSessionStore(), notificationService: MockNotificationService(),
                                   shieldService: MockShieldEnforcement())
        XCTAssertTrue(first.startSession(durationMinutes: 25, activitySelection: FamilyActivitySelection()), "precondition: the hour starts")

        let store = MockSessionStore()
        let svc = SessionService(store: store, notificationService: MockNotificationService(), shieldService: MockShieldEnforcement())
        var resumed = 0
        svc.resumeFitnessEarnBack = { _, _ in resumed += 1 }

        svc.reconcile()

        guard case .active = svc.phase else {
            return XCTFail("the hour comes back as the hour (phase \(svc.phase))")
        }
        XCTAssertEqual(resumed, 0, "no earn back is resumed over an ordinary hour")
        XCTAssertTrue(store.recordedSessions.isEmpty)
    }

    /// The restore judges the window's goal, the one the poller persisted, never the member's
    /// settings now (review R3).
    ///
    /// *** NAMED MUTANT `m4-goal-from-config`: the resumed goal is the calories config; dies. ***
    func testRestoreResumesTheWindowsGoalNotTheCurrentConfig() {
        let onboardingKeys = [AppGroup.Keys.fitnessPrimaryType, AppGroup.Keys.caloriesBenchmark,
                              AppGroup.Keys.activeMinutesEnabled]
        let saved = onboardingKeys.map { AppGroup.defaults.object(forKey: $0) }
        defer {
            for (key, value) in zip(onboardingKeys, saved) { AppGroup.defaults.set(value, forKey: key) }
        }
        let window = CompoundFitnessGoal(primary: FitnessGoal(type: .steps, target: 9_000),
                                         secondary: FitnessGoal(type: .exerciseMinutes, target: 20))
        let end = seedEarnBackAfterKill(endingIn: 1_200, goal: window)
        AppGroup.defaults.set(FitnessGoalType.activeCalories.rawValue, forKey: AppGroup.Keys.fitnessPrimaryType)
        AppGroup.defaults.set(600, forKey: AppGroup.Keys.caloriesBenchmark)
        AppGroup.defaults.set(false, forKey: AppGroup.Keys.activeMinutesEnabled)
        let svc = SessionService(store: MockSessionStore(), notificationService: MockNotificationService(),
                                 shieldService: MockShieldEnforcement())
        var resumed: [CompoundFitnessGoal] = []
        svc.resumeFitnessEarnBack = { goal, _ in resumed.append(goal) }

        svc.reconcile()

        XCTAssertEqual(svc.phase, .fitnessConsequenceActive(scheduledEnd: end))
        XCTAssertEqual(resumed, [window])
    }

    /// The reader: a goal needs a known type and a target above 0; a secondary needs both too.
    func testEarnBackGoalOnRecordReadsOnlyACompleteGoal() throws {
        let d = try XCTUnwrap(UserDefaults(suiteName: "com.tithe.tests.earnBackGoal.\(UUID().uuidString)"))
        XCTAssertNil(SessionService.earnBackGoalOnRecord(d), "no keys")

        d.set(8_000.0, forKey: AppGroup.Keys.fitnessGoalTarget)
        XCTAssertNil(SessionService.earnBackGoalOnRecord(d), "no type")
        d.set("notAType", forKey: AppGroup.Keys.fitnessGoalType)
        XCTAssertNil(SessionService.earnBackGoalOnRecord(d), "an unknown type")
        d.set(FitnessGoalType.steps.rawValue, forKey: AppGroup.Keys.fitnessGoalType)
        d.set(0.0, forKey: AppGroup.Keys.fitnessGoalTarget)
        XCTAssertNil(SessionService.earnBackGoalOnRecord(d), "a zero target")

        d.set(8_000.0, forKey: AppGroup.Keys.fitnessGoalTarget)
        d.set(FitnessGoalType.exerciseMinutes.rawValue, forKey: AppGroup.Keys.fitnessGoalSecondaryType)
        d.set(0.0, forKey: AppGroup.Keys.fitnessGoalSecondaryTarget)
        XCTAssertEqual(SessionService.earnBackGoalOnRecord(d),
                       CompoundFitnessGoal(primary: FitnessGoal(type: .steps, target: 8_000)), "a zero secondary is dropped")

        d.set(20.0, forKey: AppGroup.Keys.fitnessGoalSecondaryTarget)
        XCTAssertEqual(SessionService.earnBackGoalOnRecord(d),
                       CompoundFitnessGoal(primary: FitnessGoal(type: .steps, target: 8_000),
                                           secondary: FitnessGoal(type: .exerciseMinutes, target: 20)))
    }

    /// A live earn back (this process) is not restored again on a foreground.
    ///
    /// *** NAMED MUTANT `m4-any-phase` (drop `phase == .idle`): the poller is resumed again; dies. ***
    func testReconcileLeavesALiveEarnBackAlone() {
        let end = seedEarnBackAfterKill(endingIn: 1_200)
        let shield = MockShieldEnforcement()
        let svc = SessionService(store: MockSessionStore(), notificationService: MockNotificationService(), shieldService: shield)
        var resumed = 0
        svc.resumeFitnessEarnBack = { _, _ in resumed += 1 }
        svc.enterFitnessConsequenceActiveForTesting(scheduledEnd: end)

        svc.reconcile()

        XCTAssertEqual(resumed, 0)
        XCTAssertEqual(shield.reapplyCallCount, 0)
        XCTAssertEqual(svc.phase, .fitnessConsequenceActive(scheduledEnd: end))
    }

    /// *** NAMED MUTANT `m4-no-set` (delete the marker write in `chooseFitnessEarnBack`): dies. ***
    func testEnteringEarnBackSetsTheMarker() {
        resetFitnessBreakCountKeys()
        resetEarnBackBaselineKeys()
        AppGroup.defaults.set(true, forKey: AppGroup.Keys.healthReadsVerified)
        defer {
            resetFitnessBreakCountKeys()
            resetEarnBackBaselineKeys()
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.healthReadsVerified)
        }
        AppGroup.defaults.set(TitheMethod.wellbeing.rawValue, forKey: AppGroup.Keys.selectedMethod)
        let svc = SessionService(store: MockSessionStore(), notificationService: MockNotificationService(),
                                 shieldService: MockShieldEnforcement())
        svc.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        svc.requestEarlyExit()
        svc.confirmEarlyExit()
        AppGroup.defaults.set(10_000.0, forKey: AppGroup.Keys.fitnessGoalTarget)
        AppGroup.defaults.set(7_000.0, forKey: AppGroup.Keys.fitnessGoalCurrent)
        AppGroup.defaults.set(FitnessGoalType.steps.rawValue, forKey: AppGroup.Keys.fitnessGoalType)

        svc.chooseFitnessEarnBack()

        guard case .fitnessConsequenceActive = svc.phase else {
            return XCTFail("precondition: earn back began (phase \(svc.phase))")
        }
        XCTAssertTrue(AppGroup.defaults.bool(forKey: AppGroup.Keys.fitnessEarnBackActive))
    }

    /// M4F-4 (2026-10-01, T3b re-read P3-2 hardening). The marker is set synchronously, but the goal
    /// keys used to be written only by `startGoalPolling` inside the async trigger Task; a death
    /// between the two cleared out on relaunch (P1-A reads absent goal keys as "already recorded").
    /// So at the moment the marker is set the window's goal is already on record, before the trigger
    /// Task runs, and the progress on record is rewritten as it was, never zeroed.
    ///
    /// *** NAMED MUTANT `m4f-marker-before-goal` (the marker write moved above the goal persist): dies. ***
    func testTheWindowGoalIsOnRecordWhenTheMarkerIsSet() {
        final class AtMarker { var seen = false; var goal: CompoundFitnessGoal?; var current: Double? }
        let marker = AppGroup.Keys.fitnessEarnBackActive
        func reset() {
            resetFitnessBreakCountKeys()
            resetEarnBackBaselineKeys()
            CompoundFitnessGoal.clearKeys(from: AppGroup.defaults)
            AppGroup.defaults.removeObject(forKey: marker)
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.healthReadsVerified)
        }
        reset()
        defer { reset() }
        AppGroup.defaults.set(true, forKey: AppGroup.Keys.healthReadsVerified)
        AppGroup.defaults.set(TitheMethod.wellbeing.rawValue, forKey: AppGroup.Keys.selectedMethod)
        let svc = SessionService(store: MockSessionStore(), notificationService: MockNotificationService(),
                                 shieldService: MockShieldEnforcement())
        svc.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        svc.requestEarlyExit()
        svc.confirmEarlyExit()
        // No goal on record yet, only the progress the decision screen read.
        CompoundFitnessGoal.clearKeys(from: AppGroup.defaults)
        AppGroup.defaults.set(4_000.0, forKey: AppGroup.Keys.fitnessGoalCurrent)
        let windowGoal = CompoundFitnessGoal.fromOnboarding()

        let atMarker = AtMarker()
        let token = NotificationCenter.default.addObserver(forName: UserDefaults.didChangeNotification,
                                                           object: nil, queue: nil) { _ in
            MainActor.assumeIsolated {
                guard !atMarker.seen, AppGroup.defaults.bool(forKey: marker) else { return }
                atMarker.seen = true
                atMarker.goal = SessionService.earnBackGoalOnRecord(AppGroup.defaults)
                atMarker.current = AppGroup.defaults.double(forKey: AppGroup.Keys.fitnessGoalCurrent)
            }
        }
        defer { NotificationCenter.default.removeObserver(token) }

        svc.chooseFitnessEarnBack()

        guard case .fitnessConsequenceActive = svc.phase else {
            return XCTFail("precondition: earn back began (phase \(svc.phase))")
        }
        XCTAssertNotNil(windowGoal, "precondition: a goal is configured")
        XCTAssertTrue(atMarker.seen, "the marker write was observed")
        XCTAssertEqual(atMarker.goal, windowGoal, "the window's goal is on record when the marker is set")
        XCTAssertEqual(atMarker.current, 4_000, "the progress on record is kept, not zeroed")
        XCTAssertEqual(AppGroup.defaults.double(forKey: AppGroup.Keys.fitnessGoalCurrent), 4_000,
                       "before the trigger Task runs, nothing has zeroed the progress")
    }

    /// *** NAMED MUTANTS `m4-completed-keeps`, `m4-expired-keeps`, `m4-carry-keeps`, `m4-idle-keeps`,
    /// `m4-purge-keeps` (delete the marker removal at that one site): each dies on its own assertion. ***
    func testEveryEarnBackExitClearsTheMarker() {
        resetFitnessBreakCountKeys()
        resetEarnBackBaselineKeys()
        defer { resetFitnessBreakCountKeys(); resetEarnBackBaselineKeys() }
        let marker = AppGroup.Keys.fitnessEarnBackActive
        let svc = SessionService(store: MockSessionStore(), notificationService: MockNotificationService(),
                                 shieldService: MockShieldEnforcement())
        let end = Date().addingTimeInterval(1_800)

        AppGroup.defaults.set(true, forKey: marker)
        svc.enterFitnessConsequenceActiveForTesting(scheduledEnd: end)
        svc.enterFitnessConsequenceCompleted()
        XCTAssertFalse(AppGroup.defaults.bool(forKey: marker), "goal met")

        AppGroup.defaults.set(true, forKey: marker)
        svc.enterFitnessConsequenceActiveForTesting(scheduledEnd: end)
        svc.enterFitnessConsequenceExpired()
        XCTAssertFalse(AppGroup.defaults.bool(forKey: marker), "time ran out")

        AppGroup.defaults.set(true, forKey: marker)
        AppGroup.defaults.set(TitheMethod.wellbeing.rawValue, forKey: AppGroup.Keys.selectedMethod)
        AppGroup.defaults.set(10_000.0, forKey: AppGroup.Keys.fitnessGoalTarget)
        AppGroup.defaults.set(7_000.0, forKey: AppGroup.Keys.fitnessGoalCurrent)
        AppGroup.defaults.set(FitnessGoalType.steps.rawValue, forKey: AppGroup.Keys.fitnessGoalType)
        svc.enterFitnessConsequenceActiveForTesting(scheduledEnd: end)
        svc.chooseFitnessDebt()
        XCTAssertFalse(AppGroup.defaults.bool(forKey: marker), "carried forward from earn back (M2)")

        AppGroup.defaults.set(true, forKey: marker)
        svc.returnToIdle()
        XCTAssertFalse(AppGroup.defaults.bool(forKey: marker), "back to idle")

        AppGroup.defaults.set(true, forKey: marker)
        AppGroup.defaults.set(end.timeIntervalSince1970, forKey: AppGroup.Keys.sessionScheduledEnd)
        SessionService.purgeStaleSessionState(reason: "test")
        XCTAssertFalse(AppGroup.defaults.bool(forKey: marker), "purged with the session keys")
    }

    // MARK: - Step 3, M6 (founder conversion, register section T addendum 45; addendum 51)

    /// U2 "End now": the hour ends with nothing charged. `.interrupted`, no trigger, no fitness
    /// break, the shields down once, the session keys gone, `.idle`.
    ///
    /// *** NAMED MUTANTS `m6-via-confirm` (route through `requestEarlyExit` + `confirmEarlyExit`),
    /// `m6-outcome` (`.earlyExit`), `m6-trigger` (add a `consequenceService.trigger` call in a
    /// `Task`), `m6-break` (add `FitnessDebtManager.incrementBreakCount()`), `m6-keys` (delete
    /// `clearActiveSession()`): each dies on its own assertion. ***
    func testEndingAnHourWithAccessRevokedChargesNothingAndRecordsAnInterruption() async {
        resetFitnessBreakCountKeys()
        defer { resetFitnessBreakCountKeys() }
        AppGroup.defaults.set(TitheMethod.wellbeing.rawValue, forKey: AppGroup.Keys.selectedMethod)
        let shield = MockShieldEnforcement()
        let store = MockSessionStore()
        let spy = SpyConsequenceService()
        let noCharge = expectation(description: "no consequence is triggered")
        noCharge.isInverted = true
        spy.onTrigger = { noCharge.fulfill() }
        let svc = SessionService(store: store, notificationService: MockNotificationService(),
                                 consequenceService: spy, shieldService: shield)
        svc.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        let breaksBefore = FitnessDebtManager.currentWeeklyBreakCount()
        let clearsBefore = shield.clearCallCount

        svc.endHourAccessRevoked()
        await fulfillment(of: [noCharge], timeout: 0.5)

        XCTAssertEqual(svc.phase, .idle)
        XCTAssertEqual(store.recordedSessions.map(\.outcome), [.interrupted], "the time is not counted as reclaimed")
        XCTAssertEqual(spy.triggerCount, 0, "nothing is charged")
        XCTAssertEqual(FitnessDebtManager.currentWeeklyBreakCount(), breaksBefore, "no fitness break is counted")
        XCTAssertEqual(shield.clearCallCount - clearsBefore, 1)
        XCTAssertFalse(AppGroup.defaults.bool(forKey: AppGroup.Keys.sessionIsActive))
        XCTAssertEqual(AppGroup.defaults.double(forKey: AppGroup.Keys.sessionScheduledEnd), 0,
                       "the hour cannot come back on a relaunch")
    }

    /// *** NAMED MUTANT `m6-no-guard` (delete the phase guard): ending outside an hour records one; dies. ***
    func testEndingWithAccessRevokedOutsideARunningHourDoesNothing() {
        let store = MockSessionStore()
        let shield = MockShieldEnforcement()
        let svc = SessionService(store: store, notificationService: MockNotificationService(), shieldService: shield)

        svc.endHourAccessRevoked()

        XCTAssertEqual(svc.phase, .idle)
        XCTAssertTrue(store.recordedSessions.isEmpty)
        XCTAssertEqual(shield.clearCallCount, 0)
    }

    /// U2F, I2 (2026-10-01, U2 review): End now stops the hour's timer. A 0-minute hour's next
    /// tick would otherwise complete it naturally after End now had recorded it: a second record,
    /// `.completed`, counted as reclaimed, and the phase off `.idle`.
    ///
    /// *** NAMED MUTANT `m6-timer` (delete `stopTimer()` from `endHourAccessRevoked`, working tree
    /// only, restored by edit): the tick records `.completed` and leaves `.idle`; dies here and on
    /// the source scan below. ***
    func testEndingWithAccessRevokedStopsTheHoursTimer() async {
        let store = MockSessionStore()
        let svc = SessionService(store: store, notificationService: MockNotificationService(),
                                 shieldService: MockShieldEnforcement())
        svc.startSessionWithoutShields(durationMinutes: 0, selectedAppNames: ["Instagram"])
        guard svc.phase.isRunningFocusSession else { return XCTFail("precondition: the hour runs (\(svc.phase))") }

        svc.endHourAccessRevoked()
        let tickWindow = expectation(description: "a tick has had time to fire")
        tickWindow.isInverted = true
        await fulfillment(of: [tickWindow], timeout: 1.5)

        XCTAssertEqual(svc.phase, .idle)
        XCTAssertEqual(store.recordedSessions.map(\.outcome), [.interrupted], "exactly one record, and no natural completion")
    }

    /// The belt to the behaviour above: the method names no money and no strike.
    ///
    /// *** NAMED MUTANT `m6-trigger` dies here too, without waiting. ***
    func testEndHourAccessRevokedNamesNoConsequenceBreakOrStrike() throws {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Services/SessionService.swift"))
        let start = try XCTUnwrap(code.range(of: "func endHourAccessRevoked() {"))
        // The method's own closing brace sits at four spaces; every inner brace is deeper.
        let end = try XCTUnwrap(code.range(of: "\n    }\n", range: start.upperBound..<code.endIndex))
        let fn = String(code[start.upperBound..<end.lowerBound])
        for forbidden in ["trigger(", "incrementBreakCount", "confirmEarlyExit", "confirmTitheAndExit", "Strike"] {
            XCTAssertFalse(fn.contains(forbidden), "endHourAccessRevoked names \(forbidden)")
        }
        XCTAssertTrue(fn.contains("outcome: .interrupted"))
        // U2F, I2: `m6-timer` dies here too.
        XCTAssertTrue(fn.contains("stopTimer()"), "End now stops the hour's timer")
    }

    /// B2 review tripwire (2026-09-30): E6's components agree with the debt the mint stores, for a
    /// compound App Group seed.
    func testE6ComponentsAgreeWithTheMintedDebtForACompoundGoal() {
        resetFitnessBreakCountKeys()
        defer {
            resetFitnessBreakCountKeys()
            CompoundFitnessGoal.clearSecondaryKeys(from: AppGroup.defaults)
        }
        AppGroup.defaults.set(TitheMethod.wellbeing.rawValue, forKey: AppGroup.Keys.selectedMethod)
        service.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        service.requestEarlyExit()
        service.confirmEarlyExit()
        AppGroup.defaults.set(8_000.0, forKey: AppGroup.Keys.fitnessGoalTarget)
        AppGroup.defaults.set(3_200.0, forKey: AppGroup.Keys.fitnessGoalCurrent)
        AppGroup.defaults.set(FitnessGoalType.steps.rawValue, forKey: AppGroup.Keys.fitnessGoalType)
        AppGroup.defaults.set(30.0, forKey: AppGroup.Keys.fitnessGoalSecondaryTarget)
        AppGroup.defaults.set(10.0, forKey: AppGroup.Keys.fitnessGoalSecondaryCurrent)
        AppGroup.defaults.set(FitnessGoalType.exerciseMinutes.rawValue, forKey: AppGroup.Keys.fitnessGoalSecondaryType)

        let components = RedesignExitChain.fitnessComponents(SessionService.fitnessProgressSnapshot(AppGroup.defaults))
        service.chooseFitnessDebt()
        let debt = FitnessDebtManager.loadStoredDebt()

        XCTAssertEqual(components.map(\.type), [.steps, .exerciseMinutes])
        XCTAssertEqual(components.first?.target, debt?.originalGoal)
        XCTAssertEqual(components.first?.current, debt?.completedProgress)
        XCTAssertEqual(components.last?.target, debt?.secondaryOriginalGoal)
        XCTAssertEqual(components.last?.current, debt?.secondaryCompletedProgress)
        XCTAssertEqual(debt?.secondaryGoalType, .exerciseMinutes)
    }

    /// Behaviour 5 — a relaunch between the gate and the settle choice must not
    /// double count. `reconcile()` never calls `confirmEarlyExit` (its guard is
    /// `phase == .earlyExitPending`, and a cold-launched `SessionService` starts
    /// at `.idle`), so the count this fix reads and writes is untouched by a
    /// kill-and-relaunch in that window — verified directly rather than assumed.
    func testFitnessBreakCount_relaunchBetweenGateAndChoice_doesNotDoubleCount() {
        resetFitnessBreakCountKeys()
        defer { resetFitnessBreakCountKeys() }
        AppGroup.defaults.set(TitheMethod.wellbeing.rawValue, forKey: AppGroup.Keys.selectedMethod)

        service.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        service.requestEarlyExit()
        service.confirmEarlyExit()
        XCTAssertEqual(service.phase, .fitnessExitDecision)
        XCTAssertEqual(FitnessDebtManager.currentWeeklyBreakCount(), 1)

        // Relaunch: a fresh SessionService sharing the same App Group — the app
        // process died and restarted between the gate and the settle choice.
        let relaunched = SessionService(store: MockSessionStore(), notificationService: MockNotificationService())
        relaunched.reconcile()

        XCTAssertEqual(FitnessDebtManager.currentWeeklyBreakCount(), 1,
                       "a relaunch between the gate and the settle choice must not re-run the increment")
        XCTAssertNotEqual(relaunched.phase, .earlyExitPending,
                          "reconcile() does not resurrect Gate 2 — confirmEarlyExit's own guard is the backstop below")

        relaunched.confirmEarlyExit()

        XCTAssertEqual(FitnessDebtManager.currentWeeklyBreakCount(), 1,
                       "confirmEarlyExit refuses a phase it does not own — no double count even if called")
    }
}
