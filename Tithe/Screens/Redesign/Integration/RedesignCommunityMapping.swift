import SwiftUI

// MARK: - RedesignCommunityContent / RedesignCommunityResolver / RedesignCommunityMapping
//
// Other tabs plan (2026-09-13), Task 1 (G17-G19; ruling T8). Same shape as
// `RedesignScheduleMapping`/`RedesignClarityMapping`: `RedesignCommunityScreen` stays router-only
// visual, and this file is where its `Fixture` shape meets `CommunityFeedService`'s posts — never
// named here, only handed in as plain tuples. `RedesignCommunityContent.fixture` is built FROM the
// screen's own `Fixture` field for field, with `byline` filled from `Fixture.displayName` so the
// fixture route is unchanged (T8's "no byline" applies to the LIVE editorial pieces, which carry
// no author at all — the fixture's three names stay exactly where they were).
struct RedesignCommunityContent: Equatable {
    struct Item: Identifiable, Equatable {
        let id: String
        let asset: String
        let alt: String
        let height: CGFloat
        let line: String
        /// `nil` omits the micro label entirely (ruling T8) — never "A member" for editorial
        /// copy that never had an author to begin with.
        let byline: String?
    }

    let presenceCount: String?
    let items: [Item]

    static let fixture = RedesignCommunityContent(
        presenceCount: RedesignCommunityScreen.Fixture.presenceCount,
        items: RedesignCommunityScreen.Fixture.items.map { item in
            Item(id: item.id, asset: item.asset, alt: item.alt, height: item.height, line: item.line,
                 byline: RedesignCommunityScreen.Fixture.displayName(item.member))
        }
    )
}

/// G17: quiet = loaded with no posts; normal otherwise (including still-loading, which shows
/// normal with an empty list until the load resolves — `RedesignCommunityScreen.Fixture.items`
/// stays the empty-list default and fills in once `.loaded` arrives, same as the shipped view's
/// own `.task`).
enum RedesignCommunityResolver {
    static func resolve(isLoaded: Bool, postCount: Int) -> RedesignCommunityScreen.State {
        (isLoaded && postCount == 0) ? .quiet : .normal
    }
}

enum RedesignCommunityMapping {

    /// The fixture's own first asset/height — a deterministic placeholder for an editorial post
    /// whose designed photograph is not yet in the catalog. `RedesignCommunityScreen.photo(_:)`
    /// already tolerates a missing asset (the track ground shows through), so this is a named
    /// fallback rather than blank art.
    static let fallbackAsset = RedesignCommunityScreen.Fixture.items[0].asset
    static let fallbackHeight = RedesignCommunityScreen.Fixture.items[0].height

    /// G18, ruling T8: `community-<slug>` when that asset exists in the catalog, else the
    /// fixture's own fallback name; `byline` is always nil — the live feed is Tithe-authored
    /// editorial with no author, so "A member" would mislabel it (FD-51 is not yet ruled).
    static func items(posts: [(slug: String, title: String, body: String)], assetExists: (String) -> Bool) -> [RedesignCommunityContent.Item] {
        posts.map { post in
            let candidate = "community-\(post.slug)"
            let asset = assetExists(candidate) ? candidate : fallbackAsset
            return RedesignCommunityContent.Item(id: post.slug, asset: asset, alt: post.title,
                                                  height: fallbackHeight, line: post.body, byline: nil)
        }
    }

    /// G19: `nil` hides the presence block entirely; a count reads as its plain string.
    static func presence(_ count: Int?) -> String? {
        guard let count else { return nil }
        return "\(count)"
    }
}
