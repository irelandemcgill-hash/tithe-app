import SwiftUI

// MARK: - ConsequenceStandingContent (Tabs & Surfaces Task 7, §L.1)

/// The content one presentation of `ConsequenceStandingView` needs — built
/// at the Home standing card's tap site (`HomeView.standingDestination`),
/// never re-derived inside this file. `Identifiable` so
/// `.fullScreenCover(item:)` can drive presentation from an Optional.
struct ConsequenceStandingContent: Identifiable {
    enum Kind {
        /// conseqActive — an open carry-forward window.
        case active(valueText: String, ofCaption: String, fraction: Double, window: String)
        /// conseqCompleted — the debt settled.
        case completed(headline: String)
        /// conseqExpired — the window closed with a gap still outstanding.
        case expired(valueText: String, ofCaption: String, fraction: Double, footnote: String)
    }

    let id = UUID()
    let kind: Kind
}

// MARK: - ConsequenceStandingView

/// The conseqActive/conseqCompleted/conseqExpired trio (Tabs & Surfaces
/// Task 7, register §L.1) — ONE shared statement-screen composition, since
/// the three All-Flows authority nodes (`node-conseqActive.html`,
/// `node-conseqCompleted.html`, `node-conseqExpired.html`) share one
/// grammar: flat `#1E1515` ground, grain, back chevron + centered wordmark,
/// filled "Done" pill. Home's dedicated destination for a carried/settled
/// fitness standing — `HomeStandingCard` KEEPS its own inline card (the
/// card summarizes; this screen is the destination).
///
/// `.active`/`.expired` share the node's centered eyebrow/headline block +
/// big centered figure + progress track + window label layout
/// (node-conseqActive.html / node-conseqExpired.html — byte-identical
/// structure, differing only in headline/window/footnote text). `.completed`
/// is the bottom-anchored headline/sub pair `node-conseqCompleted.html`
/// draws instead, the same posture `SessionCompleteView`'s own body takes
/// for its one-line statement.
struct ConsequenceStandingView: View {
    let content: ConsequenceStandingContent
    var onDone: () -> Void = {}

    var body: some View {
        ZStack {
            TitheDark.gateGround.ignoresSafeArea()
            ExitGateGrain()

            VStack(spacing: 0) {
                topBar
                body(for: content.kind)
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 34)
        }
        .showThirds()
    }

    // MARK: - Top bar (back chevron + centered wordmark, shared by every
    // dark full-bleed screen in this family — same posture as
    // `CommitReviewView.topBar`)

    private var topBar: some View {
        ZStack {
            Monogram(color: TitheDark.blue.opacity(0.92), height: 26)
                .accessibilityHidden(true)
            HStack {
                Button(action: onDone) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 17, weight: .medium))
                        .foregroundColor(TitheDark.ink80)
                        .frame(width: 42, height: 42)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
                .accessibilityLabel("Back")
                Spacer()
            }
            .padding(.leading, -6)
        }
        .frame(height: 42)
        .padding(.top, 24)
    }

    // MARK: - Per-state body

    @ViewBuilder
    private func body(for kind: ConsequenceStandingContent.Kind) -> some View {
        switch kind {
        case let .active(value, ofCaption, fraction, window):
            standingBody(
                eyebrow: CopyBank.ConseqStanding.carriedEyebrow,
                headline: CopyBank.ConseqStanding.activeHeadline,
                value: value, ofCaption: ofCaption, fraction: fraction,
                window: window,
                footnote: CopyBank.ConseqStanding.activeFootnote
            )
        case let .expired(value, ofCaption, fraction, footnote):
            standingBody(
                eyebrow: CopyBank.ConseqStanding.carriedEyebrow,
                headline: CopyBank.ConseqStanding.expiredHeadline,
                value: value, ofCaption: ofCaption, fraction: fraction,
                window: CopyBank.ConseqStanding.expiredWindowClosed,
                footnote: footnote
            )
        case let .completed(headline):
            completedBody(headline: headline)
        }
    }

    // MARK: - Active / Expired layout (centered eyebrow+headline, big
    // centered figure + track, footnote pinned to the bottom, CTA)

    private func standingBody(
        eyebrow: String, headline: String,
        value: String, ofCaption: String, fraction: Double,
        window: String, footnote: String
    ) -> some View {
        VStack(spacing: 0) {
            Spacer().frame(height: 24)

            VStack(spacing: 11) {
                Text(eyebrow)
                    .textCase(.uppercase)
                    .font(TitheType.eyebrow11)
                    .tracking(TitheType.Tracking.eyebrow11)
                    .foregroundColor(TitheDark.ink62)

                Text(headline)
                    .font(TitheType.title34Bold)
                    .tracking(TitheType.Tracking.title34Bold)
                    .foregroundColor(TitheDark.ink)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer().frame(height: 34)

            VStack(spacing: 16) {
                Text(value)
                    .font(TitheType.display68)
                    .tracking(TitheType.Tracking.display68)
                    .monospacedDigit()
                    .foregroundColor(TitheDark.ink)
                    .multilineTextAlignment(.center)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                Text(ofCaption)
                    .font(TitheType.body17)
                    .foregroundColor(TitheDark.ink62)
                progressTrack(fraction: fraction)
                Text(window)
                    .font(TitheType.body17)
                    .foregroundColor(TitheDark.ink62)
            }
            .accessibilityElement(children: .combine)

            Spacer()

            Text(footnote)
                .font(TitheType.fineprint14)
                .foregroundColor(TitheDark.ink62)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)

            Spacer().frame(height: 20)

            doneButton
        }
    }

    private func progressTrack(fraction: Double) -> some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(TitheDark.hairline)
                Capsule()
                    .fill(TitheDark.blue)
                    .frame(width: geo.size.width * min(max(fraction, 0), 1))
            }
        }
        .frame(height: 3)
        .frame(maxWidth: .infinity)
    }

    // MARK: - Completed layout (bottom-anchored headline/sub pair — same
    // posture `SessionCompleteView`'s statement body takes)

    private func completedBody(headline: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer()

            VStack(alignment: .leading, spacing: 16) {
                Text(headline)
                    .font(TitheType.statement38)
                    .tracking(TitheType.Tracking.conseqStatement38)
                    .foregroundColor(TitheDark.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)

                Text(CopyBank.ConseqStanding.completedSub)
                    .font(TitheType.body17)
                    .foregroundColor(TitheDark.ink80)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: 280, alignment: .leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Spacer().frame(height: 34)

            doneButton
        }
    }

    // MARK: - Shared CTA (node dc-tpl 261, byte-identical across all three)

    private var doneButton: some View {
        Button(action: onDone) {
            Text(CopyBank.ConseqStanding.doneCTA)
                .font(TitheType.ctaLabel17)
                .tracking(TitheType.Tracking.ctaLabel17)
                .foregroundColor(TitheDark.inkOnBlue)
                .frame(maxWidth: .infinity, minHeight: 58)
                .background(TitheDark.blue, in: Capsule())
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.85))
        .accessibilityHint("Returns to Home")
    }
}

// MARK: - Preview

#Preview("Active") {
    ConsequenceStandingView(content: ConsequenceStandingContent(
        kind: .active(valueText: "1,100", ofCaption: "of 1,500 steps", fraction: 0.73, window: "2 days remaining")
    ))
}

#Preview("Completed") {
    ConsequenceStandingView(content: ConsequenceStandingContent(
        kind: .completed(headline: "1,500 steps delivered.")
    ))
}

#Preview("Expired") {
    ConsequenceStandingView(content: ConsequenceStandingContent(
        kind: .expired(valueText: "1,100", ofCaption: "of 1,500 steps", fraction: 0.73,
                       footnote: "400 steps was not delivered. It stays on the record.")
    ))
}
