import SwiftUI

// MARK: - TrialBannerCardView

/// Soft dismissible Dashboard card shown when the trial is ending (trialDaysRemaining <= 4).
///
/// Presents a gentle nudge with a "View plans" link to PaywallView.
/// Dismissed with the X button — dismissal persists in @AppStorage to avoid re-showing
/// on subsequent app launches within the same trial-ending window.
struct TrialBannerCardView: View {

    @EnvironmentObject var subscriptionService: SubscriptionService

    @AppStorage("tithe.trialBannerDismissedForDays")
    private var dismissedForDays: Int = -1

    @State private var showPaywall = false

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var isDismissed: Bool {
        dismissedForDays == subscriptionService.trialDaysRemaining
    }

    private var bannerCopy: String {
        switch subscriptionService.trialDaysRemaining {
        case 0: return "Your trial ends today."
        case 1: return "Your trial ends tomorrow."
        default: return "Your trial ends in \(subscriptionService.trialDaysRemaining) days."
        }
    }

    var body: some View {
        if !isDismissed {
            HStack(spacing: TitheSpacing.md) {
                // Indicator dot
                Circle()
                    .fill(TitheColors.interactive.opacity(TitheOpacity.intense))
                    .frame(width: 6, height: 6)

                // Copy
                Text(bannerCopy)
                    .font(TitheTypography.bodyXSmall)
                    .foregroundColor(TitheColors.primaryText)

                Spacer()

                // View plans link
                Button(action: { showPaywall = true }) {
                    Text("View plans")
                        .font(TitheTypography.bodyXSmall)
                        .foregroundColor(TitheColors.interactive)
                        .underline()
                }
                .buttonStyle(.plain)

                // Dismiss X — glyph unchanged; the invisible frame grows to
                // the HIG minimum (was 28×28, a11y batch item 20). The double
                // accessibilityLabel is collapsed to the specific one (item 19).
                Button(action: dismissBanner) {
                    Image(systemName: "xmark")
                        .font(TitheTypography.iconChevron)
                        .foregroundColor(TitheColors.secondaryText)
                        .frame(width: TitheLayout.minTapTarget, height: TitheLayout.minTapTarget)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Dismiss trial ending banner")
            }
            .padding(.horizontal, TitheSpacing.lg)
            .padding(.vertical, TitheSpacing.md)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(
                        colorScheme == .dark
                            ? TitheColors.surface.opacity(TitheOpacity.half)
                            : TitheColors.surface.opacity(0.85)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .strokeBorder(TitheColors.interactive.opacity(TitheOpacity.faint), lineWidth: 0.75)
                    )
            )
            .sheet(isPresented: $showPaywall) {
                PaywallView()
                    .environmentObject(subscriptionService)
            }
            .transition(.opacity.combined(with: .move(edge: .top)))
            .accessibilityElement(children: .combine)
            .accessibilityLabel("\(bannerCopy) View plans or dismiss.")
            // .combine swallowed the interior buttons — VoiceOver could hear
            // "View plans or dismiss" but reach neither (a11y batch item 18).
            // Surface both as rotor actions on the combined element.
            .accessibilityActions {
                Button("View plans") { showPaywall = true }
                Button("Dismiss trial ending banner", action: dismissBanner)
            }
        }
    }

    /// One dismissal, two entry points (the X and the VoiceOver action) —
    /// identical persistence write either way.
    private func dismissBanner() {
        withAnimation(TitheAnimation.motion(.easeOut(duration: 0.2), reduceMotion: reduceMotion)) {
            dismissedForDays = subscriptionService.trialDaysRemaining
        }
    }
}

// MARK: - Preview

#Preview {
    VStack {
        TrialBannerCardView()
            .environmentObject(SubscriptionService())
            .padding(.horizontal, 28)
    }
    .frame(maxHeight: .infinity)
    .background(TitheColors.background)
    .preferredColorScheme(.dark)
}
