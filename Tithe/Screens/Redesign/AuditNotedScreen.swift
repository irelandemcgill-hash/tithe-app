import SwiftUI

// MARK: - AuditNotedScreen
//
// Redesign Phase 2 batch 2 (`_claude_code/screens/02-onboarding.md`, `auditNoted` row).
// Router-only. Reads the commitments chosen at `auditCommitments`
// (`[AuditCommitmentOption]` — a local fixture list, same "router-only, no shipped
// `OnboardingState` write" reasoning `RedesignOnboardingPath` already establishes for
// `fork`/`pathConcrete`/`theDeal`, `OnboardingContentBlocks.swift`).
//
// GROUND TRUTH: `Tithe Prototype.dc.html` node `auditNoted` (statement, photo `bedroom-tithe`,
// gap 30). `reference/auditNoted.png` (looked at before writing this file): sub reads literally
// "Nothing is set yet. You set your own Tithe." — the ECHO-OMITTED branch
// (`screens/02-onboarding.md`: "If nothing was chosen the echo clause is omitted entirely").
// Confirms the calibration fixture for this whole batch is the empty-selection state (see
// `AuditContentBlocks.swift`'s header note) — `AuditNotedScreen()`'s own default (`commitments:
// []`) already renders exactly this branch, not a placeholder guess.
//
// Photography: `Tithe/Assets.xcassets/auditNotedGround-default.imageset` (verbatim copy of
// `bedroom-tithe.png`, see its own `SOURCE.md`).
//
// Spine index 12 (`manifesto`=0).
struct AuditNotedScreen: View {
    var commitments: [AuditCommitmentOption] = []
    var primaryAction: () -> Void = {}
    var backAction: () -> Void = {}

    var body: some View {
        ZStack(alignment: .top) {
            TitheStatementScreen(photo: "auditNotedGround-default") {
                VStack(alignment: .leading, spacing: Metrics.gap) {
                    Text(Copy.headline)
                        .font(TitheTypography.statementHeadline)
                        .tracking(TitheTypography.RedesignTracking.statementHeadline)
                        .foregroundStyle(TitheColors.statementInk)
                        .titheLineBox(.statementHeadline)
                    Text(AuditEcho.sub(for: commitments))
                        .font(TitheTypography.subLarge)
                        .tracking(TitheTypography.RedesignTracking.subLarge)
                        .multilineTextAlignment(.leading)
                        .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.soft))
                        .titheLineBox(.subLargeStatement)
                        // `Tithe Prototype.dc.html:869` gives the sub a measure: `subMeasure:
                        // stmt ? '30ch' : (centeredFlow ? '28ch' : '33ch')`. `case
                        // 'auditNoted'` sets `statement: true`.
                        .frame(maxWidth: TitheSubMeasure.statement.points, alignment: .leading)
                    TithePillButton(Copy.cta, action: primaryAction)
                }
            }
            TitheOnboardingSpineChrome(index: 12, backAction: backAction)
        }
    }

    // MARK: - Copy (verbatim — `Tithe Prototype.dc.html`'s `case 'auditNoted'`; the sub is
    // composed by `AuditEcho.sub(for:)`, not a literal here — see that type's own doc comment)
    private enum Copy {
        static let headline = "Noted."
        static let cta = "Continue"
    }

    private enum Metrics {
        static let gap: CGFloat = 30 // row's own literal spec value
        // REMOVED 2026-09-03 (line-height round): the ad-hoc line-spacing
        // nudge(s) this Metrics block carried are superseded by the ONE house
        // treatment, `.titheLineBox(_:)` — 02-TOKENS §3's own Line column
        // instead of a hand-tuned constant. Removed, not left as dead code.
    }
}

#Preview("auditNoted — nothing chosen") {
    AuditNotedScreen()
}

#Preview("auditNoted — full echo") {
    AuditNotedScreen(commitments: AuditCommitmentOption.allCases)
}
