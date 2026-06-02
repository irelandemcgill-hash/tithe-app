import SwiftUI
import StoreKit

// MARK: - UpsellModalView

/// Full-screen upsell modal presented on days 11–14 of the trial (trialDaysRemaining <= 3).
///
/// Shows the user's actual trial stats alongside forward projections at 3, 6, 9, and 12 months.
/// Includes a method-personalized closing tagline based on the user's selected tithe method.
/// Presented once per app launch via @State in DashboardView.
struct UpsellModalView: View {

    let trialDaysRemaining: Int
    let trialStats: TrialStats
    let selectedMethod: String
    let titheAmount: Double

    @EnvironmentObject var subscriptionService: SubscriptionService
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    @State private var isLoading = false
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var selectedProduct: Product? = nil

    // MARK: - Computed

    private var dayCounterText: String {
        let elapsed = trialStats.trialDays > 0 ? trialStats.trialDays : (14 - trialDaysRemaining)
        return "Day \(elapsed) of 14"
    }

    private var trialEndText: String {
        switch trialDaysRemaining {
        case 0: return "Your trial ends today."
        case 1: return "Your trial ends tomorrow."
        default: return "Your trial ends in \(trialDaysRemaining) days."
        }
    }

    private var hoursFormatted: String {
        if trialStats.totalHours >= 1 {
            return String(format: "%.1f hours", trialStats.totalHours)
        }
        return String(format: "%d minutes", Int(trialStats.totalHours * 60))
    }

    private var closingTagline: String {
        let method = selectedMethod.lowercased()
        let projected12 = trialStats.projected(months: 12)

        switch method {
        case "future", "your future":
            let amount = Double(projected12.sessions) * titheAmount
            return "That's $\(String(format: "%.0f", amount)) invested in your future."
        case "wellbeing", "your wellbeing":
            return "That's \(projected12.sessions) workouts logged."
        case "cause", "a worthy cause":
            let amount = Double(projected12.sessions) * titheAmount
            return "That's $\(String(format: "%.0f", amount)) given to causes you believe in."
        default:
            return "That's \(projected12.sessions) focused sessions over the next year."
        }
    }

    private var annualProduct: Product? {
        subscriptionService.products.first(where: { $0.id == SubscriptionService.annualProductID })
    }

    // MARK: - Body

    var body: some View {
        ZStack {
            backgroundLayer

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    Spacer().frame(height: 56)

                    // Day counter
                    headerSection

                    Spacer().frame(height: 36)

                    // Actual stats
                    actualStatsSection
                        .padding(.horizontal, 28)

                    Spacer().frame(height: 32)

                    // Forward projections table
                    projectionsSection
                        .padding(.horizontal, 28)

                    Spacer().frame(height: 28)

                    // Method-personalized closing tagline
                    taglineSection
                        .padding(.horizontal, 36)

                    Spacer().frame(height: 36)

                    // CTA
                    ctaSection
                        .padding(.horizontal, 28)

                    Spacer().frame(height: 20)

                    // Not now dismiss
                    Button(action: { dismiss() }) {
                        Text("Not now")
                            .font(TitheTypography.bodyXSmall)
                            .foregroundColor(TitheColors.secondaryText)
                    }
                    .buttonStyle(.plain)

                    Spacer().frame(height: 48)
                }
            }
        }
        .alert("Purchase Failed", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
        .task {
            if subscriptionService.products.isEmpty {
                await subscriptionService.setup()
            }
            selectedProduct = annualProduct ?? subscriptionService.products.first
        }
        .onChange(of: subscriptionService.products) { _, products in
            if selectedProduct == nil {
                selectedProduct = products.first(where: { $0.id == SubscriptionService.annualProductID })
                    ?? products.first
            }
        }
    }

    // MARK: - Background

    private var backgroundLayer: some View {
        ZStack {
            TitheColors.background
                .ignoresSafeArea()

            RadialGradient(
                gradient: Gradient(colors: [
                    TitheColors.interactive.opacity(colorScheme == .dark ? 0.08 : 0.04),
                    Color.clear
                ]),
                center: .top,
                startRadius: 0,
                endRadius: 400
            )
            .ignoresSafeArea()

            RadialGradient(
                gradient: Gradient(colors: [
                    TitheColors.interactive.opacity(colorScheme == .dark ? 0.20 : 0.08),
                    Color.clear
                ]),
                center: .bottomTrailing,
                startRadius: 0,
                endRadius: 500
            )
            .ignoresSafeArea()
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(spacing: 10) {
            // Day counter pill
            Text(dayCounterText)
                .font(TitheTypography.captionLarge)
                .foregroundColor(TitheColors.interactive)
                .tracking(1.2)
                .textCase(.uppercase)
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(
                    RoundedRectangle(cornerRadius: TitheSpacing.radiusPill)
                        .strokeBorder(TitheColors.interactive.opacity(TitheOpacity.disabled), lineWidth: 0.75)
                )

            Spacer().frame(height: 8)

            Text(trialEndText)
                .font(TitheTypography.headlineLarge)
                .foregroundColor(TitheColors.primaryText)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 28)
    }

    // MARK: - Actual Stats

    private var actualStatsSection: some View {
        VStack(spacing: 6) {
            Text("In \(trialStats.trialDays > 0 ? "\(trialStats.trialDays) days" : "your trial"), you've spent \(hoursFormatted) with Tithe.")
                .font(TitheTypography.bodyMedium)
                .foregroundColor(TitheColors.primaryText)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)

            Text("\(trialStats.totalSessions) sessions completed.")
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.secondaryText)
        }
    }

    // MARK: - Projections Table

    private var projectionsSection: some View {
        VStack(spacing: 0) {
            projectionHeaderRow

            Divider()
                .background(TitheColors.divider)

            projectionRow(label: "3 months", months: 3)
            projectionRow(label: "6 months", months: 6)
            projectionRow(label: "9 months", months: 9)
            projectionRow(label: "12 months", months: 12, isLast: true)
        }
        .background(TitheColors.surface.opacity(TitheOpacity.half))
        .cornerRadius(TitheRadius.card)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(TitheColors.border, lineWidth: 0.75)
        )
    }

    private var projectionHeaderRow: some View {
        HStack {
            Text("Over time")
                .font(TitheTypography.captionLarge)
                .foregroundColor(TitheColors.secondaryText)
                .tracking(0.8)
                .textCase(.uppercase)
            Spacer()
            Text("Hours")
                .font(TitheTypography.captionLarge)
                .foregroundColor(TitheColors.secondaryText)
                .tracking(0.8)
                .textCase(.uppercase)
                .frame(width: 60, alignment: .trailing)
            Text("Sessions")
                .font(TitheTypography.captionLarge)
                .foregroundColor(TitheColors.secondaryText)
                .tracking(0.8)
                .textCase(.uppercase)
                .frame(width: 72, alignment: .trailing)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private func projectionRow(label: String, months: Int, isLast: Bool = false) -> some View {
        let projection = trialStats.projected(months: months)
        return VStack(spacing: 0) {
            if !isLast {
                Divider()
                    .background(TitheColors.divider)
            }

            HStack {
                Text(label)
                    .font(TitheTypography.bodySmall)
                    .foregroundColor(TitheColors.primaryText)
                Spacer()
                Text(String(format: "%.0f", projection.hours))
                    .font(TitheTypography.bodySmall)
                    .foregroundColor(TitheColors.interactive)
                    .frame(width: 60, alignment: .trailing)
                Text("\(projection.sessions)")
                    .font(TitheTypography.bodySmall)
                    .foregroundColor(TitheColors.interactive)
                    .frame(width: 72, alignment: .trailing)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
        }
    }

    // MARK: - Tagline

    private var taglineSection: some View {
        Text(closingTagline)
            .font(TitheTypography.scriptMedium)
            .foregroundColor(TitheColors.primaryText.opacity(0.75))
            .multilineTextAlignment(.center)
            .lineSpacing(4)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: - CTA

    private var ctaSection: some View {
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
    }

    // MARK: - Actions

    private func handlePurchase() {
        guard let product = selectedProduct else { return }
        isLoading = true
        Task {
            do {
                try await subscriptionService.purchase(product)
                dismiss()
            } catch {
                errorMessage = subscriptionService.purchaseError ?? error.localizedDescription
                showError = true
            }
            isLoading = false
        }
    }
}

// MARK: - Preview

#Preview {
    UpsellModalView(
        trialDaysRemaining: 2,
        trialStats: TrialStats(trialDays: 12, totalHours: 8.5, totalSessions: 10),
        selectedMethod: "future",
        titheAmount: 25
    )
    .environmentObject(SubscriptionService())
    .preferredColorScheme(.dark)
}
