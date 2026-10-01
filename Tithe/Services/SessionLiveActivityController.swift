import ActivityKit
import Foundation
import WidgetKit

// MARK: - SessionLiveActivityController

/// App-side lifecycle for the session Live Activity (Lock Screen banner +
/// Dynamic Island) and the Ledger widget's App Group snapshot.
///
/// Wiring: ONE seam — `SessionService.phase`'s `didSet` calls `sync(phase:)`.
/// `.active` starts (or re-anchors) the activity; every other phase ends it.
/// The session cover owns the in-app experience; this surface exists for the
/// exact moments the phone is locked or the member is elsewhere — the
/// product's thesis rendered as an OS surface.
///
/// Restraint contract: no updates mid-session (the system renders the
/// countdown from `scheduledEnd`), no alerts, no push channel, nothing that
/// taps the member on the shoulder. It appears when a session begins and
/// leaves when the session resolves. That's the entire behavior.
@MainActor
enum SessionLiveActivityController {

    // MARK: - Session activity

    /// Starts the Live Activity for an active session, ending any stale one
    /// first (relaunch/reconcile can re-enter `.active` while an activity
    /// from the previous process is still on screen).
    static func startActivity(startedAt: Date, scheduledEnd: Date, consequenceLine: String) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }

        // Re-anchor rather than duplicate: if an activity for this session is
        // already live (same end), leave it; otherwise clear stale ones.
        let existing = Activity<TitheSessionAttributes>.activities
        if existing.contains(where: { $0.content.state.scheduledEnd == scheduledEnd }) { return }
        endActivity()

        let attributes = TitheSessionAttributes(
            startedAt: startedAt,
            consequenceLine: consequenceLine
        )
        let state = TitheSessionAttributes.ContentState(scheduledEnd: scheduledEnd)

        do {
            _ = try Activity.request(
                attributes: attributes,
                content: .init(state: state, staleDate: scheduledEnd)
            )
        } catch {
            // Non-fatal by design: the session itself is unaffected — the
            // activity is ambient presence, never load-bearing state.
            TitheLog.session.error("Live Activity start failed: \(error.localizedDescription)")
        }
    }

    /// Ends every session activity immediately (session resolved, whatever
    /// the resolution was — completion, early exit, fitness handoff).
    static func endActivity() {
        let activities = Activity<TitheSessionAttributes>.activities
        guard !activities.isEmpty else { return }
        Task {
            for activity in activities {
                await activity.end(nil, dismissalPolicy: .immediate)
            }
        }
    }

    /// Single-seam sync driven by `SessionService.phase.didSet`.
    static func sync(isActive: Bool, startedAt: Date?, scheduledEnd: Date?, consequenceLine: String) {
        if isActive, let startedAt, let scheduledEnd, scheduledEnd > Date() {
            startActivity(startedAt: startedAt, scheduledEnd: scheduledEnd, consequenceLine: consequenceLine)
        } else if !isActive {
            endActivity()
        }
    }

    // MARK: - Consequence line

    /// The one line shipped for this meaning ("$5 to savings if you break
    /// early"). Clear register. Since build 26 this is the SINGLE source —
    /// DashboardView's Begin Focus card reads it too (its own copy of the
    /// mapping drifted: still dollars-framed for the fitness path after this
    /// one went goal-aware, build-25 walk finding 2).
    static func currentConsequenceLine() -> String {
        let store = OnboardingStore()
        let amount = Int(store.loadTitheAmount() ?? TitheAmountPolicy.floor)
        // Parse through TitheMethod's frozen rawValues — the store writes
        // rawValue ("A Worthy Cause"), so short-string cases never match
        // (2026-07 fix, same defect as DashboardView's original mapping).
        let method = store.loadSelectedMethod()
        // Build 25 (walk Fail #1): "$10 to fitness if you break early" framed the
        // fitness path in dollars. Wellbeing gets its goal, no money language.
        if method == .wellbeing, let goal = CompoundFitnessGoal.fromOnboarding() {
            let unit: String
            switch goal.primary.type {
            case .steps: unit = "steps"
            case .activeCalories: unit = "calories"
            case .exerciseMinutes: unit = "active minutes"
            case .specificWorkout: unit = "workouts"
            }
            return "\(Int(goal.primary.target).formatted()) \(unit) if you break early"
        }
        let methodLabel: String
        switch method {
        case .future:    methodLabel = store.loadDestinationType()?.label ?? "savings"
        case .cause:     methodLabel = "charity"
        case .wellbeing: methodLabel = "fitness"
        case nil:        methodLabel = "savings"
        }
        // Member-named destination (founder-approved display wiring) on the
        // future path only; DestinationNaming falls back to the exact shipped
        // wording when no name exists.
        let customName = method == .future ? store.loadDestinationName() : nil
        return DestinationNaming.consequenceLine(
            amount: amount,
            fallbackLabel: methodLabel,
            customName: customName
        )
    }

    // MARK: - Ledger snapshot (Home/Lock-screen widget data)

    /// Writes the reclaimed-life primitives the Ledger widget reads. Called
    /// after a session records (completion or early exit, `force: true`) and
    /// on app launch (gated), so the widget never needs the app's model
    /// files — primitives only.
    static func refreshLedgerSnapshot(force: Bool = false) {
        // Launch-path guard: this loads + reduces the full session history
        // synchronously on main. The onChange write path covers normal
        // operation, so the launch refresh only needs to run when the
        // snapshot is missing or stale (crash between record and write).
        if !force {
            let updatedAt = AppGroup.defaults.double(forKey: AppGroup.Keys.ledgerUpdatedAt)
            if updatedAt > 0, Date().timeIntervalSince1970 - updatedAt < 6 * 3600 { return }
        }
        let sessions = SessionStore().sessions
        AppGroup.defaults.set(ledgerHours(sessions), forKey: AppGroup.Keys.ledgerHoursTotal)
        AppGroup.defaults.set(sessions.count, forKey: AppGroup.Keys.ledgerSessionsCount)
        AppGroup.defaults.set(Date().timeIntervalSince1970, forKey: AppGroup.Keys.ledgerUpdatedAt)
        WidgetCenter.shared.reloadAllTimelines()
    }

    /// The widget's hours reclaimed: time spent focused only (`SessionOutcome.countsAsFocusTime`,
    /// the rule `LedgerNarrative` counts by), so U2's "End now" (`.interrupted`) adds none
    /// (U2F, I1, 2026-10-01).
    static func ledgerHours(_ sessions: [FocusSession]) -> Double {
        let seconds = sessions.filter { $0.outcome.countsAsFocusTime }.reduce(0) { $0 + $1.durationSeconds }
        return Double(seconds) / 3600.0
    }
}
