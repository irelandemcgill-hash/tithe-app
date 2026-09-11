import SwiftUI

// MARK: - UnlockOverlayProof (THROWAWAY design proof — NOT wired into navigation)
//
// The `dInUnlock` overlay from `.planning/FOCUS-HOME-IMPL-SPEC.md` §3 — "the fork" of
// the north star's six signature moments (§4.3): the one screen that carries the whole
// product, and the one that should be the most beautifully restrained.
//
// COMPOSITION — SETTLED (founder ruling). Two compositions were built, rendered and
// measured side by side: the imported design's 3-up photographic row with the rate over
// a scrim, and an editorial masthead with no imagery. THE EDITORIAL COMPOSITION WON —
// three lifestyle photographs at the moment of consequence dilute the one thing that
// matters, the amount, and the row was a large part of why the screen carried 36% dead
// space. The photographic composition is REMOVED, not branched: one unlock type, one
// launch string (`TITHE_DESIGN_PROOF=U`).
//
// GROUND — LOCKED (founder ruling, settling spec §5 conflict 2):
// full-bleed espresso `#1E1515` with the rate in cream `#FFF6D0`, so the amount
// is focal by SCALE and warmth rather than by alarm colour. The design's
// full-rouge `red-700 #8E1818` treatment was built, rendered and measured
// side-by-side, then rejected. It is REMOVED, not branched — there is zero
// rouge anywhere on this screen.
//
// §5 COPY CORRECTION (mandatory): the design's body line "Your rate moves from
// checking to savings." is the retired Dwolla model and is false under the
// ratified self-transfer architecture. Tithe never touches the money — the
// MEMBER moves it. Corrected to member-as-actor phrasing; see `Copy` below.
// No "we move it", no identity-verification language.
//
// Holds NO money/session logic, no @EnvironmentObject, no navigation seam. Every
// control is inert: the slide animates and fires a haptic, then calls an empty
// closure. Styling is tokens only — `FocusHomePalette` / `FocusHomeType` (shared
// with FocusHomeProof so #1E1515 is typed once) over the shipped AppFont faces.
//
// ASSET STATUS — the wordmark is REAL; there is no imagery on this screen at all.
//   • Wordmark — REAL. `TitheLogo` (the shipped `tithe-wordmark-cream.png`),
//     template-rendered and tinted cream. This replaces the letterspaced Neue
//     Haas approximation the design's HTML used because it had no asset; the
//     brand mark is a slab, not a tracked-out sans, so the real file is strictly
//     more accurate.
//   • Photography — NONE. See the retired-selection note below.
//
// ─── RETIRED WITH THE PHOTO ROW, KEPT ON THE RECORD: the imagery selection ──────
// The imported design's own three files (`still-life-blue.png`, `tennis-balls-trim.png`,
// `coffee-silk-trim.png`) each exceed the design API's 256 KiB fetch cap and come back
// truncated — unobtainable, not merely missing. Three FOUNDER-APPROVED brand frames
// were selected to carry the row instead, chosen for this moment's register (calm,
// daylight, still — a member is about to move $25 because they broke focus; nothing
// celebratory, no flash, no fitness frames) and for measured type contrast over the
// middle frame:
//     left   objects at rest       ← approved/tithe-blue-sofa.png
//              blue suede, a camera and cash at rest on a glass side table.
//     middle attention held        ← approved/apartment-chess.jpg
//              the closest true analogue to the design's "still-life-blue":
//              blue-forward daylight interior, attention held over a board.
//              Chosen for the middle specifically because its bottom-leading
//              quadrant (rug + sofa base) was the calmest of the candidates —
//              MEASURED, with the design's scrim unchanged, the cream rate held
//              at 10.82:1 worst-pixel / 17.57:1 mean. The scrim never had to be
//              strengthened to make the type legal.
//     right  the phone surrendered ← app-set/05-shield-blocked-moment.jpg
//              white gloves, a phone on a silver salver. The app-set's own frame
//              for the shield-blocked moment — which is this screen.
// Left→right the row read: objects at rest → attention held → the phone taken away.
// The three derived imagesets (`unlock-objects-at-rest`, `unlock-still-life-blue`,
// `unlock-phone-surrendered`) are deleted along with the composition. If a future
// surface wants photography at the moment of consequence, THIS is the starting point —
// the register, the three frames, and the measured scrim result — not a fresh guess.
// ───────────────────────────────────────────────────────────────────────────────
//
// It ports the masthead pattern already validated in `ConsequenceMomentProof.editorial`
// — wordmark and a tracked status on one baseline over a fine cream rule, focal in the
// lower-middle — and holds everything else constant with the rest of the espresso set:
// the same espresso #1E1515 ground, the same self-transfer body line, the same
// `SlideToConfirmUnlock` haptic/threshold/Reduce-Motion behaviour and the same
// VoiceOver commit path, the same "Never mind, stay focused" exit.
//
// Deviation from the validated original, on purpose: its eyebrow and status are set in
// `AppColor.cream40`, which measures **3.61:1** on espresso-800 and fails 1.4.3 as
// text. Both are raised to `FocusHomePalette.creamMuted` (cream 55%, **5.71:1**).
// The hairline rule stays at 14% — it is decoration and carries nothing.
//
// Copy is transcribed/corrected for layout proofing — NOT brand-approved.
// Anything promoted to a shipping surface enters CopyBank `// pending review`.

struct UnlockOverlayProof: View {

    var rate: Int = 25
    var minutesLeft: Int = 18
    /// Inert — the proof has no navigation seam and no session/money logic.
    var onConfirmUnlock: () -> Void = {}
    var onStayFocused: () -> Void = {}

    var body: some View {
        ZStack {
            /// Full-bleed espresso — the locked ground.
            FocusHomePalette.espresso800.ignoresSafeArea()

            // At default sizes the content is exactly the height of the safe area, so
            // `minHeight` makes this behave as a fixed composition and the ScrollView
            // never scrolls — the layout below is byte-identical to a plain VStack.
            // At accessibility sizes the same content simply exceeds the screen, and
            // scrolling is the only honest answer: this is a consequence screen, so
            // nothing on it may be truncated or pushed off.
            GeometryReader { proxy in
                ScrollView(showsIndicators: false) {
                    composition
                        .padding(.horizontal, UnlockMetrics.hPad)
                        .padding(.top, UnlockMetrics.topPad)
                        .padding(.bottom, UnlockMetrics.bottomPad)
                        .frame(minHeight: proxy.size.height, alignment: .top)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
    }

    /// CONTENT HANGS FROM THE LETTERHEAD. A masthead is not a header that floats
    /// content beneath it — the statement starts a fixed measure below the rule and
    /// stays there. So the gap under the masthead is a CONSTANT, never a Spacer, and
    /// exactly one unbounded Spacer sits between the body line and the slide, taking
    /// all surplus. Nothing on this screen is centred.
    ///
    /// (First pass bounded the BOTTOM spacer instead, which parked ~275pt of dead
    /// espresso between the rule and the eyebrow — the same defect, relocated. The
    /// gap below is tuned so the rate's optical centre measures inside the 34–40%
    /// band; see the report for the value taken off the render.)
    private var composition: some View {
        VStack(alignment: .leading, spacing: 0) {
            masthead
            focalCluster
                .padding(.top, UnlockMetrics.mastheadToFocal)
            Spacer(minLength: UnlockMetrics.focalClearance)
            SlideToConfirmUnlock(
                label: Copy.slideLabel,
                accessibilityHint: Copy.slideHint(rate),
                onConfirm: onConfirmUnlock
            )
            stayFocused
                .padding(.top, UnlockMetrics.slideToTextButton)
        }
    }

    // MARK: - Masthead
    //
    // The wordmark is the REAL brand mark, tinted cream. The design drew a
    // letterspaced type wordmark because its HTML had no asset. The app ships
    // `tithe-wordmark-cream.png` (`TitheLogo`), which is the actual slab lockup —
    // template-rendered so the cream tint comes from the token, not the file.
    // Sized to the design's optical weight at 12–14pt.

    private var masthead: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Image("TitheLogo")
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(height: UnlockMetrics.wordmarkHeight)
                    .foregroundColor(FocusHomePalette.butter200.opacity(0.70))
                    .accessibilityLabel("Tithe")
                Spacer(minLength: 0)
                AppText.eyebrow(Copy.minutesLeft(minutesLeft), color: FocusHomePalette.creamMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Rectangle()
                .fill(FocusHomePalette.creamRule)
                .frame(height: 0.5)
                .frame(maxWidth: .infinity)
                .padding(.top, UnlockMetrics.ruleGap)
                .accessibilityHidden(true)
        }
    }

    // MARK: - Focal cluster — eyebrow → cream rate → self-transfer line

    private var focalCluster: some View {
        VStack(alignment: .leading, spacing: 0) {
            AppText.eyebrow(Copy.eyebrow, color: FocusHomePalette.creamMuted)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)

            // Focal by SCALE on the dark ground — cream on espresso-800 is 16.49:1.
            // Rebound to `.largeTitle` so it moves with Dynamic Type at all (the
            // shipped `AppFont.numeralHero` never does), then ceiled at accessibility1:
            // largeTitle AX1 is 44/34 = 1.29×, so 72 → 93pt, and "$25" stays inside the
            // 358pt measure. The figure is read verbatim by VoiceOver at any size.
            Text("$\(rate)")
                .font(FocusHomeType.display(72))
                .tracking(UnlockMetrics.rateTracking)
                .monospacedDigit()
                .foregroundColor(FocusHomePalette.butter200)   // the locked focal treatment
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .padding(.top, UnlockMetrics.eyebrowToRate)
                .accessibilityLabel(Copy.rateAccessibility(rate))

            Text(Copy.body)
                .font(FocusHomeType.body(16.5))
                .foregroundColor(FocusHomePalette.creamBody)
                .lineSpacing(UnlockMetrics.bodyLineSpacing)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: UnlockMetrics.bodyMeasure, alignment: .leading)
                .padding(.top, UnlockMetrics.rateToBody)
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: - "Never mind, stay focused"

    private var stayFocused: some View {
        Button(action: onStayFocused) {
            Text(Copy.stayFocused)
                .font(FocusHomeType.medium(15))
                .foregroundColor(.white.opacity(0.72))   // 9.63:1
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity)
                // Minimum, not fixed — the label grows the target instead of clipping.
                .frame(minHeight: UnlockMetrics.textButtonHeight) // ≥44pt target
                .contentShape(Rectangle())
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
        .accessibilityLabel(Copy.stayFocused)
        .accessibilityHint("Closes this and keeps your apps locked. Nothing moves.")
    }
}

// MARK: - Copy (see the §5 correction above)

private enum Copy {
    /// CORRECTED. Design read: "Your rate moves from checking to savings."
    /// (Dwolla-era; implies Tithe moves it — false). Member-as-actor now.
    static let body = "You move it from your checking to your savings."

    static let slideLabel = "Slide to unlock"
    static let stayFocused = "Never mind, stay focused"

    /// NEW string — not brand-approved. This composition is the chosen one, so when it
    /// is promoted to a shipping surface this enters CopyBank marked `// pending review`
    /// for tithe-copywriter / CMO. Drafted in the CLEAR register (this is money and
    /// consequence), and deliberately parallel to the validated `"If you step away now"`
    /// eyebrow so the two consequence surfaces read as one voice.
    static let eyebrow = "If you unlock now"

    static func minutesLeft(_ minutes: Int) -> String { "\(minutes) min left" }

    static func rateAccessibility(_ rate: Int) -> String {
        "\(rate) dollars. What you move if you unlock now."
    }

    static func slideHint(_ rate: Int) -> String {
        "Unlocks your apps now. You move \(rate) dollars from your checking to your savings."
    }
}

// MARK: - SlideToConfirmUnlock (proof-local)
//
// Mirrors the mechanics of the shipped SlideToAct / the proof's SlideToActDark
// (commit on distance OR a deliberate flick, haptic on commit, Reduce Motion
// honoured, snap-back via AppMotion.snapBack) at the design's `dInUnlock`
// metrics: 56pt butter-100 track, 46pt espresso-800 knob, label fades on drag.
private struct SlideToConfirmUnlock: View {
    let label: String
    let accessibilityHint: String
    let onConfirm: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var offset: CGFloat = 0
    @State private var completed = false

    private let trackHeight: CGFloat = 56
    private let knob: CGFloat = 46
    private let pad: CGFloat = 5
    /// Fraction of the track the knob must cross to commit.
    private let threshold: CGFloat = 0.85

    var body: some View {
        GeometryReader { geo in
            let maxOffset = max(0, geo.size.width - knob - pad * 2)
            let progress: Double = maxOffset > 0 ? Double(min(offset / maxOffset, 1)) : 0

            ZStack(alignment: .leading) {
                Capsule().fill(FocusHomePalette.butter100)

                // Label fades as the knob travels (design behaviour).
                Text(label)
                    .font(FocusHomeType.medium(15))
                    // Ceiling: the label is set inside a 56pt track whose geometry the
                    // knob depends on. subheadline at accessibility2 is 30/15 = 2.0×,
                    // so 15 → 30pt, whose line box (~36pt) still sits inside 56pt with
                    // air. Past that the label would overrun the track. The control is
                    // already 56pt — 27% over the 44pt minimum — and VoiceOver reaches
                    // the same commit through `.accessibilityAction`, so no member is
                    // gated on reading this label.
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .foregroundColor(FocusHomePalette.espresso800)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.leading, knob)
                    .opacity(max(0, 1 - progress * 1.8))
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)

                Circle()
                    .fill(FocusHomePalette.espresso800)
                    .frame(width: knob, height: knob)
                    .overlay(
                        Image(systemName: "arrow.right")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(FocusHomePalette.butter100)
                            .accessibilityHidden(true)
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
                                // Commit on distance OR a deliberate flick.
                                let flicked = value.velocity.width > 600 && offset > maxOffset * 0.4
                                if offset >= maxOffset * threshold || flicked {
                                    commit(to: maxOffset)
                                } else {
                                    withAnimation(reduceMotion ? nil : AppMotion.snapBack) {
                                        offset = 0
                                    }
                                }
                            }
                    )
            }
        }
        .frame(height: trackHeight)
        // One element, one label, one activation — so VoiceOver has a non-drag
        // path to the same commit. `.accessibilityAction` fires on assistive
        // activation only; a sighted tap still requires the drag.
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel(label)
        .accessibilityHint(accessibilityHint)
        .accessibilityAction {
            guard !completed else { return }
            completed = true
            TitheHaptics.consequence()
            onConfirm()
        }
    }

    private func commit(to maxOffset: CGFloat) {
        completed = true
        withAnimation(reduceMotion ? nil : .spring(response: 0.3, dampingFraction: 0.8)) {
            offset = maxOffset
        }
        TitheHaptics.consequence()
        onConfirm()
    }
}

// MARK: - UnlockMetrics
//
// Spec §3 metrics the shipped Space/Radius scales do not carry. Tracking is
// em × size, matching FocusHomeMetrics' convention.

private enum UnlockMetrics {
    static let hPad: CGFloat = 22
    static let topPad: CGFloat = 14
    static let bottomPad: CGFloat = 24

    static let slideToTextButton: CGFloat = 10
    static let textButtonHeight: CGFloat = 44
    /// Optical match to the design's 12pt tracked wordmark.
    static let wordmarkHeight: CGFloat = 13

    // MARK: Masthead → focal rhythm

    static let ruleGap: CGFloat = 18            // Space.md — matches the validated masthead
    /// The drop from the masthead rule to the statement. A CONSTANT, not slack.
    /// Space.xxl × 3 + Space.md (44 + 44 + 44 + 18). Not a guess: at 112 the rate's
    /// optical centre measured 31.6% of screen height, under the 34–40% target, so
    /// the drop was re-solved off the render for ~36%.
    static let mastheadToFocal: CGFloat = 150
    /// Minimum air below the body line before the slide; the surplus lands here.
    static let focalClearance: CGFloat = 44     // Space.xxl

    static let eyebrowToRate: CGFloat = 8       // Space.xs
    static let rateToBody: CGFloat = 18         // Space.md
    static let bodyLineSpacing: CGFloat = 7
    static let bodyMeasure: CGFloat = 300
    static let rateTracking: CGFloat = -1.80    // AppFont.Track.numeralHero
}

// MARK: - Previews

#Preview("Unlock — espresso (locked)") {
    UnlockOverlayProof()
}
