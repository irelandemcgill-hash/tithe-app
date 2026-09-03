import SwiftUI

// MARK: - CharityPickerScreen
//
// Redesign Phase 3 (`_claude_code/screens/03-branches.md`: `charityPicker`). Router-only.
//
// GROUND TRUTH: `Tithe Prototype.dc.html`'s `case 'charityPicker'`: `gutter: '24px', gap:
// '20px', headline: 'Which cause?'`, `choiceList(CAUSES, 'cause', true)` — single-select,
// `TitheSingleChoiceList`. `CAUSES` (line 591) verbatim in `RedesignCause`.
//
// "No cause is preselected, and a Philanthropy path with no cause chosen must not reach the
// paywall — the CTA stays inert until one is picked" (`03-branches.md`'s own acceptance line) —
// enforced here via `enabled: selection != nil`, matching `ForkScreen`'s own precedent
// (`TithePillButton(Copy.cta, enabled: selection != nil)`).
//
// DIVERGENCE (reported, not self-resolved, per the plan's global constraint — "divergences
// REPORTED, never self-resolved"): `reference/charityPicker.png` renders its CTA at the SAME
// full-saturation fill as every other screen's enabled CTA (`RGB(168,200,230)` / `#A8C8E6`,
// pixel-sampled — identical to `amountFuture`'s and `fitGoal`'s own enabled-CTA samples at the
// same coordinate) despite showing NO option selected. Read two ways: either the calibration
// capture's own default state happens to carry an unselected `cause` while the CTA's disabled
// treatment doesn't visibly dim at typical screenshot compression, or the frozen prototype's
// disabled-state styling for this particular button was never actually exercised when the
// reference set was generated. Either way, `03-branches.md`'s WRITTEN acceptance line is an
// explicit behavioral rule, not a description of one screenshot's pixels — this build follows
// the written rule (CTA disabled until a cause is picked) rather than silently matching the
// reference image's ambiguous CTA color on this one point. Expect a same-region residual on
// this screen's diff attributable to this, not a bug; see the phase report.
struct CharityPickerScreen: View {
    var initialSelection: RedesignCause? = nil
    var primaryAction: (RedesignCause?) -> Void = { _ in }
    var backAction: () -> Void = {}

    @State private var selection: RedesignCause?

    init(
        initialSelection: RedesignCause? = nil,
        primaryAction: @escaping (RedesignCause?) -> Void = { _ in },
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
                        options: RedesignCause.allCases.map(\.label),
                        selection: Binding(
                            get: { selection?.label },
                            set: { newLabel in
                                selection = RedesignCause.allCases.first { $0.label == newLabel }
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
        static let headline = "Which cause?"
        static let cta = "Continue"
    }

    private enum Metrics {
        static let gap: CGFloat = 20 // row override
    }
}

#Preview("charityPicker") {
    CharityPickerScreen()
}
