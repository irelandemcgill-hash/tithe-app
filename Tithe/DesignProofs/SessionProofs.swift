import SwiftUI

// MARK: - SessionProofs (THROWAWAY design proofs — NOT wired into navigation)
//
// The two remaining `.planning/FOCUS-HOME-IMPL-SPEC.md` §3 overlays:
//   • `dInSession` → `SessionDialProof`     (host case "S")
//   • `dInMoved`   → `SettledMomentProof`   (host case "M")
//
// Neither holds money or session logic, neither reads a store or service, neither
// opens a navigation seam. Every control is inert. Styling is tokens only, over the
// palette and type ramp shared with `FocusHomeProof` / `UnlockOverlayProof`, so the
// four proof surfaces cannot drift apart.
//
// ════════════════════════════════════════════════════════════════════════════
// ⚠️ DEVIATION FROM THE DESIGN — the session ground is DARK, not `blue-50`.
//
// Spec §3 draws `dInSession` on full-bleed `blue-50`. This builds it on espresso
// `#1E1515` instead. The reason is not taste, and it is verified in code rather
// than assumed: the shipped app ALREADY renders the active session dark —
// `Tithe/Screens/ActiveSessionView.swift:62` fills with `AppGradient.slate`, which
// `AppDesignSystem.swift:109` defines as a flat `deepEspresso`. Two consequences:
//   1. Adopting blue-50 here would be a live behaviour change to the shipped
//      session screen, smuggled in as a visual proof.
//   2. It would break the loop's one continuous dark passage. Read end to end the
//      app now goes light dashboard → DARK session → DARK unlock → DARK settled,
//      and returns to light. Espresso is the ritual ground (spec §5 ruling 1 says
//      exactly that); putting the session on the daily ground erases the boundary
//      between "living" and "in it".
// The founder's §5 espresso ruling also applies: `#1E1515`, not the app's shipped
// `#271B1B`. FOR THE DESIGNER: this is the one place these proofs contradict the
// drawn screen, and it needs a ruling.
// ════════════════════════════════════════════════════════════════════════════
//
// Copy is transcribed or CORRECTED for layout proofing and is NOT brand-approved;
// anything promoted enters CopyBank marked `// pending review`. The `dInMoved`
// correction is mandatory, not stylistic — see `SettledCopy`.

// MARK: - dInSession — the dial

struct SessionDialProof: View {

    var minutesLeft: Int = 18
    /// Sample state: a 45-minute Deep Work block, 27 minutes in. The arc and the
    /// numeral must agree — 18 left of 45 IS 0.60 elapsed, and a proof that
    /// contradicts itself is not a proof.
    var elapsedFraction: CGFloat = 0.60
    var sessionName: String = "Deep Work"
    var method: String = "Future"
    var rate: Int = 25
    /// Inert.
    var onStayFocused: () -> Void = {}
    var onUnlockOptions: () -> Void = {}

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var arcShown = false

    var body: some View {
        ZStack {
            FocusHomePalette.espresso800.ignoresSafeArea()

            GeometryReader { proxy in
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        wordmark

                        Spacer(minLength: SessionMetrics.dialClearance)
                        dial
                            .frame(maxWidth: .infinity)
                        Spacer(minLength: SessionMetrics.dialClearance)

                        sessionLabel
                        termsLine
                            .padding(.top, SessionMetrics.labelToTerms)

                        stayFocusedButton
                            .padding(.top, SessionMetrics.termsToButton)
                        unlockOptionsButton
                            .padding(.top, SessionMetrics.buttonToText)
                    }
                    .padding(.horizontal, SessionMetrics.hPad)
                    .padding(.top, SessionMetrics.topPad)
                    .padding(.bottom, SessionMetrics.bottomPad)
                    .frame(minHeight: proxy.size.height, alignment: .top)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
        .onAppear {
            // The dial's arc settling into place is the whole motion budget for this
            // screen. Reduce Motion renders it already settled — no fade substitute,
            // because there is nothing to narrate.
            if reduceMotion {
                arcShown = true
            } else {
                withAnimation(.timingCurve(0.16, 1, 0.3, 1, duration: 0.9)) { arcShown = true }
            }
        }
    }

    // The real slab mark, tinted cream — consistent with the other two dark proofs.
    // (Spec §3 describes a letterspaced type wordmark because the design's HTML had
    // no asset. `UnlockOverlayProof` already overrode that for the same reason; three
    // dark screens must not disagree about what the brand mark is.)
    private var wordmark: some View {
        Image("TitheLogo")
            .renderingMode(.template)
            .resizable()
            .scaledToFit()
            .frame(height: SessionMetrics.wordmarkHeight)
            .foregroundColor(FocusHomePalette.butter200.opacity(0.70))
            .accessibilityLabel("Tithe")
    }

    // MARK: 236pt dial

    private var dial: some View {
        ZStack {
            // Track. ⚠️ A11Y DEVIATION: the conventional cream-at-14% ring measures
            // 1.49:1 on espresso-800 — but the UNFILLED remainder is what tells you
            // how much of the session is left, so an invisible track is the same
            // defect as the dashboard's invisible "future" week segments.
            //
            // 36% is not a round number; it is the solution to a two-sided constraint.
            // The track must clear 3:1 against the GROUND (it carries meaning) *and*
            // the arc must clear 3:1 against the TRACK (they are adjacent and encode
            // different things), and those pull in opposite directions: at 36% the
            // track reads 3.17:1 on espresso-800 and babyBlue reads 3.25:1 on the
            // track. Both clear. At 40% the arc-vs-track separation collapses to
            // 2.85:1; at 30% the track itself is 2.59:1. This is the window.
            Circle()
                .stroke(FocusHomePalette.butter200.opacity(0.36), lineWidth: SessionMetrics.ringWidth)

            Circle()
                .trim(from: 0, to: arcShown ? elapsedFraction : 0)
                .stroke(
                    AppColor.babyBlue,                       // 10.29:1 on espresso-800
                    style: StrokeStyle(lineWidth: SessionMetrics.ringWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))

            VStack(spacing: 4) {
                Text(timeString)
                    .font(FocusHomeType.display(44))
                    .tracking(SessionMetrics.timeTracking)   // -.035em × 44
                    .monospacedDigit()
                    .foregroundColor(FocusHomePalette.butter200)   // 16.49:1
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    // Ceiling: the numeral is set inside a fixed 236pt ring. largeTitle
                    // at accessibility1 is 1.29×, so 44 → 57pt, which still clears the
                    // ring's inner diameter. Beyond that it would cross the stroke.
                    // The same value is spoken in full by the dial's VoiceOver label.
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)

                Text("time left")
                    .font(FocusHomeType.body(14))
                    .foregroundColor(FocusHomePalette.creamMuted)  // 5.71:1
                    .lineLimit(1)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            }
            .padding(SessionMetrics.ringWidth * 2)
        }
        .frame(width: SessionMetrics.dialSize, height: SessionMetrics.dialSize)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(minutesLeft) minutes left in this session")
        .accessibilityValue("\(Int(elapsedFraction * 100)) percent elapsed")
    }

    private var timeString: String {
        String(format: "%d:%02d", minutesLeft, 0)
    }

    private var sessionLabel: some View {
        Text(sessionName)
            .font(FocusHomeType.display(20))
            .tracking(SessionMetrics.sessionTracking)   // +.02em × 20
            .textCase(.uppercase)
            .foregroundColor(.white)                    // 17.90:1
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var termsLine: some View {
        Text("Redirecting to \(method) · $\(rate)")
            .font(FocusHomeType.body(15))
            .foregroundColor(FocusHomePalette.creamBody)   // 8.94:1
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityLabel("Redirecting to \(method). \(rate) dollars if you unlock early.")
    }

    private var stayFocusedButton: some View {
        Button(action: onStayFocused) {
            Text("Stay focused")
                .font(FocusHomeType.medium(15))
                .foregroundColor(FocusHomePalette.espresso800)   // 10.29:1 on babyBlue
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 44)
                .background(Capsule().fill(AppColor.babyBlue))
                .contentShape(Capsule())
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.75))
        .accessibilityLabel("Stay focused")
        .accessibilityHint("Closes this and keeps the session running")
    }

    private var unlockOptionsButton: some View {
        Button(action: onUnlockOptions) {
            Text("Unlock options")
                .font(FocusHomeType.medium(15))
                .foregroundColor(.white.opacity(0.72))     // 9.63:1
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
        .accessibilityLabel("Unlock options")
        .accessibilityHint("Shows what unlocking early would cost")
    }
}

private enum SessionMetrics {
    static let hPad: CGFloat = 22
    static let topPad: CGFloat = 14
    static let bottomPad: CGFloat = 24

    static let wordmarkHeight: CGFloat = 13
    static let dialSize: CGFloat = 236          // spec §3
    static let ringWidth: CGFloat = 10
    static let dialClearance: CGFloat = 40

    static let labelToTerms: CGFloat = 8        // Space.xs
    static let termsToButton: CGFloat = 44      // Space.xxl
    static let buttonToText: CGFloat = 10

    // Tracking: em × size.
    static let timeTracking: CGFloat = -1.54    // -.035em × 44
    static let sessionTracking: CGFloat = 0.40  // +.02em  × 20
}

// MARK: - dInMoved — the settled moment

struct SettledMomentProof: View {

    var rate: Int = 25
    /// Inert.
    var onBackToDashboard: () -> Void = {}

    var body: some View {
        ZStack {
            // Spec §3 ground: `espresso-700 #332525`. One step up from the session's
            // #1E1515 — the room lightens slightly, and that is the entire reward.
            FocusHomePalette.espresso700.ignoresSafeArea()

            GeometryReader { proxy in
                ScrollView(showsIndicators: false) {
                    // ONE block, hung from the headline; ONE Spacer below it. The first
                    // pass used two unbounded Spacers and produced the same defect the
                    // unlock screen had — headline pinned top, rate floating at 44%,
                    // body stranded above the button, three disconnected events.
                    // Statement → silence → a door out. Nothing is centred.
                    VStack(alignment: .leading, spacing: 0) {
                        headline
                        rateBlock
                            .padding(.top, SettledMetrics.headlineToRate)
                        bodyLine
                            .padding(.top, SettledMetrics.rateToBody)
                        ledgerNote
                            .padding(.top, SettledMetrics.bodyToNote)

                        Spacer(minLength: SettledMetrics.noteToButton)

                        backButton
                    }
                    .padding(.horizontal, SettledMetrics.hPad)
                    .padding(.top, SettledMetrics.topPad)
                    .padding(.bottom, SettledMetrics.bottomPad)
                    .frame(minHeight: proxy.size.height, alignment: .top)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
    }

    // "It moved." — the design's line, unchanged. It is already member-neutral and
    // states a fact without congratulating anyone for it.
    private var headline: some View {
        Text(SettledCopy.headline)
            .font(FocusHomeType.display(24))
            .tracking(SettledMetrics.headlineTracking)
            .textCase(.uppercase)
            .foregroundColor(.white)                     // 14.66:1 on espresso-700
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    // The amount, quietly. No green, no checkmark, no seal — a closed obligation is
    // not a win, and the settled state RECEDES. Cream, at scale, and nothing else.
    private var rateBlock: some View {
        Text("$\(rate)")
            .font(FocusHomeType.display(64))
            .tracking(SettledMetrics.rateTracking)       // -.04em × 64
            .monospacedDigit()
            .foregroundColor(FocusHomePalette.butter200) // 13.51:1 on espresso-700
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .fixedSize(horizontal: false, vertical: true)
            // Ceiling: largeTitle at accessibility1 (1.29×) takes 64 → 83pt, which the
            // 358pt measure still holds. The figure is repeated verbatim in the body
            // line below, which scales all the way to AX5 — nothing is capped away.
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityLabel(SettledCopy.rateAccessibility(rate))
    }

    private var bodyLine: some View {
        Text(SettledCopy.body(rate))
            .font(FocusHomeType.body(14))
            .foregroundColor(FocusHomePalette.creamOnSettledBody)   // 7.72:1
            .lineSpacing(SettledMetrics.bodyLineSpacing)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var ledgerNote: some View {
        Text(SettledCopy.ledgerNote)
            .font(FocusHomeType.body(13))
            .foregroundColor(FocusHomePalette.creamOnSettledMuted)  // 5.15:1
            .lineSpacing(SettledMetrics.bodyLineSpacing)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Secondary, per spec — the only action, and it is a way out, not a trophy.
    private var backButton: some View {
        Button(action: onBackToDashboard) {
            Text(SettledCopy.back)
                .font(FocusHomeType.medium(15))
                .foregroundColor(.white)                 // 14.66:1
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 44)
                // The outline IS the button — so it is a meaningful graphic, not
                // decoration. Cream at 42% measures 3.63:1 on espresso-700; the
                // eyeballed 34% would have been 2.87:1 and failed 1.4.11.
                .background(
                    Capsule().strokeBorder(FocusHomePalette.butter200.opacity(0.42), lineWidth: 1)
                )
                .contentShape(Capsule())
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
        .accessibilityLabel(SettledCopy.back)
        .accessibilityHint("Closes this and returns to your dashboard")
    }
}

// MARK: - Settled copy
//
// ⚠️ MANDATORY CORRECTION, not a taste call. Spec §3 reads:
//     "Your attention redirected. $25 is moving to savings."
// That is the retired Dwolla model — it puts Tithe in the money path, which is false
// under the ratified self-transfer architecture. The member moves their own money;
// Tithe never touches it. Rewritten member-as-actor, in the CLEAR register (this is
// money and consequence, not warmth), standard capitalization, no em dashes, no
// exclamation, no "you owe Tithe" in any form.
//
// NOT brand-approved. If this surface ships, these strings enter CopyBank marked
// `// pending review` for tithe-copywriter / CMO.
private enum SettledCopy {
    static let headline = "It moved."

    /// Honest about PENDING: the transfer is initiated by the member, so the app can
    /// only say it will confirm arrival — never that it has arrived.
    static func body(_ rate: Int) -> String {
        "You moved $\(rate) to your savings. We'll confirm it landed."
    }

    /// The ratified nuance: the session is recorded whether or not the transfer
    /// clears, there is no fee, and nothing is owed to Tithe. Ever.
    static let ledgerNote = "It's recorded either way. There's no fee, and nothing is owed to Tithe."

    static let back = "Back to dashboard"

    static func rateAccessibility(_ rate: Int) -> String {
        "\(rate) dollars, moved to your savings."
    }
}

private enum SettledMetrics {
    static let hPad: CGFloat = 22
    static let topPad: CGFloat = 14
    static let bottomPad: CGFloat = 24

    /// Constants, not slack — the statement hangs from the headline as one unit.
    static let headlineToRate: CGFloat = 88   // Space.xxl × 2
    static let rateToBody: CGFloat = 18       // Space.md
    static let bodyToNote: CGFloat = 10
    /// Minimum air before the exit; all surplus lands here.
    static let noteToButton: CGFloat = 44

    static let bodyLineSpacing: CGFloat = 4
    static let headlineTracking: CGFloat = -0.48   // -.02em × 24
    static let rateTracking: CGFloat = -2.56       // -.04em × 64
}

// MARK: - Previews

#Preview("Session — dial (S)") {
    SessionDialProof()
}

#Preview("Settled — it moved (M)") {
    SettledMomentProof()
}
