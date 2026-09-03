import SwiftUI

// MARK: - PathConcreteScreen
//
// Redesign Phase 2 (`_claude_code/screens/02-onboarding.md`, `pathConcrete` row). Router-only
// this phase — see `ThesisScreen.swift`'s header note for the boundary. Reads the path chosen at
// `fork` (`RedesignOnboardingPath`, a local fixture type — see that type's own doc comment for
// why it is not the shipped `OnboardingState`'s path).
//
// GROUND TRUTH: `Tithe Prototype.dc.html` node `pathConcrete` (statement, photo `lamb-velvet`,
// gap 30). `reference/pathConcrete.png` was captured with the Future path selected (the
// prototype's own default state) — `ScreenFixtures.redesignPath` defaults to `.future` for the
// same reason. Photography: `Tithe/Assets.xcassets/pathConcreteGround-default.imageset`
// (verbatim copy, see its `SOURCE.md`).
struct PathConcreteScreen: View {
    var path: RedesignOnboardingPath = .future
    var primaryAction: () -> Void = {}

    var backAction: () -> Void = {}

    var body: some View {
        ZStack(alignment: .top) {
            TitheStatementScreen(photo: "pathConcreteGround-default") {
                VStack(alignment: .leading, spacing: Metrics.gap) {
                    VStack(alignment: .leading, spacing: Metrics.headGap) {
                        Text(Copy.headline)
                            .font(TitheTypography.statementHeadline)
                            .tracking(TitheTypography.RedesignTracking.statementHeadline)
                            .multilineTextAlignment(.leading)
                            .foregroundStyle(TitheColors.statementInk)
                            .titheLineBox(.statementHeadline)
                        Text(Copy.sub(for: path))
                            .font(TitheTypography.subLarge)
                            .tracking(TitheTypography.RedesignTracking.subLarge)
                            .multilineTextAlignment(.leading)
                            .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.soft))
                            .titheLineBox(.subLargeStatement)
                            // `Tithe Prototype.dc.html:869` gives the sub a measure:
                            // `subMeasure: stmt ? '30ch' : (centeredFlow ? '28ch' : '33ch')`.
                            // `case 'pathConcrete'` sets `statement: true`.
                            .frame(maxWidth: TitheSubMeasure.statement.points, alignment: .leading)
                    }
                    TithePillButton(Copy.cta, action: primaryAction)
                }
            }
            // Chrome bug fix (iteration 1 → 2) — spine index 6 (`manifesto`=0).
            TitheOnboardingSpineChrome(index: 6, backAction: backAction)
        }
    }

    // MARK: - Copy (verbatim — `Tithe Prototype.dc.html`'s `case 'pathConcrete'`)
    private enum Copy {
        static let headline = "Nothing is lost."
        static let cta = "Continue"

        /// Sub varies by path, verbatim per `screens/02-onboarding.md`'s own table.
        static func sub(for path: RedesignOnboardingPath) -> String {
            switch path {
            case .future: return "Twenty-five dollars leaves the feed and lands in your savings."
            case .fitness: return "Step away early and the time is repaid in movement."
            case .philanthropy: return "Twenty-five dollars goes to the cause you name."
            }
        }
    }

    private enum Metrics {
        static let gap: CGFloat = 30 // `case 'pathConcrete'`: `gap: '30px'`.  // REVERTED 2026-09-03 (line-height round) to the prototype's own literal value: the earlier nudge existed only to make up the line-box height the type ramp was missing, and `.titheLineBox(_:)` now supplies that at the source — keeping both double-counts it.
        static let headGap: CGFloat = 16 // `headGap: stmt ? '16px' : '11px'`; `pathConcrete` sets `statement: true`.  // REVERTED 2026-09-03 (line-height round) to the prototype's own literal value: the earlier nudge existed only to make up the line-box height the type ramp was missing, and `.titheLineBox(_:)` now supplies that at the source — keeping both double-counts it.
        // REMOVED 2026-09-03 (line-height round): the ad-hoc line-spacing
        // nudge(s) this Metrics block carried are superseded by the ONE house
        // treatment, `.titheLineBox(_:)` — 02-TOKENS §3's own Line column
        // instead of a hand-tuned constant. Removed, not left as dead code.
    }
}

#Preview("pathConcrete — Future") {
    PathConcreteScreen(path: .future)
}

#Preview("pathConcrete — Fitness") {
    PathConcreteScreen(path: .fitness)
}

#Preview("pathConcrete — Philanthropy") {
    PathConcreteScreen(path: .philanthropy)
}
