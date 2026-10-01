import Foundation
import Combine
import FamilyControls
import FirebaseAuth

// MARK: - Protocols for testability

/// Protocol allowing SessionService to be tested with a mock store.
protocol SessionStoreProtocol {
    func record(_ session: FocusSession)
}

extension SessionStore: SessionStoreProtocol {}

/// Protocol allowing SessionService to be tested with a mock notification service.
protocol NotificationServiceProtocol {
    func fireSessionComplete()
}

extension NotificationService: NotificationServiceProtocol {}

// MARK: - SessionService

/// Manages the full focus session lifecycle with wall-clock timer persistence
/// and Family Controls shield enforcement.
///
/// State machine: .idle -> .setup -> .active(scheduledEnd:) -> .completed (or .earlyExitPending -> .earlyExit)
///
/// Wall-clock persistence: scheduledEnd is written to AppGroup.defaults immediately on session
/// start (not deferred) so the app can reconcile after background suspension, crash, or restart.
///
/// Shield enforcement: Shields are applied immediately from the main app (belt-and-suspenders)
/// AND via DeviceActivityCenter monitoring (extension callback). Shields are cleared directly
/// on early exit or natural completion — never relying solely on intervalDidEnd.
@MainActor
final class SessionService: ObservableObject {

    // MARK: - Published State

    @Published private(set) var phase: SessionPhase = .idle {
        didSet {
            // Single seam for the platform surfaces (Live Activity + Ledger
            // widget snapshot) — every transition funnels through here so no
            // individual flow has to remember them. Never load-bearing: the
            // session itself is unaffected if either call no-ops.
            syncPlatformSurfaces(oldPhase: oldValue)
        }
    }
    @Published private(set) var remainingSeconds: Int = 0
    @Published private(set) var selectedAppNames: [String] = []
    @Published private(set) var durationMinutes: Int = 25

    /// The current FamilyActivitySelection (apps/categories to block).
    @Published private(set) var activitySelection = FamilyActivitySelection()

    /// The actual elapsed (or target) focus time for the most recently completed session.
    /// Set BEFORE phase transition so SessionCompleteView can display "You focused for X minutes".
    /// - Natural completion: equals activeTargetSeconds (full duration).
    /// - Early exit: equals elapsed seconds since session started.
    @Published private(set) var lastSessionDurationSeconds: Int = 0

    /// Bumped once each time the §4.2 decision-time refresh writes a new progress
    /// pair to the App Group. Its ONLY job is to re-render `FitnessExitDecisionView`.
    ///
    /// That screen reads `fitnessGoalCurrent` / `fitnessGoalTarget` straight out of
    /// `AppGroup.defaults` (via `carriedDailyGap`), and `UserDefaults` publishes
    /// nothing SwiftUI observes — so a pair that changes after first render would
    /// leave the member reading a carried figure the decision would not honour. The
    /// screen already holds `SessionService` as an `@EnvironmentObject`, so any
    /// published change re-evaluates its body and it re-reads the App Group. Nothing
    /// reads this value; only its change matters.
    @Published private(set) var fitnessProgressRevision: Int = 0

    /// Bumped once each time this service closes a stored fitness debt, whether
    /// the day-14 sweep lapses it (`expireStaleFitnessDebtIfNeeded`) or the
    /// delivery detector settles it (`settleDeliveredFitnessDebtIfNeeded`).
    ///
    /// R10 fix round, issue 4: `HomeView.refresh()` reads `storedDebt` synchronously
    /// on `.onAppear` and `scenePhase == .active`, the same two triggers that call
    /// `reconcile()`. The detector's close lands asynchronously after both reads
    /// have already run, so without this the debt card stayed up for the rest of
    /// that foreground even though the debt had already closed. `HomeView` observes
    /// this value and re-reads. Nothing reads the value itself; only its change
    /// matters, same shape as `fitnessProgressRevision` above.
    @Published private(set) var fitnessDebtRevision: Int = 0

    /// Why the last start attempt was refused. Slice 5's surface reads this
    /// to say so; nil after a successful start.
    enum StartRefusal: Equatable { case lifecycleInProgress, obligationOutstanding }
    @Published private(set) var lastStartRefusal: StartRefusal?

    // MARK: - Private State

    private var timerCancellable: AnyCancellable?
    private var activeStartedAt: Date?
    private var activeTargetSeconds: Int?

    /// How the active session was initiated. Set by startSession, persisted to
    /// the App Group (wall-clock survival), stamped onto every recorded
    /// FocusSession so calendar-triggered sessions stay queryable (§4B).
    private var activeSource: SessionSource = .adHoc

    /// Holds a fitness-path early-exit `FocusSession` between `confirmEarlyExit` and
    /// the decision point in `chooseFitnessCharity`/`chooseFitnessDebt`. Recorded only
    /// if the user proceeds with the consequence — discarded if they choose
    /// "Continue session" via `reapplyShields`. Without this defer, the fitness
    /// path wrote the early-exit record immediately and a subsequent natural
    /// completion produced a second record for the same session.
    /// Transient (not persisted): on app-kill the active session reconciles via
    /// `loadScheduledEnd()` instead.
    private var deferredFitnessSession: FocusSession?

    /// The non-fitness early-exit session, held while the user reviews the money
    /// consequence on 14 Exit confirm (.earlyExitConfirm). Recorded + the
    /// consequence triggered only on confirmTitheAndExit; discarded on "Go back"
    /// (reapplyShields) so resuming and later completing produces one record.
    private var deferredEarlyExitSession: FocusSession?

    /// Handle on the in-flight §4.2 refresh started by `confirmEarlyExit`.
    ///
    /// Production never awaits it: the decision screen is presented immediately and
    /// re-renders when the refresh lands (`fitnessProgressRevision`). Held so a second
    /// entry can cancel its predecessor — see `startFitnessProgressRefreshForDecision`
    /// for what that cancel does and does not buy.
    ///
    /// Deliberately not `private`, and a TEST SEAM in the same sense as
    /// `FitnessExitDecisionView.carriedDailyGap`: `FitnessProgressFreshnessSeamTests`
    /// awaits it so "after entering the decision" is a defined moment rather than a
    /// sleep, and cancels it to pin that a superseded refresh cannot write.
    private(set) var fitnessProgressRefreshTask: Task<Void, Never>?

    /// Handle on the in-flight R10 delivery detector started by `reconcile()`.
    ///
    /// `reconcile()` runs on cold launch AND on every `scenePhase == .active`
    /// (`TitheApp.swift`), so a cold launch fires both in quick succession and
    /// would otherwise start two unstructured `Task`s, each issuing one or two
    /// HealthKit queries for the same debt (R10 fix round, issue 5). `reconcile()`
    /// skips spawning a new detector while one is already running; the task
    /// clears this handle when it finishes, mirroring `fitnessProgressRefreshTask`
    /// above.
    ///
    /// Deliberately not `private`, for the same reason as
    /// `fitnessProgressRefreshTask`: `SessionServiceTests` awaits it so
    /// "after `reconcile()` has settled or lapsed the debt" is a defined moment
    /// through the real entry point, not a hand-ordered call to the sweep and
    /// the detector.
    private(set) var settleDeliveredTask: Task<Void, Never>?

    // MARK: - Dependencies

    private let store: SessionStoreProtocol
    private let notificationService: NotificationServiceProtocol
    private let consequenceService: ConsequenceServiceProtocol
    private let shieldService: ShieldEnforcementProtocol

    /// The teeth (S4-1). Injected so the gate is a pure input; the default
    /// asks ObligationPolicy about the ledger.
    private let obligationGate: () -> Bool

    /// Optional reference to CommunityService for writing session events to Firestore.
    /// Wired in TitheApp.init() in Plan 03. Guards at call sites prevent crashes when nil.
    var communityService: CommunityService?

    /// Optional reference to HealthKitService. Two uses, both about the App Group's
    /// fitness progress pair reflecting what the member has actually done today: it
    /// seeds that pair at session start, and it refreshes it on entry to the fitness
    /// exit decision (spec §4.2). Same wiring pattern as `communityService`; nil-safe
    /// everywhere (tests and non-wellbeing paths leave it unset), and nil means the
    /// existing values stand rather than being replaced by zeros.
    var healthKitService: HealthKitServiceProtocol?

    /// Step 3, M2 (founder conversion, register section T addendum 45): stops the earn-back
    /// polling loop when the member carries it forward from earn back. Wired in `TitheApp.init()`
    /// to `FitnessConsequenceService.stopPolling()`; nil-safe (tests inject a spy).
    var stopFitnessEarnBack: (@MainActor () -> Void)?

    /// Step 3, M4 (founder conversion, register section T addendum 45): resumes the earn-back
    /// poller after iOS ended the app. Wired in `TitheApp.init()` to
    /// `FitnessConsequenceService.resumeGoalPolling`; nil-safe (tests inject a spy).
    var resumeFitnessEarnBack: (@MainActor (CompoundFitnessGoal, Date) -> Void)?

    /// Active fitness debt from a previous broken wellbeing session (two-day carry-forward).
    /// Loaded from App Group on access; nil if no debt or debt period expired.
    var activeFitnessDebt: FitnessDebt? {
        FitnessDebtManager.loadActiveDebt()
    }

    // MARK: - Initializer

    init(
        store: SessionStoreProtocol = SessionStore(),
        notificationService: NotificationServiceProtocol = NotificationService.shared,
        consequenceService: ConsequenceServiceProtocol = NoOpConsequenceService(),
        shieldService: ShieldEnforcementProtocol = ShieldEnforcementService(),
        obligationGate: @escaping () -> Bool = { ObligationPolicy.gatesNextSession(records: ConsequenceStore().outstandingOwed(), now: Date()) }
    ) {
        self.store = store
        self.notificationService = notificationService
        self.consequenceService = consequenceService
        self.shieldService = shieldService
        self.obligationGate = obligationGate
        #if DEBUG
        applyDebugSessionPhaseIfNeeded()
        #endif
    }

    #if DEBUG
    /// Verification-only: force a session phase + minimal display state via simctl
    /// env (e.g. `SIMCTL_CHILD_TITHE_SESSION_PHASE=earlyExitConfirm`) so the core-
    /// loop covers can be framebuffer-captured without driving a real session.
    /// Pairs with OnboardingState's isOnboardingComplete override (same env var) so
    /// the Dashboard hosts the cover. Removed by the ios-clean pass before release.
    private func applyDebugSessionPhaseIfNeeded() {
        let env = ProcessInfo.processInfo.environment
        guard let envPhase = env["TITHE_SESSION_PHASE"] else { return }
        // Part 2 plan 5 (ruling L12): `-titheSeedSession <node>` supplies per-node values so the
        // redesign covers reproduce their fixture strings; without it the 2026-07 values stand.
        let seed = SessionSeed.node(arguments: ProcessInfo.processInfo.arguments).map(SessionSeed.values(for:))
        let phaseStr = seed?.phase ?? envPhase
        durationMinutes = seed?.durationMinutes ?? 45
        remainingSeconds = seed?.remainingSeconds ?? 7 * 60          // "7 MINUTES LEFT" / "38 MINUTES IN"
        selectedAppNames = ["3 apps"]
        activeStartedAt = Date().addingTimeInterval(-TimeInterval(seed?.elapsedSeconds ?? 38 * 60))
        lastSessionDurationSeconds = seed?.lastSessionDurationSeconds ?? 38 * 60
        let remaining = TimeInterval(remainingSeconds)
        // Defer the phase set so the cover transitions false->true while the view
        // is alive — a fullScreenCover won't present a binding that is already true
        // at first render.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in
            switch phaseStr {
            case "active":           self?.phase = .active(scheduledEnd: Date().addingTimeInterval(remaining))
            case "earlyExitUnlock":  self?.phase = .earlyExitUnlock
            case "earlyExitPending": self?.phase = .earlyExitPending
            case "earlyExitConfirm": self?.phase = .earlyExitConfirm
            case "earlyExit":        self?.phase = .earlyExit
            case "sessionComplete":  self?.phase = .completed  // completion cover AX coverage (2026-07-08, F8)
            case "fitnessExitDecision":         self?.phase = .fitnessExitDecision
            case "fitnessConsequenceActive":    self?.phase = .fitnessConsequenceActive(scheduledEnd: Date().addingTimeInterval(remaining))
            case "fitnessConsequenceCompleted": self?.phase = .fitnessConsequenceCompleted
            case "fitnessConsequenceExpired":   self?.phase = .fitnessConsequenceExpired
            default:                 break  // "setup" is driven by HomeView (tab-0 root since Slice B); "idle" stays idle
            }
        }
    }
    #endif

    // MARK: - Public API

    /// Moves to .setup so the session configuration UI can present.
    func beginSetup() {
        phase = .setup
    }

    /// THE session priority lock (Decision Log §4B). Every session entry point —
    /// dashboard, presets, watch, scheduled, calendar — funnels through this one
    /// guard, so only one controller ever owns ManagedSettingsStore at a time.
    /// An active session (or an unresolved exit/consequence flow) is never
    /// displaced; calendar triggers defer silently by design.
    private func canStartSession(source: SessionSource) -> Bool {
        switch phase {
        case .idle, .setup, .completed, .earlyExit,
             .fitnessConsequenceCompleted, .fitnessConsequenceExpired:
            break
        case .active, .earlyExitUnlock, .earlyExitPending, .earlyExitConfirm,
             .fitnessExitDecision, .fitnessConsequenceActive:
            TitheLog.session.info("Session start (\(source.rawValue)) deferred — a session lifecycle is already in progress")
            lastStartRefusal = .lifecycleInProgress
            return false
        }
        // The teeth: an outstanding obligation holds the terms the member set.
        if obligationGate() {
            TitheLog.session.info("Session start (\(source.rawValue)) refused — an obligation is outstanding")
            lastStartRefusal = .obligationOutstanding
            return false
        }
        lastStartRefusal = nil
        return true
    }

    /// Starts the session timer with the given parameters and applies shield enforcement.
    ///
    /// Belt-and-suspenders: shields are applied immediately from the main app AND
    /// via DeviceActivityCenter monitoring (extension applies on intervalDidStart).
    ///
    /// Returns false when the priority lock refuses the start (a session is
    /// already in flight). Callers that need to react — CalendarService — read
    /// the result; UI paths can ignore it because their buttons only render
    /// when no session is active.
    @discardableResult
    func startSession(
        durationMinutes: Int,
        activitySelection: FamilyActivitySelection,
        source: SessionSource = .adHoc
    ) -> Bool {
        // Onboarding incomplete ⇒ no session may begin. Same invariant as
        // `reconcile()`'s pre-onboarding gate, and here for the same reason the
        // empty-selection refusal below is here: "refused at the chokepoint rather
        // than at each entry point, so a future caller inherits the guard."
        //
        // Three callers reach this function, and gating the SELECTION was not
        // enough to cover them. `SessionSetupView` and the watch
        // (`TitheApp.onStartRequest`) both read `BlockedApps.persistedSelection`,
        // which carries the onboarding term. `CalendarService.triggerIfAllowed`
        // does not — it decodes `blockedAppsData` itself and gates only on
        // `calendarSyncEnabled`, a key `OnboardingState.reset()` leaves set. So:
        // enable Calendar sync, delete the account, re-onboard, foreground with a
        // synced meeting inside 15 minutes, and a fully-consequenced session
        // starts behind the onboarding screens for a member who has agreed to no
        // stake. Asking here closes that door and any fourth one.
        //
        // Placed before every other check and before any mutation, so returning
        // false leaves the state machine untouched — the same contract the
        // priority-lock and empty-selection refusals already give their callers.
        // (`startSessionWithoutShields` deliberately does NOT inherit this, the
        // same way it does not inherit the shield guards: it is a DEBUG-only test
        // seam compiled out of Release.)
        guard OnboardingStore().loadIsOnboardingComplete() else {
            TitheLog.session.error("startSession refused (\(source.rawValue, privacy: .public)) — onboarding is not complete; a member who has not finished onboarding has agreed to no stake")
            return false
        }

        guard canStartSession(source: source) else { return false }

        // Nothing to shield means nothing gets blocked — but the clock, the
        // consequence, and the money are all real. That combination is the worst
        // state this product can enter (audit P0-1); an empty selection decodes
        // cleanly, so "it decoded" was never sufficient. Refused at the chokepoint
        // rather than at each entry point, so a future caller inherits the guard.
        // No mutation has happened yet, so returning false here leaves the state
        // machine untouched (same contract as the canStartSession refusal above).
        //
        // Gated on a runtime policy (BlockedApps.requiresSomethingToShield), not a
        // #if: the carve-out mirrors SessionSetupView.canStart — FamilyActivityPicker
        // yields no tokens on simulator, so requiring them would make the app
        // untestable — but a compile-time branch would strip this refusal from
        // every test binary this suite can build (all Simulator SDK), shipping the
        // guard unexercised. See BlockedApps.requiresSomethingToShield's doc comment.
        if BlockedApps.requiresSomethingToShield {
            guard BlockedApps.hasSomethingToShield(activitySelection) else {
                TitheLog.session.error("startSession refused — selection is empty; a session without shields must never carry a consequence")
                return false
            }
        }

        activeSource = source
        ConsequenceTelemetry.recordSessionStart()
        let targetSeconds = durationMinutes * 60
        let now = Date()
        let scheduledEnd = now.addingTimeInterval(Double(targetSeconds))

        self.durationMinutes = durationMinutes
        self.activitySelection = activitySelection
        self.selectedAppNames = ["\(activitySelection.applicationTokens.count) apps"]
        self.activeStartedAt = now
        self.activeTargetSeconds = targetSeconds
        self.remainingSeconds = targetSeconds

        // 1. Encode and write FamilyActivitySelection to App Group for extension access.
        // Abort on failure — the shield extension (intervalDidStart) and
        // reapplyShields both read this blob; starting anyway would enforce
        // stale or missing selections while the UI claims the apps are blocked.
        // No shields, App Group flags, or phase transitions have happened yet,
        // so returning false here leaves the state machine untouched (same
        // contract callers already handle for a priority-lock refusal).
        do {
            let encoded = try JSONEncoder().encode(activitySelection)
            AppGroup.defaults.set(encoded, forKey: AppGroup.Keys.blockedAppsData)
        } catch {
            TitheLog.session.error("startSession aborted — FamilyActivitySelection encode failed; shield extension would read stale/missing data: \(error)")
            return false
        }

        // 2. Apply shields immediately from main app (belt-and-suspenders)
        shieldService.applyShields(selection: activitySelection)

        // 3. Write session state flags
        AppGroup.defaults.set(true, forKey: AppGroup.Keys.sessionIsActive)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.earlyExitRequested)
        // The consequence dedup guard belongs to the session that fired it. It was
        // cleared only by returnToIdle() — i.e. by a VIEW's dismiss handler — so a
        // force-quit on the receipt screen left it set, and the NEXT session's early
        // exit hit `guard hasTriggeredForSession == nil` and returned silently: no
        // record, no debit, while the receipt still said money moved. A new session
        // is the honest place to clear it. (audit P1)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.consequenceTriggeredSessionId)
        // FR, I-1 (addendum 54, converted M4): a new hour replaces a window iOS already ended.
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.fitnessEarnBackActive)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.blockingConfirmed)

        // 3b. Write TitheMethod rawValue for shield extension (Plan 03 fitness shield variant)
        if let method = AppGroup.defaults.string(forKey: AppGroup.Keys.selectedMethod) {
            AppGroup.defaults.set(method, forKey: AppGroup.Keys.titheMethod)
        }

        // 5. Persist wall-clock session data
        persistActiveSession(scheduledEnd: scheduledEnd, startedAt: now, targetSeconds: targetSeconds, appNames: selectedAppNames)

        // 5b. Persist the per-session fitness goal so the shield extension and the
        // fitness exit decision screen read a real target instead of zeros.
        persistFitnessGoalForSessionStart()

        // 6. Start DeviceActivityCenter monitoring (extension will also apply shields on intervalDidStart)
        shieldService.startMonitoring(durationMinutes: durationMinutes)

        phase = .active(scheduledEnd: scheduledEnd)
        startTimer(scheduledEnd: scheduledEnd)

        // Notify CommunityService so Cloud Function can set isInSession: true
        if let uid = Auth.auth().currentUser?.uid, let communityService = communityService {
            Task { @MainActor in
                communityService.writeSessionEvent(uid: uid, type: "start")
                communityService.writePresence(
                    uid: uid, isActive: true, sessionStartedAt: now, sessionSource: source.rawValue
                )
            }
        }
        return true
    }

    /// TEST SEAM ONLY — starts a session that is NOT shielded. Never call from production.
    ///
    /// App *names* are display strings; shields need `FamilyActivitySelection` tokens, so this
    /// path cannot block anything. It applies no shields, starts no DeviceActivity monitoring,
    /// writes neither `blockedAppsData` nor `sessionIsActive` — but it does arm the full
    /// consequence and start the clock.
    ///
    /// It was named `startSession` until build 27 and carried a production caller: the watch
    /// bridge fell through to it whenever `blockedAppsData` was absent, which is the state after
    /// EVERY session (`clearActiveSession` deletes that key). Members starting from the wrist got
    /// a real countdown, a real "$10 if you break early", and zero apps blocked — charged without
    /// protection, the worst state this product can enter (audit 2026-08-06, P0-1). The name now
    /// says what it does so the next production call site is obviously wrong in review.
    ///
    /// Wrapped in `#if DEBUG`: a name is the only thing that ever stopped a second
    /// production call site from reaching this function, and this function is
    /// literally what P0-1 fell through to. Compiled out of Release entirely so
    /// that class of mistake can't ship, however it's introduced. The Tithe scheme's
    /// TestAction builds Debug (`Tithe.xcodeproj/xcshareddata/xcschemes/Tithe.xcscheme`),
    /// and no target in this project overrides `SWIFT_ACTIVE_COMPILATION_CONDITIONS`
    /// away from the project-level `DEBUG $(inherited)`, so every test call site
    /// (SessionServiceTests, CalendarServiceTests, ShieldBrandingTests) still compiles.
    #if DEBUG
    @discardableResult
    func startSessionWithoutShields(
        durationMinutes: Int,
        selectedAppNames: [String],
        source: SessionSource = .adHoc
    ) -> Bool {
        guard canStartSession(source: source) else { return false }
        activeSource = source
        ConsequenceTelemetry.recordSessionStart()
        let targetSeconds = durationMinutes * 60
        let now = Date()
        let scheduledEnd = now.addingTimeInterval(Double(targetSeconds))

        self.durationMinutes = durationMinutes
        self.selectedAppNames = selectedAppNames
        self.activeStartedAt = now
        self.activeTargetSeconds = targetSeconds
        self.remainingSeconds = targetSeconds

        // Starting a session clears the previous session's consequence dedup guard,
        // on BOTH start paths — see the shielded overload for why. Kept in sync here
        // so the guard's lifecycle never depends on which entry point ran.
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.consequenceTriggeredSessionId)

        // Write TitheMethod rawValue for shield extension (Plan 03 fitness shield variant)
        if let method = AppGroup.defaults.string(forKey: AppGroup.Keys.selectedMethod) {
            AppGroup.defaults.set(method, forKey: AppGroup.Keys.titheMethod)
        }

        persistActiveSession(scheduledEnd: scheduledEnd, startedAt: now, targetSeconds: targetSeconds, appNames: selectedAppNames)

        // Persist the per-session fitness goal (no-op for non-wellbeing methods).
        persistFitnessGoalForSessionStart()

        phase = .active(scheduledEnd: scheduledEnd)
        startTimer(scheduledEnd: scheduledEnd)

        // Notify CommunityService so Cloud Function can set isInSession: true
        if let uid = Auth.auth().currentUser?.uid, let communityService = communityService {
            Task { @MainActor in
                communityService.writeSessionEvent(uid: uid, type: "start")
                communityService.writePresence(
                    uid: uid, isActive: true, sessionStartedAt: now, sessionSource: source.rawValue
                )
            }
        }
        return true
    }
    #endif

    /// Records an early exit and transitions to appropriate phase based on TitheMethod.
    ///
    /// - For .wellbeing: shields remain up, transitions to .fitnessConsequenceActive.
    ///   FitnessConsequenceService (started by ConsequenceService dispatch) owns shield clearing.
    /// - For all other methods: shields cleared immediately, transitions to .earlyExit.
    func confirmEarlyExit() {
        // The only legal entry is Gate 2 (`requestEarlyExit` → `.earlyExitPending`),
        // which is how the one production caller — EarlyExitDecisionView — presents.
        // This method shipped with NO guard while its four siblings all had one, so
        // any phase could run the exit: most damagingly `.fitnessConsequenceActive`,
        // where it cleared the earn-back shields and double-incremented the weekly
        // break count (audit P0-3).
        guard phase == .earlyExitPending else { return }

        let method = AppGroup.defaults.string(forKey: AppGroup.Keys.selectedMethod)
            .flatMap { TitheMethod(rawValue: $0) }

        stopTimer()

        let elapsed = Int(Date().timeIntervalSince(activeStartedAt ?? Date()))
        lastSessionDurationSeconds = elapsed  // set BEFORE phase transition

        let startedAt = activeStartedAt ?? Date()
        let endedAt = Date()

        let session = FocusSession(
            id: UUID(),
            startedAt: startedAt,
            endedAt: endedAt,
            durationSeconds: elapsed,
            targetDurationSeconds: activeTargetSeconds ?? 0,
            selectedAppNames: selectedAppNames,
            outcome: .earlyExit,
            source: activeSource.rawValue
        )

        if method == .wellbeing {
            // FITNESS PATH: defer recording until the user commits to a consequence
            // (chooseFitnessCharity / chooseFitnessDebt). If they instead pick
            // "Continue session" via reapplyShields, the deferred session is
            // discarded so the eventual natural completion is the only record.
            deferredFitnessSession = session
            // Clear shields and stop monitoring — user is choosing their consequence.
            shieldService.clearShields()
            AppGroup.defaults.set(false, forKey: AppGroup.Keys.sessionIsActive)
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.earlyExitRequested)

            // Increment weekly break count for repeat-break detection
            FitnessDebtManager.incrementBreakCount()

            // Notify CommunityService — sessionStartedAt lets the backend's
            // "end" handler compute focused hours.
            if let uid = Auth.auth().currentUser?.uid, let communityService = communityService {
                let source = activeSource.rawValue
                Task { @MainActor in
                    communityService.writeSessionEvent(uid: uid, type: "end", sessionStartedAt: startedAt)
                    communityService.writePresence(
                        uid: uid, isActive: false, sessionStartedAt: nil, sessionSource: source
                    )
                }
            }

            // Route to decision screen — user chooses charity or two-day carry-forward
            phase = .fitnessExitDecision

            // Spec §4.2 — the decision must be taken against TODAY, not against the
            // snapshot written when the session began. Started here, at the single
            // entry to `.fitnessExitDecision`, so there is one refresh per decision.
            startFitnessProgressRefreshForDecision()

        } else {
            // STANDARD PATH (two-gate money flow): the slide warned — now HOLD the
            // exit while the user reviews the exact consequence on 14 Exit confirm.
            // Shields STAY UP and nothing moves until confirmTitheAndExit; "Go back"
            // (reapplyShields) discards this and resumes the session.
            deferredEarlyExitSession = session
            phase = .earlyExitConfirm
        }
    }

    /// 14 Exit confirm — "Confirm and step away". The point of no return for the
    /// money consequence: records the deferred early-exit session, clears shields,
    /// and fires the consequence (the single trigger for this session). Mirrors the
    /// fitness path's deferred-commit pattern (chooseFitnessCharity / chooseFitnessDebt).
    func confirmTitheAndExit() {
        guard phase == .earlyExitConfirm else { return }

        // The clock kept running while the member read this screen — but the TIMER
        // did not: confirmEarlyExit calls stopTimer() before handing off, and there
        // is no deadline on .earlyExitConfirm. A member who sat here past their own
        // session end was charged for a session they actually completed.
        //
        // reapplyShields already handles exactly this case for "Go back"; this is the
        // same rule on the other branch. Reaching your scheduled end without a
        // CONFIRMED exit is a completion, whichever button you were looking at.
        // (audit P1)
        if let scheduledEnd = loadScheduledEnd(), scheduledEnd <= Date() {
            TitheLog.session.info("confirmTitheAndExit: session had already reached its scheduled end — completing, not charging")
            deferredEarlyExitSession = nil
            completeNaturally()
            return
        }

        let method = AppGroup.defaults.string(forKey: AppGroup.Keys.selectedMethod)
            .flatMap { TitheMethod(rawValue: $0) }

        // Capture the schedule end BEFORE clearing the active session.
        let scheduledEnd = loadScheduledEnd()
            ?? (activeStartedAt ?? Date()).addingTimeInterval(Double(activeTargetSeconds ?? 0))

        if let session = deferredEarlyExitSession {
            store.record(session)
            deferredEarlyExitSession = nil
        }

        // Capture BEFORE clearActiveSession() — it nils activeStartedAt and
        // resets activeSource, and the community write below needs both.
        let sessionStartedAtForEvent = activeStartedAt
        let sessionSourceForEvent = activeSource.rawValue

        shieldService.clearShields()
        AppGroup.defaults.set(false, forKey: AppGroup.Keys.sessionIsActive)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.earlyExitRequested)
        clearActiveSession()

        // Read through OnboardingStore with the same TitheAmountPolicy.floor default every UI
        // surface uses. A raw double(forKey:) returns 0.0 when the key was
        // never written (fitness-path users never visit Screen9_Amount) —
        // which would execute a $0 consequence against a UI that promised $5.
        let titheAmount = OnboardingStore().loadTitheAmount() ?? TitheAmountPolicy.floor
        let capturedConsequenceService = consequenceService
        let capturedUserId = Auth.auth().currentUser?.uid ?? "unknown"
        Task {
            await capturedConsequenceService.trigger(
                method: method,
                titheAmount: titheAmount,
                fitnessGoal: nil,
                sessionScheduledEnd: scheduledEnd,
                userId: capturedUserId
            )
        }

        // Notify CommunityService so Cloud Function can set isInSession: false
        if let uid = Auth.auth().currentUser?.uid, let communityService = communityService {
            Task { @MainActor in
                communityService.writeSessionEvent(
                    uid: uid, type: "end", sessionStartedAt: sessionStartedAtForEvent
                )
                communityService.writePresence(
                    uid: uid, isActive: false, sessionStartedAt: nil, sessionSource: sessionSourceForEvent
                )
            }
        }

        phase = .earlyExit
    }

    /// Examines AppGroup.defaults and resumes or auto-completes a session if one was in progress.
    /// Call this from the app's scene phase handler (.active) and on cold launch.
    ///
    /// Only runs from `.idle` (cold launch) or a genuinely running focus session.
    /// Any other phase means the state machine is already handling exit/consequence/completion —
    /// reconciliation would disrupt those flows (e.g., overriding earlyExitPending with .completed).
    ///
    /// The predicate is deliberately NOT `phase.isActive`. That property is true for
    /// `.fitnessConsequenceActive` too (shields are up, so "active" is the right answer
    /// for shield-facing callers), and `chooseFitnessEarnBack` intentionally leaves the
    /// active-session keys in the App Group for the earn-back window. Together those
    /// made `reconcile()` collapse a live earn-back back into `.active` on the FIRST
    /// foreground — which is guaranteed, because earning back means backgrounding the
    /// app to go move. The member returned to a resurrected timer; goal-met could no
    /// longer resolve (`enterFitnessConsequenceCompleted` guards on the phase it had
    /// just destroyed); and the revived clock ran into `completeNaturally()`, recording
    /// a SECOND, `.completed` session for a window they had broken (audit P0-3).
    func reconcile() {
        // THE INVARIANT, and it sits above everything else in this method on
        // purpose: onboarding incomplete ⇒ no session can legitimately exist ⇒
        // whatever session keys are in the App Group are debris. Purge them and
        // stay idle. Never resurrect, never complete, never record.
        //
        // This is the launch-time half of a fix whose completion-time half
        // (`OnboardingState.completeOnboarding`) shipped in build 27 and was not
        // enough: `reconcile()` runs from `TitheApp`'s `.onAppear` and from every
        // scenePhase `.active`, both of which fire while the member is still
        // inside onboarding — so the sweep at the finish line always ran second.
        //
        // How debris survives into a state where onboarding reads incomplete.
        // Three routes; only the first two are verified in this codebase:
        //
        //   1. `OnboardingState.reset()` (Delete Account) sets the onboarding
        //      flag false and touches none of these keys. VERIFIED in code.
        //   2. `applyDebugStartOverridesIfNeeded` sets the flag false at
        //      `OnboardingState.swift:302` and the `didSet` at `:179` persists it,
        //      so any DEBUG launch with `TITHE_START_SCREEN` set reproduces this
        //      state exactly. VERIFIED in code — but DEBUG-only, so it cannot
        //      explain a TestFlight device walk.
        //   3. An App Group container outliving a delete/reinstall. UNVERIFIED
        //      platform behavior — asserted by the original bug report, not
        //      confirmed here, and in tension with the fact that the onboarding
        //      flag lives in the SAME suite (`tithe.onboarding.isComplete`) and
        //      would have survived alongside the session keys.
        //
        // Nothing below depends on which route ran. Whatever the provenance, the
        // shape left behind is a FULL mid-session key set (past `scheduledEnd` +
        // `startedAt` + a real target), which sails through `autoComplete`'s
        // target guard and mints a phantom `.completed` — the completion sound
        // and "Complete." screen for a member who has never started a session
        // (build-28 device walk).
        guard OnboardingStore().loadIsOnboardingComplete() else {
            Self.purgeStaleSessionState(
                reason: "onboarding is not complete — nobody who has not finished onboarding can have started a session"
            )
            return
        }
        expireStaleFitnessDebtIfNeeded()
        if settleDeliveredTask == nil {
            settleDeliveredTask = Task { @MainActor [weak self] in
                await self?.settleDeliveredFitnessDebtIfNeeded()
                self?.settleDeliveredTask = nil
            }
        }
        // Step 3, M4 (addendum 45): an earn-back window open when iOS ended the app comes back as
        // earn back, never as the broken hour (F1). Only from `.idle`: a live earn back is already
        // `.fitnessConsequenceActive` and the guard below leaves it alone.
        if phase == .idle, AppGroup.defaults.bool(forKey: AppGroup.Keys.fitnessEarnBackActive) {
            restoreFitnessEarnBack()
            return
        }
        guard phase == .idle || phase.isRunningFocusSession else { return }

        guard let scheduledEnd = loadScheduledEnd() else {
            // No active session was persisted — stay idle
            return
        }

        let now = Date()
        if scheduledEnd > now {
            // Session still in progress — resume it
            let remaining = max(0, Int(scheduledEnd.timeIntervalSinceNow))
            remainingSeconds = remaining

            let startedAtInterval = AppGroup.defaults.double(forKey: AppGroup.Keys.sessionStartedAt)
            activeStartedAt = startedAtInterval > 0 ? Date(timeIntervalSince1970: startedAtInterval) : now
            activeTargetSeconds = AppGroup.defaults.integer(forKey: AppGroup.Keys.sessionActiveTargetSeconds)
            // Restore the display target too — durationMinutes otherwise keeps
            // its default after a relaunch, and ActiveSessionView's elapsed mark
            // (durationMinutes*60 − remaining, clamped at 0) reads "0 MINUTES
            // IN" for the whole front of any session longer than that default.
            if let target = activeTargetSeconds, target > 0 {
                durationMinutes = target / 60
            }
            activeSource = AppGroup.defaults.string(forKey: AppGroup.Keys.sessionActiveSource)
                .flatMap { SessionSource(rawValue: $0) } ?? .adHoc

            if let data = AppGroup.defaults.data(forKey: AppGroup.Keys.sessionActiveAppNames),
               let names = try? JSONDecoder().decode([String].self, from: data) {
                selectedAppNames = names
            }

            phase = .active(scheduledEnd: scheduledEnd)
            startTimer(scheduledEnd: scheduledEnd)
        } else {
            // Session has already expired — auto-complete (only if not already completed)
            guard phase != .completed else { return }
            autoComplete(scheduledEnd: scheduledEnd)
        }
    }

    /// In-app early exit request — called directly from ActiveSessionView's "Take My Tithe" button.
    /// No extension communication needed. Transitions to .earlyExitPending for Gate 2 UI.
    func requestEarlyExit() {
        // `isRunningFocusSession`, not `isActive`: the latter is also true during
        // `.fitnessConsequenceActive`, which made "Take My Tithe" live DURING the
        // earn-back lock. Two taps then reached `confirmEarlyExit`, whose wellbeing
        // branch clears shields — unlocking every blocked app without meeting a
        // single goal, while the polling loop kept running against shields that no
        // longer existed (audit P0-3 companion).
        guard phase.isRunningFocusSession else { return }
        phase = .earlyExitPending
    }

    /// [Unlock options] on the shield screen — opens commitUnlock, the exit
    /// chain's new leading gate (core-loop-rebuild §1/§3). Only legal from a
    /// genuinely running session: `isRunningFocusSession`, same predicate as
    /// `requestEarlyExit`, so this cannot be reached during the fitness earn-back
    /// lock either. A pure phase flip — shields stay up (`.earlyExitUnlock.isActive
    /// == true`) and the wall-clock timer is left running exactly as
    /// `requestEarlyExit` leaves it running through `.earlyExitPending`.
    func requestUnlockOptions() {
        guard phase.isRunningFocusSession else { return }
        phase = .earlyExitUnlock
    }

    /// "Keep reclaiming" on commitUnlock — resumes the session. Shields never
    /// dropped while reviewing the unlock screen, so unlike `reapplyShields`
    /// (which restores shields a path may have cleared) this only needs to
    /// re-derive `scheduledEnd`, the associated value `.active` loses on entry
    /// to any gate phase — same loss `.earlyExitPending` takes, recovered here
    /// the same way: read back what `startSession` persisted.
    ///
    /// A `scheduledEnd` already at/past now means the member sat on this screen
    /// through their own session end while the still-running timer's `tick`
    /// (never stopped by `requestUnlockOptions`) already drove the phase to
    /// `.completed` — so the guard below simply no-ops in that case, same as it
    /// does for any other stale call from a phase that has moved on.
    func keepReclaiming() {
        guard phase == .earlyExitUnlock else { return }
        guard let scheduledEnd = loadScheduledEnd() else { return }
        phase = .active(scheduledEnd: scheduledEnd)
    }

    /// "End now" on commitUnlock — advances to Gate 2 (exitPending), the same
    /// destination `requestEarlyExit` uses from a running session.
    func endNow() {
        guard phase == .earlyExitUnlock else { return }
        phase = .earlyExitPending
    }

    /// Step 3, M6 (founder conversion, register section T addendum 45; outcome and strike by her
    /// delegated decisions, addendum 51). U2's "End now": Screen Time access is off while the hour
    /// runs, so the apps are open and the hour ends with nothing charged. Records `.interrupted`
    /// (time not shielded is not counted as reclaimed), lifts the shields, clears the session, and
    /// returns to `.idle`. Never triggers a consequence and never counts a fitness break; the
    /// Screen Time strike recorded at the foreground check (`FocusAuthorizationService`) is unchanged.
    func endHourAccessRevoked() {
        guard phase.isRunningFocusSession else { return }
        stopTimer()

        let startedAt = activeStartedAt ?? Date()
        let endedAt = Date()
        let source = activeSource.rawValue
        store.record(FocusSession(
            id: UUID(),
            startedAt: startedAt,
            endedAt: endedAt,
            durationSeconds: Int(endedAt.timeIntervalSince(startedAt)),
            targetDurationSeconds: activeTargetSeconds ?? 0,
            selectedAppNames: selectedAppNames,
            outcome: .interrupted,
            source: source
        ))

        shieldService.clearShields()
        AppGroup.defaults.set(false, forKey: AppGroup.Keys.sessionIsActive)
        clearActiveSession()

        // The community "end" event, as `completeNaturally` sends it. `startedAt` and `source` were
        // read above, before `clearActiveSession()` reset them.
        if let uid = Auth.auth().currentUser?.uid, let communityService = communityService {
            Task { @MainActor in
                communityService.writeSessionEvent(uid: uid, type: "end", sessionStartedAt: startedAt)
                communityService.writePresence(uid: uid, isActive: false, sessionStartedAt: nil, sessionSource: source)
            }
        }

        phase = .idle
    }

    /// The wall-clock moment the current (or most recently active) session
    /// began — a read-only window onto `activeStartedAt` (private) for
    /// commitUnlock's own "Reclaimed so far" hero figure (spec §4.5).
    /// Deliberately NOT `@Published`: `CommitUnlockView` derives its elapsed
    /// figure from its own `TimelineView(.periodic(from:by:))`, reading THIS
    /// fixed anchor against `context.date` on each tick — the same division
    /// of labor `ActiveSessionView.scheduledEnd`/`remainingMinutes(at:)`
    /// already establishes for the dial (read the immutable anchor once,
    /// let the view's own timeline drive the recompute), so a second
    /// `@Published` ticking clock is not threaded through the service for a
    /// figure only one screen needs.
    var activeSessionStartedAt: Date? { activeStartedAt }

    /// Legacy: checks if ShieldActionExtension wrote an earlyExitRequested flag via UserDefaults.
    /// Retained as a fallback — primary exit flow is now in-app via requestEarlyExit().
    func checkEarlyExitFlag() {
        // Same predicate as requestEarlyExit — this legacy path must not be able to
        // do what the primary one is forbidden from doing (open an exit during the
        // earn-back lock). No target writes `earlyExitRequested` today, so this is
        // currently inert; the guard keeps it correct if it is ever revived.
        guard phase.isRunningFocusSession else { return }
        guard AppGroup.defaults.bool(forKey: AppGroup.Keys.earlyExitRequested) else { return }
        phase = .earlyExitPending
    }

    // MARK: - FD-137-adjacent — fitness weekly break count (proposal `fitness-break-count`)

    /// Pure. `confirmEarlyExit`'s wellbeing arm calls
    /// `FitnessDebtManager.incrementBreakCount()` unconditionally, the moment
    /// shields drop — before the member has chosen anything on the settle
    /// screen. That timing is UNCHANGED by this fix on purpose:
    /// `RedesignExitChain.fitnessExit(sessionService:)` and
    /// `FitnessExitDecisionView.isRepeatBreak`/`.weeklyBreakCount` both read
    /// `FitnessDebtManager.currentWeeklyBreakCount()` at decision-screen-build
    /// time, i.e. AFTER that same increment has already run (confirmed by a
    /// one-off diagnostic assertion run in this proposal's session, not
    /// committed — see the proposal doc §2) — so moving the write later would
    /// silently change what those two screens display for the
    /// CURRENT exit, for every member, not only the ones who reverse. Neither
    /// file is in this fix's edit surface, so the write stays put and only its
    /// UNDO is new: reversing ("Keep reclaiming" / "Go back", both routed
    /// through `reapplyShields()`) is the one outcome the gate's increment
    /// should not have counted, because nothing was taken. Carrying forward,
    /// redirecting to charity, and choosing earn-back all take the exit — the
    /// gate's increment already counted each of those correctly, exactly once,
    /// exactly as it does today.
    static func fitnessBreakCountDelta(reversedFromFitnessExitDecision: Bool) -> Int {
        reversedFromFitnessExitDecision ? -1 : 0
    }

    /// Applies `delta` to the persisted weekly break count, floored at 0 and
    /// routed through `FitnessDebtManager.currentWeeklyBreakCount()` (not a
    /// raw read of the App Group key) so the SAME week-rollover reset that
    /// governs every other reader governs this write too — a decrement cannot
    /// resurrect a counter the week boundary already zeroed. A `delta` of 0 is
    /// a deliberate no-op: it neither reads nor writes the App Group, so a
    /// non-reversing `reapplyShields()` call (the standard money path's two
    /// gates) never touches this key at all.
    private func applyFitnessBreakCountDelta(_ delta: Int) {
        guard delta != 0 else { return }
        let defaults = AppGroup.defaults
        let current = FitnessDebtManager.currentWeeklyBreakCount()
        defaults.set(max(0, current + delta), forKey: AppGroup.Keys.weeklyFitnessBreakCount)
    }

    /// Re-applies shields after user chooses "Stay Focused" in Gate 2.
    /// Delegates to ShieldEnforcementService and resumes the active session.
    ///
    /// FD-137-adjacent (proposal `fitness-break-count`, 2026-09-20): also the
    /// "Keep reclaiming" (redesign `FitnessExitScreen.Choice.keepReclaiming`)
    /// and "Go back" (`FitnessExitDecisionView.goBackButton`) reversal from the
    /// fitness settle screen — both route here with no other distinguishing
    /// call. `wasFitnessExitDecision` is captured BEFORE anything below runs
    /// (deferred-session discard included) because that discard is what
    /// answers "was this a fitness reversal" one line down; capturing it after
    /// would read state this method itself just cleared.
    func reapplyShields() {
        let wasFitnessExitDecision = (phase == .fitnessExitDecision)

        // Discard any deferred early-exit record (fitness or money) — the user is
        // continuing the session, so the eventual natural completion is the
        // only event worth persisting. Without this, a "Continue session"
        // followed by natural completion produced two records.
        deferredFitnessSession = nil
        deferredEarlyExitSession = nil

        // `confirmEarlyExit`'s wellbeing arm increments the weekly break count
        // unconditionally, before the member has chosen anything — left exactly
        // as it was (see `Self.fitnessBreakCountDelta`'s doc for why: the two
        // files that classify a break by reading that count at decision-build
        // time are out of reach for this fix, and must keep reading the exact
        // number they read today). Reversing here is the one outcome that
        // should not have cost a break, so it is the one outcome that undoes it
        // — applied regardless of what the shield-restore branches below decide,
        // because a member who reverses gets no consequence on ANY of those
        // paths, so none of them should carry a break either.
        if wasFitnessExitDecision {
            applyFitnessBreakCountDelta(Self.fitnessBreakCountDelta(reversedFromFitnessExitDecision: true))
        }

        // Shields MUST come back before the session does. This previously logged
        // the failure and resumed anyway, which left the member in the worst
        // possible state: the timer still running and the stake still owed, but
        // no apps actually blocked. They were exposed to the consequence with
        // none of the protection they are paying for.
        //
        // One retry first — `reapplyShields` fails on a missing or undecodable
        // `blockedAppsData` read, and a transient App Group read is worth a
        // second attempt before tearing a session down.
        var restored = shieldService.reapplyShields()
        if !restored {
            TitheLog.session.error("SessionService.reapplyShields: shield restore failed — retrying once")
            restored = shieldService.reapplyShields()
        }

        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.earlyExitRequested)

        guard restored else {
            // Cannot protect the session, so do not run it. End cleanly and
            // charge NOTHING — no `consequenceService.trigger(...)` call here, so
            // no consequence is dispatched. Tithe does not hold a member to a
            // stake for a session it failed to protect.
            //
            // Mirrors the established precedent in `chooseFitnessEarnBack()`,
            // which clears out as a plain early exit when no usable goal exists
            // rather than locking the member into an unmeetable target.
            TitheLog.session.error("SessionService.reapplyShields: restore failed twice — ending session with NO consequence")
            AppGroup.defaults.set(true, forKey: AppGroup.Keys.shieldRestoreFailed)
            shieldService.clearShields()
            clearActiveSession()
            phase = .earlyExit
            return
        }

        // Resume active phase — re-read scheduledEnd from App Group.
        // A nil scheduledEnd means no session was ever persisted (unreachable
        // from the real decision screens) — leave the phase alone rather than
        // fabricate a completion for a session that doesn't exist.
        guard let scheduledEnd = loadScheduledEnd() else { return }

        if scheduledEnd > Date() {
            // The fitness path's confirmEarlyExit flipped sessionIsActive off and
            // stopped DeviceActivity monitoring when it lifted the shields.
            // Continuing the session must restore BOTH: the shield extension's
            // strike logic keys off sessionIsActive, and without a monitoring
            // schedule intervalDidEnd never fires — so if the process dies before
            // the clock runs out, the reapplied shields outlive the session.
            // Ceil the window so monitoring can never end BEFORE scheduledEnd.
            AppGroup.defaults.set(true, forKey: AppGroup.Keys.sessionIsActive)
            let remainingMinutes = max(1, Int(ceil(scheduledEnd.timeIntervalSinceNow / 60)))
            shieldService.startMonitoring(durationMinutes: remainingMinutes)

            remainingSeconds = max(0, Int(scheduledEnd.timeIntervalSinceNow))
            phase = .active(scheduledEnd: scheduledEnd)
            startTimer(scheduledEnd: scheduledEnd)
        } else {
            // The clock ran out while the member sat on the decision screen.
            // There is no session left to continue — and the previous silent
            // no-op stranded them on the decision cover with shields reapplied
            // and (on the fitness path, where confirmEarlyExit stopped the
            // timer) nothing that would ever complete the session. A session
            // that reached its scheduled end without a confirmed exit is a
            // natural completion.
            completeNaturally()
        }
    }

    // MARK: - Fitness Exit Decision Actions

    /// User chose charity from the fitness exit decision screen.
    /// Triggers the charity consequence flow and transitions to earlyExit.
    func chooseFitnessCharity() {
        guard phase == .fitnessExitDecision else { return }

        // Commit the deferred early-exit session record now — the user has
        // chosen a consequence rather than continuing the session.
        if let deferred = deferredFitnessSession {
            store.record(deferred)
            deferredFitnessSession = nil
        }

        clearActiveSession()

        // Same missing-key guard as the early-exit path above: fitness-path
        // users have no persisted amount, and FitnessExitDecisionView displays
        // "$5 goes to charity." — the recorded consequence must match.
        let titheAmount = OnboardingStore().loadTitheAmount() ?? TitheAmountPolicy.floor
        let capturedConsequenceService = consequenceService
        let capturedUserId = Auth.auth().currentUser?.uid ?? "unknown"
        Task {
            await capturedConsequenceService.trigger(
                method: .cause,
                titheAmount: titheAmount,
                fitnessGoal: nil,
                sessionScheduledEnd: Date(),
                userId: capturedUserId
            )
        }

        phase = .earlyExit
    }

    /// Spec §4.3 — has the member already met EVERY configured goal, leaving nothing
    /// to discharge? Both fitness exit branches ask this, and they must not be able
    /// to answer it differently about the same member, so they ask here.
    ///
    /// "Met" is `FitnessRingProgress.isFullyMet`: the compound-AND predicate this
    /// codebase already owns, expressed over already-fetched target/progress pairs.
    /// For the three NUMERIC metrics — steps, active calories, exercise minutes — it
    /// is the pure-value twin of `FitnessConsequenceService`'s
    /// `goal.goals.allSatisfy { healthKitService.hasFulfilledFitnessGoal($0) }`: same
    /// `current >= target` per metric, same AND across metrics, and
    /// `FitnessRingProgress` documents that correspondence at its own definition.
    ///
    /// `.specificWorkout` IS NOW COVERED TOO, but by the refresh rather than by
    /// anything here. This predicate reads whatever number is in the App Group; what
    /// changed (§4.2) is that `refreshFitnessProgressForDecision` puts the member's
    /// real `workoutsCompletedToday()` count there before either branch asks. Until
    /// it did, the only writers routed through `progress(for:)`, which reports
    /// `.specificWorkout` as 0 by design — so `fitnessGoalCurrent` was permanently 0
    /// for a workout-goal member, `isFullyMet` was false no matter how many workouts
    /// they logged, and a member whose goal was "1 logged workout" that they had
    /// already logged was re-locked for the polling loop's first 30 seconds on the
    /// earn-back branch and carried a debt for the full target on the other.
    ///
    /// Two limits on that, stated rather than implied. The count reaches this
    /// predicate ONLY through the decision-time refresh: the session-start seed and
    /// the earn-back polling display still write 0 for a workout member, so the
    /// shield renders 0 progress during an earn-back window. And if the refresh does
    /// not land — no service, unverified reads, a faster tap — the workout member is
    /// back to a 0 they cannot discharge, which is the safe direction but is not the
    /// spec's outcome.
    ///
    /// The HealthKit-backed form could not serve here. This runs at the decision
    /// moment, where the figures the member was just shown on
    /// `FitnessExitDecisionView`, the figures a `FitnessDebt` would be minted from,
    /// and this check all have to be the SAME figures — and those are the App Group
    /// pair. Asking HealthKit separately would let "is it met?" and "what is the
    /// gap?" disagree about one member in one tap, which is the shape the carried-gap
    /// duplicate took.
    ///
    /// A missing primary target returns FALSE, not "discharged". An absent goal is a
    /// different failure with its own guard and its own log line; folding it in here
    /// would hide it behind the wrong explanation.
    ///
    /// WHAT THIS DOES NOT ESTABLISH, STILL: that `current` is current. This is a pure
    /// function of four numbers and cannot vouch for where they came from. Freshness
    /// is `refreshFitnessProgressForDecision`'s job, it runs once on entry to
    /// `.fitnessExitDecision`, and it can fail without saying so here — see its own
    /// doc for the failure direction. When it lands, "already met" means "met today,
    /// as of the decision"; when it does not, it falls back to the session-start
    /// snapshot, which within one day is the conservative reading.
    ///
    /// NOT `private` as of the R1 pass (founder ruling 2026-08-09). A THIRD reader
    /// joined the two branches: `FitnessExitDecisionView` now decides whether to
    /// render a decision AT ALL, so it has to answer "is anything owed?" exactly the
    /// way the branches behind its buttons will. Widening the access is the entire
    /// change — the body, the inputs, and every caller inside this file are untouched.
    /// A second `isFullyMet` written at the view would be free to disagree with the
    /// branch it leads to, which is the shape the carried-gap duplicate took.
    static func fitnessObligationIsDischarged(
        target: Double,
        current: Double,
        secondaryTarget: Double?,
        secondaryCurrent: Double?
    ) -> Bool {
        guard target > 0 else { return false }
        return FitnessRingProgress(
            currentPrimary: current,
            targetPrimary: target,
            currentSecondary: secondaryCurrent,
            targetSecondary: secondaryTarget
        ).isFullyMet
    }

    /// The App Group's four fitness figures, read once in the shape
    /// `fitnessObligationIsDischarged` wants. Secondary values stay nil unless a
    /// secondary metric type is actually on record, so a stale target left by an
    /// earlier compound session cannot invent an obligation for a single-goal one.
    ///
    /// Widened alongside the predicate (R1, 2026-08-09) and for the same reason: the
    /// decision screen must read the four figures in the SAME shape the branches do,
    /// including the `hasSecondary` rule below. Reading the keys itself would let a
    /// stale secondary target invent an obligation on the screen that the branch then
    /// declines to mint.
    static func fitnessProgressSnapshot(
        _ defaults: UserDefaults
    ) -> (target: Double, current: Double, secondaryTarget: Double?, secondaryCurrent: Double?) {
        let hasSecondary = defaults.string(forKey: AppGroup.Keys.fitnessGoalSecondaryType)
            .flatMap { FitnessGoalType(rawValue: $0) } != nil
        return (
            target: defaults.double(forKey: AppGroup.Keys.fitnessGoalTarget),
            current: defaults.double(forKey: AppGroup.Keys.fitnessGoalCurrent),
            secondaryTarget: hasSecondary ? defaults.double(forKey: AppGroup.Keys.fitnessGoalSecondaryTarget) : nil,
            secondaryCurrent: hasSecondary ? defaults.double(forKey: AppGroup.Keys.fitnessGoalSecondaryCurrent) : nil
        )
    }

    // MARK: - Spec §4.2 — freshness at the decision moment

    /// Starts the one refresh a fitness exit decision gets. Fire-and-forget by
    /// design: `confirmEarlyExit` is synchronous and the member must see their
    /// options immediately, so the screen is presented against the values already on
    /// record and updated in place when the read returns.
    ///
    /// Cancels any predecessor, which does NOT stop it: `refreshAll()` is
    /// non-throwing and observes no cancellation, so a superseded refresh completes
    /// its HealthKit read either way. What the cancel buys is enforced at the single
    /// write point in `refreshFitnessProgressForDecision` — a cancelled refresh may
    /// still read, but may not write the pair or bump the revision. So two entries
    /// inside one round trip (break → decision → "Continue session" → break again)
    /// leave one writer, not two.
    ///
    /// That matters beyond tidiness. Within a session a stale write is bounded — day
    /// totals only climb, so the loser writes a lower figure and errs toward holding
    /// the member to their goal. Across a metric-type change in Settings it is not:
    /// the predecessor would write the OLD metric's value under the NEW goal type.
    private func startFitnessProgressRefreshForDecision() {
        fitnessProgressRefreshTask?.cancel()
        fitnessProgressRefreshTask = Task { [weak self] in
            await self?.refreshFitnessProgressForDecision()
        }
    }

    /// Spec §4.2 — re-read today's fitness progress from HealthKit and write it to
    /// the App Group pair, at the moment the member is deciding.
    ///
    /// THE INVARIANT THIS EXISTS TO HOLD:
    ///
    ///     The figures shown to the member on `FitnessExitDecisionView`, the figures
    ///     `fitnessObligationIsDischarged` reads, and the figures a `FitnessDebt` is
    ///     minted from are the SAME App Group pair. The refresh has one write point —
    ///     this method. No caller asks HealthKit separately at decision time.
    ///
    /// That is why this writes to the App Group rather than handing a value to each
    /// branch: three readers that each fetched their own would be free to disagree
    /// about one member in one tap, which is the shape the carried-gap duplicate took.
    ///
    /// WHAT IT WRITES, AND WHAT IT DOES NOT. Only the two `current` keys. Targets and
    /// metric types are left exactly as the member was shown them — this method's job
    /// is freshness of progress, not re-deriving the goal, and re-deriving it from
    /// onboarding here would let a benchmark edited mid-session move the target under
    /// a decision in flight.
    ///
    /// PER-METRIC ROUTING. `dayValue(for:)`, not `progress(for:)`: the latter reports
    /// `.specificWorkout` as 0 by design for its own callers, which is why a
    /// workout-goal member's `fitnessGoalCurrent` was permanently 0 and §4.3 could
    /// never discharge for them. Numeric metrics come from their day totals, workouts
    /// from `workoutsCompletedToday()`. See `HealthKitService.dayValue(for:)` for how
    /// far that routing does and does not propagate.
    ///
    /// IT ALSO REFRESHES THE VERDICT, NOT ONLY THE FIGURES (2026-08-09). "Can we read
    /// HealthKit at all?" was a fact recorded once during onboarding and never
    /// revisited, so a deny-once-grant-later member was refused here forever on a
    /// verdict that had stopped being true. Freshness is now applied to both: when the
    /// stored verdict is not `true`, this re-probes through the health service before
    /// the guard below decides anything. Same law, same fail-safe direction, and still
    /// one write point for each — the service owns the verdict, this method owns the
    /// pair.
    ///
    /// THE FAILURE DIRECTION IS SAFE, WITH ONE STATED EXCEPTION. Every way this can
    /// fail — no service wired, reads still unverified after a re-probe, the member
    /// deciding before the read returns, or this refresh having been superseded by a
    /// later one — leaves the previous values in place rather than writing a guess.
    /// Cancellation is honoured at the write point below and nowhere else: a cancelled
    /// refresh still completes
    /// its `refreshAll()` (that call neither throws nor observes cancellation), it
    /// simply may not write what it read. Within one day the retained values are
    /// lower-or-equal (the day totals only climb), so the member is held to at least
    /// as much as they owe:
    /// under-discharge, never false discharge. THE EXCEPTION, not papered over: for a
    /// session spanning midnight the retained snapshot is YESTERDAY'S total, which can
    /// exceed today's. A successful refresh is what corrects that case; a failed one
    /// leaves the pre-existing §4.2 defect in place rather than curing it. This method
    /// makes that case rarer, not impossible.
    ///
    /// It also does not make the decision atomic. A member who taps faster than
    /// HealthKit answers decides on the pre-refresh pair — consistently, since all
    /// three readers see the same pair, and conservatively, per the direction above.
    private func refreshFitnessProgressForDecision() async {
        let defaults = AppGroup.defaults

        // The App Group's metric identity is what says WHICH values to fetch. Absent
        // keys mean no goal is on record, which both decision branches already
        // diagnose for themselves — refreshing nothing into nothing would only
        // invent a figure for them to misread.
        guard let primaryType = defaults.string(forKey: AppGroup.Keys.fitnessGoalType)
            .flatMap({ FitnessGoalType(rawValue: $0) }) else { return }

        guard let health = healthKitService else {
            TitheLog.session.error("fitness exit decision: no health service wired — deciding against the session-start snapshot")
            return
        }

        // The same three-state read `chooseFitnessEarnBack` uses, for the same P0-4
        // reason and with the same asymmetry: refuse only on positive evidence that
        // we cannot read. An unverified service's totals are zeros, and writing those
        // over a good seed would inflate the carried gap rather than deflate it —
        // harm in the other direction, so it is refused too.
        //
        // VERIFICATION FRESHNESS FOLLOWS THE SAME LAW AS PROGRESS FRESHNESS (2026-08-09).
        // Everything below this line used to read a verdict that could never change
        // after onboarding. `healthReadsVerified` was written only by
        // `HealthKitService.applyReadVerification(_:)`, called only from
        // `requestAuthorization()`, called only from the priming screen — so a member
        // who denied Health once and granted it later in iOS Settings kept a stale
        // `false` for the life of the install. This guard then declined to write,
        // `chooseFitnessEarnBack` declined to lock, and the whole fitness path was
        // dead for them with nothing said. Every guard was behaving correctly; the
        // FACT was old. Found on a device walk, Leg 2, 2026-08-09.
        //
        // So when the stored verdict is anything other than `true` — explicitly false
        // OR absent, because absence is not trust either — re-probe first. The order
        // is the fix: this has to complete BEFORE the guard below, which is the line
        // that used to end the story.
        var probed = defaults.object(forKey: AppGroup.Keys.healthReadsVerified) as? Bool
        if probed != true {
            let reprobed = await health.reverifyReadAccess()

            // The RE-READ, not `reprobed`, is what the guard consults, and that is
            // load-bearing rather than stylistic. `reverifyReadAccess()` is defined to
            // write its verdict through the service's single write point;
            // `chooseFitnessEarnBack` reads that same App Group key and holds no
            // reference to any service. Acting on a return value the App Group never
            // received would let this refresh proceed on a verdict the branch that
            // acts on it will never see — the two halves disagreeing about one member
            // in one tap, which is the shape every §4.2 note in this file exists to
            // prevent. There is exactly one verdict write point and it is not here.
            probed = defaults.object(forKey: AppGroup.Keys.healthReadsVerified) as? Bool
            if probed != reprobed {
                TitheLog.session.error("fitness exit decision: re-probe returned \(reprobed) but the stored verdict is \(String(describing: probed)) — deciding on the stored verdict, which is what the earn-back branch reads")
            }
        }

        guard probed ?? health.hasVerifiedReadAccess else {
            TitheLog.session.error("fitness exit decision: health reads unverified after a re-probe — keeping the session-start snapshot rather than overwriting it with zeros")
            return
        }

        await health.refreshAll()

        // Two ways this read can have been overtaken, both checked at the write point
        // because that is the only place either can be enforced.
        //
        // CANCELLED: a successor refresh was started, so this one's numbers are the
        // older read. `refreshAll()` does not throw and does not observe cancellation
        // — a cancelled task runs its HealthKit round trip to completion regardless —
        // so nothing upstream of here stops it. What `cancel()` buys is exactly this
        // line: the loser still reads, and cannot write or bump. Checked BEFORE the
        // phase check because a superseded refresh is superseded whatever the phase.
        //
        // WRONG PHASE: the member chose while the read was in flight. Writing now
        // would change the figures out from under a decision already taken — and on
        // the earn-back branch the polling loop owns these keys from that point on.
        // Note what this does NOT distinguish: it tests which PHASE, not which
        // DECISION, so two refreshes alive in the same `.fitnessExitDecision` are both
        // admitted by it. The cancellation check above is what separates those.
        guard !Task.isCancelled, phase == .fitnessExitDecision else { return }

        let secondaryType = defaults.string(forKey: AppGroup.Keys.fitnessGoalSecondaryType)
            .flatMap { FitnessGoalType(rawValue: $0) }

        defaults.set(health.dayValue(for: primaryType), forKey: AppGroup.Keys.fitnessGoalCurrent)
        if let secondaryType {
            defaults.set(health.dayValue(for: secondaryType), forKey: AppGroup.Keys.fitnessGoalSecondaryCurrent)
        }

        // Tell the decision screen the pair moved. See the property's own note: it is
        // the only signal it can get.
        fitnessProgressRevision &+= 1
    }

    /// User chose to carry the fitness deficit forward over FitnessDebt.carryForwardDays.
    /// Creates a FitnessDebt record and persists it to App Group.
    func chooseFitnessDebt() {
        // Step 3, M2 (founder conversion, register section T addendum 45): earn back's "Carry it
        // forward instead" reaches here from `.fitnessConsequenceActive` too.
        let fromEarnBack: Bool
        if case .fitnessConsequenceActive = phase {
            fromEarnBack = true
        } else {
            guard phase == .fitnessExitDecision else { return }
            fromEarnBack = false
        }
        if fromEarnBack {
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.fitnessEarnBackActive)   // M4
            // Stop the poller before the mint, so no tick lands on a debt already chosen, and
            // lift the shields earn back re-applied.
            stopFitnessEarnBack?()
            shieldService.clearShields()
        }

        // Commit the deferred early-exit session record now — the user has
        // chosen to carry forward rather than continue.
        if let deferred = deferredFitnessSession {
            store.record(deferred)
            deferredFitnessSession = nil
        }

        let defaults = AppGroup.defaults
        let target = defaults.double(forKey: AppGroup.Keys.fitnessGoalTarget)
        // M2 (F2): from earn back, the poller may have zeroed the current and not yet ticked;
        // the progress on record when earn back began is the floor.
        let current = fromEarnBack
            ? max(defaults.double(forKey: AppGroup.Keys.fitnessGoalCurrent),
                  defaults.double(forKey: AppGroup.Keys.fitnessEarnBackBaselineCurrent))
            : defaults.double(forKey: AppGroup.Keys.fitnessGoalCurrent)
        let goalTypeRaw = defaults.string(forKey: AppGroup.Keys.fitnessGoalType) ?? "steps"
        let goalType = FitnessGoalType(rawValue: goalTypeRaw) ?? .steps

        // A zero target means the goal keys are absent — `double(forKey:)` returns 0
        // for a missing key, and `CompoundFitnessGoal.clearKeys` wipes them at every
        // earn-back terminal. Minting a debt from that produced "Carried forward:
        // 0 steps per day", which is not a consequence, just a confusing line. The
        // sibling path (chooseFitnessEarnBack) already refuses to lock behind an
        // unmeetable target; this refuses to carry a meaningless one. (audit P1)
        guard target > 0 else {
            TitheLog.session.error("chooseFitnessDebt: no fitness goal on record — clearing out as a plain early exit rather than minting a zero-target debt")
            shieldService.clearShields()
            clearActiveSession()
            phase = .earlyExit
            return
        }

        // Optional secondary metric — each metric carries its own deficit forward.
        let secondaryType = defaults.string(forKey: AppGroup.Keys.fitnessGoalSecondaryType)
            .flatMap { FitnessGoalType(rawValue: $0) }
        let secondaryTarget: Double? = secondaryType != nil ? defaults.double(forKey: AppGroup.Keys.fitnessGoalSecondaryTarget) : nil
        let secondaryCurrent: Double? = secondaryType == nil ? nil : fromEarnBack
            ? max(defaults.double(forKey: AppGroup.Keys.fitnessGoalSecondaryCurrent),
                  defaults.double(forKey: AppGroup.Keys.fitnessEarnBackBaselineSecondaryCurrent))
            : defaults.double(forKey: AppGroup.Keys.fitnessGoalSecondaryCurrent)

        // Spec §4.3: nothing left to discharge, so nothing to carry.
        //
        // Same treatment as the target guard above, and deliberately not a second
        // special case beside it. That guard was added because a zero TARGET minted
        // "Carried forward: 0 steps per day" — "not a consequence, just a confusing
        // line". §4.1 then made the carried figure the GAP rather than the whole
        // goal, which re-opened the identical line through a different door: a
        // member who had already met their goal got a real target, a zero gap, and
        // the same empty debt. Both doors close on the same idea — there is no
        // obligation here — rather than on two separate arithmetic accidents.
        guard !Self.fitnessObligationIsDischarged(
            target: target, current: current,
            secondaryTarget: secondaryTarget, secondaryCurrent: secondaryCurrent
        ) else {
            TitheLog.session.error("chooseFitnessDebt: every configured goal already met — clearing out as a plain early exit rather than minting a zero-gap debt")
            shieldService.clearShields()
            clearActiveSession()
            phase = .earlyExit
            return
        }

        // `latestBreakDate` is the break INSTANT, not the midnight `startDate`
        // holds (founder ruling 2026-09-10, R11): the 48-hour earn-back window
        // runs from right now, not from tomorrow's midnight. `startDate` is
        // unaffected, it still opens tomorrow and keeps driving the carried-
        // days clock, the day-7 alert, and the day-14 ceiling.
        let debt = FitnessDebt(
            goalType: goalType,
            originalGoal: target,
            completedProgress: current,
            secondaryGoalType: secondaryType,
            secondaryOriginalGoal: secondaryTarget,
            secondaryCompletedProgress: secondaryCurrent,
            startDate: Calendar.current.startOfDay(for: Date().addingTimeInterval(86400)),
            weeklyBreakCount: FitnessDebtManager.currentWeeklyBreakCount(),
            latestBreakDate: Date()
        )
        FitnessDebtManager.saveDebt(debt)

        // Record consequence as pending — the debt is the consequence. The primary
        // carried daily figure is the headline; the secondary is captured too.
        //
        // NOTE (spec §4.1, 2026-08-07): this stores the CARRIED DAILY figure, which
        // this change corrected from "the whole original goal" to "the gap ÷ the
        // window". Records written by earlier builds hold the old, larger number and
        // are not migrated — the ledger shows them verbatim. Flagged, not decided.
        let record = ConsequenceRecord(
            id: UUID(),
            triggeredAt: Date(),
            method: .wellbeing,
            amountOrGoal: debt.carriedDailyGap,
            goalType: goalType,
            secondaryGoalType: secondaryType,
            secondaryAmountOrGoal: debt.secondaryCarriedDailyGap,
            outcome: .pending
        )
        let store = ConsequenceStore()
        store.append(record)

        clearActiveSession()
        phase = .earlyExit
    }

    /// User chose "Return to yourself now" on the fitness exit decision screen.
    ///
    /// This is the "locked out until you meet the goal(s)" path: it re-applies the
    /// shields that `confirmEarlyExit` lifted, starts the HealthKit polling loop via
    /// the consequence dispatch, and holds the user in `.fitnessConsequenceActive`.
    /// The blocked apps stay locked until every configured goal is met (compound
    /// AND) or the original session window passes. Unlike charity/carry-forward,
    /// the active-session App Group state is NOT cleared — the polling loop owns it
    /// until a terminal state.
    func chooseFitnessEarnBack() {
        guard phase == .fitnessExitDecision else { return }

        // Commit the deferred early-exit session record — a consequence is chosen.
        if let deferred = deferredFitnessSession {
            store.record(deferred)
            deferredFitnessSession = nil
        }

        // The earn-back deadline is the original session end. confirmEarlyExit left
        // the active-session keys (and the blocked-apps selection) in the App Group,
        // so both reapplyShields and loadScheduledEnd can read them here.
        let scheduledEnd = loadScheduledEnd() ?? Date()

        // Two ways a target can be unmeetable, and both must clear out rather than
        // lock: no goal configured, or no proven HealthKit read access. The second
        // is the one that shipped broken — `requestAuthorization` does not throw on
        // READ denial, so a member who tapped "Don't Allow" was held behind a goal
        // whose progress always read 0, for the entire window, and then handed a
        // carry-forward debt they had no way to avoid (audit P0-4).
        // Refuse ONLY on positive evidence that we cannot read — never on an absent
        // flag. `bool(forKey:)` returns false for a missing key, so the first version
        // of this guard treated "never probed" as "denied" and refused every
        // earn-back on DEBUG builds (which skip the probe entirely) and for any
        // member who had authorized HealthKit in a PREVIOUS version, since nothing
        // back-filled the flag for them. That turned "Move to unlock now" into an
        // instant "Carried." — the failure terminal — on the primary wellbeing path.
        //
        // Three-state read: explicitly false → refuse; explicitly true → allow;
        // absent → ask the live service, and allow if it has no objection.
        //
        // That third branch was dead until `hasVerifiedReadAccess` became a protocol
        // REQUIREMENT rather than an extension-only member. Extension-only members
        // dispatch statically, and this reference is a `HealthKitServiceProtocol?`,
        // so the ask always resolved to the protocol's optimistic `true` default and
        // this line was effectively `probed ?? true`. It never reached the live
        // service at all. See HealthKitService.swift.
        //
        // Still true, and deliberately left alone: the catch branch of
        // `requestAuthorization()` sets `isAuthorized = false` but does NOT write the
        // App Group key, so a member whose Health access is restricted by Screen Time
        // or MDM lands here with the key absent. The fallback is now the only thing
        // refusing that lock — it is load-bearing, not a courtesy.
        //
        // THE VERDICT CAN NOW CHANGE UNDER THIS READ (2026-08-09). It used to be
        // written once at onboarding and never again, which is what made a member who
        // denied Health and later granted it in iOS Settings permanently unable to
        // reach this lock. `refreshFitnessProgressForDecision` now re-probes on entry
        // to `.fitnessExitDecision` whenever the stored verdict is not `true`, and
        // writes the result through the health service's single write point — the same
        // key this line reads. So by the time a member has read the screen and tapped,
        // this read is normally the FRESH verdict, and the deny-once-grant-later member
        // gets the lock they asked for.
        //
        // FRESH IN ONE DIRECTION ONLY. A verdict already on record as `true` is never
        // re-probed (deliberate — no HealthKit round trip on the healthy path; the
        // anti-probe-every-break control test pins that trade). So a member who GRANTS
        // and later REVOKES in iOS Settings is read stale here: the lock arms, the
        // polling loop reads 0 forever, and the window expires into a carry-forward
        // debt they could not avoid — P0-4's harm shape, inverted, deliberately
        // untreated in this change and tracked as its own backlog item.
        //
        // THE RACE IS REAL AND RESOLVES SAFELY. That refresh is a fire-and-forget
        // `Task`; nothing here awaits it, and nothing can — this method is synchronous
        // and the member may tap the instant the screen appears. A tap that beats the
        // probe reads the OLD verdict and clears out as a plain early exit. That is the
        // correct loser: clearing out costs the member one unlocked window, while the
        // alternative — assuming a grant we have not yet confirmed — is a lockout
        // behind a goal that may read 0 forever, which is P0-4 itself. It is also
        // self-correcting, because the next break re-probes again. Do not "fix" this by
        // awaiting or by defaulting the absent case to `true`.
        let probed = AppGroup.defaults.object(forKey: AppGroup.Keys.healthReadsVerified) as? Bool
        let healthReadable = probed ?? (healthKitService?.hasVerifiedReadAccess ?? true)
        guard let goal = CompoundFitnessGoal.fromOnboarding(), healthReadable else {
            if !healthReadable {
                TitheLog.session.error("chooseFitnessEarnBack: health reads unverified — refusing to lock; clearing out as a plain early exit")
            }
            // Never lock the user out with an unmeetable target. Clear out as a
            // plain early exit instead.
            shieldService.clearShields()
            clearActiveSession()
            phase = .earlyExit
            return
        }

        // Spec §4.3: nothing left to discharge, so nothing to lock behind.
        //
        // This branch used to re-block the apps and enter `.fitnessConsequenceActive`
        // for a member who had ALREADY met every configured goal. The polling loop
        // would eventually notice and release them — but `startGoalPolling` runs no
        // immediate tick, so the first evaluation is 30 seconds out, and its opening
        // `goal.persist(primaryCurrent: 0, secondaryCurrent: 0)` zeroes the App Group
        // progress the shield extension renders. The member met their goal, chose the
        // path named "Move to unlock now", and watched their apps go back behind a
        // shield reading 0 progress. §4.3 says their apps unlock; a 30-second relock
        // is not an unlock.
        //
        // Same predicate and same clear-out as the carry-forward sibling. Placed
        // AFTER the guard above so "no goal configured" and "health unreadable" keep
        // their own diagnoses — an absent goal is not a discharged one.
        let progress = Self.fitnessProgressSnapshot(AppGroup.defaults)
        guard !Self.fitnessObligationIsDischarged(
            target: progress.target, current: progress.current,
            secondaryTarget: progress.secondaryTarget, secondaryCurrent: progress.secondaryCurrent
        ) else {
            TitheLog.session.error("chooseFitnessEarnBack: every configured goal already met — clearing out as a plain early exit rather than re-blocking a member with nothing left to earn")
            shieldService.clearShields()
            clearActiveSession()
            phase = .earlyExit
            return
        }

        // Step 3, M2 (F2): the progress on record now, before the poller zeroes it.
        AppGroup.defaults.set(progress.current, forKey: AppGroup.Keys.fitnessEarnBackBaselineCurrent)
        AppGroup.defaults.set(progress.secondaryCurrent ?? 0, forKey: AppGroup.Keys.fitnessEarnBackBaselineSecondaryCurrent)

        // Clear any stale consequence dedup guard so trigger() is GUARANTEED to
        // start the polling loop. The wellbeing path never reaches
        // ConsequenceConfirmationView (which normally clears it), so a leftover
        // guard from a prior consequence would make trigger() no-op — re-applying
        // shields with no earn-back loop would lock the user out permanently.
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.consequenceTriggeredSessionId)

        // Re-block the apps and restore monitoring as a backstop for the remaining
        // window. FitnessConsequenceService.handleExpired also clears shields on the
        // polling timer, so the user can never be left permanently locked out.
        if !shieldService.reapplyShields() {
            TitheLog.session.error("chooseFitnessEarnBack: shield restore failed — earn-back window running WITHOUT app blocking")
        }
        // Ceil, and never below 1 — matching the resume path. Integer truncation
        // meant any window under 60s yielded 0 and monitoring was SKIPPED entirely,
        // leaving an in-process Combine timer as the only thing that could ever lift
        // these shields. That timer dies with the process, so a member who killed the
        // app during a short earn-back window stayed blocked until they happened to
        // relaunch Tithe. (audit P1)
        let remainingMinutes = max(1, Int(ceil(scheduledEnd.timeIntervalSinceNow / 60)))
        shieldService.startMonitoring(durationMinutes: remainingMinutes)

        let capturedConsequenceService = consequenceService
        let capturedUserId = Auth.auth().currentUser?.uid ?? "unknown"
        Task {
            await capturedConsequenceService.trigger(
                method: .wellbeing,
                titheAmount: 0,
                fitnessGoal: goal,
                sessionScheduledEnd: scheduledEnd,
                userId: capturedUserId
            )
        }

        // Step 3, M4 (addendum 45): the window is open, so a relaunch after iOS ends the app
        // restores earn back (`reconcile()`).
        // M4F-4 (2026-10-01, T3b re-read P3-2 hardening): the window's goal goes on record before
        // the marker, with the progress already on record (not zeroed), so a death before the
        // trigger Task's `startGoalPolling` still restores rather than clearing out.
        goal.persist(primaryCurrent: progress.current, secondaryCurrent: progress.secondaryCurrent ?? 0)
        AppGroup.defaults.set(true, forKey: AppGroup.Keys.fitnessEarnBackActive)
        phase = .fitnessConsequenceActive(scheduledEnd: scheduledEnd)
    }

    /// Step 3, M4 (founder conversion, register section T addendum 45; met after the end counts as
    /// met, addendum 51). Restores earn back after iOS ended the app. With no end time or no goal
    /// on record it clears out and records nothing (fail toward the member). Otherwise the phase
    /// comes back first, the shields come back only while the end is ahead, and the poller resumes;
    /// `FitnessConsequenceService.resumeGoalPolling` checks the goal before the end time.
    /// T3b, P1-A (addendum 53): the goal is the window's own (`earnBackGoalOnRecord`); its absence
    /// means a terminal already recorded the window, so the clear-out records nothing again.
    private func restoreFitnessEarnBack() {
        guard let scheduledEnd = loadScheduledEnd(), let goal = Self.earnBackGoalOnRecord(AppGroup.defaults) else {
            TitheLog.session.error("restoreFitnessEarnBack: no end time or no goal on record, clearing out and recording nothing")
            shieldService.clearShields()
            clearActiveSession()
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.fitnessEarnBackActive)
            return
        }
        phase = .fitnessConsequenceActive(scheduledEnd: scheduledEnd)
        if scheduledEnd > Date(), !shieldService.reapplyShields() {
            TitheLog.session.error("restoreFitnessEarnBack: shield restore failed, earn back resumes without app blocking")
        }
        resumeFitnessEarnBack?(goal, scheduledEnd)
    }

    /// T3b, P1-A (register addendum 53). The goal of the earn-back window on record: the App Group
    /// goal keys `FitnessConsequenceService.startGoalPolling` persists and only a terminal
    /// (`handleGoalMet` / `handleExpired`) clears. nil when they are absent, which means the
    /// terminal already ran and recorded the window. Never the member's current settings.
    static func earnBackGoalOnRecord(_ d: UserDefaults) -> CompoundFitnessGoal? {
        let target = d.double(forKey: AppGroup.Keys.fitnessGoalTarget)
        guard target > 0,
              let type = d.string(forKey: AppGroup.Keys.fitnessGoalType).flatMap(FitnessGoalType.init(rawValue:)) else { return nil }
        let secondary: FitnessGoal? = d.string(forKey: AppGroup.Keys.fitnessGoalSecondaryType)
            .flatMap(FitnessGoalType.init(rawValue:))
            .flatMap { t in let st = d.double(forKey: AppGroup.Keys.fitnessGoalSecondaryTarget); return st > 0 ? FitnessGoal(type: t, target: st) : nil }
        return CompoundFitnessGoal(primary: FitnessGoal(type: type, target: target), secondary: secondary)
    }

    /// Transitions to .fitnessConsequenceCompleted — called by TitheApp when FitnessConsequenceService
    /// reports goal met. Shields were already cleared by FitnessConsequenceService.
    func enterFitnessConsequenceCompleted() {
        guard case .fitnessConsequenceActive = phase else { return }
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.fitnessEarnBackActive)   // Step 3, M4 (addendum 45)
        clearActiveSession()
        phase = .fitnessConsequenceCompleted
    }

    /// Transitions to .fitnessConsequenceExpired — called by TitheApp when FitnessConsequenceService
    /// reports timer expired. Shields cleared by DeviceActivityMonitorExtension.intervalDidEnd.
    func enterFitnessConsequenceExpired() {
        guard case .fitnessConsequenceActive = phase else { return }
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.fitnessEarnBackActive)   // Step 3, M4 (addendum 45)
        clearActiveSession()
        phase = .fitnessConsequenceExpired
    }

    /// Returns the session to .idle. Call after user dismisses the completion or consequence screen.
    func returnToIdle() {
        // Defensive cleanup — a deferred fitness session that survived to here
        // means the state machine reached a terminal state without choosing
        // charity, debt, or continue. Discard rather than persist a record that
        // no decision was made for.
        deferredFitnessSession = nil
        // Clear any stale early exit flag before returning to idle
        AppGroup.defaults.set(false, forKey: AppGroup.Keys.earlyExitRequested)
        // Clear the consequence dedup guard so the next session's consequence can
        // fire. The wellbeing earn-back path resolves via SessionCompleteView (which
        // calls returnToIdle), not ConsequenceConfirmationView, so this is where its
        // guard gets cleared — without it, the next session's trigger() would no-op.
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.consequenceTriggeredSessionId)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.fitnessEarnBackActive)   // Step 3, M4 (addendum 45)
        phase = .idle
    }

    // MARK: - Timer Control

    private func startTimer(scheduledEnd: Date) {
        stopTimer()
        timerCancellable = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.tick(scheduledEnd: scheduledEnd)
            }
    }

    private func stopTimer() {
        timerCancellable?.cancel()
        timerCancellable = nil
    }

    // MARK: - Tick

    private func tick(scheduledEnd: Date) {
        let remaining = max(0, Int(scheduledEnd.timeIntervalSinceNow))
        remainingSeconds = remaining
        if remaining <= 0 {
            completeNaturally()
        }
    }

    /// Test seam: places the service in the earn-back lock without running the
    /// HealthKit-backed dispatch that `chooseFitnessEarnBack` performs. Same
    /// contract as `simulateTick` — internal visibility for testing only.
    func enterFitnessConsequenceActiveForTesting(scheduledEnd: Date) {
        phase = .fitnessConsequenceActive(scheduledEnd: scheduledEnd)
    }

    /// Used in tests to directly trigger a tick for a given scheduledEnd.
    /// Not part of public production API — internal visibility for testing only.
    func simulateTick(scheduledEnd: Date) {
        tick(scheduledEnd: scheduledEnd)
    }

    // MARK: - Natural Completion

    private func completeNaturally() {
        // Clear shields, stop monitoring, and reset all session flags
        shieldService.clearShields()
        AppGroup.defaults.set(false, forKey: AppGroup.Keys.sessionIsActive)
        AppGroup.defaults.set(false, forKey: AppGroup.Keys.earlyExitRequested)

        stopTimer()
        lastSessionDurationSeconds = activeTargetSeconds ?? 0  // set BEFORE phase transition

        let startedAt = activeStartedAt ?? Date()
        let endedAt = Date()
        let session = FocusSession(
            id: UUID(),
            startedAt: startedAt,
            endedAt: endedAt,
            durationSeconds: activeTargetSeconds ?? 0,
            targetDurationSeconds: activeTargetSeconds ?? 0,
            selectedAppNames: selectedAppNames,
            outcome: .completed,
            source: activeSource.rawValue
        )
        store.record(session)
        clearActiveSession()
        notificationService.fireSessionComplete()

        // Notify CommunityService so Cloud Function can set isInSession: false.
        // clearActiveSession() above already reset activeStartedAt/activeSource —
        // read both from the recorded session instead.
        if let uid = Auth.auth().currentUser?.uid, let communityService = communityService {
            Task { @MainActor in
                communityService.writeSessionEvent(uid: uid, type: "end", sessionStartedAt: startedAt)
                communityService.writePresence(
                    uid: uid, isActive: false, sessionStartedAt: nil,
                    sessionSource: session.source ?? SessionSource.adHoc.rawValue
                )
            }
        }

        remainingSeconds = 0
        phase = .completed
    }

    /// Removes the active-session keys, but ONLY when `sessionScheduledEnd` is
    /// present — that guard is the method's precondition, not an optimization,
    /// and it is deliberately not "purge anything found":
    ///
    ///   • A `startedAt` + target set with no `scheduledEnd` therefore survives.
    ///     Harmless: `loadScheduledEnd()` is the only way into the resume and
    ///     auto-complete branches, so nothing can resurrect that remnant.
    ///   • More importantly it makes the pre-onboarding gate a structural no-op
    ///     in exactly the case where its own flag read is untrustworthy. The
    ///     onboarding flag and these keys live in the SAME App Group suite, so a
    ///     read that fails (protected data unavailable at launch, a container
    ///     that will not open) fails for both: the flag reads false AND
    ///     `scheduledEnd` reads 0, and this returns without deleting anything.
    ///     The gate cannot destroy a live session's state by misreading the flag,
    ///     because a misread of the flag implies a misread of the keys.
    ///
    /// Shields are deliberately NOT touched here. The path this replaced
    /// (`autoComplete`) called `clearShields()` on its way through, so a purge is
    /// strictly less forceful than what used to happen. Leaving them is the
    /// conservative choice: pre-onboarding there is no trustworthy signal that
    /// shields belong to the debris rather than to something else on the device,
    /// and lifting a member's app blocking from a cleanup path is not a decision
    /// this function should be making. Worth revisiting if a clean trigger appears.
    ///
    /// Three callers, three provenances — which is what `reason` is for: it is
    /// logged verbatim, so a Console line says WHICH invariant fired.
    ///   • `reconcile()`'s pre-onboarding gate — the launch-time invariant, and
    ///     the one that actually closes this bug family.
    ///   • `OnboardingState.completeOnboarding()` — belt, at the moment the
    ///     member crosses the line.
    ///   • `autoComplete`'s refusal — a key set with no target on record.
    ///
    /// Static so onboarding can call it without holding the service. See
    /// `OnboardingState.completeOnboarding` for why it is needed there.
    ///
    /// RENAMED from `clearStaleSessionStateAfterOnboarding`. That name described
    /// one caller, had already stopped being true when `autoComplete` began
    /// calling it, and would have been actively misleading once the launch gate
    /// — which runs *before* onboarding, not after it — became the third.
    nonisolated static func purgeStaleSessionState(reason: String) {
        let defaults = AppGroup.defaults
        guard defaults.double(forKey: AppGroup.Keys.sessionScheduledEnd) > 0 else { return }
        TitheLog.session.info("purging stale active-session state — \(reason, privacy: .public)")
        for key in [
            AppGroup.Keys.sessionScheduledEnd,
            AppGroup.Keys.sessionStartedAt,
            AppGroup.Keys.sessionActiveTargetSeconds,
            AppGroup.Keys.sessionActiveAppNames,
            AppGroup.Keys.sessionActiveSource,
            AppGroup.Keys.sessionIsActive,
            AppGroup.Keys.earlyExitRequested,
            AppGroup.Keys.fitnessEarnBackActive,   // Step 3, M4 (addendum 45)
        ] {
            defaults.removeObject(forKey: key)
        }
    }

    private func autoComplete(scheduledEnd: Date) {
        // A session with no recorded target never actually ran — the key set is
        // partial or stale. Completing it would mint a zero-duration record and
        // play the completion sound for a session that never existed.
        let persistedTarget = AppGroup.defaults.integer(forKey: AppGroup.Keys.sessionActiveTargetSeconds)
        guard persistedTarget > 0 || (activeTargetSeconds ?? 0) > 0 else {
            TitheLog.session.error("autoComplete refused — no session target on record; clearing stale keys instead")
            Self.purgeStaleSessionState(reason: "no session target on record — the key set is partial, so it never described a real session")
            return
        }

        // Clear shields in case they're still applied (e.g., extension didn't fire intervalDidEnd)
        shieldService.clearShields()
        AppGroup.defaults.set(false, forKey: AppGroup.Keys.sessionIsActive)
        AppGroup.defaults.set(false, forKey: AppGroup.Keys.earlyExitRequested)

        stopTimer()

        let startedAtInterval = AppGroup.defaults.double(forKey: AppGroup.Keys.sessionStartedAt)
        let startedAt = startedAtInterval > 0 ? Date(timeIntervalSince1970: startedAtInterval) : scheduledEnd.addingTimeInterval(-Double(activeTargetSeconds ?? 0))
        let targetSecs = AppGroup.defaults.integer(forKey: AppGroup.Keys.sessionActiveTargetSeconds)
        // Keep the display target honest for the terminal screen —
        // SessionCompleteView's "X of Y minutes" reads durationMinutes, which
        // still holds its default after a relaunch.
        if targetSecs > 0 { durationMinutes = targetSecs / 60 }
        // Restore the source from the App Group — autoComplete runs after a
        // relaunch, where the in-memory activeSource was lost with the process.
        activeSource = AppGroup.defaults.string(forKey: AppGroup.Keys.sessionActiveSource)
            .flatMap { SessionSource(rawValue: $0) } ?? .adHoc
        var appNames: [String] = []
        if let data = AppGroup.defaults.data(forKey: AppGroup.Keys.sessionActiveAppNames),
           let names = try? JSONDecoder().decode([String].self, from: data) {
            appNames = names
        }

        lastSessionDurationSeconds = targetSecs > 0 ? targetSecs : (activeTargetSeconds ?? 0)

        let session = FocusSession(
            id: UUID(),
            startedAt: startedAt,
            endedAt: scheduledEnd,
            durationSeconds: targetSecs > 0 ? targetSecs : (activeTargetSeconds ?? 0),
            targetDurationSeconds: targetSecs > 0 ? targetSecs : (activeTargetSeconds ?? 0),
            selectedAppNames: appNames.isEmpty ? selectedAppNames : appNames,
            outcome: .completed,
            source: activeSource.rawValue
        )
        store.record(session)
        clearActiveSession()
        notificationService.fireSessionComplete()

        // Notify CommunityService — mirrors completeNaturally. This path was
        // the stuck-flag source (Decision #19): a session that auto-completes
        // after a relaunch never emitted its "end" event, so isInSession
        // stayed true server-side forever AND the practice never registered
        // for aggregate presence (lastSessionAt rides the same "end" event —
        // Decision #28). startedAt/session were captured above, before
        // clearActiveSession() reset the in-memory state.
        if let uid = Auth.auth().currentUser?.uid, let communityService = communityService {
            Task { @MainActor in
                communityService.writeSessionEvent(uid: uid, type: "end", sessionStartedAt: startedAt)
                communityService.writePresence(
                    uid: uid, isActive: false, sessionStartedAt: nil,
                    sessionSource: session.source ?? SessionSource.adHoc.rawValue
                )
            }
        }

        remainingSeconds = 0
        phase = .completed
    }

    // MARK: - Persistence Helpers

    private func persistActiveSession(scheduledEnd: Date, startedAt: Date, targetSeconds: Int, appNames: [String]) {
        AppGroup.defaults.set(scheduledEnd.timeIntervalSince1970, forKey: AppGroup.Keys.sessionScheduledEnd)
        AppGroup.defaults.set(startedAt.timeIntervalSince1970, forKey: AppGroup.Keys.sessionStartedAt)
        AppGroup.defaults.set(targetSeconds, forKey: AppGroup.Keys.sessionActiveTargetSeconds)
        AppGroup.defaults.set(activeSource.rawValue, forKey: AppGroup.Keys.sessionActiveSource)
        if let data = try? JSONEncoder().encode(appNames) {
            AppGroup.defaults.set(data, forKey: AppGroup.Keys.sessionActiveAppNames)
        }
    }

    private func loadScheduledEnd() -> Date? {
        let interval = AppGroup.defaults.double(forKey: AppGroup.Keys.sessionScheduledEnd)
        guard interval > 0 else { return nil }
        return Date(timeIntervalSince1970: interval)
    }

    /// This method is the day-14 ceiling sweep (2026-09-10 amendment, founder
    /// ruling 2 / 7 / 14, R4). History: build-24/audit-P1 deleted a carried
    /// debt once its 2-day earn-back window closed, because at the time
    /// nothing else could ever end a lingering one. Tabs & Surfaces Task 1
    /// stopped that deletion and made this method a no-op logger, since there
    /// was still no absolute ceiling, only `obDebtSettle`'s explicit carry
    /// or settle. This amendment gives the debt an actual close: an
    /// unsettled debt reaching day 14 from `startDate` is closed as lapsed,
    /// kept in `FitnessDebtManager`'s history and removed from the active key,
    /// on the first foreground sweep at or after the ceiling. Before the
    /// ceiling, it still only logs; it never mutates a debt that has not
    /// reached day 14.
    ///
    /// Called from reconcile(), so every foreground sweeps it — EXCEPT while
    /// onboarding is incomplete, where reconcile's pre-onboarding gate returns
    /// before reaching this. Harmless: the only surfaces that read a debt
    /// (Dashboard, FitnessExitDecisionView) live behind the onboarding gate in
    /// `TitheApp.body` and cannot render before then.
    func expireStaleFitnessDebtIfNeeded() {
        guard let debt = FitnessDebtManager.loadStoredDebt() else { return }
        guard debt.isPastCeiling() else {
            if Date() >= debt.earnBackEndDate {
                TitheLog.session.info("fitness debt carried past its 48-hour earn-back; open until day 14")
            }
            return
        }
        TitheLog.session.info("fitness debt reached the 14-day ceiling; closing as lapsed")
        FitnessDebtManager.closeDebt(outcome: .lapsed)
        fitnessDebtRevision &+= 1
    }

    /// R10 (founder ruling 2026-09-10): a carried debt whose remaining gap has been
    /// delivered since the most recent break closes as settled. Runs after the
    /// ceiling sweep on every foreground reconcile, only when Health reads are
    /// verified. Never lapses; the sweep owns that.
    func settleDeliveredFitnessDebtIfNeeded() async {
        guard let debt = FitnessDebtManager.loadStoredDebt(), !debt.isPastCeiling() else { return }
        guard let health = healthKitService, health.hasVerifiedReadAccess else { return }
        // The guard above already requires now < debt.ceilingDate, so the window's
        // end is always Date(); no min() against the ceiling is needed here.
        let end = Date()
        let primary = await health.fetchTotal(for: debt.goalType, from: debt.latestBreakDate, to: end)
        guard primary >= debt.remainingDeficit else { return }
        var secondaryCovered = true
        if let type = debt.secondaryGoalType, let secondaryGap = debt.secondaryRemainingDeficit {
            secondaryCovered = await health.fetchTotal(for: type, from: debt.latestBreakDate, to: end) >= secondaryGap
        }
        guard secondaryCovered else { return }
        // A second break can land while the awaits above are in flight, merging
        // into a larger stored debt with a new latestBreakDate (FitnessDebtManager
        // .saveDebt). Re-read and compare the whole value before closing, so that
        // merge is not silently closed as settled against the smaller, stale gap.
        guard let current = FitnessDebtManager.loadStoredDebt(), current == debt else {
            TitheLog.session.info("stored fitness debt changed while the delivery read was in flight, leaving it for the next reconcile")
            return
        }
        TitheLog.session.info("fitness debt delivered since the most recent break; closing as settled")
        FitnessDebtManager.closeDebt(outcome: .settled)
        fitnessDebtRevision &+= 1
    }

    /// Writes the per-session compound fitness goal (steps + optional active minutes)
    /// to the App Group so the shield extension and the fitness exit decision screen
    /// read a real target instead of zeros. No-op unless the user's method is
    /// `.wellbeing`. Current progress starts at 0 — the earn-back polling loop
    /// updates it once the user chooses to earn their way back in.
    private func persistFitnessGoalForSessionStart() {
        let method = AppGroup.defaults.string(forKey: AppGroup.Keys.selectedMethod)
            .flatMap { TitheMethod(rawValue: $0) }
        guard method == .wellbeing, let goal = CompoundFitnessGoal.fromOnboarding() else { return }
        // Seed progress from what the member has ALREADY done today, not from zero.
        //
        // The other writers of `fitnessGoalCurrent` are the earn-back polling loop,
        // which runs solely after "Move to unlock now", and the §4.2 decision-time
        // refresh. Before either existed this value stayed 0 for the whole session:
        // the shield read "0 / 8,000 steps" no matter how far the member had walked,
        // and chooseFitnessDebt computed its deficit against a 100% shortfall —
        // carrying forward the entire goal and punishing the member for steps they
        // had actually taken. (audit P1)
        //
        // This seed still routes through `progress(for:)`, which reports
        // `.specificWorkout` as 0 — so a workout member is seeded at 0 and stays
        // there until the decision-time refresh replaces it. Left alone deliberately:
        // widening it changes what the shield renders mid-session, which is §4.2's
        // display half and not this change.
        let progress = healthKitService?.currentProgress(for: goal)
        goal.persist(
            primaryCurrent: progress?.primary ?? 0,
            secondaryCurrent: progress?.secondary ?? 0
        )
    }

    private func clearActiveSession() {
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.sessionScheduledEnd)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.sessionStartedAt)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.sessionActiveTargetSeconds)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.sessionActiveAppNames)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.sessionActiveSource)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.blockedAppsData)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.sessionIsActive)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.earlyExitRequested)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.blockingConfirmed)
        activeStartedAt = nil
        activeTargetSeconds = nil
        activeSource = .adHoc
    }

    // MARK: - Platform Surfaces (Live Activity + Ledger widget)

    /// What a phase transition means for the Live Activity / Watch bridge —
    /// extracted from `syncPlatformSurfaces` as a PURE function of
    /// `(phase, activeStartedAt)` so `CoreLoopPhaseTests` can walk the exit
    /// chain and assert this decision directly, without touching ActivityKit
    /// (whose real `Activity.request` is a silent no-op in the test target —
    /// no Live Activity entitlement — so asserting against it proves
    /// nothing; see that test file's header for the seam this replaces).
    enum PlatformSurfaceSync: Equatable {
        /// The activity is (or should remain) live, but THIS phase carries no
        /// `scheduledEnd` of its own (the three exit-chain gates) — leave
        /// whatever `.active` already raised exactly as it is. This is the
        /// case the pre-fix code got wrong: it matched only the literal
        /// `.active` case and fell into its `else` (end) branch for every one
        /// of these.
        case leaveRunning
        /// This phase carries fresh schedule data to raise (or re-anchor) the
        /// activity against.
        case raise(startedAt: Date, scheduledEnd: Date)
        /// End the activity — either shields came down, or this phase is
        /// deliberately excluded from Live Activity exposure even though
        /// shields may still be up (see `SessionPhase.carriesLiveActivity`).
        case end
    }

    /// Core-loop-rebuild §3: "the activity-end seam gates on shields-down,
    /// not `phase == .active`" — for the exit chain specifically. Gated on
    /// `SessionPhase.carriesLiveActivity`, NOT `shieldsUp`: those two are
    /// different questions (shields-up is the enforcement truth;
    /// carriesLiveActivity is which of the shields-up phases are also
    /// approved for Lock Screen / Dynamic Island exposure — see that
    /// property's own doc comment for why `.fitnessConsequenceActive` is
    /// shields-up but does NOT carry the activity). The brief's named mutant
    /// (keying this on `isRunningFocusSession` instead) kills the
    /// unlock-survival test, because that property is `false` for every gate
    /// phase in the exit chain; folding `.fitnessConsequenceActive` into
    /// `carriesLiveActivity` kills the fitness-seam test, because the earn-back
    /// window must stay in-app.
    static func platformSurfaceSync(
        for phase: SessionPhase, activeStartedAt: Date?, now: Date = Date()
    ) -> PlatformSurfaceSync {
        guard phase.carriesLiveActivity else { return .end }
        guard case .active(let scheduledEnd) = phase else {
            // The exit-chain gates carry the activity but no scheduledEnd of
            // their own — leave the data `.active` already raised untouched.
            return .leaveRunning
        }
        return .raise(startedAt: activeStartedAt ?? now, scheduledEnd: scheduledEnd)
    }

    /// Driven by `phase.didSet` — the ONE place session transitions reach
    /// the OS surfaces. Delegates the decision to `platformSurfaceSync`
    /// (above) and only acts on it here, where the actual ActivityKit /
    /// WatchConnectivity calls live. The two terminal recording phases
    /// additionally refresh the Ledger widget's snapshot.
    private func syncPlatformSurfaces(oldPhase: SessionPhase) {
        guard phase != oldPhase else { return }

        switch Self.platformSurfaceSync(for: phase, activeStartedAt: activeStartedAt) {
        case .raise(let startedAt, let scheduledEnd):
            let line = SessionLiveActivityController.currentConsequenceLine()
            SessionLiveActivityController.sync(
                isActive: true, startedAt: startedAt, scheduledEnd: scheduledEnd, consequenceLine: line
            )
            WatchSessionBridge.sync(
                isActive: true, startedAt: startedAt, scheduledEnd: scheduledEnd, consequenceLine: line
            )
        case .leaveRunning:
            break
        case .end:
            SessionLiveActivityController.sync(
                isActive: false, startedAt: nil, scheduledEnd: nil, consequenceLine: ""
            )
            WatchSessionBridge.sync(
                isActive: false, startedAt: nil, scheduledEnd: nil, consequenceLine: ""
            )
        }

        if phase == .completed || phase == .earlyExit {
            SessionLiveActivityController.refreshLedgerSnapshot(force: true)
        }
    }

    // MARK: - Formatted Display

    /// Remaining time as MM:SS string. Always >= "00:00".
    var remainingFormatted: String {
        let seconds = max(0, remainingSeconds)
        let minutes = seconds / 60
        let secs = seconds % 60
        return String(format: "%02d:%02d", minutes, secs)
    }
}
