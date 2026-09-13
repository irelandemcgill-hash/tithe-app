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
                SessionSetupView(onContinue: { flow.advance() })
                    .transition(stepTransition)
            case .paths:
                CommitPathsScreen(
                    selected: RedesignPathMapping.path(for: onboardingState.selectedMethod ?? .future),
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

    private var reviewCells: [TermsCell] {
        let progress = SessionService.fitnessProgressSnapshot(AppGroup.defaults)
        return RedesignSessionLoopMapping.reviewCells(
            start: reviewStart ?? Date(),
            durationMinutes: durationMinutes,
            shieldedCount: shieldedCountOverride ?? Self.shieldedCount(),
            method: onboardingState.selectedMethod,
            amount: onboardingState.titheAmount,
            fitnessTarget: progress.target,
            goalType: FitnessGoalType(rawValue: AppGroup.defaults.string(forKey: AppGroup.Keys.fitnessGoalType) ?? "")
        )
    }

    /// What the picker saved (the same App Group round-trip the commit decodes).
    static func shieldedCount(defaults: UserDefaults = AppGroup.defaults) -> Int {
        guard let data = defaults.data(forKey: AppGroup.Keys.blockedAppsData),
              let saved = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data) else { return 0 }
        return saved.applicationTokens.count + saved.categoryTokens.count + saved.webDomainTokens.count
    }
}
