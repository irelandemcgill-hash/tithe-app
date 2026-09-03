import SwiftUI

// MARK: - ObPendingScreen
//
// Redesign Phase 5 (`_claude_code/screens/05-home.md` §6a). The Commit Flow
// "isMoved" variant — `Tithe Commit Flow.dc.html:270-296` — confirmed as
// ground truth for `obPending`'s own node by direct pixel inspection of
// `reference/obPending.png`: full-bleed flat ground, no photo, no tab bar,
// eyebrow/figure/headline/note/two-cell layout, a single "Done" pill at the
// bottom. This is NOT `Tithe Tabs.dc.html`'s own standard `hsPending` block
// (`05-home.md`'s own prose describes THAT rendering — eyebrow, "$25", "to
// Future", a 16pt note, a quiet "View details" link); the reference PNG
// settles which of the two the calibration build matches, per this
// program's own "never build a screen you have not looked at" discipline.
//
// One further reported divergence: `05-home.md`'s own prose gives the
// destination as "Chase Savings" ("headline 'On its way to Chase
// Savings.'"); the ground truth (`Tithe Commit Flow.dc.html:393`,
// `Future: { dest: 'Vanguard brokerage', ... }`) and the reference PNG both
// read "Vanguard brokerage." Ground truth wins per `07-DECISIONS.md` §1 —
// this is what ships; the prose mismatch is reported here, not resolved in
// the doc.
//
// BOUNDARY: router-only visual, built only from `Tithe/Components/Redesign/`
// primitives as they ship today — no edits to that directory this phase.
struct ObPendingScreen: View {
    var figureLabel: String = ScreenFixtures.obPendingFigureLabel
    var headline: String = ScreenFixtures.obPendingHeadline
    var attestedValue: String = ScreenFixtures.obPendingAttestedValue

    var body: some View {
        ZStack(alignment: .topLeading) {
            TitheDark.ground.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                Spacer().frame(height: Metrics.topPadding)

                TitheMicroLabel(Copy.eyebrow, tone: .faint, ink: TitheDark.gold)
                Spacer().frame(height: 18)

                // 74pt Bold — one point off `clockFigure` (76pt), the
                // nearest existing rung on the hero-figure ladder
                // (68/76/88/54). Reported rather than adding a fifth,
                // single-call-site font token for a 2pt difference.
                Text(figureLabel)
                    .font(TitheTypography.clockFigure)
                    .tracking(TitheTypography.RedesignTracking.clockFigure)
                    .monospacedDigit()
                    .foregroundStyle(TitheColors.statementInk)
                Spacer().frame(height: 14)

                // 27pt Bold — one point off `priceFigure` (26pt), the
                // nearest existing rung. Same "report, don't add a
                // single-use token" reasoning as the figure above.
                Text(headline)
                    .font(TitheTypography.priceFigure)
                    .tracking(TitheTypography.RedesignTracking.priceFigure)
                    .foregroundStyle(TitheColors.statementInk)
                Spacer().frame(height: 12)

                Text(Copy.note)
                    .font(TitheTypography.bodySmall)
                    .lineSpacing(3)
                    .foregroundStyle(TitheColors.statementInk.opacity(0.66))
                    .frame(maxWidth: 300, alignment: .leading)
                Spacer().frame(height: 26)

                VStack(spacing: 8) {
                    cell(label: Copy.attested, value: attestedValue, valueOpacity: 1)
                    cell(label: Copy.verified, value: Copy.notYet, valueOpacity: 0.5)
                }

                Spacer(minLength: 0)

                TithePillButton(Copy.doneCTA) {}
            }
            .padding(.horizontal, Metrics.gutter)
        }
        .ignoresSafeArea()
        .preferredColorScheme(.dark)
    }

    private func cell(label: String, value: String, valueOpacity: Double) -> some View {
        HStack(alignment: .firstTextBaseline) {
            TitheMicroLabel(label, tone: .faint)
            Spacer(minLength: 14)
            Text(value)
                .font(TitheTypography.bodyMedium)
                .foregroundStyle(TitheColors.statementInk.opacity(valueOpacity))
        }
        .padding(.vertical, 15)
        .padding(.horizontal, 17)
        .background(RoundedRectangle(cornerRadius: 18).fill(TitheDark.tile))
    }

    private enum Copy {
        static let eyebrow = "Transfer pending"
        static let note = "Attested from your side now. Your bank confirms within two business days, and only then does it read as verified."
        static let attested = "Attested"
        static let verified = "Verified"
        static let notYet = "Not yet"
        static let doneCTA = "Done"
    }

    private enum Metrics {
        /// `Tithe Commit Flow.dc.html:272-273`: the container is
        /// `position:absolute;top:56px;bottom:0`, then a `height:76px`
        /// spacer. A pixel measurement (the Done pill's own blue-fill top
        /// edge, iteration 1: ref 90.5% of frame height, shot 93.4% — only
        /// a ~2.6pt-at-874 gap, shot already slightly LOWER) shows adding
        /// the container's own 56pt would move content the WRONG direction
        /// — this file's own `Spacer(minLength: 0)`-then-CTA-at-bottom
        /// pattern already self-corrects most of that offset (unlike
        /// `RedesignHomeScreen`'s fixed-472pt-region bug, a different
        /// failure mode). Left at 76 per the measurement, not the naive
        /// "always add the container offset" fix.
        static let topPadding: CGFloat = 76
        static let gutter: CGFloat = 26
    }
}

#Preview("obPending") {
    ObPendingScreen()
}
