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
            .onAppear(perform: Self.playArrivalCue)
        case .earlyExit:
            if onboardingState.selectedMethod == .wellbeing {
                wellbeingEarlyExit
            } else {
                // Unreachable under the flag: `RedesignTerminalFlow.autoReturnsToIdle` answers
                // true for a non-wellbeing `.earlyExit`, so `presentsCover` is false and Home
                // never presents this cover at all (ruling L9). Kept so the switch stays
                // exhaustive and the shipped receipt remains the fallback.
                //
                // CORRECTED 2026-09-15 (fix plan A Task 3, fix round 1, review Minor 1). This
                // comment used to say no cue is added here because `ReceiptView` "brings whatever
                // it already plays". It plays nothing: `ReceiptView.body`'s only `.onAppear`
                // (`Tithe/Views/ReceiptView.swift:159-168`) is the row-stagger animation, with no
                // haptic and no sound. No cue is owed here because the ARM IS UNREACHABLE, which
                // is a different reason and the true one.
                ReceiptView()
            }
        case .fitnessConsequenceCompleted:
            ConsequenceCompletedScreen(
                target: RedesignSessionLoopMapping.targetLabel(target: figures.target, goalType: figures.goalType),
                doneAction: { sessionService.returnToIdle() }
            )
            .onAppear(perform: Self.playArrivalCue)
        case .fitnessConsequenceExpired:
            carried(.expired)
                .onAppear(perform: Self.playArrivalCue)
        case .idle, .setup, .active, .earlyExitUnlock, .earlyExitPending, .earlyExitConfirm,
             .fitnessExitDecision, .fitnessConsequenceActive:
            EmptyView()
        }
    }

    // MARK: - The arrival cue (fix plan A row A11, ruling A-4)

    /// The founder's Ceremony Parity ruling, reproduced. The shipped `SessionCompleteView`
    /// answers `.acknowledgment` for EVERY terminal it renders and plays exactly these two calls
    /// (`SessionCompleteView.arrivalCue(for:)` / `.playArrivalCue()`, spec §4.6); the redesign
    /// terminals replaced that screen and arrived in silence, which is gap-audit row A11.
    ///
    /// Attached at each ARM rather than once on the flow, because the flow renders one screen per
    /// phase and `.onAppear` on the container would fire for the `EmptyView` arms too.
    ///
    /// Reduce Motion does not silence a haptic (a haptic is not motion), and the audio half reads
    /// the member's own setting at the call: `AudioService.playConsequenceAcknowledged()` guards
    /// on `AudioPreferenceKeys.enabled` itself, so this plays nothing when the member turned
    /// session sounds off. Do-NOT #7: `.acknowledgment`, never `.celebration` — a carried gap is
    /// acknowledged, never congratulated.
    static func playArrivalCue() {
        TitheHaptics.tap()
        AudioService.shared.playConsequenceAcknowledged()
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

    // MARK: - A Fitness early exit (plan REVISION item 11; money-path spec F3)

    /// What a Fitness `.earlyExit` draws. It used to be "Carried." for every one, debt or not
    /// (spec F3). Read from facts the flow can already read, with no engine change:
    /// - the shield-restore flag `SessionService.reapplyShields` sets (the one E9's sheet uses)
    ///   → E9, the time ended because the shield did not come back;
    /// - a stored debt → E8, the movement is open (checked before any "settled" arm, so
    ///   "Settled. Nothing is carried." is never shown while a debt exists);
    /// - a goal on record that was already met (the discharged clear-out) → E8b with the figure;
    /// - Apple Health unverified with a goal on record → E9 in its Health form (below);
    /// - anything else → E8b's settled line alone. That arm is the no-goal clear-out: nothing was
    ///   carried and nothing moved, but nothing was delivered either, so no figure is claimed.
    ///
    /// CORRECTED 2026-09-30 (step 3 picture fixes, T2; her review of the pictures, register §T
    /// addendum 48, "Health unverified shows E8b"). This comment used to say the Health-unverified
    /// clear-out (`SessionService.chooseFitnessEarnBack`'s guard: `healthReadsVerified` false, so
    /// the shield is cleared and nothing is minted) drew E8b's settled line, and was not drawn as
    /// E9 because E9's P-140 says the apps "could not be shielded again", untrue there. It now
    /// draws E9's card with its own words (P-163, P-164, FINAL by addendum 51): what happened is that Health
    /// could not be read, the apps are open, nothing is carried. The flow reads the verdict with
    /// the engine's own expression (`healthReadsUnverified`, below). CORRECTED 2026-09-30 (fix-b,
    /// T2b): it read only an explicit stored `false`, so an absent verdict the engine resolved
    /// through the live service drew E8b; it now reads that service too.
    enum FitnessExitTerminal: Equatable {
        case shieldRestoreFailed
        case carried
        case healthUnverified
        case settled(showsFigure: Bool)
    }

    /// Fix-b, T2b (batch A review): the engine's own decision, mirrored. `SessionService.
    /// chooseFitnessEarnBack` reads Health as `probed ?? (healthKitService?.hasVerifiedReadAccess
    /// ?? true)` (read only, a gated file): the stored verdict, else the live service, else
    /// readable. The flow passes the same two inputs: the App Group `healthReadsVerified`, and
    /// `sessionService.healthKitService?.hasVerifiedReadAccess` (the service `TitheApp` wires into
    /// the engine). The engine reads them at the tap; the flow reads them at render, after the
    /// clear-out, so a verdict that changed between the two would be read at its newer value.
    nonisolated static func healthReadsUnverified(stored: Bool?, serviceVerified: Bool?) -> Bool {
        !(stored ?? (serviceVerified ?? true))
    }

    static func fitnessExitTerminal(shieldRestoreFailed: Bool, hasStoredDebt: Bool, healthUnverified: Bool,
                                    target: Double, isDischarged: Bool) -> FitnessExitTerminal {
        if shieldRestoreFailed { return .shieldRestoreFailed }
        if hasStoredDebt { return .carried }
        if healthUnverified && target > 0 { return .healthUnverified }
        return .settled(showsFigure: target > 0 && isDischarged)
    }

    @ViewBuilder
    private var wellbeingEarlyExit: some View {
        let snapshot = SessionService.fitnessProgressSnapshot(AppGroup.defaults)
        let terminal = Self.fitnessExitTerminal(
            shieldRestoreFailed: AppGroup.defaults.bool(forKey: AppGroup.Keys.shieldRestoreFailed),
            hasStoredDebt: FitnessDebtManager.loadStoredDebt() != nil,
            healthUnverified: Self.healthReadsUnverified(
                    stored: AppGroup.defaults.object(forKey: AppGroup.Keys.healthReadsVerified) as? Bool,
                    serviceVerified: sessionService.healthKitService?.hasVerifiedReadAccess),
            target: snapshot.target,
            isDischarged: SessionService.fitnessObligationIsDischarged(
                target: snapshot.target, current: snapshot.current,
                secondaryTarget: snapshot.secondaryTarget, secondaryCurrent: snapshot.secondaryCurrent))
        switch terminal {
        case .shieldRestoreFailed:
            // The flag is cleared BEFORE the phase leaves `.earlyExit`, so `TitheApp`'s phase
            // observer never presents the same notice again as a sheet.
            ShieldRestoreFailedSheet(onGround: true, continueAction: {
                AppGroup.defaults.removeObject(forKey: AppGroup.Keys.shieldRestoreFailed)
                sessionService.returnToIdle()
            })
            .onAppear(perform: Self.playArrivalCue)
        case .healthUnverified:
            // T2 (addendum 48): E9's card in its Health form. The verdict is the member's; it is
            // read, never cleared, here.
            ShieldRestoreFailedSheet(onGround: true,
                                     title: ShieldRestoreFailedSheet.Copy.healthUnverifiedTitle,
                                     message: ShieldRestoreFailedSheet.Copy.healthUnverifiedBody,
                                     continueAction: { sessionService.returnToIdle() })
            .onAppear(perform: Self.playArrivalCue)
        case .carried:
            carried(.open)
                .onAppear(perform: Self.playArrivalCue)
        case .settled(let showsFigure):
            let goalType = FitnessGoalType(rawValue: AppGroup.defaults.string(forKey: AppGroup.Keys.fitnessGoalType) ?? "")
            ConsequenceCompletedScreen(
                target: showsFigure ? RedesignSessionLoopMapping.targetLabel(target: snapshot.target, goalType: goalType) : nil,
                doneAction: { sessionService.returnToIdle() }
            )
            .onAppear(perform: Self.playArrivalCue)
        }
    }

    // MARK: - The carried block

    private struct Figures {
        let target: Double
        let current: Double
        let goalType: FitnessGoalType?
        let debtStart: Date?
        /// B2 fix round: the primary and (when on record) the secondary goal, so E8 and E8c draw
        /// every goal still short, never only the primary.
        let components: [RedesignSessionLoopMapping.FitnessComponent]
    }

    private var figures: Figures {
        let debt = FitnessDebtManager.loadStoredDebt()
        let snapshot = SessionService.fitnessProgressSnapshot(AppGroup.defaults)
        let goalType = debt?.goalType ?? FitnessGoalType(rawValue: AppGroup.defaults.string(forKey: AppGroup.Keys.fitnessGoalType) ?? "")
        let target = debt?.originalGoal ?? snapshot.target
        let current = max(snapshot.current, debt?.completedProgress ?? 0)
        var components = [RedesignSessionLoopMapping.FitnessComponent(type: goalType ?? .steps, target: target, current: current)]
        if let debt, let type = debt.secondaryGoalType, let secondaryTarget = debt.secondaryOriginalGoal {
            components.append(.init(type: type, target: secondaryTarget,
                                    current: max(snapshot.secondaryCurrent ?? 0, debt.secondaryCompletedProgress ?? 0)))
        } else if debt == nil,
                  let type = AppGroup.defaults.string(forKey: AppGroup.Keys.fitnessGoalSecondaryType).flatMap(FitnessGoalType.init(rawValue:)),
                  let secondaryTarget = snapshot.secondaryTarget {
            components.append(.init(type: type, target: secondaryTarget, current: snapshot.secondaryCurrent ?? 0))
        }
        return Figures(target: target, current: current, goalType: goalType, debtStart: debt?.startDate,
                       components: components)
    }

    private func carried(_ state: ConsequenceCarriedScreen.State) -> some View {
        let f = figures
        let daysLeft = f.debtStart.map { RedesignSessionLoopMapping.daysLeft(debtStart: $0, now: Date()) }
            ?? (state == .open ? FitnessDebt.carryForwardDays : 0)
        return ConsequenceCarriedScreen(
            state: state,
            rows: RedesignSessionLoopMapping.carriedRows(components: f.components),
            windowLabel: RedesignSessionLoopMapping.windowLine(daysLeft: daysLeft),
            passedLine: RedesignSessionLoopMapping.passedLine(components: f.components),
            doneAction: { sessionService.returnToIdle() }
        )
    }
}
