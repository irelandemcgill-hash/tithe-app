import SwiftUI

// MARK: - CharityPickerRow
//
// Part 2 plan 2, Task 4 (G15, ruling B5). `CharityPickerScreen` renders whatever list it is
// given — the live route's `Charity.curated` (via `RedesignCharityFlow`) or the fixture route's
// five spec names (`RedesignCause.allCases.map(\.row)`) — rather than the `RedesignCause` enum
// itself, since the enum can only ever express the spec's five names. `id` is the value handed
// back to `primaryAction` on Continue (the everyOrgSlug for a live row, the `RedesignCause`
// rawValue for a spec row); `name` is what the list displays.
struct CharityPickerRow: Identifiable, Equatable {
    let id: String
    let name: String
}

// MARK: - CharityPickerScreen
//
// Redesign Phase 3 (`_claude_code/screens/03-branches.md`: `charityPicker`). Router-only.
//
// GROUND TRUTH: `Tithe Prototype.dc.html`'s `case 'charityPicker'`: `gutter: '24px', gap:
// '20px', headline: 'Which cause?'`, `choiceList(CAUSES, 'cause', true)` — single-select,
// `TitheSingleChoiceList`. `CAUSES` (line 591) verbatim in `RedesignCause`, whose `row` maps
// each case to a `CharityPickerRow` for the fixture route (`RedesignCause.allCases.map(\.row)`).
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
    var rows: [CharityPickerRow] = RedesignCause.allCases.map(\.row)
    var initialSelection: String? = nil
    var primaryAction: (String) -> Void = { _ in }
    var backAction: () -> Void = {}

    @State private var selection: String?

    init(
        rows: [CharityPickerRow] = RedesignCause.allCases.map(\.row),
        initialSelection: String? = nil,
        primaryAction: @escaping (String) -> Void = { _ in },
        backAction: @escaping () -> Void = {}
    ) {
        self.rows = rows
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
                        options: rows.map(\.name),
                        selection: Binding(
                            get: { rows.first { $0.id == selection }?.name },
                            set: { newName in
                                selection = rows.first { $0.name == newName }?.id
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
        TithePillButton(Copy.cta, enabled: selection != nil) {
            guard let selection else { return }
            primaryAction(selection)
        }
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
