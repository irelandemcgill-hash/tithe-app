import XCTest
@testable import Tithe

// MARK: - CoreLoopPhaseTests
//
// Task 1 of the core-loop rebuild (spec 2026-08-29-core-loop-rebuild-design.md):
// `.earlyExitUnlock` joins `SessionPhase` as the exit chain's new leading gate
// (commitUnlock). Pinned here:
//
//   1. The classification triple (isActive, isTerminal, isRunningFocusSession)
//      for EVERY phase — not just the new one — so the exhaustive-switch
//      rewrite in SessionPhase.swift cannot silently misclassify an existing
//      case while adding the new one.
//   2. The three new SessionService transition edges (§1/§5): requestUnlockOptions
//      (.active -> .earlyExitUnlock), keepReclaiming (.earlyExitUnlock -> .active),
//      endNow (.earlyExitUnlock -> .earlyExitPending).
//   3. Wrong-phase guards on all three — each is a no-op from any phase other
//      than its documented entry phase.
//   4. Kill-during-unlock: an app relaunch that finds a persisted scheduledEnd
//      from a session that was sitting in `.earlyExitUnlock` resumes `.active`
//      (§3's controller ruling — the same mechanism that already resumes
//      `.earlyExitPending`/`.earlyExitConfirm` sessions today, since none of
//      the three clear the AppGroup session keys on entry).
//
// Mutant (recorded, reverted): `.earlyExitUnlock.isActive` flipped to `false`
// in SessionPhase.swift kills `testClassificationTable` at the `.earlyExitUnlock`
// row — the shields-drop-during-unlock hazard §3 rules out. Confirmed then
// reverted; see task-1-report.md.
@MainActor
final class CoreLoopPhaseTests: XCTestCase {

    var service: SessionService!
    var mockStore: MockSessionStore!
    var mockNotification: MockNotificationService!

    override func setUp() {
        super.setUp()
        clearActiveSessionKeys()
        markOnboardingComplete()
        mockStore = MockSessionStore()
        mockNotification = MockNotificationService()
        service = SessionService(store: mockStore, notificationService: mockNotification)
    }

    override func tearDown() {
        clearActiveSessionKeys()
        service = nil
        mockStore = nil
        mockNotification = nil
        super.tearDown()
    }

    private func clearActiveSessionKeys() {
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.sessionScheduledEnd)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.sessionStartedAt)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.sessionActiveTargetSeconds)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.sessionActiveAppNames)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.isOnboardingComplete)
    }

    private func markOnboardingComplete() {
        OnboardingStore().saveIsOnboardingComplete(true)
    }

    // MARK: - 1. Classification table (ALL phases, §5 exhaustive switches)

    /// One row per `SessionPhase` case. Each row's expectation is the spec's
    /// own vocabulary: shields-up (isActive), session-over (isTerminal), and
    /// "the session clock is genuinely still counting against .active's own
    /// scheduledEnd" (isRunningFocusSession). `.earlyExitUnlock` is new
    /// (true, false, false) — every other row restates the classification the
    /// switch already gave under `default:`, so a rewrite that flips any of
    /// them dies here too, not just for the new case.
    func testClassificationTable() {
        let future = Date().addingTimeInterval(300)
        let cases: [(name: String, phase: SessionPhase, isActive: Bool, isTerminal: Bool, isRunningFocusSession: Bool)] = [
            ("idle", .idle, false, false, false),
            ("setup", .setup, false, false, false),
            ("active", .active(scheduledEnd: future), true, false, true),
            ("earlyExitUnlock", .earlyExitUnlock, true, false, false),
            ("earlyExitPending", .earlyExitPending, false, false, false),
            ("earlyExitConfirm", .earlyExitConfirm, false, false, false),
            ("earlyExit", .earlyExit, false, true, false),
            ("fitnessExitDecision", .fitnessExitDecision, false, false, false),
            ("completed", .completed, false, true, false),
            ("fitnessConsequenceActive", .fitnessConsequenceActive(scheduledEnd: future), true, false, false),
            ("fitnessConsequenceCompleted", .fitnessConsequenceCompleted, false, true, false),
            ("fitnessConsequenceExpired", .fitnessConsequenceExpired, false, true, false),
        ]

        for c in cases {
            XCTAssertEqual(c.phase.isActive, c.isActive, "\(c.name).isActive")
            XCTAssertEqual(c.phase.isTerminal, c.isTerminal, "\(c.name).isTerminal")
            XCTAssertEqual(c.phase.isRunningFocusSession, c.isRunningFocusSession, "\(c.name).isRunningFocusSession")
        }
    }

    /// Isolated pin for the hazard §3 calls out by name: shields must stay up
    /// while the member is looking at the unlock screen. The mutant this test
    /// is written to kill is `.earlyExitUnlock.isActive` flipped to `false`.
    func testEarlyExitUnlockClassification() {
        let p = SessionPhase.earlyExitUnlock
        XCTAssertTrue(p.isActive, "shields are up during the unlock look (§3)")
        XCTAssertFalse(p.isTerminal)
        XCTAssertFalse(p.isRunningFocusSession)
    }

    // MARK: - 2. Transition edges

    func testRequestUnlockOptions_fromActive_transitionsToEarlyExitUnlock() {
        service.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        guard case .active = service.phase else {
            return XCTFail("Expected .active after startSession, got \(service.phase)")
        }

        service.requestUnlockOptions()

        XCTAssertEqual(service.phase, .earlyExitUnlock)
    }

    func testKeepReclaiming_fromEarlyExitUnlock_resumesActiveWithSameScheduledEnd() {
        service.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        guard case .active(let originalEnd) = service.phase else {
            return XCTFail("Expected .active after startSession, got \(service.phase)")
        }
        service.requestUnlockOptions()
        XCTAssertEqual(service.phase, .earlyExitUnlock)

        service.keepReclaiming()

        guard case .active(let resumedEnd) = service.phase else {
            return XCTFail("Expected .active after keepReclaiming, got \(service.phase)")
        }
        // Same wall-clock end the session started with — re-derived from the
        // AppGroup, not a freshly minted one.
        XCTAssertEqual(resumedEnd.timeIntervalSince1970, originalEnd.timeIntervalSince1970, accuracy: 0.5)
    }

    func testEndNow_fromEarlyExitUnlock_transitionsToEarlyExitPending() {
        service.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        service.requestUnlockOptions()
        XCTAssertEqual(service.phase, .earlyExitUnlock)

        service.endNow()

        XCTAssertEqual(service.phase, .earlyExitPending)
    }

    // MARK: - 3. Wrong-phase guards (no-op from any other phase)

    func testRequestUnlockOptions_fromIdle_isNoOp() {
        XCTAssertEqual(service.phase, .idle)
        service.requestUnlockOptions()
        XCTAssertEqual(service.phase, .idle)
    }

    func testRequestUnlockOptions_fromEarlyExitPending_isNoOp() {
        service.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        service.requestEarlyExit()
        XCTAssertEqual(service.phase, .earlyExitPending)

        service.requestUnlockOptions()

        XCTAssertEqual(service.phase, .earlyExitPending,
            "requestUnlockOptions must only fire from a running focus session")
    }

    func testKeepReclaiming_fromActive_isNoOp() {
        service.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        guard case .active = service.phase else {
            return XCTFail("Expected .active after startSession, got \(service.phase)")
        }

        service.keepReclaiming()

        guard case .active = service.phase else {
            return XCTFail("keepReclaiming from .active must no-op and stay .active, got \(service.phase)")
        }
    }

    func testKeepReclaiming_fromIdle_isNoOp() {
        XCTAssertEqual(service.phase, .idle)
        service.keepReclaiming()
        XCTAssertEqual(service.phase, .idle)
    }

    func testEndNow_fromActive_isNoOp() {
        service.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        guard case .active = service.phase else {
            return XCTFail("Expected .active after startSession, got \(service.phase)")
        }

        service.endNow()

        guard case .active = service.phase else {
            return XCTFail("endNow from .active must no-op and stay .active, got \(service.phase)")
        }
    }

    func testEndNow_fromEarlyExitPending_isNoOp() {
        service.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        service.requestEarlyExit()
        XCTAssertEqual(service.phase, .earlyExitPending)

        service.endNow()

        XCTAssertEqual(service.phase, .earlyExitPending,
            "endNow must only fire from .earlyExitUnlock, not .earlyExitPending itself")
    }

    // MARK: - 4. Kill-during-unlock reconcile (§3)

    /// A process kill wipes `@Published phase` back to its `.idle` default —
    /// there is no persisted phase, only the AppGroup session keys `startSession`
    /// wrote at the top of the session and that none of `requestUnlockOptions`,
    /// `keepReclaiming`, or `endNow` ever clear. A relaunch's `reconcile()` sees
    /// `.idle` + a future `scheduledEnd` and resumes `.active` — the exact
    /// mechanism that already resumes a kill during `.earlyExitPending` today
    /// (`testReconcile_withFutureScheduledEnd_resumesActive` in
    /// SessionServiceTests), now proven for the new gate too.
    func testReconcile_afterKillDuringUnlock_resumesActive() {
        service.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        service.requestUnlockOptions()
        XCTAssertEqual(service.phase, .earlyExitUnlock)

        // Simulate the kill: a fresh instance starts at .idle in memory. The
        // AppGroup keys `startSession` persisted survive the kill untouched.
        let killedAndRelaunchedStore = MockSessionStore()
        let killedAndRelaunched = SessionService(
            store: killedAndRelaunchedStore,
            notificationService: MockNotificationService()
        )
        XCTAssertEqual(killedAndRelaunched.phase, .idle)

        killedAndRelaunched.reconcile()

        guard case .active(let resumedEnd) = killedAndRelaunched.phase else {
            return XCTFail("Expected .active after kill-during-unlock reconcile, got \(killedAndRelaunched.phase)")
        }
        XCTAssertGreaterThan(resumedEnd.timeIntervalSinceNow, 0)
    }
}
