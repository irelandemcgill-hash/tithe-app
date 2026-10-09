import SwiftUI

// MARK: - ManifestoScreen, "the opening"
//
// Her board 01–05 (`design_handoff_tithe_launch/boards/Onboarding Workbench.dc.html`, "0N Beat N";
// screenshots `screenshots/onboarding/0N Beat N.png`), ruled in register §T addenda 30, 67 and 68,
// built by `.planning/plans/2026-10-09-the-opening-01-05.md`. It replaces the prototype opening
// (old copy, wordmark, Skip, grain, segmented 34pt type); the history lives in git and the plan.
struct ManifestoScreen: View {
    var onComplete: () -> Void

    @State private var beatIndex: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AccessibilityFocusState private var headlineFocused: Bool

    /// `initialBeat` is the back-entry and capture seam: the container passes beat 5 when the member
    /// comes back from How it works (addendum 67); everything else starts at beat 1.
    init(onComplete: @escaping () -> Void = {}, initialBeat: Int = 0) {
        self.onComplete = onComplete
        _beatIndex = State(initialValue: max(0, min(Copy.beats.count - 1, initialBeat)))
    }

    var body: some View {
        ZStack {
            photoLayer
            scrimLayer
            textBlock
                .id(beatIndex)
                .transition(.opacity)
                .padding(.horizontal, Metrics.textInset)
                .padding(.bottom, Metrics.textBottom)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
            bottomBlock
                .padding(.horizontal, Metrics.ctaInset)
                .padding(.bottom, Metrics.ctaBottom)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            if Self.showsBack(atBeat: beatIndex) {
                backButton
                    .padding(.leading, Metrics.backLeft)
                    .padding(.top, Metrics.backTop)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .transition(.opacity)
            }
        }
        .ignoresSafeArea()
        .preferredColorScheme(.dark)
        .animation(reduceMotion ? nil : .easeInOut(duration: Metrics.dissolve), value: beatIndex)
        .onChange(of: beatIndex) { _, _ in headlineFocused = true }
    }

    // MARK: Photo, dissolving between beats

    private var photoLayer: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(Array(Copy.beats.enumerated()), id: \.offset) { index, beat in
                    Image(beat.photo)
                        .resizable()
                        .scaledToFill()
                        .frame(width: geo.size.width, height: geo.size.height)
                        .opacity(index == beatIndex ? 1 : 0)
                }
            }
            .clipped()
        }
        .accessibilityHidden(true)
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

    private var textBlock: some View {
        let beat = Copy.beats[beatIndex]
        let first = beatIndex == 0
        return VStack(alignment: .leading, spacing: Metrics.subGap) {
            Text(beat.headline)
                .font(first ? TitheTypography.openingHeadlineFirst : TitheTypography.openingHeadline)
                .tracking(first ? TitheTypography.RedesignTracking.openingHeadlineFirst
                                : TitheTypography.RedesignTracking.openingHeadline)
                .lineSpacing(first ? Metrics.headlineLeadingFirst : Metrics.headlineLeading)
                .foregroundStyle(TitheDark.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .accessibilityFocused($headlineFocused)
            Text(beat.sub)
                .font(TitheTypography.subLarge)
                .tracking(TitheTypography.RedesignTracking.openingSub)
                .lineSpacing(Metrics.subLeading)
                .foregroundStyle(TitheDark.ink)
                .frame(maxWidth: Metrics.subMaxWidth, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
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

    private func advance() {
        if isLastBeat { onComplete() } else { beatIndex += 1 }
    }

    /// D2 (addendum 68): indicators, as the board draws them; Continue and the chevron move between
    /// beats. Not a tab bar: a tab bar promises a tap.
    private var dots: some View {
        HStack(spacing: Metrics.dotGap) {
            ForEach(Copy.beats.indices, id: \.self) { i in
                Capsule()
                    .fill(TitheDark.ink.opacity(i == beatIndex ? 1 : Metrics.dotInactiveOpacity))
                    .frame(width: i == beatIndex ? Metrics.dotActiveWidth : Metrics.dotSize, height: Metrics.dotSize)
            }
        }
        .frame(height: Metrics.dotRowHeight)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(A11y.progressLabel)
        .accessibilityValue(A11y.beatLabel(beatIndex, of: Copy.beats.count))
    }

    // MARK: Back

    private var backButton: some View {
        Button { beatIndex -= 1 } label: {
            TitheChevronBackGlyph(size: Metrics.backGlyphSize,
                                  strokeWidthInViewBox: Metrics.backGlyphStrokeWidth,
                                  ink: TitheDark.ink)
                .frame(width: Metrics.backTapTarget, height: Metrics.backTapTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(A11y.previousLabel)
    }

    /// Board: no chevron on beat 1, a chevron on beats 2–5.
    static func showsBack(atBeat beat: Int) -> Bool { beat > 0 }

    static var beatCount: Int { Copy.beats.count }

    /// The screen's accessibility strings: "Previous" because the chevron steps between beats, not
    /// out of the screen; the dots read as "Progress", "Beat n of 5".
    enum A11y {
        static let progressLabel = "Progress"
        static let previousLabel = "Previous"
        static func beatLabel(_ index: Int, of count: Int) -> String { "Beat \(index + 1) of \(count)" }
    }

    // MARK: Copy, her words (P-186 to P-195, FINAL by addendum 68)

    enum Copy {
        static let continueCTA = "Continue"
        static let finalCTA = "Set the terms"

        struct Beat { let headline: String; let sub: String; let photo: String }

        static let beats: [Beat] = [
            Beat(headline: "Your attention has a price.",                                   // P-186
                 sub: "For once, you get to set it.",                                        // P-187
                 photo: "onboardingBeat1"),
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
        static let textBottom: CGFloat = 170
        static let subGap: CGFloat = 18
        /// `max-width: 30ch` at 19pt (a "0" is ~0.55em): 313pt.
        static let subMaxWidth: CGFloat = 313
        /// Line 1.03 over Neue Haas's natural 1.0em line; line 1.38 for the sub.
        static let headlineLeadingFirst: CGFloat = 1.56     // 52 × 0.03
        static let headlineLeading: CGFloat = 1.38          // 46 × 0.03
        static let subLeading: CGFloat = 7.22               // 19 × 0.38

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
