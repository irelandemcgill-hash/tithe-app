import SwiftUI

// MARK: - CommunityFeedView (Community light V1 — Decision #17, founder GO 2026-07-15)

/// The Community tab's editorial feed: a day strip (visual orientation only —
/// NOT a completion tracker; no checkmarks, no progress) above Tithe-authored
/// pieces (title + full body, no truncation, no "read more"). No likes, no
/// comments, nothing member-generated — those are the mechanics this product
/// indicts.
///
/// Content: CommunityFeedService (one fetch per appearance, bundled seed as
/// the never-blank fallback). The tab is feed-only at launch — the aggregate
/// presence module is deferred per Decision #19 (see the note in `body`);
/// this view intentionally starts no CommunityService listeners.
///
/// Share: the system share sheet on each card — the set was written to be
/// screenshot/share-legible. Sharing is the only outbound affordance.
struct CommunityFeedView: View {

    @StateObject private var feedService = CommunityFeedService()

    /// Guards both retry buttons against double-taps while a re-fetch is in
    /// flight (build-16 sweep — mirrors the paywall retries).
    @State private var isRetrying = false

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

                    CommunityDayStrip(todayAnchor: CommunityFeedService.dayAnchor(for: Date()))
                        .padding(.horizontal, TitheSpacing.xl)

                    Spacer().frame(height: TitheSpacing.xxl)

                    feedContent
                        .padding(.horizontal, TitheSpacing.xl)

                    // Aggregate-stats module DEFERRED to post-launch (Decision
                    // #19): its live fields are structurally zero at launch
                    // (lastSessionAt is never written), the totals are dev-era
                    // residue, and truthful single-digit counts undercut the
                    // surface. Returns with the instrumentation + threshold
                    // design — see task #107. AggregateStatsView stays in the
                    // target for that return.

                    Spacer().frame(height: TitheSpacing.safeBottom)
                }
            }
        }
        .navigationTitle(CopyBank.Redesign.Navigation.communityTab)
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
                ForEach(feedService.posts) { post in
                    CommunityPostCard(post: post)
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
                    CommunityPostCard(post: post)
                        .redacted(reason: .placeholder)
                        .allowsHitTesting(false)
                }
            }
        }
        .accessibilityHidden(true)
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

// MARK: - CommunityDayStrip

/// Seven weekday anchors, Monday-first (the editorial arc opens on Monday's
/// piece and closes on Sunday's), today marked with a quiet dot. Purely
/// visual orientation — decorative for VoiceOver; the content order (today's
/// piece sorts first) carries the same information.
private struct CommunityDayStrip: View {

    let todayAnchor: String

    /// Locale weekday symbols are Sunday-first; reorder to Monday-first to
    /// match `CommunityFeedService.weekAnchors`.
    private var letters: [String] {
        let symbols = Calendar.current.veryShortStandaloneWeekdaySymbols
        return Array(symbols[1...]) + [symbols[0]]
    }

    private var todayIndex: Int? {
        CommunityFeedService.weekAnchors.firstIndex(of: todayAnchor)
    }

    var body: some View {
        HStack(spacing: TitheSpacing.sm) {
            ForEach(Array(letters.enumerated()), id: \.offset) { index, letter in
                VStack(spacing: TitheSpacing.xs) {
                    Text(letter)
                        .font(TitheTypography.labelSmall)
                        .foregroundColor(
                            index == todayIndex
                                ? TitheColors.primaryText
                                : TitheColors.secondaryText
                        )
                        .lineLimit(1)

                    Circle()
                        .fill(index == todayIndex ? TitheColors.accent : Color.clear)
                        .frame(width: TitheSpacing.xs, height: TitheSpacing.xs)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .accessibilityHidden(true)
    }
}

// MARK: - CommunityPostCard

/// One editorial piece: title + full body (80–150 words — no truncation, no
/// "read more" engagement lever) + the system share sheet. Title and body
/// combine into one VoiceOver element; the share affordance stays separately
/// focusable.
private struct CommunityPostCard: View {

    let post: CommunityPost

    private var shareText: String {
        "\(post.title)\n\n\(post.body)"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: TitheSpacing.md) {
            VStack(alignment: .leading, spacing: TitheSpacing.sm) {
                Text(post.title)
                    .font(TitheTypography.headlineSmall)
                    .foregroundColor(TitheColors.primaryText)
                    .fixedSize(horizontal: false, vertical: true)

                Text(post.body)
                    .font(TitheTypography.bodySmall)
                    .foregroundColor(TitheColors.primaryText)
                    .lineSpacing(TitheSpacing.xs)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)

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
        }
        .padding(TitheSpacing.xl)
        .background(
            RoundedRectangle(cornerRadius: TitheRadius.card)
                .fill(TitheColors.surface.opacity(TitheOpacity.heavy))
                .overlay(
                    RoundedRectangle(cornerRadius: TitheRadius.card)
                        .strokeBorder(
                            TitheColors.border.opacity(TitheOpacity.half),
                            lineWidth: TitheLayout.hairline
                        )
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
