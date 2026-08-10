import SwiftUI

// MARK: - Sign in with Apple (Dev-Handoff system — mist setup screen)
//
// Mist instrument ground: kicker callback ("No account needed. Until now."),
// display title, a NoteBlock of what an account keeps (your audit / path /
// schedule), the system-style Apple button, a trust footnote. Self-chromed.
// Button label "Continue with Apple" (Apple-approved, ruling F5). The Apple
// button is the OS surface — black + system font are the sanctioned exception.
// NoteBlock / kicker copy from the mockup (flagged for CMO). Auth logic, the
// already-signed-in Continue path, direction-aware skip, loading, error, and the
// "Why Sign in with Apple?" sheet are all preserved.

struct Screen3_SignIn: View {
    @EnvironmentObject var state: OnboardingState
    @EnvironmentObject var authService: AuthService
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var showWhyModal = false

    private var isSignedIn: Bool { authService.currentUser != nil }

    var body: some View {
        ZStack {
            AuditMistGround()

            // Scroll container (2026-07-08 AX5 sweep, F1): the fixed layout
            // left ZERO reachable controls at the largest type size — back
            // chevron clipped off the top, the Apple button off the bottom.
            // House pattern (ExitConfirmView): minHeight pins the content to
            // the viewport at standard sizes so the Spacer keeps today's
            // exact composition (basedOnSize = no scroll, no bounce there);
            // at accessibility sizes the content grows past the viewport and
            // simply scrolls.
            GeometryReader { geo in
                ScrollView(showsIndicators: false) {
                    signInContent
                        .frame(minHeight: geo.size.height)
                }
                .scrollBounceBehavior(.basedOnSize)
            }

            if authService.isLoading {
                AppColor.ink.opacity(0.22).ignoresSafeArea().accessibilityHidden(true)
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: AppColor.ink))
                    .scaleEffect(1.4)
                    .accessibilityLabel("Signing in")
            }
        }
        .onAppear {
            // Skip only on FORWARD arrival for already-authenticated users.
            if isSignedIn && !state.lastNavigationWasBack {
                state.advance()
            }
        }
        .onChange(of: authService.currentUser) { _, newUser in
            if newUser != nil { state.advance() }
        }
        .sheet(isPresented: $showWhyModal) {
            SuedeInfoSheet(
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

    private var signInContent: some View {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Button { state.goBack() } label: {
                        Image(systemName: "chevron.left")
                            .imageScale(.large)
                            .foregroundColor(AppColor.ink62)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
                    .accessibilityLabel("Back")
                    Spacer()
                }

                Text("No account needed. Until now.")
                    .font(AppFont.bodySmall)
                    .foregroundColor(AppColor.ink40)
                    .padding(.top, Space.lg)

                AppText.displayTitle("Keep what you've built.")
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 10)

                Text("You've come this far without one. From here, an account keeps it together.")
                    .font(AppFont.body)
                    .foregroundColor(AppColor.ink62)
                    .lineSpacing(6)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 14)
                    .frame(maxWidth: 330, alignment: .leading)

                NoteBlock(items: [
                    .init(key: "Your audit", value: "The feeds you named and the changes you chose."),
                    // Founder ruling R3 (2026-08-09) governs prose too: Future →
                    // Fitness → Philanthropy, on every surface.
                    .init(key: "Your path", value: "Future, Fitness, or Philanthropy, and your stake."),
                    .init(key: "Your schedule", value: "Sessions, on every device you sign in to."),
                ])
                .padding(.top, Space.lg)

                Spacer()

                appleButton

                if let errorMsg = authService.errorMessage {
                    Text(errorMsg)
                        .font(AppFont.bodySmall)
                        .foregroundColor(AppColor.oxblood)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 10)
                        .accessibilityLabel("Error: \(errorMsg)")
                }

                Button { showWhyModal = true } label: {
                    Text(isSignedIn ? "Apple won't share your name or email unless you choose to."
                                    : "Apple won't share your name or email unless you choose to.")
                        .font(AppFont.bodySmall)
                        .foregroundColor(AppColor.ink40)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .padding(.top, 4)
            }
            .padding(.horizontal, Space.xl)
            .padding(.top, Space.top)
            .padding(.bottom, Space.xxl)
    }

    // The OS sign-in surface — black + system font are the sanctioned exception
    // to the design's no-black / no-system-font rules. Apple's guidelines
    // mandate this button's appearance, so restyling it to AppColor.ink is an
    // App Store review risk rather than a design win. These two literals
    // (.white on line 159, Color.black on line 161) are the ONLY raw
    // black/white left in Screens+Views after the 2026-08-10 sweep, and they
    // are exempt on Apple's authority, not the design system's. The system's
    // own sanctioned black is `TitheColors.scrim`, which is a separate
    // decision made for a separate reason — see its doc comment.
    private var appleButton: some View {
        Button {
            TitheHaptics.action()
            if isSignedIn { state.advance() } else { authService.startSignInWithApple() }
        } label: {
            HStack(spacing: 9) {
                if !isSignedIn {
                    Image(systemName: "apple.logo")
                        .font(.system(size: 17, weight: .medium))
                        .accessibilityHidden(true)
                }
                Text(isSignedIn ? "Continue" : "Continue with Apple")
                    .font(.system(size: 17, weight: .semibold))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color.black))
        }
        .buttonStyle(PressOpacityStyle())
        .accessibilityLabel(isSignedIn ? "Continue" : "Continue with Apple")
        .accessibilityHint(isSignedIn
            ? "You are already signed in. Proceeds to the next step"
            : "Creates or signs into your Tithe account using Apple ID")
    }
}

#Preview {
    Screen3_SignIn()
        .environmentObject(OnboardingState())
        .environmentObject(AuthService())
}
