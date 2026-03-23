import SwiftUI

// MARK: - Terms of Service View
// In-app terms of service screen. Styled to match Tithe's design system.
// The canonical web version lives at takeyourtithe.com/terms-of-service.html

struct TermsOfServiceView: View {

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
                    Text("Terms of Service")
                        .font(.custom("RomeluVomelu-Regular", size: 28))
                        .foregroundColor(primaryText)

                    Text("Effective April 1, 2026")
                        .font(.custom("RoyaleCouture-Sans", size: 13))
                        .foregroundColor(secondaryText)
                }
                .padding(.bottom, 8)

                bodyText("These terms govern your use of Tithe, operated by Ireland McGill. By downloading or using Tithe, you agree to these terms.")

                // Content
                section("What Tithe Does") {
                    bodyText("Tithe is a focus management app that blocks distracting apps during sessions you initiate. If you end a session early, the app redirects your attention through one of three methods: a savings transfer, a charitable donation, or a fitness activity logged through Apple Health.")
                    bodyText("Tithe does not guarantee specific productivity outcomes, financial returns, or health results.")
                }

                section("Eligibility") {
                    bodyText("You must be at least 13 years old to use Tithe. If you are under 18, you must have permission from a parent or guardian.")
                }

                section("Subscriptions") {
                    bodyText("Tithe offers a free trial followed by a paid subscription. Subscriptions are billed through Apple's App Store and subject to Apple's terms and refund policies. You may cancel at any time through Settings.")
                }

                section("Financial Transactions") {
                    bodyText("If you use the savings tithe, Tithe facilitates transfers between your own bank accounts using Plaid. Tithe does not hold, manage, or have access to your funds. Tithe is not a bank, broker, or financial institution.")
                }

                section("Charitable Donations") {
                    bodyText("If you use the charity tithe, donations are processed through Every.org, a registered 501(c)(3) fiscal sponsor. Tax receipts are provided by Every.org.")
                }

                section("Health Data") {
                    bodyText("If you use the fitness tithe, Tithe reads health data from Apple HealthKit with your explicit permission. Tithe does not provide medical advice. Consult a healthcare professional before beginning any exercise program.")
                }

                section("App Blocking") {
                    bodyText("Tithe uses Apple's Screen Time and Family Controls APIs. This functionality depends on Apple's frameworks and may be affected by iOS updates outside our control.")
                }

                section("Intellectual Property") {
                    bodyText("All content, design, copy, and code in Tithe are the property of Ireland McGill. Reproduction or derivative works require written permission.")
                }

                section("Disclaimers") {
                    bodyText("Tithe is provided \"as is\" without warranties of any kind, express or implied. We do not guarantee uninterrupted or error-free operation.")
                }

                section("Limitation of Liability") {
                    bodyText("To the maximum extent permitted by law, Ireland McGill shall not be liable for any indirect, incidental, special, consequential, or punitive damages arising from your use of Tithe.")
                }

                section("Governing Law") {
                    bodyText("These terms are governed by the laws of the State of California.")
                }

                section("Contact") {
                    bodyText("For questions about these terms, contact irelandemcgill@gmail.com.")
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
        TermsOfServiceView()
    }
    .preferredColorScheme(.dark)
}
