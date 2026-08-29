import Foundation
import FirebaseAuth
import FirebaseFirestore

// MARK: - CommunityFeedService (Community light V1 — Decision #17)

/// Fetches the Tithe-authored editorial feed from the Firestore
/// `communityPosts` collection — one `getDocuments` per appearance, no
/// listeners (the content changes on an editorial cadence, not live).
///
/// Failure posture (finding-#1 law: nothing fails silently):
///   - remote returns posts        → `.loaded`, remote posts
///   - remote returns EMPTY        → `.loaded`, bundled seed (pre-seed is a
///                                    normal condition, not an error)
///   - remote throws               → `.failed`, bundled seed still shown —
///                                    the view surfaces a quiet notice +
///                                    retry, never a dead or blank surface
///
/// Ordering is a pure seam (`orderedPosts`) so it is table-testable without
/// Firestore: today's anchored piece leads, the rest ascend by `order`; on a
/// member's first-ever feed visit the evergreen piece (dayAnchor == nil)
/// leads instead, so the premise piece is the first thing a brand-new member
/// reads regardless of weekday.
@MainActor
final class CommunityFeedService: ObservableObject {

    // MARK: - State

    enum FeedState: Equatable {
        case idle
        case loading
        case loaded
        case failed
    }

    @Published private(set) var posts: [CommunityPost] = []
    @Published private(set) var state: FeedState = .idle

    /// The aggregate presence count to display, already gated by the pure
    /// display decision (CommunityPresence.displayCount): nil means render
    /// NOTHING — the spec'd posture for missing or stale data (§2.1). One
    /// read per appearance, same contract as the feed; a presence failure
    /// never touches the feed's own state (no error surface — the line
    /// simply does not exist this appearance).
    @Published private(set) var practicingCount: Int?

    // MARK: - Injectable Seams

    typealias RemoteFetch = () async throws -> [CommunityPost]
    typealias PresenceFetch = () async throws -> CommunityPresenceSnapshot?

    private let remoteFetch: RemoteFetch
    private let presenceFetch: PresenceFetch
    private let seedBundle: Bundle
    private let defaults: UserDefaults
    private let now: () -> Date

    /// Captured from the local telemetry counter BEFORE it increments, so
    /// "first visit" means "never opened the feed before this appearance."
    private var isFirstVisit: Bool

    /// All parameters injectable for tests; production call sites take every
    /// default (live Firestore fetch, main bundle, App Group defaults).
    init(
        remoteFetch: RemoteFetch? = nil,
        presenceFetch: PresenceFetch? = nil,
        seedBundle: Bundle = .main,
        defaults: UserDefaults = AppGroup.defaults,
        now: @escaping () -> Date = Date.init
    ) {
        self.remoteFetch = remoteFetch ?? Self.firestoreFetch
        self.presenceFetch = presenceFetch ?? Self.firestorePresenceFetch
        self.seedBundle = seedBundle
        self.defaults = defaults
        self.now = now
        self.isFirstVisit = CommunityFeedTelemetry.localCount(defaults: defaults) == 0
    }

    // MARK: - Appearance

    /// One telemetry event per feed appearance (Decision #17 instrumentation).
    /// Captures the first-visit flag before the counter moves so `load()`
    /// orders correctly for a brand-new member.
    func recordAppearance() {
        isFirstVisit = CommunityFeedTelemetry.localCount(defaults: defaults) == 0
        CommunityFeedTelemetry.recordFeedViewed(defaults: defaults)
    }

    // MARK: - Load

    /// One fetch per call. Retry re-enters here; already-visible posts stay
    /// on screen while a refresh is in flight (no blanking).
    func load() async {
        if posts.isEmpty { state = .loading }
        let todayAnchor = Self.dayAnchor(for: now())
        do {
            let remote = try await remoteFetch()
            let source = remote.isEmpty ? Self.seedPosts(bundle: seedBundle) : remote
            posts = Self.orderedPosts(source, todayAnchor: todayAnchor, isFirstVisit: isFirstVisit)
            state = .loaded
        } catch {
            TitheLog.community.error("[CommunityFeed] fetch failed: \(error.localizedDescription)")
            if posts.isEmpty {
                posts = Self.orderedPosts(
                    Self.seedPosts(bundle: seedBundle),
                    todayAnchor: todayAnchor,
                    isFirstVisit: isFirstVisit
                )
            }
            state = .failed
        }

        // Aggregate presence (spec §2.1, Decision #28) — read AFTER the
        // editorial content so the cards always land first. Fail-quiet by
        // spec: any failure (or absent/stale data, decided by the pure
        // engine) renders nothing at all — logged at debug, never surfaced.
        do {
            let snapshot = try await presenceFetch()
            practicingCount = CommunityPresence.displayCount(snapshot, now: now())
        } catch {
            TitheLog.community.debug("[CommunityFeed] presence fetch failed (line hidden): \(error.localizedDescription)")
            practicingCount = nil
        }
    }

    // MARK: - Default Remote Fetch (Firestore)

    private static func firestoreFetch() async throws -> [CommunityPost] {
        let snapshot = try await Firestore.firestore().collection("communityPosts").getDocuments()
        return snapshot.documents.compactMap { Self.post(fromFirestore: $0.data()) }
    }

    /// One-shot read of the two presence fields on `stats/global` (rules:
    /// authenticated read, client writes denied). No listener — presence is
    /// a state, not a live-ticking metric (spec §2.1). Timestamp → Date
    /// happens here so CommunityModels stays Foundation-only.
    private static func firestorePresenceFetch() async throws -> CommunityPresenceSnapshot? {
        let snapshot = try await Firestore.firestore().document("stats/global").getDocument()
        guard let data = snapshot.data() else { return nil }
        return CommunityPresenceSnapshot(
            practicingThisWeek: data["practicingThisWeek"] as? Int,
            updatedAt: (data["updatedAt"] as? Timestamp)?.dateValue()
        )
    }

    /// Firestore document → model. A malformed document drops (compactMap)
    /// rather than failing the whole feed; the seed script validates shape on
    /// the way in, so this is a belt against hand-edited documents.
    static func post(fromFirestore data: [String: Any]) -> CommunityPost? {
        guard
            let slug = data["slug"] as? String,
            let title = data["title"] as? String,
            let body = data["body"] as? String,
            let order = data["order"] as? Int
        else { return nil }

        // Firestore null arrives as NSNull; `as? String` correctly yields nil
        // for the evergreen piece.
        let dayAnchor = data["dayAnchor"] as? String

        let publishedAt: Date
        if let stamp = data["publishedAt"] as? Timestamp {
            publishedAt = stamp.dateValue()
        } else if let date = data["publishedAt"] as? Date {
            publishedAt = date
        } else {
            publishedAt = .distantPast
        }

        return CommunityPost(
            slug: slug, title: title, body: body,
            dayAnchor: dayAnchor, order: order, publishedAt: publishedAt
        )
    }

    // MARK: - Bundled Seed (local fallback)

    /// Loads community-seed.json — byte-identical to the server seed at
    /// backend/scripts/community-seed.json, both sourced from the locked CMO
    /// set in .planning/COMMUNITY-V1-CONTENT-DRAFT.md. Content edits happen
    /// THERE (CMO-owned), then propagate to both copies; never edit either
    /// JSON directly.
    static func seedPosts(bundle: Bundle = .main) -> [CommunityPost] {
        guard
            let url = bundle.url(forResource: "community-seed", withExtension: "json"),
            let data = try? Data(contentsOf: url)
        else {
            TitheLog.community.error("[CommunityFeed] bundled seed missing from bundle")
            return []
        }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        do {
            return try decoder.decode([CommunityPost].self, from: data)
        } catch {
            TitheLog.community.error("[CommunityFeed] bundled seed decode failed: \(error.localizedDescription)")
            return []
        }
    }

    // MARK: - Ordering (pure seams, table-tested)

    /// The anchor vocabulary, Monday-first — matches the editorial arc
    /// (Monday's sovereignty → Sunday's reflection) and drives the day strip.
    static let weekAnchors = [
        "monday", "tuesday", "wednesday", "thursday", "friday", "saturday", "sunday"
    ]

    /// Maps a date to its anchor string. `Calendar.component(.weekday)` is
    /// 1 = Sunday … 7 = Saturday regardless of the calendar's firstWeekday.
    static func dayAnchor(for date: Date, calendar: Calendar = .current) -> String {
        let sundayFirst = [
            "sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday"
        ]
        return sundayFirst[calendar.component(.weekday, from: date) - 1]
    }

    /// Today's anchored piece first, then the rest ascending by `order`
    /// (slug tie-break for determinism). First-ever visit leads with the
    /// evergreen piece, then today's, then the rest — the premise piece
    /// greets a brand-new member on any weekday.
    static func orderedPosts(
        _ posts: [CommunityPost],
        todayAnchor: String,
        isFirstVisit: Bool
    ) -> [CommunityPost] {
        let base = posts.sorted {
            ($0.order, $0.slug) < ($1.order, $1.slug)
        }
        let todays = base.filter { $0.dayAnchor == todayAnchor }
        let evergreen = base.filter { $0.dayAnchor == nil }
        let lead = isFirstVisit ? evergreen + todays : todays
        let leadSlugs = Set(lead.map(\.slug))
        return lead + base.filter { !leadSlugs.contains($0.slug) }
    }
}

// MARK: - CommunityFeedTelemetry

/// Feed-appearance counter, mirroring the ConsequenceTelemetry design:
/// App-Group defaults hold the authoritative local count; the Firestore
/// mirror is best-effort, as a flat `telemetry_*` field on the member's own
/// user doc — covered by the existing owner-only rules, no rules change.
/// Zero UI, zero behavior beyond the count itself (which also answers
/// "has this member ever opened the feed" for first-visit ordering).
enum CommunityFeedTelemetry {

    /// Local authoritative counter (App-Group defaults). `tithe.`-prefixed
    /// (2026-08-29, previously bare "telemetry.communityFeed.viewed") so
    /// `AppGroupPurge.everything()` — which sweeps by that exact prefix —
    /// actually removes it on account deletion; see the legacy-key
    /// migration below for how the 2026-08-26 shape carries over.
    static let localKey = "tithe.telemetry.communityFeed.viewed"

    /// The shape the counter shipped with on 2026-08-26 — no `tithe.`
    /// prefix, so the purge's prefix sweep left it behind on account
    /// deletion, violating the founder ruling "nothing survives account
    /// deletion" (2026-08-13). Frozen literal, deliberately: the legacy
    /// shape can never change, so it is spelled out rather than derived
    /// (ConsequenceTelemetry convention, rekeyed the same day).
    private static let legacyLocalKey = "telemetry.communityFeed.viewed"

    /// One-time read-old/write-new/delete-old rekey under the `tithe.`
    /// prefix. Idempotent with no done-marker: deleting the legacy key IS
    /// the done-flag. Called from both entry points that touch the counter,
    /// AND from `AppGroupPurge.everything()` — the caller that makes the
    /// account-deletion guarantee structural rather than best-effort, since
    /// a member may update and delete their account without ever opening
    /// the feed again. The merge is additive (a count already accumulated
    /// under the new key is never clobbered), which also keeps
    /// `isFirstVisit` — defined as `localCount == 0` — true to a member
    /// whose only feed visits happened on the pre-rekey build.
    ///
    /// Not synchronized, deliberately: every caller today is confined to
    /// the `@MainActor` `CommunityFeedService` or the purge path
    /// (ConsequenceTelemetry posture). If a future call site runs off the
    /// main actor, the merge-then-delete sequence needs a fence before
    /// "legacy key gone" can be trusted as one.
    static func migrateLegacyKeyIfNeeded(defaults: UserDefaults = AppGroup.defaults) {
        guard defaults.object(forKey: legacyLocalKey) != nil else { return }
        defaults.set(
            defaults.integer(forKey: localKey) + defaults.integer(forKey: legacyLocalKey),
            forKey: localKey
        )
        defaults.removeObject(forKey: legacyLocalKey)
    }

    /// Flat (underscore) field name — not nested, not dotted, so
    /// `setData(merge:)` semantics stay unambiguous (ConsequenceTelemetry
    /// convention).
    static let firestoreField = "telemetry_community_feed_viewed"

    static func recordFeedViewed(defaults: UserDefaults = AppGroup.defaults) {
        migrateLegacyKeyIfNeeded(defaults: defaults)
        defaults.set(defaults.integer(forKey: localKey) + 1, forKey: localKey)
        mirrorToFirestore()
    }

    /// Not a pure read: also runs the one-time legacy-key migration above,
    /// so `isFirstVisit` sees a pre-rekey member's count.
    static func localCount(defaults: UserDefaults = AppGroup.defaults) -> Int {
        migrateLegacyKeyIfNeeded(defaults: defaults)
        return defaults.integer(forKey: localKey)
    }

    private static func mirrorToFirestore() {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        // Best-effort — a lost mirror is a dashboard gap, never a
        // correctness problem.
        Firestore.firestore().collection("users").document(uid).setData(
            [firestoreField: FieldValue.increment(Int64(1))],
            merge: true
        ) { error in
            if let error {
                TitheLog.community.error("[CommunityFeed] telemetry mirror failed: \(error.localizedDescription)")
            }
        }
    }
}
