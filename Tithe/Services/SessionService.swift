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
final class SessionService: ObservableObject {

    // MARK: - Published State

    @Published private(set) var phase: SessionPhase = .idle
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

    // MARK: - Private State

    private var timerCancellable: AnyCancellable?
    private var activeStartedAt: Date?
    private var activeTargetSeconds: Int?

    /// Holds a fitness-path early-exit `FocusSession` between `confirmEarlyExit` and
    /// the decision point in `chooseFitnessCharity`/`chooseFitnessDebt`. Recorded only
    /// if the user proceeds with the consequence — discarded if they choose
    /// "Continue session" via `reapplyShields`. Without this defer, the fitness
    /// path wrote the early-exit record immediately and a subsequent natural
    /// completion produced a second record for the same session.
    /// Transient (not persisted): on app-kill the active session reconciles via
    /// `loadScheduledEnd()` instead.
    private var deferredFitnessSession: FocusSession?

    // MARK: - Dependencies

    private let store: SessionStoreProtocol
    private let notificationService: NotificationServiceProtocol
    private let consequenceService: ConsequenceServiceProtocol
    private let shieldService: ShieldEnforcementProtocol

    /// Optional reference to CommunityService for writing session events to Firestore.
    /// Wired in TitheApp.init() in Plan 03. Guards at call sites prevent crashes when nil.
    var communityService: CommunityService?

    /// Active fitness debt from a previous broken wellbeing session (3-day carry-forward).
    /// Loaded from App Group on access; nil if no debt or debt period expired.
    var activeFitnessDebt: FitnessDebt? {
        FitnessDebtManager.loadActiveDebt()
    }

    // MARK: - Initializer

    init(
        store: SessionStoreProtocol = SessionStore(),
        notificationService: NotificationServiceProtocol = NotificationService.shared,
        consequenceService: ConsequenceServiceProtocol = NoOpConsequenceService(),
        shieldService: ShieldEnforcementProtocol = ShieldEnforcementService()
    ) {
        self.store = store
        self.notificationService = notificationService
        self.consequenceService = consequenceService
        self.shieldService = shieldService
    }

    // MARK: - Public API

    /// Updates the current FamilyActivitySelection (called from SessionSetupView picker).
    func setActivitySelection(_ selection: FamilyActivitySelection) {
        activitySelection = selection
    }

    /// Moves to .setup so the session configuration UI can present.
    func beginSetup() {
        phase = .setup
    }

    /// Moves to .setup and pre-fills duration/apps from a saved preset.
    func beginSetupWithPreset(_ preset: SessionPreset) {
        durationMinutes = preset.durationMinutes
        selectedAppNames = preset.selectedAppNames
        phase = .setup
    }

    /// Starts the session timer with the given parameters and applies shield enforcement.
    ///
    /// Belt-and-suspenders: shields are applied immediately from the main app AND
    /// via DeviceActivityCenter monitoring (extension applies on intervalDidStart).
    func startSession(durationMinutes: Int, activitySelection: FamilyActivitySelection) {
        let targetSeconds = durationMinutes * 60
        let now = Date()
        let scheduledEnd = now.addingTimeInterval(Double(targetSeconds))

        self.durationMinutes = durationMinutes
        self.activitySelection = activitySelection
        self.selectedAppNames = ["\(activitySelection.applicationTokens.count) apps"]
        self.activeStartedAt = now
        self.activeTargetSeconds = targetSeconds
        self.remainingSeconds = targetSeconds

        // 1. Encode and write FamilyActivitySelection to App Group for extension access
        if let encoded = try? JSONEncoder().encode(activitySelection) {
            AppGroup.defaults.set(encoded, forKey: AppGroup.Keys.blockedAppsData)
        }

        // 2. Apply shields immediately from main app (belt-and-suspenders)
        shieldService.applyShields(selection: activitySelection)

        // 3. Write session state flags
        AppGroup.defaults.set(true, forKey: AppGroup.Keys.sessionIsActive)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.earlyExitRequested)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.blockingConfirmed)

        // 3b. Write rotating shield quote for ShieldConfigExtension
        let shieldQuote = CopyBank.blockScreenGreetings.randomElement() ?? CopyBank.blockScreenGreetings[0]
        AppGroup.defaults.set(shieldQuote, forKey: AppGroup.Keys.shieldQuote)

        // 3c. Write TitheMethod rawValue for shield extension (Plan 03 fitness shield variant)
        if let method = AppGroup.defaults.string(forKey: AppGroup.Keys.selectedMethod) {
            AppGroup.defaults.set(method, forKey: AppGroup.Keys.titheMethod)
        }

        // 5. Persist wall-clock session data
        persistActiveSession(scheduledEnd: scheduledEnd, startedAt: now, targetSeconds: targetSeconds, appNames: selectedAppNames)

        // 6. Start DeviceActivityCenter monitoring (extension will also apply shields on intervalDidStart)
        shieldService.startMonitoring(durationMinutes: durationMinutes)

        phase = .active(scheduledEnd: scheduledEnd)
        startTimer(scheduledEnd: scheduledEnd)

        // Notify CommunityService so Cloud Function can set isInSession: true
        if let uid = Auth.auth().currentUser?.uid, let communityService = communityService {
            Task { @MainActor in
                communityService.writeSessionEvent(uid: uid, type: "start")
            }
        }
    }

    /// Backward-compatible overload that accepts app names instead of FamilyActivitySelection.
    /// Used by existing tests and legacy code paths.
    func startSession(durationMinutes: Int, selectedAppNames: [String]) {
        let targetSeconds = durationMinutes * 60
        let now = Date()
        let scheduledEnd = now.addingTimeInterval(Double(targetSeconds))

        self.durationMinutes = durationMinutes
        self.selectedAppNames = selectedAppNames
        self.activeStartedAt = now
        self.activeTargetSeconds = targetSeconds
        self.remainingSeconds = targetSeconds

        let shieldQuote = CopyBank.blockScreenGreetings.randomElement() ?? CopyBank.blockScreenGreetings[0]
        AppGroup.defaults.set(shieldQuote, forKey: AppGroup.Keys.shieldQuote)

        // Write TitheMethod rawValue for shield extension (Plan 03 fitness shield variant)
        if let method = AppGroup.defaults.string(forKey: AppGroup.Keys.selectedMethod) {
            AppGroup.defaults.set(method, forKey: AppGroup.Keys.titheMethod)
        }

        persistActiveSession(scheduledEnd: scheduledEnd, startedAt: now, targetSeconds: targetSeconds, appNames: selectedAppNames)

        phase = .active(scheduledEnd: scheduledEnd)
        startTimer(scheduledEnd: scheduledEnd)

        // Notify CommunityService so Cloud Function can set isInSession: true
        if let uid = Auth.auth().currentUser?.uid, let communityService = communityService {
            Task { @MainActor in
                communityService.writeSessionEvent(uid: uid, type: "start")
            }
        }
    }

    /// Records an early exit and transitions to appropriate phase based on TitheMethod.
    ///
    /// - For .wellbeing: shields remain up, transitions to .fitnessConsequenceActive.
    ///   FitnessConsequenceService (started by ConsequenceService dispatch) owns shield clearing.
    /// - For all other methods: shields cleared immediately, transitions to .earlyExit.
    func confirmEarlyExit() {
        let method = AppGroup.defaults.string(forKey: AppGroup.Keys.selectedMethod)
            .flatMap { TitheMethod(rawValue: $0) }

        stopTimer()

        let elapsed = Int(Date().timeIntervalSince(activeStartedAt ?? Date()))
        lastSessionDurationSeconds = elapsed  // set BEFORE phase transition

        let startedAt = activeStartedAt ?? Date()
        let endedAt = Date()
        let scheduledEnd = loadScheduledEnd() ?? (activeStartedAt ?? Date()).addingTimeInterval(Double(activeTargetSeconds ?? 0))

        let session = FocusSession(
            id: UUID(),
            startedAt: startedAt,
            endedAt: endedAt,
            durationSeconds: elapsed,
            targetDurationSeconds: activeTargetSeconds ?? 0,
            selectedAppNames: selectedAppNames,
            outcome: .earlyExit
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

            // Notify CommunityService
            if let uid = Auth.auth().currentUser?.uid, let communityService = communityService {
                Task { @MainActor in
                    communityService.writeSessionEvent(uid: uid, type: "end")
                }
            }

            // Route to decision screen — user chooses charity or 3-day carry-forward
            phase = .fitnessExitDecision

        } else {
            // STANDARD PATH: record the early-exit session immediately — there's
            // no decision point that could discard it.
            store.record(session)
            shieldService.clearShields()
            AppGroup.defaults.set(false, forKey: AppGroup.Keys.sessionIsActive)
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.earlyExitRequested)
            clearActiveSession()

            let titheAmount = AppGroup.defaults.double(forKey: AppGroup.Keys.titheAmount)
            let capturedConsequenceService = consequenceService
            let capturedScheduledEnd = scheduledEnd
            let capturedUserId = Auth.auth().currentUser?.uid ?? "unknown"
            Task {
                await capturedConsequenceService.trigger(
                    method: method,
                    titheAmount: titheAmount,
                    fitnessGoal: nil,
                    sessionScheduledEnd: capturedScheduledEnd,
                    userId: capturedUserId
                )
            }

            // Notify CommunityService so Cloud Function can set isInSession: false
            if let uid = Auth.auth().currentUser?.uid, let communityService = communityService {
                Task { @MainActor in
                    communityService.writeSessionEvent(uid: uid, type: "end")
                }
            }

            phase = .earlyExit
        }
    }

    /// Examines AppGroup.defaults and resumes or auto-completes a session if one was in progress.
    /// Call this from the app's scene phase handler (.active) and on cold launch.
    ///
    /// Only runs from `.idle` (cold launch) or `.active` (app resumed mid-session).
    /// Any other phase means the state machine is already handling exit/consequence/completion —
    /// reconciliation would disrupt those flows (e.g., overriding earlyExitPending with .completed).
    func reconcile() {
        guard phase == .idle || phase.isActive else { return }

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
        guard phase.isActive else { return }
        phase = .earlyExitPending
    }

    /// Legacy: checks if ShieldActionExtension wrote an earlyExitRequested flag via UserDefaults.
    /// Retained as a fallback — primary exit flow is now in-app via requestEarlyExit().
    func checkEarlyExitFlag() {
        guard phase.isActive else { return }
        guard AppGroup.defaults.bool(forKey: AppGroup.Keys.earlyExitRequested) else { return }
        phase = .earlyExitPending
    }

    /// Re-applies shields after user chooses "Stay Focused" in Gate 2.
    /// Delegates to ShieldEnforcementService and resumes the active session.
    func reapplyShields() {
        // Discard any deferred fitness-path early-exit record — the user is
        // continuing the session, so the eventual natural completion is the
        // only event worth persisting. Without this, a "Continue session"
        // followed by natural completion produced two records.
        deferredFitnessSession = nil

        shieldService.reapplyShields()

        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.earlyExitRequested)

        // Resume active phase — re-read scheduledEnd from App Group
        if let scheduledEnd = loadScheduledEnd(), scheduledEnd > Date() {
            phase = .active(scheduledEnd: scheduledEnd)
            startTimer(scheduledEnd: scheduledEnd)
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

        let titheAmount = AppGroup.defaults.double(forKey: AppGroup.Keys.titheAmount)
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

    /// User chose to carry the fitness deficit forward over 3 days.
    /// Creates a FitnessDebt record and persists it to App Group.
    func chooseFitnessDebt() {
        guard phase == .fitnessExitDecision else { return }

        // Commit the deferred early-exit session record now — the user has
        // chosen to carry forward rather than continue.
        if let deferred = deferredFitnessSession {
            store.record(deferred)
            deferredFitnessSession = nil
        }

        let target = AppGroup.defaults.double(forKey: AppGroup.Keys.fitnessGoalTarget)
        let current = AppGroup.defaults.double(forKey: AppGroup.Keys.fitnessGoalCurrent)
        let goalTypeRaw = AppGroup.defaults.string(forKey: AppGroup.Keys.fitnessGoalType) ?? "steps"
        let goalType = FitnessGoalType(rawValue: goalTypeRaw) ?? .steps

        let debt = FitnessDebt(
            goalType: goalType,
            originalGoal: target,
            completedProgress: current,
            startDate: Calendar.current.startOfDay(for: Date().addingTimeInterval(86400)),
            weeklyBreakCount: FitnessDebtManager.currentWeeklyBreakCount()
        )
        FitnessDebtManager.saveDebt(debt)

        // Record consequence as pending — the debt is the consequence
        let record = ConsequenceRecord(
            id: UUID(),
            triggeredAt: Date(),
            method: .wellbeing,
            amountOrGoal: debt.elevatedDailyGoal,
            goalType: goalType,
            outcome: .pending
        )
        let store = ConsequenceStore()
        store.append(record)

        clearActiveSession()
        phase = .earlyExit
    }

    /// Transitions to .fitnessConsequenceCompleted — called by TitheApp when FitnessConsequenceService
    /// reports goal met. Shields were already cleared by FitnessConsequenceService.
    func enterFitnessConsequenceCompleted() {
        guard case .fitnessConsequenceActive = phase else { return }
        clearActiveSession()
        phase = .fitnessConsequenceCompleted
    }

    /// Transitions to .fitnessConsequenceExpired — called by TitheApp when FitnessConsequenceService
    /// reports timer expired. Shields cleared by DeviceActivityMonitorExtension.intervalDidEnd.
    func enterFitnessConsequenceExpired() {
        guard case .fitnessConsequenceActive = phase else { return }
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
            outcome: .completed
        )
        store.record(session)
        clearActiveSession()
        notificationService.fireSessionComplete()

        // Notify CommunityService so Cloud Function can set isInSession: false
        if let uid = Auth.auth().currentUser?.uid, let communityService = communityService {
            Task { @MainActor in
                communityService.writeSessionEvent(uid: uid, type: "end")
            }
        }

        remainingSeconds = 0
        phase = .completed
    }

    /// Auto-complete for reconcile() when scheduledEnd is in the past.
    private func autoComplete(scheduledEnd: Date) {
        // Clear shields in case they're still applied (e.g., extension didn't fire intervalDidEnd)
        shieldService.clearShields()
        AppGroup.defaults.set(false, forKey: AppGroup.Keys.sessionIsActive)
        AppGroup.defaults.set(false, forKey: AppGroup.Keys.earlyExitRequested)

        stopTimer()

        let startedAtInterval = AppGroup.defaults.double(forKey: AppGroup.Keys.sessionStartedAt)
        let startedAt = startedAtInterval > 0 ? Date(timeIntervalSince1970: startedAtInterval) : scheduledEnd.addingTimeInterval(-Double(activeTargetSeconds ?? 0))
        let targetSecs = AppGroup.defaults.integer(forKey: AppGroup.Keys.sessionActiveTargetSeconds)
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
            outcome: .completed
        )
        store.record(session)
        clearActiveSession()
        notificationService.fireSessionComplete()
        remainingSeconds = 0
        phase = .completed
    }

    // MARK: - Persistence Helpers

    private func persistActiveSession(scheduledEnd: Date, startedAt: Date, targetSeconds: Int, appNames: [String]) {
        AppGroup.defaults.set(scheduledEnd.timeIntervalSince1970, forKey: AppGroup.Keys.sessionScheduledEnd)
        AppGroup.defaults.set(startedAt.timeIntervalSince1970, forKey: AppGroup.Keys.sessionStartedAt)
        AppGroup.defaults.set(targetSeconds, forKey: AppGroup.Keys.sessionActiveTargetSeconds)
        if let data = try? JSONEncoder().encode(appNames) {
            AppGroup.defaults.set(data, forKey: AppGroup.Keys.sessionActiveAppNames)
        }
    }

    private func loadScheduledEnd() -> Date? {
        let interval = AppGroup.defaults.double(forKey: AppGroup.Keys.sessionScheduledEnd)
        guard interval > 0 else { return nil }
        return Date(timeIntervalSince1970: interval)
    }

    private func clearActiveSession() {
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.sessionScheduledEnd)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.sessionStartedAt)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.sessionActiveTargetSeconds)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.sessionActiveAppNames)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.blockedAppsData)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.sessionIsActive)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.earlyExitRequested)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.blockingConfirmed)
        activeStartedAt = nil
        activeTargetSeconds = nil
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
