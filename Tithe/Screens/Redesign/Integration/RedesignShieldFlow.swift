import SwiftUI

// MARK: - RedesignShieldFlow
//
// Part 2 plan 5, Task 2 (G7; rulings L1, L5, L6). The content of Home's active cover under
// `REDESIGN_ENABLED`: `ShieldScreen` (the router's `sessionActive`, the same view as the `shield`
// node) over the phase the engine publishes, re-rendered by the minute exactly as the shipped
// `ActiveSessionView` is. The earn-back lock (`.fitnessConsequenceActive`) has
// no redesign draw (FD-36) and keeps the shipped view — with its secondary hidden, since
// `requestUnlockOptions()` cannot act in that phase (fix plan A row A13, `hidesUnlockOptions`
// below). The cover's binding, its
// `interactiveDismissDisabled(true)` and its environment objects are the shipped ones.
//
// Step 3, Task 3 (2026-09-30): the screen is the board's S5. "Stay focused" (the shipped no-op
// with its haptic) is gone with the panel; "End early" (P-79, was "Unlock options") is the
// shipped `requestUnlockOptions()`, so E1 follows as before. Q6, her ruling through the approved
// plan: a swipe down steps the cover aside to Home, by the staged FD-35 mechanism (`782ec43e`,
// `staged/ux-rulings-2026-09-21`, read, not merged): an in-view `dismiss()`, which
// `HomeView.activeCoverBinding`'s setter records as `sessionCoverHidden`; the session, the
// shields and the timer run on, and Home's "View terms" brings the cover back. VoiceOver's
// escape gesture takes the same step. The stake names the destination through
// `DestinationNaming.destination` over the member's CURRENT method, with the two names Home
// already caches (`refresh()`), so no account store is read here on the minute tick.

struct RedesignShieldFlow: View {

    @EnvironmentObject var sessionService: SessionService
    @EnvironmentObject var onboardingState: OnboardingState
    @Environment(\.dismiss) private var dismiss
    /// U3 (step 3, Task 18): the one reachability reader, started at launch (`TitheApp`); the
    /// notice comes and goes with its `isOnline`. No polling here.
    @ObservedObject private var reachability = ReachabilityMonitor.shared

    /// Home's cached destination names (`HomeView.refresh()`), for the stake's destination.
    var linkedAccountName: String? = nil
    var memberDestinationName: String? = nil
    /// Home's shielded-app count (`HomeView.activeAppCount`); nil draws no cell.
    var shieldedCount: Int? = nil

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
                    timeLeft: Self.dialLabel(remainingSeconds: remaining),
                    shieldedLabel: RedesignSessionLoopMapping.shieldedCellValue(count: shieldedCount),
                    stake: stake,
                    endEarlyAction: { sessionService.requestUnlockOptions() },
                    isOnline: reachability.isOnline,
                    // Q6: the screen decides when a drag is a swipe down from the top of its
                    // column (`ShieldScreen.stepsAside`); stepping aside is this cover's dismiss.
                    stepAsideAction: { dismiss() }
                )
            }
            .accessibilityAction(.escape) { dismiss() }
        }
    }

    /// The stake cell: the member's CURRENT path, its amount or goal, and its destination.
    private var stake: ShieldScreen.Stake? {
        let method = onboardingState.selectedMethod
        let destination = DestinationNaming.destination(method: onboardingState.selectedMethod,
                                                        causeName: onboardingState.selectedCharity?.name,
                                                        linkedAccountName: linkedAccountName,
                                                        memberName: memberDestinationName)
        let goal = Self.sessionGoal(defaults: AppGroup.defaults)
        return RedesignSessionLoopMapping.shieldStake(method: method, amount: onboardingState.titheAmount,
                                                      fitnessTarget: goal.target, goalType: goal.type,
                                                      destination: destination)
    }

    /// The running session's Fitness goal: the App Group figures written at session start, the same
    /// reads `RedesignExitChain.fitnessExit` makes for E6.
    static func sessionGoal(defaults: UserDefaults) -> (type: FitnessGoalType?, target: Double) {
        (FitnessGoalType(rawValue: defaults.string(forKey: AppGroup.Keys.fitnessGoalType) ?? ""),
         SessionService.fitnessProgressSnapshot(defaults).target)
    }

    /// S5's time left (the retired dial's name kept). Step 2 (her durations rule): "Durations read "1h 27m", or "42m" under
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
}
