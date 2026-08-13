import SwiftUI

// MARK: - HomeInsight (UI spec §8.16, Slice B Task B4)
//
// The one Clarity-derived insight, mounted in the Act III reflective panel
// above the contextual upcoming card. This view is DUMB by design: it takes
// a `LedgerNarrative.Insight` that already exists — whether one exists is
// decided entirely by the pure computation (`LedgerNarrative
// .beforeNoonInsight`, the §8.16 honesty bars) and the pure mount gate
// (`HomeView.showsInsight(for:)`). There is no empty variant and no
// placeholder because §8.16 forbids both: no meaningful conclusion, no
// module.
//
// Comp transcription (the reflective panel's insight block, verbatim
// geometry): headline 22px/700/-0.02em cream at max-width 320; 8px gap;
// sub-line 15px Futura at 0.70 alpha; 4px gap; "See patterns" as a 15px/500
// text button at 0.78 alpha with a trailing arrow glyph (the comp's inline
// 14px SVG → SF Symbol arrow.right). Panel chrome (#3A2A1E, rounded top)
// belongs to HomeView's Act III, not to this card.

/// The insight card — headline, computed sub-line, and the quiet route to
/// Clarity ("Tap routes to Clarity", §8.16). Figures arrive as data; the
/// card renders exactly what the narrative computed.
struct HomeInsightCard: View {
    let insight: LedgerNarrative.Insight
    var seePatterns: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(insight.headline)
                .font(HomeType.tileValue)
                .tracking(HomeType.tileValueTracking)
                .foregroundStyle(HomeOnPhoto.ink)
                .frame(maxWidth: 320, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
            Spacer().frame(height: 8)
            // Comp: rgba(245,241,234,0.70) — the 0.70 cream tier. The role
            // is named for eyebrows because they were its first tenant; the
            // alpha is the comp's own for this line too.
            Text(insight.detail)
                .font(HomeType.captionSmall)
                .foregroundStyle(HomeOnPhoto.inkEyebrow)
                .fixedSize(horizontal: false, vertical: true)
            Spacer().frame(height: 4)
            Button(action: seePatterns) {
                HStack(spacing: 7) {
                    Text(CopyBank.Home.insightSeePatternsCTA)
                        .font(HomeType.textButton)
                    Image(systemName: "arrow.right")
                        .font(.system(size: 14, weight: .medium))
                }
                .foregroundStyle(HomeOnPhoto.inkBody)
                .padding(.vertical, 10)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(CopyBank.Home.insightSeePatternsCTA)
            .accessibilityHint("Opens Clarity")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
    }
}

// MARK: - Preview (fixture data; the live figure comes from LedgerNarrative)

#Preview("Insight in the reflective panel") {
    ZStack {
        FocusHomePalette.espresso800.ignoresSafeArea()
        VStack(alignment: .leading, spacing: 0) {
            HomeInsightCard(insight: .init(
                headline: CopyBank.Home.insightBeforeNoonHeadline,
                detail: String(
                    format: CopyBank.Home.insightBeforeNoonDetailFormat,
                    "18h 34m"
                )
            ))
        }
        .padding(.top, 36)
        .padding(.horizontal, 26)
        .padding(.bottom, 48)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            UnevenRoundedRectangle(
                topLeadingRadius: 30, topTrailingRadius: 30, style: .continuous
            )
            .fill(Color(hex: "3A2A1E"))
        )
    }
}
