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
                            .multilineTextAlignment(.leading)
                            .foregroundStyle(TitheColors.statementInk)
                            .titheLineBox(.statementHeadline)
                        Text(Copy.sub)
                            .font(TitheTypography.subLarge)
                            .tracking(TitheTypography.RedesignTracking.subLarge)
                            .multilineTextAlignment(.leading)
                            .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.soft))
                            .titheLineBox(.subLargeStatement)
                            // `Tithe Prototype.dc.html:869` gives the sub a measure:
                            // `subMeasure: stmt ? '30ch' : (centeredFlow ? '28ch' : '33ch')`.
                            // `case 'problem'` sets `statement: true`.
                            .frame(maxWidth: TitheSubMeasure.statement.points, alignment: .leading)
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
        // SAME FIX EXTENDED TO THE SUB, 2026-09-03 (Phase 8 Task 0c). The
        // line-height round named `subMeasure` this screen's dominant residual;
        // `phase7-report.md` §5(b) measured that wrong — a 2x crop of the
        // statement band shows the build rendering ONE 322pt line inside a
        // 334pt column where the reference wraps after "been". No `max-width`
        // can cause that: it is `text-wrap: pretty` again (`:133`), the same
        // Chromium last-line balancing the headline above already needed a
        // break for, and the same mechanism the diagnosis ruled the gutters,
        // tracking and line height out for. The reference's own break point,
        // read off `reference/problem.png`: "They set the price. You have been /
        // paying it." Same words, same order, same punctuation.
        static let sub = "They set the price. You have been\npaying it."
        static let cta = "Continue"
    }

    private enum Metrics {
        static let gap: CGFloat = 30 // `case 'problem'`: `gap: '30px'`.  // REVERTED 2026-09-03 (line-height round) to the prototype's own literal value: the earlier nudge existed only to make up the line-box height the type ramp was missing, and `.titheLineBox(_:)` now supplies that at the source — keeping both double-counts it.
        static let headGap: CGFloat = 16 // literal spec value — measured (iteration 4→5): the +4 nudge made this screen's own diff worse (7.93%→9.39%), reverted; this screen's dominant residual is the 4-line headline wrap (see the phase report), not this gap.
        // REMOVED 2026-09-03 (line-height round): the ad-hoc line-spacing
        // nudge(s) this Metrics block carried are superseded by the ONE house
        // treatment, `.titheLineBox(_:)` — 02-TOKENS §3's own Line column
        // instead of a hand-tuned constant. Removed, not left as dead code.
    }
}

#Preview("problem") {
    ProblemScreen()
}
