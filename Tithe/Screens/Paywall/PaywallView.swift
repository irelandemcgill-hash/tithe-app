import SwiftUI
import StoreKit

// MARK: - PaywallView

/// Full custom paywall screen — the membership invitation.
///
/// Two modes:
/// - `.newUser`: Trial offer visible, trial sub-copy on cards.
/// - `.expired`: "Your trial has ended" header + "View my history" link.
///
/// Locked copy decisions (from CONTEXT.md):
/// - Headline: "Not everyone stays. You should."
/// - CTA: "Accept my invitation."
/// - Annual card on top with "Recommended" badge and "4 months free".
struct PaywallView: View {

    @EnvironmentObject var subscriptionService: SubscriptionService

    @State private var selectedProduct: Product? = nil
    @State private var isLoading = false
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var showLedger = false
    @State private var showTerms = false
    @State private var showPrivacy = false

    /// Guards the products-unavailable retry against double-taps while a
    /// re-fetch is in flight.
    @State private var isRetryingProducts = false

    @Environment(\.colorScheme) private var colorScheme

    private var isExpiredMode: Bool {
        subscriptionService.trialExpired
    }

    private var annualProduct: Product? {
        subscriptionService.products.first(where: { $0.id == SubscriptionService.annualProductID })
    }

    private var monthlyProduct: Product? {
        subscriptionService.products.first(where: { $0.id == SubscriptionService.monthlyProductID })
    }

    var body: some View {
        ZStack {
            backgroundLayer

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    Spacer().frame(height: 48)

                    // Logo
                    TitheLogo(size: 28, color: TitheColors.primaryText)

                    Spacer().frame(height: 40)

                    // Headline + subtitle
                    headerSection

                    Spacer().frame(height: 36)

                    // Plan cards
                    planCardsSection
                        .padding(.horizontal, 24)

                    Spacer().frame(height: 28)

                    // CTA button
                    ctaSection
                        .padding(.horizontal, 24)

                    Spacer().frame(height: 20)

                    // Restore + legal links
                    footerLinks

                    Spacer().frame(height: 40)
                }
            }
        }
        .alert("Purchase Failed", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
        .sheet(isPresented: $showLedger) {
            NavigationStack {
                LedgerView()
            }
            .titheTypeCeiling()
        }
        .sheet(isPresented: $showTerms) {
            NavigationStack {
                TermsOfServiceView()
            }
            .titheTypeCeiling()
        }
        .sheet(isPresented: $showPrivacy) {
            NavigationStack {
                PrivacyPolicyView()
            }
            .titheTypeCeiling()
        }
        .task {
            if subscriptionService.products.isEmpty {
                await subscriptionService.setup()
            }
            // No default selection — user makes an active choice.
            // Cards show "Recommended" badge on annual to guide without presuming.
        }
    }

    // MARK: - Background

    private var backgroundLayer: some View {
        ZStack {
            TitheColors.background
                .ignoresSafeArea()

            RadialGradient(
                gradient: Gradient(colors: [
                    TitheColors.interactive.opacity(colorScheme == .dark ? 0.18 : 0.08),
                    Color.clear
                ]),
                center: .top,
                startRadius: 0,
                endRadius: 500
            )
            .ignoresSafeArea()

            RadialGradient(
                gradient: Gradient(colors: [
                    TitheColors.interactive.opacity(colorScheme == .dark ? 0.05 : 0.04),
                    Color.clear
                ]),
                center: .bottomLeading,
                startRadius: 0,
                endRadius: 400
            )
            .ignoresSafeArea()
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(spacing: 14) {
            if isExpiredMode {
                Text("Your trial has ended.")
                    .font(TitheTypography.bodyMedium)
                    .foregroundColor(TitheColors.secondaryText)
                    .tracking(0.3)
            }

            Text("Not everyone stays.\nYou should.")
                .font(TitheTypography.headlineLarge)
                .foregroundColor(TitheColors.primaryText)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)

            Text("Fourteen days of directed attention.\nThe data is yours either way.")
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.secondaryText)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 32)
        }
        .padding(.horizontal, 24)
    }

    // MARK: - Plan Cards

    private var planCardsSection: some View {
        VStack(spacing: 12) {
            // Annual — top, recommended
            if let annual = annualProduct {
                PlanCardView(
                    product: annual,
                    isRecommended: true,
                    badgeText: "Recommended",
                    savingsText: "4 months free",
                    isEligibleForTrial: subscriptionService.isEligibleForTrial,
                    isSelected: selectedProduct?.id == annual.id,
                    onSelect: { selectedProduct = annual }
                )
            } else {
                planCardPlaceholder(title: "Annual", price: SubscriptionService.fallbackAnnualPrice, isRecommended: true)
            }

            // Monthly — below, understated
            if let monthly = monthlyProduct {
                PlanCardView(
                    product: monthly,
                    isRecommended: false,
                    badgeText: nil,
                    savingsText: nil,
                    isEligibleForTrial: subscriptionService.isEligibleForTrial,
                    isSelected: selectedProduct?.id == monthly.id,
                    onSelect: { selectedProduct = monthly }
                )
            } else {
                planCardPlaceholder(title: "Monthly", price: SubscriptionService.fallbackMonthlyPrice, isRecommended: false)
            }

            // Store-unreachable state (2026-07-11, found on-device in the
            // build-14 QA walk): a failed product fetch used to leave the
            // skeleton rows up forever with a disabled CTA and no
            // explanation. Name the condition and hand back a retry.
            if subscriptionService.productsUnavailable {
                VStack(spacing: 8) {
                    Text("The App Store can't be reached, so the plans can't load.")
                        .font(TitheTypography.bodySmall)
                        .foregroundColor(TitheColors.secondaryText)
                        .multilineTextAlignment(.center)
                    Button(action: retryProducts) {
                        Text(isRetryingProducts ? "Trying…" : "Try again")
                            .font(TitheTypography.bodySmall)
                            .foregroundColor(TitheColors.interactive)
                            .underline()
                    }
                    .buttonStyle(.plain)
                    .disabled(isRetryingProducts)
                }
                .padding(.top, 4)
            }
        }
    }

    private func retryProducts() {
        guard !isRetryingProducts else { return }
        Task {
            isRetryingProducts = true
            await subscriptionService.setup()
            isRetryingProducts = false
        }
    }

    // Skeleton card shown while products load
    private func planCardPlaceholder(title: String, price: String, isRecommended: Bool) -> some View {
        HStack {
            Text(title)
                .font(TitheTypography.headlineSmall)
                .foregroundColor(TitheColors.primaryText)
            Spacer()
            Text(price)
                .font(TitheTypography.headlineMedium)
                .foregroundColor(TitheColors.secondaryText)
        }
        .padding(isRecommended ? 20 : 16)
        .background(TitheColors.surface.opacity(TitheOpacity.disabled))
        .cornerRadius(isRecommended ? TitheRadius.cardEmphasis : TitheRadius.card)
        .redacted(reason: .placeholder)
    }

    // MARK: - CTA

    private var ctaSection: some View {
        VStack(spacing: 16) {
            Button(action: handlePurchase) {
                ZStack {
                    RoundedRectangle(cornerRadius: TitheSpacing.radiusPill)
                        .fill(TitheColors.accent)

                    if isLoading {
                        ProgressView()
                            .tint(TitheColors.accentForeground)
                    } else {
                        Text("Accept my invitation.")
                            .font(TitheTypography.ctaLarge)
                            .foregroundColor(TitheColors.accentForeground)
                            .tracking(0.3)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 60)
            }
            .disabled(isLoading || selectedProduct == nil)
            .buttonStyle(.plain)
            .accessibilityLabel("Accept my invitation, subscribe to Tithe")

            // View my history (expired mode only)
            if isExpiredMode {
                Button(action: { showLedger = true }) {
                    Text("View my history")
                        .font(TitheTypography.bodySmall)
                        .foregroundColor(TitheColors.interactive)
                        .underline()
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Footer Links

    private var footerLinks: some View {
        VStack(spacing: 12) {
            Button(action: handleRestore) {
                Text("Restore purchases")
                    .font(TitheTypography.bodyXSmall)
                    .foregroundColor(TitheColors.secondaryText)
            }
            .buttonStyle(.plain)
            .disabled(isLoading)

            HStack(spacing: 16) {
                Button(action: { showTerms = true }) {
                    Text("Terms of Service")
                        .font(TitheTypography.captionLarge)
                        .foregroundColor(TitheColors.secondaryText.opacity(TitheOpacity.strong))
                }
                .buttonStyle(.plain)

                // A hairline, not a middle dot: UI spec §8.2 bans the symbol
                // outright and asks for visual structure in its place.
                Rectangle()
                    .fill(TitheColors.secondaryText)
                    .frame(width: 1, height: 10)
                    .accessibilityHidden(true)

                Button(action: { showPrivacy = true }) {
                    Text("Privacy Policy")
                        .font(TitheTypography.captionLarge)
                        .foregroundColor(TitheColors.secondaryText.opacity(TitheOpacity.strong))
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Actions

    private func handlePurchase() {
        guard let product = selectedProduct else { return }
        isLoading = true
        Task {
            do {
                let outcome = try await subscriptionService.purchase(product)
                // On .subscribed the trial-expired gate flips reactively
                // (isSubscribed becomes true) and dismisses this paywall — no
                // explicit advance needed. .cancelled: stay. .pending: tell them.
                if case .pending = outcome {
                    errorMessage = "Your purchase needs approval before it can finish. You'll continue automatically once it's confirmed. No need to buy again."
                    showError = true
                }
            } catch {
                errorMessage = subscriptionService.purchaseError ?? error.localizedDescription
                showError = true
            }
            isLoading = false
        }
    }

    private func handleRestore() {
        isLoading = true
        Task {
            await subscriptionService.restore()
            isLoading = false
            // A failed sync previously left this button a silent dead end.
            // Surface the service-provided error through the same alert the
            // purchase path uses. Skip it when restore actually revealed an
            // active subscription, since the paywall dismisses reactively.
            if !subscriptionService.isSubscribed,
               let restoreError = subscriptionService.purchaseError {
                errorMessage = restoreError
                showError = true
            }
        }
    }
}

// MARK: - Preview

#Preview {
    PaywallView()
        .environmentObject(SubscriptionService())
        .preferredColorScheme(.dark)
}
