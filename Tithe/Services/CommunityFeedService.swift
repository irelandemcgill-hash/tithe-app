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

    // MARK: - SharedMoments (Community peer feed, J.2 override / spec §6)

    /// A member's opt-in, per-moment shares of completed sessions — the
    /// `sharedMoments` collection (backend/firestore.rules; SharedMoment.swift
    /// carries the same four-field public enumeration). Distinct from
    /// `posts` above (Tithe-authored editorial content, Decision #17): this
    /// is member-generated social data, always fetched fresh per feed
    /// appearance (no listener — same one-shot posture as the editorial
    /// feed, spec §6: "no likes, no comments" — a feed, not a live ticker).
    @Published private(set) var sharedMoments: [SharedMoment] = []

    /// One fetch per call, newest first, capped at `limit`. Excludes
    /// server-suppressed moments (`isHidden == true`, set by the moderation
    /// Cloud Function after repeated reports) AND this member's own local
    /// hide-list (a personal mute — never a server mutation, spec §6:
    /// "Hide, distinct from report — a personal mute, no moderation queue
    /// entry"). The account-deletion cascade (backend/functions/index.js
    /// `deleteAccount`) hard-deletes an author's moments rather than
    /// flagging them, so there is nothing extra to filter for a deleted
    /// author here.
    func recentMoments(limit: Int) async throws -> [SharedMoment] {
        let snapshot = try await Firestore.firestore().collection("sharedMoments")
            .order(by: "sharedAt", descending: true)
            .limit(to: limit)
            .getDocuments()
        let all = snapshot.documents.compactMap { Self.moment(fromFirestore: $0.documentID, $0.data()) }
        let hidden = Self.hiddenMomentIDs(defaults: defaults)
        let visible = Self.filterVisible(all, isHiddenLocally: { hidden.contains($0.id) })
        sharedMoments = visible
        return visible
    }

    /// Shares a completed session — opt-in, per moment, off by default
    /// (spec §6). Writes EXACTLY the fields `SharedMoment.writableFieldEnumeration`
    /// names; the rules' `keys().hasOnly` guard is the server half of the
    /// same enumeration, so a fifth field here is rejected server-side even
    /// if this client-side pin regresses. `sharedAt` is server-authoritative
    /// (`FieldValue.serverTimestamp()`, matching the rules' `== request.time`
    /// check) — a client clock is never trusted for the share timestamp.
    func share(session: FocusSession, pathLabel: String, firstName: String) async throws {
        guard let uid = Auth.auth().currentUser?.uid else {
            throw CommunityFeedServiceError.notAuthenticated
        }
        let ref = Firestore.firestore().collection("sharedMoments").document()
        try await ref.setData([
            "authorUID": uid,
            "firstName": firstName,
            "durationMinutes": Self.durationMinutes(fromSeconds: session.durationSeconds),
            "pathLabel": pathLabel,
            "sharedAt": FieldValue.serverTimestamp(),
            "sourceSessionID": session.id.uuidString,
            "reportCount": 0,
            "isHidden": false,
        ])
    }

    /// Unshare — the author deletes their own moment, effective immediately
    /// for all readers (spec §6). Matches the rules' `allow delete`
    /// (author-only) and the same delete the account-deletion cascade uses
    /// server-side via the Admin SDK.
    func unshare(momentId: String) async throws {
        try await Firestore.firestore().collection("sharedMoments").document(momentId).delete()
    }

    /// Reports a moment — writes to the SEPARATE `momentReports` collection
    /// (never mutates `sharedMoments.reportCount` directly; the rules
    /// forbid a client from touching that field on `sharedMoments` at all).
    /// Also hides the moment for the reporter immediately, client-side
    /// (spec §6: "report → hidden for reporter immediately, queued for
    /// founder review") — the server-side increment / auto-suppression
    /// happens out of band via the moderation Cloud Function.
    func report(momentId: String) async throws {
        guard let uid = Auth.auth().currentUser?.uid else {
            throw CommunityFeedServiceError.notAuthenticated
        }
        try await Firestore.firestore().collection("momentReports").addDocument(data: [
            "reporterUID": uid,
            "momentId": momentId,
            "reportedAt": FieldValue.serverTimestamp(),
        ])
        hideLocally(momentId: momentId)
    }

    /// Personal mute — distinct from `report` (spec §6): client-only, no
    /// Firestore write, no moderation queue entry.
    func hideLocally(momentId: String) {
        var hidden = Self.hiddenMomentIDs(defaults: defaults)
        hidden.insert(momentId)
        Self.storeHiddenMomentIDs(hidden, defaults: defaults)
        sharedMoments.removeAll { $0.id == momentId }
    }

    // MARK: SharedMoments — pure helpers (table-tested, no Firestore)

    /// Seconds → whole minutes, floor-rounded (a 61s session reports as 1
    /// minute, not 2) — never rounds a member's stated effort up.
    static func durationMinutes(fromSeconds seconds: Int) -> Int {
        max(0, seconds / 60)
    }

    /// Server document → model. A malformed document drops (`compactMap` in
    /// the caller) rather than failing the whole feed — same posture as
    /// `post(fromFirestore:)` above.
    static func moment(fromFirestore id: String, _ data: [String: Any]) -> SharedMoment? {
        guard
            let authorUID = data["authorUID"] as? String,
            let firstName = data["firstName"] as? String,
            let durationMinutes = data["durationMinutes"] as? Int,
            let pathLabel = data["pathLabel"] as? String,
            let sourceSessionID = data["sourceSessionID"] as? String
        else { return nil }

        let sharedAt: Date
        if let stamp = data["sharedAt"] as? Timestamp {
            sharedAt = stamp.dateValue()
        } else {
            sharedAt = .distantPast
        }

        return SharedMoment(
            id: id,
            authorUID: authorUID,
            firstName: firstName,
            durationMinutes: durationMinutes,
            pathLabel: pathLabel,
            sharedAt: sharedAt,
            sourceSessionID: sourceSessionID,
            reportCount: data["reportCount"] as? Int ?? 0,
            isHidden: data["isHidden"] as? Bool ?? false
        )
    }

    /// Server-suppressed (`isHidden`) OR locally muted moments are excluded
    /// — pure filter, table-tested without Firestore or UserDefaults.
    static func filterVisible(_ moments: [SharedMoment], isHiddenLocally: (SharedMoment) -> Bool) -> [SharedMoment] {
        moments.filter { !$0.isHidden && !isHiddenLocally($0) }
    }

    /// Local hide-list key — `tithe.`-prefixed so `AppGroupPurge.everything()`
    /// removes it on account deletion (same convention as
    /// `CommunityFeedTelemetry.localKey`); shipped with the prefix from day
    /// one, so unlike the telemetry counter there is no legacy-key rekey to
    /// carry forward.
    static let hiddenMomentsKey = "tithe.community.sharedMoments.hiddenIDs"

    static func hiddenMomentIDs(defaults: UserDefaults) -> Set<String> {
        Set(defaults.stringArray(forKey: hiddenMomentsKey) ?? [])
    }

    static func storeHiddenMomentIDs(_ ids: Set<String>, defaults: UserDefaults) {
        defaults.set(Array(ids), forKey: hiddenMomentsKey)
    }

    /// WIRING-FLAG (Task 2 recon, 2026-08-31): the account/profile schema
    /// (`SchemaV4.UserProfile`) carries no `firstName` field — only
    /// `displayName`, a free-text full name captured at sign-up
    /// (`CommunityService.searchUsers`/`resolveInviteToken` read the same
    /// field the same way). Not every member's `displayName` is guaranteed
    /// to contain a recognizable first name alone (a full name, a single
    /// word, an email-shaped string), so `SharedMoment.firstName` cannot
    /// read a dedicated field — Task 3's `ShareMomentSheet` derives one via
    /// this helper. Pinned so the edge-case fallback never regresses
    /// silently: the leading whitespace-delimited token of the trimmed
    /// `displayName`, or the literal fallback `"a member"` when
    /// `displayName` is empty or entirely whitespace — never an empty
    /// public `firstName` (the rules' `firstName.size() > 0` guard would
    /// reject an empty write anyway, so a member with no usable name text
    /// still gets a valid, honest share rather than a silently failed one).
    static func deriveFirstName(fromDisplayName displayName: String) -> String {
        let trimmed = displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return "a member" }
        let firstToken = trimmed.split(separator: " ", maxSplits: 1, omittingEmptySubsequences: true).first
        guard let firstToken, !firstToken.isEmpty else { return "a member" }
        return String(firstToken)
    }
}

// MARK: - CommunityFeedServiceError

enum CommunityFeedServiceError: Error, Equatable {
    case notAuthenticated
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
