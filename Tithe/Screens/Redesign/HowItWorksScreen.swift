import SwiftUI

// MARK: - HowItWorksScreen, 09
//
// Her board's "09 How it works" (`design_handoff_tithe_launch/boards/Onboarding Workbench.dc.html`;
// screenshot `screenshots/onboarding/09 How it works.png`), ruled in register §T addendum 69 and built
// by `.planning/plans/2026-10-09-the-opening-01-05.md` Task 5. It follows the opening (addendum 67),
// so it shares the opening's frame: full-bleed photo, the same scrims and chevron, the glass pill.
// No monogram, no shared spine chrome (her board draws its own thin cream progress bar).
struct HowItWorksScreen: View {
    var primaryAction: () -> Void = {}
    var backAction: () -> Void = {}

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Image(Copy.photo)
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
                    .accessibilityHidden(true)
                scrimLayer
                chrome
                textBlock
                    .padding(.horizontal, ManifestoScreen.Metrics.textInset)
                    .padding(.bottom, Metrics.textBottom)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
                TithePillButton(Copy.cta, style: .glass, action: primaryAction)
                    .padding(.horizontal, ManifestoScreen.Metrics.ctaInset)
                    .padding(.bottom, ManifestoScreen.Metrics.ctaBottom)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            }
        }
        .ignoresSafeArea()
        .preferredColorScheme(.dark)
    }

    /// The opening's scrims, exactly (her board's 09 uses the same gradients).
    private var scrimLayer: some View {
        ZStack {
            LinearGradient(stops: ManifestoScreen.Metrics.bottomScrimStops.map {
                Gradient.Stop(color: TitheDark.ground.opacity($0.opacity), location: $0.location)
            }, startPoint: .bottom, endPoint: .top)
            LinearGradient(colors: [TitheDark.ground.opacity(ManifestoScreen.Metrics.topScrimOpacity),
                                    TitheDark.ground.opacity(0)],
                           startPoint: .top, endPoint: .bottom)
                .frame(height: ManifestoScreen.Metrics.topScrimHeight)
                .frame(maxHeight: .infinity, alignment: .top)
        }
        .allowsHitTesting(false)
    }

    /// The opening's chevron (same place, size and stroke, so the back target does not jump between
    /// beat 5 and 09) and her board's progress bar: left 78, right 28, top 69, 2pt, cream 16% track.
    private var chrome: some View {
        ZStack(alignment: .topLeading) {
            Button(action: backAction) {
                TitheChevronBackGlyph(size: ManifestoScreen.Metrics.backGlyphSize,
                                      strokeWidthInViewBox: ManifestoScreen.Metrics.backGlyphStrokeWidth,
                                      ink: TitheDark.ink)
                    .frame(width: ManifestoScreen.Metrics.backTapTarget, height: ManifestoScreen.Metrics.backTapTarget)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(A11y.backLabel)
            .padding(.leading, ManifestoScreen.Metrics.backLeft)
            .padding(.top, ManifestoScreen.Metrics.backTop)

            GeometryReader { bar in
                ZStack(alignment: .leading) {
                    Capsule().fill(TitheDark.ink.opacity(Metrics.progressTrackOpacity))
                    Capsule().fill(TitheDark.ink)
                        .frame(width: bar.size.width * Self.progressFraction)
                }
            }
            .frame(height: Metrics.progressHeight)
            .padding(.leading, Metrics.progressLeft)
            .padding(.trailing, Metrics.progressRight)
            .padding(.top, Metrics.progressTop)
            .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private var textBlock: some View {
        VStack(alignment: .leading, spacing: Metrics.headlineToSteps) {
            Text(Copy.headline)
                .font(TitheTypography.howItWorksHeadline)
                .tracking(TitheTypography.RedesignTracking.howItWorksHeadline)
                .lineSpacing(Metrics.headlineLeading)
                .foregroundStyle(TitheDark.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            VStack(alignment: .leading, spacing: Metrics.stepGap) {
                ForEach(Copy.steps.indices, id: \.self) { i in
                    step(Copy.steps[i])
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func step(_ step: Copy.Step) -> some View {
        HStack(alignment: .top, spacing: Metrics.numeralGap) {
            Text(step.number)
                .font(TitheTypography.howItWorksNumeral)
                .tracking(TitheTypography.RedesignTracking.howItWorksNumeral)
                .foregroundStyle(TitheColors.skye)
                .padding(.top, Metrics.numeralTop)
                .frame(width: Metrics.numeralColumn, alignment: .leading)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Metrics.labelToLine) {
                Text(step.label)
                    .font(TitheTypography.howItWorksStepLabel)
                    .tracking(TitheTypography.RedesignTracking.howItWorksStepLabel)
                    .foregroundStyle(TitheDark.ink)
                Text(step.line)
                    .font(TitheTypography.howItWorksStepLine)
                    .lineSpacing(Metrics.lineLeading)
                    .foregroundStyle(TitheDark.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)
        }
    }

    /// The 16-step spine's own progress formula (`TitheOnboardingSpineChrome`, `(index + 1) / 16`) at
    /// 09's index 4: her board draws 31%.
    static let progressFraction: CGFloat = CGFloat(Metrics.spineIndex + 1) / Metrics.spineLength

    enum A11y {
        static let backLabel = "Back"
    }

    // MARK: Copy, her board's words (P-196 to P-202, FINAL by addendum 69)

    enum Copy {
        static let photo = "onboardingHowItWorks"
        static let headline = "How Tithe works."                                                  // P-196
        static let cta = "Continue"
        struct Step { let number: String; let label: String; let line: String }
        static let steps: [Step] = [
            Step(number: "01", label: "SET",                                                       // P-197
                 line: "Choose what to protect and what stepping away is worth."),                 // P-198
            Step(number: "02", label: "PROTECT",                                                   // P-199
                 line: "Tithe protects that time from the apps you chose."),                       // P-200
            Step(number: "03", label: "REDIRECT",                                                  // P-201
                 line: "Step away early, and your Tithe moves toward what you value."),            // P-202
        ]
    }

    // MARK: Metrics, her board's numbers (402 × 874 frame)

    enum Metrics {
        /// CSS line boxes SwiftUI does not draw (as the opening's sub, review row 15): the step line's
        /// `line-height: 1.4` puts 16 × 0.4 / 2 = 3.2 above and below it; the label's `normal` line
        /// (~1.2) puts 20 × 0.2 / 2 = 2 above and below it.
        static let lineHalfLeading: CGFloat = 3.2
        static let labelHalfLeading: CGFloat = 2
        static let textBottom: CGFloat = 150 + lineHalfLeading
        static let headlineLeading: CGFloat = 1.32          // 44 × 0.03
        static let headlineToSteps: CGFloat = 26 + labelHalfLeading
        static let stepGap: CGFloat = 18 + lineHalfLeading + labelHalfLeading
        static let numeralColumn: CGFloat = 36
        static let numeralGap: CGFloat = 8
        static let numeralTop: CGFloat = 5 - labelHalfLeading
        static let labelToLine: CGFloat = 3 + labelHalfLeading + lineHalfLeading
        static let lineLeading: CGFloat = 6.4               // 16 × 0.4
        static let progressLeft: CGFloat = 78
        static let progressRight: CGFloat = 28
        static let progressTop: CGFloat = 69
        static let progressHeight: CGFloat = 2
        static let progressTrackOpacity: Double = 0.16
        static let spineIndex = 4
        static let spineLength: CGFloat = 16
    }
}

#Preview("09 How it works") { HowItWorksScreen() }
