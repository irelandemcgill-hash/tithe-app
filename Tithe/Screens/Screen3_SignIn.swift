import SwiftUI

// MARK: - Screen 3 — Sign in with Apple
// Auth screen inside onboarding. Apple-only. No email/password path in V1.
// Name captured if user permits (used on celebration screen + occasional dashboard headers).
// After successful auth, auto-advances to tagline screen.

struct Screen3_SignIn: View {
    @EnvironmentObject var state: OnboardingState
    @EnvironmentObject var authService: AuthService

    @State private var showWhyModal = false
    @State private var headlineVisible = false
    @State private var subtextVisible = false
    @State private var ctaVisible = false

    var body: some View {
        ZStack {
            TitheColors.onboardingDark.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                // Headline
                Text("Who's redirecting\ntheir attention?")
                    .font(TitheTypography.headlineMedium)
                    .foregroundColor(TitheColors.cream)
                    .multilineTextAlignment(.center)
                    .lineSpacing(6)
                    .opacity(headlineVisible ? 1 : 0)

                Spacer().frame(height: 20)

                // Subtext
                Text("Tithe uses Sign in with Apple. Your name\nand email stay on your device unless\nyou say otherwise.")
                    .font(TitheTypography.bodySmall)
                    .foregroundColor(TitheColors.cream.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .opacity(subtextVisible ? 1 : 0)

                Spacer()

                VStack(spacing: 16) {
                    // Sign in with Apple button
                    Button(action: { authService.startSignInWithApple() }) {
                        HStack(spacing: 8) {
                            Image(systemName: "apple.logo")
                                .font(.system(size: 18, weight: .medium))
                            Text("Sign in with Apple")
                                .font(TitheTypography.bodyMedium)
                        }
                        .foregroundColor(TitheColors.onboardingDark)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(TitheColors.cream)
                        .cornerRadius(0)
                    }

                    // "Why Sign in with Apple?" link
                    Button(action: { showWhyModal = true }) {
                        Text("Why Sign in with Apple?")
                            .font(TitheTypography.bodyXSmall)
                            .foregroundColor(TitheColors.chartreuse.opacity(0.8))
                    }

                    // Error message
                    if let errorMsg = authService.errorMessage {
                        Text(errorMsg)
                            .font(TitheTypography.labelXSmall)
                            .foregroundColor(TitheColors.cognac)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 20)
                    }
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 60)
                .opacity(ctaVisible ? 1 : 0)
            }

            // Loading overlay
            if authService.isLoading {
                Color.black.opacity(0.4).ignoresSafeArea()
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: TitheColors.cream))
                    .scaleEffect(1.5)
            }
        }
        .onAppear {
            // If already signed in (Firebase persists auth in Keychain), skip this screen
            if authService.currentUser != nil {
                state.advance()
                return
            }
            withAnimation(.easeOut(duration: 0.8).delay(0.3)) {
                headlineVisible = true
            }
            withAnimation(.easeOut(duration: 0.8).delay(0.8)) {
                subtextVisible = true
            }
            withAnimation(.easeOut(duration: 0.6).delay(1.3)) {
                ctaVisible = true
            }
        }
        // Auto-advance when auth succeeds (fresh sign-in)
        .onChange(of: authService.currentUser) { _, newUser in
            if newUser != nil {
                state.advance()
            }
        }
        .sheet(isPresented: $showWhyModal) {
            whyAppleModal
        }
    }

    // MARK: - Why Sign in with Apple Modal

    private var whyAppleModal: some View {
        ZStack {
            TitheColors.onboardingDark.ignoresSafeArea()

            VStack(spacing: 24) {
                Spacer().frame(height: 40)

                Text("Why Sign in with Apple?")
                    .font(TitheTypography.headlineSmall)
                    .foregroundColor(TitheColors.cream)
                    .multilineTextAlignment(.center)

                VStack(alignment: .leading, spacing: 16) {
                    bulletPoint("No passwords to remember or manage.")
                    bulletPoint("No tracking. No data shared with third parties.")
                    bulletPoint("Your email stays private unless you choose to share it.")
                    bulletPoint("Built into every Apple device you own.")
                }
                .padding(.horizontal, 32)

                Spacer()

                Button(action: { showWhyModal = false }) {
                    Text("Close")
                        .font(TitheTypography.bodySmall)
                        .foregroundColor(TitheColors.cream.opacity(0.6))
                }
                .padding(.bottom, 40)
            }
        }
        .presentationDetents([.medium])
    }

    private func bulletPoint(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Circle()
                .fill(TitheColors.chartreuse)
                .frame(width: 6, height: 6)
                .padding(.top, 7)

            Text(text)
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.cream.opacity(0.8))
                .lineSpacing(4)
        }
    }
}

#Preview {
    Screen3_SignIn()
        .environmentObject(OnboardingState())
        .environmentObject(AuthService())
}
