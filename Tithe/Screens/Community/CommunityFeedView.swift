import SwiftUI
import UIKit

// MARK: - CommunityFeedView (editorial discovery — founder discrepancy #2)

/// The Community tab's editorial feed, redesigned from the calendar-flavored
/// V1 (Decision #17) to imagery-led discovery: editorial cards (image on top
/// when the piece has one, title, a two-line excerpt) that push a full
/// reader, plus ONE typographic quote card after the first piece. The V1
/// weekday strip is REMOVED — calendar semantics live on the Schedule tab;
/// the service's day-anchor ordering (today's piece leads) is untouched.
///
/// Still true from V1: no likes, no comments, no search, nothing
/// member-generated — those are the mechanics this product indicts. Sharing
/// is the only outbound affordance.
///
/// Content: CommunityFeedService (one fetch per appearance, bundled seed as
/// the never-blank fallback). The tab is feed-only at launch — the aggregate
/// presence module is deferred per Decision #19 (see the note in `body`);
/// this view intentionally starts no CommunityService listeners.
///
/// Imagery contract: card/hero art is generated in parallel into
/// Assets.xcassets as imagesets named `community-<piece id>`. A missing
/// imageset degrades to the typographic card/reader with no image gap —
/// never a placeholder, never a broken frame.
struct CommunityFeedView: View {

    @StateObject private var feedService = CommunityFeedService()

    /// Guards both retry buttons against double-taps while a re-fetch is in
    /// flight (build-16 sweep — mirrors the paywall retries).
    @State private var isRetrying = false

    /// The piece the member tapped into — drives the reader push.
    @State private var openedPiece: CommunityPost?

    /// Ghost cards for the loading skeleton — real card geometry from the
    /// bundled seed so the placeholder respects Dynamic Type. Static: the
    /// bundle read happens once, not per render.
    private static let ghostPosts = Array(CommunityFeedService.seedPosts().prefix(2))

    // MARK: - Body

    var body: some View {
        ZStack {
            TitheColors.background
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    Spacer().frame(height: TitheSpacing.xl)

                    feedContent
                        .padding(.horizontal, TitheSpacing.xl)

                    // Aggregate presence ships at launch as a STATE (Decision
                    // #28, spec §2.1 — supersedes #19's feed-only deferral):
                    // ONE quiet line above the cards, one number, no trend,
                    // no history, no member position. Absent or stale data
                    // renders nothing (the pure gate lives in
                    // CommunityPresence.displayCount). The full 2×2 stats
                    // module (AggregateStatsView) stays deferred in-target
                    // for the post-launch return.

                    Spacer().frame(height: TitheSpacing.safeBottom)
                }
            }
        }
        .navigationTitle(CopyBank.Redesign.Navigation.communityTab)
        .navigationDestination(item: $openedPiece) { piece in
            CommunityPieceReaderView(piece: piece)
        }
        .onAppear {
            feedService.recordAppearance()
        }
        // Re-runs on every appearance (cancelled on disappear) — the "one
        // fetch per appearance" contract lives here, not in the service.
        .task {
            await feedService.load()
        }
    }

    // MARK: - Feed States

    @ViewBuilder
    private var feedContent: some View {
        if feedService.posts.isEmpty {
            switch feedService.state {
            case .idle, .loading:
                feedSkeleton
            case .failed:
                // Remote failed AND the bundled seed could not load — the
                // one dead-end case. Full visible error + retry.
                feedErrorView(message: CopyBank.Community.loadErrorMessage)
            case .loaded:
                // Remote empty and no bundled pieces. Honest line, no
                // marketing.
                Text(CopyBank.Community.feedEmptyLine)
                    .font(TitheTypography.bodySmall)
                    .foregroundColor(TitheColors.secondaryText)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, TitheSpacing.xxxl)
            }
        } else {
            VStack(alignment: .leading, spacing: TitheSpacing.lg) {
                if feedService.state == .failed {
                    // Bundled pieces are showing; the failure stays visible
                    // (quiet notice + retry), never silent.
                    feedUnreachableNotice
                }
                if let practicing = feedService.practicingCount {
                    presenceLine(count: practicing)
                }
                ForEach(Array(feedService.posts.enumerated()), id: \.element.id) { index, post in
                    CommunityPieceCard(post: post) {
                        openedPiece = post
                    }

                    // Quote-card placement + share format pending CMO pass.
                    // ONE typographic quote after the first piece — drawn from
                    // the locked shield pool, rotated by ISO week-of-year
                    // (deterministic; every member sees the same quote all
                    // week). Never a second one.
                    if index == 0, let quote = CommunityEditorial.weeklyQuote(for: Date()) {
                        CommunityQuoteCard(quote: quote)
                    }
                }
            }
        }
    }

    private var feedSkeleton: some View {
        VStack(alignment: .leading, spacing: TitheSpacing.lg) {
            if Self.ghostPosts.isEmpty {
                ProgressView()
                    .tint(TitheColors.secondaryText)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, TitheSpacing.xxxl)
            } else {
                ForEach(Self.ghostPosts) { post in
                    CommunityPieceCard(post: post, open: {})
                        .redacted(reason: .placeholder)
                        .allowsHitTesting(false)
                }
            }
        }
        .accessibilityHidden(true)
    }

    // MARK: - Presence Line (aggregate presence state — spec §2.1)

    /// "N PRACTICING THIS WEEK" — a state line over the publication, not a
    /// hero stat: caption type in the surface family's label idiom (same
    /// uppercase/tracking treatment as the Community stat-card labels), no
    /// count-up animation, no transition. Only the approved Decision #18
    /// string plus the figure; VoiceOver hears the natural sentence instead
    /// ("Forty-two people practicing this week"). Renders only when
    /// CommunityFeedService.practicingCount is non-nil — absent or stale
    /// data means this view simply does not exist.
    private func presenceLine(count: Int) -> some View {
        Text("\(count) \(CopyBank.Community.practicingLabel)")
            .font(TitheTypography.captionLarge)
            .foregroundColor(TitheColors.secondaryText)
            .textCase(.uppercase)
            .tracking(0.8)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityLabel(CopyBank.Community.practicingAccessibilityLabel(count: count))
    }

    private var feedUnreachableNotice: some View {
        HStack(alignment: .center, spacing: TitheSpacing.md) {
            Text(CopyBank.Community.feedUnreachableNotice)
                .font(TitheTypography.labelSmall)
                .foregroundColor(TitheColors.secondaryText)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: TitheSpacing.sm)

            Button {
                guard !isRetrying else { return }
                Task {
                    isRetrying = true
                    await feedService.load()
                    isRetrying = false
                }
            } label: {
                Text(CopyBank.Community.retryLabel)
                    .font(TitheTypography.labelMedium)
                    .foregroundColor(TitheColors.interactive)
                    .frame(minHeight: TitheLayout.minTapTarget)
            }
            .buttonStyle(.plain)
            .disabled(isRetrying)
        }
    }

    private func feedErrorView(message: String) -> some View {
        VStack(spacing: TitheSpacing.md) {
            Text(message)
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.secondaryText)
                .multilineTextAlignment(.center)

            Button {
                guard !isRetrying else { return }
                Task {
                    isRetrying = true
                    await feedService.load()
                    isRetrying = false
                }
            } label: {
                Text(CopyBank.Community.retryLabel)
                    .font(TitheTypography.labelMedium)
                    .foregroundColor(TitheColors.interactive)
                    .frame(minHeight: TitheLayout.minTapTarget)
            }
            .buttonStyle(.plain)
            .disabled(isRetrying)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, TitheSpacing.xxxl)
    }

}

// MARK: - CommunityEditorial (pure derivations — table-tested)

/// Display-layer derivations for the editorial surfaces, kept pure so
/// CommunityFeedTests can table-test them without rendering: the card
/// excerpt, the weekly quote rotation, and the imagery naming contract.
/// No store coupling, no Date.now inside — callers pass the date.
enum CommunityEditorial {

    /// Imagery contract: imagesets are generated into Assets.xcassets as
    /// `community-<piece id>` (id == slug). Card and reader both resolve
    /// through here so the convention cannot drift between surfaces.
    static func imageName(for piece: CommunityPost) -> String {
        "community-\(piece.id)"
    }

    /// Card/hero art aspect (width:height). 3:2, filled and clipped.
    static let imageAspect: CGFloat = 3.0 / 2.0

    /// An opener under this length borrows the second sentence so the
    /// excerpt reliably fills its two lines instead of dangling.
    static let shortOpenerCharacterCount = 60

    /// The card excerpt: the body's first sentence, plus the second when the
    /// opener is short. The view clamps to two lines — this derivation only
    /// decides which sentence(s) feed those lines. Foundation's sentence
    /// enumeration handles abbreviation-safe boundaries; a body with no
    /// terminal punctuation passes through whole (the line clamp still
    /// governs).
    static func excerpt(from body: String) -> String {
        let text = body.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return "" }

        var sentences: [String] = []
        text.enumerateSubstrings(in: text.startIndex..., options: .bySentences) { substring, _, _, stop in
            let trimmed = substring?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            if !trimmed.isEmpty {
                sentences.append(trimmed)
            }
            if sentences.count == 2 { stop = true }
        }

        guard let first = sentences.first else { return text }
        if first.count < shortOpenerCharacterCount, sentences.count > 1 {
            return first + " " + sentences[1]
        }
        return first
    }

    /// ISO-8601 calendar in the member's timezone — "this week" as the
    /// member lives it, deterministic within it.
    static var isoWeekCalendar: Calendar {
        Calendar(identifier: .iso8601)
    }

    /// Pure index math for the weekly rotation, split out for table tests:
    /// week 1 → index 0, ascending, wrapping at the pool size.
    static func weeklyQuoteIndex(week: Int, poolCount: Int) -> Int {
        guard poolCount > 0 else { return 0 }
        return (max(week, 1) - 1) % poolCount
    }

    /// The week's quote from the locked shield pool
    /// (CopyBank.Redesign.Shield.quotePool — six approved lines; this
    /// surface writes NO quote copy of its own). Deterministic by ISO
    /// week-of-year: same week, same quote, every member, no randomness.
    static func weeklyQuote(
        for date: Date,
        calendar: Calendar = isoWeekCalendar,
        pool: [String] = CopyBank.Redesign.Shield.quotePool
    ) -> String? {
        guard !pool.isEmpty else { return nil }
        let week = calendar.component(.weekOfYear, from: date)
        return pool[weeklyQuoteIndex(week: week, poolCount: pool.count)]
    }
}

// MARK: - CommunityEditorialCopy (staged strings — CopyBank candidates)

/// New editorial-discovery strings staged locally per the redesign contract
/// (CopyBank is not edited from this surface). Every entry is queued for
/// tithe-copywriter/CMO review before promotion into the bank.
enum CommunityEditorialCopy {

    /// VoiceOver label for a piece card — "<title>, article".
    /// CopyBank candidate
    static func articleCardLabel(title: String) -> String {
        "\(title), article"
    }

    /// VoiceOver label for the quote card — "Quote: <text>".
    /// CopyBank candidate
    static func quoteCardLabel(text: String) -> String {
        "Quote: \(text)"
    }

    /// VoiceOver label for the quote card's share affordance.
    /// CopyBank candidate
    static let shareQuoteLabel = "Share this quote"
}

// MARK: - CommunityPieceCard

/// One editorial card: imagery on top when the piece has generated art
/// (3:2, filled, clipped — absent art degrades to the typographic card with
/// no gap), title, a two-line excerpt, and the share affordance. Tapping the
/// card opens the full reader. creamDark surface on the skye ground.
///
/// Accessibility: the tappable editorial content is ONE button labeled
/// "<title>, article"; the share affordance stays separately focusable with
/// its per-piece label; the image is decorative.
private struct CommunityPieceCard: View {

    let post: CommunityPost
    let open: () -> Void

    private var shareText: String {
        "\(post.title)\n\n\(post.body)"
    }

    private var cardImage: UIImage? {
        UIImage(named: CommunityEditorial.imageName(for: post))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: open) {
                VStack(alignment: .leading, spacing: 0) {
                    if let image = cardImage {
                        Color.clear
                            .aspectRatio(CommunityEditorial.imageAspect, contentMode: .fit)
                            .overlay(
                                Image(uiImage: image)
                                    .resizable()
                                    .scaledToFill()
                            )
                            .clipped()
                            .accessibilityHidden(true)
                    }

                    VStack(alignment: .leading, spacing: TitheSpacing.sm) {
                        Text(post.title)
                            .font(TitheTypography.headlineSmall)
                            .foregroundColor(TitheColors.primaryText)
                            .fixedSize(horizontal: false, vertical: true)

                        Text(CommunityEditorial.excerpt(from: post.body))
                            .font(TitheTypography.bodySmall)
                            .foregroundColor(TitheColors.secondaryText)
                            .lineSpacing(TitheSpacing.xs)
                            .lineLimit(2)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, TitheSpacing.xl)
                    .padding(.top, TitheSpacing.xl)
                    .multilineTextAlignment(.leading)
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel(CommunityEditorialCopy.articleCardLabel(title: post.title))

            HStack {
                Spacer()
                ShareLink(item: shareText) {
                    Image(systemName: "square.and.arrow.up")
                        .font(TitheTypography.labelLarge)
                        .foregroundColor(TitheColors.secondaryText)
                        .frame(
                            width: TitheLayout.minTapTarget,
                            height: TitheLayout.minTapTarget
                        )
                }
                .accessibilityLabel(CopyBank.Community.sharePieceLabel(title: post.title))
            }
            .padding(.horizontal, TitheSpacing.md)
            .padding(.bottom, TitheSpacing.xs)
        }
        .background(TitheColors.surface)
        .clipShape(RoundedRectangle(cornerRadius: TitheRadius.card))
        .overlay(
            RoundedRectangle(cornerRadius: TitheRadius.card)
                .strokeBorder(
                    TitheColors.border.opacity(TitheOpacity.half),
                    lineWidth: TitheLayout.hairline
                )
        )
    }
}

// MARK: - CommunityQuoteCard

/// The typographic beat in the feed: one locked shield quote in display type
/// on the creamDark surface — no attribution line, no interaction beyond the
/// share affordance (the quote text shares as-is).
// Quote-card placement + share format pending CMO pass
private struct CommunityQuoteCard: View {

    let quote: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(quote)
                .font(TitheTypography.headlineMedium)
                .foregroundColor(TitheColors.primaryText)
                .lineSpacing(TitheSpacing.xs)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, TitheSpacing.xl)
                .padding(.top, TitheSpacing.xxl)
                .accessibilityLabel(CommunityEditorialCopy.quoteCardLabel(text: quote))

            HStack {
                Spacer()
                ShareLink(item: quote) {
                    Image(systemName: "square.and.arrow.up")
                        .font(TitheTypography.labelLarge)
                        .foregroundColor(TitheColors.secondaryText)
                        .frame(
                            width: TitheLayout.minTapTarget,
                            height: TitheLayout.minTapTarget
                        )
                }
                .accessibilityLabel(CommunityEditorialCopy.shareQuoteLabel)
            }
            .padding(.horizontal, TitheSpacing.md)
            .padding(.bottom, TitheSpacing.xs)
        }
        .background(TitheColors.surface)
        .clipShape(RoundedRectangle(cornerRadius: TitheRadius.card))
        .overlay(
            RoundedRectangle(cornerRadius: TitheRadius.card)
                .strokeBorder(
                    TitheColors.border.opacity(TitheOpacity.half),
                    lineWidth: TitheLayout.hairline
                )
        )
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        CommunityFeedView()
    }
}
