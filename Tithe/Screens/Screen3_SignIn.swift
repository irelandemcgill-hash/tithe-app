import SwiftUI

// MARK: - Sign in with Apple (design B — brand moment over photo)
// Deferred to just-in-time (after Select apps, before the stake setup —
// UX decision 2026-06-09). The design drops the headline entirely: the brand
// lockup IS the screen; one micro line + the Apple button carry the ask.
// Ground: full-bleed photography over nightBase (PLACEHOLDER photo — flag F6).
// Button label "Continue with Apple" — Apple-approved SIWA wording (ruling on
// flag F5; design's "Create with Apple" was a rejection risk).
// Micro copy is design-DRAFT (doc-silent surface) — routed to CMO; the prior
// headline/subtext are parked in the gaps doc.
// After successful auth, advance() branches by selectedMethod
// (future/cause → amount, wellbeing → healthKitPriming).

struct Screen3_SignIn: View {
    @EnvironmentObject var state: OnboardingState
    @EnvironmentObject var authService: AuthService

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var showWhyModal = false
    @State private var markVisible = false
    @State private var microVisible = false
    @State private var ctaVisible = false

    var body: some View {
        ZStack {
            TithePhotoBackdrop(photo: "SignInPhoto", base: TitheColors.nightBase, flatScrim: 0.4)

            // Vertical scrim — heavier at the foot where the ask lives.
            LinearGradient(
                stops: [
                    .init(color: TitheColors.nightBase.opacity(0.3), location: 0),
                    .init(color: TitheColors.nightBase.opacity(0.12), location: 0.38),
                    .init(color: TitheColors.nightBase.opacity(0.3), location: 0.66),
                    .init(color: TitheColors.nightBase.opacity(0.78), location: 1),
                ],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()
            .accessibilityHidden(true)

            VStack(spacing: 0) {
                Spacer()

                // The brand stack is the headline.
                VStack(spacing: 26) {
                    Image("TitheIcon")
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .foregroundColor(TitheColors.cream)
                        .frame(height: 64)
                    Image("TitheLogo")
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .foregroundColor(TitheColors.cream)
                        .frame(height: 34)
                }
                .opacity(markVisible ? 1 : 0)
                .accessibilityLabel("Tithe")

                Spacer()

                VStack(spacing: 14) {
                    // DRAFT micro (CMO queue) — the single trust line.
                    Text("One tap. Nothing is shared without your permission.")
                        .font(TitheTypography.suedeMicro)
                        .foregroundColor(TitheColors.bone.opacity(0.72))
                        .multilineTextAlignment(.center)
                        .opacity(microVisible ? 1 : 0)

                    // Sign in with Apple — glass pill, Apple-approved label.
                    // Already-authenticated users only see this screen by
                    // navigating Back onto it — for them the button is a plain
                    // Continue (re-running Apple auth would be confusing, and
                    // onChange may not re-fire for the same user).
                    Button(action: {
                        TitheHaptics.action()
                        if authService.currentUser != nil {
                            state.advance()
                        } else {
                            authService.startSignInWithApple()
                        }
                    }) {
                        HStack(spacing: 10) {
                            if authService.currentUser == nil {
                                Image(systemName: "apple.logo")
                                    .font(.system(size: 18, weight: .medium))
                                    .accessibilityHidden(true)
                            }
                            Text(authService.currentUser == nil ? "Continue with Apple" : "Continue")
                                .font(.system(size: 17.5, weight: .medium))
                        }
                        .foregroundColor(TitheColors.bone)
                        .frame(maxWidth: .infinity)
                        // minHeight (not fixed) so large Dynamic Type never clips.
                        .frame(minHeight: 56)
                        .background(
                            Capsule()
                                .fill(.ultraThinMaterial)
                                .overlay(Capsule().fill(TitheColors.nightBase.opacity(0.18)))
                        )
                        .overlay(
                            Capsule().strokeBorder(TitheColors.bone.opacity(0.85), lineWidth: 1.5)
                        )
                    }
                    .buttonStyle(SuedePressStyle(cornerRadius: 28))
                    .accessibilityLabel(authService.currentUser == nil ? "Continue with Apple" : "Continue")
                    .accessibilityHint(authService.currentUser == nil
                        ? "Creates or signs into your Tithe account using Apple ID"
                        : "You are already signed in. Proceeds to the next step")

                    // Trust affordance retained from the previous screen design.
                    Button(action: { showWhyModal = true }) {
                        Text("Why Sign in with Apple?")
                            .font(TitheTypography.suedeMicro)
                            .foregroundColor(TitheColors.bone.opacity(0.55))
                            .frame(minHeight: 44)
                    }

                    if let errorMsg = authService.errorMessage {
                        Text(errorMsg)
                            .font(TitheTypography.suedeMicro)
                            .foregroundColor(TitheColors.rougeWarm)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 20)
                            .accessibilityLabel("Error: \(errorMsg)")
                    }
                }
                .opacity(ctaVisible ? 1 : 0)
                // VoiceOver excludes the ask until it is visually present.
                .accessibilityHidden(!ctaVisible)
                .padding(.horizontal, 26)
                .padding(.bottom, 42)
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
            // If already signed in (Firebase persists auth in Keychain), skip this
            // screen — but ONLY on forward arrival. When the user navigates Back
            // onto this screen, auto-advancing would bounce them forward again and
            // make every screen before sign-in unreachable. The direction flag
            // lives on OnboardingState because this view is recreated per
            // navigation (.id(currentScreen) in the container), so local @State
            // cannot remember anything across appearances.
            if authService.currentUser != nil && !state.lastNavigationWasBack {
                state.advance()
                return
            }
            if reduceMotion {
                markVisible = true
                microVisible = true
                ctaVisible = true
                return
            }
            withAnimation(TitheAnimation.suedeEnter(0.9).delay(0.2)) { markVisible = true }
            withAnimation(TitheAnimation.suedeEnter(0.8).delay(0.6)) { microVisible = true }
            withAnimation(TitheAnimation.suedeEnter(0.8).delay(0.9)) { ctaVisible = true }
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
