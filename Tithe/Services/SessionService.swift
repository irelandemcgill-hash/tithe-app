import Foundation
import Combine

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

/// Manages the full focus session lifecycle with wall-clock timer persistence.
///
/// State machine: .idle -> .setup -> .active(scheduledEnd:) -> .completed (or .earlyExit)
///
/// Wall-clock persistence: scheduledEnd is written to AppGroup.defaults immediately on session
/// start (not deferred) so the app can reconcile after background suspension, crash, or restart.
final class SessionService: ObservableObject {

    // MARK: - Published State

    @Published private(set) var phase: SessionPhase = .idle
    @Published private(set) var remainingSeconds: Int = 0
    @Published private(set) var selectedAppNames: [String] = []
    @Published private(set) var durationMinutes: Int = 25

    /// The actual elapsed (or target) focus time for the most recently completed session.
    /// Set BEFORE phase transition so SessionCompleteView can display "You focused for X minutes".
    /// - Natural completion: equals activeTargetSeconds (full duration).
    /// - Early exit: equals elapsed seconds since session started.
    @Published private(set) var lastSessionDurationSeconds: Int = 0

    // MARK: - Private State

    private var timerCancellable: AnyCancellable?
    private var activeStartedAt: Date?
    private var activeTargetSeconds: Int?

    // MARK: - Dependencies

    private let store: SessionStoreProtocol
    private let notificationService: NotificationServiceProtocol

    // MARK: - Initializer

    init(
        store: SessionStoreProtocol = SessionStore(),
        notificationService: NotificationServiceProtocol = NotificationService.shared
    ) {
        self.store = store
        self.notificationService = notificationService
    }

    // MARK: - Public API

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

    /// Starts the session timer with the given parameters.
    /// Persists all 4 wall-clock keys immediately (per Pitfall 1: do NOT defer to background).
    func startSession(durationMinutes: Int, selectedAppNames: [String]) {
        let targetSeconds = durationMinutes * 60
        let now = Date()
        let scheduledEnd = now.addingTimeInterval(Double(targetSeconds))

        self.durationMinutes = durationMinutes
        self.selectedAppNames = selectedAppNames
        self.activeStartedAt = now
        self.activeTargetSeconds = targetSeconds
        self.remainingSeconds = targetSeconds

        persistActiveSession(scheduledEnd: scheduledEnd, startedAt: now, targetSeconds: targetSeconds, appNames: selectedAppNames)

        phase = .active(scheduledEnd: scheduledEnd)
        startTimer(scheduledEnd: scheduledEnd)
    }

    /// Records an early exit, stops the timer, and transitions to .earlyExit.
    func confirmEarlyExit() {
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
            outcome: .earlyExit
        )
        store.record(session)
        clearActiveSession()
        phase = .earlyExit
    }

    /// Examines AppGroup.defaults and resumes or auto-completes a session if one was in progress.
    /// Call this from the app's scene phase handler (.active) and on cold launch.
    func reconcile() {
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

    /// Returns the session to .idle. Call after user dismisses the completion or consequence screen.
    func returnToIdle() {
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
        remainingSeconds = 0
        phase = .completed
    }

    /// Auto-complete for reconcile() when scheduledEnd is in the past.
    private func autoComplete(scheduledEnd: Date) {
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
