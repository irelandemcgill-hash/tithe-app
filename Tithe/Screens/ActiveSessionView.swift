import SwiftUI

// MARK: - ActiveSessionView (UI 2.0 — 02 "Cover · holding", slate ground)
//
// The screen users hold for 25+ minutes. The 2.0 cover trades the live MM:SS
// countdown for a calmer "X MINUTES IN." elapsed mark on the cool slate ground —
// deliberate anti-clock-watching. The timer logic is unchanged (the session still
// auto-completes when the clock runs out); only the display reads elapsed.
//
// "Step away" (ghost) triggers the in-app early-exit flow (Gate 2 → 13 Exit
// warning) via requestEarlyExit. Presented via fullScreenCover from DashboardView.

struct ActiveSessionView: View {
    /// Build 24: the cover is dismissible (session continues underneath).
    @Environment(\.dismiss) private var dismiss

    @EnvironmentObject var sessionService: SessionService
    @EnvironmentObject var onboardingState: OnboardingState

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var appeared = false

    /// TestFlight-only comparison toggle (founder ruling 2026-07-19): the
    /// boards' countdown ring vs the shipped calm elapsed mark. App Store
    /// installs always render elapsed regardless of the stored preference.
    @AppStorage("tithe.session.timerStyle") private var sessionTimerStyle = "elapsed"
    private var usesCountdown: Bool {
        BuildChannel.isTestFlight && sessionTimerStyle == "countdown"
    }

    /// Whole minutes elapsed since the session began (display reads "X MINUTES
    /// IN."). Derived from the live timer — no separate clock.
    private var minutesIn: Int {
        let elapsed = sessionService.durationMinutes * 60 - max(0, sessionService.remainingSeconds)
        return max(0, elapsed / 60)
    }

    /// Countdown display pieces — same live timer, remaining direction.
    private var remainingClock: String {
        let remaining = max(0, sessionService.remainingSeconds)
        return String(format: "%d:%02d", remaining / 60, remaining % 60)
    }
    private var elapsedFraction: CGFloat {
        let total = max(1, sessionService.durationMinutes * 60)
        let elapsed = total - max(0, sessionService.remainingSeconds)
        return min(1, max(0, CGFloat(elapsed) / CGFloat(total)))
    }

    /// The consequence line, cream on slate (no oxblood here — the money accent
    /// belongs to the exit-confirm moment, not the calm holding cover).
    private var consequenceLine: String {
        let amount = Int(onboardingState.titheAmount)
        switch onboardingState.selectedMethod {
        case .future:    return "$\(amount) to your Future"
        case .cause:     return "$\(amount) to \(onboardingState.selectedCharity?.name ?? "your cause")"
        case .wellbeing: return "Your fitness goal stands"
        case .none:      return "$\(amount) moves"
        }
    }

    var body: some View {
        ZStack {
            AppGradient.slate.ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.down")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(AppColor.cream40)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
                    .accessibilityLabel("Hide session. The session keeps running.")
                }
                .padding(.top, Space.sm)
                // Session label. Ad-hoc sessions carry no name yet (schedule-named
                // sessions will); a neutral eyebrow stands in for the mock's title.
                AppText.eyebrow("In session", color: AppColor.cream72)
                    .padding(.top, Space.top)
                    .opacity(appeared ? 1 : 0)

                Spacer()

                // Hero — one anchor, two displays. Elapsed is the shipped
                // default; the countdown ring (designer boards, Dashboard/
                // Active) exists behind the TestFlight comparison toggle.
                if usesCountdown {
                    ZStack {
                        Circle()
                            .stroke(AppColor.cream22, lineWidth: 6)
                        Circle()
                            .trim(from: 0, to: elapsedFraction)
                            .stroke(AppColor.cream, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                        VStack(spacing: Space.xs) {
                            Text(remainingClock)
                                .font(AppFont.numeralHero)
                                .foregroundColor(AppColor.champagne)
                                .monospacedDigit()
                            AppText.eyebrow("Time left", color: AppColor.cream40)
                        }
                    }
                    .frame(width: 230, height: 230)
                    .opacity(appeared ? 1 : 0)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(remainingClock) left in your session")
                    .accessibilityAddTraits(.updatesFrequently)
                } else {
                    AppText.displayHero("\(minutesIn) \(minutesIn == 1 ? "minute" : "minutes") in.", color: AppColor.champagne)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .opacity(appeared ? 1 : 0)
                        .accessibilityLabel("\(minutesIn) \(minutesIn == 1 ? "minute" : "minutes") into your session")
                        .accessibilityAddTraits(.updatesFrequently)
                }

                Spacer()

                // Consequence reminder.
                VStack(spacing: Space.xs) {
                    Text(consequenceLine)
                        .font(AppFont.bodyLarge)
                        .foregroundColor(AppColor.cream)
                        .multilineTextAlignment(.center)
                    AppText.eyebrow("If you step away now", color: AppColor.cream40)
                }
                .opacity(appeared ? 1 : 0)

                Spacer().frame(height: Space.lg)

                // Exit — quiet ghost. Routes to Gate 2 (13 Exit warning).
                GhostPill(title: "Step away", surface: .dark) {
                    TitheHaptics.tap()
                    sessionService.requestEarlyExit()
                }
                .opacity(appeared ? 1 : 0)
                // The exit triggers a real transfer — keep VoiceOver from
                // activating it before the context has faded in.
                .accessibilityHidden(!appeared)
                .accessibilityHint("Ends the session early and moves the amount you set")
                .padding(.bottom, Space.xxl)
            }
            .padding(.horizontal, Space.xl)
        }
        .onAppear {
            // Calm settle-in for the hold screen — a single simultaneous fade
            // (no stagger, no rise) suits the centered, anti-clock-watching mood.
            // AppMotion ease-out, longer (0.8s) because mood > snappiness here.
            withAnimation(AppMotion.gated(AppMotion.easeOut(0.8).delay(0.2), reduceMotion: reduceMotion)) {
                appeared = true
            }
        }
    }
}

// MARK: - Preview

#Preview {
    ActiveSessionView()
        .environmentObject(SessionService())
        .environmentObject(OnboardingState())
}
