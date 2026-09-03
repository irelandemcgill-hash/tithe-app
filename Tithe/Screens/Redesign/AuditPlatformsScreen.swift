import SwiftUI

// MARK: - AuditPlatformsScreen
//
// Redesign Phase 2 batch 2 (`_claude_code/screens/02-onboarding.md`, `auditPlatforms` row).
// Router-only. Selection is LOCAL `@State` only — this screen never writes to `OnboardingState`.
//
// GROUND TRUTH: `Tithe Prototype.dc.html` node `auditPlatforms` (hairline `choices`,
// multi-select, gap 22, chrome Skip "Later" -> `signIn`). `reference/auditPlatforms.png` (looked
// at before writing this file): flat `#1E1515` ground, no photo, every row UNCHECKED — the
// calibration fixture for this screen is the empty-selection state, not a pre-filled one (see
// `AuditContentBlocks.swift`'s header note for the batch-wide confirmation).
//
// STRUCTURE: not a `TitheStatementScreen` (no photo; this is a "question" screen per
// `screens/02-onboarding.md`'s own section-acceptance line: "question screens are top-anchored
// with the CTA pushed by margin-top: auto"). MEASURED (iteration 1, this task's own loop — see
// the phase report): putting the CTA as the last child of the SAME `VStack` passed to
// `TitheGroundScreen`'s `content`, after an internal `Spacer(minLength: 0)`, does NOT glue the
// CTA to the bottom — `TitheGroundScreen`'s own `justify: .top` path appends a SECOND
// `Spacer(minLength: 0)` after `content()` returns, and two flexible spacers split the leftover
// vertical space evenly, leaving the CTA floating well above the true bottom with slack on both
// sides (round 1: 40.76% local diff in the CTA/bottom band alone). Fixed by pulling the CTA OUT
// of `TitheGroundScreen`'s content closure entirely and pinning it as an independent sibling
// layer (`.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)` +
// `.ignoresSafeArea()`, the same "propose the true screen size, not the safe-area inset" fix
// `TitheOnboardingSpineChrome`'s own doc comment already documents for the identical class of
// bug) — the two-layer construction below, not a single VStack's spacers.
//
// This is a structural gap in `TitheGroundScreen`'s own `content`-closure contract, not specific
// to this screen — `TitheDecisionScreen` (Task 3 primitive #8) uses the SAME "internal
// `Spacer(minLength: 0)` before the CTA, inside `TitheGroundScreen`'s default `justify: .top`"
// construction, and has not yet been measured against a captured screen (Phase 6, not built
// yet). Flagged in this batch's report as a likely latent issue there — NOT fixed here (out of
// this batch's router-only scope; `TitheDecisionScreen` is a shared primitive with other,
// untested call sites).
//
// Spine index 9 (`manifesto`=0). Chrome skip: "Later" -> `signIn` (`00-SHELL.md`'s Chrome Skip
// row), the only chrome-level skip in this batch.
struct AuditPlatformsScreen: View {
    var initialSelection: Set<String> = []
    var primaryAction: (Set<String>) -> Void = { _ in }
    var skipAction: () -> Void = {}
    var backAction: () -> Void = {}

    @State private var selection: Set<String>

    init(
        initialSelection: Set<String> = [],
        primaryAction: @escaping (Set<String>) -> Void = { _ in },
        skipAction: @escaping () -> Void = {},
        backAction: @escaping () -> Void = {}
    ) {
        self.initialSelection = initialSelection
        self.primaryAction = primaryAction
        self.skipAction = skipAction
        self.backAction = backAction
        _selection = State(initialValue: initialSelection)
    }

    var body: some View {
        ZStack(alignment: .top) {
            TitheGroundScreen(ground: .dark, contentTop: .standard, gutter: .standard, justify: .top) {
                VStack(alignment: .leading, spacing: Metrics.gap) {
                    head
                    TitheChoiceList(options: Copy.options, selection: $selection)
                }
            }
            TitheOnboardingSpineChrome(index: 9, backAction: backAction, skip: .init(label: Copy.skip, action: skipAction))
            bottomCTA
        }
    }

    // MARK: - Bottom CTA — independent layer, see the STRUCTURE note above.
    private var bottomCTA: some View {
        TithePillButton(Copy.cta) { primaryAction(selection) }
            .padding(.horizontal, TitheSpacing.gutter)
            .padding(.bottom, TitheSpacing.contentBottom)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            .ignoresSafeArea()
    }

    private var head: some View {
        VStack(alignment: .leading, spacing: Metrics.headGap) {
            Text(Copy.headline)
                .font(TitheTypography.headlineBold) // "Title headline" rung — non-statement screens
                .tracking(TitheTypography.RedesignTracking.headlineBold)
                .multilineTextAlignment(.leading)
                .foregroundStyle(TitheColors.creamInk)
                .titheLineBox(.headlineBold)
            Text(Copy.sub)
                .font(TitheTypography.subLarge)
                .tracking(TitheTypography.RedesignTracking.subLarge)
                .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.soft))
                .titheLineBox(.subLarge)
                // `Tithe Prototype.dc.html:869` gives the sub a measure: `subMeasure: stmt ?
                // '30ch' : (centeredFlow ? '28ch' : '33ch')`. `case 'auditPlatforms'` carries
                // `choices` so `stmt` is false; not in `centeredFlow`.
                .frame(maxWidth: TitheSubMeasure.standard.points, alignment: .leading)
        }
    }

    // MARK: - Copy (verbatim — `Tithe Prototype.dc.html`'s `case 'auditPlatforms'`)
    //
    // Headline break embedded at the reference's own measured line break (see
    // `AuditIntroScreen.swift`'s header note for why — measured first, not discovered later).
    private enum Copy {
        static let headline = "Which of these takes\nthe most?"
        static let sub = "All that apply."
        static let cta = "Continue"
        static let skip = "Later"
        /// Byte-verbatim, in order — the row's own list.
        static let options = RedesignAuditPlatform.allCases.map(\.label)
    }

    private enum Metrics {
        static let gap: CGFloat = 22 // row override
        static let headGap: CGFloat = 11 // 00-SHELL default non-statement head gap
        // REMOVED 2026-09-03 (line-height round): the ad-hoc line-spacing
        // nudge(s) this Metrics block carried are superseded by the ONE house
        // treatment, `.titheLineBox(_:)` — 02-TOKENS §3's own Line column
        // instead of a hand-tuned constant. Removed, not left as dead code.
    }
}

#Preview("auditPlatforms") {
    AuditPlatformsScreen()
}

#Preview("auditPlatforms — 2 selected") {
    AuditPlatformsScreen(initialSelection: ["Instagram", "TikTok"])
}
