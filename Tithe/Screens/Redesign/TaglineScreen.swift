import SwiftUI

// MARK: - TaglineScreen
//
// Redesign Phase 2 (`_claude_code/screens/02-onboarding.md`, `tagline` row). Router-only this
// phase — see `ThesisScreen.swift`'s header note for the boundary.
//
// GROUND TRUTH: `Tithe Prototype.dc.html` node `tagline` (statement, photo
// `journaling-blue-sofa`, gap 30). `reference/tagline.png` is the capture target. Photography:
// `Tithe/Assets.xcassets/taglineGround-default.imageset` (verbatim copy, see its `SOURCE.md`).
struct TaglineScreen: View {
    var primaryAction: () -> Void = {}

    var backAction: () -> Void = {}

    var body: some View {
        ZStack(alignment: .top) {
            TitheStatementScreen(photo: "taglineGround-default") {
                VStack(alignment: .leading, spacing: Metrics.gap) {
                    Text(Copy.headline)
                        .font(TitheTypography.statementHeadline)
                        .tracking(TitheTypography.RedesignTracking.statementHeadline)
                        .lineSpacing(Metrics.headlineLineSpacing)
                        .multilineTextAlignment(.leading)
                        .foregroundStyle(TitheColors.statementInk)
                    TithePillButton(Copy.cta, action: primaryAction)
                }
            }
            // Chrome bug fix (iteration 1 → 2) — spine index 3 (`manifesto`=0).
            TitheOnboardingSpineChrome(index: 3, backAction: backAction)
        }
    }

    // MARK: - Copy (verbatim — `Tithe Prototype.dc.html`'s `case 'tagline'`)
    private enum Copy {
        static let headline = "With Tithe, you get to set the price."
        static let cta = "Continue"
    }

    private enum Metrics {
        static let gap: CGFloat = 30 // literal spec value — measured (iteration 3→4): the +6 nudge overshot for this single-gap screen (2.36%→3.52%); reverted.
        static let headlineLineSpacing: CGFloat = 1
    }
}

#Preview("tagline") {
    TaglineScreen()
}
