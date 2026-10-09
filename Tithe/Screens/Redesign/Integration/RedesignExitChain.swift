import Combine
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
                elapsedSeconds: elapsedSeconds(sessionService: sessionService, at: context.date))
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

    // MARK: E7, earn back (step 3, Task 13; M2)

    /// E7 for `.fitnessConsequenceActive`. Progress is what `FitnessConsequenceService` already
    /// writes to the App Group goal keys on each poll; this re-reads them on the same 30-second
    /// cadence (a `TimelineView`), never per second and never a store. After a restore, E7 draws
    /// P-176 until the poller's first read (`EarnBackFirstRead`) rather than a figure from the keys,
    /// and falls to the no-goal frame after two ticks with none; the earn-back baseline M2 captured
    /// stays the floor of every read, as the mint's own read is. "Carry it forward instead" is M2's
    /// `chooseFitnessDebt()`.
    struct EarnBackMount: View {
        let sessionService: SessionService
        let scheduledEnd: Date
        /// Her handoff (addendum 56): whether a restored earn back has had its first read.
        @ObservedObject private var firstRead = EarnBackFirstRead.shared
        @Environment(\.scenePhase) private var scenePhase
        /// When the wait began on screen; the timeline ticks from here, so its second tick is the
        /// 60 s her rule names (R-E7-2: it starts again when the app comes back to the front).
        @State private var readingSince = Date()
        /// Fix round 1, I4: the frame as the app left the front, so coming back restarts the wait
        /// only if it was still reading (`restartsReadingWait`).
        @State private var frameWhenLeft: EarnBackScreen.Frame = .reading

        private var hasGoalNow: Bool {
            !RedesignSessionLoopMapping.earnBackLabels(
                components: RedesignExitChain.earnBackComponents(), scheduledEnd: scheduledEnd).goals.isEmpty
        }

        private func frame(hasGoal: Bool, now: Date) -> EarnBackScreen.Frame {
            RedesignSessionLoopMapping.earnBackFrame(
                hasGoal: hasGoal,
                isAwaitingFirstRead: firstRead.isAwaitingFirstRead,
                readingSince: readingSince, now: now)
        }

        var body: some View {
            TimelineView(.periodic(from: readingSince, by: RedesignExitChain.earnBackRefreshSeconds)) { context in
                let components = RedesignExitChain.earnBackComponents()
                let labels = RedesignSessionLoopMapping.earnBackLabels(
                    components: components, scheduledEnd: scheduledEnd)
                EarnBackScreen(
                    frame: frame(hasGoal: !labels.goals.isEmpty, now: context.date),
                    readingLine: RedesignSessionLoopMapping.readingLine(for: components),
                    eyebrow: RedesignSessionLoopMapping.sessionName(scheduleLabel: nil, now: context.date),
                    figure: labels.figure,
                    figureLabel: labels.figureLabel,
                    goals: labels.goals,
                    untilLine: labels.untilLine,
                    // R-H4: P-182, FINAL, addendum 65: the time-only line on the no-goal frame.
                    endTimeLine: labels.endTimeLine,
                    carryForwardAction: { sessionService.chooseFitnessDebt() },
                    openSettingsAction: { RedesignShieldFlow.openSettings() }
                )
            }
            .onChange(of: scenePhase) { old, new in
                let step = RedesignSessionLoopMapping.readingWaitStep(
                    wasActive: old == .active, isActive: new == .active, frameWhenLeft: frameWhenLeft,
                    frameNow: frame(hasGoal: hasGoalNow, now: Date()))
                frameWhenLeft = step.frameWhenLeft
                if step.restartsWait { readingSince = Date() }
            }
        }
    }

    /// `FitnessConsequenceService`'s own poll interval (`Timer.publish(every: 30 …)`).
    nonisolated static let earnBackRefreshSeconds: TimeInterval = 30

    /// The App Group goal(s), each current floored at the earn-back baseline M2 captured.
    static func earnBackComponents(defaults: UserDefaults = AppGroup.defaults) -> [RedesignSessionLoopMapping.FitnessComponent] {
        let baselines = [defaults.double(forKey: AppGroup.Keys.fitnessEarnBackBaselineCurrent),
                         defaults.double(forKey: AppGroup.Keys.fitnessEarnBackBaselineSecondaryCurrent)]
        return fitnessComponents(SessionService.fitnessProgressSnapshot(defaults), defaults: defaults)
            .enumerated()
            .map { index, c in .init(type: c.type, target: c.target, current: max(c.current, baselines[min(index, 1)])) }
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
        // B2 fix round (controller ruling): every goal still short, the secondary included (the
        // mint and earn back honour both); nil when none is (no goal on record, or all met), which
        // draws the one-action variant, never "0 of 0".
        let labels = RedesignSessionLoopMapping.fitnessExitLabels(components: fitnessComponents(progress))
        return FitnessExitScreen(
            deliveredLine: isDischarged ? "" : labels?.delivered ?? "",
            moveNowLine: labels?.moveNow ?? "",
            carryLine: labels?.carry ?? "",
            isDischarged: isDischarged || labels == nil,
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

    /// The App Group's goal(s) as components: the primary, and the secondary when its type is on
    /// record (`fitnessProgressSnapshot` already drops a stale secondary target).
    nonisolated static func fitnessComponents(
        _ progress: (target: Double, current: Double, secondaryTarget: Double?, secondaryCurrent: Double?),
        defaults: UserDefaults = AppGroup.defaults
    ) -> [RedesignSessionLoopMapping.FitnessComponent] {
        let primaryType = FitnessGoalType(rawValue: defaults.string(forKey: AppGroup.Keys.fitnessGoalType) ?? "") ?? .steps
        var components = [RedesignSessionLoopMapping.FitnessComponent(type: primaryType, target: progress.target, current: progress.current)]
        if let secondaryType = defaults.string(forKey: AppGroup.Keys.fitnessGoalSecondaryType).flatMap(FitnessGoalType.init(rawValue:)),
           let target = progress.secondaryTarget {
            components.append(.init(type: secondaryType, target: target, current: progress.secondaryCurrent ?? 0))
        }
        return components
    }

    // MARK: conseqConfirm: E4 and E5 (ruling L11; step 3, Tasks 10 and 11)

    /// What the consequence cover draws for each `(method, outcome)` pair after an early exit.
    /// A Future exit ends `.owed` (the member's transfer is outstanding): E4's claim surface. A
    /// gift that completed: E4 Philanthropy. A gift that did not complete (`.owed` on a cause):
    /// E5, which replaces the shipped lowercase confirmation (step 3, Task 11). Everything else
    /// has no draw and keeps the shipped view (FD-38).
    enum ConsequenceNode: Equatable { case claim, given, giftIncomplete }

    nonisolated static func consequenceNode(method: TitheMethod?, outcome: ConsequenceOutcome) -> ConsequenceNode? {
        switch (method, outcome) {
        case (.future, .owed): return .claim
        case (.cause, .completed): return .given
        case (.cause, .owed): return .giftIncomplete
        default: return nil
        }
    }

    nonisolated static func consequenceNodeApplies(method: TitheMethod?, outcome: ConsequenceOutcome) -> Bool {
        consequenceNode(method: method, outcome: outcome) != nil
    }

    static func consequenceConfirm(outcome: ConsequenceOutcome, consequenceService: ConsequenceService,
                                   sessionService: SessionService, onboardingState: OnboardingState) -> ConsequenceConfirmMount? {
        guard let node = consequenceNode(method: onboardingState.selectedMethod, outcome: outcome) else { return nil }
        return ConsequenceConfirmMount(
            node: node,
            onboardingState: onboardingState,
            doneAction: { ConsequenceConfirmationView.acknowledge(consequenceService: consequenceService, sessionService: sessionService) }
        )
    }

    /// The record each node draws: E4 Future and E5 the newest OPEN record of their method (the one
    /// the claim and the gift act on), E4 Philanthropy the newest cause record. nil falls back to
    /// the member's current amount (no record yet, which `.confirmed` rules out in practice).
    static func drawnRecord(node: ConsequenceNode, records: [ConsequenceRecord], now: Date) -> ConsequenceRecord? {
        switch node {
        case .claim: return RedesignConsequenceClaimFlow.actionableRecord(records: records, method: .future, now: now)
        case .giftIncomplete: return RedesignConsequenceClaimFlow.actionableRecord(records: records, method: .cause, now: now)
        case .given: return RedesignConsequenceClaimFlow.newestRecord(records: records, method: .cause)
        }
    }

    /// The destination is the same resolver E3 reads, over names read once at mount. "Later" and
    /// "Done" are the shipped acknowledgement (the cover closes, Home states the record).
    struct ConsequenceConfirmMount: View {
        let node: ConsequenceNode
        @ObservedObject var onboardingState: OnboardingState
        let doneAction: () -> Void
        @StateObject private var storedNames = RedesignFulfillFlow.StoredNamesHolder()
        /// B3 fix round: the records read once at mount, so each screen draws the amount of the
        /// record it acts on, not the member's current Tithe amount.
        @StateObject private var records = RedesignConsequenceClaimFlow.RecordsHolder()

        var body: some View {
            let destination = RedesignSessionLoopMapping.confirmDestination(
                method: onboardingState.selectedMethod,
                causeName: onboardingState.selectedCharity?.name,
                linkedAccountName: storedNames.names.linkedDestinationLabel,
                memberName: storedNames.names.memberDestinationName)
            let record = RedesignExitChain.drawnRecord(node: node, records: records.records, now: Date())
            let amount = RedesignSessionLoopMapping.amountLabel(amount: record?.amountOrGoal ?? onboardingState.titheAmount)
            let destinationLabel = RedesignHomeScreen.destinationLine(destination: destination)
            Group {
                switch node {
                case .claim:
                    RedesignConsequenceClaimFlow(kind: .futureClaim, amountLabel: amount,
                                                 destinationLabel: destinationLabel, finish: doneAction)
                case .given:
                    ConsequenceConfirmScreen(amountLabel: amount, destinationLabel: destinationLabel,
                                             variant: .given, laterAction: doneAction)
                case .giftIncomplete:
                    RedesignConsequenceClaimFlow(kind: .giftIncomplete, amountLabel: amount,
                                                 destinationLabel: destinationLabel, finish: doneAction)
                }
            }
            // B3 fix re-review: a new presentation starts with no gift queued.
            .onAppear { RedesignConsequenceClaimFlow.Relay.shared.clearPendingGift() }
        }
    }

    private static func elapsedSeconds(sessionService: SessionService, at date: Date) -> Int {
        guard let startedAt = sessionService.activeSessionStartedAt else { return 0 }
        return max(0, Int(date.timeIntervalSince(startedAt)))
    }
}

// MARK: - EarnBackFirstRead (her handoff, register addendum 56; P-176)

/// Whether a restored earn back has had its first Health read. Set by the M4 restore's resume
/// (`TitheApp`, the `resumeFitnessEarnBack` closure); cleared by the first progress the poller
/// publishes (`FitnessConsequenceService.currentProgress`, which only a tick or a stop assigns);
/// cleared when the phase leaves earn back, so a later earn back never waits. Non-gated: it reads
/// the gated service's published value and changes nothing in it.
@MainActor
final class EarnBackFirstRead: ObservableObject {
    static let shared = EarnBackFirstRead()

    @Published private(set) var isAwaitingFirstRead = false
    private var reads: AnyCancellable?

    func restoreBegan() { isAwaitingFirstRead = true }

    /// Only assigns when a wait is set: `@Published` publishes on every assignment, so an unguarded
    /// write would invalidate E7's mount on every poll tick for a flag that is already false.
    func noteRead() { if isAwaitingFirstRead { isAwaitingFirstRead = false } }

    func phaseChanged(to phase: SessionPhase) {
        if !Self.keepsAwaiting(phase: phase) { isAwaitingFirstRead = false }
    }

    static func keepsAwaiting(phase: SessionPhase) -> Bool {
        if case .fitnessConsequenceActive = phase { return true }
        return false
    }

    /// Every assignment of the poller's progress after this call. `@Published` emits on each
    /// assignment, equal value or not, so a read of the same figure still counts; the value the
    /// publisher replays on subscription is not a read (`dropFirst`).
    func observe<P: Publisher>(reads publisher: P) where P.Output == Double, P.Failure == Never {
        reads = publisher.dropFirst().sink { [weak self] _ in
            MainActor.assumeIsolated { self?.noteRead() }
        }
    }
}
