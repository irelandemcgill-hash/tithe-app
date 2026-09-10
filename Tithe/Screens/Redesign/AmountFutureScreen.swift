import SwiftUI

// MARK: - AmountFutureScreen / AmountCauseScreen
//
// Redesign Phase 3 (`_claude_code/screens/03-branches.md`: `amountFuture`, `amountCause`).
// Router-only visuals — see the phase report for the boundary trace (identical reasoning to
// every other Phase 1-2 screen's own header note, not repeated per file): the app's REAL amount
// picker is `Tithe/Screens/Screen9_Amount.swift`; these screens do not touch its state,
// persistence, or the shipped amount-policy files at all.
//
// GROUND TRUTH: `Tithe Prototype.dc.html`'s `case 'amountFuture': case 'amountCause':` (one
// shared case — "identical to amountFuture in every respect," `03-branches.md`'s own words,
// confirmed by reading the switch statement: both fall into the SAME return block). `gutter:
// '24px'`, `back: true`, headline/sub/amount fixture verbatim below. `centeredFlow` (line 748)
// includes both node ids — `contentTop: 142px`, `headAlign: 'center'`, sub measure 28ch — a
// screen-shape divergence from `AppSelectionScreen`'s own left-aligned head that a paraphrase
// summary alone would have missed; read the markup, not just `00-SHELL.md`'s prose.
struct AmountFutureScreen: View {
    let initialValue: Double
    var primaryAction: (Double) -> Void = { _ in }
    var backAction: () -> Void = {}

    var body: some View {
        AmountPickerScreen(
            headline: Copy.headline,
            sub: Copy.sub,
            caption: Copy.caption,
            min: RedesignAmountPolicy.titheBounds.min, max: RedesignAmountPolicy.titheBounds.max, step: 5,
            initialValue: initialValue,
            valueFormat: { "$\(Int($0))" },
            minLabel: "$10", maxLabel: "$200",
            cta: Copy.cta,
            primaryAction: primaryAction,
            backAction: backAction
        )
    }

    private enum Copy {
        static let headline = "Set your Tithe."
        // Embedded `\n` at the reference's own observed break (`reference/amountFuture.png`,
        // pixel-cropped and read directly) — SwiftUI's greedy `Text` wrap does not reproduce
        // Chromium's `text-wrap:pretty` line breaks (same divergence class
        // `batch1-residual-diagnosis.md` Part 2 already diagnosed and fixed this way for
        // `problem`/`manifesto` beat 1). MEASURED CORRECTION: iteration 1 of this screen's own
        // loop first shipped a guessed `28ch ≈ 7.2pt/char` max-width cap (201pt) that wrapped
        // this string to 5 short lines against the reference's 2 — wrong estimate, not a wrong
        // mechanism; replaced with the reference's actual observed break.
        static let sub = "What is this time worth to you? Choose\nthe amount that moves if you end early."
        static let caption = "each time you reclaim"
        static let cta = "Continue"
    }
}

struct AmountCauseScreen: View {
    let initialValue: Double
    var primaryAction: (Double) -> Void = { _ in }
    var backAction: () -> Void = {}

    var body: some View {
        // "Identical to amountFuture in every respect (same headline, sub, range, step,
        // caption). The difference is downstream: the destination is a cause" — so this call
        // site reuses `AmountFutureScreen.Copy` byte-for-byte rather than a second copy of the
        // same four strings (the "downstream" difference — consequence line reading "given by
        // you" — belongs to a LATER screen this phase does not build, not to this one).
        AmountPickerScreen(
            headline: "Set your Tithe.",
            sub: "What is this time worth to you? Choose\nthe amount that moves if you end early.",
            caption: "each time you reclaim",
            min: RedesignAmountPolicy.titheBounds.min, max: RedesignAmountPolicy.titheBounds.max, step: 5,
            initialValue: initialValue,
            valueFormat: { "$\(Int($0))" },
            minLabel: "$10", maxLabel: "$200",
            cta: "Continue",
            primaryAction: primaryAction,
            backAction: backAction
        )
    }
}

// MARK: - AmountPickerScreen (shared core)
//
// `00-SHELL.md`'s `amount` content block inside the shared shell, `contentTop: .centered`,
// `gutter: .dense`, head CENTERED (see the type doc comment above). The CTA is IN-FLOW at the
// end of the content column, NOT a separate bottom-pinned overlay (`AppSelectionScreen.
// bottomCTA`'s own pattern) — that overlay shape only works when content doesn't itself flex to
// fill the region; `TitheAmountBlock`'s `flex:1` here needs to know the CTA's own height is
// already spoken for, or it overflows behind it. See `LinkChooseScreen`'s own header note for
// the same measured correction (weighted blocks hit the identical bug first).
private struct AmountPickerScreen: View {
    let headline: String
    let sub: String
    let caption: String
    let min: Double
    let max: Double
    let step: Double
    let initialValue: Double
    let valueFormat: (Double) -> String
    let minLabel: String
    let maxLabel: String
    let cta: String
    var primaryAction: (Double) -> Void = { _ in }
    var backAction: () -> Void = {}

    @State private var value: Double

    init(
        headline: String, sub: String, caption: String,
        min: Double, max: Double, step: Double, initialValue: Double,
        valueFormat: @escaping (Double) -> String, minLabel: String, maxLabel: String,
        cta: String,
        primaryAction: @escaping (Double) -> Void = { _ in },
        backAction: @escaping () -> Void = {}
    ) {
        self.headline = headline
        self.sub = sub
        self.caption = caption
        self.min = min
        self.max = max
        self.step = step
        self.initialValue = initialValue
        self.valueFormat = valueFormat
        self.minLabel = minLabel
        self.maxLabel = maxLabel
        self.cta = cta
        self.primaryAction = primaryAction
        self.backAction = backAction
        _value = State(initialValue: initialValue)
    }

    var body: some View {
        ZStack(alignment: .top) {
            TitheGroundScreen(ground: .dark, contentTop: .centered, gutter: .dense, justify: .top) {
                VStack(spacing: 0) {
                    head
                    // `Tithe Prototype.dc.html:276`: the `amount` block's own wrapper is
                    // `flex:1, min-height:0, justify-content:center` — it fills the space
                    // between the head and the CTA (a normal in-flow sibling, not an overlay)
                    // and centers its content within it.
                    TitheAmountBlock(
                        value: valueFormat(value), caption: caption,
                        min: min, max: max, step: step, currentValue: $value,
                        minLabel: minLabel, maxLabel: maxLabel
                    )
                    .frame(maxHeight: .infinity)
                    TithePillButton(cta) { primaryAction(value) }
                        .padding(.top, Metrics.ctaPadTop) // 00-SHELL CTA block "padding-top: 20"
                }
            }
            TitheOnboardingSpineChrome(index: nil, backAction: backAction)
        }
    }

    private var head: some View {
        VStack(spacing: Metrics.headGap) {
            Text(headline)
                .font(TitheTypography.headlineBold)
                .tracking(TitheTypography.RedesignTracking.headlineBold)
                .multilineTextAlignment(.center)
                .foregroundStyle(TitheColors.creamInk)
                .titheLineBox(.headlineBold)
            Text(sub)
                .font(TitheTypography.subLarge)
                .tracking(TitheTypography.RedesignTracking.subLarge)
                .multilineTextAlignment(.center)
                .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.soft))
                .titheLineBox(.subLarge)
                // `Tithe Prototype.dc.html:869` gives the sub a measure: `subMeasure: stmt ?
                // '30ch' : (centeredFlow ? '28ch' : '33ch')`. `amountFuture`/`amountCause`
                // carry `amount` so `stmt` is false, and BOTH are in `:748`'s `centeredFlow`
                // array — the one branch that is narrower than the column, so this measure
                // actually binds.
                .frame(maxWidth: TitheSubMeasure.centered.points, alignment: .center)
        }
        .frame(maxWidth: .infinity)
        .padding(.bottom, Metrics.gap) // screen-level content gap before the amount block
    }

    private enum Metrics {
        static let gap: CGFloat = 28 // row override not given — 00-SHELL default non-statement gap
        static let headGap: CGFloat = 11 // 00-SHELL default non-statement head gap
        static let ctaPadTop: CGFloat = 20 // 00-SHELL CTA block "padding-top: 20"
    }
}

// `#Preview` is NOT implicitly DEBUG-only — it expands in Release too, so a preview
// that names the `#if DEBUG` `ScreenFixtures` breaks the Release build exactly the way
// a property default did. The previews stay fixture-driven; the fence is what keeps
// them out of Release (integration plan Part 1, Task 1).
#if DEBUG
#Preview("amountFuture") {
    AmountFutureScreen(initialValue: ScreenFixtures.redesignAmountInitialValue)
}

#Preview("amountCause") {
    AmountCauseScreen(initialValue: ScreenFixtures.redesignAmountInitialValue)
}
#endif
