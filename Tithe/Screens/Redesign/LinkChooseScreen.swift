import SwiftUI

// MARK: - LinkChooseScreen
//
// Redesign Phase 3 (`_claude_code/screens/03-branches.md`: `linkChoose`). Router-only — the
// app's REAL link-destination step is `Tithe/Screens/Screen9B_LinkAccounts.swift`'s own state;
// this screen does not touch it.
//
// GROUND TRUTH: `Tithe Prototype.dc.html`'s `case 'linkChoose'`: `gutter: '24px', gap: '22px',
// headline: 'Where does your Tithe go?'`, two weighted-block choices (Savings/Investments,
// `TitheWeightedChoiceBlock`), `cta: 'Continue', secondaryLabel: "I'll do this later"` (routes
// to `paywall` with `linked = false` — this batch's router-only screens stop at their own CTA
// closures; the boundary note above covers why no real navigation is wired). Reference
// (`reference/linkChoose.png`) shows Savings pre-selected — `s.destination` defaults to
// `'Savings'`, confirmed by the image, not assumed (same "look before building" discipline
// `AuditContentBlocks.swift`'s header note already established for the opposite case).
struct LinkChooseScreen: View {
    var initialSelection: RedesignLinkDestination? = .savings
    var primaryAction: (RedesignLinkDestination?) -> Void = { _ in }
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
    /// Founder ruling 2026-09-11 (savings-only at V1, `LinkAccountsPolicy`). Defaults to every
    /// case, keeping the fixture route and the DEBUG-seeded route pixel-identical to the
    /// reference capture; the live bridge route passes `LinkAccountsPolicy.destinations`
    /// instead (same pattern `RedesignFitnessFlow`'s dial override and `RedesignCharityFlow`'s
    /// catalogue parameter already use to keep a seeded/fixture default distinct from the live
    /// route's real, policy-narrowed value).
    var options: [RedesignLinkDestination] = RedesignLinkDestination.allCases

    @State private var selection: RedesignLinkDestination?

    init(
        initialSelection: RedesignLinkDestination? = .savings,
        primaryAction: @escaping (RedesignLinkDestination?) -> Void = { _ in },
        secondaryAction: @escaping () -> Void = {},
        backAction: @escaping () -> Void = {},
        isPrimaryEnabled: Bool = true,
        showsLater: Bool = true,
        options: [RedesignLinkDestination] = RedesignLinkDestination.allCases
    ) {
        self.initialSelection = initialSelection
        self.primaryAction = primaryAction
        self.secondaryAction = secondaryAction
        self.backAction = backAction
        self.isPrimaryEnabled = isPrimaryEnabled
        self.showsLater = showsLater
        self.options = options
        _selection = State(initialValue: initialSelection)
    }

    // NOTE: the CTA is INSIDE the content VStack here, not a separate bottom-pinned overlay
    // (unlike `AppSelectionScreen`'s own `bottomCTA` pattern). `Tithe Prototype.dc.html:173`'s
    // `choices` (weighted blocks) wrapper is `flex:1` WITHIN THE SAME flex column as the CTA —
    // the CTA is a normal sibling flex item after it, not an absolutely-positioned overlay, so
    // the flex:1 block's available height is naturally "whatever is left after the CTA's own
    // height," not the full content region. MEASURED CORRECTION: an overlay-CTA + `.frame(
    // maxHeight: .infinity)` on the choice block first shipped the block expanding to fill the
    // ENTIRE content region (unaware anything needed to fit below it), overflowing behind the
    // CTA overlay — visibly broken, not subtle. Moving the CTA in-flow fixes it at the source.
    var body: some View {
        ZStack(alignment: .top) {
            TitheGroundScreen(ground: .dark, contentTop: .standard, gutter: .dense, justify: .top) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(Copy.headline)
                        .font(TitheTypography.headlineBold)
                        .tracking(TitheTypography.RedesignTracking.headlineBold)
                        .foregroundStyle(TitheColors.creamInk)
                        .titheLineBox(.headlineBold)
                        .padding(.bottom, Metrics.gap)
                    TitheWeightedChoiceBlock(
                        options: options.map(\.option),
                        selection: Binding(
                            get: { selection?.rawValue },
                            set: { newValue in selection = newValue.flatMap(RedesignLinkDestination.init) }
                        )
                    )
                    .frame(maxHeight: .infinity)
                    ctas
                        .padding(.top, Metrics.ctaPadTop) // 00-SHELL CTA block "padding-top: 20"
                }
            }
            TitheOnboardingSpineChrome(index: nil, backAction: backAction)
        }
    }

    private var ctas: some View {
        VStack(spacing: Metrics.ctaGap) {
            TithePillButton(Copy.cta, enabled: selection != nil && isPrimaryEnabled) { primaryAction(selection) }
            // "secondary: height 44, padding 0 18, transparent, Roman 16, line 1.45, ink
            // inkSoft" (00-SHELL.md) — `TitheQuietTextButton`, not `TithePillButton(style:
            // .quiet)`: that style is still hardwired to the shared 58pt CTA height
            // (`TithePillButton.Metrics.height`), the wrong shape for this row.
            // D13 (UX audit 2026-09-20): the control used to disappear from the tree while
            // requesting, jumping the CTA above it. It now stays and disables instead — D12
            // (landed) makes a disabled TitheQuietTextButton visibly dim.
            TitheQuietTextButton(title: Copy.secondary, action: secondaryAction)
                .disabled(!showsLater)
        }
    }

    private enum Copy {
        static let headline = "Where does your Tithe go?"
        static let cta = "Continue"
        static let secondary = "I'll do this later"
    }

    private enum Metrics {
        static let gap: CGFloat = 22 // row override, Tithe Prototype.dc.html's case 'linkChoose'
        static let ctaGap: CGFloat = 8 // 00-SHELL CTA block "gap: 8"
        static let ctaPadTop: CGFloat = 20 // 00-SHELL CTA block "padding-top: 20"
    }
}

#Preview("linkChoose") {
    LinkChooseScreen()
}
