import SwiftUI
import FamilyControls
import ManagedSettings

// MARK: - RedesignShieldFlow
//
// Part 2 plan 5, Task 2 (G7; rulings L1, L5, L6). The content of Home's active cover under
// `REDESIGN_ENABLED`: `ShieldScreen` (the router's `sessionActive`, the same view as the `shield`
// node) over the phase the engine publishes, re-rendered by the minute exactly as the shipped
// `ActiveSessionView` is. The cover's binding, its `interactiveDismissDisabled(true)` and its
// environment objects are the shipped ones.
//
// DATED CORRECTION 2026-09-30 (step 3 final fix wave): the earn-back lock
// (`.fitnessConsequenceActive`) no longer keeps the shipped view. Since step 3 Task 13 it draws
// E7 (`RedesignExitChain.EarnBackMount`), which has no "Unlock options", so the A13
// `hidesUnlockOptions` predicate is retired. `keepsShippedView` still names that phase: it is the
// one phase that leaves S5 for its own screen.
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
//
// U2 (step 3, Task 19, 2026-10-01; register section T addenda 45, 47, 51): with Screen Time access
// off while the hour runs (`ShieldPause.isPaused`, read from `FocusAuthorizationService`), S5
// draws U2 in place: "Open Settings" and the quiet "End now", which ends the hour with nothing
// charged (`SessionService.endHourAccessRevoked()`, M6), never E1. R-U2-1: no swipe aside and no
// VoiceOver escape while paused, because Home's H1 has no way back to the cover. R-U2-4: U2 wins
// over U3, so the offline line is not drawn while paused.

struct RedesignShieldFlow: View {

    @EnvironmentObject var sessionService: SessionService
    @EnvironmentObject var onboardingState: OnboardingState
    @EnvironmentObject var focusAuthService: FocusAuthorizationService
    @Environment(\.dismiss) private var dismiss
    /// U3 (step 3, Task 18): the one reachability reader, started at launch (`TitheApp`); the
    /// notice comes and goes with its `isOnline`. No polling here.
    @ObservedObject private var reachability = ReachabilityMonitor.shared

    /// Home's cached destination names (`HomeView.refresh()`), for the stake's destination.
    var linkedAccountName: String? = nil
    var memberDestinationName: String? = nil
    /// Home's shielded-app count (`HomeView.activeAppCount`); nil draws no cell.
    var shieldedCount: Int? = nil
    /// R-H2 (spike): Home's sole app token (`HomeView.activeSoleAppToken`); nil names no app.
    var soleAppToken: ApplicationToken? = nil

    var body: some View {
        if Self.keepsShippedView(phase: sessionService.phase) {
            // Step 3, Task 13 (the exits branch; its only edit to this file): E7 draws the earn-back
            // lock in place of the shipped `ActiveSessionView`.
            if case .fitnessConsequenceActive(let end) = sessionService.phase {
                RedesignExitChain.EarnBackMount(sessionService: sessionService, scheduledEnd: end)
            }
        } else {
            // FR, M-1 (2026-10-01): `drawsPaused`, so the cover leaving after "End now" keeps U2.
            let paused = ShieldPause.drawsPaused(phase: sessionService.phase, isAuthorized: isShieldAuthorized)
            TimelineView(.periodic(from: .now, by: 60)) { context in
                let remaining = remainingSeconds(at: context.date)
                ShieldScreen(
                    sessionName: RedesignSessionLoopMapping.sessionName(scheduleLabel: nil, now: nameClock(context.date)),
                    timeLeft: Self.dialLabel(remainingSeconds: remaining),
                    timeLeftSpoken: RedesignSessionLoopMapping.spokenDuration(seconds: remaining),
                    shieldedLabel: RedesignSessionLoopMapping.shieldedCellValue(count: shieldedCount),
                    stake: stake,
                    endEarlyAction: { sessionService.requestUnlockOptions() },
                    isOnline: reachability.isOnline,
                    // Q6: the screen decides when a drag is a swipe down from the top of its
                    // column (`ShieldScreen.stepsAside`); stepping aside is this cover's dismiss.
                    // U2 (R-U2-1): not while paused; Home's H1 has no way back to the cover.
                    stepAsideAction: paused ? nil : { dismiss() },
                    pause: paused ? ShieldScreen.Pause(openLine: ShieldScreen.pausedOpenLine(appCount: shieldedCount)) : nil,
                    openSettingsAction: { Self.openSettings() },
                    // M6 (addendum 45; outcome and strike by addendum 51): the hour ends, nothing charged.
                    endNowAction: { sessionService.endHourAccessRevoked() },
                    // R-H2 (spike; P-175): the one app named inline, only once the switch is on.
                    pausedNamedLine: Self.namedLine(token: soleAppToken, enabled: namesTheOneApp)
                )
            }
            // U2F, a11y (d) (2026-10-01): VoiceOver's escape is ShieldScreen's, registered only while
            // S5 is drawn (it takes `stepAsideAction`, nil while paused); no escape that does nothing.
        }
    }

    /// U2's input: the live access state; the DEBUG seed `-titheSeedShieldPaused` draws the paused
    /// state over a seeded hour, whose launch otherwise forces access on.
    private var isShieldAuthorized: Bool {
        #if DEBUG
        if SessionSeed.seedsShieldPaused(arguments: ProcessInfo.processInfo.arguments) { return false }
        #endif
        return focusAuthService.isAuthorized
    }

    /// "Open Settings", the gate's own route (`TitheApp`'s re-authorization cover).
    static func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }

    /// R-H2: the switch, or the DEBUG spike aid `-titheSeedInlineAppName` (her phone's G1 to G4).
    private var namesTheOneApp: Bool {
        #if DEBUG
        if SessionSeed.seedsInlineAppName(arguments: ProcessInfo.processInfo.arguments) { return true }
        #endif
        return ShieldScreen.namesTheOneApp
    }

    static func namedLine(token: ApplicationToken?, enabled: Bool) -> AnyView? {
        guard ShieldScreen.usesNamedLine(hasSoleApp: token != nil, enabled: enabled), let token else { return nil }
        return AnyView(ShieldPausedNamedLine(token: token))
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

    /// The phases that do not draw S5 (today the earn-back lock, which draws E7; the name is the
    /// pre-step-3 one, when that phase kept the shipped view). Exhaustive on purpose: a new active
    /// phase is reviewed here, not drawn as a shield by default.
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

// MARK: - ShieldPause (U2; step 3 Task 19; register section T addenda 45, 47, 51)

/// When S5 draws U2, and when access coming back on puts the shield back. Pure.
enum ShieldPause {
    /// A running hour with Screen Time access off. When access went off while the member was away
    /// during the hour, the full-screen gate covers everything until it is back (addendum 43), so
    /// this state is seen when an hour began while access was already off.
    static func isPaused(phase: SessionPhase, isAuthorized: Bool) -> Bool {
        phase.isRunningFocusSession && !isAuthorized
    }

    /// What the cover draws. FR, M-1 (2026-10-01, whole-branch review): "End now" moves the phase
    /// to `.idle` while the cover is still leaving; with access still off the cover keeps U2, so
    /// S5 is not redrawn for a moment and no `ScreenChanged` lands on its eyebrow.
    static func drawsPaused(phase: SessionPhase, isAuthorized: Bool) -> Bool {
        isPaused(phase: phase, isAuthorized: isAuthorized) || (phase == .idle && !isAuthorized)
    }

    /// Access came back on while the hour runs (R-U2-3).
    static func resumesShield(wasAuthorized: Bool, isAuthorized: Bool, phase: SessionPhase) -> Bool {
        !wasAuthorized && isAuthorized && phase.isRunningFocusSession
    }
}

// MARK: - ShieldPausedNamedLine (R-H2 spike; P-175, register addendum 56)

/// "Screen Time access was turned off, so Instagram is open." The name is drawn by the system
/// (`Label(token)`, title only) in the line's own type, inline; the app never reads it.
struct ShieldPausedNamedLine: View {
    let token: ApplicationToken

    var body: some View {
        let words = ShieldScreen.namedLineWords()
        TitheSentenceFlow {
            ForEach(Array(words.lead.enumerated()), id: \.offset) { _, word in wordText(word) }
            HStack(spacing: 0) {
                Label(token)
                    .labelStyle(.titleOnly)
                    .font(TitheTypography.bodyMedium)
                    .foregroundStyle(TitheDark.ink75)
                    .lineLimit(1)
                wordText(" ")
            }
            ForEach(Array(words.tail.enumerated()), id: \.offset) { _, word in wordText(word) }
        }
        .accessibilityElement(children: .combine)
    }

    private func wordText(_ word: String) -> some View {
        Text(word)
            .font(TitheTypography.bodyMedium)
            .foregroundStyle(TitheDark.ink75)
            .fixedSize()
    }
}
