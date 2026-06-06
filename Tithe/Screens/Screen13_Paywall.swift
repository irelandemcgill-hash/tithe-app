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

    @State private var isLoading = false
    @State private var showError = false
    @State private var errorMessage = ""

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
        TitheOnboardingScreen {
            VStack(spacing: 0) {
                Spacer().frame(height: 100)

                // Headline
                // Was: "14 days. Full access.\nNo commitment."
                // The "No commitment" promise contradicted the entire onboarding
                // arc — the user has just accepted real consequences, named
                // problematic apps, and agreed to consequences for breaks. The
                // reassurance framing belongs to a focus app, not to tithe.
                // The revised headline frames the trial as the first 14 days
                // of a commitment already made.
                Text("14 days to find out\nwhat you already decided.")
                    .font(TitheTypography.titleLarge)
                    .foregroundColor(TitheColors.cream)
                    .multilineTextAlignment(.center)
                    .lineSpacing(6)

                // Trial timeline removed. The countdown-style visualization
                // existed to manage anxiety about a surprise charge — anxiety
                // the prior "No commitment" headline manufactured. With the
                // headline reframed, the timeline has nothing to manage.
                // Trial expiration notifications still fire via NotificationService
                // (upsellDay11..upsellDay14), which is the right surface for
                // that functional reminder.

                Spacer().frame(height: 48)

                // Inline plan cards
                VStack(spacing: 12) {
                    // Monthly card
                    planCard(
                        title: "monthly",
                        price: monthlyProduct?.displayPrice ?? SubscriptionService.fallbackMonthlyPrice,
                        period: "/month",
                        detail: nil,
                        isSelected: selectedProduct?.id == SubscriptionService.monthlyProductID,
                        action: { selectedProduct = monthlyProduct }
                    )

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
                }

                Spacer()

                // CTA + fine print + restore
                VStack(spacing: 16) {
                    // Primary CTA
                    // Was: "Start my free trial"
                    // "Free" was doing reassurance work alongside "No commitment"
                    // — the trial is not free, it is 14 days before the
                    // consequence begins. The new label names the action
                    // without performing enthusiasm or borrowing standard
                    // SaaS onboarding language. Renders as "BEGIN THE PRACTICE"
                    // via .textCase(.uppercase).
                    Button {
                        TitheHaptics.action()
                        handlePurchase()
                    } label: {
                        ZStack {
                            Text("begin the practice")
                                .font(TitheTypography.bodyMedium)
                                .tracking(1.5)
                                .textCase(.uppercase)
                                .foregroundColor(TitheColors.espressoDeep)
                                .opacity(isLoading ? 0 : 1)

                            if isLoading {
                                ProgressView()
                                    .tint(TitheColors.espressoDeep)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(TitheColors.interactive)
                        .cornerRadius(TitheRadius.none)
                    }
                    .disabled(isLoading)

                    // Fine print
                    Text(finePrintText)
                        .font(TitheTypography.captionSmall)
                        .foregroundColor(TitheColors.cream.opacity(TitheOpacity.muted))
                        .multilineTextAlignment(.center)
                        .lineSpacing(3)
                        .padding(.horizontal, 8)

                    // Restore Purchases
                    Button {
                        Task {
                            isLoading = true
                            await subscriptionService.restore()
                            isLoading = false
                            // If restore reveals an active subscription, advance
                            if subscriptionService.isSubscribed {
                                advancePastPaywall()
                            }
                        }
                    } label: {
                        Text("Restore purchases")
                            .font(TitheTypography.captionLarge)
                            .foregroundColor(TitheColors.cream.opacity(TitheOpacity.medium))
                    }
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 48)
            }
        }
        .task {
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
            if subscriptionService.isSubscribed {
                advancePastPaywall()
                return
            }
            // Default to monthly
            if selectedProduct == nil {
                selectedProduct = monthlyProduct ?? subscriptionService.products.first
            }
        }
        .onChange(of: subscriptionService.products) { _, products in
            if selectedProduct == nil {
                selectedProduct = products.first(where: { $0.id == SubscriptionService.monthlyProductID })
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
        // Auto-advance if subscription becomes active
        .onChange(of: subscriptionService.isSubscribed) { _, isSubscribed in
            if isSubscribed {
                advancePastPaywall()
            }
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

    private func planCard(
        title: String,
        price: String,
        period: String,
        detail: String?,
        isSelected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: {
            TitheHaptics.tap()
            action()
        }) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(TitheTypography.bodyMedium)
                        .foregroundColor(isSelected ? TitheColors.cream : TitheColors.cream.opacity(TitheOpacity.heavy))

                    if let detail = detail {
                        Text(detail)
                            .font(TitheTypography.captionLarge)
                            .foregroundColor(TitheColors.interactive.opacity(TitheOpacity.intense))
                    }
                }

                Spacer()

                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    Text(price)
                        .font(TitheTypography.ctaLarge)
                        .foregroundColor(isSelected ? TitheColors.cream : TitheColors.cream.opacity(TitheOpacity.heavy))

                    Text(period)
                        .font(TitheTypography.captionLarge)
                        .foregroundColor(TitheColors.cream.opacity(TitheOpacity.disabled))
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 18)
            .overlay(
                Rectangle()
                    .strokeBorder(
                        isSelected ? TitheColors.interactive : TitheColors.cream.opacity(TitheOpacity.light),
                        lineWidth: isSelected ? 1.5 : 1
                    )
            )
        }
        .padding(.horizontal, 32)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        // "Choose" over "select" — human language vs software language.
        .accessibilityHint("double tap to choose this plan")
        .animation(TitheAnimation.quick, value: isSelected)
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
