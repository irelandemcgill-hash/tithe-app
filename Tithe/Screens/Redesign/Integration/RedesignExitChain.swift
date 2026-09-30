import SwiftUI

// MARK: - RedesignExitChain
//
// Part 2 plan 5, Task 2 (G9, G10, G11, G13, G14; rulings L2, L7, L8, L11). The content TitheApp's
// three covers render under `REDESIGN_ENABLED`: the exit chain's three gates, the fitness exit and
// the consequence confirmation. Every closure is the call the shipped view at the same cover makes
// (`CommitUnlockView.swift:94-95, 226-228, 241-243`; `EarlyExitDecisionView.swift:96-98, 110-122`;
// `ExitConfirmView.swift:122-125, 136-138`; `FitnessExitDecisionView.swift:515-517, 536-545,
// 571-573`; `ConsequenceConfirmationView.swift:170-179`). The money gate is a PASS-THROUGH
// (ruling L2): `moveAction` calls `confirmTitheAndExit()` and nothing else; not one line of the
// money path changes. Where the redesign draws no variant (a repeat or discharged fitness break,
// a cause whose donation did not complete) the builders return nil and the cover keeps the
// shipped view (FD-36, FD-38).

@MainActor
enum RedesignExitChain {

    // MARK: Gate 1 — commitUnlock

    static func unlock(sessionService: SessionService) -> some View {
        TimelineView(.periodic(from: .now, by: 60)) { context in
            let labels = RedesignSessionLoopMapping.unlockLabels(
                elapsedSeconds: elapsedSeconds(sessionService: sessionService, at: context.date),
                durationMinutes: sessionService.durationMinutes)
            CommitUnlockScreen(
                reclaimedLabel: labels.reclaimed,
                monthLabel: labels.month,
                yearLabel: labels.year,
                yearHoursLabel: labels.yearHours,
                keepAction: { sessionService.keepReclaiming() },
                endNowAction: {
                    TitheHaptics.gateCross()
                    sessionService.endNow()
                },
                backAction: { sessionService.keepReclaiming() }
            )
        }
    }

    // MARK: Gate 2 — exitPending

    /// Step 2, Task 10 fix round 1 (controller ruling). E2's "still yours" figure and the fitness
    /// exit's remaining time are time LEFT, so they round up to the minute like the S5 dial and
    /// H3 (`RedesignSessionLoopMapping.timeLeftLabel`). Her words: "Wherever a member reads time
    /// left". 30 s reads "1m", never "0m".
    nonisolated static func remainingLabel(seconds: Int) -> String {
        RedesignSessionLoopMapping.timeLeftLabel(seconds: seconds)
    }

    static func pending(sessionService: SessionService) -> ExitPendingScreen {
        ExitPendingScreen(
            remainingLabel: remainingLabel(seconds: sessionService.remainingSeconds),
            keepGoingAction: { sessionService.reapplyShields() },
            stepAwayAction: { sessionService.confirmEarlyExit() }
        )
    }

    // MARK: Gate 3 — exitConfirm, the money gate (ruling L2: pass-through)

    static func confirm(sessionService: SessionService, onboardingState: OnboardingState) -> ExitConfirmMount {
        ExitConfirmMount(sessionService: sessionService, onboardingState: onboardingState)
    }

    /// Step 3, Task 2. E3 names the ONE resolved destination (`confirmDestination`, over
    /// `DestinationNaming.destination`). The stored names are read ONCE, when the gate mounts (the
    /// fulfil sheet's holder, the same names Home reads), never in this body, which the cover
    /// re-evaluates on the session's per-second publish.
    struct ExitConfirmMount: View {
        let sessionService: SessionService
        @ObservedObject var onboardingState: OnboardingState
        @StateObject private var storedNames = RedesignFulfillFlow.StoredNamesHolder()

        var body: some View {
            let method = onboardingState.selectedMethod
            let destination = RedesignSessionLoopMapping.confirmDestination(
                method: method,
                causeName: onboardingState.selectedCharity?.name,
                linkedAccountName: storedNames.names.linkedDestinationLabel,
                memberName: storedNames.names.memberDestinationName)
            ExitConfirmScreen(
                amountLabel: RedesignSessionLoopMapping.amountLabel(amount: onboardingState.titheAmount),
                headline: RedesignSessionLoopMapping.exitConfirmHeadline(method: method, destination: destination),
                act: RedesignSessionLoopMapping.exitConfirmAct(method: method),
                moveAction: {
                    TitheHaptics.moneyConfirm()
                    sessionService.confirmTitheAndExit()
                },
                goBackAction: { sessionService.reapplyShields() }
            )
        }
    }

    // MARK: fitnessExit, E6 (M1, founder conversion, register section T addendum 45)

    /// What each E6 choice asks of the engine. Pure, so the mapping is pinned without a
    /// `SessionService`; `fitnessExit`'s closure switches on it and makes exactly the named call.
    enum FitnessExitCall: Equatable { case earnBack, carryForward, keepReclaiming }

    nonisolated static func fitnessCall(for choice: FitnessExitScreen.Choice) -> FitnessExitCall {
        switch choice {
        case .moveNow: return .earnBack
        case .carryForward: return .carryForward
        case .keepReclaiming: return .keepReclaiming
        }
    }

    /// The board's E6 for every fitness break (the first-break-only rule and its count read are
    /// gone with M1). A discharged break (every goal already met) draws one action, which is
    /// `chooseFitnessDebt()`: its only gate ahead of the discharge check is `target > 0`, which a
    /// discharged member passes, so it clears out for the reason the member sees
    /// (`FitnessExitDecisionView.continueButton`'s own reasoning, kept).
    static func fitnessExit(sessionService: SessionService) -> FitnessExitScreen {
        let progress = SessionService.fitnessProgressSnapshot(AppGroup.defaults)
        let isDischarged = SessionService.fitnessObligationIsDischarged(
            target: progress.target, current: progress.current,
            secondaryTarget: progress.secondaryTarget, secondaryCurrent: progress.secondaryCurrent)
        let goalType = FitnessGoalType(rawValue: AppGroup.defaults.string(forKey: AppGroup.Keys.fitnessGoalType) ?? "")
        let labels = RedesignSessionLoopMapping.fitnessExitLabels(target: progress.target, current: progress.current,
                                                                   goalType: goalType)
        return FitnessExitScreen(
            deliveredLine: labels.delivered,
            moveNowLine: labels.moveNow,
            carryLine: labels.carry,
            isDischarged: isDischarged,
            continueAction: { choice in
                switch fitnessCall(for: choice) {
                case .earnBack: sessionService.chooseFitnessEarnBack()
                case .carryForward: sessionService.chooseFitnessDebt()
                case .keepReclaiming: sessionService.reapplyShields()
                }
            },
            dischargedAction: { sessionService.chooseFitnessDebt() }
        )
    }

    // MARK: conseqConfirm (ruling L11)

    /// The node ("$25 to <destination>." under TRANSFER PENDING, "Tithe is watching for it.")
    /// fits a Future exit, which ends `.confirmed(.owed)` on the witness model (the member's
    /// transfer is outstanding), and a cause whose donation completed. Everything else has no
    /// draw and keeps the shipped view (FD-38).
    nonisolated static func consequenceNodeApplies(method: TitheMethod?, outcome: ConsequenceOutcome) -> Bool {
        switch (method, outcome) {
        case (.future, .owed), (.cause, .completed): return true
        default: return false
        }
    }

    static func consequenceConfirm(outcome: ConsequenceOutcome, consequenceService: ConsequenceService,
                                   sessionService: SessionService, onboardingState: OnboardingState) -> ConsequenceConfirmMount? {
        guard consequenceNodeApplies(method: onboardingState.selectedMethod, outcome: outcome) else { return nil }
        return ConsequenceConfirmMount(
            outcome: outcome,
            onboardingState: onboardingState,
            doneAction: { ConsequenceConfirmationView.acknowledge(consequenceService: consequenceService, sessionService: sessionService) }
        )
    }

    /// Step 3, Task 2. The headline's destination is the same resolver E3 reads (it was the linked
    /// account's display name, else the path's name "Future"), over names read once at mount.
    struct ConsequenceConfirmMount: View {
        let outcome: ConsequenceOutcome
        @ObservedObject var onboardingState: OnboardingState
        let doneAction: () -> Void
        @StateObject private var storedNames = RedesignFulfillFlow.StoredNamesHolder()

        var body: some View {
            let destination = RedesignSessionLoopMapping.confirmDestination(
                method: onboardingState.selectedMethod,
                causeName: onboardingState.selectedCharity?.name,
                linkedAccountName: storedNames.names.linkedDestinationLabel,
                memberName: storedNames.names.memberDestinationName)
            // Hunt #17 (2026-09-20). The routing table above is unchanged; what the node SAYS is now
            // resolved from the same pair it routes on. A completed charity donation stops reading
            // "Transfer pending"/"Tithe is watching for it." of money already given.
            let words = ConsequenceConfirmScreen.copy(for: outcome, method: onboardingState.selectedMethod)
            ConsequenceConfirmScreen(
                headline: RedesignSessionLoopMapping.confirmHeadline(amount: onboardingState.titheAmount, destination: destination),
                eyebrow: words.eyebrow,
                sub: words.sub,
                doneAction: doneAction
            )
        }
    }

    private static func elapsedSeconds(sessionService: SessionService, at date: Date) -> Int {
        guard let startedAt = sessionService.activeSessionStartedAt else { return 0 }
        return max(0, Int(date.timeIntervalSince(startedAt)))
    }
}
