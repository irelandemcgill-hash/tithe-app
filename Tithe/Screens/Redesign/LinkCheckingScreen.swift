import SwiftUI

// MARK: - LinkCheckingScreen
//
// Redesign Phase 3 (`_claude_code/screens/03-branches.md`: `linkChecking`). "In the app this is
// Plaid Link (`PlaidLinkView`); the row list stands in for the institution picker" — same
// boundary shape `AppSelectionScreen`'s own header note already established for
// `FamilyActivityPicker` (a fixed list standing in for an out-of-process system/SDK surface
// this router-only visual does not open or touch). `Tithe/Services/BankConnectionService.swift`
// and `PlaidLinkView` are untouched by this file.
//
// GROUND TRUTH: `Tithe Prototype.dc.html`'s `case 'linkChecking'`: `gutter: '24px', headline:
// 'Which account does it leave from?', sub: 'You will sign in with your bank. Tithe never sees
// your credentials.'`, `rows` with NO trailing value (`TitheFactCell`, `.tile` style, no
// `value`... but a cell renders nothing without a value per `TitheFactCell`'s own "no truthful
// value" rule — this row list's label IS the content, so it is passed as `label` with an EMPTY
// `value` override, see `Row` below), `cta: 'Continue', secondaryLabel: "I'll do this later"`.
struct LinkCheckingScreen: View {
    var primaryAction: () -> Void = {}
    var secondaryAction: () -> Void = {}
    var backAction: () -> Void = {}
    /// Ruling S7 (Task 5 fix round 1). The requesting state must show, not only live in the
    /// model: while a bridge request is in flight the pill goes dead. Default keeps every
    /// fixture-route render pixel-identical.
    var isPrimaryEnabled: Bool = true
    /// Ruling S7. Hides "I'll do this later" the same shipped rule already hides it under
    /// (`Screen9B_LinkAccounts.swift:470-474`): while requesting or while a destination link is
    /// still verifying. Default keeps every fixture-route render pixel-identical.
    var showsLater: Bool = true
    /// W-2 / F2 (whole-plan review, 2026-09-19). The member-facing line for a link that did not
    /// go through, from `RedesignLinkFlowModel.failureLine` — one of `CopyBank.LinkFailure`'s
    /// three, the same strings the shipped `Screen9B_LinkAccounts` draws at `:228`/`:316`. Absent
    /// by default, so every fixture and reference capture of this node is unchanged.
    var failureLine: String? = nil
    /// U-10 (UX audit group 3, PROPOSAL 2026-09-20). True only while `linkSource()` is in flight.
    /// Default keeps every fixture-route render pixel-identical.
    var isWorking: Bool = false

    var body: some View {
        ZStack(alignment: .top) {
            TitheGroundScreen(ground: .dark, contentTop: .standard, gutter: .dense, justify: .top) {
                VStack(alignment: .leading, spacing: Metrics.gap) {
                    head
                    VStack(spacing: Metrics.rowGap) {
                        ForEach(Copy.institutions, id: \.self) { name in
                            InertRow(label: name)
                        }
                    }
                }
            }
            TitheOnboardingSpineChrome(index: nil, backAction: backAction)
            bottomCTAs
        }
    }

    private var head: some View {
        VStack(alignment: .leading, spacing: Metrics.headGap) {
            Text(Copy.headline)
                .font(TitheTypography.headlineBold)
                .tracking(TitheTypography.RedesignTracking.headlineBold)
                .foregroundStyle(TitheColors.creamInk)
                .titheLineBox(.headlineBold)
            Text(Copy.sub)
                .font(TitheTypography.subLarge)
                .tracking(TitheTypography.RedesignTracking.subLarge)
                .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.soft))
                .titheLineBox(.subLarge)
                // `Tithe Prototype.dc.html:869` gives the sub a measure: `subMeasure: stmt ?
                // '30ch' : (centeredFlow ? '28ch' : '33ch')`. `case 'linkChecking'` carries
                // `rows` (a `:754` hasBlock block) so `stmt` is false, and `linkChecking` is
                // not in `:748`'s `centeredFlow` array.
                .frame(maxWidth: TitheSubMeasure.standard.points, alignment: .leading)
        }
    }

    private var bottomCTAs: some View {
        VStack(spacing: Metrics.ctaGap) {
            noticeLine
            TithePillButton(Copy.cta, enabled: isPrimaryEnabled, isWorking: isWorking, action: primaryAction)
            // D13 (UX audit 2026-09-20): the control used to disappear from the tree while
            // requesting, jumping the CTA above it. It now stays and disables instead — D12
            // (landed) makes a disabled TitheQuietTextButton visibly dim.
            TitheQuietTextButton(title: Copy.secondary, action: secondaryAction)
                .disabled(!showsLater)
        }
        .padding(.horizontal, TitheGroundScreen<EmptyView>.Metrics.gutterValue(for: .dense))
        .padding(.bottom, TitheSpacing.contentBottom)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .ignoresSafeArea()
    }

    /// W-2 / F2. ONE caption line, the house notice recipe verbatim (`subtitleSmall` at the
    /// faint ink rung, its own line box, `fixedSize` so a two-line mapper string wraps instead of
    /// clipping) — the same view `RedesignHomeScreen.noticeLine` and `HomeIdleScreen.noticeLine`
    /// draw, inlined per screen exactly as those two are. Never a modal, never a control, and
    /// NOT the permissions denial's rouge alert: no failure colour (`CLAUDE.md` Do-NOT 7). The
    /// line is announced because a caption nobody can see is the silent failure again
    /// (`SignInView.swift:74-79` is the shipped precedent for announcing an inline error line).
    @ViewBuilder
    private var noticeLine: some View {
        if let failureLine {
            Text(failureLine)
                .font(TitheTypography.subtitleSmall)
                .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.faint))
                .titheLineBox(.subtitleSmall)
                .fixedSize(horizontal: false, vertical: true)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityLabel(failureLine)
                .onAppear { TitheAccessibility.announce(failureLine) }
        }
    }

    private enum Copy {
        static let headline = "Which account does it leave from?"
        // Embedded `\n` at the reference's own observed break — see `AmountFutureScreen.Copy.
        // sub`'s doc comment for why (SwiftUI greedy wrap vs `text-wrap:pretty`).
        static let sub = "You will sign in with your bank. Tithe never sees\nyour credentials."
        /// Order pinned — `03-branches.md`: "Chase · Bank of America · Wells Fargo · Capital
        /// One · 'Search all institutions'."
        static let institutions = ["Chase", "Bank of America", "Wells Fargo", "Capital One", "Search all institutions"]
        static let cta = "Continue"
        static let secondary = "I'll do this later"
    }

    private enum Metrics {
        static let gap: CGFloat = 28
        static let headGap: CGFloat = 11
        static let rowGap: CGFloat = 9 // 00-SHELL's "rows (record cells) — VStack gap 9"
        static let ctaGap: CGFloat = 8
    }
}

/// `rows` grammar, label-only (no trailing value) — `TitheFactCell` renders nothing when its
/// `value` is nil/empty, so this is a purpose-built sibling rather than a `TitheFactCell` call
/// site with a workaround empty-string value. Same visual (padding 16/18, radius 16, cellFill)
/// as `TitheFactCell(.tile, emphasis: .label)`'s leading block, minus the trailing column
/// `TitheFactCell` always reserves space for.
private struct InertRow: View {
    let label: String

    var body: some View {
        Text(label)
            .font(TitheTypography.bodyMedium) // Roman 17
            .foregroundStyle(TitheColors.creamInk)
            .titheLineBox(.bodyMedium)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 16)
            .padding(.horizontal, 18)
            .background(TitheColors.creamInk.opacity(TitheOpacity.cellFill))
            .clipShape(RoundedRectangle(cornerRadius: TitheRadius.card))
    }
}

#Preview("linkChecking") {
    LinkCheckingScreen()
}
