import SwiftUI
import FamilyControls

// MARK: - RedesignSetupFlow
//
// Part 2 plan 5, Task 2 (G1, G2, G4, G5, G6; rulings L1, L3, L4). The content of Home's setup
// cover under `REDESIGN_ENABLED`: the shipped `SessionSetupView` for the terms, then the redesign
// `CommitPathsScreen` and `CommitReviewScreen`, on the shipped `SetupFlowModel`'s linear step
// chain. Commit makes the one call `SetupFlowView` makes.
//
// DATED CORRECTION 2026-09-30 (step 3 final fix wave): since step 3 Task 7 the terms step is
// `SessionSetupView` in its board layout (`boardLayout: true`), which draws the board's S1
// (`SetupTermsScreen`): the app picker, the stake slider, the length sheet and the Health gate
// (S1h), with the shipped authorization chain underneath. It draws no calendar card (the shipped
// layout's, which this header used to name).

struct RedesignSetupFlow: View {

    @EnvironmentObject var sessionService: SessionService
    @EnvironmentObject var onboardingState: OnboardingState
    @EnvironmentObject var focusAuthService: FocusAuthorizationService
    @EnvironmentObject var healthKitService: HealthKitService
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @StateObject private var flow: SetupFlowModel

    /// C1 (controller ruling, fix round 1). The same shipped Health step `SessionSetupView`
    /// raises, reached from Review's own commit instead — see `attemptCommit()` for why this
    /// second gate exists.
    @State private var healthGateShown: Bool
    @State private var healthGateState = PermissionsScreenState(step: .health, includesHealth: true)
    /// G1/G2 (fix round 3) — see `SessionSetupView.healthGateEpoch` for the full reasoning.
    @State private var healthGateEpoch = 0

    /// U-6 (UX audit 2026-09-20). FD-103's picker, opened from THIS gate too: the terms step's
    /// own `SessionSetupView` owns its picker state locally, which is gone by the time Review
    /// is on screen, so this container carries its own — same shape, same persisted key
    /// (`AppGroup.Keys.blockedAppsData`) `SessionSetupView.hasPersistedApps` reads back.
    @State private var isPickerPresented = false
    @State private var activitySelection = FamilyActivitySelection()

    /// DEBUG capture seeds (ruling L12): the picker's tokens cannot be seeded, so the count
    /// is; the review's time range is anchored to the fixture's 20:00 start.
    private let shieldedCountOverride: Int?
    private let reviewStart: Date?
    /// Step 3, Task 5: Home's cached destination names (`HomeView.refresh()`), so S3's "To" cell
    /// states the same destination S5 and Home do, through `DestinationNaming.destination`.
    private let linkedAccountName: String?
    private let memberDestinationName: String?

    /// Q5: the refusal line S3 draws above the slider after the engine refused a start; nil
    /// until then, and cleared by a start that goes ahead.
    @State private var refusalNotice: String?
    /// A2 fix round, item 3 (controller ruling): S2 was reached from "Start reclaiming" because
    /// the member's path is Future while savings is off; a pick then goes on to S3.
    @State private var choosingPathBeforeReview = false

    init(initialStep: Int = 0, shieldedCountOverride: Int? = nil, reviewStart: Date? = nil,
         linkedAccountName: String? = nil, memberDestinationName: String? = nil, seededRefusalNotice: String? = nil,
         seededHealthGate: Bool = false) {
        let model = SetupFlowModel()
        for _ in 0..<max(0, min(2, initialStep)) { model.advance() }
        _flow = StateObject(wrappedValue: model)
        self.shieldedCountOverride = shieldedCountOverride
        self.reviewStart = reviewStart
        self.linkedAccountName = linkedAccountName
        self.memberDestinationName = memberDestinationName
        _refusalNotice = State(initialValue: seededRefusalNotice)
        // DEBUG capture seed (step 3, Task 8): S1h over the review, as a member reaching commit on
        // Fitness without Health would see it.
        _healthGateShown = State(initialValue: seededHealthGate)
    }

    var body: some View {
        ZStack {
            switch flow.step {
            case .setup:
                // Q4 (step 3, Task 6): S3 follows S1 directly; S2 is S1's destination line.
                SessionSetupView(onContinue: { continueFromTerms() },
                                 onGoalChosen: { flow.chosenGoal = ($0, $1) },
                                 // Step 3, Task 7: the board's S1 over the shipped screen's state.
                                 boardLayout: true,
                                 linkedAccountName: linkedAccountName,
                                 memberDestinationName: memberDestinationName,
                                 shieldedCountOverride: shieldedCountOverride)
                    .transition(stepTransition)
            case .paths:
                CommitPathsScreen(
                    // With savings off the Future panel is not drawn, so a member whose stored path
                    // is Future sees no panel marked current until they pick one (item 3).
                    selected: RedesignPathMapping.path(for: onboardingState.selectedMethod ?? .future),
                    destinations: pathDestinations,
                    backAction: {
                        choosingPathBeforeReview = false
                        flow.goBackSkippingPaths()
                    },
                    pickAction: { path in
                        // Q4: a tap selects and returns to S1 (the shipped `CommitPathsView.select`
                        // wrote the method and advanced; the redesign returns). Reached from
                        // "Start reclaiming" (item 3), the pick goes on to S3.
                        onboardingState.selectedMethod = RedesignPathMapping.method(for: path)
                        TitheHaptics.selection()
                        if choosingPathBeforeReview {
                            choosingPathBeforeReview = false
                            flow.advance()
                        } else {
                            flow.goBackSkippingPaths()
                        }
                    }
                )
                .transition(stepTransition)
            case .review:
                CommitReviewScreen(
                    cells: reviewCells,
                    headline: RedesignSessionLoopMapping.reviewHeadline(durationMinutes: durationMinutes),
                    refusalNotice: refusalNotice,
                    backAction: { flow.goBackSkippingPaths() },
                    commitAction: { attemptCommit() }
                )
                .transition(stepTransition)
            }
        }
        .animation(TitheAnimation.motion(TitheAnimation.standard, reduceMotion: reduceMotion), value: flow.step)
        // VoiceOver second wave (G8; STAGED, not granted): the three steps swap in place in this
        // one cover. Reads the step, speaks nothing of its own, decides nothing.
        .titheAnnouncesScreenChange(on: flow.step)
        // G3 (fix round 3): `.onAppear` does not re-fire on scene reactivation and nothing here
        // observes `scenePhase`, so a member who opens setup, backgrounds the app, revokes
        // Health in Settings, and returns would otherwise carry the verdict probed at the ORIGINAL
        // appear all the way to commit. Re-probing on every step change reads a verdict at most
        // one screen old by the time Review's commit gate consults it. Two concurrent probes
        // (this one and `SessionSetupView.loadStateOnAppear`'s) both funnel through
        // `HealthKitService.applyReadVerification`, the single write point (`HealthKitService.
        // swift:215-221`) — harmless, not a race to guard against.
        .task(id: flow.step) { _ = await healthKitService.reverifyReadAccess() }
        // A2 fix round, item 6: a refusal line belongs to the attempt it answers; going back to S1,
        // or any other step change, clears it.
        .onChange(of: flow.step) { _, _ in refusalNotice = nil }
        // C1, the whole of the fix's surface here. NOT a new screen: the same shipped Health
        // step `SessionSetupView` raises, presented from this container's own commit instead.
        .fullScreenCover(isPresented: $healthGateShown) {
            PermissionsScreen(state: healthGateState,
                primaryAction: { Task { await requestHealthThenCommit() } },
                secondaryAction: { dismissHealthGate() },
                backAction: { dismissHealthGate() },
                // Step 3, Task 8: S1h, the session's Health ask.
                sessionVariant: true
            )
            .titheTypeCeiling()
        }
        // U-6 (UX audit 2026-09-20). FD-103's picker, at the review step's own gate.
        .familyActivityPicker(isPresented: $isPickerPresented, selection: $activitySelection)
        .onChange(of: activitySelection) { _, newSelection in
            // Q2 (step 3, Task 7): the same last-choice key the board's S1 keeps, through S1's one
            // writer (final fix wave).
            SessionSetupView.persist(newSelection, keepsLastSelection: true)
        }
    }

    /// "Start reclaiming" on S1. Q4: S3 follows directly. A2 fix round, item 3 (controller ruling):
    /// a member whose path is Future while savings is off (`SavingsConsequenceService` assumes the
    /// chooser hides Future) goes through S2 first, where Future is not offered.
    private func continueFromTerms() {
        if Self.mustChoosePathFirst(method: onboardingState.selectedMethod,
                                    savingsEnabled: LaunchConfigService.shared.savingsEnabled) {
            choosingPathBeforeReview = true
            flow.advance()
        } else {
            flow.advanceSkippingPaths()
        }
    }

    /// Item 3's rule. A nil method is drawn as Future (`?? .future`), so it counts as Future.
    /// DATED 2026-10-01 (register section T addendum 55): a stored `.cause` while Philanthropy is
    /// coming soon also goes through S2 first, so no hour begins on it.
    static func mustChoosePathFirst(method: TitheMethod?, savingsEnabled: Bool,
                                    philanthropyAvailable: Bool = LaunchAvailability.philanthropy) -> Bool {
        (!savingsEnabled && (method ?? .future) == .future)
            || LaunchAvailability.isComingSoon(method, philanthropyAvailable: philanthropyAvailable)
    }

    /// F5 (fix round 2): resets the request-scoped fields on dismiss — see
    /// `SessionSetupView.dismissHealthGate()` for the full reasoning (a stale denial line
    /// showing before any new tap; a hung request leaving Connect disabled forever).
    private func dismissHealthGate() {
        healthGateShown = false
        healthGateEpoch += 1
        healthGateState.isRequesting = false
        healthGateState.deniedLine = nil
    }

    /// C1 (controller ruling, fix round 1): Review's own commit site — the SECOND of the gate's
    /// two call sites. `SessionSetupView.beginSession()` already checked Health for whatever
    /// method was current at the terms-screen tap, but the `.paths` step above is what actually
    /// WRITES `onboardingState.selectedMethod` (`:49` above) — a Future member who passes the
    /// terms gate as Future and picks Fitness one screen later reaches here with a Health
    /// precondition nobody has asked. Re-reads the method live rather than trusting the first
    /// check (which is why this is not just `hasApps`/`screenTimeAuthorized`, though neither of
    /// those can regress between the two gates the way the method can).
    private func attemptCommit() {
        switch SessionSetupView.startTapActionFromPersistedState(
            focusAuthService: focusAuthService, onboardingState: onboardingState, healthKitService: healthKitService
        ) {
        case .begin:
            // Q5 (step 3, Task 5): the engine's own answer decides. A start that went ahead closes
            // the cover as before; a refused one keeps it up and states why, read from the reason
            // `SessionService` published (`lastStartRefusal`; read, the engine is not edited).
            let started = SetupFlowView.commitAndStartSession(sessionService: sessionService)
            // Fix round (2026-10-02): the backstop in `commitAndStartSession` refuses before the
            // engine runs, so a stored coming-soon path must not borrow an earlier refusal's reason.
            let refusal = RedesignSessionLoopMapping.commitRefusal(
                published: sessionService.lastStartRefusal,
                storedMethodMayStart: LaunchAvailability.storedMethodMayStartAnHour()
            )
            refusalNotice = RedesignSessionLoopMapping.startRefusalNotice(started: started, refusal: refusal)
            if started {
                dismiss()
            } else if let refusalNotice {
                TitheLog.session.error("commit refused by the engine; S3 states the reason")
                AccessibilityNotification.Announcement(refusalNotice).post()
            }
        case .connectHealth:
            healthGateShown = true
        case .screenTimeGate:
            // F3 (fix round 2): NOT actually unreachable — Screen Time is revocable in Settings
            // while this flow is open, live through `focusAuthService.isAuthorized`. No UI fits
            // this screen for it (parked; a founder decision, not an engineering one), but the
            // refusal is no longer silent to US, even though it is still silent to the member.
            TitheLog.session.error("commit gate refused: Screen Time authorization missing at commit time")
        case .chooseApps:
            // U-6 (UX audit 2026-09-20): FD-103's own answer — the act that supplies what is
            // missing, not silence. Seeded from the same durable selection the terms step's
            // own picker reads/writes, so a member who already picked something there sees it.
            TitheLog.session.error("commit gate refused: no apps selected at commit time")
            loadActivitySelection()
            isPickerPresented = true
        }
    }

    /// Mirrors `SessionSetupView.loadStateOnAppear`'s own read of the same key — this
    /// container's picker is local (its state does not exist until `.chooseApps` first opens
    /// it), so the seed happens lazily here rather than in an unconditional `.onAppear`.
    private func loadActivitySelection() {
        guard let data = AppGroup.defaults.data(forKey: AppGroup.Keys.blockedAppsData),
              let saved = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data) else { return }
        activitySelection = saved
    }

    /// One request, then the service's own fact — the same shape `SessionSetupView.
    /// requestHealthThenStart()` uses, re-entering `attemptCommit()` on a grant rather than
    /// duplicating its body.
    @MainActor
    private func requestHealthThenCommit() async {
        guard !healthGateState.isRequesting else { return }
        healthGateState.isRequesting = true
        let epoch = healthGateEpoch
        await healthKitService.requestAuthorization()
        // G1/G2 (fix round 3, Critical): above BOTH `isRequesting = false` and the switch —
        // see `SessionSetupView.requestHealthThenStart()` for the full reasoning.
        guard SessionSetupView.requestIsCurrent(captured: epoch, current: healthGateEpoch) else { return }
        healthGateState.isRequesting = false
        switch RedesignPermissionsBridge.healthOutcome(isAuthorized: healthKitService.isAuthorized) {
        case .granted:
            healthGateState.deniedLine = nil
            healthGateShown = false
            await Task.yield()
            attemptCommit()
        case .denied(let line):
            healthGateState.deniedLine = line
        }
    }

    private var stepTransition: AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(insertion: .opacity.combined(with: .offset(y: 12)), removal: .opacity)
    }

    /// The same read `SetupFlowView.commitAndStartSession` makes for the duration it starts.
    private var durationMinutes: Int {
        SessionPreferencesStore().loadDuration() ?? sessionService.durationMinutes
    }

    /// The three panels' destination lines (F-12, device pass: the chooser drew the prototype's
    /// `pathData` to every member). Every value is a shipped one, through
    /// `RedesignSessionLoopMapping.pathDestinations` (ruling S-3).
    ///
    /// The Fitness line rides the REVIEW's own goal chain (ruling S-6) — the goal the member just
    /// chose on the terms step, else their durable `OnboardingStore` goal, else the shipped
    /// "Apple Health" — so the chooser and the review can never name different goals. Unlike
    /// `reviewGoal`, it is not gated on the current method: a panel names its own path's
    /// destination whichever path is selected, which is the whole point of a chooser.
    private var pathDestinations: [RedesignOnboardingPath: String] {
        Self.pathDestinations(onboardingState: onboardingState, chosenGoal: flow.chosenGoal,
                              linkedAccountName: linkedAccountName, memberName: memberDestinationName)
    }

    /// Static, and taking its two sources as arguments, because F-16 gave the chooser a SECOND
    /// door: the terms screen's own path pill (`SessionSetupView.swift`) presents the same
    /// `CommitPathsScreen`, and the two doors must compose the panels identically or the member
    /// reads different destinations for the same paths depending on how they arrived.
    /// A2 fix round, item 4: `linkedAccountName` and `memberName` are Home's cached names when the
    /// mount has them; otherwise the member's linked account and their own stored name.
    static func pathDestinations(onboardingState: OnboardingState,
                                 chosenGoal: (type: FitnessGoalType, target: Double)?,
                                 linkedAccountName: String? = nil,
                                 memberName: String? = nil) -> [RedesignOnboardingPath: String] {
        let goal = chosenElseStoredGoal(chosenGoal)
        return RedesignSessionLoopMapping.pathDestinations(
            linkedDestinationName: linkedAccountName ?? onboardingState.linkedDestinationAccount?.displayName,
            memberDestinationName: memberName ?? OnboardingStore().loadDestinationName(),
            goalType: goal.type,
            goalTarget: goal.target,
            charityName: onboardingState.selectedCharity?.name
        )
    }

    /// Ruling S-6's goal chain, in ONE place: the goal the member just chose, else their own
    /// durable `OnboardingStore` goal. Task 2 wrote it twice — once here for the panels, once in
    /// `reviewGoal` — and F-16 would have made it three copies, so both now compose through this.
    static func chosenElseStoredGoal(_ chosen: (type: FitnessGoalType, target: Double)?) -> (type: FitnessGoalType?, target: Double) {
        if let chosen { return (chosen.type, chosen.target) }
        return Self.storedGoal()
    }

    private var reviewCells: [TermsCell] {
        let goal = Self.reviewGoal(method: onboardingState.selectedMethod, chosenGoal: flow.chosenGoal)
        return RedesignSessionLoopMapping.reviewCells(
            start: reviewStart ?? Date(),
            durationMinutes: durationMinutes,
            shieldedCount: shieldedCountOverride ?? Self.shieldedCount(),
            method: onboardingState.selectedMethod,
            amount: onboardingState.titheAmount,
            fitnessTarget: goal.target,
            goalType: goal.type,
            destination: DestinationNaming.destination(method: onboardingState.selectedMethod,
                                                       causeName: onboardingState.selectedCharity?.name,
                                                       linkedAccountName: linkedAccountName,
                                                       memberName: memberDestinationName)
        )
    }

    /// The goal the review states (F-20, FD-107, Gap Audit items 1 and 5; ruling S-4).
    ///
    /// The goal the member just chose on the terms step wins. Failing that — a review reached
    /// without passing the terms step, which the `.paths` chooser makes a LIVE route: Future at
    /// the terms step hands nothing forward, then Fitness is picked here — the fallback is the
    /// member's own durable goal in `OnboardingStore`.
    ///
    /// It is NOT the App Group's `fitnessGoalType` / `fitnessGoalTarget`. Those are written by
    /// `ConsequenceRecord.persist` at session START, one step AFTER this screen, so before a
    /// first session they are empty (the "0 goal" of device-pass F-20) and afterwards they hold
    /// the PREVIOUS session's goal. Neither is a statement about THIS session, so the review
    /// does not read them at all.
    ///
    /// Only the Fitness path reads a goal: a chosen goal that a later switch to Future or
    /// Philanthropy made stale never reaches the cell, which states dollars there.
    static func reviewGoal(method: TitheMethod?,
                           chosenGoal: (type: FitnessGoalType, target: Double)?) -> (type: FitnessGoalType?, target: Double) {
        guard method == .wellbeing else { return (nil, 0) }
        return Self.chosenElseStoredGoal(chosenGoal)
    }

    /// The member's own durable Fitness goal — THE GOAL THE SESSION WILL ARM (ruling S-10).
    ///
    /// `CompoundFitnessGoal.fromOnboarding()` is what `SessionService.swift:1788` builds the
    /// session's obligation from one tap after this screen, and it is what the two shipped
    /// siblings of this screen already state (`CommitReviewView.swift:160`,
    /// `CommitPathsView.swift:229`) — primary unit, primary target. So the review composes from
    /// it too, and the three surfaces cannot disagree.
    ///
    /// The earlier version read the raw `OnboardingStore` benchmark key instead and answered
    /// (nil, 0) when it was absent — F-20's "0 goal" — while the factory defaults an absent key
    /// to that unit's POLICY FLOOR (8,000 steps) and applies `FitnessGoalMigration` first. The
    /// review therefore said "no goal" to a member who was one tap from an 8,000-step
    /// obligation. This is a READ of a type declared in the money-path file `ConsequenceRecord`;
    /// nothing in that file, or in `SessionService`, is changed.
    ///
    /// The (nil, 0) branch survives for the one case the factory itself declines: its
    /// `guard target > 0` (`ConsequenceRecord.swift:98`). No policy floor is 0 today
    /// (`FitnessGoalPolicy`, `OnboardingStore.swift:51-59`), so it is unreachable as the policy
    /// stands — and if a floor ever became 0, there would be no goal to state and no string is
    /// minted for saying so.
    static func storedGoal() -> (type: FitnessGoalType?, target: Double) {
        guard let goal = CompoundFitnessGoal.fromOnboarding() else { return (nil, 0) }
        return (goal.primary.type, goal.primary.target)
    }

    /// What the picker saved (the same App Group round-trip the commit decodes).
    static func shieldedCount(defaults: UserDefaults = AppGroup.defaults) -> Int {
        guard let data = defaults.data(forKey: AppGroup.Keys.blockedAppsData),
              let saved = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data) else { return 0 }
        // Step 3, A2 fix round, item 7: the one count S1 states too (web domains are not shielded).
        return BlockedApps.shieldedCount(saved)
    }
}
