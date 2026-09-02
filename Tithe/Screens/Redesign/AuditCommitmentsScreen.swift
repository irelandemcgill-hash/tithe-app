import SwiftUI

// MARK: - AuditCommitmentsScreen
//
// Redesign Phase 2 batch 2 (`_claude_code/screens/02-onboarding.md`, `auditCommitments` row).
// Router-only. Selection is LOCAL `@State` only.
//
// GROUND TRUTH: `Tithe Prototype.dc.html` node `auditCommitments` (hairline `choices`,
// multi-select, gap 22). `reference/auditCommitments.png` (looked at before writing this file):
// flat `#1E1515` ground, no photo, every row unchecked — same empty-state fixture as the rest of
// this batch. No chrome skip on this row (unlike `auditPlatforms`'s "Later" — the row's own text
// does not mention one, and the reference shows no trailing skip label in the chrome).
//
// STRUCTURE: same two-layer "top content + independent bottom-pinned CTA" construction as
// `AuditPlatformsScreen` — see that file's header note for the measured bug and the fix.
//
// Spine index 11 (`manifesto`=0).
struct AuditCommitmentsScreen: View {
    var initialSelection: Set<String> = []
    var primaryAction: (Set<String>) -> Void = { _ in }
    var backAction: () -> Void = {}

    @State private var selection: Set<String>

    init(
        initialSelection: Set<String> = [],
        primaryAction: @escaping (Set<String>) -> Void = { _ in },
        backAction: @escaping () -> Void = {}
    ) {
        self.initialSelection = initialSelection
        self.primaryAction = primaryAction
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
            TitheOnboardingSpineChrome(index: 11, backAction: backAction)
            bottomCTA
        }
    }

    // MARK: - Bottom CTA — independent layer, see `AuditPlatformsScreen`'s header note.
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
                .font(TitheTypography.headlineBold) // "Title headline" rung
                .tracking(TitheTypography.RedesignTracking.headlineBold)
                .lineSpacing(Metrics.headlineLineSpacing)
                .multilineTextAlignment(.leading)
                .foregroundStyle(TitheColors.creamInk)
            Text(Copy.sub)
                .font(TitheTypography.subLarge)
                .tracking(TitheTypography.RedesignTracking.subLarge)
                .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.soft))
        }
    }

    // MARK: - Copy (verbatim — `Tithe Prototype.dc.html`'s `case 'auditCommitments'`)
    //
    // Headline break embedded at the reference's own measured line break (see
    // `AuditIntroScreen.swift`'s header note for why).
    private enum Copy {
        static let headline = "What do you\nwant back?"
        static let sub = "All that apply."
        static let cta = "Continue"
        /// Byte-verbatim, in order — the row's own list.
        static let options = AuditCommitmentOption.allCases.map(\.label)
    }

    private enum Metrics {
        static let gap: CGFloat = 22 // row override
        static let headGap: CGFloat = 11 // 00-SHELL default non-statement head gap
        static let headlineLineSpacing: CGFloat = 1
    }
}

#Preview("auditCommitments") {
    AuditCommitmentsScreen()
}
