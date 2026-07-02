import XCTest
import Combine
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
        super.tearDown()
    }

    private func clearActiveSessionKeys() {
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.sessionScheduledEnd)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.sessionStartedAt)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.sessionActiveTargetSeconds)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.sessionActiveAppNames)
    }

    // MARK: - Test 1: idle -> startSession() -> phase is .active with scheduledEnd in future

    func testStartSession_transitionsToActive() {
        XCTAssertEqual(service.phase, .idle)
        service.startSession(durationMinutes: 25, selectedAppNames: ["Instagram"])
        if case .active(let scheduledEnd) = service.phase {
            XCTAssertGreaterThan(scheduledEnd.timeIntervalSinceNow, 0)
        } else {
            XCTFail("Expected .active phase after startSession, got \(service.phase)")
        }
    }

    // MARK: - Test 2: .active -> tick past scheduledEnd -> phase transitions to .completed

    func testTickPastScheduledEnd_transitionsToCompleted() {
        // Start a session with 1 second duration
        service.startSession(durationMinutes: 1, selectedAppNames: ["Instagram"])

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
        service.startSession(durationMinutes: 25, selectedAppNames: ["Instagram"])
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
        service.startSession(durationMinutes: 25, selectedAppNames: ["Instagram"])
        service.confirmEarlyExit()
        XCTAssertEqual(service.phase, .earlyExitConfirm)

        service.reapplyShields()
        XCTAssertEqual(mockStore.recordedSessions.count, 0,
            "Go back must not record an early-exit consequence")
        XCTAssertNotEqual(service.phase, .earlyExit)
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
        service.startSession(durationMinutes: 25, selectedAppNames: ["Instagram", "TikTok"])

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
        service.startSession(durationMinutes: 1, selectedAppNames: ["Instagram"])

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
        service.startSession(durationMinutes: 1, selectedAppNames: ["Instagram"])

        let pastEnd = Date().addingTimeInterval(-1)
        service.simulateTick(scheduledEnd: pastEnd)

        XCTAssertEqual(mockNotification.fireSessionCompleteCallCount, 1)
    }

    // MARK: - Test 10: remainingSeconds is clamped to >= 0 (never negative)

    func testRemainingSeconds_clampedToZero() {
        service.startSession(durationMinutes: 1, selectedAppNames: ["Instagram"])

        // Tick with a very past scheduledEnd
        let veryPastEnd = Date().addingTimeInterval(-100)
        // After completeNaturally, remainingSeconds should be 0, not negative
        service.simulateTick(scheduledEnd: veryPastEnd)

        XCTAssertGreaterThanOrEqual(service.remainingSeconds, 0)
    }

    // MARK: - Test 11: completeNaturally() sets lastSessionDurationSeconds to activeTargetSeconds (full duration)

    func testCompleteNaturally_setsLastSessionDurationSeconds_toTarget() {
        service.startSession(durationMinutes: 25, selectedAppNames: ["Instagram"])
        let expectedTarget = 25 * 60

        let pastEnd = Date().addingTimeInterval(-1)
        service.simulateTick(scheduledEnd: pastEnd)

        XCTAssertEqual(service.lastSessionDurationSeconds, expectedTarget)
    }

    // MARK: - Test 12: confirmEarlyExit() sets lastSessionDurationSeconds to elapsed seconds since session start

    func testConfirmEarlyExit_setsLastSessionDurationSeconds_toElapsed() {
        service.startSession(durationMinutes: 25, selectedAppNames: ["Instagram"])

        // Small pause to ensure elapsed > 0
        let before = Date()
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
        service.startSession(durationMinutes: 25, selectedAppNames: ["Instagram"])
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
        service.startSession(durationMinutes: 25, selectedAppNames: ["Instagram"])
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
        service.startSession(durationMinutes: 25, selectedAppNames: ["Instagram"])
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
}
