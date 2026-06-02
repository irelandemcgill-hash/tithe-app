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

    private var borderColor: Color {
        if isSelected && isRecommended {
            return TitheColors.interactive.opacity(TitheOpacity.intense)
        } else if isSelected {
            return TitheColors.border
        } else if isRecommended {
            return TitheColors.interactive.opacity(TitheOpacity.disabled)
        }
        return TitheColors.border
    }

    private var backgroundColor: Color {
        if isRecommended {
            return colorScheme == .dark
                ? TitheColors.surface.opacity(TitheOpacity.heavy)
                : TitheColors.surface.opacity(0.9)
        }
        return colorScheme == .dark
            ? TitheColors.surface.opacity(TitheOpacity.muted)
            : TitheColors.surface.opacity(TitheOpacity.half)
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
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(isRecommended ? "Annual" : "Monthly") plan, \(product.displayPrice)\(isRecommended ? ", 4 months free" : "")")
        .accessibilityHint("Tap to select this plan")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
