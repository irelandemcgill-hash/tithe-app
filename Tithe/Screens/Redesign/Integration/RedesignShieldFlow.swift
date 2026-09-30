import SwiftUI

// MARK: - RedesignShieldFlow
//
// Part 2 plan 5, Task 2 (G7; rulings L1, L5, L6). The content of Home's active cover under
// `REDESIGN_ENABLED`: `ShieldScreen` (the router's `sessionActive`, the same view as the `shield`
// node) over the phase the engine publishes, re-rendered by the minute exactly as the shipped
// `ActiveSessionView` is. "Stay focused" is the shipped no-op with its haptic; "Unlock options"
// is the shipped `requestUnlockOptions()`. The earn-back lock (`.fitnessConsequenceActive`) has
// no redesign draw (FD-36) and keeps the shipped view — with its secondary hidden, since
// `requestUnlockOptions()` cannot act in that phase (fix plan A row A13, `hidesUnlockOptions`
// below). The cover's binding, its
// `interactiveDismissDisabled(true)` and its environment objects are the shipped ones; the
// redesign screen draws no hide control (FD-35).

struct RedesignShieldFlow: View {

    @EnvironmentObject var sessionService: SessionService
    @EnvironmentObject var onboardingState: OnboardingState

    var body: some View {
        if Self.keepsShippedView(phase: sessionService.phase) {
            // Step 3, Task 13 (the exits branch; its only edit to this file): E7 draws the earn-back
            // lock in place of the shipped `ActiveSessionView`.
            if case .fitnessConsequenceActive(let end) = sessionService.phase {
                RedesignExitChain.EarnBackMount(sessionService: sessionService, scheduledEnd: end)
            }
        } else {
            TimelineView(.periodic(from: .now, by: 60)) { context in
                let remaining = remainingSeconds(at: context.date)
                ShieldScreen(
                    sessionName: RedesignSessionLoopMapping.sessionName(scheduleLabel: nil, now: nameClock(context.date)),
                    pathLine: RedesignSessionLoopMapping.pathLine(method: onboardingState.selectedMethod),
                    clock: Self.dialLabel(remainingSeconds: remaining),
                    progress: RedesignSessionLoopMapping.progress(elapsedSeconds: elapsedSeconds(at: context.date, remaining: remaining),
                                                                  totalSeconds: sessionService.durationMinutes * 60),
                    stayAction: { TitheHaptics.tap() },
                    unlockAction: { sessionService.requestUnlockOptions() }
                )
            }
        }
    }

    /// The dial's time left. Step 2 (her durations rule): "Durations read "1h 27m", or "42m" under
    /// an hour. Wherever a member reads time left, never use a clock-style countdown like "1:27"."
    /// It read "1:12" through `RedesignSessionLoopMapping.clockLabel`, deleted with this change.
    /// Step 2, Task 10: time left rounds up to the minute (`timeLeftLabel`).
    static func dialLabel(remainingSeconds: Int) -> String {
        RedesignSessionLoopMapping.timeLeftLabel(seconds: remainingSeconds)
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
