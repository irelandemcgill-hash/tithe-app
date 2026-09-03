import SwiftUI

// MARK: - PaywallScreen
//
// Redesign Phase 4 (`_claude_code/screens/04-convergence.md`: `paywall`). Router-only — see
// `CharityPickerScreen`'s header note for the boundary trace, same shape, with one deliberate
// widening: StoreKit IS a money-path surface, and this screen reads (never writes) the real
// `SubscriptionService.products` seam already wired into the shipped app (`TitheApp.swift`'s
// `.environmentObject(subscriptionService)`) so the two price figures are LIVE, not hardcoded —
// per this batch's dispatch: "UI only, no product-id or entitlement changes without a founder
// grant." This screen never calls `SubscriptionService.purchase(_:)` or any other mutating
// StoreKit action — `primaryAction` hands the caller the selected `RedesignPlan`, exactly like
// `CharityPickerScreen.primaryAction` hands back a `RedesignCause`, and does nothing else.
// Pinned: `ConvergencePinTests.testPaywallScreenNeverCallsPurchaseOrTouchesEntitlements`.
//
// GROUND TRUTH: `Tithe Prototype.dc.html:1246` (`case 'paywall'`), read directly (house
// precedent — never trust `04-convergence.md`'s own paraphrase alone).
//
// FOOTNOTE DIVERGENCE (reported, not self-resolved — ruled, not a bug): the prototype's own
// footnote, "Nothing is charged for fourteen days. Cancel any time before then.", is RETIRED
// per `07-DECISIONS.md` §7 ("Paywall footnote — keep the compliance text"). App Review requires
// the dynamic disclosure below in its place; the founder ruling is quoted verbatim in `Copy`.
// Everything else on this screen (headline, plan cards, CTA) matches the frame exactly.
struct PaywallScreen: View {
    @EnvironmentObject var subscriptionService: SubscriptionService

    var initialSelection: RedesignPlan = .annual
    var primaryAction: (RedesignPlan) -> Void = { _ in }
    var backAction: () -> Void = {}

    @State private var selection: RedesignPlan

    init(
        initialSelection: RedesignPlan = .annual,
        primaryAction: @escaping (RedesignPlan) -> Void = { _ in },
        backAction: @escaping () -> Void = {}
    ) {
        self.initialSelection = initialSelection
        self.primaryAction = primaryAction
        self.backAction = backAction
        _selection = State(initialValue: initialSelection)
    }

    var body: some View {
        ZStack(alignment: .top) {
            TitheGroundScreen(ground: .dark, contentTop: .standard, gutter: .dense, justify: .top) {
                VStack(alignment: .leading, spacing: Metrics.gap) {
                    Text(Copy.headline)
                        .font(TitheTypography.headlineBold)
                        .tracking(TitheTypography.RedesignTracking.headlineBold)
                        .lineSpacing(Metrics.headlineLineSpacing)
                        .foregroundStyle(TitheColors.creamInk)
                    TithePlansBlock(plans: RedesignPlan.allCases, selection: $selection, priceLabel: priceLabel)
                    // "footnoteTight: true" (`Tithe Prototype.dc.html:1262`) — margin-top 0,
                    // sits directly under the plans block rather than being pushed to the
                    // bottom by the footnote's own default auto-margin (`00-SHELL.md`'s
                    // Footnote row). Confirmed against `reference/paywall.png`: the footnote
                    // sits right under the cards with a large empty gap before the CTA, not
                    // hugging the bottom.
                    Text(footnote)
                        .font(TitheTypography.subtitleSmall)
                        .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.faint))
                }
            }
            TitheOnboardingSpineChrome(index: nil, backAction: backAction)
            bottomCTA
        }
    }

    /// `product.displayPrice` when the live StoreKit product has loaded; otherwise
    /// `SubscriptionService.fallbackAnnualPrice`/`fallbackMonthlyPrice` — the SAME fallback
    /// pair `PaywallView`/`Screen13_Paywall` already use, so this router-only screen never
    /// invents a third number. Read-only: this closure never calls anything that fetches or
    /// mutates — `products` is populated elsewhere (`TitheApp.swift`'s launch `.task`), which
    /// this DEBUG router entry point does not re-trigger.
    private func priceLabel(for plan: RedesignPlan) -> String {
        subscriptionService.products.first(where: { $0.id == plan.productID })?.displayPrice
            ?? plan.fallbackPrice
    }

    /// The dynamic compliance footnote — `07-DECISIONS.md` §7, verbatim except the plan-specific
    /// price/period substitution the ruling itself specifies ("with the monthly figure
    /// substituted when Monthly is selected").
    private var footnote: String {
        let price = priceLabel(for: selection)
        let period = selection == .annual ? "a year" : "a month"
        return "Fourteen days free. Then \(price) \(period), renewing until you cancel. Cancel any time in Settings."
    }

    private var bottomCTA: some View {
        TithePillButton(Copy.cta) { primaryAction(selection) }
            .padding(.horizontal, TitheGroundScreen<EmptyView>.Metrics.gutterValue(for: .dense))
            .padding(.bottom, TitheSpacing.contentBottom)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            .ignoresSafeArea()
    }

    private enum Copy {
        static let headline = "Fourteen days, then you decide."
        static let cta = "Start the trial"
    }

    private enum Metrics {
        static let gap: CGFloat = 20 // row override — matches CharityPickerScreen's own
        // "headline-to-block" gap precedent for a `04-*.md` row that names "gap 20"
        /// MEASURED CORRECTION (iteration 2→3): this screen's headline is the first
        /// two-line `headlineBold` wrap this program has built against a reference (every
        /// prior dense-gutter screen's own headline is one line) — `compare.mjs` iteration 2
        /// still showed the whole plans block sitting ~17pt higher than the reference after
        /// the card-height fix landed; row-band scan isolated the remaining offset to the
        /// headline's own two-line height, the same cross-renderer leading class
        /// `ThesisScreen`/`ProblemScreen` already nudge for their own (single-line-of-wrapped)
        /// statement headlines.
        /// Iteration 3→4: row-band scan (`compare.mjs` transitions on the plans-card region)
        /// showed the 2-line headline's own height still 15pt short of the reference after the
        /// first +2 nudge (measured, linear: +2pt of `lineSpacing` moved the card top exactly
        /// +2pt, confirming this is the single lever for a 2-line headline's one internal gap)
        /// — widened directly by the remaining measured deficit rather than guessed again.
        static let headlineLineSpacing: CGFloat = 17
    }
}

#Preview("paywall") {
    PaywallScreen()
        .environmentObject(SubscriptionService())
}
