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
                            .lineSpacing(Metrics.headlineLineSpacing)
                            .multilineTextAlignment(.leading)
                            .foregroundStyle(TitheColors.statementInk)
                        Text(Copy.sub(for: path))
                            .font(TitheTypography.subLarge)
                            .tracking(TitheTypography.RedesignTracking.subLarge)
                            .lineSpacing(Metrics.subLineSpacing)
                            .multilineTextAlignment(.leading)
                            .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.soft))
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
        static let gap: CGFloat = 36 // measured nudge, see ForkScreen's own comment
        static let headGap: CGFloat = 20 // measured nudge (literal spec value 16)
        static let headlineLineSpacing: CGFloat = 1
        static let subLineSpacing: CGFloat = 6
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
