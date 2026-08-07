import SwiftUI
import StoreKit

// MARK: - PlanCardView

/// Reusable subscription plan card for PaywallView.
///
/// Displays annual (recommended, highlighted) or monthly (understated) plan options.
/// All prices come from `product.displayPrice` — never hardcoded.
struct PlanCardView: View {

    let product: Product
    let isRecommended: Bool
    let badgeText: String?
    let savingsText: String?
    let isEligibleForTrial: Bool
    let isSelected: Bool
    let onSelect: () -> Void

    @Environment(\.colorScheme) private var colorScheme

    /// Selection is carried by COLOR, not by border width.
    ///
    /// Selected-Monthly and unselected-Monthly both returned `TitheColors.border`,
    /// and `backgroundColor` ignored selection entirely — so tapping the Monthly
    /// card changed a 0.75pt border to a 1.5pt border in the *same* colour and
    /// nothing else. The card was selectable the whole time; it just looked inert,
    /// which reads to anyone using it as "Monthly is not clickable."
    private var borderColor: Color {
        guard isSelected else {
            return isRecommended
                ? TitheColors.interactive.opacity(TitheOpacity.disabled)
                : TitheColors.border
        }
        return TitheColors.interactive.opacity(TitheOpacity.intense)
    }

    /// Selected cards also lift their surface, so the state survives for members who
    /// cannot rely on a colour difference alone.
    private var backgroundColor: Color {
        let base: Color = {
            if isRecommended {
                return colorScheme == .dark
                    ? TitheColors.surface.opacity(TitheOpacity.heavy)
                    : TitheColors.surface.opacity(0.9)
            }
            return colorScheme == .dark
                ? TitheColors.surface.opacity(TitheOpacity.muted)
                : TitheColors.surface.opacity(TitheOpacity.half)
        }()
        guard isSelected else { return base }
        return colorScheme == .dark
            ? TitheColors.surface.opacity(TitheOpacity.heavy)
            : TitheColors.surface
    }

    private var trialSubcopy: String {
        if isEligibleForTrial {
            return "14 days free, then \(product.displayPrice)"
        }
        return product.displayPrice
    }

    // Parse annual price for per-month breakdown (~$6.67/mo for $79.99/yr)
    private var perMonthText: String? {
        guard isRecommended,
              let price = product.subscription?.subscriptionPeriod.unit,
              price == .year else { return nil }
        // Approximate from display price — divide annual by 12
        let decimalPrice: Decimal = product.price
        let perMonth = decimalPrice / 12
        let perMonthDouble = Double(truncating: perMonth as NSDecimalNumber)
        return "~\(String(format: "$%.2f", perMonthDouble))/mo"
    }

    var body: some View {
        Button(action: onSelect) {
            ZStack(alignment: .topTrailing) {
                // Card body
                VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 4) {
                            // Plan name
                            Text(isRecommended ? "Annual" : "Monthly")
                                .font(TitheTypography.headlineSmall)
                                .foregroundColor(TitheColors.primaryText)

                            // Savings text (annual only)
                            if let savings = savingsText {
                                Text(savings)
                                    .font(TitheTypography.labelSmall)
                                    .foregroundColor(TitheColors.interactive)
                                    .tracking(0.3)
                            }
                        }

                        Spacer()

                        // Price column
                        VStack(alignment: .trailing, spacing: 4) {
                            Text(product.displayPrice)
                                .font(TitheTypography.headlineMedium)
                                .foregroundColor(TitheColors.primaryText)

                            if let perMonth = perMonthText {
                                Text(perMonth)
                                    .font(TitheTypography.bodyXSmall)
                                    .foregroundColor(TitheColors.secondaryText)
                            }
                        }
                    }

                    Divider()
                        .background(TitheColors.divider)

                    // Trial or price sub-copy
                    Text(trialSubcopy)
                        .font(TitheTypography.bodyXSmall)
                        .foregroundColor(TitheColors.secondaryText)
                        .lineLimit(2)
                }
                .padding(isRecommended ? 20 : 16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(backgroundColor)
                .cornerRadius(isRecommended ? TitheRadius.cardEmphasis : TitheRadius.card)
                .overlay(
                    RoundedRectangle(cornerRadius: isRecommended ? 18 : 14)
                        .strokeBorder(borderColor, lineWidth: isSelected ? 1.5 : 0.75)
                )
                .shadow(
                    color: isRecommended
                        ? TitheColors.interactive.opacity(colorScheme == .dark ? 0.12 : 0.06)
                        : Color.clear,
                    radius: 12,
                    x: 0,
                    y: 6
                )

                // "Recommended" badge — top-right corner
                if let badge = badgeText {
                    Text(badge)
                        .font(TitheTypography.captionLarge)
                        .foregroundColor(TitheColors.espresso)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(TitheColors.interactive)
                        .cornerRadius(TitheSpacing.radiusPill)
                        .offset(x: -12, y: -10)
                }
            }
            // The badge is offset 10pt ABOVE the card, which put it outside the
            // ZStack's bounds — the enclosing VStack clipped its top edge, so
            // "Recommended" rendered cut in half. Reserve the room it borrows.
            .padding(.top, 10)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(isRecommended ? "Annual" : "Monthly") plan, \(product.displayPrice)\(isRecommended ? ", 4 months free" : "")")
        .accessibilityHint("Tap to select this plan")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
