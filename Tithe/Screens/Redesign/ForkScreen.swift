import SwiftUI

// MARK: - ForkScreen
//
// Redesign Phase 2 (`_claude_code/screens/02-onboarding.md`, `fork` row). Router-only this
// phase — see `ThesisScreen.swift`'s header note for the boundary. Selection is LOCAL `@State`
// only; this screen never writes to `OnboardingState`/`selectedMethod` (the phase's own
// router-only constraint).
//
// GROUND TRUTH: `Tithe Prototype.dc.html` node `fork` (statement, photo `woman-lamb-ledge`,
// content top 300, gap 24, "low" framing). `reference/fork.png` is the shipped calibration
// reference (`06-SCREEN-INDEX.md` marks this row `shipped`, not `generate`). Photography:
// `Tithe/Assets.xcassets/forkGround-default.imageset` (verbatim copy, see its `SOURCE.md`).
//
// FRAMING NOTE (interpretation, to be confirmed by the measured diff — see the phase report):
// "low framing" is read here as a top-biased crop (`TitheStatementScreen`'s new
// `photoAlignment` parameter, added this phase) rather than a change to `contentTop`, since
// `TitheStatementScreen` bottom-anchors its content unconditionally and this screen's own
// content stack (headline + sub + 3 path cells + CTA) is tall enough to reach y≈300 on its own
// without an explicit top pin. If the measured diff says otherwise, the phase report records
// the correction — not silently assumed correct here.
struct ForkScreen: View {
    var initialSelection: RedesignOnboardingPath? = nil
    var primaryAction: (RedesignOnboardingPath) -> Void = { _ in }

    @State private var selection: RedesignOnboardingPath?

    init(
        initialSelection: RedesignOnboardingPath? = nil,
        primaryAction: @escaping (RedesignOnboardingPath) -> Void = { _ in }
    ) {
        self.initialSelection = initialSelection
        self.primaryAction = primaryAction
        _selection = State(initialValue: initialSelection)
    }

    var backAction: () -> Void = {}

    var body: some View {
        ZStack(alignment: .top) {
            TitheStatementScreen(photo: "forkGround-default", photoAlignment: .top) {
                VStack(alignment: .leading, spacing: Metrics.gap) {
                    VStack(alignment: .leading, spacing: Metrics.headGap) {
                        Text(Copy.headline)
                            .font(TitheTypography.statementHeadline)
                            .tracking(TitheTypography.RedesignTracking.statementHeadline)
                            .multilineTextAlignment(.leading)
                            .foregroundStyle(TitheColors.statementInk)
                            .titheLineBox(.statementHeadline)
                        Text(Copy.sub)
                            .font(TitheTypography.subLarge)
                            .tracking(TitheTypography.RedesignTracking.subLarge)
                            .multilineTextAlignment(.leading)
                            .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.soft))
                            .titheLineBox(.subLarge) // `subLead: stmt ? '1.5' : '1.45'` (`Tithe Prototype.dc.html:868`); `case 'fork'` sets no `statement` flag
                    }
                    pathCells
                    TithePillButton(Copy.cta, enabled: selection != nil) {
                        if let selection { primaryAction(selection) }
                    }
                }
            }
            // Chrome bug fix (iteration 1 → 2, measured 12.53% on this exact screen — the
            // clearest case this phase's loop caught; see `TitheOnboardingSpineChrome`'s own
            // doc comment). Spine index 5 (`manifesto`=0).
            TitheOnboardingSpineChrome(index: 5, backAction: backAction)
        }
    }

    // MARK: - pathCells — "in this order and never another": Future, Fitness, Philanthropy.
    private var pathCells: some View {
        VStack(spacing: TithePathCell.Metrics.gap) {
            ForEach(RedesignOnboardingPath.allCases, id: \.self) { path in
                TithePathCell(
                    name: path.name,
                    line: path.line,
                    isSelected: selection == path
                ) {
                    selection = path
                }
            }
        }
        .padding(.top, TithePathCell.Metrics.groupTopMargin)
    }

    // MARK: - Copy (verbatim — `Tithe Prototype.dc.html`'s `case 'fork'`)
    private enum Copy {
        static let headline = "What do you value?"
        static let sub = "This sets where your Tithe goes. You can change it later."
        static let cta = "Continue"
    }

    private enum Metrics {
        static let gap: CGFloat = 24 // `Tithe Prototype.dc.html` `case 'fork'`: `gap: '24px'`.  // REVERTED 2026-09-03 (line-height round) to the prototype's own literal value: the earlier nudge existed only to make up the line-box height the type ramp was missing, and `.titheLineBox(_:)` now supplies that at the source — keeping both double-counts it.
        static let headGap: CGFloat = 11 // `headGap: stmt ? '16px' : '11px'` (`Tithe Prototype.dc.html:870`) and `case 'fork'` sets NO `statement` flag, so fork is the non-statement branch — 11, not the 16 the earlier comment assumed.  // REVERTED 2026-09-03 (line-height round) to the prototype's own literal value: the earlier nudge existed only to make up the line-box height the type ramp was missing, and `.titheLineBox(_:)` now supplies that at the source — keeping both double-counts it.
        // REMOVED 2026-09-03 (line-height round): the ad-hoc line-spacing
        // nudge(s) this Metrics block carried are superseded by the ONE house
        // treatment, `.titheLineBox(_:)` — 02-TOKENS §3's own Line column
        // instead of a hand-tuned constant. Removed, not left as dead code.
    }
}

#Preview("fork") {
    ForkScreen(initialSelection: .future)
}

#Preview("fork — nothing selected") {
    ForkScreen()
}
