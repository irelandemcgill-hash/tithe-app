import SwiftUI

// MARK: - HowItWorksScreen
//
// Redesign Phase 2 (`_claude_code/screens/02-onboarding.md`, `howItWorks` row). Router-only this
// phase — see `ThesisScreen.swift`'s header note for the boundary.
//
// GROUND TRUTH: `Tithe Prototype.dc.html` node `howItWorks` (statement + `steps` block, photo
// `whiskey-cash`, gap 26). `reference/howItWorks.png` is the capture target. Photography:
// `Tithe/Assets.xcassets/howItWorksGround-default.imageset` (verbatim copy, see its `SOURCE.md`).
// `steps` block: `Tithe/Components/Redesign/OnboardingContentBlocks.swift`'s `TitheStepsList`.
struct HowItWorksScreen: View {
    var primaryAction: () -> Void = {}

    var backAction: () -> Void = {}

    var body: some View {
        ZStack(alignment: .top) {
            TitheStatementScreen(photo: "howItWorksGround-default") {
                VStack(alignment: .leading, spacing: Metrics.gap) {
                    Text(Copy.headline)
                        .font(TitheTypography.statementHeadline)
                        .tracking(TitheTypography.RedesignTracking.statementHeadline)
                        .lineSpacing(Metrics.headlineLineSpacing)
                        .multilineTextAlignment(.leading)
                        .foregroundStyle(TitheColors.statementInk)
                    TitheStepsList(steps: Copy.steps)
                    TithePillButton(Copy.cta, action: primaryAction)
                }
            }
            // Chrome bug fix (iteration 1 → 2) — spine index 4 (`manifesto`=0).
            TitheOnboardingSpineChrome(index: 4, backAction: backAction)
        }
    }

    // MARK: - Copy (verbatim — `Tithe Prototype.dc.html`'s `case 'howItWorks'`)
    private enum Copy {
        static let headline = "How it works."
        static let cta = "Continue"
        static let steps: [TitheStepsList.Step] = [
            .init(number: "01", text: "You choose the time you want back, and which apps it shields."),
            .init(number: "02", text: "Step away early and your Tithe moves."),
            .init(number: "03", text: "It goes where you decided, not back to the feed."),
        ]
    }

    private enum Metrics {
        static let gap: CGFloat = 32 // row override (literal spec value 26); measured nudge, see ForkScreen's own comment
        static let headlineLineSpacing: CGFloat = 1
    }
}

#Preview("howItWorks") {
    HowItWorksScreen()
}
