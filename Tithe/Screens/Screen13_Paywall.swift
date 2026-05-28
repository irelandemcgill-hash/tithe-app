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
                Text("14 days. Full access.\nNo commitment.")
                    .font(TitheTypography.titleLarge)
                    .foregroundColor(TitheColors.cream)
                    .multilineTextAlignment(.center)
                    .lineSpacing(6)

                Spacer().frame(height: 32)

                // Trial timeline
                trialTimeline
                    .padding(.horizontal, 48)

                Spacer().frame(height: 36)

                // Inline plan cards
                VStack(spacing: 12) {
                    // Monthly card
                    planCard(
                        title: "Monthly",
                        price: monthlyProduct?.displayPrice ?? "$9.99",
                        period: "/month",
                        detail: nil,
                        isSelected: selectedProduct?.id == SubscriptionService.monthlyProductID,
                        action: { selectedProduct = monthlyProduct }
                    )

                    // Annual card
                    planCard(
                        title: "Annual",
                        price: annualProduct?.displayPrice ?? "$79.99",
                        period: "/year",
                        detail: "4 months free",
                        isSelected: selectedProduct?.id == SubscriptionService.annualProductID,
                        action: { selectedProduct = annualProduct }
                    )
                }

                Spacer()

                // CTA + fine print + restore
                VStack(spacing: 16) {
                    // Primary CTA
                    Button {
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        handlePurchase()
                    } label: {
                        ZStack {
                            Text("Start my free trial")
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
                        .foregroundColor(TitheColors.cream.opacity(0.35))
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
                                state.advance()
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
        .alert("Purchase Failed", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
        // Auto-advance if subscription becomes active
        .onChange(of: subscriptionService.isSubscribed) { _, isSubscribed in
            if isSubscribed {
                state.advance()
            }
        }
    }

    // MARK: - Fine Print

    private var finePrintText: String {
        if let product = selectedProduct {
            let isAnnual = product.id == SubscriptionService.annualProductID
            let period = isAnnual ? "year" : "month"
            return "Your card will be charged \(product.displayPrice)/\(period) after 14 days. Cancel anytime in Settings before then."
        }
        return "Your card will be charged $9.99/month after 14 days. Cancel anytime in Settings before then."
    }

    // MARK: - Trial Timeline

    private var trialTimeline: some View {
        HStack(spacing: 0) {
            // Node 1: Today
            timelineNode(
                title: "Today",
                subtitle: "Full access begins",
                isFirst: true
            )

            // Connecting line
            timelineLine

            // Node 2: Day 13
            timelineNode(
                title: "Day 13",
                subtitle: "Reminder sent",
                isFirst: false
            )

            // Connecting line
            timelineLine

            // Node 3: Day 14
            timelineNode(
                title: "Day 14",
                subtitle: "Trial ends",
                isFirst: false
            )
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Trial timeline: Today full access begins, Day 13 reminder sent, Day 14 trial ends")
    }

    private func timelineNode(title: String, subtitle: String, isFirst: Bool) -> some View {
        VStack(spacing: 8) {
            // Dot
            Circle()
                .fill(isFirst ? TitheColors.interactive : TitheColors.cream.opacity(0.4))
                .frame(width: 10, height: 10)

            // Title
            Text(title)
                .font(TitheTypography.labelXSmall)
                .foregroundColor(isFirst ? TitheColors.cream : TitheColors.cream.opacity(TitheOpacity.heavy))

            // Subtitle
            Text(subtitle)
                .font(TitheTypography.captionSmall)
                .foregroundColor(TitheColors.cream.opacity(0.35))
        }
        .frame(maxWidth: .infinity)
    }

    private var timelineLine: some View {
        Rectangle()
            .fill(TitheColors.interactive.opacity(TitheOpacity.medium))
            .frame(height: 1)
            .padding(.bottom, 44) // Align with dots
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
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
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
                            .foregroundColor(TitheColors.interactive.opacity(0.8))
                    }
                }

                Spacer()

                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    Text(price)
                        .font(TitheTypography.ctaLarge)
                        .foregroundColor(isSelected ? TitheColors.cream : TitheColors.cream.opacity(TitheOpacity.heavy))

                    Text(period)
                        .font(TitheTypography.captionLarge)
                        .foregroundColor(TitheColors.cream.opacity(0.4))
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
        .accessibilityHint("Double tap to select this plan")
        .animation(TitheAnimation.quick, value: isSelected)
    }

    // MARK: - Purchase

    private func handlePurchase() {
        // Use selected product, fall back to monthly
        guard let product = selectedProduct ?? monthlyProduct else { return }
        isLoading = true
        Task {
            do {
                try await subscriptionService.purchase(product)
            } catch {
                errorMessage = subscriptionService.purchaseError ?? error.localizedDescription
                showError = true
            }
            isLoading = false
        }
    }
}

#Preview {
    Screen13_Paywall()
        .environmentObject(OnboardingState())
        .environmentObject(SubscriptionService())
}
