import SwiftUI

// MARK: - FitTargetScreen
//
// Redesign Phase 3 (`_claude_code/screens/03-branches.md`: `fitTarget`). Router-only — see
// `FitGoalScreen`'s header note for the boundary trace.
//
// GROUND TRUTH: `Tithe Prototype.dc.html`'s `case 'fitTarget'`: `gutter: '24px', headline: 'How
// much?', sub: 'This is what is carried if you step away early.'`, `amount: { label:
// this.group(s.target), caption: s.unit, pct: Math.round((s.target/5000)*100)+'%', min: '500',
// max: '5,000', down: target-250 (floor 500), up: target+250 (ceil 5000) }`. `centeredFlow`
// includes `fitTarget` (line 748) — centered head, `contentTop: 142px`, same shape as
// `AmountFutureScreen`'s own `AmountPickerScreen` core, reused directly rather than a second
// centered-amount screen scaffold.
//
// Track-fill asymmetry (see `TitheAmountBlock.fillMin`'s own doc comment): the prototype's
// formula is `target/5000`, NOT `(target−500)/4500`; the default `.prototype` fill mode passes
// `fillMin: 0` to preserve that exactly, while the stepper still clamps to `[500, 5000]`.
//
// Part 2 plan 2, Task 3 (G12, G14; ruling B3): `bounds`/`step`/`fillMode` became init
// parameters so the live route (`RedesignFitnessFlow`) can drive this screen off
// `FitnessGoalPolicy`'s founder-ruled band instead of the illustrative 500...5,000/250 numbers,
// while every default stays exactly what it was: the fixture router
// (`DebugScreenRouter.swift:504-506`) and the reference gate are unchanged.
struct FitTargetScreen: View {
    /// `.prototype` (the default) keeps the fixture route's illustrative track-fill formula,
    /// `fillMin: 0`, see the type doc comment above. `.policy` passes `fillMin: bounds
    /// .lowerBound` so the live route's fill reads `(value − floor) / (cap − floor)`, empty at
    /// the floor, per the fitness-dial state matrix (`03-branches.md` §3).
    enum FillMode { case prototype, policy }

    let initialValue: Double
    var unit: RedesignFitnessUnit = .steps
    var bounds: ClosedRange<Double> = Metrics.min...Metrics.max
    var step: Double = Metrics.step
    var fillMode: FillMode = .prototype
    var primaryAction: (Double) -> Void = { _ in }
    var backAction: () -> Void = {}

    @State private var value: Double

    init(
        initialValue: Double,
        unit: RedesignFitnessUnit = .steps,
        bounds: ClosedRange<Double> = Metrics.min...Metrics.max,
        step: Double = Metrics.step,
        fillMode: FillMode = .prototype,
        primaryAction: @escaping (Double) -> Void = { _ in },
        backAction: @escaping () -> Void = {}
    ) {
        self.initialValue = initialValue
        self.unit = unit
        self.bounds = bounds
        self.step = step
        self.fillMode = fillMode
        self.primaryAction = primaryAction
        self.backAction = backAction
        _value = State(initialValue: initialValue)
    }

    // CTA is IN-FLOW at the end of the content column, not a bottom-pinned overlay — see
    // `LinkChooseScreen`'s own header note for why (the `flex:1` amount block needs to know
    // the CTA's own height is already spoken for, or it overflows behind it).
    var body: some View {
        ZStack(alignment: .top) {
            TitheGroundScreen(ground: .dark, contentTop: .centered, gutter: .dense, justify: .top) {
                VStack(spacing: 0) {
                    head
                    TitheAmountBlock(
                        value: RedesignAmountPolicy.grouped(Int(value)), caption: unit.captionLabel,
                        min: bounds.lowerBound, max: bounds.upperBound, step: step, currentValue: $value,
                        minLabel: RedesignAmountPolicy.grouped(Int(bounds.lowerBound)),
                        maxLabel: RedesignAmountPolicy.grouped(Int(bounds.upperBound)),
                        // see the type doc comment: .prototype is target/5000, not (target-500)/4500
                        fillMin: fillMode == .policy ? bounds.lowerBound : 0
                    )
                    .frame(maxHeight: .infinity)
                    TithePillButton(Copy.cta) { primaryAction(value) }
                        .padding(.top, Metrics.ctaPadTop) // 00-SHELL CTA block "padding-top: 20"
                }
            }
            TitheOnboardingSpineChrome(index: nil, backAction: backAction)
        }
    }

    private var head: some View {
        VStack(spacing: Metrics.headGap) {
            Text(Copy.headline)
                .font(TitheTypography.headlineBold)
                .tracking(TitheTypography.RedesignTracking.headlineBold)
                .multilineTextAlignment(.center)
                .foregroundStyle(TitheColors.creamInk)
                .titheLineBox(.headlineBold)
            Text(Copy.sub)
                .font(TitheTypography.subLarge)
                .tracking(TitheTypography.RedesignTracking.subLarge)
                .multilineTextAlignment(.center)
                .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.soft))
                .titheLineBox(.subLarge)
                // `Tithe Prototype.dc.html:869` gives the sub a measure: `subMeasure: stmt ?
                // '30ch' : (centeredFlow ? '28ch' : '33ch')`. `case 'fitTarget'` carries
                // `amount` so `stmt` is false, and `fitTarget` is in `:748`'s `centeredFlow`
                // array.
                .frame(maxWidth: TitheSubMeasure.centered.points, alignment: .center)
        }
        .frame(maxWidth: .infinity)
        .padding(.bottom, Metrics.gap) // screen-level content gap before the amount block
    }

    private enum Copy {
        static let headline = "How much?"
        // Embedded `\n` at the reference's own observed break — see `AmountFutureScreen.Copy.
        // sub`'s doc comment for why (SwiftUI greedy wrap vs `text-wrap:pretty`).
        static let sub = "This is what is carried if you step\naway early."
        static let cta = "Continue"
    }

    private enum Metrics {
        static let gap: CGFloat = 28
        static let headGap: CGFloat = 11
        static let ctaPadTop: CGFloat = 20 // 00-SHELL CTA block "padding-top: 20"
        static let min: Double = 500
        static let max: Double = 5000
        static let step: Double = 250
    }
}

// `#Preview` is NOT implicitly DEBUG-only — it expands in Release too, so a preview
// that names the `#if DEBUG` `ScreenFixtures` breaks the Release build exactly the way
// a property default did. The previews stay fixture-driven; the fence is what keeps
// them out of Release (integration plan Part 1, Task 1).
#if DEBUG
#Preview("fitTarget") {
    FitTargetScreen(initialValue: Double(ScreenFixtures.fitnessStepTarget))
}
#endif
