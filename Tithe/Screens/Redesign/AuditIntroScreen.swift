import SwiftUI

// MARK: - AuditIntroScreen
//
// Redesign Phase 2 batch 2 (`_claude_code/screens/02-onboarding.md`, `auditIntro` row).
// Router-only — see `ThesisScreen.swift`'s header note for the boundary (identical reasoning,
// not repeated per file per batch 1's own convention).
//
// GROUND TRUTH: `Tithe Prototype.dc.html` node `auditIntro` (statement, NO photo, gap 30).
// `reference/auditIntro.png` (looked at before writing this file, per the assignment): flat
// `#1E1515` ground, no photograph — confirms the row's own "Statement, no photo" line rather
// than one of `06-SCREEN-INDEX.md`'s generic "Statement / photo ground" notes for this row
// (that note is a DIVERGENCE from the section spec's own explicit "no photo," reported, not
// silently resolved — `TitheStatementScreen(photo: nil)` already renders the correct flat-ground
// fallback for exactly this case, so no code change was needed either way).
//
// Spine index 8 (`manifesto`=0). No chrome-level skip (only `auditPlatforms` gets the "Later"
// chrome skip in this batch) — this screen's own skip affordance is the CTA block's secondary
// "Skip the audit" button, per its own row.
struct AuditIntroScreen: View {
    var primaryAction: () -> Void = {}
    var skipAction: () -> Void = {}
    var backAction: () -> Void = {}

    var body: some View {
        ZStack(alignment: .top) {
            TitheStatementScreen(photo: nil) {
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
                            // `case 'auditIntro'` sets `statement: true`.
                            .frame(maxWidth: TitheSubMeasure.statement.points, alignment: .leading)
                    }
                    ctaStack
                }
            }
            TitheOnboardingSpineChrome(index: 8, backAction: backAction)
        }
    }

    private var ctaStack: some View {
        VStack(spacing: Metrics.ctaGap) {
            TithePillButton(Copy.primaryCTA, action: primaryAction)
            TitheQuietTextButton(title: Copy.secondaryCTA, action: skipAction)
        }
    }

    // MARK: - Copy (verbatim — `Tithe Prototype.dc.html`'s `case 'auditIntro'`)
    //
    // Headline/sub break points embedded at the reference's own measured line breaks
    // (`batch1-residual-diagnosis.md` Part 2's precedent: SwiftUI `Text` wraps greedily, the
    // reference was captured from Chromium's `text-wrap:pretty` balanced wrap — measured FIRST
    // here, from `reference/auditIntro.png`, rather than discovered in a later iteration).
    private enum Copy {
        static let headline = "Before you set your\nTithe, an audit."
        static let sub = "Four questions about where your attention\nalready goes."
        static let primaryCTA = "Begin"
        static let secondaryCTA = "Skip the audit"
    }

    private enum Metrics {
        static let gap: CGFloat = 30 // row's own literal spec value, unlike batch 1's nudged screens
        static let headGap: CGFloat = 16 // 00-SHELL default statement head gap
        // REMOVED 2026-09-03 (line-height round): the ad-hoc line-spacing
        // nudge(s) this Metrics block carried are superseded by the ONE house
        // treatment, `.titheLineBox(_:)` — 02-TOKENS §3's own Line column
        // instead of a hand-tuned constant. Removed, not left as dead code.
        static let ctaGap: CGFloat = 8 // "CTA block: gap 8"
    }
}

#Preview("auditIntro") {
    AuditIntroScreen()
}
