import SwiftUI

// MARK: - ReAuthorizationModalView
// Blocking full-screen modal shown when Family Controls permission is revoked
// or membership has been suspended (3 strikes). Cannot be dismissed — user must
// re-authorize to continue using the app.

struct ReAuthorizationModalView: View {

    @EnvironmentObject var focusAuthService: FocusAuthorizationService

    // MARK: - Body

    var body: some View {
        ZStack {
            TitheColors.background.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                // Icon
                Image(systemName: "lock.shield")
                    .font(.system(size: 48, weight: .thin))
                    .foregroundColor(TitheColors.secondaryText)

                Spacer().frame(height: 32)

                // Headline
                Text("Focus requires Screen Time access.")
                    .font(TitheTypography.headlineMedium)
                    .foregroundColor(TitheColors.primaryText)
                    .multilineTextAlignment(.center)

                Spacer().frame(height: 16)

                // Explanation
                Text("Tithe needs Family Controls permission to block apps during your focus sessions.")
                    .font(TitheTypography.bodyMedium)
                    .foregroundColor(TitheColors.secondaryText)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 300)

                // Membership revoked warning
                if focusAuthService.isMembershipRevoked {
                    Spacer().frame(height: 16)
                    Text("Your membership was suspended. Re-enable access and complete your tithe to continue.")
                        .font(TitheTypography.bodySmall)
                        .foregroundColor(TitheColors.destructive)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: 300)
                }

                Spacer().frame(height: 40)

                // Enable Access button
                Button(action: {
                    Task {
                        await focusAuthService.requestAuthorization()
                    }
                }) {
                    Text("Enable Access")
                        .font(TitheTypography.ctaLarge)
                        .foregroundColor(TitheColors.accentForeground)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(TitheColors.accent)
                        .cornerRadius(TitheSpacing.radiusMd)
                }
                .padding(.horizontal, 32)

                Spacer()
            }
            .padding(.horizontal, TitheSpacing.xxxl)
        }
    }
}

// MARK: - Preview

#Preview {
    ReAuthorizationModalView()
        .environmentObject(FocusAuthorizationService())
}
