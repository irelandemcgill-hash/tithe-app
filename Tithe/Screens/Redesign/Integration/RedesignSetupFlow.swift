import SwiftUI
import FamilyControls

// MARK: - RedesignSetupFlow
//
// Part 2 plan 5, Task 2 (G1, G2, G4, G5, G6; rulings L1, L3, L4). The content of Home's setup
// cover under `REDESIGN_ENABLED`: the shipped `SessionSetupView` for the terms (it is
// `SetTermsADark.dc.html` made functional: the picker, the CL-9 slider, the calendar card, the
// authorization chain — the router-only `SessionSetupScreen` holds no state and draws no app
// picker, FD-34), then the redesign `CommitPathsScreen` and `CommitReviewScreen`, on the shipped
// `SetupFlowModel`'s linear step chain. Commit makes the one call `SetupFlowView` makes.

struct RedesignSetupFlow: View {

    @EnvironmentObject var sessionService: SessionService
    @EnvironmentObject var onboardingState: OnboardingState
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @StateObject private var flow: SetupFlowModel

    /// DEBUG capture seeds (ruling L12): the picker's tokens cannot be seeded, so the count
    /// is; the review's time range is anchored to the fixture's 20:00 start.
    private let shieldedCountOverride: Int?
    private let reviewStart: Date?

    init(initialStep: Int = 0, shieldedCountOverride: Int? = nil, reviewStart: Date? = nil) {
        let model = SetupFlowModel()
        for _ in 0..<max(0, min(2, initialStep)) { model.advance() }
        _flow = StateObject(wrappedValue: model)
        self.shieldedCountOverride = shieldedCountOverride
        self.reviewStart = reviewStart
    }

    var body: some View {
        ZStack {
            switch flow.step {
            case .setup:
                SessionSetupView(onContinue: { flow.advance() },
                                 onGoalChosen: { flow.chosenGoal = ($0, $1) })
                    .transition(stepTransition)
            case .paths:
                CommitPathsScreen(
                    selected: RedesignPathMapping.path(for: onboardingState.selectedMethod ?? .future),
                    destinations: pathDestinations,
                    backAction: { flow.goBack() },
                    pickAction: { path in
                        // The shipped `CommitPathsView.select`: write the method, haptic, advance.
                        onboardingState.selectedMethod = RedesignPathMapping.method(for: path)
                        TitheHaptics.selection()
                        flow.advance()
                    }
                )
                .transition(stepTransition)
            case .review:
                CommitReviewScreen(
                    cells: reviewCells,
                    headline: RedesignSessionLoopMapping.reviewHeadline(durationMinutes: durationMinutes),
                    backAction: { flow.goBack() },
                    commitAction: {
                        SetupFlowView.commitAndStartSession(sessionService: sessionService)
                        dismiss()
                    }
                )
                .transition(stepTransition)
            }
        }
        .animation(TitheAnimation.motion(TitheAnimation.standard, reduceMotion: reduceMotion), value: flow.step)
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
        let goal: (type: FitnessGoalType?, target: Double)
        if let chosen = flow.chosenGoal { goal = (chosen.type, chosen.target) } else { goal = Self.storedGoal() }
        return RedesignSessionLoopMapping.pathDestinations(
            linkedDestinationName: onboardingState.linkedDestinationAccount?.displayName,
            destinationLabel: onboardingState.destinationType.accountLabel,
            goalType: goal.type,
            goalTarget: goal.target,
            charityName: onboardingState.selectedCharity?.name
        )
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
            goalType: goal.type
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
        if let chosenGoal { return (chosenGoal.type, chosenGoal.target) }
        return Self.storedGoal()
    }

    /// The member's own durable Fitness goal: the primary unit they chose and THAT unit's
    /// benchmark — the same `OnboardingStore` pair `SessionSetupView.currentFitnessTarget(for:)`
    /// reads (`SessionSetupView.swift:182-189`) and `persistStakeSelection` writes (`:608-622`),
    /// through the lane's one unit -> key mapping (`RedesignFitnessFlow.loadBenchmark(from:)`).
    ///
    /// nil type and a 0 target when the member has never set a Fitness goal. That is the only
    /// case that still renders `LedgerNarrative.movementPhrase(goalType: nil, amount: 0)`, and
    /// it is true when it renders: there is no goal to state. No string is minted for it.
    static func storedGoal() -> (type: FitnessGoalType?, target: Double) {
        let store = OnboardingStore()
        let type = store.loadPrimaryGoalType()
        guard let benchmark = RedesignFitnessFlow.loadBenchmark(from: store)(type) else { return (nil, 0) }
        return (type, Double(benchmark))
    }

    /// What the picker saved (the same App Group round-trip the commit decodes).
    static func shieldedCount(defaults: UserDefaults = AppGroup.defaults) -> Int {
        guard let data = defaults.data(forKey: AppGroup.Keys.blockedAppsData),
              let saved = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data) else { return 0 }
        return saved.applicationTokens.count + saved.categoryTokens.count + saved.webDomainTokens.count
    }
}
