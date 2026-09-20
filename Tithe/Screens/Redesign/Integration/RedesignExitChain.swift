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

    static func pending(sessionService: SessionService) -> ExitPendingScreen {
        ExitPendingScreen(
            remainingLabel: RedesignSessionLoopMapping.durationLabel(seconds: sessionService.remainingSeconds),
            keepGoingAction: { sessionService.reapplyShields() },
            stepAwayAction: { sessionService.confirmEarlyExit() }
        )
    }

    // MARK: Gate 3 — exitConfirm, the money gate (ruling L2: pass-through)

    static func confirm(sessionService: SessionService, onboardingState: OnboardingState) -> ExitConfirmScreen {
        ExitConfirmScreen(
            amountLabel: RedesignSessionLoopMapping.amountLabel(amount: onboardingState.titheAmount),
            headline: RedesignSessionLoopMapping.exitConfirmHeadline(method: onboardingState.selectedMethod,
                                                                     charityName: onboardingState.selectedCharity?.name),
            moveAction: {
                TitheHaptics.moneyConfirm()
                sessionService.confirmTitheAndExit()
            },
            goBackAction: { sessionService.reapplyShields() }
        )
    }

    // MARK: fitnessExit (ruling L8)

    /// The node draws the first break of the week only: two cards, no charity, no earn-back, no
    /// discharged state. Otherwise nil and the cover keeps `FitnessExitDecisionView` (FD-36).
    nonisolated static func showsFitnessNode(isRepeatBreak: Bool, isDischarged: Bool) -> Bool {
        !isRepeatBreak && !isDischarged
    }

    static func fitnessExit(sessionService: SessionService) -> FitnessExitScreen? {
        let progress = SessionService.fitnessProgressSnapshot(AppGroup.defaults)
        // FD-137-adjacent (proposal `fitness-first-break-is-not-a-repeat`,
        // 2026-09-20): `currentWeeklyBreakCount()` already includes THIS exit by
        // the time this builds (the gate counts it first) — `> 1`, via the shared
        // pure predicate, not `> 0`, or a genuine first break reads as a repeat
        // and this node never draws for anyone.
        let isRepeatBreak = FitnessDebt.isRepeatBreak(
            countIncludingThisExit: FitnessDebtManager.currentWeeklyBreakCount(),
            hasActiveDebt: sessionService.activeFitnessDebt != nil)
        let isDischarged = SessionService.fitnessObligationIsDischarged(
            target: progress.target, current: progress.current,
            secondaryTarget: progress.secondaryTarget, secondaryCurrent: progress.secondaryCurrent)
        guard showsFitnessNode(isRepeatBreak: isRepeatBreak, isDischarged: isDischarged) else { return nil }
        let goalType = FitnessGoalType(rawValue: AppGroup.defaults.string(forKey: AppGroup.Keys.fitnessGoalType) ?? "")
        return FitnessExitScreen(
            carryValue: RedesignSessionLoopMapping.carryValue(target: progress.target, current: progress.current, goalType: goalType),
            remainingLabel: RedesignSessionLoopMapping.durationLabel(seconds: sessionService.remainingSeconds),
            continueAction: { choice in
                switch choice {
                case .carryForward: sessionService.chooseFitnessDebt()
                case .keepReclaiming: sessionService.reapplyShields()
                }
            }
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
                                   sessionService: SessionService, onboardingState: OnboardingState) -> ConsequenceConfirmScreen? {
        guard consequenceNodeApplies(method: onboardingState.selectedMethod, outcome: outcome) else { return nil }
        let destination = RedesignSessionLoopMapping.confirmDestination(
            method: onboardingState.selectedMethod,
            charityName: onboardingState.selectedCharity?.name,
            linkedAccountName: onboardingState.linkedDestinationAccount?.displayName)
        // Hunt #17 (2026-09-20). The routing table above is unchanged; what the node SAYS is now
        // resolved from the same pair it routes on. A completed charity donation stops reading
        // "Transfer pending"/"Tithe is watching for it." of money already given.
        let words = ConsequenceConfirmScreen.copy(for: outcome, method: onboardingState.selectedMethod)
        return ConsequenceConfirmScreen(
            headline: RedesignSessionLoopMapping.confirmHeadline(amount: onboardingState.titheAmount, destination: destination),
            eyebrow: words.eyebrow,
            sub: words.sub,
            doneAction: { ConsequenceConfirmationView.acknowledge(consequenceService: consequenceService, sessionService: sessionService) }
        )
    }

    private static func elapsedSeconds(sessionService: SessionService, at date: Date) -> Int {
        guard let startedAt = sessionService.activeSessionStartedAt else { return 0 }
        return max(0, Int(date.timeIntervalSince(startedAt)))
    }
}
