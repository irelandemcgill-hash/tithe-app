import SwiftUI

struct SignInView: View {

    @EnvironmentObject var authService: AuthService
    /// G2e, opened by the quiet pill beneath the Apple button (ruling 7, addenda 29 / 33 / 34).
    @State private var showEmailSheet = false

    var body: some View {
        ZStack {
            TitheColors.background.ignoresSafeArea()

            VStack(spacing: 0) {
                // Logo at top
                TitheLogo(size: 36, color: TitheColors.accent)
                    .padding(.top, TitheSpacing.xxl)

                Spacer()

                // Headline
                VStack(spacing: TitheSpacing.md) {
                    Text("Sign in to continue.")
                        .font(TitheTypography.headlineLarge)
                        .foregroundColor(TitheColors.primaryText)
                        .multilineTextAlignment(.center)

                    Text("Your data stays with you.")
                        .font(TitheTypography.bodyMedium)
                        .foregroundColor(TitheColors.secondaryText)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, TitheSpacing.onboardingHorizontal)

                Spacer()
                    .frame(height: TitheSpacing.bottom)

                // Sign in with Apple button
                Button(action: { authService.startSignInWithApple() }) {
                    HStack(spacing: 8) {
                        Image(systemName: "apple.logo")
                            .font(.system(size: 18, weight: .medium))
                        Text("Sign in with Apple")
                            .font(TitheTypography.labelLarge)
                    }
                    .foregroundColor(TitheColors.accentForeground)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 54)  // min, not fixed: AX text sizes wrap, never clip
                    .background(TitheColors.accent)
                    .cornerRadius(TitheSpacing.radiusMd)
                }
                .padding(.horizontal, TitheSpacing.onboardingHorizontal)

                // Sign in with email: the quiet pill beneath (Playbook chrome: "with 'Sign in
                // with email' as a quiet-tone pill beneath"). The full G2 re-skin is step 7.
                TithePillButton(CopyBank.SignIn.signInWithEmail, style: .quietTone) {
                    showEmailSheet = true
                }
                .padding(.horizontal, TitheSpacing.onboardingHorizontal)
                .padding(.top, TitheSpacing.sm)

                // Error message
                if let errorMsg = authService.errorMessage, !showEmailSheet {
                    Text(errorMsg)
                        .font(TitheTypography.bodyXSmall)
                        .foregroundColor(TitheColors.destructive)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, TitheSpacing.onboardingHorizontal)
                        .padding(.top, TitheSpacing.md)
                }

                Spacer()
            }

            // Loading overlay
            if authService.isLoading {
                TitheColors.scrim.ignoresSafeArea()
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: TitheColors.accentForeground))
                    .scaleEffect(1.5)
                    .accessibilityLabel("Signing in")
            }
        }
        // VoiceOver hears the auth error when it appears; the inline text alone
        // is silent for members who cannot see it.
        .onChange(of: authService.errorMessage) { _, newValue in
            if let newValue {
                AccessibilityNotification.Announcement(newValue).post()
            }
        }
        .sheet(isPresented: $showEmailSheet) {
            EmailAuthSheet(mode: .signIn)
                .environmentObject(authService)
                .titheTypeCeiling()
        }
        // Launch is dark-only (ruling 6, register §T addendum 29; Playbook). Until step 2 pins
        // the root, this gate pins itself: the quiet email pill is cream on the ground and is
        // unreadable on the light appearance's blue (seen on the 2026-09-28 walk).
        .preferredColorScheme(.dark)
        // The preference alone did not take under the root's own (nil) preference on the
        // 2026-09-28 walk; the environment value is what the adaptive tokens read.
        .environment(\.colorScheme, .dark)
    }

}

#Preview {
    SignInView()
        .preferredColorScheme(.dark)
}
