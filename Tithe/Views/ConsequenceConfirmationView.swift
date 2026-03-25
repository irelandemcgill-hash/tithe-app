import SwiftUI

/// Branded confirmation card shown after a consequence completes (savings transfer or charity donation).
/// Matches Tithe design system: Court Green background, Cream text.
/// Auto-dismisses to Dashboard after 3.5 seconds. Manual dismiss button provided as fallback.
struct ConsequenceConfirmationView: View {

    @EnvironmentObject private var consequenceService: ConsequenceService
    @EnvironmentObject private var sessionService: SessionService

    var body: some View {
        ZStack {
            TitheColors.courtGreen.ignoresSafeArea()

            VStack(spacing: TitheSpacing.xxl) {
                Spacer()

                // Icon
                Image(systemName: iconName)
                    .font(.system(size: 64))
                    .foregroundColor(TitheColors.cream)

                // Title
                Text(titleText)
                    .font(TitheTypography.headlineLarge)
                    .foregroundColor(TitheColors.cream)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, TitheSpacing.onboardingHorizontal)

                // Detail
                Text(detailText)
                    .font(TitheTypography.bodyMedium)
                    .foregroundColor(TitheColors.cream.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, TitheSpacing.onboardingHorizontal)

                Spacer()

                // Manual dismiss fallback
                Button("Continue") {
                    dismiss()
                }
                .font(TitheTypography.bodyMedium)
                .foregroundColor(TitheColors.cream)
                .padding(.vertical, TitheSpacing.md)
                .padding(.horizontal, TitheSpacing.xxxl)
                .overlay(
                    RoundedRectangle(cornerRadius: TitheSpacing.radiusPill)
                        .stroke(TitheColors.cream.opacity(0.4), lineWidth: 1)
                )
                .padding(.bottom, TitheSpacing.safeBottom)
            }
        }
        .onAppear {
            Task {
                try? await Task.sleep(for: .seconds(3.5))
                dismiss()
            }
        }
    }

    // MARK: - Computed Properties

    private var currentOutcome: ConsequenceOutcome? {
        if case .confirmed(let outcome) = consequenceService.consequencePhase {
            return outcome
        }
        return nil
    }

    private var iconName: String {
        switch currentOutcome {
        case .completed:
            return isCharityMethod ? "heart.fill" : "checkmark.circle.fill"
        case .owed:
            return "clock.fill"
        default:
            return "checkmark.circle.fill"
        }
    }

    private var titleText: String {
        switch currentOutcome {
        case .completed:
            return isCharityMethod ? "Donation made" : "Transfer initiated"
        case .owed:
            return "Noted"
        default:
            return "Done"
        }
    }

    private var detailText: String {
        switch currentOutcome {
        case .completed:
            return isCharityMethod
                ? "Your contribution is on its way."
                : "Your savings transfer is on its way."
        case .owed:
            return "We've recorded this. Stay accountable."
        default:
            return ""
        }
    }

    /// True when the selected method is .cause (charity donation path).
    private var isCharityMethod: Bool {
        let rawValue = AppGroup.defaults.string(forKey: AppGroup.Keys.selectedMethod) ?? ""
        return TitheMethod(rawValue: rawValue) == .cause
    }

    // MARK: - Actions

    private func dismiss() {
        consequenceService.resetForNewSession()
        sessionService.returnToIdle()
    }
}

