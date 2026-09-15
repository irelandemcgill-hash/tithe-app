import SwiftUI

// MARK: - Branch content blocks
//
// Redesign Phase 3 (`_claude_code/screens/03-branches.md`) — the three branches: Future
// (`amountFuture`, `linkChoose`, `linkChecking`, `linkConsent`, `linkComplete`), Fitness
// (`fitGoal`, `fitTarget`), Philanthropy (`amountCause`, `charityPicker`). `00-SHELL.md` names
// `amount` and `choices` (weighted blocks) as content-block GRAMMARS shared by this batch's
// screens — not among Task 3's 9 named primitives, same promotion-candidate status as
// `TithePathCell`/`TitheDealCell`/`TitheChoiceList` (Phase 2 batches 1-2). Shared here across
// `AmountFutureScreen`/`AmountCauseScreen`/`FitTargetScreen` (amount) and `LinkChooseScreen`
// (weighted blocks) rather than duplicated, per the coding-style DRY rule.
//
// GROUND TRUTH: `hasAmount` markup, `Tithe Prototype.dc.html:275-295` (not just `00-SHELL.md`'s
// paraphrase, which omits the figure-group's own internal 8pt gap — read the markup directly,
// per the `batch1-residual-diagnosis.md`/`gate-width-diagnosis.md` precedent of never trusting a
// summary over the source it summarizes). Every constant below cites its own markup line.

// MARK: - TitheAmountBlock ("amount" — amountFuture / amountCause / fitTarget)
//
// `Tithe Prototype.dc.html:276`: outer `flex:1, min-height:0, justify:center, gap:34px`. The
// `flex:1` is provided by the CALLER (this view fills whatever vertical space its parent gives
// it and centers within it — matching `amountFuture`'s own "centered-decision" content region);
// this view itself is a plain `VStack(spacing: 34)`, not a self-expanding one, so it composes
// cleanly inside `Spacer(minLength: 0)` brackets at each call site (see `AmountPickerScreen`
// below) rather than baking in its own `Spacer`s.
struct TitheAmountBlock: View {
    /// The figure text — already formatted (`"$25"`, `"1,500"`) by the caller. Digit-grouped
    /// where the caller's value is ≥ 1,000 (`03-branches.md`'s own acceptance line).
    let value: String
    /// Roman 14 caption under the figure (`"each time you reclaim"` / the chosen Fitness unit).
    /// NOT a `TitheMicroLabel` — `Tithe Prototype.dc.html:279` sets no `text-transform` and no
    /// letter-spacing on this line, unlike every other figure caption in the app that goes
    /// through `TitheHeroFigure`'s built-in Futura micro-label. A real, verified type-rung
    /// difference (same class of check `gate-width-diagnosis.md` established: don't reach for
    /// the nearest convenient existing style without reading the markup), so this block does
    /// NOT delegate to `TitheHeroFigure` at all — it renders the figure directly.
    let caption: String
    let min: Double
    let max: Double
    let step: Double
    @Binding var currentValue: Double
    /// `"$10"` / `"500"` — already formatted, digit-grouped where ≥ 1,000.
    let minLabel: String
    let maxLabel: String
    /// The track-fill formula's own lower bound — defaults to `min` (amountFuture/amountCause:
    /// `(value−10)/190`, so fill and clamp share the same floor). `fitTarget` passes `0` here
    /// while `min` stays `500` for the STEPPER's clamp — `Tithe Prototype.dc.html:1227`'s own
    /// formula is `target/5000`, not `(target−500)/4500`, a deliberate asymmetry between the
    /// clamp floor and the fill floor that this parameter exists to reproduce exactly (see
    /// `FitTargetScreen`'s own call site comment). NOT the same value as `min` in that one case.
    var fillMin: Double? = nil

    var body: some View {
        VStack(spacing: Metrics.outerGap) {
            VStack(spacing: Metrics.figureGap) {
                Text(value)
                    .font(TitheTypography.amountFigure)
                    .tracking(TitheTypography.RedesignTracking.amountFigure)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                    .foregroundStyle(TitheColors.creamInk)
                    .titheLineBox(.amountFigure)
                Text(caption)
                    .font(TitheTypography.subtitleSmall) // Roman 14, line 1.4 — see doc comment
                    .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.faint))
                    .titheLineBox(.subtitleSmall)
            }

            VStack(spacing: Metrics.trackGap) {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(TitheColors.creamInk.opacity(TitheOpacity.hairline))
                            .frame(height: Metrics.trackHeight)
                        Capsule()
                            .fill(TitheColors.skye)
                            .frame(width: geo.size.width * fillFraction, height: Metrics.trackHeight)
                    }
                }
                .frame(height: Metrics.trackHeight)
                HStack {
                    Text(minLabel)
                    Spacer()
                    Text(maxLabel)
                }
                .font(TitheTypography.subtitleSmall)
                .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.faint))
                .titheLineBox(.subtitleSmall)
            }

            HStack(spacing: Metrics.stepperGap) {
                TitheAmountStepper(glyph: "minus", accessibilityLabel: "Less") { adjust(by: -step) }
                TitheAmountStepper(glyph: "plus", accessibilityLabel: "More") { adjust(by: step) }
            }
        }
    }

    /// Fix plan A, Task 1 (A2, ruling A-3 — the dials). The shipped `StakeDial` ticks on a VALUE
    /// CHANGE, not on a touch (`Screen9_Amount.swift:90-95`: `if newValue % 5 == 0 && newValue !=
    /// lastTickValue { TitheHaptics.tap() }`), and this block is the redesign's amount and
    /// fitness dial (`amountFuture`, `amountCause`, `fitTarget`). So the guard is load-bearing,
    /// not defensive: at the clamp's floor and ceiling the figure does not move and nothing is
    /// felt. A press that changes nothing must not answer as though it did. `.tap` is the soft
    /// acknowledgement rung — a stepper press is a nudge, not a commitment.
    private func adjust(by delta: Double) {
        let next = RedesignAmountPolicy.clamped(currentValue + delta, min: min, max: max)
        guard next != currentValue else { return }
        currentValue = next
        TitheHaptics.tap()
    }

    /// "Track fill = (value − 10) / 190" (amountFuture/amountCause) or "value / 5000"
    /// (fitTarget) — both are the SAME `(value − min) / (max − min)` formula; fitTarget's own
    /// min happens to be nonzero (500) in the prototype's prose but its own case literally
    /// divides by 5000 alone (`Tithe Prototype.dc.html:1227`: `Math.round((s.target/5000)*100)`,
    /// not `(s.target-500)/4500`) — a real, DELIBERATE asymmetry between the two screens'
    /// formulas, not a copy-paste of one into the other. `RedesignAmountPolicy.fillFraction` names
    /// both call shapes explicitly (§ below) rather than this view silently picking one.
    private var fillFraction: CGFloat {
        CGFloat(RedesignAmountPolicy.fillFraction(value: currentValue, min: fillMin ?? min, max: max))
    }

    enum Metrics {
        static let outerGap: CGFloat = 34 // "gap:34px", Tithe Prototype.dc.html:276
        static let figureGap: CGFloat = 8 // Tithe Prototype.dc.html:277 gap:8px — NOT 00-SHELL's rounded "gap 10"
        static let trackGap: CGFloat = 12 // Tithe Prototype.dc.html:281 gap:12px
        static let trackHeight: CGFloat = 3
        static let stepperGap: CGFloat = 12 // Tithe Prototype.dc.html:290 gap:12px
    }
}

// MARK: - TitheAmountStepper
//
// The 52pt OUTLINE stepper — `02-TOKENS.md §4`'s "two sanctioned exceptions": amount steppers
// are 52pt outline buttons, not the 58pt filled `TithePillButton` pill. A separate primitive-
// adjacent view (not a `TithePillButton` style variant) because the shape contract differs:
// `TithePillButton.Metrics.height` is hardwired to `TitheLayout.ctaHeight` (58) with no escape
// hatch, and this button's content is a single centered glyph, not a text label.
struct TitheAmountStepper: View {
    let glyph: String
    let accessibilityLabel: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: glyph)
                .font(.system(size: Metrics.glyphSize, weight: .regular))
                .foregroundStyle(TitheColors.creamInk)
                .frame(maxWidth: .infinity)
                .frame(height: Metrics.height)
                .overlay(
                    Capsule().stroke(TitheColors.creamInk.opacity(TitheOpacity.hairlineStrong), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityLabel)
    }

    enum Metrics {
        static let height: CGFloat = TitheLayout.stepperHeight // 52
        static let glyphSize: CGFloat = 22
    }
}

// MARK: - RedesignAmountPolicy
//
// Pure, renderer-independent stepper/track arithmetic — pinnable without instantiating a view,
// per house test convention (mirrors `TithePillButton.Metrics`, `AuditEcho`). Named mutant
// target (per this phase's dispatch: "stepper bounds"): flipping `clamped`'s `Swift.min`/
// `Swift.max` order, or `fillFraction`'s subtraction, changes observable output.
//
// Plan 2, Task 2 (G3, ruling B1): this was a SECOND clamp beside `TitheAmountPolicy.clamp`
// (`OnboardingStore.swift`) — the one clamp `ConsequenceService.trigger` reads. `clamped` below
// is now a call-through to it for the tithe amount's own bounds (`titheBounds`), so one clamp
// exists; `fitTarget`'s bounds (500...5000) are a different range with no shared policy type of
// their own, so they keep the local arithmetic.
enum RedesignAmountPolicy {
    /// The tithe amount's own range — sourced from `TitheAmountPolicy`, the ONE place `floor`/
    /// `cap` are defined (`OnboardingStore.swift`), not a second pair of numbers.
    /// `AmountFutureScreen`/`AmountCauseScreen` read this instead of writing `10`/`200` literals.
    static var titheBounds: (min: Double, max: Double) {
        (TitheAmountPolicy.floor, TitheAmountPolicy.cap)
    }

    /// Clamp a stepped value into `[min, max]` — shared by every amount/target stepper in this
    /// batch (`amountFuture`/`amountCause`: 10...200 step 5; `fitTarget`: 500...5000 step 250).
    /// When `min`/`max` are exactly the tithe amount's own bounds, this calls through to
    /// `TitheAmountPolicy.clamp` — the same clamp the onboarding dial's VoiceOver adjust,
    /// `OnboardingStore`'s save/load, and the schedule editor's typed field all share — rather
    /// than re-deriving the same arithmetic a second time. Any other bounds (`fitTarget`'s
    /// 500...5000) keep the plain arithmetic; there is no shared policy type for those yet.
    static func clamped(_ value: Double, min: Double, max: Double) -> Double {
        if min == TitheAmountPolicy.floor, max == TitheAmountPolicy.cap {
            return TitheAmountPolicy.clamp(value)
        }
        return Swift.min(max, Swift.max(min, value))
    }

    /// `(value − min) / (max − min)`, clamped to `[0, 1]`. Matches BOTH prototype formulas
    /// (`(stake−10)/190` and `target/5000`) because `fitTarget`'s own `min` parameter here is
    /// passed as `0`, not `500` — see `FitTargetScreen`'s own call site comment for why.
    static func fillFraction(value: Double, min: Double, max: Double) -> Double {
        guard max > min else { return 0 }
        return Swift.min(1, Swift.max(0, (value - min) / (max - min)))
    }

    /// "Digit grouping on every number ≥ 1,000" (`03-branches.md`'s section acceptance line).
    /// `fitTarget`'s figure (500...5,000) and its own min/max labels are the only values in
    /// this batch that ever cross the threshold — `amountFuture`/`amountCause` top out at
    /// $200, so this is exercised by `fitTarget` alone, but lives here (not screen-local) so a
    /// future screen needing the same grouping does not re-derive it.
    static func grouped(_ value: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        return formatter.string(from: NSNumber(value: value)) ?? String(value)
    }
}

// MARK: - TitheWeightedChoiceBlock ("choices" — weighted blocks — linkChoose's Savings/Investments)
//
// `00-SHELL.md`: "used only when there are ≤3 options and every one has a line. VStack gap 10,
// each block flex:1, padding 20, radius 18. Selected: skye fill, espressoDeep ink, line
// rgba(30,21,21,0.72). Unselected: cellFill, ink, line inkFaint. 24pt line icon above. Name Bold
// 22, line 1.24, −0.02em. Line Roman 16, 1.45." `linkChoose`'s own gap override is 22
// (`Tithe Prototype.dc.html`'s `case 'linkChoose'`: `gap: '22px'` — that is the SCREEN-level
// content gap between head/block/CTA, not this block's own inter-cell gap, which stays the
// shell default 10 since `03-branches.md` names no override for it).
struct TitheWeightedChoiceOption: Identifiable {
    let id: String
    let name: String
    let line: String
    let systemImage: String
}

struct TitheWeightedChoiceBlock: View {
    let options: [TitheWeightedChoiceOption]
    @Binding var selection: String?

    // `Tithe Prototype.dc.html:173`: the wrapping list is `flex:1, min-height:0` (fills ALL
    // remaining content-region height), and EACH cell (`:175`) is itself `flex:1, min-height:0,
    // justify-content:center` — the cells split that space evenly and vertically CENTER their
    // own icon+name+line group inside their own share, rather than hugging their intrinsic
    // content height at the top. MEASURED CORRECTION: iteration 1 shipped a non-expanding
    // VStack (cells sized to content only), leaving a large empty gap between the compact
    // cells and the CTA — visibly wrong against the reference, not a close call.
    var body: some View {
        VStack(spacing: Metrics.gap) {
            ForEach(options) { option in
                cell(option)
            }
        }
        .frame(maxHeight: .infinity)
    }

    @ViewBuilder
    private func cell(_ option: TitheWeightedChoiceOption) -> some View {
        let isSelected = selection == option.id
        Button {
            selection = option.id
        } label: {
            VStack(spacing: 0) {
                Spacer(minLength: 0)
                VStack(alignment: .leading, spacing: 0) {
                    Image(systemName: option.systemImage)
                        .font(.system(size: Metrics.iconSize, weight: .regular))
                        .foregroundStyle(isSelected ? TitheColors.espressoDeep : TitheColors.creamInk)
                        .padding(.bottom, Metrics.iconToNameGap)
                    Text(option.name)
                        .font(TitheTypography.blockTitle) // Bold 22
                        .tracking(TitheTypography.RedesignTracking.blockTitle)
                        .foregroundStyle(isSelected ? TitheColors.espressoDeep : TitheColors.creamInk)
                        .titheLineBox(.blockTitle)
                    Text(option.line)
                        .font(TitheTypography.bodySmall) // Roman 16
                        .foregroundStyle(lineColor(isSelected: isSelected))
                        .titheLineBox(.bodySmall)
                        .padding(.top, Metrics.nameToLineGap)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Spacer(minLength: 0)
            }
            .padding(Metrics.padding)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(isSelected ? TitheColors.skye : TitheColors.creamInk.opacity(TitheOpacity.cellFill))
            .clipShape(RoundedRectangle(cornerRadius: Metrics.radius))
        }
        .buttonStyle(.plain)
        .frame(maxHeight: .infinity)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }

    private func lineColor(isSelected: Bool) -> Color {
        isSelected
            ? TitheColors.inkLightMode.opacity(Metrics.selectedLineOpacity)
            : TitheColors.creamInk.opacity(TitheOpacity.faint)
    }

    enum Metrics {
        static let gap: CGFloat = 10
        static let padding: CGFloat = 20
        static let radius: CGFloat = TitheRadius.block // 18
        static let iconSize: CGFloat = 24
        static let iconToNameGap: CGFloat = 12
        static let nameToLineGap: CGFloat = 6
        /// `rgba(30,21,21,0.72)` — new value, not on the central ladder (nearest named rungs
        /// `.softLight` 0.70 / `.faintLight` 0.68, neither matches); ships as the measured
        /// literal, same reasoning `TithePathCell.Metrics.selectedLineOpacity` already used.
        static let selectedLineOpacity: Double = 0.72
    }
}

// MARK: - RedesignLinkDestination (linkChoose options)

enum RedesignLinkDestination: String, CaseIterable {
    /// Order pinned — `03-branches.md`'s `linkChoose` row: Savings, Investments.
    case savings, investments

    var option: TitheWeightedChoiceOption {
        switch self {
        case .savings:
            return .init(id: rawValue, name: "Savings", line: "An account you already hold.", systemImage: "building.columns")
        case .investments:
            return .init(id: rawValue, name: "Investments", line: "A brokerage account in your name.", systemImage: "arrow.up.right")
        }
    }
}

// MARK: - RedesignFitnessUnit (fitGoal options)

enum RedesignFitnessUnit: String, CaseIterable {
    /// Order pinned — `03-branches.md`'s `fitGoal` row: Steps, Calories, Minutes, Workouts.
    /// Stored lowercase (`03-branches.md`: "Options: Steps · Calories · Minutes · Workouts
    /// (stored lowercase)") — `rawValue` IS the stored/lowercase form; `label` is the
    /// display/title-case form the hairline list shows.
    case steps, calories, minutes, workouts

    var label: String {
        switch self {
        case .steps: return "Steps"
        case .calories: return "Calories"
        case .minutes: return "Minutes"
        case .workouts: return "Workouts"
        }
    }

    /// `fitTarget`'s figure caption — the unit name, lowercase, singular-as-plural-noun
    /// (`"steps"`, matching `03-branches.md`'s own worked example, "Caption is the chosen
    /// unit (e.g. 'steps')").
    var captionLabel: String { rawValue }
}

// MARK: - RedesignCause (charityPicker options)

enum RedesignCause: String, CaseIterable, Identifiable {
    /// Order pinned — `03-branches.md`'s `charityPicker` row, matching `CAUSES` verbatim
    /// (`Tithe Prototype.dc.html:591`): American Red Cross, Doctors Without Borders, World
    /// Central Kitchen, charity: water, Feeding America.
    case americanRedCross, doctorsWithoutBorders, worldCentralKitchen, charityWater, feedingAmerica

    var id: String { rawValue }

    var label: String {
        switch self {
        case .americanRedCross: return "American Red Cross"
        case .doctorsWithoutBorders: return "Doctors Without Borders"
        case .worldCentralKitchen: return "World Central Kitchen"
        case .charityWater: return "charity: water"
        case .feedingAmerica: return "Feeding America"
        }
    }

    /// Part 2 plan 2, Task 4 (G15, ruling B5). Maps this spec cause to a `CharityPickerRow` —
    /// `rawValue` as the id, `label` as the display name — so the fixture route
    /// (`DebugScreenRouter`) and a DEBUG `-titheSeedCharityCatalogue spec` capture
    /// (`RedesignCharityFlow`) can render the five spec names through the same
    /// `CharityPickerScreen(rows:)` the live route uses for `Charity.curated`.
    var row: CharityPickerRow { .init(id: rawValue, name: label) }
}

#Preview("Amount block") {
    TitheGroundScreen(ground: .dark, gutter: .dense) {
        TitheAmountBlock(
            value: "$25", caption: "each time you reclaim",
            min: 10, max: 200, step: 5, currentValue: .constant(25),
            minLabel: "$10", maxLabel: "$200"
        )
    }
}

#Preview("Weighted choice") {
    TitheGroundScreen(ground: .dark, gutter: .dense) {
        TitheWeightedChoiceBlock(
            options: RedesignLinkDestination.allCases.map(\.option),
            selection: .constant(RedesignLinkDestination.savings.rawValue)
        )
    }
}
