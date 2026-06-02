import SwiftUI

// MARK: - Screen 3 — Sign in with Apple
// Auth screen inside onboarding. Apple-only. No email/password path in V1.
// Name captured if user permits (used on celebration screen + occasional dashboard headers).
// After successful auth, auto-advances to tagline screen.

struct Screen3_SignIn: View {
    @EnvironmentObject var state: OnboardingState
    @EnvironmentObject var authService: AuthService

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var showWhyModal = false
    @State private var headlineVisible = false
    @State private var subtextVisible = false
    @State private var ctaVisible = false

    var body: some View {
        ZStack {
            TitheColors.espressoDeep.ignoresSafeArea()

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
                    .foregroundColor(TitheColors.cream.opacity(TitheOpacity.strong))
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
                                .accessibilityHidden(true)
                            Text("Sign in with Apple")
                                .font(TitheTypography.bodyMedium)
                        }
                        .foregroundColor(TitheColors.espressoDeep)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(TitheColors.cream)
                        .cornerRadius(TitheRadius.none)
                    }
                    .accessibilityLabel("Sign in with Apple")
                    .accessibilityHint("Creates or signs into your Tithe account using Apple ID")

                    // "Why Sign in with Apple?" link
                    Button(action: { showWhyModal = true }) {
                        Text("Why Sign in with Apple?")
                            .font(TitheTypography.bodyXSmall)
                            .foregroundColor(TitheColors.interactive.opacity(TitheOpacity.intense))
                    }

                    // Error message
                    if let errorMsg = authService.errorMessage {
                        Text(errorMsg)
                            .font(TitheTypography.labelXSmall)
                            .foregroundColor(TitheColors.destructive)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 20)
                            .accessibilityLabel("Error: \(errorMsg)")
                    }
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 60)
                .opacity(ctaVisible ? 1 : 0)
                // VoiceOver excludes Apple sign-in button + ancillary controls
                // until visually present; prevents premature activation.
                .accessibilityHidden(!ctaVisible)
            }

            // Loading overlay
            if authService.isLoading {
                Color.black.opacity(TitheOpacity.disabled).ignoresSafeArea()
                    .accessibilityHidden(true)
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: TitheColors.cream))
                    .scaleEffect(1.5)
                    .accessibilityLabel("Signing in")
            }
        }
        .onAppear {
            // If already signed in (Firebase persists auth in Keychain), skip this screen
            if authService.currentUser != nil {
                state.advance()
                return
            }
            withAnimation(TitheAnimation.motion(.easeOut(duration: 0.8).delay(0.3), reduceMotion: reduceMotion)) {
                headlineVisible = true
            }
            withAnimation(TitheAnimation.motion(.easeOut(duration: 0.8).delay(0.8), reduceMotion: reduceMotion)) {
                subtextVisible = true
            }
            withAnimation(TitheAnimation.motion(TitheAnimation.entrance.delay(1.3), reduceMotion: reduceMotion)) {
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
            TitheInfoSheet(
                title: "Why Sign in with Apple?",
                bullets: [
                    "No passwords to remember or manage.",
                    "No tracking. No data shared with third parties.",
                    "Your email stays private unless you choose to share it.",
                    "Built into every Apple device you own."
                ]
            )
        }
    }
}

#Preview {
    Screen3_SignIn()
        .environmentObject(OnboardingState())
        .environmentObject(AuthService())
}
