import SwiftUI
import FamilyControls

// MARK: - SetupFlowModel (the three-step container's state, spec §5)
//
// A pure, `ObservableObject` step model — no view, no dependency on
// `SetupFlowView` — so `CoreLoopControlsTests` can drive the
// setup→paths→review chain (and its reverse) directly, the same posture
// every other core-loop gate model in `CoreLoopControls.swift` holds
// (`SlideCommitModel`, `HoldConfirmModel`, `DialModel`, `StakeSliderModel`).
// Lives in this file rather than that one because it is specific to THIS
// container, not a shared control other screens will also consume.
final class SetupFlowModel: ObservableObject {

    enum Step {
        case setup, paths, review
    }

    @Published private(set) var step: Step = .setup

    /// The fitness goal the member chose on the terms step, handed forward by
    /// `SessionSetupView.onGoalChosen` when they continue (F-20, FD-107).
    ///
    /// The review used to read the goal from the App Group's `fitnessGoal*` keys,
    /// which `ConsequenceRecord.persist` writes at session START — one step LATER
    /// than the review. So a first Fitness session's review read a nil type and a
    /// 0 target and said "0 goal" (build-29 device pass), and a later one named the
    /// PREVIOUS session's goal. The writer is correct and untouched; this is the
    /// review's own source, live from the step where the choice is actually made.
    @Published var chosenGoal: (type: FitnessGoalType, target: Double)?

    /// Moves one step forward. A no-op at `.review` — the last step has no
    /// further forward state to walk into.
    func advance() {
        switch step {
        case .setup: step = .paths
        case .paths: step = .review
        case .review: break
        }
    }

    /// Step 3, Task 6 (Q4): the redesign flow reaches the paths chooser only from S1's destination
    /// line, so its chain runs terms to review and back without `.paths`. The shipped
    /// `SetupFlowView` keeps `advance()` / `goBack()`.
    func advanceSkippingPaths() {
        step = step == .setup ? .review : step
    }

    func goBackSkippingPaths() {
        switch step {
        case .review, .paths: step = .setup
        case .setup: break
        }
    }

    /// Moves one step backward. A no-op at `.setup` — the first step carries
    /// no back affordance (spec §5's "quiet back chevron" applies to paths
    /// and review only).
    func goBack() {
        switch step {
        case .setup: break
        case .paths: step = .setup
        case .review: step = .paths
        }
    }
}

// MARK: - SetupFlowView (three-step container, spec §5)
//
// Replaces the setup cover's content (`HomeView`'s `setupCover`, previously
// `SessionSetupView()` directly): sessionSetup → commitPaths → commitReview
// present as one flow, per spec §5 ("sessionSetup/commitPaths/commitReview
// present from HomeView's existing setup cover as one three-step flow view").
//
// CONTROLLER RULING A (recorded on `SessionSetupView`): the session no longer
// starts from the setup step's own CTA — it advances to commitPaths instead
// (`SessionSetupView(onContinue:)` is injected here), and the ACTUAL
// `sessionService.startSession(durationMinutes:activitySelection:)` call
// moves to commitReview's `SlideToCommit`. Both values it needs are read back
// from the SAME durable stores `SessionSetupView` itself reads on appear
// (`SessionPreferencesStore` / `AppGroup.Keys.blockedAppsData`) rather than
// carried in memory across steps — `SessionSetupView.beginSession()` already
// persists the duration unconditionally (before consulting `onContinue`) and
// `activitySelection` is written to the App Group on every change
// (`.onChange(of: activitySelection)`), so both are already durable by the
// time this container advances past setup. This is the exact service-call
// contract the old CTA used, at a new call site — not a new contract.
struct SetupFlowView: View {

    @EnvironmentObject var sessionService: SessionService
    @EnvironmentObject var onboardingState: OnboardingState
    @EnvironmentObject var focusAuthService: FocusAuthorizationService
    @EnvironmentObject var healthKitService: HealthKitService
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @StateObject private var flow = SetupFlowModel()

    /// C1 (controller ruling, fix round 1). The same shipped Health step `SessionSetupView`
    /// raises, reached from Review's own commit instead — see `attemptCommit()` for why this
    /// second gate exists.
    @State private var healthGateShown = false
    @State private var healthGateState = PermissionsScreenState(step: .health, includesHealth: true)
    /// G1/G2 (fix round 3) — see `SessionSetupView.healthGateEpoch` for the full reasoning.
    @State private var healthGateEpoch = 0

    /// U-6 (UX audit 2026-09-20). FD-103's picker, opened from THIS gate too: the terms step's
    /// own `SessionSetupView` owns its picker state locally, which is gone by the time Review
    /// is on screen, so this container carries its own — same shape, same persisted key
    /// (`AppGroup.Keys.blockedAppsData`) `SessionSetupView.hasPersistedApps` reads back.
    @State private var isPickerPresented = false
    @State private var activitySelection = FamilyActivitySelection()

    var body: some View {
        ZStack {
            switch flow.step {
            case .setup:
                SessionSetupView(onContinue: { flow.advance() })
                    .transition(stepTransition)
            case .paths:
                CommitPathsView(onBack: { flow.goBack() }, onContinue: { flow.advance() })
                    .transition(stepTransition)
            case .review:
                CommitReviewView(onBack: { flow.goBack() }, onCommit: commitAndStartSession)
                    .transition(stepTransition)
            }
        }
        .animation(TitheAnimation.motion(TitheAnimation.standard, reduceMotion: reduceMotion), value: flow.step)
        // G3 (fix round 3): see the redesign arm's own note — `.onAppear` does not re-fire on
        // scene reactivation, so a member who backgrounds the app mid-flow and revokes Health in
        // Settings would otherwise carry the appear-time verdict all the way to commit.
        .task(id: flow.step) { _ = await healthKitService.reverifyReadAccess() }
        // C1, the whole of the fix's surface here. NOT a new screen: the same shipped Health
        // step `SessionSetupView` raises, presented from this container's own commit instead.
        .fullScreenCover(isPresented: $healthGateShown) {
            PermissionsScreen(state: healthGateState,
                primaryAction: { Task { await requestHealthThenCommit() } },
                secondaryAction: { dismissHealthGate() },
                backAction: { dismissHealthGate() }
            )
            .titheTypeCeiling()
        }
        // U-6 (UX audit 2026-09-20). FD-103's picker, at the review step's own gate.
        .familyActivityPicker(isPresented: $isPickerPresented, selection: $activitySelection)
        .onChange(of: activitySelection) { _, newSelection in
            if let encoded = try? JSONEncoder().encode(newSelection) {
                AppGroup.defaults.set(encoded, forKey: AppGroup.Keys.blockedAppsData)
            }
        }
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

    /// The step transition — a quiet cross-fade, honoring Reduce Motion, the
    /// same "existing cover-transition conventions" posture
    /// `PermissionsSequenceView`'s own step rise uses (opacity-only under
    /// Reduce Motion; a combined offset+opacity otherwise). No horizontal
    /// slide: `SlideToCommit` (commitReview) claims horizontal drag with a
    /// high-priority gesture, and stacking a horizontal step transition under
    /// it would fight that same axis (spec §5's gesture note).
    private var stepTransition: AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(
                insertion: .opacity.combined(with: .offset(y: 12)),
                removal: .opacity
            )
    }

    /// Reconstructs the setup step's two session-start inputs from the SAME
    /// durable sources `SessionSetupView.loadStateOnAppear()` reads, then
    /// makes the EXACT call `SessionSetupView.beginSession()`'s default path
    /// used to make (`sessionService.startSession(durationMinutes:
    /// activitySelection:)` + dismiss).
    private func commitAndStartSession() {
        attemptCommit()
    }

    /// C1 (controller ruling, fix round 1): the SECOND of the gate's two call sites — see
    /// `RedesignSetupFlow.attemptCommit()` for the shared reasoning (the method can change on
    /// the `.paths` step, between the terms-screen gate and here).
    private func attemptCommit() {
        switch SessionSetupView.startTapActionFromPersistedState(
            focusAuthService: focusAuthService, onboardingState: onboardingState, healthKitService: healthKitService
        ) {
        case .begin:
            Self.commitAndStartSession(sessionService: sessionService)
            dismiss()
        case .connectHealth:
            healthGateShown = true
        case .screenTimeGate:
            // F3 (fix round 2): see the redesign arm's own note — not actually unreachable.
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

    /// One request, then the service's own fact — re-enters `attemptCommit()` on a grant rather
    /// than duplicating its body.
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

    /// Part 2 plan 5 (G6): the same two reads and the same call, reachable by the redesign
    /// setup flow under `REDESIGN_ENABLED` without a second copy of the body.
    ///
    /// Step 3, Task 5 (Q5): returns `startSession`'s own answer, which this body discarded, so the
    /// redesign review can keep its cover up and say why a start was refused. Discardable, so the
    /// shipped caller (`commitAndStartSession()` below) is unchanged.
    @discardableResult
    static func commitAndStartSession(sessionService: SessionService) -> Bool {
        // Register section T addendum 55, backstop: routing (mustChoosePathFirst) is the primary gate.
        guard LaunchAvailability.storedMethodMayStartAnHour() else {
            TitheLog.session.error("Setup commit refused: the stored path is coming soon")
            return false
        }
        let duration = SessionPreferencesStore().loadDuration() ?? sessionService.durationMinutes
        var activitySelection = FamilyActivitySelection()
        if let data = AppGroup.defaults.data(forKey: AppGroup.Keys.blockedAppsData),
           let saved = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data) {
            activitySelection = saved
        }
        return sessionService.startSession(durationMinutes: duration, activitySelection: activitySelection)
    }
}

// MARK: - Preview

#Preview {
    SetupFlowView()
        .environmentObject(SessionService())
        .environmentObject(OnboardingState())
        .environmentObject(FocusAuthorizationService())
        .environmentObject(CalendarService())
        .environmentObject(HealthKitService())
}
