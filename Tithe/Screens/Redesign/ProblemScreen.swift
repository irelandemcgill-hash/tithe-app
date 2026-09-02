import SwiftUI

// MARK: - ProblemScreen
//
// Redesign Phase 2 (`_claude_code/screens/02-onboarding.md`, `problem` row). Router-only this
// phase — see `ThesisScreen.swift`'s header note for the boundary; identical reasoning applies
// here and is not repeated per file.
//
// GROUND TRUTH: `Tithe Prototype.dc.html` node `problem` (statement, photo `convertible-cream`,
// gap 30). `reference/problem.png` is the capture target. Photography:
// `Tithe/Assets.xcassets/problemGround-default.imageset` (verbatim copy, see its `SOURCE.md`).
struct ProblemScreen: View {
    var primaryAction: () -> Void = {}

    var backAction: () -> Void = {}

    var body: some View {
        ZStack(alignment: .top) {
            TitheStatementScreen(photo: "problemGround-default") {
                VStack(alignment: .leading, spacing: Metrics.gap) {
                    VStack(alignment: .leading, spacing: Metrics.headGap) {
                        Text(Copy.headline)
                            .font(TitheTypography.statementHeadline)
                            .tracking(TitheTypography.RedesignTracking.statementHeadline)
                            .lineSpacing(Metrics.headlineLineSpacing)
                            .multilineTextAlignment(.leading)
                            .foregroundStyle(TitheColors.statementInk)
                        Text(Copy.sub)
                            .font(TitheTypography.subLarge)
                            .tracking(TitheTypography.RedesignTracking.subLarge)
                            .lineSpacing(Metrics.subLineSpacing)
                            .multilineTextAlignment(.leading)
                            .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.soft))
                    }
                    TithePillButton(Copy.cta, action: primaryAction)
                }
            }
            // Chrome bug fix (iteration 1 → 2) — see `TitheOnboardingSpineChrome`'s own doc
            // comment for the diagnosis. Spine index 2 (`manifesto`=0).
            TitheOnboardingSpineChrome(index: 2, backAction: backAction)
        }
    }

    // MARK: - Copy (verbatim — `Tithe Prototype.dc.html`'s `case 'problem'`)
    private enum Copy {
        // WRAP FIX (2026-09-02, batch1-residual-diagnosis.md Part 2): SwiftUI `Text` wraps
        // greedily; the reference was captured from Chromium's `text-wrap:pretty` balanced-wrap
        // algorithm, which SwiftUI has no equivalent for (ruled out: gutters/tracking/line-height
        // all measured correct — see the diagnosis). Embedded `\n` pins the reference's own
        // observed break ("Every app was / designed by / someone who / profits when / you stay.")
        // exactly, same technique `HomeIdleScreen.swift`'s `heroLine` already established. Same
        // words, same order, same punctuation — a layout decision, not a copy change.
        static let headline = "Every app was\ndesigned by\nsomeone who\nprofits when\nyou stay."
        static let sub = "They set the price. You have been paying it."
        static let cta = "Continue"
    }

    private enum Metrics {
        static let gap: CGFloat = 36 // measured nudge, see ForkScreen's own comment
        static let headGap: CGFloat = 16 // literal spec value — measured (iteration 4→5): the +4 nudge made this screen's own diff worse (7.93%→9.39%), reverted; this screen's dominant residual is the 4-line headline wrap (see the phase report), not this gap.
        static let headlineLineSpacing: CGFloat = 1
        static let subLineSpacing: CGFloat = 6 // 19pt/1.5 sub — bundled-font leading nudge
    }
}

#Preview("problem") {
    ProblemScreen()
}
