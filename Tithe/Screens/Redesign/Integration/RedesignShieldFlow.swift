import SwiftUI

// MARK: - RedesignShieldFlow
//
// Part 2 plan 5, Task 2 (G7; rulings L1, L5, L6). The content of Home's active cover under
// `REDESIGN_ENABLED`: `ShieldScreen` (the router's `sessionActive`, the same view as the `shield`
// node) over the phase the engine publishes, re-rendered by the minute exactly as the shipped
// `ActiveSessionView` is. "Stay focused" plays its haptic and dismisses the cover, so the
// running-session Home is reachable (R1, FD-35; STAGED 2026-09-21, unlanded; before that date
// it was a no-op with its haptic); "Unlock options"
// is the shipped `requestUnlockOptions()`. The earn-back lock (`.fitnessConsequenceActive`) has
// no redesign draw (FD-36) and keeps the shipped view — with its secondary hidden, since
// `requestUnlockOptions()` cannot act in that phase (fix plan A row A13, `hidesUnlockOptions`
// below). The cover's binding, its
// `interactiveDismissDisabled(true)` and its environment objects are the shipped ones; the
// redesign screen draws no hide control (FD-35).

struct RedesignShieldFlow: View {

    @EnvironmentObject var sessionService: SessionService
    @EnvironmentObject var onboardingState: OnboardingState
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        if Self.keepsShippedView(phase: sessionService.phase) {
            ActiveSessionView(showsSecondary: !Self.hidesUnlockOptions(phase: sessionService.phase))
        } else {
            TimelineView(.periodic(from: .now, by: 60)) { context in
                let remaining = remainingSeconds(at: context.date)
                ShieldScreen(
                    sessionName: RedesignSessionLoopMapping.sessionName(scheduleLabel: nil, now: nameClock(context.date)),
                    pathLine: RedesignSessionLoopMapping.pathLine(method: onboardingState.selectedMethod),
                    clock: RedesignSessionLoopMapping.clockLabel(remainingSeconds: remaining),
                    progress: RedesignSessionLoopMapping.progress(elapsedSeconds: elapsedSeconds(at: context.date, remaining: remaining),
                                                                  totalSeconds: sessionService.durationMinutes * 60),
                    // R1 (FD-35, staged 2026-09-21): the haptic stays; the cover steps aside so the
                    // running-session Home is reachable. The binding's setter records the hide
                    // (`HomeView.swift:1828-1831`); "View terms" brings the cover back.
                    stayAction: { TitheHaptics.tap(); dismiss() },
                    unlockAction: { sessionService.requestUnlockOptions() }
                )
            }
        }
    }

    /// Fix plan A (2026-09-15), row A13 / ruling R-J. `SessionService.requestUnlockOptions()`
    /// guards on `phase.isRunningFocusSession`, which `SessionPhase` answers false for
    /// `.fitnessConsequenceActive`, so the secondary the active screen draws in that phase is a
    /// control that cannot act. The phase is reachable under the flag: a REPEAT fitness break
    /// falls outside `RedesignExitChain.showsFitnessNode`, the cover keeps
    /// `FitnessExitDecisionView`, whose earn-back choice sets this phase, and `keepsShippedView`
    /// below then draws `ActiveSessionView`. So the screen this predicate speaks for is the
    /// shipped one, and it is the redesign route alone that asks it to hide the control — the
    /// parameter defaults to showing, so Release is unchanged.
    ///
    /// Exhaustive for the same reason `keepsShippedView` is: a new phase is ruled on here.
    static func hidesUnlockOptions(phase: SessionPhase) -> Bool {
        switch phase {
        case .fitnessConsequenceActive: return true
        case .active, .earlyExitUnlock, .idle, .setup, .earlyExitPending, .earlyExitConfirm, .earlyExit,
             .fitnessExitDecision, .completed, .fitnessConsequenceCompleted, .fitnessConsequenceExpired: return false
        }
    }

    /// Exhaustive on purpose: a new active phase is reviewed here, not drawn as a shield by default.
    static func keepsShippedView(phase: SessionPhase) -> Bool {
        switch phase {
        case .fitnessConsequenceActive: return true
        case .active, .earlyExitUnlock, .idle, .setup, .earlyExitPending, .earlyExitConfirm, .earlyExit,
             .fitnessExitDecision, .completed, .fitnessConsequenceCompleted, .fitnessConsequenceExpired: return false
        }
    }

    /// The clock the session name reads; the DEBUG seed pins it to the fixture's hour (L12).
    private func nameClock(_ date: Date) -> Date {
        #if DEBUG
        if SessionSeed.node(arguments: ProcessInfo.processInfo.arguments) != nil { return SessionSeed.shieldClock(now: date) }
        #endif
        return date
    }

    private func remainingSeconds(at date: Date) -> Int {
        if case .active(let end) = sessionService.phase { return max(0, Int(end.timeIntervalSince(date))) }
        return max(0, sessionService.remainingSeconds)
    }

    private func elapsedSeconds(at date: Date, remaining: Int) -> Int {
        if let startedAt = sessionService.activeSessionStartedAt { return max(0, Int(date.timeIntervalSince(startedAt))) }
        return max(0, sessionService.durationMinutes * 60 - remaining)
    }
}
