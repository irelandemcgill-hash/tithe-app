import SwiftUI

// MARK: - Screen 14 — Ready / Celebration (UI 2.0 — 11 "Ready", sky terminal beat)
// "Welcome." + method-aware stake summary + "Begin" — the hand-off from
// onboarding into the core loop. Copy: LOCKED v2 doc (Screen 11 "Ready").
// Design: terminal-beat pattern on the sky commitment-edge ground; a hairline
// rule sets off the stake line, where ONLY the amount carries the red campaign
// voice (the commitment moment). Elevation = hairline, never shadow.
// Staggered reveal: mark → headline → subtext/summary → CTA. Reduce Motion skips it.

struct Screen14_Celebration: View {
    @EnvironmentObject var state: OnboardingState
    @EnvironmentObject var authService: AuthService
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var markVisible = false
    @State private var headlineVisible = false
    @State private var subtextVisible = false
    @State private var ctaVisible = false
    @State private var didFireSuccessHaptic = false

    /// Method-aware stake summary (spec Screen 11). Names the concrete
    /// consequence the user just configured; falls back gracefully until the
    /// destination is linked. Used as the VoiceOver sentence for the stake block.
    private var summaryText: String {
        let amount = Int(state.titheAmount)
        switch state.selectedMethod {
        case .future:
            return "Step away from your commitment: $\(amount) moves to your \(state.destinationType.label)."
        case .cause:
            let cause = state.selectedCharity?.name ?? "the cause you chose"
            return "Step away from your commitment: $\(amount) goes to \(cause)."
        case .wellbeing:
            return "Step away from your commitment: hit your fitness goals to get back in."
        case .none:
            return "Step away from your commitment, and your tithe moves where you chose."
        }
    }

    /// The stake line minus the leading "$amount" token, so the amount can carry
    /// the lone red accent while the remainder stays ink. Mirrors `summaryText`
    /// case-for-case; the amount is `nil` for cases that name no figure.
    private var stakeAmount: String? {
        switch state.selectedMethod {
        case .future, .cause: return "$\(Int(state.titheAmount))"
        case .wellbeing, .none: return nil
        }
    }

    /// The remainder of the stake line (after the amount, when present).
    private var stakeRemainder: String {
        switch state.selectedMethod {
        case .future:
            return "moves to your \(state.destinationType.label)."
        case .cause:
            let cause = state.selectedCharity?.name ?? "the cause you chose"
            return "goes to \(cause)."
        case .wellbeing:
            return "Hit your fitness goals to get back in."
        case .none:
            return "Your tithe moves where you chose."
        }
    }

    var body: some View {
        ZStack {
            AppColor.sky.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                // Faint monogram glyph — sits just above the terminal word.
                Monogram(color: AppColor.ink.opacity(0.18), height: 40)
                    .opacity(markVisible ? 1 : 0)

                Spacer().frame(height: Space.lg)

                // Headline — terminal word.
                AppText.displayHero("Welcome.", color: AppColor.ink)
                    .multilineTextAlignment(.center)
                    .opacity(headlineVisible ? 1 : 0)

                Spacer().frame(height: Space.md)

                // Subtext — the promise.
                Text("Your attention should always go somewhere worthy. Now it will.")
                    .font(AppFont.body)
                    .foregroundColor(AppColor.ink62)
                    .multilineTextAlignment(.center)
                    .lineSpacing(6)
                    .opacity(subtextVisible ? 1 : 0)
                    .frame(maxWidth: 300)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer().frame(height: Space.lg)

                // Method-aware stake summary (spec Screen 11): a hairline rule,
                // an eyebrow, then the consequence line where ONLY the amount
                // carries the lone red accent (the commitment moment).
                VStack(alignment: .leading, spacing: Space.sm) {
                    Rectangle().fill(AppColor.hair).frame(height: 1)

                    AppText.eyebrow("Step away from your commitment", color: AppColor.ink40)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    stakeLine
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(maxWidth: 320)
                .opacity(subtextVisible ? 1 : 0)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(summaryText)

                Spacer()

                // Body — final line before the CTA.
                Text("Everything is set. Take your Tithe.")
                    .font(AppFont.bodySmall)
                    .foregroundColor(AppColor.ink40)
                    .multilineTextAlignment(.center)
                    .opacity(ctaVisible ? 1 : 0)
                    .accessibilityHidden(!ctaVisible)

                Spacer().frame(height: Space.md)

                SolidPill(title: "Begin") {
                    state.completeOnboarding()
                }
                .accessibilityHint("Completes onboarding and opens the Tithe dashboard")
                .opacity(ctaVisible ? 1 : 0)
                // Final commitment that finishes onboarding. Must not be
                // activatable by VoiceOver before the user has heard context.
                .accessibilityHidden(!ctaVisible)
                .padding(.bottom, Space.xxl)
            }
            .padding(.horizontal, Space.xl)
        }
        .onAppear {
            // Terminal moment of onboarding — one success haptic, guarded so a
            // re-appearance (e.g. returning from a sheet) never repeats it.
            if !didFireSuccessHaptic {
                didFireSuccessHaptic = true
                TitheHaptics.success()
            }
            if reduceMotion {
                markVisible = true
                headlineVisible = true
                subtextVisible = true
                ctaVisible = true
                return
            }
            // Staggered terminal reveal — AppMotion ease-out. Dramatic delays kept
            // (rare, first-impression beat where delight is allowed). Centered
            // emblem composition stays a pure fade, no rise.
            withAnimation(AppMotion.easeOut(0.8).delay(0.3)) {
                markVisible = true
            }
            withAnimation(AppMotion.easeOut(0.9).delay(0.9)) {
                headlineVisible = true
            }
            withAnimation(AppMotion.easeOut(0.9).delay(1.5)) {
                subtextVisible = true
            }
            withAnimation(AppMotion.easeOut(0.8).delay(2.2)) {
                ctaVisible = true
            }
        }
    }

    /// The consequence line. The amount (when the method names one) is the lone
    /// red accent; everything else is ink. Concatenated `Text` keeps it one
    /// wrapping paragraph.
    @ViewBuilder
    private var stakeLine: some View {
        let body: Text = {
            if let amount = stakeAmount {
                return Text(amount).foregroundColor(AppColor.red)
                    + Text(" \(stakeRemainder)").foregroundColor(AppColor.ink)
            } else {
                return Text(stakeRemainder).foregroundColor(AppColor.ink)
            }
        }()

        body
            .font(AppFont.body)
            .multilineTextAlignment(.leading)
            .lineSpacing(5)
            .fixedSize(horizontal: false, vertical: true)
    }
}

#Preview {
    Screen14_Celebration()
        .environmentObject(OnboardingState())
        .environmentObject(AuthService())
}
