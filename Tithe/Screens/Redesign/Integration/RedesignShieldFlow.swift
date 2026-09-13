import SwiftUI

// MARK: - RedesignShieldFlow
//
// Part 2 plan 5, Task 2 (G7; rulings L1, L5, L6). The content of Home's active cover under
// `REDESIGN_ENABLED`: `ShieldScreen` (the router's `sessionActive`, the same view as the `shield`
// node) over the phase the engine publishes, re-rendered by the minute exactly as the shipped
// `ActiveSessionView` is. "Stay focused" is the shipped no-op with its haptic; "Unlock options"
// is the shipped `requestUnlockOptions()`. The earn-back lock (`.fitnessConsequenceActive`) has
// no redesign draw (FD-36) and keeps the shipped view. The cover's binding, its
// `interactiveDismissDisabled(true)` and its environment objects are the shipped ones; the
// redesign screen draws no hide control (FD-35).

struct RedesignShieldFlow: View {

    @EnvironmentObject var sessionService: SessionService
    @EnvironmentObject var onboardingState: OnboardingState

    var body: some View {
        if Self.keepsShippedView(phase: sessionService.phase) {
            ActiveSessionView()
        } else {
            TimelineView(.periodic(from: .now, by: 60)) { context in
                let remaining = remainingSeconds(at: context.date)
                ShieldScreen(
                    sessionName: RedesignSessionLoopMapping.sessionName(scheduleLabel: nil, now: nameClock(context.date)),
                    pathLine: RedesignSessionLoopMapping.pathLine(method: onboardingState.selectedMethod),
                    clock: RedesignSessionLoopMapping.clockLabel(remainingSeconds: remaining),
                    progress: RedesignSessionLoopMapping.progress(elapsedSeconds: elapsedSeconds(at: context.date, remaining: remaining),
                                                                  totalSeconds: sessionService.durationMinutes * 60),
                    stayAction: { TitheHaptics.tap() },
                    unlockAction: { sessionService.requestUnlockOptions() }
                )
            }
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
