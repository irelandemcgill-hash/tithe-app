import SwiftUI

struct SettingsView: View {

    @EnvironmentObject var onboardingState: OnboardingState
    @ObservedObject var notifications = NotificationService.shared
    @Environment(\.dismiss) var dismiss

    // MARK: - Body

    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                titheSection
                sessionSection
                legalSection
                aboutSection
            }
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .padding(.bottom, 40)
        }
        .background(TitheColors.background.ignoresSafeArea())
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Your Tithe

    private var titheSection: some View {
        settingsGroup(title: "YOUR TITHE") {
            VStack(spacing: 0) {
                settingsRow(
                    label: "Method",
                    value: onboardingState.selectedMethod?.rawValue ?? "Not set"
                )

                sectionDivider

                if onboardingState.selectedMethod == .wellbeing {
                    settingsRow(
                        label: "Steps benchmark",
                        value: "\(onboardingState.stepsBenchmark.formatted())"
                    )
                    sectionDivider
                    settingsRow(
                        label: "Calories benchmark",
                        value: "\(onboardingState.caloriesBenchmark) cal"
                    )
                } else {
                    settingsRow(
                        label: "Tithe amount",
                        value: "$\(Int(onboardingState.titheAmount))"
                    )
                }

                if let account = onboardingState.linkedAccount {
                    sectionDivider
                    settingsRow(
                        label: "Linked account",
                        value: account.displayName
                    )
                }

                if let charity = onboardingState.selectedCharity {
                    sectionDivider
                    settingsRow(
                        label: "Charity",
                        value: charity.name
                    )
                }
            }
        }
    }

    // MARK: - Session

    private var sessionSection: some View {
        settingsGroup(title: "SESSION") {
            VStack(spacing: 0) {
                HStack {
                    Text("Notifications")
                        .font(TitheTypography.bodySmall)
                        .foregroundColor(TitheColors.primaryText)
                    Spacer()
                    Toggle("", isOn: $notifications.isAuthorized)
                        .tint(TitheColors.accent)
                        .labelsHidden()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)

                sectionDivider

                NavigationLink(destination: PresetsManagementView()) {
                    settingsNavRow(label: "Presets")
                }
            }
        }
    }

    // MARK: - Legal

    private var legalSection: some View {
        settingsGroup(title: "LEGAL") {
            VStack(spacing: 0) {
                NavigationLink(destination: PrivacyPolicyView()) {
                    settingsNavRow(label: "Privacy Policy")
                }

                sectionDivider

                NavigationLink(destination: TermsOfServiceView()) {
                    settingsNavRow(label: "Terms of Service")
                }
            }
        }
    }

    // MARK: - About

    private var aboutSection: some View {
        settingsGroup(title: "ABOUT") {
            settingsRow(
                label: "Version",
                value: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
            )
        }
    }

    // MARK: - Reusable Components

    private func settingsGroup<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(TitheTypography.captionLarge)
                .foregroundColor(TitheColors.secondaryText)
                .tracking(1.0)

            content()
                .background(TitheColors.surface)
                .cornerRadius(12)
        }
    }

    private func settingsRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.primaryText)

            Spacer()

            Text(value)
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.secondaryText)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }

    private func settingsNavRow(label: String) -> some View {
        HStack {
            Text(label)
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.primaryText)

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(TitheColors.secondaryText)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }

    private var sectionDivider: some View {
        Divider()
            .background(TitheColors.divider)
            .padding(.horizontal, 16)
    }
}

#Preview {
    NavigationStack {
        SettingsView()
            .environmentObject(OnboardingState())
            .preferredColorScheme(.dark)
    }
}
