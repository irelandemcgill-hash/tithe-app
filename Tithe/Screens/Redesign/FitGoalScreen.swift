import SwiftUI

// MARK: - FitGoalScreen
//
// Redesign Phase 3 (`_claude_code/screens/03-branches.md`: `fitGoal`). Router-only — the app's
// real Fitness configuration is `Tithe/Screens/Screen11_FitnessConfig.swift`; untouched here.
//
// GROUND TRUTH: `Tithe Prototype.dc.html`'s `case 'fitGoal'`: `gutter: '24px', gap: '22px',
// headline: 'How do you want it measured?'`, `choiceList(['steps','calories','minutes',
// 'workouts'], 'unit', true, ['Steps','Calories','Minutes','Workouts'])` — `single=true`, hence
// `TitheSingleChoiceList`, not `TitheChoiceList`. Reference (`reference/fitGoal.png`) shows
// "Steps" pre-selected — `s.unit` defaults to `'steps'`, matching `ScreenFixtures.
// fitnessStepTargetLabel`'s own "1,500 steps" fixture (same unit, verified consistent).
// "Fitness never shows a dollar value" — confirmed: nothing on this screen touches
// `TitheAmountBlock`/`amountFigure`/any currency glyph.
struct FitGoalScreen: View {
    var initialSelection: RedesignFitnessUnit? = .steps
    var primaryAction: (RedesignFitnessUnit?) -> Void = { _ in }
    var backAction: () -> Void = {}

    @State private var selection: RedesignFitnessUnit?

    init(
        initialSelection: RedesignFitnessUnit? = .steps,
        primaryAction: @escaping (RedesignFitnessUnit?) -> Void = { _ in },
        backAction: @escaping () -> Void = {}
    ) {
        self.initialSelection = initialSelection
        self.primaryAction = primaryAction
        self.backAction = backAction
        _selection = State(initialValue: initialSelection)
    }

    var body: some View {
        ZStack(alignment: .top) {
            TitheGroundScreen(ground: .dark, contentTop: .standard, gutter: .dense, justify: .top) {
                VStack(alignment: .leading, spacing: Metrics.gap) {
                    Text(Copy.headline)
                        .font(TitheTypography.headlineBold)
                        .tracking(TitheTypography.RedesignTracking.headlineBold)
                        .foregroundStyle(TitheColors.creamInk)
                        .titheLineBox(.headlineBold)
                    TitheSingleChoiceList(
                        options: RedesignFitnessUnit.allCases.map(\.label),
                        selection: Binding(
                            get: { selection?.label },
                            set: { newLabel in
                                selection = RedesignFitnessUnit.allCases.first { $0.label == newLabel }
                            }
                        )
                    )
                }
            }
            TitheOnboardingSpineChrome(index: nil, backAction: backAction)
            bottomCTA
        }
    }

    private var bottomCTA: some View {
        TithePillButton(Copy.cta, enabled: selection != nil) { primaryAction(selection) }
            .padding(.horizontal, TitheGroundScreen<EmptyView>.Metrics.gutterValue(for: .dense))
            .padding(.bottom, TitheSpacing.contentBottom)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            .ignoresSafeArea()
    }

    private enum Copy {
        static let headline = "How do you want it measured?"
        static let cta = "Continue"
    }

    private enum Metrics {
        static let gap: CGFloat = 22 // row override
    }
}

#Preview("fitGoal") {
    FitGoalScreen()
}
