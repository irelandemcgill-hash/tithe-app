import SwiftUI
import UIKit

// MARK: - ManifestoScreen, "the opening"
//
// Her board 01–05 (`design_handoff_tithe_launch/boards/Onboarding Workbench.dc.html`, "0N Beat N";
// screenshots `screenshots/onboarding/0N Beat N.png`), ruled in register §T addenda 30, 67, 68 and 69,
// built by `.planning/plans/2026-10-09-the-opening-01-05.md`. It replaces the prototype opening
// (old copy, wordmark, Skip, grain, segmented 34pt type); the history lives in git and the plan.
struct ManifestoScreen: View {
    var onComplete: () -> Void

    @State private var beatIndex: Int
    /// Review round (REVIEW.md row 9): a step is taken only once the previous dissolve has finished,
    /// so a fast double tap cannot skip a beat's words, or skip beat 5 under the finger.
    @State private var lastStepAt = Date.distantPast
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Review round (row 2): keyed by beat, so only the incoming headline can take VoiceOver focus
    /// while the outgoing one is still dissolving.
    @AccessibilityFocusState private var focusedBeat: Int?

    /// `initialBeat` is the back-entry and capture seam (`entryBeat(afterBack:)`, the debug seed).
    init(onComplete: @escaping () -> Void = {}, initialBeat: Int = 0) {
        self.onComplete = onComplete
        _beatIndex = State(initialValue: Self.clampedBeat(initialBeat))
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                photoLayer(size: geo.size)
                scrimLayer
                // First in the stack: VoiceOver reads the chevron before the beat (review row 8).
                if Self.showsBack(atBeat: beatIndex) {
                    backButton
                        .padding(.leading, Metrics.backLeft)
                        .padding(.top, Metrics.backTop)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                        .transition(.opacity)
                }
                textBlock(measure: geo.size.width - 2 * Metrics.textInset)
                    .id(beatIndex)
                    .transition(.opacity)
                    .padding(.horizontal, Metrics.textInset)
                    .padding(.bottom, Metrics.textBottom)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
                bottomBlock
                    .padding(.horizontal, Metrics.ctaInset)
                    .padding(.bottom, Metrics.ctaBottom)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            }
        }
        .ignoresSafeArea()
        .preferredColorScheme(.dark)
        .animation(reduceMotion ? nil : .easeInOut(duration: Metrics.dissolve), value: beatIndex)
        .onChange(of: beatIndex) { _, new in focusedBeat = new }
    }

    // MARK: Photo, dissolving between beats

    /// Review round (row 5): beats at or below the current one stay opaque and only the top one
    /// fades, so the dissolve never shows the ground through two half-transparent photos.
    /// Row 3: beat 1 is panned by her board's `view.x` (`Copy.Beat.focusX`).
    private func photoLayer(size: CGSize) -> some View {
        ZStack {
            ForEach(Copy.beats.indices, id: \.self) { index in
                let beat = Copy.beats[index]
                Image(beat.photo)
                    .resizable()
                    .scaledToFill()
                    .frame(width: size.width, height: size.height)
                    .offset(x: Self.cropOffset(focusX: beat.focusX, frame: size,
                                               imageSize: UIImage(named: beat.photo)?.size ?? size))
                    .opacity(index <= beatIndex ? 1 : 0)
            }
        }
        .frame(width: size.width, height: size.height)
        .clipped()
        .accessibilityHidden(true)
    }

    /// Her board's `image-slot.js` pan (`_applyView`, `_clampView`): the photo's centre sits at
    /// `(50 + focusX)%` of the frame width, clamped so no edge of the photo enters the frame.
    static func cropOffset(focusX: CGFloat, frame: CGSize, imageSize: CGSize) -> CGFloat {
        guard imageSize.width > 0, imageSize.height > 0 else { return 0 }
        let scale = max(frame.width / imageSize.width, frame.height / imageSize.height)
        let limit = max(0, (imageSize.width * scale - frame.width) / 2)
        return min(limit, max(-limit, focusX / 100 * frame.width))
    }

    /// Board: `linear-gradient(0deg, ground 0.92 0%, 0.72 38%, 0 70%)`, and a 140pt top gradient
    /// ground 0.5 → 0 behind the status bar and the chevron.
    private var scrimLayer: some View {
        ZStack {
            LinearGradient(stops: Metrics.bottomScrimStops.map {
                Gradient.Stop(color: TitheDark.ground.opacity($0.opacity), location: $0.location)
            }, startPoint: .bottom, endPoint: .top)
            LinearGradient(colors: [TitheDark.ground.opacity(Metrics.topScrimOpacity), TitheDark.ground.opacity(0)],
                           startPoint: .top, endPoint: .bottom)
                .frame(height: Metrics.topScrimHeight)
                .frame(maxHeight: .infinity, alignment: .top)
        }
        .allowsHitTesting(false)
    }

    // MARK: Text

    private func textBlock(measure: CGFloat) -> some View {
        let beat = Copy.beats[beatIndex]
        let first = beatIndex == 0
        let headlineKern = first ? TitheTypography.RedesignTracking.openingHeadlineFirst
                                 : TitheTypography.RedesignTracking.openingHeadline
        let subMeasure = min(measure, Metrics.subMaxWidth)
        return VStack(alignment: .leading, spacing: Metrics.subGap) {
            Text(beat.headline)
                .font(first ? TitheTypography.openingHeadlineFirst : TitheTypography.openingHeadline)
                .tracking(headlineKern)
                .lineSpacing(first ? Metrics.headlineLeadingFirst : Metrics.headlineLeading)
                .foregroundStyle(TitheDark.ink)
                .frame(maxWidth: Wrap.prettyWidth(beat.headline, font: Wrap.headlineFont(first: first),
                                                   kern: headlineKern, measure: measure),
                       alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .accessibilityFocused($focusedBeat, equals: beatIndex)
            Text(beat.sub)
                .font(TitheTypography.subLarge)
                .tracking(TitheTypography.RedesignTracking.openingSub)
                .lineSpacing(Metrics.subLeading)
                .foregroundStyle(TitheDark.ink)
                .frame(maxWidth: Wrap.prettyWidth(beat.sub, font: Wrap.subFont,
                                                   kern: TitheTypography.RedesignTracking.openingSub,
                                                   measure: subMeasure),
                       alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Her board's `text-wrap: pretty` (review row 4), measured with TextKit in the same face, size
    /// and tracking SwiftUI draws (the app's text-size cap keeps the drawn size at the board's).
    enum Wrap {
        static func headlineFont(first: Bool) -> UIFont {
            UIFont(name: TitheTypography.Face.bold, size: first ? 52 : 46) ?? .boldSystemFont(ofSize: first ? 52 : 46)
        }
        static var subFont: UIFont {
            UIFont(name: TitheTypography.Face.roman, size: 19) ?? .systemFont(ofSize: 19)
        }

        /// The lines TextKit lays out for `text` at `width`.
        static func lines(_ text: String, font: UIFont, kern: CGFloat, width: CGFloat) -> [String] {
            let storage = NSTextStorage(string: text, attributes: [.font: font, .kern: kern])
            let manager = NSLayoutManager()
            let container = NSTextContainer(size: CGSize(width: width, height: .greatestFiniteMagnitude))
            container.lineFragmentPadding = 0
            manager.addTextContainer(container)
            storage.addLayoutManager(manager)
            let ns = text as NSString
            var result: [String] = []
            manager.enumerateLineFragments(forGlyphRange: manager.glyphRange(for: container)) { _, _, _, glyphs, _ in
                let chars = manager.characterRange(forGlyphRange: glyphs, actualGlyphRange: nil)
                result.append(ns.substring(with: chars).trimmingCharacters(in: .whitespaces))
            }
            return result
        }

        /// Greedy at the full measure; if that leaves one word alone on the last line, the measure
        /// narrows (2pt at a time, never below 70%) until the same number of lines ends on two or
        /// more words. Never balances, never inserts a break: the words are hers, verbatim.
        static func prettyWidth(_ text: String, font: UIFont, kern: CGFloat, measure: CGFloat) -> CGFloat {
            let greedy = lines(text, font: font, kern: kern, width: measure)
            guard greedy.count > 1, wordCount(greedy.last ?? "") < 2 else { return measure }
            var width = measure
            while width - Metrics.prettyStep >= measure * Metrics.prettyFloor {
                width -= Metrics.prettyStep
                let trial = lines(text, font: font, kern: kern, width: width)
                if trial.count == greedy.count, wordCount(trial.last ?? "") >= 2 { return width }
            }
            return measure
        }

        static func wordCount(_ line: String) -> Int { line.split(separator: " ").count }
    }

    // MARK: CTA and dots

    private var isLastBeat: Bool { beatIndex == Copy.beats.count - 1 }

    private var bottomBlock: some View {
        VStack(spacing: Metrics.ctaDotsGap) {
            TithePillButton(isLastBeat ? Copy.finalCTA : Copy.continueCTA,
                            style: isLastBeat ? .glass : .quietTone,
                            action: advance)
            dots
        }
    }

    private var dissolveFinished: Bool { Date().timeIntervalSince(lastStepAt) >= Metrics.dissolve }

    private func advance() {
        guard dissolveFinished else { return }
        lastStepAt = Date()
        if isLastBeat { onComplete() } else { beatIndex += 1 }
    }

    private func back() {
        guard dissolveFinished else { return }
        lastStepAt = Date()
        beatIndex = max(0, beatIndex - 1)
    }

    /// D2 (addendum 68): indicators, as the board draws them; Continue and the chevron move between
    /// beats. Not a tab bar: a tab bar promises a tap. No animation: the active dot's width would
    /// otherwise grow, which is movement (house rule: dissolve only).
    private var dots: some View {
        HStack(spacing: Metrics.dotGap) {
            ForEach(Copy.beats.indices, id: \.self) { i in
                Capsule()
                    .fill(TitheDark.ink.opacity(i == beatIndex ? 1 : Metrics.dotInactiveOpacity))
                    .frame(width: i == beatIndex ? Metrics.dotActiveWidth : Metrics.dotSize, height: Metrics.dotSize)
            }
        }
        .frame(height: Metrics.dotRowHeight)
        .transaction { $0.animation = nil }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(A11y.progressLabel)
        .accessibilityValue(A11y.beatLabel(beatIndex, of: Copy.beats.count))
    }

    // MARK: Back

    private var backButton: some View {
        Button(action: back) {
            TitheChevronBackGlyph(size: Metrics.backGlyphSize,
                                  strokeWidthInViewBox: Metrics.backGlyphStrokeWidth,
                                  ink: TitheDark.ink)
                .frame(width: Metrics.backTapTarget, height: Metrics.backTapTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(A11y.previousLabel)
        .accessibilityInputLabels([A11y.previousLabel, A11y.backAlias])
    }

    /// Board: no chevron on beat 1, a chevron on beats 2–5.
    static func showsBack(atBeat beat: Int) -> Bool { beat > 0 }

    static var beatCount: Int { Copy.beats.count }

    /// Any requested beat, held inside the five.
    static func clampedBeat(_ beat: Int) -> Int { max(0, min(beatCount - 1, beat)) }

    /// Where the opening starts: beat 5 when the member comes back from How it works (addendum 67),
    /// beat 1 otherwise.
    static func entryBeat(afterBack: Bool) -> Int { afterBack ? beatCount - 1 : 0 }

    /// The screen's accessibility strings: "Previous" because the chevron steps between beats, not
    /// out of the screen (Voice Control also answers to "Back"); the dots read as "Progress",
    /// "2 of 5" (her ruling, addendum 69).
    enum A11y {
        static let progressLabel = "Progress"
        static let previousLabel = "Previous"
        static let backAlias = "Back"
        static func beatLabel(_ index: Int, of count: Int) -> String { "\(index + 1) of \(count)" }
    }

    // MARK: Copy, her words (P-186 to P-195, FINAL by addendum 68)

    enum Copy {
        static let continueCTA = "Continue"
        static let finalCTA = "Set the terms"

        /// `focusX` is her board's pan for the photo (`user-map.json` `view.x`, percent of the frame
        /// width). If an original photo replaces a board file with a different aspect, re-derive it.
        struct Beat { let headline: String; let sub: String; let photo: String; var focusX: CGFloat = 0 }

        static let beats: [Beat] = [
            Beat(headline: "Your attention has a price.",                                   // P-186
                 sub: "For once, you get to set it.",                                        // P-187
                 photo: "onboardingBeat1", focusX: 52.62),
            Beat(headline: "The world profits from your attention every day.",              // P-188
                 sub: "The longer you stay, the more valuable it becomes.",                  // P-189
                 photo: "onboardingBeat2"),
            Beat(headline: "Tithe puts the power back in your pocket.",                      // P-190
                 sub: "Your attention is one of the most valuable assets you own. Put more of it toward what makes your life richer.", // P-191
                 photo: "onboardingBeat3"),
            Beat(headline: "Where your attention goes, its value follows.",                  // P-192
                 sub: "What you give it to gets more of you.",                               // P-193
                 photo: "onboardingBeat4"),
            Beat(headline: "Now, you decide.",                                               // P-194
                 sub: "What your time is for, and where the value goes if you step away.",   // P-195
                 photo: "onboardingBeat5"),
        ]
    }

    // MARK: Metrics, her board's numbers (402 × 874 frame)

    enum Metrics {
        static let textInset: CGFloat = 28
        /// Review round (row 15): CSS `line-height: 1.38` puts half its leading (19 × 0.38 / 2) above
        /// the sub's first line and below its last; SwiftUI's `lineSpacing` adds only between lines.
        static let subHalfLeading: CGFloat = 3.61
        static let textBottom: CGFloat = 170 + subHalfLeading
        static let subGap: CGFloat = 18 + subHalfLeading
        /// `max-width: 30ch` at 19pt: thirty advances of "0" in the sub's own face (review row 10).
        static var subMaxWidth: CGFloat {
            30 * ("0" as NSString).size(withAttributes: [.font: Wrap.subFont]).width
        }
        /// Line 1.03 over Neue Haas's natural 1.0em line; line 1.38 for the sub.
        static let headlineLeadingFirst: CGFloat = 1.56     // 52 × 0.03
        static let headlineLeading: CGFloat = 1.38          // 46 × 0.03
        static let subLeading: CGFloat = 7.22               // 19 × 0.38
        /// `text-wrap: pretty`'s emulation: the narrowing step and floor.
        static let prettyStep: CGFloat = 2
        static let prettyFloor: CGFloat = 0.7

        static let ctaInset: CGFloat = 24
        static let ctaBottom: CGFloat = 34
        static let ctaDotsGap: CGFloat = 14

        static let dotActiveWidth: CGFloat = 20
        static let dotSize: CGFloat = 6
        static let dotGap: CGFloat = 8
        static let dotInactiveOpacity: Double = 0.34
        static let dotRowHeight: CGFloat = 20

        static let backLeft: CGFloat = 14
        static let backTop: CGFloat = 47
        static let backTapTarget: CGFloat = 48
        static let backGlyphSize: CGFloat = 19
        static let backGlyphStrokeWidth: CGFloat = 1.6

        struct Stop { let opacity: Double; let location: CGFloat }
        static let bottomScrimStops: [Stop] = [.init(opacity: 0.92, location: 0),
                                               .init(opacity: 0.72, location: 0.38),
                                               .init(opacity: 0, location: 0.70)]
        static let topScrimHeight: CGFloat = 140
        static let topScrimOpacity: Double = 0.5

        /// House rule: dissolve, ~400ms ease-in-out.
        static let dissolve: Double = 0.4
    }
}

#Preview("the opening") { ManifestoScreen() }
