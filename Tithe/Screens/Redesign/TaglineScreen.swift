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
                        .multilineTextAlignment(.leading)
                        .foregroundStyle(TitheColors.statementInk)
                        .titheLineBox(.statementHeadline)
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
        // REMOVED 2026-09-03 (line-height round): the ad-hoc line-spacing
        // nudge(s) this Metrics block carried are superseded by the ONE house
        // treatment, `.titheLineBox(_:)` — 02-TOKENS §3's own Line column
        // instead of a hand-tuned constant. Removed, not left as dead code.
    }
}

#Preview("tagline") {
    TaglineScreen()
}
