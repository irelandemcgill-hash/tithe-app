import SwiftUI

// MARK: - ThesisScreen
//
// Redesign Phase 2 (`_claude_code/screens/02-onboarding.md`, `thesis` row). Router-only this
// phase (see the assignment's own instruction: these 8 statement beats are visual-only builds,
// reachable via the DEBUG router; the shipped onboarding flow keeps running its pre-redesign
// screens until the integration pass repoints it). No `OnboardingState` file touched.
//
// GROUND TRUTH: `Flow - Onboarding.dc.html` → `Tithe Prototype.dc.html` node `thesis` (statement,
// photo `poolside-towel`, gap 30, no back button). `reference/thesis.png` is the capture target.
// Photography: `Tithe/Assets.xcassets/thesisGround-default.imageset` — the prototype's own
// `assets/img/poolside-towel.png`, copied verbatim (see that imageset's `SOURCE.md`) so the diff
// is a design comparison, not a placeholder-vs-placeholder mismatch.
struct ThesisScreen: View {
    var primaryAction: () -> Void = {}

    var backAction: () -> Void = {}

    var body: some View {
        ZStack(alignment: .top) {
            TitheStatementScreen(photo: "thesisGround-default") {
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
            // Chrome bug fix (iteration 1 → 2) — see `TitheOnboardingSpineChrome`'s own doc
            // comment for the diagnosis. Spine index 1 (`manifesto`=0).
            // §T addendum 26 (2026-09-25): the thesis is now the cold open, so it draws no back
            // arrow. `OnboardingState.previousScreen(.thesis)` was already nil, so the arrow drawn
            // here before did nothing when tapped.
            TitheOnboardingSpineChrome(index: 1, showBack: false, backAction: backAction)
        }
    }

    // MARK: - Copy (verbatim — `Tithe Prototype.dc.html`'s `case 'thesis'`)
    private enum Copy {
        static let headline = "Your attention has a price."
        static let cta = "Continue"
    }

    // MARK: - Metrics — 00-SHELL's literal statement-screen values (gap 30, head gap 16). No
    // measured nudge applied yet; this is this screen's first build (see the phase report for
    // its own iteration trail).
    private enum Metrics {
        static let gap: CGFloat = 30 // literal spec value — measured (iteration 3→4): the +6 nudge applied to the multi-element screens OVERSHOT here (single headline+CTA, only one gap) and made the diff worse (2.01%→3.05%); reverted to the literal value for this screen's own two-element shape.
        // REMOVED 2026-09-03 (line-height round): the ad-hoc line-spacing
        // nudge(s) this Metrics block carried are superseded by the ONE house
        // treatment, `.titheLineBox(_:)` — 02-TOKENS §3's own Line column
        // instead of a hand-tuned constant. Removed, not left as dead code.
    }
}

#Preview("thesis") {
    ThesisScreen()
}
