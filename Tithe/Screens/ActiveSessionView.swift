import SwiftUI

// MARK: - ActiveSessionView (core-loop rebuild Task 8 — the shield, spec §4.4, CL-5/CL-8)
//
// Full body rebuild around `CountdownDial` (Task 4, `CoreLoopControls.swift`).
// Retires the `tithe.session.timerStyle` TestFlight comparison toggle (CL-5:
// "the dial is the only style now") — the old elapsed-mark / countdown-ring
// A/B is gone; every build renders the same dial.
//
// Ground: espresso radial DEFAULT (`radial-gradient(130% 90% at 50% 0%,
// #342624 0%, #1A1211 56%, #0E0908 100%)` — the same radial CommitReviewView
// already renders, per the comp's own `shieldGround` derivation), or the
// `shieldPhotoGround` photograph behind the `sessionGround` Settings toggle
// (CL-8). The photo ground is mounted through `EditorialImageView` with NO
// content closure — a pure ground layer, exactly like `CommitReviewView`'s
// `commitReviewGround` mount — because `EditorialImageView`'s content-closure
// path CLIPS whatever it's given to the slot's `photographicBand` (here,
// `0.7024...1.0` of the frame — see `placedContent` in `EditorialImageView`),
// which would crop this screen's header/dial column down to just the bottom
// button stack. The column below is laid out as an ordinary sibling instead.
//
// Column geometry (spec §4.4, comp verbatim): symbol (42×26, blue 0.92) →
// 64pt gap → session name caps → "Redirecting to {path}" → spring →
// `CountdownDial` 296×296 → spring → filled "Stay focused" → quiet
// "Unlock options" → 24pt. No terms cells (locked).
//
// LEGIBILITY, stated honestly (carried finding from Task 5's
// `ImagerySlot.swift` — see `.shieldPhoto`'s `photographicBand` doc comment):
// the photo ground's 5-stop scrim dips BELOW the 0.62 AA floor from y≈0.028
// to y≈0.7024 of the frame. The symbol/session-name/redirect header sits at
// the very top of that dip (roughly y=0.14-0.22 in the 874pt reference
// frame), and the dial's own center sits inside it too — only the button
// stack at the very bottom (y≥0.7024) is inside the ramp's AA-holding
// region. This mirrors `.manifestoWash`'s honestly-stated AA-large-only
// carve-out: over the WORST-CASE photograph (pure white), the header/dial
// text on the photo ground is not guaranteed to clear AA-normal contrast.
// The espresso ground (the DEFAULT) carries no such risk — its cream-on-flat-
// espresso pairing already clears AA everywhere. Verified on-simulator with
// both grounds per this task's report.
//
// A minimal top-right "hide" chevron is kept (not part of the spec's locked
// column — an overlay beside it) because `HomeView.activeCover` presents
// this view with `.interactiveDismissDisabled(true)`; without an in-view
// `dismiss()` call, a member could never hide the shield and return to Home
// while the session keeps running (`HomeView.sessionCoverHidden` / the
// "View terms" re-open affordance on `HomeActiveHero` depend on exactly this
// round trip). Service wiring kept per the task brief.
struct ActiveSessionView: View {
    @Environment(\.dismiss) private var dismiss

    /// Fix plan A (2026-09-15), row A13 / ruling R-J. TRUE is the shipped answer and every
    /// shipped mount keeps it (`HomeView.activeCover`'s Release arm, the preview), so Release is
    /// unchanged. `RedesignShieldFlow` passes false for `.fitnessConsequenceActive`, the one
    /// phase where `sessionService.requestUnlockOptions()` returns silently
    /// (`SessionPhase.isRunningFocusSession` is false there) and the secondary below would be a
    /// control that does nothing while promising, through its own hint, to review the member's
    /// options for ending early.
    var showsSecondary: Bool = true

    @EnvironmentObject var sessionService: SessionService
    @EnvironmentObject var onboardingState: OnboardingState

    /// CL-8: espresso radial is the DEFAULT; the photo ground lives behind
    /// this Settings toggle (`SettingsView.shieldSection`).
    @AppStorage(SessionGroundPreference.key) private var sessionGround = SessionGroundPreference.espresso

    private var isPhotoGround: Bool { sessionGround == .photograph }

    /// Extra breathing room ADDED on top of whatever the device's own
    /// safe-area/Dynamic-Island top inset already is — the content column
    /// below deliberately does NOT call `.ignoresSafeArea()`, so SwiftUI
    /// reserves the real per-device inset first and this is purely
    /// supplementary. That is what "derives from safe-area top, never
    /// hardcoded under the island" (spec §4.4) means in practice: the real
    /// TOTAL top offset lands around 87pt on a standard, non-Dynamic-Island
    /// device (~47pt inset + this 40pt) and ~99pt on a Dynamic Island device
    /// (~59pt inset + this 40pt) — meaningfully short of the comp's 126pt
    /// figure, not a reproduction of it. 40 was picked by on-simulator visual
    /// judgment (this task's verification screenshots) rather than solved
    /// for 126, because deriving the offset from the safe area — the whole
    /// point, so the symbol can never land under the island — means there is
    /// no single constant that hits 126 on every device; the alternative
    /// (hardcoding a larger constant to force 126 on a standard device) would
    /// push the symbol needlessly far down on an already-larger-inset device
    /// for no benefit. Same convention `CommitPathsView`'s
    /// `Color.clear.frame(height: 56)` and `CommitReviewView`'s
    /// `topBar.padding(.top, 24)` already establish for this dark-screen
    /// family — neither reproduces its own comp figure exactly either.
    private static let symbolTopExtraGap: CGFloat = 40

    var body: some View {
        ZStack {
            ground.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer().frame(height: Self.symbolTopExtraGap)

                Monogram(color: TitheDark.blue.opacity(0.92), height: 26)
                    .accessibilityHidden(true)

                Spacer().frame(height: 64)

                Text(sessionNameDisplay)
                    .font(TitheType.title29)
                    .tracking(TitheType.Tracking.title29)
                    .textCase(.uppercase)
                    .foregroundColor(TitheDark.ink)
                    .multilineTextAlignment(.center)

                Spacer().frame(height: 8)

                Text(CopyBank.Shield.redirectingTo(path: redirectPathLabel))
                    .font(TitheType.small15)
                    .foregroundColor(TitheDark.ink.opacity(0.76))
                    .multilineTextAlignment(.center)

                Spacer()

                dial

                Spacer()

                controls

                Spacer().frame(height: 24)
            }
            .padding(.horizontal, 32)
        }
        .overlay(alignment: .topTrailing) { hideButton }
        .showThirds()
    }

    // MARK: - Ground (spec §4.4, CL-8)

    @ViewBuilder
    private var ground: some View {
        if isPhotoGround {
            // Flat espresso behind the photo — the comp's own `shieldGround`
            // when `ground === 'photograph'` (`TitheDark.photoGround`,
            // `#100B0A`, the same flat CommitPathsView's ground uses), with
            // the photo + 5-stop scrim painted over it by
            // `EditorialImageView`. No content closure — see the file header
            // for why.
            TitheDark.photoGround
            EditorialImageView(slot: .shieldPhotoGround)
        } else {
            espressoRadial
        }
    }

    /// The comp's own `shieldGround` default: `radial-gradient(130% 90% at
    /// 50% 0%, #342624 0%, #1A1211 56%, #0E0908 100%)` — identical to
    /// `CommitReviewView`'s radial, now the shared `TitheDark.radial(top:)`
    /// builder both screens route through.
    private var espressoRadial: some View {
        TitheDark.radial(top: TitheDark.radialTopEspresso)
    }

    // MARK: - Session name / redirect line (live data, spec §4.4)

    /// No per-session name is threaded through `SessionService` yet — see
    /// `CopyBank.Shield.defaultSessionName`'s own doc comment. Every session
    /// reads that fallback until session naming is wired end to end.
    private var sessionNameDisplay: String {
        CopyBank.Shield.defaultSessionName
    }

    /// The live "{path}" fragment — the member's own destination name where
    /// one exists (future path), the chosen charity's name (philanthropy), or
    /// the short redirect label as the honest fallback (spec §8: never a
    /// fixed mock string where live data exists). Mirrors
    /// `SessionSetupView.pathShortLabel`'s method switch, extended with the
    /// live custom-name/charity-name lookups `SessionLiveActivityController
    /// .currentConsequenceLine()` already performs for the same underlying
    /// destination.
    private var redirectPathLabel: String {
        switch onboardingState.selectedMethod {
        case .future:
            return DestinationNaming.sanitize(OnboardingStore().loadDestinationName())
                ?? CopyBank.Redesign.Onboarding.redirectLabel(for: .future)
        case .cause:
            return onboardingState.selectedCharity?.name
                ?? CopyBank.Redesign.Onboarding.redirectLabel(for: .cause)
        case .wellbeing:
            return CopyBank.Redesign.Onboarding.redirectLabel(for: .wellbeing)
        case .none:
            return CopyBank.Redesign.Onboarding.redirectLabel(for: .future)
        }
    }

    // MARK: - Dial (spec §4.4 — minute precision, no per-second redraws)

    /// The session's wall-clock end, when the current phase carries one.
    /// Deliberately NOT `sessionService.remainingSeconds` — that `@Published`
    /// property ticks every second (`SessionService.startTimer`'s
    /// `Timer.publish(every: 1, ...)`), and reading it here would make the
    /// dial recompute every second despite the `TimelineView` below. Reading
    /// the immutable `scheduledEnd` instead means the dial's own remaining-
    /// minutes math only depends on `context.date`, which `TimelineView`
    /// advances on its own 60s schedule — `CountdownDial`'s 60-tick ring and
    /// center figure are frozen between those ticks regardless of how often
    /// the surrounding view's body re-evaluates for unrelated reasons.
    private var scheduledEnd: Date? {
        switch sessionService.phase {
        case .active(let end): return end
        case .fitnessConsequenceActive(let end): return end
        default: return nil
        }
    }

    private func remainingMinutes(at date: Date) -> Double {
        guard let scheduledEnd else {
            // No wall-clock end on this phase (the exit-chain's own gate
            // phases carry none) — fall back to the last-known seconds
            // rather than freezing at a stale value.
            return Double(max(0, sessionService.remainingSeconds)) / 60
        }
        return max(0, scheduledEnd.timeIntervalSince(date) / 60)
    }

    private var dial: some View {
        TimelineView(.periodic(from: .now, by: 60)) { context in
            CountdownDial(
                total: Double(sessionService.durationMinutes),
                remaining: remainingMinutes(at: context.date),
                subtitle: CopyBank.Shield.dialSubtitle
            )
        }
    }

    // MARK: - Controls (spec §4.4)

    private var controls: some View {
        VStack(spacing: 10) {
            Button {
                // No-op affirm — the member is telling themselves they're
                // staying, not the app. Soft haptic only.
                TitheHaptics.tap()
            } label: {
                Text(CopyBank.Shield.stayFocused)
                    .font(TitheType.ctaLabel15)
                    .tracking(TitheType.Tracking.ctaLabel15)
                    .textCase(.uppercase)
                    .foregroundColor(TitheDark.inkOnBlue)
                    .frame(maxWidth: .infinity, minHeight: 54)
                    .background(TitheDark.blue, in: Capsule())
            }
            .buttonStyle(PressOpacityStyle(pressedOpacity: 0.85))
            .accessibilityHint("Stays in the session")

            // Row A13: hidden, not disabled. A disabled control still states that an escape
            // exists here, and no register string names why it would be closed (no new
            // member-facing copy this round), so the honest draw is no draw.
            if showsSecondary {
                Button {
                    sessionService.requestUnlockOptions()
                } label: {
                    Text(CopyBank.Shield.unlockOptions)
                        .font(TitheType.ctaLabel15)
                        .foregroundColor(TitheDark.ink.opacity(0.78))
                        .padding(.vertical, 12)
                        .padding(.horizontal, 20)
                }
                .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
                .accessibilityHint("Review your options for ending the session early")
            }
        }
    }

    // MARK: - Hide (not part of the locked column — see file header)

    private var hideButton: some View {
        Button { dismiss() } label: {
            Image(systemName: "chevron.down")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(TitheDark.ink.opacity(0.72))
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
        .accessibilityLabel("Hide session. The session keeps running.")
    }
}

// MARK: - Shield ground preference (CL-8)

/// Espresso radial DEFAULT vs the `shieldPhotoGround` photograph — the
/// `sessionGround` setting spec §4.4/CL-8 names. `String` `RawRepresentable`
/// so `@AppStorage` can store it directly (same mechanism the retired
/// `tithe.session.timerStyle` toggle used with raw strings).
enum SessionGroundPreference: String {
    case espresso
    case photograph

    static let key = "tithe.session.sessionGround"
}

// MARK: - Preview

#Preview {
    ActiveSessionView()
        .environmentObject(SessionService())
        .environmentObject(OnboardingState())
}
