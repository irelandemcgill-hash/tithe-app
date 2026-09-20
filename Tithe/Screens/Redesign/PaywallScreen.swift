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
    /// Plan 3, Task 1 (G2, G4). The container's flow disables the pill while a request is in
    /// flight and while no product is available; the fixture route leaves it at `true`, so the
    /// reference capture is unchanged. Same additive shape as `LinkCheckingScreen`'s own
    /// `isPrimaryEnabled`.
    var isPrimaryEnabled: Bool = true
    /// W-3 / F1 (whole-plan review, 2026-09-19; FD-29). App Review Guideline 3.1.1 requires a
    /// restore control wherever an auto-renewing subscription is sold, and since the Release flip
    /// this screen IS the App Store paywall. `RedesignPaywallFlowModel.restore()` has handled all
    /// three outcomes since plan 3 Task 1 and nothing called it; `SettingsView` has no restore
    /// either, so a member who reinstalled had no way back to a subscription they already pay
    /// for. A no-op by default, so the fixture route needs no bridge.
    var restoreAction: () -> Void = {}
    /// False while a request is in flight (and before `prepare()` returns) — the model's own
    /// `restore()` guard, drawn. Deliberately NOT `isPrimaryEnabled`: that also goes false when
    /// no product is available, which is exactly the state a returning subscriber most needs the
    /// control in (the shipped screen keeps its own restore reachable there too,
    /// `Screen13_Paywall.swift:225-240`).
    var isRestoreEnabled: Bool = true
    /// Hunt #9 (2026-09-20). False only after a fetch attempt has come back empty — the shipped
    /// `productsUnavailable` state (`Screen13_Paywall.swift:180-208`). Defaulted `true` so the
    /// fixture route is byte-identical.
    var productsAvailable: Bool = true
    /// True only while "Try again" is refreshing — the shipped screens' own
    /// `isRetryingProducts` (`Screen13_Paywall.swift:230`).
    var isRetrying: Bool = false
    var retryAction: () -> Void = {}
    /// FD-130(c), landed per register §T addendum 14 ("paywall option A"). `SubscriptionService.
    /// isEligibleForTrial` (`SubscriptionService.swift:127,204-219`), read only by the
    /// pre-redesign paywall until now — so this screen used to tell every member "Fourteen days
    /// free" regardless of whether StoreKit will actually grant one. Wired the same way as every
    /// other input here (see `restoreAction` above): the screen takes a value,
    /// `RedesignPaywallFlow` supplies it from the live service, never a service call inside this
    /// file. Defaulted `true` so every existing call site (and reference capture) keeps today's
    /// sentence unless it opts in.
    var isEligibleForTrial: Bool = true
    /// FD-130(c), landed. App Review Guideline 3.1.2: both must be reachable from the purchase
    /// screen. Closures, not local sheet state — this screen presents nothing itself (see the
    /// file header's router-only note); `RedesignPaywallFlow` owns the two sheets, exactly as it
    /// owns `back()`/`restore()`.
    var termsAction: () -> Void = {}
    var privacyAction: () -> Void = {}
    /// Decision 2, drawn for `.planning/proposals/2026-09-20-paywall-open-decisions/` (FD-130(c),
    /// still open — nothing here is landed). NOT a production parameter: no init argument names
    /// it, so the only way to set it `true` is a direct property assignment from code in this
    /// module, and the only such call site is `DebugScreenRouter`'s `.paywall` case
    /// (`-titheSeedPaywallHeadlineCandidate b`), itself entirely `#if DEBUG`-fenced. Every other
    /// call site — every production route, every existing reference capture — leaves this `false`,
    /// so the branch's only DEFAULT for an ineligible member is the P-58a/P-59a candidate pair.
    ///
    /// Fix round 1 (review). NOT `#if DEBUG`-fenced, deliberately: `ConvergencePinTests.
    /// testThePaywallDrawsExactlyOneRestoreControlAndItIsInEveryBuild` (a pre-existing, App
    /// Review Guideline 3.1.1 pin) asserts this WHOLE FILE contains no `#if` at all, so the
    /// restore control can never be hidden behind a build flag — adding `#if DEBUG` here, even
    /// around something unrelated to restore, fails that pin file-wide. A plain, always-present
    /// `var` defaulting `false` is not itself a Release-safety problem (nothing here calls a
    /// DEBUG-only API), so it needs no fencing to compile correctly in Release — confirmed by a
    /// full Release build (`xcodebuild build -configuration Release`, this branch's own report).
    var debugHeadlineCandidateB: Bool = false

    /// Chained setter for `debugHeadlineCandidateB` above, not an init parameter, for the same
    /// reason that property is not one — its own doc comment names the single call site
    /// (`DebugScreenRouter`, entirely `#if DEBUG`-fenced) allowed to use this. A method rather
    /// than a bare property assignment only because the call site sits inside a `switch`
    /// expression, where a bare assignment statement does not type-check as a `View`. Not
    /// `#if DEBUG`-fenced either, for the same reason as the property above.
    func debugCandidateB(_ value: Bool) -> PaywallScreen {
        var copy = self
        copy.debugHeadlineCandidateB = value
        return copy
    }

    @State private var selection: RedesignPlan

    init(
        initialSelection: RedesignPlan = .annual,
        primaryAction: @escaping (RedesignPlan) -> Void = { _ in },
        backAction: @escaping () -> Void = {},
        isPrimaryEnabled: Bool = true,
        restoreAction: @escaping () -> Void = {},
        isRestoreEnabled: Bool = true,
        productsAvailable: Bool = true,
        isRetrying: Bool = false,
        retryAction: @escaping () -> Void = {},
        isEligibleForTrial: Bool = true,
        termsAction: @escaping () -> Void = {},
        privacyAction: @escaping () -> Void = {}
    ) {
        self.initialSelection = initialSelection
        self.primaryAction = primaryAction
        self.backAction = backAction
        self.isPrimaryEnabled = isPrimaryEnabled
        self.restoreAction = restoreAction
        self.isRestoreEnabled = isRestoreEnabled
        self.productsAvailable = productsAvailable
        self.isRetrying = isRetrying
        self.retryAction = retryAction
        self.isEligibleForTrial = isEligibleForTrial
        self.termsAction = termsAction
        self.privacyAction = privacyAction
        _selection = State(initialValue: initialSelection)
    }

    var body: some View {
        ZStack(alignment: .top) {
            TitheGroundScreen(ground: .dark, contentTop: .standard, gutter: .dense, justify: .top) {
                VStack(alignment: .leading, spacing: Metrics.gap) {
                    Text(resolvedHeadline)
                        .font(TitheTypography.headlineBold)
                        .tracking(TitheTypography.RedesignTracking.headlineBold)
                        .foregroundStyle(TitheColors.creamInk)
                        .titheLineBox(.headlineBold)
                    // Hunt #9 fix round 1 (2026-09-20; ruling T3-1 — supersedes the plan's own
                    // state matrix, which said "cards dimmed"). A dimmed price is still a stated
                    // price, and these were the FALLBACK constants, not a loaded product: the
                    // controller's review of `paywall-unreachable.png` caught it. The house rule
                    // is "empty modules disappear" (`CLAUDE.md` Do-NOT 8), not "empty modules
                    // fade" — so with no product the cards are not drawn at all, never merely
                    // dimmed. No layout invention beyond removing them: `storeNotice` below sits
                    // where the first card began, same leading inset the footnote already had.
                    if productsAvailable {
                        TithePlansBlock(plans: RedesignPlan.allCases, selection: $selection, priceLabel: priceLabel)
                            // H-5 (2026-09-07). `Tithe Prototype.dc.html:339` gives
                            // the plans wrapper its own `margin-top:8px` ON TOP OF
                            // the row gap; it was absent, so the whole plans block
                            // sat 9pt high. MEASURED on `reference/paywall.png` vs
                            // the build at 2x: the headline's two lines align to
                            // -0.5pt, and the first card's top edge was 219.0
                            // against the reference's 228.0.
                            .padding(.top, Metrics.plansMarginTop)
                    }
                    // "footnoteTight: true" (`Tithe Prototype.dc.html:1262`) — margin-top 0,
                    // sits directly under the plans block rather than being pushed to the
                    // bottom by the footnote's own default auto-margin (`00-SHELL.md`'s
                    // Footnote row). Confirmed against `reference/paywall.png`: the footnote
                    // sits right under the cards with a large empty gap before the CTA, not
                    // hugging the bottom.
                    if let footnote {
                        Text(footnote)
                            .font(TitheTypography.subtitleSmall)
                            .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.faint))
                            .titheLineBox(.subtitleSmall)
                    }
                    // Decision 1, drawn for `.planning/proposals/2026-09-20-paywall-open-decisions/`
                    // (FD-130(c), still open). `storeNotice` now sits BEFORE `legalLinksRow` — the
                    // controller's recommended order for the store-unreachable state: headline,
                    // then the notice a member actually needs to read, then "Try again", then the
                    // legal links. `storeNotice` draws nothing at all when `productsAvailable` is
                    // `true` (`@ViewBuilder` returns no view), so this reorder is INVISIBLE in the
                    // normal state — proven byte-identical against the pre-reorder capture
                    // (`captures/README.md`), not merely argued here.
                    //
                    // FD-130(c), landed (register §T addendum 14: "paywall option A"). Always
                    // drawn regardless of `productsAvailable`/`footnote`: Guideline 3.1.2 wants
                    // both links reachable from the purchase screen even in the
                    // store-unreachable state.
                    storeNotice
                    legalLinksRow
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
    /// substituted when Monthly is selected"). Hunt #9 (2026-09-20): a price the app does not
    /// have is not stated — no live product, no footnote at all, never the fallback constant
    /// dressed up as a live number.
    private var footnote: String? {
        guard productsAvailable else { return nil }
        let price = priceLabel(for: selection)
        let period = selection == .annual ? "a year" : "a month"
        return Self.footnoteText(price: price, period: period, isEligibleForTrial: isEligibleForTrial)
    }

    /// P-55 — FINAL 2026-09-20, founder: "P-55 yes" (register §T addendum 14). Pure and
    /// `static` so it is pinned without StoreKit or a rendered view (the same shape
    /// `PaywallLiveBridge`'s own pure mappings use). A member `SubscriptionService.
    /// isEligibleForTrial` already says cannot get the intro offer is never told "Fourteen days
    /// free" — only the compliance sentence remains, unchanged.
    static func footnoteText(price: String, period: String, isEligibleForTrial: Bool) -> String {
        let compliance = "\(price) \(period), renewing until you cancel. Cancel any time in Settings."
        guard isEligibleForTrial else { return compliance }
        return "Fourteen days free. Then \(compliance)"
    }

    /// Decision 2, drawn for `.planning/proposals/2026-09-20-paywall-open-decisions/` (FD-130(c),
    /// open — nothing here is landed). Pure and `static`, the same shape `footnoteText` above
    /// uses, so this is pinned without StoreKit or a rendered view. An ELIGIBLE member always
    /// reads `Copy.headline`, unchanged, FINAL — this branch touches nothing about that member.
    /// An INELIGIBLE member reads a PROPOSED candidate instead of a headline that promises a
    /// trial they cannot get: P-58a is the default, P-58b only when `debugCandidateB` is set (see
    /// `debugHeadlineCandidateB`'s own doc comment for the one call site that can do that).
    ///
    /// Fix round 1 (review, HIGH). `productsAvailable` gates this the same way `footnote` above
    /// already gates itself (`guard productsAvailable else { return nil }`):
    /// `SubscriptionService.checkTrialEligibility()` (`SubscriptionService.swift:208-219`) can
    /// only ever set `isEligibleForTrial` TRUE by looping over loaded `products` — with no
    /// products loaded (store unreachable) it never runs that loop and `isEligibleForTrial` sits
    /// at its `false` default (`SubscriptionService.swift:127`). So `isEligibleForTrial == false`
    /// while `productsAvailable == false` means eligibility is UNKNOWN, not "no" — drawing the
    /// proposed ineligible pair there would be wrong for a member who IS eligible and just hit a
    /// bad connection. The proposed pair only ever draws when the store answered AND said no.
    static func headlineText(isEligibleForTrial: Bool, productsAvailable: Bool, debugCandidateB: Bool = false) -> String {
        guard productsAvailable, !isEligibleForTrial else { return Copy.headline }
        return debugCandidateB ? Copy.headlineIneligibleB : Copy.headlineIneligibleA
    }

    /// Decision 2's CTA counterpart to `headlineText` above — same rule, same candidate pairing
    /// (P-59a default, P-59b only under `debugCandidateB`), same `productsAvailable` gate (fix
    /// round 1). An eligible member, or a member whose eligibility is still unknown because the
    /// store hasn't answered, always reads `Copy.cta`, unchanged, FINAL.
    static func ctaText(isEligibleForTrial: Bool, productsAvailable: Bool, debugCandidateB: Bool = false) -> String {
        guard productsAvailable, !isEligibleForTrial else { return Copy.cta }
        return debugCandidateB ? Copy.ctaIneligibleB : Copy.ctaIneligibleA
    }

    private var resolvedHeadline: String {
        Self.headlineText(isEligibleForTrial: isEligibleForTrial, productsAvailable: productsAvailable, debugCandidateB: debugHeadlineCandidateB)
    }

    private var resolvedCTA: String {
        Self.ctaText(isEligibleForTrial: isEligibleForTrial, productsAvailable: productsAvailable, debugCandidateB: debugHeadlineCandidateB)
    }

    /// Hunt #9 (2026-09-20). Both older paywalls name the condition and hand back a retry
    /// (`Screen13_Paywall.swift:223-240`, `PaywallView.swift:209-227`) — this one dimmed the CTA
    /// and said nothing. Same strings, the redesign's own quiet-action primitive, no failure
    /// colour.
    @ViewBuilder
    private var storeNotice: some View {
        if !productsAvailable {
            // Fix round 2 (2026-09-20, review finding 5). `VStack`'s own default alignment is
            // `.center`, so the notice and "Try again" rendered centered against each other and
            // against the headline even though the OUTER `.frame(alignment: .leading)` below
            // anchored the block itself to the leading edge — the same shape
            // `LinkCheckingScreen.noticeLine` gets right (`.multilineTextAlignment(.leading)` on
            // the text, `alignment: .leading` on the stack). Both are needed: this line for the
            // stack's children, `.multilineTextAlignment` below for the text itself.
            VStack(alignment: .leading, spacing: Metrics.noticeGap) {
                Text(Copy.storeUnreachable)
                    .font(TitheTypography.subtitleSmall)
                    .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.faint))
                    .titheLineBox(.subtitleSmall)
                    .fixedSize(horizontal: false, vertical: true)
                    .multilineTextAlignment(.leading)
                    .onAppear { TitheAccessibility.announce(Copy.storeUnreachable) }
                    // F12 (whole-plan review, 2026-09-20): `.onAppear` alone announces only
                    // once — a retry that fails again leaves this same notice on screen with
                    // no re-announcement, silent to VoiceOver the second time.
                    .onChange(of: isRetrying) { _, retrying in
                        if !retrying { TitheAccessibility.announce(Copy.storeUnreachable) }
                    }
                // `TitheQuietTextButton` wraps its label in its own `.frame(maxWidth: .infinity)`
                // with no alignment (default `.center`) — the shape `bottomCTA` below wants, a
                // quiet action centered under a full-width pill. Here the button is the SECOND
                // line of a leading-aligned block, not centered under anything, so `.fixedSize`
                // un-stretches it back to its own content width before the VStack places it —
                // the standard way to override a child's own internal `maxWidth: .infinity`.
                //
                // Fix round 3 (2026-09-20, review). Even un-stretched, the button's OWN
                // `.padding(.horizontal, Metrics.horizontalPadding)` insets its label 18pt from
                // the button's own leading edge, so the LABEL still sat 18pt right of the notice
                // text above it even though the two views' bounding boxes now shared a leading
                // edge. `TitheQuietTextButton` itself is unchanged (it is used centered elsewhere
                // — `bottomCTA`'s "Restore purchases" below, plus five other screens — and none of
                // those call sites are touched): the tap target keeps its full padded width and
                // height, and the whole control is shifted left by exactly that padding so the
                // LABEL's leading edge, not the tap target's, lands on the notice's.
                TitheQuietTextButton(title: isRetrying ? Copy.retrying : Copy.retry, action: retryAction)
                    .fixedSize(horizontal: true, vertical: false)
                    .padding(.leading, -TitheQuietTextButton.Metrics.horizontalPadding)
                    .disabled(isRetrying)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var bottomCTA: some View {
        VStack(spacing: Metrics.restoreGap) {
            TithePillButton(resolvedCTA, enabled: isPrimaryEnabled) { primaryAction(selection) }
            // W-3 / F1. ONE quiet text action under the primary, the shipped paywall's own
            // placement (`Screen13_Paywall.swift:280`, a `QuietAction` under the CTA and the
            // fine print) drawn with the redesign's existing text-button primitive rather than
            // a hand-rolled button: 44pt tall, `bodySmall` at the soft ink rung, no capsule and
            // no fill, so the CTA keeps the screen's one committed action.
            TitheQuietTextButton(title: Copy.restore, action: restoreAction)
                .disabled(!isRestoreEnabled)
        }
        .padding(.horizontal, TitheGroundScreen<EmptyView>.Metrics.gutterValue(for: .dense))
        .padding(.bottom, TitheSpacing.contentBottom)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .ignoresSafeArea()
    }

    /// FD-130(c), landed (register §T addendum 14: "paywall option A"). One row, directly under
    /// the compliance disclosure, in the scrolling content — not the pinned CTA footer, so it
    /// never competes with "Start the trial". Two `TitheQuietTextButton`s un-stretched from the
    /// primitive's own `maxWidth: .infinity`, the same idiom `storeNotice`'s retry control above
    /// already establishes on this file (comment there has the full reasoning) — un-stretch,
    /// then shift the whole row left by the button's own leading padding so "Terms of Service"'s
    /// label lands flush with the headline/footnote's leading edge above it. No middle dot, no
    /// hairline: the two labels' own 18pt internal padding on each side is the separation
    /// (`CLAUDE.md`: "separate concepts with layout").
    private var legalLinksRow: some View {
        HStack(spacing: 0) {
            TitheQuietTextButton(title: Copy.terms, action: termsAction)
                .fixedSize(horizontal: true, vertical: false)
            TitheQuietTextButton(title: Copy.privacy, action: privacyAction)
                .fixedSize(horizontal: true, vertical: false)
        }
        .padding(.leading, -TitheQuietTextButton.Metrics.horizontalPadding)
    }

    private enum Copy {
        static let headline = "Fourteen days, then you decide."
        static let cta = "Start the trial"
        /// PROPOSED, never final — Decision 2 of
        /// `.planning/proposals/2026-09-20-paywall-open-decisions/` (FD-130(c), open). The
        /// branch's DEFAULT ineligible-member headline: `headline`/`cta` above still promise a
        /// trial `isEligibleForTrial == false` says this member cannot get. Not in the copy
        /// register — drawn for the founder's pick, not queued for review.
        static let headlineIneligibleA = "Choose your plan." // PROPOSED P-58a
        /// PROPOSED, never final. Pairs with `headlineIneligibleA`.
        static let ctaIneligibleA = "Subscribe" // PROPOSED P-59a
        /// PROPOSED, never final — the (b) candidate. Reachable only through
        /// `debugHeadlineCandidateB` (see its own doc comment): no production default or
        /// parameter ever selects this pair.
        static let headlineIneligibleB = "Tithe, by the month or the year." // PROPOSED P-58b
        /// PROPOSED, never final. Pairs with `headlineIneligibleB`.
        static let ctaIneligibleB = "Continue" // PROPOSED P-59b
        /// Verbatim from the shipped paywall's own control (`Screen13_Paywall.swift:280`).
        /// Register row P-50, status `proposed` — the founder finalises it on this surface.
        static let restore = "Restore purchases"
        /// Hunt #9 (2026-09-20). Shipped verbatim, both older paywalls:
        /// `Screen13_Paywall.swift:225`, `PaywallView.swift:212`.
        static let storeUnreachable = "The App Store can't be reached, so the plans can't load."
        /// Shipped verbatim: `Screen13_Paywall.swift:230`.
        static let retry = "Try again"
        /// Shipped verbatim: `Screen13_Paywall.swift:230`.
        static let retrying = "Trying…"
        /// FD-130(c), landed. Verbatim from the shipped paywall's own controls
        /// (`PaywallView.swift:309,323`) — not new strings, so no register row.
        static let terms = "Terms of Service"
        static let privacy = "Privacy Policy"
    }

    private enum Metrics {
        /// `Tithe Prototype.dc.html:339` — `margin-top:8px` on the plans
        /// wrapper, which the row gap below does not include.
        static let plansMarginTop: CGFloat = 8
        /// W-3. The gap between the pill and the quiet restore action — the same 8pt
        /// `LinkCheckingScreen.Metrics.ctaGap` puts between its own pill and "I'll do this
        /// later", which is the redesign's existing pill-over-quiet-action pairing.
        static let restoreGap: CGFloat = 8
        /// Hunt #9 (2026-09-20). The shipped `VStack(spacing: 10)` around the notice and retry
        /// action, `Screen13_Paywall.swift:224`.
        static let noticeGap: CGFloat = 10
        static let gap: CGFloat = 20 // row override — matches CharityPickerScreen's own
        // "headline-to-block" gap precedent for a `04-*.md` row that names "gap 20"
        // REMOVED 2026-09-03 (line-height round): the ad-hoc line-spacing
        // nudge(s) this Metrics block carried are superseded by the ONE house
        // treatment, `.titheLineBox(_:)` — 02-TOKENS §3's own Line column
        // instead of a hand-tuned constant. Removed, not left as dead code.
    }
}

#Preview("paywall") {
    PaywallScreen()
        .environmentObject(SubscriptionService())
}
