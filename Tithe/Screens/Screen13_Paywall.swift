import SwiftUI
import StoreKit

// MARK: - Screen 13 — Paywall / Trial Timeline
// "14 days. Full access. No commitment."
// Trial timeline visualization (3 nodes connected by interactive-color line).
// Plan cards shown inline (monthly + annual). Monthly pre-selected.
// "Start My Free Trial" CTA below plans.
// Fine print + Restore Purchases link.
// No progress bar. Back button visible.

struct Screen13_Paywall: View {
    @EnvironmentObject var state: OnboardingState
    @EnvironmentObject var subscriptionService: SubscriptionService
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// The plan price is a display numeral — Rule #10 (AppDesignSystem) says
    /// display faces are Dynamic-Type-managed at the call site. ScaledMetric
    /// gives it controlled headline-tracked scaling instead of the custom
    /// font's unbounded default; at the base size this is exactly 22.
    @ScaledMetric(relativeTo: .headline) private var planPriceSize: CGFloat = 22

    @State private var isLoading = false
    @State private var showError = false
    @State private var errorMessage = ""

    /// Guards the products-unavailable retry against double-taps while a
    /// re-fetch is in flight.
    @State private var isRetryingProducts = false

    /// The product selected for purchase. Defaults to monthly.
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

    var body: some View {
        ZStack {
            // UI 2.0 "Espresso" commitment ground — the membership moment shares
            // the register of Your Tithe (06): dusk-espresso, pale-blue display,
            // cream body, a champagne CreamPill primary.
            CommitmentCover()

            // Scroll container (2026-07-08 AX5 sweep, F4): at the largest type
            // size the price was unreadable and the subscribe CTA sat below the
            // fold — on the screen where the member agrees to pay. House
            // pattern (ExitConfirmView): minHeight pins the content to the
            // viewport at standard sizes so the Spacers keep today's exact
            // composition (basedOnSize = no scroll, no bounce there); at
            // accessibility sizes the content grows past the viewport and
            // simply scrolls. Purchase, product-loading and alert logic are
            // untouched — this is layout only.
            GeometryReader { geo in
                ScrollView(showsIndicators: false) {
                    paywallContent
                        .frame(minHeight: geo.size.height)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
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
            // Default to annual — "annual preferred" is house law; monthly
            // stays one tap away with its full price shown.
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
            VStack(spacing: 0) {
                PageHeader(surface: .dark, showsWordmark: false, onBack: { state.goBack() })
                    .padding(.top, Space.top)

                Spacer().frame(height: 8)

                // Headline
                // Was: "14 days. Full access.\nNo commitment."
                // The "No commitment" promise contradicted the entire onboarding
                // arc — the user has just accepted real consequences, named
                // problematic apps, and agreed to consequences for breaks. The
                // reassurance framing belongs to a focus app, not to tithe.
                // The revised headline frames the trial as the first 14 days
                // of a commitment already made.
                // Dynamic-Type cap + scale floor on the display face (Rule #10;
                // F4 named the mid-word headline break — same recipe as
                // Screen1/Screen2/SessionSetup). No effect at standard sizes.
                AppText.displayTitle("14 days to find out\nwhat you already decided.", color: AppColor.blue)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .minimumScaleFactor(0.75)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    .padding(.horizontal, Space.xl)

                // Trial timeline removed. The countdown-style visualization
                // existed to manage anxiety about a surprise charge — anxiety
                // the prior "No commitment" headline manufactured. With the
                // headline reframed, the timeline has nothing to manage.
                // Trial expiration notifications still fire via NotificationService
                // (upsellDay11..upsellDay14), which is the right surface for
                // that functional reminder.

                Spacer().frame(height: 48)

                // Inline plan cards — annual FIRST and pre-selected
                // (2026-07-06: aligns this screen with PaywallView's
                // annual-recommended presentation; the two paywalls had
                // diverged, which made the annual-mix model depend on which
                // screen a member happened to hit. Order and default only —
                // every word of copy unchanged; both prices fully shown.)
                VStack(spacing: 12) {
                    // Annual card
                    // Detail line was: "4 months free"
                    // Discount framing imported SaaS plan-comparison energy
                    // into a brand that explicitly refuses it. The user choosing
                    // annual is not making a math choice; they are choosing a
                    // commitment shape. The new detail names that posture
                    // without comparing prices. The price differential stays
                    // visible structurally ($79.99/year vs $9.99/month).
                    planCard(
                        title: "annual",
                        price: annualProduct?.displayPrice ?? SubscriptionService.fallbackAnnualPrice,
                        period: "/year",
                        detail: "for the decided",
                        isSelected: selectedProduct?.id == SubscriptionService.annualProductID,
                        action: { selectedProduct = annualProduct }
                    )

                    // Monthly card
                    planCard(
                        title: "monthly",
                        price: monthlyProduct?.displayPrice ?? SubscriptionService.fallbackMonthlyPrice,
                        period: "/month",
                        detail: nil,
                        isSelected: selectedProduct?.id == SubscriptionService.monthlyProductID,
                        action: { selectedProduct = monthlyProduct }
                    )
                }
                // With no products the cards can never select — dim them so
                // they don't impersonate live controls (2026-07-11, found
                // on-device in the build-14 QA walk: empty products left the
                // radios unfillable and the CTA a silent no-op).
                .opacity(subscriptionService.productsUnavailable ? 0.45 : 1)
                .disabled(subscriptionService.productsUnavailable)

                // Store-unreachable state: name the condition and hand back a
                // retry instead of leaving the screen a dead end. Fires only
                // after a fetch attempt has come back empty — never during the
                // normal in-flight load.
                if subscriptionService.productsUnavailable {
                    VStack(spacing: 10) {
                        Text("The App Store can't be reached, so the plans can't load.")
                            .font(AppFont.bodySmall)
                            .foregroundColor(AppColor.cream72)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 8)
                        QuietAction(title: isRetryingProducts ? "Trying…" : "Try again", surface: .dark) {
                            guard !isRetryingProducts else { return }
                            Task {
                                isRetryingProducts = true
                                await subscriptionService.setup()
                                isRetryingProducts = false
                            }
                        }
                        .disabled(isRetryingProducts)
                    }
                    .padding(.top, 12)
                }

                Spacer()

                // CTA + fine print + restore
                VStack(spacing: 14) {
                    // Primary CTA
                    // Was: "Start my free trial"
                    // "Free" was doing reassurance work alongside "No commitment"
                    // — the trial is not free, it is 14 days before the
                    // consequence begins. The new label names the action
                    // without performing enthusiasm or borrowing standard
                    // SaaS onboarding language. Renders as "BEGIN THE PRACTICE"
                    // via CreamPill's uppercase treatment — the champagne primary
                    // on the espresso ground (the one committed action).
                    // isEnabled mirrors PaywallView's guard: with no
                    // selectable product the primary must visibly disable —
                    // handlePurchase()'s nil-guard alone is a silent no-op,
                    // the exact dead-CTA class the 2026-07-11 finding named
                    // (build-16 sweep, code-review P0).
                    CreamPill(
                        title: "begin the practice",
                        isEnabled: selectedProduct != nil,
                        isLoading: isLoading
                    ) {
                        handlePurchase()
                    }

                    // Fine print — cream72, not cream40: this is the
                    // subscription-compliance disclosure (timing, amount,
                    // cancellation path), and cream40 on espresso sat below
                    // AA for 13.5pt text (2026-07-08 a11y batch, item 16).
                    Text(finePrintText)
                        .font(AppFont.bodySmall)
                        .foregroundColor(AppColor.cream72)
                        .multilineTextAlignment(.center)
                        .lineSpacing(3)
                        .padding(.horizontal, 8)

                    // Restore Purchases
                    QuietAction(title: "Restore purchases", surface: .dark) {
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
                    }
                }
                .padding(.horizontal, Space.xl)
                .padding(.bottom, Space.xxl)
            }
    }

    // MARK: - Fine Print

    /// Fine print disclosure. Keeps all legally required substance — timing,
    /// amount, period, cancellation path — but shifts the register from
    /// contract notice to brand voice. "Moves" rather than "will be charged"
    /// matches how the product itself talks about money everywhere else
    /// (money moves to charity / to savings / as consequence).
    ///
    /// Pricing fallback now sources from `SubscriptionService.fallbackMonthlyPrice`
    /// (and the matching annual constant) — closes the CMO-flagged structural
    /// question 2 from the Paywall positioning review. If App Store Connect
    /// pricing changes, update those constants once and every fallback
    /// surface in the app honors the new figure.
    private var finePrintText: String {
        if let product = selectedProduct {
            let isAnnual = product.id == SubscriptionService.annualProductID
            let period = isAnnual ? "year" : "month"
            return "after 14 days, \(product.displayPrice)/\(period) moves. cancel before then in settings."
        }
        return "after 14 days, \(SubscriptionService.fallbackMonthlyPrice)/month moves. cancel before then in settings."
    }

    // MARK: - Plan Card

    /// Plan option on the espresso ground: champagne name + optional detail,
    /// cream price, and a trailing radio whose selected state fills oxblood
    /// inside a champagne ring (the lone accent). Selection also brightens the
    /// translucent cream surface and switches the hairline border to champagne,
    /// so the chosen plan reads even where oxblood-on-espresso would be low
    /// contrast.
    private func planCard(
        title: String,
        price: String,
        period: String,
        detail: String?,
        isSelected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        // At accessibility sizes the single HStack forced title+detail+price+
        // radio into one row and the price rendered clipped ("…/ y…") — the
        // card goes vertical there instead (2026-07-08 AX5 sweep, F4; same
        // AnyLayout device as ExitConfirmView's amount row). Standard sizes
        // keep the exact shipped row.
        let cardLayout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Space.xs))
            : AnyLayout(HStackLayout(spacing: 14))
        return Button {
            TitheHaptics.selection()
            action()
        } label: {
            cardLayout {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(AppFont.labelStrong)
                        .foregroundColor(AppColor.champagne)

                    if let detail = detail {
                        Text(detail)
                            .font(AppFont.bodySmall)
                            .foregroundColor(AppColor.cream72)
                    }
                }

                if !dynamicTypeSize.isAccessibilitySize {
                    Spacer(minLength: 8)
                }

                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    // ScaledMetric-managed display numeral (item 15) — renders
                    // at exactly 22 at the base size; fixedSize stops the
                    // custom font from double-scaling on top of the metric.
                    Text(price)
                        .font(.custom(AppFont.blackFace, fixedSize: planPriceSize))
                        .monospacedDigit()
                        .foregroundColor(AppColor.cream)

                    // cream72, not cream40 — "/year" qualifies the price the
                    // member is agreeing to; below-AA contrast was the wrong
                    // tradeoff on the money row (item 16).
                    Text(period)
                        .font(AppFont.bodySmall)
                        .foregroundColor(AppColor.cream72)
                }

                planRadio(isSelected: isSelected)
            }
            .padding(Space.md)
            .frame(maxWidth: .infinity)
            .background(
                AppColor.cream.opacity(isSelected ? 0.12 : 0.05),
                in: RoundedRectangle(cornerRadius: Radius.panel, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Radius.panel, style: .continuous)
                    .strokeBorder(isSelected ? AppColor.champagne : AppColor.cream22,
                                  lineWidth: isSelected ? 1.5 : 1)
            )
            .contentShape(RoundedRectangle(cornerRadius: Radius.panel, style: .continuous))
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.85))
        .padding(.horizontal, Space.xl)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title) plan, \(price)\(period)\(detail.map { ", \($0)" } ?? "")")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityHint("Double tap to select this plan")
    }

    private func planRadio(isSelected: Bool) -> some View {
        ZStack {
            Circle()
                .strokeBorder(isSelected ? AppColor.champagne : AppColor.cream40, lineWidth: 1.5)
                .frame(width: 22, height: 22)
            if isSelected {
                Circle().fill(AppColor.oxblood).frame(width: 12, height: 12)
            }
        }
        // Through the house gate (item 17): press token (0.13 ease-out) in
        // place of the raw 0.12 curve, collapsing to instant under Reduce
        // Motion — the raw .animation bypassed that entirely.
        .animation(AppMotion.gated(AppMotion.press, reduceMotion: reduceMotion), value: isSelected)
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
