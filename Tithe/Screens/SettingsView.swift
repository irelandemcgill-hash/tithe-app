import SwiftUI

struct SettingsView: View {

    @EnvironmentObject var onboardingState: OnboardingState
    @ObservedObject var notifications = NotificationService.shared
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss

    // MARK: - Colors (Adaptive)

    private var backgroundColor: Color {
        colorScheme == .dark ? DashboardColors.deepOlive : DashboardColors.cream
    }

    private var surfaceColor: Color {
        colorScheme == .dark ? DashboardColors.oliveSurface : Color.white
    }

    private var primaryText: Color {
        colorScheme == .dark ? DashboardColors.warmWhite : DashboardColors.ink
    }

    private var secondaryText: Color {
        DashboardColors.sage
    }

    private var accentColor: Color {
        DashboardColors.courtGreen
    }

    private var dividerColor: Color {
        colorScheme == .dark
            ? DashboardColors.sage.opacity(0.2)
            : DashboardColors.ink.opacity(0.08)
    }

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
        .background(backgroundColor.ignoresSafeArea())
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
                // Existing notifications toggle
                HStack {
                    Text("Notifications")
                        .font(.custom("Inter-Regular", size: 15))
                        .foregroundColor(primaryText)
                    Spacer()
                    Toggle("", isOn: $notifications.isAuthorized)
                        .tint(accentColor)
                        .labelsHidden()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)

                sectionDivider

                // Presets management link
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
                .font(.custom("Inter-Medium", size: 12))
                .foregroundColor(secondaryText)
                .tracking(1.0)

            content()
                .background(surfaceColor)
                .cornerRadius(12)
        }
    }

    private func settingsRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.custom("Inter-Regular", size: 15))
                .foregroundColor(primaryText)

            Spacer()

            Text(value)
                .font(.custom("Inter-Regular", size: 15))
                .foregroundColor(secondaryText)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }

    private func settingsNavRow(label: String) -> some View {
        HStack {
            Text(label)
                .font(.custom("Inter-Regular", size: 15))
                .foregroundColor(primaryText)

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(secondaryText)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }

    private var sectionDivider: some View {
        Divider()
            .background(dividerColor)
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
