import SwiftUI

// MARK: - AuditRatingsScreen
//
// Redesign Phase 2 batch 2 (`_claude_code/screens/02-onboarding.md`, `auditRatings` row).
// Router-only. Ratings are LOCAL `@State` only.
//
// GROUND TRUTH: `Tithe Prototype.dc.html` node `auditRatings` (`rateRows`, gap 22). "One row per
// platform picked on the previous screen (fallback: the first three)." `reference/
// auditRatings.png` (looked at before writing this file) shows exactly three rows — Instagram,
// TikTok, X — confirming the FALLBACK branch is what the calibration reference itself renders
// (consistent with this batch's router-only, no-prior-screen-state boundary: there is no real
// `auditPlatforms` selection to read here, so the fallback is the only honest default). Every
// pill unselected, matching the batch-wide empty-state fixture (`AuditContentBlocks.swift`'s
// header note).
//
// STRUCTURE: same two-layer "top content + independent bottom-pinned CTA" construction as
// `AuditPlatformsScreen` — see that file's header note for the measured bug (a single VStack's
// internal `Spacer(minLength: 0)` does not glue the CTA to the bottom under `TitheGroundScreen`'s
// `justify: .top`) and the fix. No sub line on this row (headline only, per the spec table).
//
// Spine index 10 (`manifesto`=0). No chrome skip on this row.
struct AuditRatingsScreen: View {
    var platforms: [String] = AuditRatingsScreen.fallbackPlatforms
    var primaryAction: ([String: AuditRatingValue]) -> Void = { _ in }
    var backAction: () -> Void = {}

    @State private var ratings: [String: AuditRatingValue] = [:]

    /// "Fallback: the first three" — `RedesignAuditPlatform`'s own pinned order (Instagram, TikTok, X).
    static let fallbackPlatforms = Array(RedesignAuditPlatform.allCases.prefix(3)).map(\.label)

    var body: some View {
        ZStack(alignment: .top) {
            TitheGroundScreen(ground: .dark, contentTop: .standard, gutter: .standard, justify: .top) {
                VStack(alignment: .leading, spacing: Metrics.gap) {
                    Text(Copy.headline)
                        .font(TitheTypography.headlineBold) // "Title headline" rung
                        .tracking(TitheTypography.RedesignTracking.headlineBold)
                        .multilineTextAlignment(.leading)
                        .foregroundStyle(TitheColors.creamInk)
                        .titheLineBox(.headlineBold)
                    TitheRateRows(rows: rows) { platform, value in
                        ratings[platform] = value
                    }
                }
            }
            TitheOnboardingSpineChrome(index: 10, backAction: backAction)
            bottomCTA
        }
    }

    // MARK: - Bottom CTA — independent layer, see `AuditPlatformsScreen`'s header note.
    private var bottomCTA: some View {
        TithePillButton(Copy.cta) { primaryAction(ratings) }
            .padding(.horizontal, TitheSpacing.gutter)
            .padding(.bottom, TitheSpacing.contentBottom)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            .ignoresSafeArea()
    }

    private var rows: [TitheRateRows.Row] {
        platforms.map { .init(platform: $0, selection: ratings[$0]) }
    }

    // MARK: - Copy (verbatim — `Tithe Prototype.dc.html`'s `case 'auditRatings'`)
    private enum Copy {
        static let headline = "What did it give back?"
        static let cta = "Continue"
    }

    private enum Metrics {
        static let gap: CGFloat = 22 // row override
    }
}

#Preview("auditRatings") {
    AuditRatingsScreen()
}
