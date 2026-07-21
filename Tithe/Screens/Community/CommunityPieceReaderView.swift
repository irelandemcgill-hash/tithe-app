import SwiftUI
import UIKit

// MARK: - CommunityPieceReaderView (editorial discovery — founder discrepancy #2)

/// The full-piece reader, pushed from a CommunityFeedView card. A reading
/// surface, not a card stack: hero art when the piece has it (imagery
/// contract: `community-<piece id>` imageset, 3:2 filled and clipped; absent
/// art means the text simply leads — no gap, no placeholder), title,
/// published date when the model carries a real one, and the full body at
/// reading scale directly on the skye ground.
///
/// Share (the feed's only outbound affordance) rides in the toolbar with the
/// same title-plus-body format the card uses.
///
/// Accessibility: full Dynamic Type (every font token is relative, no fixed
/// heights around text), the title reads as a header, the hero is
/// decorative, and the toolbar share affordance meets the 44pt target with
/// its per-piece label.
struct CommunityPieceReaderView: View {

    let piece: CommunityPost

    private var heroImage: UIImage? {
        UIImage(named: CommunityEditorial.imageName(for: piece))
    }

    private var shareText: String {
        "\(piece.title)\n\n\(piece.body)"
    }

    /// `.distantPast` is the "no server stamp yet" sentinel on bundled
    /// pieces — never displayed (model contract).
    private var publishedDateText: String? {
        guard piece.publishedAt != .distantPast else { return nil }
        return piece.publishedAt.formatted(date: .long, time: .omitted)
    }

    var body: some View {
        ZStack {
            TitheColors.background
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    Spacer().frame(height: TitheSpacing.md)

                    if let image = heroImage {
                        Color.clear
                            .aspectRatio(CommunityEditorial.imageAspect, contentMode: .fit)
                            .overlay(
                                Image(uiImage: image)
                                    .resizable()
                                    .scaledToFill()
                            )
                            .clipped()
                            .clipShape(RoundedRectangle(cornerRadius: TitheRadius.card))
                            .accessibilityHidden(true)

                        Spacer().frame(height: TitheSpacing.xxl)
                    }

                    Text(piece.title)
                        .font(TitheTypography.headlineLarge)
                        .foregroundColor(TitheColors.primaryText)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)

                    if let publishedDateText {
                        Spacer().frame(height: TitheSpacing.sm)

                        Text(publishedDateText)
                            .font(TitheTypography.labelSmall)
                            .foregroundColor(TitheColors.secondaryText)
                    }

                    Spacer().frame(height: TitheSpacing.xxl)

                    Text(piece.body)
                        .font(TitheTypography.bodyLarge)
                        .foregroundColor(TitheColors.primaryText)
                        .lineSpacing(TitheSpacing.sm)
                        .fixedSize(horizontal: false, vertical: true)

                    Spacer().frame(height: TitheSpacing.safeBottom)
                }
                .padding(.horizontal, TitheSpacing.xl)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                ShareLink(item: shareText) {
                    Image(systemName: "square.and.arrow.up")
                        .font(TitheTypography.labelLarge)
                        .foregroundColor(TitheColors.secondaryText)
                        .frame(
                            width: TitheLayout.minTapTarget,
                            height: TitheLayout.minTapTarget
                        )
                }
                .accessibilityLabel(CopyBank.Community.sharePieceLabel(title: piece.title))
            }
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        CommunityPieceReaderView(
            piece: CommunityPost(
                slug: "commitment-device",
                title: "The commitment device",
                body: "A commitment device is a choice you make now to bind the person you will be later. The consequence you set before a session is exactly that: your own word, held for you until the hour is done.",
                dayAnchor: nil,
                order: 0,
                publishedAt: .distantPast
            )
        )
    }
}
