import SwiftUI

// MARK: - ReAuthorizationModalView
// Blocking full-screen modal shown when Family Controls permission is revoked
// or membership has been suspended (3 strikes). Cannot be dismissed — user must
// re-authorize to continue using the app.

struct ReAuthorizationModalView: View {

    @EnvironmentObject var focusAuthService: FocusAuthorizationService

    @State private var isRequesting = false
    @State private var requestFailed = false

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
                Text(CopyBank.ScreenTimeGate.headline)
                    .font(TitheTypography.headlineMedium)
                    .foregroundColor(TitheColors.primaryText)
                    .multilineTextAlignment(.center)

                Spacer().frame(height: 16)

                // Explanation
                Text(CopyBank.ScreenTimeGate.body)
                    .font(TitheTypography.bodyMedium)
                    .foregroundColor(TitheColors.secondaryText)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 300)

                // Membership revoked warning
                if focusAuthService.isMembershipRevoked {
                    Spacer().frame(height: 16)
                    Text(CopyBank.ScreenTimeGate.revokedNotice)
                        .font(TitheTypography.bodySmall)
                        .foregroundColor(TitheColors.destructive)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: 300)
                }

                Spacer().frame(height: 40)

                // Enable Access button
                Button(action: {
                    guard !isRequesting else { return }
                    isRequesting = true
                    Task {
                        await focusAuthService.requestAuthorization()
                        isRequesting = false
                        requestFailed = !focusAuthService.isAuthorized
                    }
                }) {
                    Text(CopyBank.ScreenTimeGate.enableCTA)
                        .font(TitheTypography.ctaLarge)
                        .foregroundColor(TitheColors.accentForeground)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(TitheColors.accent)
                        .cornerRadius(TitheSpacing.radiusMd)
                }
                .padding(.horizontal, 32)

                // Failure path — the request threw or the member declined
                // Apple's sheet. This gate is undismissable by design, so the
                // failure must be visible and Settings must be reachable.
                //
                // The line is bucket-driven because this is where a stuck member
                // lives: a member who is simply not signed into an Apple Account
                // was previously held here and told to change a Screen Time
                // setting, which could not resolve their cause.
                if requestFailed {
                    Spacer().frame(height: 20)
                    Text(CopyBank.ScreenTimeFailure.line(for: focusAuthService.lastFailure ?? .generic))
                        .font(TitheTypography.bodySmall)
                        .foregroundColor(TitheColors.destructive)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: 300)

                    Spacer().frame(height: 12)
                    Button(CopyBank.ScreenTimeGate.openSettingsCTA) {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(url)
                        }
                    }
                    .font(TitheTypography.bodyMedium)
                    .foregroundColor(TitheColors.primaryText)
                    .frame(minWidth: 44, minHeight: 44)
                }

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
