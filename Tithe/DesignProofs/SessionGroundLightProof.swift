import SwiftUI

// MARK: - SessionDialLightProof (THROWAWAY — founder ground comparison, host case "SL")
//
// The design's `dInSession` as SPEC §3 DRAWS IT: full-bleed `blue-50`. Built only so
// the founder can judge the session-ground decision on rendered pixels instead of on
// argument. `SessionDialProof` (case "S") is untouched and remains the dark build.
//
// ✅ DECIDED 2026-07-27 — THE SESSION SHIPS DARK. This file LOST and is retained only
// as the evidence behind that ruling; it is not a live alternative and must not be
// promoted. The deciding fact is the measurement in the block below: the design's blue
// arc has no accessible window on this ground, so the light session can only be
// monochrome. Keep this file so nobody re-opens the question and re-derives the math.
//
// Dimensionally identical to the dark proof — same 236pt dial, same 10pt ring, same
// paddings, same copy, same sample state (18 of 45 min, 0.60 elapsed). ONLY the
// palette differs, so the comparison isolates the one variable under decision.
//
// ════════════════════════════════════════════════════════════════════════════
// ⚠️ THE DESIGN'S BLUE ARC CANNOT SHIP ON THIS GROUND. Measured, not asserted.
//
// The dial encodes state twice: the ARC is elapsed, the TRACK is what's left. Both
// carry meaning, so under WCAG 1.4.11 the track must clear 3:1 against the ground
// AND the arc must clear 3:1 against the track — they are adjacent and mean
// different things. On espresso-800 that system has a solution window (the dark
// proof sits at 36%: track 3.17:1, arc 3.25:1).
//
// On `blue-50` there is NO window for a blue arc. Searched every track alpha 4–88%:
//   • babyBlue arc  — best simultaneous pair is track 1.23:1 / arc 2.74:1. Fails.
//   • blue-500 arc  — only solves at track alpha ≥86%, i.e. a near-black ring on a
//                     near-white ground. Technically passing, visually absurd.
//   • blue-700 arc  — no window at any alpha (best 2.52 / 2.57).
// The near-white ground is the cause: it forces the track dark to be perceivable,
// and any blue dark enough to then separate from that track has stopped being blue.
//
// So this build INVERTS the dial to the only accessible light solution:
//   track = espresso-800 @ 56% (#79777B) — 4.06:1 on blue-50
//   arc   = espresso-800              — 4.04:1 on the track, 16.39:1 on the ground
// That clears both constraints with headroom (9 valid alphas), but it costs the blue
// accent entirely — the light session is necessarily MONOCHROME. That is a real
// consequence of the ground choice and the founder should see it, not be shielded
// from it. Do not "restore the blue" here without re-running the two-sided math.
// ════════════════════════════════════════════════════════════════════════════

struct SessionDialLightProof: View {

    var minutesLeft: Int = 18
    var elapsedFraction: CGFloat = 0.60
    var sessionName: String = "Deep Work"
    var method: String = "Future"
    var rate: Int = 25
    /// Inert.
    var onStayFocused: () -> Void = {}
    var onUnlockOptions: () -> Void = {}

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var arcShown = false

    // Verified values — see the header block.
    private let ground = FocusHomePalette.blue50
    private var trackColor: Color { FocusHomePalette.espresso800.opacity(0.56) }
    private let arcColor = FocusHomePalette.espresso800

    var body: some View {
        ZStack {
            ground.ignoresSafeArea()

            GeometryReader { proxy in
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        wordmark

                        Spacer(minLength: LightSessionMetrics.dialClearance)
                        dial
                            .frame(maxWidth: .infinity)
                        Spacer(minLength: LightSessionMetrics.dialClearance)

                        sessionLabel
                        termsLine
                            .padding(.top, LightSessionMetrics.labelToTerms)

                        stayFocusedButton
                            .padding(.top, LightSessionMetrics.termsToButton)
                        unlockOptionsButton
                            .padding(.top, LightSessionMetrics.buttonToText)
                    }
                    .padding(.horizontal, LightSessionMetrics.hPad)
                    .padding(.top, LightSessionMetrics.topPad)
                    .padding(.bottom, LightSessionMetrics.bottomPad)
                    .frame(minHeight: proxy.size.height, alignment: .top)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
        .onAppear {
            if reduceMotion {
                arcShown = true
            } else {
                withAnimation(.timingCurve(0.16, 1, 0.3, 1, duration: 0.9)) { arcShown = true }
            }
        }
    }

    /// Spec §3 asks for espresso-600 here — 8.92:1 on blue-50, so unlike the dark
    /// proof's cream tint this one can follow the drawn value exactly.
    private var wordmark: some View {
        Image("TitheLogo")
            .renderingMode(.template)
            .resizable()
            .scaledToFit()
            .frame(height: LightSessionMetrics.wordmarkHeight)
            .foregroundColor(FocusHomePalette.espresso600)
            .accessibilityLabel("Tithe")
    }

    private var dial: some View {
        ZStack {
            Circle()
                .stroke(trackColor, lineWidth: LightSessionMetrics.ringWidth)

            Circle()
                .trim(from: 0, to: arcShown ? elapsedFraction : 0)
                .stroke(
                    arcColor,
                    style: StrokeStyle(lineWidth: LightSessionMetrics.ringWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))

            VStack(spacing: 4) {
                Text(timeString)
                    .font(FocusHomeType.display(44))
                    .tracking(LightSessionMetrics.timeTracking)
                    .monospacedDigit()
                    .foregroundColor(FocusHomePalette.espresso800)   // 16.39:1
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)

                Text("time left")
                    .font(FocusHomeType.body(14))
                    .foregroundColor(FocusHomePalette.textMuted)     // 5.11:1
                    .lineLimit(1)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            }
            .padding(LightSessionMetrics.ringWidth * 2)
        }
        .frame(width: LightSessionMetrics.dialSize, height: LightSessionMetrics.dialSize)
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
            .tracking(LightSessionMetrics.sessionTracking)
            .textCase(.uppercase)
            .foregroundColor(FocusHomePalette.espresso800)   // 16.39:1
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var termsLine: some View {
        Text("Redirecting to \(method) · $\(rate)")
            .font(FocusHomeType.body(15))
            .foregroundColor(FocusHomePalette.textMuted)     // 5.11:1
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityLabel("Redirecting to \(method). \(rate) dollars if you unlock early.")
    }

    /// Spec §3's "blue Button". blue-500 fill is 3.37:1 on blue-50 (clears 1.4.11);
    /// the label must be ESPRESSO, not white — white on blue-500 is only 3.68:1 and
    /// fails 1.4.3 as text. Espresso-800 on blue-500 is 4.87:1.
    private var stayFocusedButton: some View {
        Button(action: onStayFocused) {
            Text("Stay focused")
                .font(FocusHomeType.medium(15))
                .foregroundColor(FocusHomePalette.espresso800)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 44)
                .background(Capsule().fill(FocusHomePalette.blue500))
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
                .foregroundColor(FocusHomePalette.textMuted)     // 5.11:1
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

/// Duplicated from `SessionProofs.swift`'s file-private `SessionMetrics` ON PURPOSE —
/// the comparison is only honest if both builds are dimensionally identical, and
/// widening the original's access just to share throwaway constants would touch a
/// file that is already verified. Keep these values in lockstep with that enum.
private enum LightSessionMetrics {
    static let hPad: CGFloat = 22
    static let topPad: CGFloat = 14
    static let bottomPad: CGFloat = 24

    static let wordmarkHeight: CGFloat = 13
    static let dialSize: CGFloat = 236
    static let ringWidth: CGFloat = 10
    static let dialClearance: CGFloat = 40

    static let labelToTerms: CGFloat = 8
    static let termsToButton: CGFloat = 44
    static let buttonToText: CGFloat = 10

    static let timeTracking: CGFloat = -1.54
    static let sessionTracking: CGFloat = 0.40
}
