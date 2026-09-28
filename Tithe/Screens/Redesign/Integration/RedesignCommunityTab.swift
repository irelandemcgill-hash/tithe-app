import SwiftUI
import UIKit

// MARK: - RedesignCommunityTab
//
// Other tabs plan (2026-09-13), Task 2 (G17-G21, G22; rulings T8, T9, R-d, R-f, R-g). The seam
// between the redesign `RedesignCommunityScreen` and the shipped editorial feed: the same
// `CommunityFeedService` the shipped `CommunityFeedView` owns, loaded the same way (one fetch per
// appearance, awaited in `.task`), and the same reader pushed on a piece.
//
// Ruling T8: the live pieces are Tithe-authored editorial with no author, so every item's
// `byline` is nil and the micro label is absent — "A member" would mislabel a piece that never
// had a member behind it (FD-51 asks the founder for the label this leaves open).
struct RedesignCommunityTab: View {

    @StateObject private var feedService = RedesignCommunityTab.makeFeedService()
    /// The piece the member tapped into — drives the reader push, the shipped view's own shape.
    @State private var openedPiece: CommunityPost?

    var body: some View {
        Group {
            if isSeedMode { seededScreen() } else { inShellScreen() }
        }
        .navigationDestination(item: $openedPiece) { piece in
            // G21: the SHIPPED reader, unchanged, carrying Task 0's shared push chrome (iOS 26
            // draws neither an auto-hidden tab bar nor a single back control without it).
            CommunityPieceReaderView(piece: piece)
                .titheRedesignPush()
        }
        .onAppear { feedService.recordAppearance() }
        // Re-runs on every appearance (cancelled on disappear) — the shipped view's own contract,
        // kept verbatim so the "one fetch per appearance" rule lives in one place. Register T
        // addendum 25 (2026-09-23): in the shell the tab draws the launch placeholder and the feed
        // is never fetched; only the seeded fixture routes (the design record) still load it.
        .task {
            guard isSeedMode else { return }
            await feedService.load()
        }
    }

    /// Plan 4's H6 shape: the node's own bar, the shell's hidden, so a seeded capture is
    /// comparable byte for byte with the fixture route. Fix round 1 (Important 4): a named
    /// helper, so a pin can hold each arm's two values by name.
    private func seededScreen() -> some View {
        screen(showsTabBar: true, respectsBottomInset: false)
            .toolbar(.hidden, for: .tabBar)
    }

    /// G1: in-shell the shipped bar is the bar, and the surface respects its inset. Register T
    /// addendum 25 (2026-09-23, founder: "Community with P-69 to P-72"): for launch the in-shell
    /// tab is the placeholder — four final lines and the share sheet — and the editorial feed
    /// (Decision #17) stays in code, unmounted, behind the seeded fixture routes only.
    private func inShellScreen() -> some View {
        RedesignCommunityPlaceholder(showsTabBar: false, respectsBottomInset: true)
    }

    private func screen(showsTabBar: Bool, respectsBottomInset: Bool) -> some View {
        RedesignCommunityScreen(
            state: state,
            content: content,
            openItem: openItem,
            showsTabBar: showsTabBar,
            respectsBottomInset: respectsBottomInset
        )
    }

    // MARK: - The facts

    /// G17: quiet is LOADED-with-nothing; a still-loading feed is normal with an empty list, so
    /// the surface never flashes "Quiet, so far." on its way to having pieces.
    private var state: RedesignCommunityScreen.State {
        RedesignCommunityResolver.resolve(isLoaded: feedService.state == .loaded, postCount: postCount)
    }

    private var postCount: Int {
        #if DEBUG
        // Ruling R-d: `CommunityFeedService.load()` falls back to the BUNDLED pieces whenever the
        // remote is empty, so no injected fetch can produce a genuinely empty feed — `commQuiet`
        // forces the count the resolver reads instead of faking the service's own contract.
        if TabSeed.forcesQuietFeed(arguments: ProcessInfo.processInfo.arguments) { return 0 }
        #endif
        return feedService.posts.count
    }

    private var content: RedesignCommunityContent {
        RedesignCommunityContent(
            // G19: nil hides the whole presence block — never a zero, never a placeholder.
            presenceCount: RedesignCommunityMapping.presence(feedService.practicingCount),
            items: RedesignCommunityMapping.items(
                // The cell draws ONE line of copy, not a piece. `CommunityEditorial.excerpt(from:)`
                // is the shipped card's own derivation (first sentence, plus the second when the
                // opener is short) — measured this session, handing the raw `body` through
                // instead filled the whole surface with the first piece and pushed the rest of
                // the feed off the bottom of the clipped column.
                posts: feedService.posts.map {
                    (slug: $0.slug, title: $0.title, body: CommunityEditorial.excerpt(from: $0.body))
                },
                // The imagery contract is `community-<slug>` (`CommunityEditorial.imageName(for:)`);
                // a piece whose art is not in the catalog falls back to the fixture's own asset
                // rather than drawing a hole.
                assetExists: { UIImage(named: $0) != nil }
            )
        )
    }

    // MARK: - The one action

    private func openItem(_ id: String) {
        openedPiece = feedService.posts.first { $0.slug == id }
    }

    // MARK: - Seeds (DEBUG)

    /// Ruling R-d: the community nodes seed through the service's OWN injectable sources, so the
    /// service is built once here rather than reached into afterwards. Every non-seeded launch
    /// gets exactly what the shipped `CommunityFeedView` builds (live Firestore, main bundle).
    @MainActor
    private static func makeFeedService() -> CommunityFeedService {
        #if DEBUG
        if let seeded = TabSeed.communityService(arguments: ProcessInfo.processInfo.arguments) {
            return seeded
        }
        #endif
        return CommunityFeedService()
    }

    private var isSeedMode: Bool {
        #if DEBUG
        guard let node = TabSeed.node(arguments: ProcessInfo.processInfo.arguments) else { return false }
        return TabSeed.tabIndex(for: node) == TabSeed.communityTabIndex
        #else
        return false
        #endif
    }
}
