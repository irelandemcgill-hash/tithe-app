import SwiftUI

// MARK: - RedesignTerminalFlow
//
// Part 2 plan 5, Task 2 (G12, G15, G16; rulings L8, L9, L10). The content of Home's terminal
// cover under `REDESIGN_ENABLED`, one screen per terminal phase: `.completed` is
// `sessionComplete` (Done returns to idle, as shipped; `homeReclaimed` stays behind FD-33);
// `.earlyExit` on Fitness is `conseqActive` over the debt `chooseFitnessDebt()` just stored; the
// two earn-back terminals are `conseqCompleted` and `conseqExpired` (their carry-forward wording
// over an earn-back phase is recorded, G15). A money `.earlyExit` presents no cover at all
// (ruling L9: the design routes the money gate straight to Home's obligation state, and cover 5
// carries the confirmation); Home returns the engine to idle on entering it, the call the shipped
// receipt's Done makes.

struct RedesignTerminalFlow: View {

    @EnvironmentObject var sessionService: SessionService
    @EnvironmentObject var onboardingState: OnboardingState

    var body: some View {
        switch sessionService.phase {
        case .completed:
            SessionCompleteScreen(
                durationLabel: RedesignSessionLoopMapping.durationLabel(seconds: sessionService.lastSessionDurationSeconds),
                doneAction: { sessionService.returnToIdle() }
            )
        case .earlyExit:
            if onboardingState.selectedMethod == .wellbeing {
                carried(.open)
            } else {
                // Unreachable under the flag (the binding excludes it, L9); kept so the switch
                // stays exhaustive and the shipped receipt remains the fallback.
                ReceiptView()
            }
        case .fitnessConsequenceCompleted:
            ConsequenceCompletedScreen(
                target: RedesignSessionLoopMapping.targetLabel(target: figures.target, goalType: figures.goalType),
                doneAction: { sessionService.returnToIdle() }
            )
        case .fitnessConsequenceExpired:
            carried(.expired)
        case .idle, .setup, .active, .earlyExitUnlock, .earlyExitPending, .earlyExitConfirm,
             .fitnessExitDecision, .fitnessConsequenceActive:
            EmptyView()
        }
    }

    // MARK: - Ruling L9, as two pure predicates Home's binding and phase handler call

    /// Home's terminal cover presents for every terminal phase except a money early exit.
    static func presentsCover(phase: SessionPhase, method: TitheMethod?) -> Bool {
        phase.isTerminal && !autoReturnsToIdle(phase: phase, method: method)
    }

    /// A money early exit has no in-app terminal under the flag; Home returns to idle on entry.
    static func autoReturnsToIdle(phase: SessionPhase, method: TitheMethod?) -> Bool {
        guard case .earlyExit = phase else { return false }
        return method != .wellbeing
    }

    /// Must-fix 17 (the L9 refresh race): the money gate's record is appended inside the trigger's
    /// unawaited task (`SessionService.swift:610-618`, `ConsequenceService.swift:191-206`), after
    /// Home's auto-return and its terminal refresh have run. `.confirmed` is the first published
    /// moment after the append, so Home refreshes on it and shows the obligation behind cover 5.
    static func refreshesHome(consequencePhase: ConsequencePhase) -> Bool {
        if case .confirmed = consequencePhase { return true }
        return false
    }

    // MARK: - The carried block

    private struct Figures {
        let target: Double
        let current: Double
        let goalType: FitnessGoalType?
        let debtStart: Date?
    }

    private var figures: Figures {
        let debt = FitnessDebtManager.loadStoredDebt()
        let snapshot = SessionService.fitnessProgressSnapshot(AppGroup.defaults)
        let goalType = debt?.goalType ?? FitnessGoalType(rawValue: AppGroup.defaults.string(forKey: AppGroup.Keys.fitnessGoalType) ?? "")
        return Figures(target: debt?.originalGoal ?? snapshot.target,
                       current: max(snapshot.current, debt?.completedProgress ?? 0),
                       goalType: goalType,
                       debtStart: debt?.startDate)
    }

    private func carried(_ state: ConsequenceCarriedScreen.State) -> some View {
        let f = figures
        let daysLeft = f.debtStart.map { RedesignSessionLoopMapping.daysLeft(debtStart: $0, now: Date()) }
            ?? (state == .open ? FitnessDebt.carryForwardDays : 0)
        let block = RedesignSessionLoopMapping.carriedBlock(target: f.target, current: f.current, goalType: f.goalType, daysLeft: daysLeft)
        return ConsequenceCarriedScreen(
            state: state,
            delivered: block.delivered,
            target: block.target,
            fraction: block.fraction,
            shortfall: block.shortfall,
            windowLabel: block.window,
            doneAction: { sessionService.returnToIdle() }
        )
    }
}
