import SwiftUI
import StoreKit

// MARK: - Screen 13 — Paywall (Onboarding Redesign Task 16 — node-paywall.html,
// §L.1)
//
// Full rebuild off the deprecated AppColor/AppFont/filled-pill-button/
// espresso-ground-wrapper system — this was the one remaining onboarding
// screen on it (the delta report's own finding: no "Onboarding Redesign
// Task N" header existed on this file, unlike every sibling). Onto
// `TitheDark`/`TitheType`, the same dark family
// `EarlyExitDecisionView`/`ExitConfirmView` already ship on: flat
// `TitheDark.gateGround` ("#1E1515", matching those two
// screens' identical ground — no dedicated grain evidence for THIS node, so
// `ExitGateGrain()` reuse is a judgment call, same posture those two views'
// own header already documents for exitPending/exitConfirm), back chevron
// kept, headline LEFT-aligned (not centered like amountFuture/amountCause/
// fitTarget), two flat plan cards (Annual selected-by-default/pre-filled,
// Monthly unselected), footnote, filled CTA.
//
// CONSTRAINT (money-path, hard gate): `SubscriptionService`/StoreKit product
// loading, `handlePurchase()`, `purchase()`, `restore()`, the
// `.task`/`.onChange` entitlement wiring, the DEBUG bypass, and the
// products-unavailable retry state are UNTOUCHED below — this is a
// presentation re-skin only. Every price string renders live
// (`annualProduct?.displayPrice ?? SubscriptionService.fallbackAnnualPrice`,
// same for monthly) — the node's own card-price numerals are the export
// tool's own placeholder text, never hardcoded here.
//
// Two flagged calls, FOUNDER VETO PENDING (§L.1, dated 2026-09-01), each
// pinned behind a single `CopyBank.OnboardingRedesignPaywall` constant so a
// veto is a one-string swap:
//   1. CTA — "Start the trial" (`startTrialCTA`), built to the node per
//      §L.1's own instruction pending a founder read against OB-4's
//      "begin the practice" exception. See that constant's doc comment.
//   2. Footnote — the node's short compliance-adjacent line is DELIBERATELY
//      NOT adopted; the existing dynamic `finePrintText` below (OB-4's
//      standing compliance-disclosure ruling) renders unchanged, verbatim,
//      same string/same logic as shipped. See `CopyBank
//      .OnboardingRedesignPaywall`'s own header comment for the full
//      reasoning — this is a documented non-adoption, not a silent drop.

struct Screen13_Paywall: View {
    @EnvironmentObject var state: OnboardingState
    @EnvironmentObject var subscriptionService: SubscriptionService
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var isLoading = false
    @State private var showError = false
    @State private var errorMessage = ""

    /// Guards the products-unavailable retry against double-taps while a
    /// re-fetch is in flight.
    @State private var isRetryingProducts = false

    /// The product selected for purchase. Defaults to annual (below).
    @State private var selectedProduct: Product? = nil

    /// Guards against advancing past the paywall more than once. Several
    /// success paths can fire (already-entitled on entry, purchase success,
    /// the isSubscribed onChange, restore); all funnel through
    /// advancePastPaywall() so the user never skips a screen or gets stranded.
    @State private var hasAdvanced = false

    private var monthlyProduct: Product? {
        subscriptionService.products.first(where: { $0.id == SubscriptionService.monthlyProductID })
    }

    private var annualProduct: Product? {
        subscriptionService.products.first(where: { $0.id == SubscriptionService.annualProductID })
    }

    /// Card corner radius — the node's own `border-radius: 22px`
    /// (`data-dc-tpl="220"`), a size this house's `Radius` ladder
    /// (chip6/icon9/card12/panel14/pill999) does not carry a rung for.
    /// Named locally rather than added to that shared enum for one screen's
    /// single value — same judgment `ExitGateLayout.heroHalfHeight` already
    /// makes for its own one-screen pixel constant.
    private static let cardRadius: CGFloat = 22

    var body: some View {
        ZStack(alignment: .topLeading) {
            TitheDark.gateGround.ignoresSafeArea()
            ExitGateGrain()

            // Scroll container (2026-07-08 AX5 sweep, F4, carried forward
            // from the pre-rebuild screen): at the largest type size the
            // price was unreadable and the CTA sat below the fold. House
            // pattern (ExitConfirmView/EarlyExitDecisionView's own
            // `ExitGateBody`): minHeight pins content to the viewport at
            // standard sizes (basedOnSize = no scroll, no bounce there); at
            // accessibility sizes the content grows past the viewport and
            // simply scrolls. Purchase, product-loading, and alert logic
            // are untouched — this is layout only.
            GeometryReader { geo in
                ScrollView(showsIndicators: false) {
                    paywallContent
                        .frame(minHeight: geo.size.height)
                }
                .scrollBounceBehavior(.basedOnSize)
            }

            // Back chevron — pinned above the scroll content (does not
            // scroll away), same TitheDark family control the statement
            // screens share (`StatementChrome.swift`).
            StatementBackButton(action: { state.goBack() })
        }
        .task {
            // DEBUG bypass: the Xcode scheme's StoreKit test configuration is
            // not set on the sim (audit Tier 2 item), so sandbox purchases hang
            // and the user is stranded here. Advance immediately in Debug so
            // local development and demo recordings clear the paywall. Forward
            // arrival only — Back nav still lets a user return to review. This
            // block is compiled out of Release builds; production users always
            // see the paywall.
            #if DEBUG
            if !state.lastNavigationWasBack {
                advancePastPaywall()
                return
            }
            #endif
            if subscriptionService.products.isEmpty {
                await subscriptionService.setup()
            } else {
                // Products were already loaded (e.g. SubscriptionService.setup ran
                // at launch), so the block above is skipped. Still refresh the
                // entitlement state on entry — otherwise isSubscribed can be stale
                // (false) for an already-entitled user, who then gets stranded on
                // the paywall and hits StoreKit's "you're currently subscribed" wall.
                await subscriptionService.refreshSubscriptionStatus()
            }
            // If the user already holds an active entitlement when they reach
            // this screen (common on re-entry — a reinstall/re-onboard with an
            // active App Store subscription, or a persisted StoreKit-testing
            // trial), advance immediately so they are not stranded here.
            // Forward arrival only — auto-advancing when the user navigated
            // Back onto the paywall would bounce them forward again and make
            // every screen before the paywall unreachable (same pattern as
            // Screen3_SignIn's onAppear guard).
            if subscriptionService.isSubscribed && !state.lastNavigationWasBack {
                advancePastPaywall()
                return
            }
            // Default to annual — "annual preferred" is house law, and the
            // node's own first/selected card is Annual. Monthly stays one
            // tap away with its full price shown.
            if selectedProduct == nil {
                selectedProduct = annualProduct ?? subscriptionService.products.first
            }
        }
        .onChange(of: subscriptionService.products) { _, products in
            if selectedProduct == nil {
                selectedProduct = products.first(where: { $0.id == SubscriptionService.annualProductID })
                    ?? products.first
            }
        }
        // Alert title was "Purchase Failed" — payment-terminal register. CMO
        // revision names what happened without assigning failure to the user
        // or performing alarm. Message body comes from StoreKit upstream and
        // is not Tithe-authored. Dismiss button stays "OK" (universal, and
        // making a dismissal precious would be the wrong move).
        .alert("something interrupted", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
        // Auto-advance if subscription becomes active — forward flow only.
        // After a Back navigation, the entitlement refresh in .task can flip
        // isSubscribed and would otherwise bounce the user forward off the
        // screen they intentionally returned to. (A fresh purchase from this
        // screen still advances via handlePurchase → advancePastPaywall.)
        .onChange(of: subscriptionService.isSubscribed) { _, isSubscribed in
            if isSubscribed && !state.lastNavigationWasBack {
                advancePastPaywall()
            }
        }
    }

    private var paywallContent: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Clears the back-chevron overlay (44pt target + its own 8pt
            // leading/top padding). Judgment call — the node's own absolute
            // back button (top:64) and headline (inset top:124) don't map to
            // a real device's safe-area-relative layout 1:1; this value
            // gives the headline comfortable breathing room below the
            // chevron on every supported device.
            Spacer().frame(height: 76)

            // Font retargeted `title34` -> `title34Bold` (Task 18(c), dated
            // scope addition 2026-09-01): verified directly against this
            // screen's own node (`node-paywall.html` data-dc-tpl="79",
            // `font-weight:700;font-size:34px`) — the same node this
            // screen's Task 16 rebuild already reads its headline copy and
            // `Tracking.paywallHeadline34` from. Tracking is unchanged —
            // `title34Bold` carries no tracking of its own, same as
            // `title34`.
            Text(CopyBank.OnboardingRedesignPaywall.headline)
                .font(TitheType.title34Bold)
                .tracking(TitheType.Tracking.paywallHeadline34)
                .foregroundColor(TitheDark.ink)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .minimumScaleFactor(0.75)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)

            Spacer().frame(height: 28)

            // Two flat cards — Annual FIRST, pre-selected; Monthly second.
            // Named mutant (task brief): swapping this order (Monthly-then-
            // Annual) must fail `PaywallCopyTests`' order pin.
            VStack(spacing: 10) {
                planCard(
                    title: CopyBank.OnboardingRedesignPaywall.annualTitle,
                    detail: CopyBank.OnboardingRedesignPaywall.annualDetail,
                    price: annualProduct?.displayPrice ?? SubscriptionService.fallbackAnnualPrice,
                    isSelected: selectedProduct?.id == SubscriptionService.annualProductID,
                    action: { selectedProduct = annualProduct }
                )

                planCard(
                    title: CopyBank.OnboardingRedesignPaywall.monthlyTitle,
                    detail: CopyBank.OnboardingRedesignPaywall.monthlyDetail,
                    price: monthlyProduct?.displayPrice ?? SubscriptionService.fallbackMonthlyPrice,
                    isSelected: selectedProduct?.id == SubscriptionService.monthlyProductID,
                    action: { selectedProduct = monthlyProduct }
                )
            }
            // With no products the cards can never select — dim them so
            // they don't impersonate live controls (2026-07-11, found
            // on-device in the build-14 QA walk: empty products left the
            // cards unfillable and the CTA a silent no-op). Carried forward
            // unchanged from the pre-rebuild screen.
            .opacity(subscriptionService.productsUnavailable ? 0.45 : 1)
            .disabled(subscriptionService.productsUnavailable)

            // Store-unreachable state: name the condition and hand back a
            // retry instead of leaving the screen a dead end. Fires only
            // after a fetch attempt has come back empty — never during the
            // normal in-flight load. Carried forward unchanged.
            if subscriptionService.productsUnavailable {
                offlineState
                    .padding(.top, 12)
            }

            Spacer(minLength: 20)

            // CTA + fine print + restore
            VStack(spacing: 14) {
                ctaButton

                // Fine print — the KEPT dynamic compliance disclosure (see
                // file header, judgment call #2). ink.opacity(0.58) matches
                // the node's own footnote-role opacity
                // (`rgba(245,241,234,0.58)`) even though the STRING itself
                // is not adopted from the node.
                Text(finePrintText)
                    .font(TitheType.fineprint14)
                    .foregroundColor(TitheDark.ink.opacity(0.58))
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
                    .padding(.horizontal, 8)

                restoreButton
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 20)
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 38)
    }

    // MARK: - Fine Print (kept verbatim — OB-4, judgment call #2 above)

    /// Fine print disclosure. Keeps all legally required substance — timing,
    /// amount, period, cancellation path — in the brand voice register
    /// ("moves" rather than "will be charged", matching how the product
    /// talks about money everywhere else). UNCHANGED from the pre-rebuild
    /// screen (string and logic both) per this task's judgment call: the
    /// node's own shorter footnote states neither the price nor the
    /// recurring period, which reads as placeholder/editorial export-tool
    /// copy rather than a considered compliance substitution — this is the
    /// controlling source on this money-adjacent surface, not the node.
    ///
    /// Pricing fallback sources from `SubscriptionService.fallbackMonthlyPrice`
    /// (and the matching annual constant) — if App Store Connect pricing
    /// changes, update those constants once and every fallback surface in
    /// the app honors the new figure.
    private var finePrintText: String {
        if let product = selectedProduct {
            let isAnnual = product.id == SubscriptionService.annualProductID
            let period = isAnnual ? "year" : "month"
            return "after 14 days, \(product.displayPrice)/\(period) moves. cancel before then in settings."
        }
        return "after 14 days, \(SubscriptionService.fallbackMonthlyPrice)/month moves. cancel before then in settings."
    }

    // MARK: - Plan Card (node's two-card grammar, `data-dc-tpl="220"`)

    /// Flat card — filled (`TitheDark.ink`) + dark-on-light text when
    /// selected, transparent + hairline border when not. No radio: the node
    /// carries none — selection reads entirely through the fill/border/text
    /// swap, same as the node's own two states.
    private func planCard(
        title: String,
        detail: String,
        price: String,
        isSelected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        // At accessibility sizes the single HStack forces title+detail+price
        // into one row and the price clips — same AX5 finding the
        // pre-rebuild screen's own card layout already worked around
        // (2026-07-08 AX5 sweep, F4). The card goes vertical there instead;
        // standard sizes keep the node's own row layout.
        let cardLayout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6))
            : AnyLayout(HStackLayout(spacing: 14))

        let titleColor = isSelected ? TitheDark.inkOnBlue : TitheDark.ink
        let detailColor = isSelected ? TitheDark.inkOnBlue.opacity(0.66) : TitheDark.ink.opacity(0.6)

        return Button {
            TitheHaptics.selection()
            action()
        } label: {
            cardLayout {
                VStack(alignment: .leading, spacing: 5) {
                    Text(title)
                        .font(TitheType.planName18)
                        .foregroundColor(titleColor)

                    Text(detail)
                        .font(TitheType.planDetail14)
                        .foregroundColor(detailColor)
                }

                if !dynamicTypeSize.isAccessibilitySize {
                    Spacer(minLength: 8)
                }

                Text(price)
                    .font(TitheType.planPrice26)
                    .tracking(TitheType.Tracking.planPrice26)
                    .monospacedDigit()
                    .foregroundColor(titleColor)
            }
            .padding(20)
            .frame(maxWidth: .infinity)
            .background(
                isSelected ? TitheDark.ink : Color.clear,
                in: RoundedRectangle(cornerRadius: Self.cardRadius, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Self.cardRadius, style: .continuous)
                    .strokeBorder(isSelected ? TitheDark.ink : TitheDark.ink.opacity(0.24), lineWidth: 1)
            )
            .contentShape(RoundedRectangle(cornerRadius: Self.cardRadius, style: .continuous))
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.85))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title) plan, \(price), \(detail)")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityHint("Double tap to select this plan")
    }

    // MARK: - Store-unreachable state (carried forward, reskinned)

    private var offlineState: some View {
        VStack(spacing: 10) {
            Text("The App Store can't be reached, so the plans can't load.")
                .font(TitheType.planDetail14)
                .foregroundColor(TitheDark.ink70)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 8)

            Button {
                guard !isRetryingProducts else { return }
                Task {
                    isRetryingProducts = true
                    await subscriptionService.setup()
                    isRetryingProducts = false
                }
            } label: {
                Text(isRetryingProducts ? "Trying…" : "Try again")
                    .font(TitheType.planDetail14)
                    .foregroundColor(TitheDark.ink.opacity(0.78))
                    .padding(.vertical, 10)
                    .padding(.horizontal, 16)
            }
            .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
            .disabled(isRetryingProducts)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - CTA (filled pill)

    private var ctaButton: some View {
        Button {
            handlePurchase()
        } label: {
            ZStack {
                // Purchase-in-flight indicator — matches the sibling
                // in-app paywall's own established convention
                // (`Screens/Paywall/PaywallView.swift`) for this exact
                // money-path wait state. Distinct from the house's
                // "no loading spinners" screen-TRANSITION rule (CLAUDE.md
                // Animation Rules — transitions absorb wait states): a
                // StoreKit purchase sheet round-trip is not a navigation
                // transition, and Apple's own purchase sheet already owns
                // the primary wait affordance here.
                if isLoading {
                    ProgressView()
                        .tint(TitheDark.inkOnBlue)
                } else {
                    // Font retargeted `ctaLabel15` -> `ctaLabel17` (Task
                    // 18(b), dated scope addition 2026-09-01: this screen's
                    // CTA is explicitly named as one of the retargets, not
                    // left to the interim token). Sentence case, matching
                    // the established filled-pill convention this dark
                    // family already carries at `ExitConfirmView`'s primary
                    // CTA and `StatementContinueCTA` — same node grammar
                    // (`node-paywall.html` data-dc-tpl="261", 17px/700/
                    // 0.02em), same token, same retarget.
                    Text(CopyBank.OnboardingRedesignPaywall.startTrialCTA)
                        .font(TitheType.ctaLabel17)
                        .tracking(TitheType.Tracking.ctaLabel17)
                }
            }
            .foregroundColor(TitheDark.inkOnBlue)
            .frame(maxWidth: .infinity, minHeight: 58)
            .background(
                (selectedProduct == nil ? TitheDark.blue.opacity(0.4) : TitheDark.blue),
                in: Capsule()
            )
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.85))
        // isEnabled mirrors the pre-rebuild guard: with no selectable
        // product the primary must visibly disable — handlePurchase()'s
        // nil-guard alone is a silent no-op, the exact dead-CTA class the
        // 2026-07-11 finding named (build-16 sweep, code-review P0).
        .disabled(selectedProduct == nil || isLoading)
    }

    // MARK: - Restore Purchases

    /// Not present in the node's own markup (a marketing-mockup export, no
    /// restore affordance) but required functionality — App Store review
    /// guidelines require a visible restore path on any paywall. Kept,
    /// reskinned onto the TitheDark family's own quiet-text-button shape
    /// (`ExitConfirmView`'s "Go back" control), not the deprecated
    /// `QuietAction` (AppColor-based) this task migrates off of.
    private var restoreButton: some View {
        Button {
            Task {
                isLoading = true
                await subscriptionService.restore()
                isLoading = false
                // If restore reveals an active subscription, advance
                if subscriptionService.isSubscribed {
                    advancePastPaywall()
                } else if let restoreError = subscriptionService.purchaseError {
                    // A failed sync previously left this a silent
                    // dead-end tap. Reuse the purchase-path alert
                    // with the service-provided message.
                    errorMessage = restoreError
                    showError = true
                }
            }
        } label: {
            Text("Restore purchases")
                .font(TitheType.planDetail14)
                .foregroundColor(TitheDark.ink.opacity(0.78))
                .padding(.vertical, 10)
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
        .disabled(isLoading)
    }

    // MARK: - Purchase

    private func handlePurchase() {
        // Use selected product, fall back to monthly
        guard let product = selectedProduct ?? monthlyProduct else { return }
        isLoading = true
        Task {
            do {
                let outcome = try await subscriptionService.purchase(product)
                switch outcome {
                case .subscribed:
                    // Advance directly — do NOT rely solely on the isSubscribed
                    // onChange, which never fires if the user already held an
                    // entitlement. advancePastPaywall() is idempotent (guarded).
                    advancePastPaywall()
                case .pending:
                    // Awaiting approval (Ask to Buy / SCA). Tell the user it will
                    // finish on its own — the updates listener flips isSubscribed
                    // on approval and the onChange advances them automatically.
                    errorMessage = "Your purchase needs approval before it can finish. You'll continue automatically once it's confirmed. No need to buy again."
                    showError = true
                case .cancelled:
                    break
                }
            } catch {
                errorMessage = subscriptionService.purchaseError ?? error.localizedDescription
                showError = true
            }
            isLoading = false
        }
    }

    /// Leaves the paywall exactly once. Several success paths can trigger this
    /// (already-entitled on entry, purchase success, isSubscribed onChange,
    /// restore); the guard prevents advancing more than one screen.
    private func advancePastPaywall() {
        guard !hasAdvanced else { return }
        hasAdvanced = true
        state.advance()
    }
}

#Preview {
    Screen13_Paywall()
        .environmentObject(OnboardingState())
        .environmentObject(SubscriptionService())
}
