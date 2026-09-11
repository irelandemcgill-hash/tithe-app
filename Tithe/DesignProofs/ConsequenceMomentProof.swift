import SwiftUI

// MARK: - ConsequenceMomentProof (THROWAWAY design proof — NOT wired into navigation)
//
// A visual-only alternate for the early-exit "consequence moment"
// (EarlyExitDecisionView, "13 Exit warning") on an ESPRESSO COVER — continuity with
// the dark active session it interrupts — with the amount-as-hero and self-transfer
// copy (the MEMBER moves the money; Tithe never touches it).
//
// This pass is a LAYOUT / TYPOGRAPHY study: the espresso cover is FLAT (the earlier
// grain + vignette atmosphere is removed), the type ramp is held constant, and only
// vertical placement/rhythm changes across `Layout`. The hero amount is CREAM (a
// statement by scale on the dark ground, ~15:1) — zero vibrantRed here.
//
// This file holds NO money/session logic, no @EnvironmentObject, and no navigation
// seam. It styles ONLY from the production design system (AppColor / AppFont / Space
// / Elevation) + existing components (AppText, Elevation.floatingControl, TitheHaptics).
//
// The shipped SlideToAct (AppControls) is hardcoded for LIGHT grounds (white track,
// ink labels) and is NOT modified. `SlideToActDark` below mirrors its mechanics
// exactly, recolored for the espresso ground.

struct ConsequenceMomentProof: View {

    enum Layout { case lowerThird, topAnchored, center, editorial }

    var amount: Int = 25
    var destination: String = "your savings"
    var minutesLeft: Int = 18
    var layout: Layout = .lowerThird
    var onKeepGoing: () -> Void = {}
    var onStepAway: () -> Void = {}

    var body: some View {
        ZStack {
            // Flat full-bleed espresso cover — held constant across every layout so the
            // A/B is placement/rhythm only (atmosphere pass removed for this study).
            LinearGradient(
                colors: [AppColor.espressoCoverTop, AppColor.deepEspresso, AppColor.espressoCoverBottom],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            layoutContent
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Space.xl)
                .padding(.top, Space.top)
                .padding(.bottom, Space.xxl)
        }
    }

    // MARK: - Layout compositions (SPACING / PLACEMENT only — shared type ramp)

    @ViewBuilder
    private var layoutContent: some View {
        switch layout {

        // Focal on the lower third, framed by dark space above (the B2 composition).
        case .lowerThird:
            VStack(alignment: .leading, spacing: 0) {
                header
                Spacer()
                focalCluster
                contextLine.padding(.top, Space.lg)
                Spacer().frame(maxHeight: Space.xxl)
                slide
            }

        // Content pinned high under the wordmark; all slack falls BELOW to the slide.
        case .topAnchored:
            VStack(alignment: .leading, spacing: 0) {
                header
                focalCluster.padding(.top, Space.xxl * 2)
                contextLine.padding(.top, Space.lg)
                Spacer()
                slide
            }

        // Cluster + context block centered between the wordmark and the slide.
        case .center:
            VStack(alignment: .leading, spacing: 0) {
                header
                Spacer()
                focalCluster
                contextLine.padding(.top, Space.lg)
                // Bottom slack bounded < top so the centered block nudges down until
                // the $25 optical center (which sits above the block centroid) lands
                // in the 46-50% band rather than at the block's true center.
                Spacer().frame(maxHeight: Space.top * 2 + Space.xxl)
                slide
            }

        // Editorial: the time-status rides the top row beside the wordmark over a fine
        // hairline; the focal sits lower-middle (no separate bottom context line).
        case .editorial:
            VStack(alignment: .leading, spacing: 0) {
                editorialHeader
                Spacer()
                focalCluster
                Spacer().frame(maxHeight: Space.xxl * 3)
                slide
            }
        }
    }

    // MARK: - Shared pieces (identical type ramp across every layout)

    /// Cream wordmark, top-left. (TitheLogo is tightly-cropped so it reads at 14pt;
    /// the official Wordmark SVG collapses to nothing that small.)
    private var wordmark: some View {
        Image("TitheLogo")
            .renderingMode(.template)
            .resizable()
            .scaledToFit()
            .frame(height: 14)
            .foregroundColor(AppColor.cream)
            .accessibilityLabel("Tithe")
    }

    /// Standard header: wordmark alone at the top inset.
    private var header: some View {
        HStack {
            wordmark
            Spacer()
        }
    }

    /// Editorial header: wordmark left + tracked time-status far right on a shared
    /// baseline, under a fine cream hairline spanning the content width.
    private var editorialHeader: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                wordmark
                Spacer()
                AppText.eyebrow("\(minutesLeft) min left", color: AppColor.cream40)
            }
            Rectangle()
                .fill(AppColor.cream.opacity(0.14))
                .frame(height: 0.5)
                .frame(maxWidth: .infinity)
                .padding(.top, Space.md)
                .accessibilityHidden(true)
        }
    }

    /// The focal cluster: eyebrow → cream amount → self-transfer body, one tight unit.
    /// Rhythm: eyebrow→amount = Space.xs (8), amount→body = Space.md (18).
    private var focalCluster: some View {
        VStack(alignment: .leading, spacing: 0) {
            AppText.eyebrow("If you step away now", color: AppColor.cream40)
                .frame(maxWidth: .infinity, alignment: .leading)

            // HERO amount — focal by SCALE on the dark ground (cream, ~15:1), not color.
            // numeralHero has no `relativeTo`; `.fixedSize()` renders it at design size.
            Text("$\(amount)")
                .font(AppFont.numeralHero)
                .tracking(AppFont.Track.numeralHero)
                .monospacedDigit()
                .foregroundColor(AppColor.cream)
                .fixedSize()
                .padding(.top, Space.xs)

            // Self-transfer body — calm, factual; measure tuned to 3 clean lines.
            Text("You move it to \(destination), from your own checking. Stay with the session and nothing moves.")
                .font(AppFont.bodyLarge)
                .foregroundColor(AppColor.cream72)
                .lineSpacing(7)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: 300, alignment: .leading)
                .padding(.top, Space.md)
        }
    }

    /// The bottom time-context line (omitted in the editorial variant, where the
    /// status rides the top row instead).
    private var contextLine: some View {
        Text("\(minutesLeft) minutes left.")
            .font(AppFont.bodySmall)
            .foregroundColor(AppColor.cream40)
    }

    /// Dark slide-to-attest, pinned above the Space.xxl bottom inset.
    private var slide: some View {
        SlideToActDark(
            onKeepGoing: onKeepGoing,
            onStepAway: onStepAway
        )
    }
}

// MARK: - SlideToActDark (proof-local — mirrors SlideToAct, recolored for espresso)
//
// A byte-for-byte mechanical mirror of AppControls.SlideToAct (trackHeight 60,
// knob 52, pad 4, threshold 0.85; commit on distance OR a deliberate flick
// [velocity > 600 && offset > 40%]; TitheHaptics.consequence() on commit; Reduce
// Motion honored; snap-back via AppMotion.snapBack; VoiceOver: a focusable "Keep
// going" button carrying a "Step away" custom action). ONLY the palette changes —
// the light frosted-white track becomes a cream tint on the dark ground.
private struct SlideToActDark: View {
    var keepGoingLabel: String = "Keep going"
    var stepAwayLabel: String = "Step away"
    let onKeepGoing: () -> Void
    let onStepAway: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var offset: CGFloat = 0
    @State private var completed = false

    private let trackHeight: CGFloat = 60
    private let knob: CGFloat = 52
    private let pad: CGFloat = 4
    /// Fraction of the track the knob must cross to commit.
    private let threshold: CGFloat = 0.85

    var body: some View {
        GeometryReader { geo in
            let trackWidth = geo.size.width
            let maxOffset = max(0, trackWidth - knob - pad * 2)
            let progress: Double = maxOffset > 0 ? Double(min(offset / maxOffset, 1)) : 0

            ZStack(alignment: .leading) {
                // Cream-tinted track with a cream hairline (espresso analogue of the
                // shipped frosted-white track + ink hairline).
                Capsule()
                    .fill(AppColor.cream.opacity(0.14))
                    .overlay(Capsule().strokeBorder(AppColor.cream.opacity(0.22), lineWidth: 1))

                // "Step away" destination label (right) — fades in as the knob nears.
                // Decorative: hidden from VoiceOver; the action is exposed on the
                // "Keep going" button below.
                Text(stepAwayLabel)
                    .font(AppFont.bodyMedium)
                    .foregroundColor(AppColor.cream40)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .padding(.trailing, 22)
                    .opacity(progress)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)

                // "Keep going" — the safe default, tappable. Sits clear of the knob
                // and fades out as the knob slides over it.
                Button {
                    guard !completed else { return }
                    onKeepGoing()
                } label: {
                    Text(keepGoingLabel)
                        .font(AppFont.labelStrong)
                        .foregroundColor(AppColor.cream)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.leading, knob)
                        .frame(height: trackHeight)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressOpacityStyle(pressedOpacity: 0.55))
                .opacity(max(0, 1 - progress * 1.8))
                // The custom action lives on the focusable button (not the
                // `.contain` container, where VoiceOver would never reach it) —
                // the non-drag path to the consequence confirm.
                .accessibilityAction(named: Text(stepAwayLabel)) { performStepAway() }

                // Draggable cream knob — the lone sanctioned shadow.
                Elevation.floatingControl(
                    Circle()
                        .fill(AppColor.cream)
                        .frame(width: knob, height: knob)
                        .overlay(
                            Image(systemName: "arrow.right")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(AppColor.ink)
                                .accessibilityHidden(true)
                        )
                )
                .offset(x: pad + offset)
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            guard !completed else { return }
                            offset = max(0, min(value.translation.width, maxOffset))
                        }
                        .onEnded { value in
                            guard !completed else { return }
                            // Commit on distance OR a deliberate flick (momentum) —
                            // a quick swipe shouldn't have to reach the full track.
                            let flicked = value.velocity.width > 600 && offset > maxOffset * 0.4
                            if offset >= maxOffset * threshold || flicked {
                                completed = true
                                withAnimation(reduceMotion ? nil : .spring(response: 0.3, dampingFraction: 0.8)) {
                                    offset = maxOffset
                                }
                                TitheHaptics.consequence()
                                onStepAway()
                            } else {
                                // Released short — snap back (springs survive interruption).
                                withAnimation(reduceMotion ? nil : AppMotion.snapBack) {
                                    offset = 0
                                }
                            }
                        }
                )
            }
        }
        .frame(height: trackHeight)
        .accessibilityElement(children: .contain)
    }

    /// Non-drag "Step away" path, exposed as a VoiceOver custom action on the
    /// "Keep going" button (the element focus actually lands on).
    private func performStepAway() {
        guard !completed else { return }
        completed = true
        TitheHaptics.consequence()
        onStepAway()
    }
}

// MARK: - Preview

#Preview {
    ConsequenceMomentProof()
}
