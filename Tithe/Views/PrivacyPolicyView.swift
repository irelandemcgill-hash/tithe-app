import SwiftUI

// MARK: - Privacy Policy View
// In-app privacy policy screen. Styled to match Tithe's design system.
// The canonical web version lives at takeyourtithe.com/privacy-policy.html

struct PrivacyPolicyView: View {

    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss

    private var backgroundColor: Color {
        colorScheme == .dark ? Color(hex: "1C261A") : Color(hex: "F5F0E8")
    }

    private var primaryText: Color {
        colorScheme == .dark ? Color(hex: "FAF8F4") : Color(hex: "0F0F0E")
    }

    private var secondaryText: Color {
        Color(hex: "7A8F7A")
    }

    private var headingColor: Color {
        Color(hex: "1B3A2D")
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {

                // Header
                VStack(alignment: .leading, spacing: 4) {
                    Text("Privacy Policy")
                        .font(.custom("RomeluVomelu-Regular", size: 28))
                        .foregroundColor(primaryText)

                    Text("Effective April 1, 2026")
                        .font(.custom("RoyaleCouture-Sans", size: 13))
                        .foregroundColor(secondaryText)
                }
                .padding(.bottom, 8)

                // Content
                section("What We Collect") {
                    bodyText("Tithe collects only the data necessary to provide its core functionality. The specific data depends on which tithe method you choose.")
                    bodyText("Account information. When you create an account, we store your email address and basic profile information to manage your subscription and preferences.")
                    bodyText("Focus session data. Tithe records the start time, end time, and duration of your focus sessions. This data is stored locally on your device.")
                    bodyText("Bank connection (Future method). If you choose the savings tithe, Tithe uses Plaid to connect to your bank account. Plaid handles authentication directly. Tithe receives a token and basic account information (account name, institution, last four digits). Tithe never sees, stores, or transmits your banking credentials.")
                    bodyText("Donation data (Cause method). If you choose the charity tithe, donations are processed through Every.org. Payment information is handled entirely by Every.org.")
                    bodyText("Health data (Wellbeing method). If you choose the fitness tithe, Tithe reads active energy burned and workout session data from Apple Health. This data is read locally on your device and is never transmitted to our servers or any third party.")
                    bodyText("App usage data (Screen Time). The list of apps you choose to block is stored locally on your device and is never transmitted off-device.")
                }

                section("What We Do Not Collect") {
                    bodyText("Tithe does not collect location data, contacts, photos, browsing history, or advertising identifiers. Tithe does not sell, rent, or share your personal data with advertisers or data brokers.")
                }

                section("Third-Party Services") {
                    bodyText("Tithe integrates with Plaid (bank account linking), Every.org (charitable donations), Firebase (backend infrastructure), and Apple HealthKit (fitness data). Each service is governed by its own privacy policy.")
                }

                section("Data Storage") {
                    bodyText("Focus session data, app blocking preferences, and health data are stored locally on your device. Account data and Plaid tokens are stored in Firebase with encryption at rest and in transit.")
                }

                section("Your Choices") {
                    bodyText("You can revoke HealthKit access in Settings at any time. You can disconnect your bank account within the app. You can disable notifications in Settings. To request account deletion, contact us at irelandemcgill@gmail.com.")
                }

                section("Children") {
                    bodyText("Tithe is not directed at children under 13. We do not knowingly collect personal information from children under 13.")
                }

                section("Contact") {
                    bodyText("For questions about this policy, contact irelandemcgill@gmail.com.")
                }

                // Footer
                Text("\u{00A9} 2026 Ireland McGill")
                    .font(.custom("RoyaleCouture-Sans", size: 12))
                    .foregroundColor(secondaryText)
                    .padding(.top, 16)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 32)
        }
        .background(backgroundColor.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Components

    @ViewBuilder
    private func section(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.custom("RomeluVomelu-Regular", size: 20))
                .foregroundColor(colorScheme == .dark ? Color(hex: "FAF8F4") : headingColor)
            content()
        }
    }

    private func bodyText(_ text: String) -> some View {
        Text(text)
            .font(.custom("RoyaleCouture-Sans", size: 14))
            .foregroundColor(primaryText.opacity(0.85))
            .lineSpacing(4)
            .fixedSize(horizontal: false, vertical: true)
    }
}

#Preview {
    NavigationStack {
        PrivacyPolicyView()
    }
    .preferredColorScheme(.dark)
}
