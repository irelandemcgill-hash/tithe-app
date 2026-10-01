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

    // MARK: - 5. shieldsUp (Task 8 — Live Activity exit-chain survival, §3/§8)

    /// One row per `SessionPhase` case, the same exhaustive-table posture
    /// `testClassificationTable` holds `isActive`/`isTerminal`/
    /// `isRunningFocusSession` to. `shieldsUp` is the STRICTER question
    /// (`isActive` OR "shields are still physically up even though the
    /// session clock/priority-lock semantics call this phase inactive") —
    /// it differs from `isActive` at exactly `.earlyExitPending` and
    /// `.earlyExitConfirm`, both `true` here despite being `false` for
    /// `isActive`. `.fitnessExitDecision` is the case worth double-checking
    /// by name: `SessionService.confirmEarlyExit()` calls
    /// `shieldService.clearShields()` BEFORE setting
    /// `phase = .fitnessExitDecision`, so by the time this case is ever
    /// read, shields are already down — `false` here matches production
    /// behavior, not a guess.
    func testShieldsUpClassificationTable() {
        let future = Date().addingTimeInterval(300)
        let cases: [(name: String, phase: SessionPhase, shieldsUp: Bool)] = [
            ("idle", .idle, false),
            ("setup", .setup, false),
            ("active", .active(scheduledEnd: future), true),
            ("earlyExitUnlock", .earlyExitUnlock, true),
            ("earlyExitPending", .earlyExitPending, true),
            ("earlyExitConfirm", .earlyExitConfirm, true),
            ("earlyExit", .earlyExit, false),
            ("fitnessExitDecision", .fitnessExitDecision, false),
            ("completed", .completed, false),
            ("fitnessConsequenceActive", .fitnessConsequenceActive(scheduledEnd: future), true),
            ("fitnessConsequenceCompleted", .fitnessConsequenceCompleted, false),
            ("fitnessConsequenceExpired", .fitnessConsequenceExpired, false),
        ]
        for c in cases {
            XCTAssertEqual(c.phase.shieldsUp, c.shieldsUp, "\(c.name).shieldsUp")
        }
    }

    /// `carriesLiveActivity` is a DIFFERENT question from `shieldsUp` — the
    /// controller ruling that keeps the fitness earn-back window in-app
    /// (§3 names only the exit chain for Live Activity survival) means the
    /// two tables diverge at exactly one row: `.fitnessConsequenceActive` is
    /// `shieldsUp == true` (shields really are up) but
    /// `carriesLiveActivity == false` (the activity must not surface it on
    /// the Lock Screen / Dynamic Island — that would be a product change
    /// nobody approved). Every other row matches `shieldsUp`.
    func testCarriesLiveActivityClassificationTable() {
        let future = Date().addingTimeInterval(300)
        let cases: [(name: String, phase: SessionPhase, carriesLiveActivity: Bool)] = [
            ("idle", .idle, false),
            ("setup", .setup, false),
            ("active", .active(scheduledEnd: future), true),
            ("earlyExitUnlock", .earlyExitUnlock, true),
            ("earlyExitPending", .earlyExitPending, true),
            ("earlyExitConfirm", .earlyExitConfirm, true),
            ("earlyExit", .earlyExit, false),
            ("fitnessExitDecision", .fitnessExitDecision, false),
            ("completed", .completed, false),
            ("fitnessConsequenceActive", .fitnessConsequenceActive(scheduledEnd: future), false),
            ("fitnessConsequenceCompleted", .fitnessConsequenceCompleted, false),
            ("fitnessConsequenceExpired", .fitnessConsequenceExpired, false),
        ]
        for c in cases {
            XCTAssertEqual(c.phase.carriesLiveActivity, c.carriesLiveActivity, "\(c.name).carriesLiveActivity")
        }
        // The one row where the two tables diverge, stated as its own
        // assertion so a future edit that accidentally aligns them again
        // (folding fitnessConsequenceActive into carriesLiveActivity) fails
        // here even if the table literal above were edited to match.
        XCTAssertTrue(SessionPhase.fitnessConsequenceActive(scheduledEnd: future).shieldsUp)
        XCTAssertFalse(SessionPhase.fitnessConsequenceActive(scheduledEnd: future).carriesLiveActivity)
    }

    // MARK: - 6. Live Activity seam (Task 8 — SessionService.platformSurfaceSync)
    //
    // `SessionLiveActivityController.sync`/`Activity.request` are silent
    // no-ops in the test target (no Live Activity entitlement), so asserting
    // against them would prove nothing — these tests exercise the PURE
    // decision function `syncPlatformSurfaces` delegates to instead. See
    // that function's own doc comment (`SessionService.swift`) for why this
    // is the testable seam.

    /// The seam walk the brief names verbatim: `.active` → `.earlyExitUnlock`
    /// → `.earlyExitPending` → back to `.active` must never decide `.end` at
    /// any step — the exit-chain gates carry no `scheduledEnd` of their own,
    /// so the correct decision for each of them is `.leaveRunning`, not
    /// `.end`. This is exactly the mutant the brief calls out: keying the
    /// decision on `isRunningFocusSession` instead of `shieldsUp` would
    /// return `.end` for `.earlyExitUnlock`/`.earlyExitPending` here, since
    /// `isRunningFocusSession` is `false` for both.
    func testLiveActivitySeam_walkingActiveThroughUnlockAndPending_neverEnds() {
        let startedAt = Date()
        let scheduledEnd = Date().addingTimeInterval(25 * 60)

        let intoActive = SessionService.platformSurfaceSync(
            for: .active(scheduledEnd: scheduledEnd), activeStartedAt: startedAt
        )
        guard case .raise(let raisedStart, let raisedEnd) = intoActive else {
            return XCTFail("Expected .raise entering .active, got \(intoActive)")
        }
        XCTAssertEqual(raisedStart, startedAt)
        XCTAssertEqual(raisedEnd, scheduledEnd)

        let intoUnlock = SessionService.platformSurfaceSync(
            for: .earlyExitUnlock, activeStartedAt: startedAt
        )
        XCTAssertEqual(intoUnlock, .leaveRunning, ".earlyExitUnlock must never end the Live Activity")

        let intoPending = SessionService.platformSurfaceSync(
            for: .earlyExitPending, activeStartedAt: startedAt
        )
        XCTAssertEqual(intoPending, .leaveRunning, ".earlyExitPending must never end the Live Activity")

        let backToActive = SessionService.platformSurfaceSync(
            for: .active(scheduledEnd: scheduledEnd), activeStartedAt: startedAt
        )
        XCTAssertEqual(backToActive, intoActive, "resuming .active re-raises with the same schedule data")
    }

    /// `.earlyExitConfirm` is the third exit-chain gate (money review) —
    /// same `.leaveRunning` contract as `.earlyExitUnlock`/`.earlyExitPending`.
    func testLiveActivitySeam_earlyExitConfirm_neverEnds() {
        let decision = SessionService.platformSurfaceSync(
            for: .earlyExitConfirm, activeStartedAt: Date()
        )
        XCTAssertEqual(decision, .leaveRunning)
    }

    /// The two ways a session actually ends must fire `.end` — the other
    /// half of "ends ONLY when shields come down" (spec §3).
    func testLiveActivitySeam_completedAndEarlyExit_end() {
        XCTAssertEqual(
            SessionService.platformSurfaceSync(for: .completed, activeStartedAt: Date()), .end
        )
        XCTAssertEqual(
            SessionService.platformSurfaceSync(for: .earlyExit, activeStartedAt: Date()), .end
        )
    }

    /// The brief's named mutant, reproduced directly: gating the activity on
    /// `isRunningFocusSession` (rather than `carriesLiveActivity`) reports
    /// `.end` for every exit-chain gate phase — exactly the regression this
    /// task fixes. Asserted here against the REAL properties (not a
    /// hand-rolled copy) so a future edit to either property is caught by
    /// this test rather than by a stale duplicate.
    func testMutant_keyingOnIsRunningFocusSession_wouldEndDuringUnlock() {
        XCTAssertFalse(SessionPhase.earlyExitUnlock.isRunningFocusSession)
        XCTAssertTrue(SessionPhase.earlyExitUnlock.carriesLiveActivity)
        XCTAssertFalse(SessionPhase.earlyExitPending.isRunningFocusSession)
        XCTAssertTrue(SessionPhase.earlyExitPending.carriesLiveActivity)
    }

    /// The controller ruling (post-review): entering `.fitnessConsequenceActive`
    /// (the earn-back window) must NOT raise/keep the Live Activity, even
    /// though shields really are up (`shieldsUp == true`). The pre-rebuild
    /// code's own comment at this seam was deliberate — "the consequence
    /// window is an in-app moment" — and spec §3's survival ruling names only
    /// the exit chain, not the fitness earn-back window. Surfacing a earn-back
    /// countdown on the Lock Screen would be a product change nobody
    /// approved, so this decides `.end`, same as any other shields-down exit.
    /// This is the fitness-seam mutant guard: folding
    /// `.fitnessConsequenceActive` into `carriesLiveActivity` flips this
    /// assertion from `.end` to `.raise` and fails here.
    func testLiveActivitySeam_fitnessConsequenceActive_doesNotCarryTheActivity() {
        let startedAt = Date()
        let scheduledEnd = Date().addingTimeInterval(10 * 60)
        let decision = SessionService.platformSurfaceSync(
            for: .fitnessConsequenceActive(scheduledEnd: scheduledEnd), activeStartedAt: startedAt
        )
        XCTAssertEqual(decision, .end, "the fitness earn-back window stays in-app — no Lock Screen exposure")
    }

    /// `.fitnessExitDecision` ends the activity — shields already came down
    /// (`confirmEarlyExit()` clears them before this phase is ever set), so
    /// this is a real "shields down" moment, not an oversight.
    func testLiveActivitySeam_fitnessExitDecision_ends() {
        XCTAssertEqual(
            SessionService.platformSurfaceSync(for: .fitnessExitDecision, activeStartedAt: Date()), .end
        )
    }

    // MARK: - 7. isExitChainGate (Task 9 — the unified exit-chain cover, spec §5)
    //
    // One row per `SessionPhase` case, same exhaustive-table posture as
    // `testClassificationTable`/`testShieldsUpClassificationTable`. This is
    // the exact predicate `TitheApp`'s single `fullScreenCover` presents on
    // (replacing the two separate covers `.earlyExitPending`/
    // `.earlyExitConfirm` used to get, plus giving `.earlyExitUnlock` a
    // cover for the first time). `true` for exactly the three exit-chain
    // gates — NOT `.active`, NOT `.fitnessExitDecision` (fitness keeps its
    // own cover, unchanged).
    //
    // Mutant (brief Step 5, named explicitly): dropping `.earlyExitUnlock`
    // from `SessionPhase.isExitChainGate`'s switch — moving it into the
    // `false` case list — flips its row here from `true` to `false` and
    // fails this test; in production that mutant means commitUnlock has no
    // cover to present in at all.

    func testIsExitChainGateClassificationTable() {
        let future = Date().addingTimeInterval(300)
        let cases: [(name: String, phase: SessionPhase, isExitChainGate: Bool)] = [
            ("idle", .idle, false),
            ("setup", .setup, false),
            ("active", .active(scheduledEnd: future), false),
            ("earlyExitUnlock", .earlyExitUnlock, true),
            ("earlyExitPending", .earlyExitPending, true),
            ("earlyExitConfirm", .earlyExitConfirm, true),
            ("earlyExit", .earlyExit, false),
            ("fitnessExitDecision", .fitnessExitDecision, false),
            ("completed", .completed, false),
            ("fitnessConsequenceActive", .fitnessConsequenceActive(scheduledEnd: future), false),
            ("fitnessConsequenceCompleted", .fitnessConsequenceCompleted, false),
            ("fitnessConsequenceExpired", .fitnessConsequenceExpired, false),
        ]
        for c in cases {
            XCTAssertEqual(c.phase.isExitChainGate, c.isExitChainGate, "\(c.name).isExitChainGate")
        }
    }

    /// Isolated pin for the mutant named above, same posture as
    /// `testEarlyExitUnlockClassification`'s relationship to
    /// `testClassificationTable`.
    func testEarlyExitUnlockIsAnExitChainGate() {
        XCTAssertTrue(SessionPhase.earlyExitUnlock.isExitChainGate)
    }

    func testActiveIsNotAnExitChainGate() {
        XCTAssertFalse(SessionPhase.active(scheduledEnd: Date().addingTimeInterval(300)).isExitChainGate)
    }

    func testFitnessExitDecisionIsNotAnExitChainGate() {
        XCTAssertFalse(SessionPhase.fitnessExitDecision.isExitChainGate,
            "fitness routes around the money chain and keeps its own cover")
    }

    // MARK: - 8. commitUnlock (Task 9, spec §4.5)

    /// `activeSessionStartedAt` exposes the same wall-clock anchor
    /// `confirmEarlyExit()`'s own `elapsed` local already reads from
    /// `activeStartedAt` — `CommitUnlockView` derives its hero figure from
    /// this, so a regression that stops threading it through would show up
    /// here before it ever reached a view host.
    func testActiveSessionStartedAtReflectsSessionStart() {
        XCTAssertNil(service.activeSessionStartedAt, "no session yet — nothing to anchor")

        let before = Date()
        service.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])

        guard let startedAt = service.activeSessionStartedAt else {
            return XCTFail("Expected activeSessionStartedAt to be set after startSession")
        }
        XCTAssertGreaterThanOrEqual(startedAt, before)
        XCTAssertLessThanOrEqual(startedAt.timeIntervalSinceNow, 0)
    }

    /// Tile math (spec §4.5): "A month of this" = elapsed×4 weeks, "A year
    /// of this" = elapsed×52 weeks — the SAME `fmtDur` formatter every other
    /// duration figure in the core loop renders through. Pinned against the
    /// spec's own worked example: a 45-minute elapsed reclaim projects to
    /// "3h" for a month (45m×4 = 180m = 3h) and "39h" for a year
    /// (45m×52 = 2340m = 39h).
    func testFmtDurTileMathMatchesSpecExample() {
        let elapsedSeconds = 45 * 60
        XCTAssertEqual(TitheType.fmtDur(elapsedSeconds * 4), "3h")
        XCTAssertEqual(TitheType.fmtDur(elapsedSeconds * 52), "39h")
    }

    /// The hero figure itself, same formatter, no multiplication.
    func testFmtDurHeroFigureMatchesSpecExample() {
        XCTAssertEqual(TitheType.fmtDur(38 * 60), "38m")
    }

    /// `TitheType.fmtDur` re-states (does not call) `LedgerNarrative
    /// .formatDuration`'s arithmetic — see `fmtDur`'s own doc comment for
    /// why (cross-target: `TitheDesignSystem.swift` also compiles into the
    /// `TitheWidgets` extension, which does not carry `LedgerNarrative`).
    /// This is the invariant that keeps the restatement honest: the two
    /// must agree on every input, not just the spec's own worked examples.
    func testFmtDurAgreesWithLedgerNarrativeFormatDuration() {
        for seconds in [0, 59, 60, 90, 38 * 60, 45 * 60, 45 * 60 * 4, 45 * 60 * 52, 3661, 7200] {
            XCTAssertEqual(
                TitheType.fmtDur(seconds), LedgerNarrative.formatDuration(seconds: seconds),
                "fmtDur(\(seconds)) diverged from LedgerNarrative.formatDuration"
            )
        }
    }

    /// Step 3, M6 (addendum 45): the SwiftData mirror runs for every terminal and for U2's "End
    /// now", the one transition from a running hour straight to `.idle`.
    ///
    /// *** NAMED MUTANT `m6-not-mirrored` (the spec's widening removed): the `.active` row dies. ***
    func testTheSessionMirrorCoversTerminalsAndEndingAnHourToIdle() {
        let end = Date().addingTimeInterval(600)
        XCTAssertTrue(SessionMirrorPolicy.mirrorsLatestSession(from: .active(scheduledEnd: end), to: .idle))
        for terminal in [SessionPhase.earlyExit, .completed, .fitnessConsequenceCompleted, .fitnessConsequenceExpired] {
            XCTAssertTrue(SessionMirrorPolicy.mirrorsLatestSession(from: .active(scheduledEnd: end), to: terminal))
        }
        XCTAssertFalse(SessionMirrorPolicy.mirrorsLatestSession(from: .completed, to: .idle), "Done after a terminal mirrors nothing new")
        XCTAssertFalse(SessionMirrorPolicy.mirrorsLatestSession(from: .setup, to: .idle))
        XCTAssertFalse(SessionMirrorPolicy.mirrorsLatestSession(from: .earlyExitUnlock, to: .idle))
    }

    /// U2F, I1 (2026-10-01, U2 review): the ledger widget's hours count only time spent focused,
    /// as `LedgerNarrative` does, so U2's End now (`.interrupted`) adds none; and the snapshot is
    /// refreshed when End now returns to `.idle` (the engine refreshes on `.completed` and
    /// `.earlyExit` only, `SessionService.swift:2098`, which is gated and not edited).
    ///
    /// *** NAMED MUTANT `i1-unfiltered` (the filter dropped from `ledgerHours`): the End now
    /// hour is counted; dies. ***
    func testTheLedgerWidgetHoursDoNotCountAnEndNowInterruption() {
        let now = Date()
        func session(_ seconds: Int, _ outcome: SessionOutcome) -> FocusSession {
            FocusSession(id: UUID(), startedAt: now.addingTimeInterval(-Double(seconds)), endedAt: now,
                         durationSeconds: seconds, targetDurationSeconds: 3_600, selectedAppNames: [], outcome: outcome)
        }
        let hours = SessionLiveActivityController.ledgerHours([session(3_600, .completed), session(1_800, .earlyExit),
                                                               session(3_600, .interrupted)])
        XCTAssertEqual(hours, 1.5, accuracy: 0.000_1, "an End now hour adds no hours to the widget")
        XCTAssertEqual(SessionLiveActivityController.ledgerHours([]), 0)

        let end = now.addingTimeInterval(600)
        XCTAssertTrue(SessionMirrorPolicy.refreshesLedgerSnapshot(from: .active(scheduledEnd: end), to: .idle))
        XCTAssertFalse(SessionMirrorPolicy.refreshesLedgerSnapshot(from: .earlyExitUnlock, to: .idle), "E1 backed out records nothing")
        XCTAssertFalse(SessionMirrorPolicy.refreshesLedgerSnapshot(from: .active(scheduledEnd: end), to: .completed),
                       "the engine refreshes its own terminals")
        XCTAssertFalse(SessionMirrorPolicy.refreshesLedgerSnapshot(from: .completed, to: .idle))
        XCTAssertFalse(SessionMirrorPolicy.refreshesLedgerSnapshot(from: .setup, to: .idle))
    }
}
