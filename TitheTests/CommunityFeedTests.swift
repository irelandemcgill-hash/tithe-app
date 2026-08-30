import XCTest
@testable import Tithe

/// Community light V1 (Decision #17): CommunityPost decoding, the bundled
/// seed fallback, day-anchor ordering, visible failure state, and the
/// feed-appearance telemetry counter. Remote fetch is injected everywhere —
/// no Firestore traffic; the telemetry mirror self-skips (no signed-in user
/// in the unit-test host), matching the ConsequenceTelemetryTests posture.
@MainActor
final class CommunityFeedTests: XCTestCase {

    private var defaults: UserDefaults!
    private let suiteName = "CommunityFeedTests"

    override func setUp() {
        super.setUp()
        defaults = UserDefaults(suiteName: suiteName)
        defaults.removePersistentDomain(forName: suiteName)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        defaults = nil
        super.tearDown()
    }

    // MARK: - Fixtures

    /// UTC gregorian calendar so weekday math never depends on the test
    /// host's locale or timezone.
    private var utcCalendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }

    private func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        utcCalendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12))!
    }

    private func post(_ slug: String, order: Int, anchor: String?) -> CommunityPost {
        CommunityPost(
            slug: slug, title: "Title \(slug)", body: "Body \(slug)",
            dayAnchor: anchor, order: order, publishedAt: .distantPast
        )
    }

    /// The 8 locked slugs in editorial order (mirrors community-seed.json).
    private let seedSlugsByOrder = [
        "commitment-device",       // 0, evergreen
        "nobody-sends-monday",     // 1
        "already-spoken-for",      // 2
        "phone-face-down",         // 3
        "didnt-miss-anything",     // 4
        "nobody-claps",            // 5
        "no-phones-on-the-table",  // 6
        "no-grade-this-week",      // 7
    ]

    // MARK: - CommunityPost decode (JSON fixture)

    func testDecodesFromJSONFixture() throws {
        let json = Data("""
        [
          {"slug": "a", "title": "Full Piece", "body": "Body A.",
           "dayAnchor": "monday", "order": 1,
           "publishedAt": "2026-07-01T12:00:00Z"},
          {"slug": "b", "title": "Seed-Shaped Piece", "body": "Body B.",
           "dayAnchor": null, "order": 0}
        ]
        """.utf8)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        let posts = try decoder.decode([CommunityPost].self, from: json)

        XCTAssertEqual(posts.count, 2)
        XCTAssertEqual(posts[0].slug, "a")
        XCTAssertEqual(posts[0].title, "Full Piece")
        XCTAssertEqual(posts[0].dayAnchor, "monday")
        XCTAssertEqual(posts[0].order, 1)
        let expected = ISO8601DateFormatter().date(from: "2026-07-01T12:00:00Z")
        XCTAssertEqual(posts[0].publishedAt, expected)
        XCTAssertEqual(posts[0].id, "a")
        // Seed shape: null anchor → evergreen; missing publishedAt → sentinel.
        XCTAssertNil(posts[1].dayAnchor)
        XCTAssertEqual(posts[1].publishedAt, .distantPast)
    }

    func testBundledSeedDecodesAllEightPieces() {
        // Doubles as the resource-registration check: fails if
        // community-seed.json ever drops out of the app target.
        let seed = CommunityFeedService.seedPosts(bundle: .main)
        XCTAssertEqual(seed.count, 8)
        XCTAssertEqual(
            seed.sorted { $0.order < $1.order }.map(\.slug),
            seedSlugsByOrder
        )
        let evergreen = seed.filter { $0.dayAnchor == nil }
        XCTAssertEqual(evergreen.map(\.slug), ["commitment-device"])
        // Every non-evergreen anchor is a real weekday from the vocabulary.
        for piece in seed where piece.dayAnchor != nil {
            XCTAssertTrue(
                CommunityFeedService.weekAnchors.contains(piece.dayAnchor!),
                "unknown anchor \(piece.dayAnchor!) on \(piece.slug)"
            )
        }
    }

    // MARK: - Day anchor (date → weekday string)

    func testDayAnchorMapsKnownDates() {
        XCTAssertEqual(CommunityFeedService.dayAnchor(for: date(2026, 7, 13), calendar: utcCalendar), "monday")
        XCTAssertEqual(CommunityFeedService.dayAnchor(for: date(2026, 7, 15), calendar: utcCalendar), "wednesday")
        XCTAssertEqual(CommunityFeedService.dayAnchor(for: date(2026, 7, 16), calendar: utcCalendar), "thursday")
        XCTAssertEqual(CommunityFeedService.dayAnchor(for: date(2026, 7, 19), calendar: utcCalendar), "sunday")
    }

    // MARK: - Ordering (pure seam)

    func testTodaysAnchoredPieceSortsFirstThenOrderAscending() {
        let posts = [
            post("evergreen", order: 0, anchor: nil),
            post("mon", order: 1, anchor: "monday"),
            post("thu", order: 4, anchor: "thursday"),
            post("sun", order: 7, anchor: "sunday"),
        ]
        let ordered = CommunityFeedService.orderedPosts(
            posts, todayAnchor: "thursday", isFirstVisit: false
        )
        XCTAssertEqual(ordered.map(\.slug), ["thu", "evergreen", "mon", "sun"])
    }

    func testFirstVisitLeadsWithEvergreenThenTodaysPiece() {
        let posts = [
            post("mon", order: 1, anchor: "monday"),
            post("evergreen", order: 0, anchor: nil),
            post("thu", order: 4, anchor: "thursday"),
        ]
        let ordered = CommunityFeedService.orderedPosts(
            posts, todayAnchor: "thursday", isFirstVisit: true
        )
        XCTAssertEqual(ordered.map(\.slug), ["evergreen", "thu", "mon"])
    }

    func testOrderingWithNoAnchorMatchFallsBackToOrderField() {
        let posts = [
            post("b", order: 2, anchor: "monday"),
            post("a", order: 1, anchor: "tuesday"),
        ]
        // Saturday matches nothing — pure order-ascending result.
        let ordered = CommunityFeedService.orderedPosts(
            posts, todayAnchor: "saturday", isFirstVisit: false
        )
        XCTAssertEqual(ordered.map(\.slug), ["a", "b"])
    }

    // MARK: - Seed fallback (empty remote → bundled 8, ordered)

    func testEmptyRemoteFallsBackToBundledSeedOrdered() async {
        // Not a first visit: counter pre-set so today's piece leads.
        defaults.set(1, forKey: CommunityFeedTelemetry.localKey)
        let service = CommunityFeedService(
            remoteFetch: { [] },
            presenceFetch: { nil }, // no Firestore traffic in unit tests
            seedBundle: .main,
            defaults: defaults,
            now: { self.date(2026, 7, 15) } // a Wednesday
        )

        await service.load()

        XCTAssertEqual(service.state, .loaded, "pre-seed empty remote is a normal condition, not a failure")
        XCTAssertEqual(service.posts.count, 8)
        XCTAssertEqual(service.posts.first?.slug, "phone-face-down", "Wednesday's anchored piece leads")
        // The remaining seven ascend by order.
        let rest = service.posts.dropFirst().map(\.order)
        XCTAssertEqual(rest, rest.sorted())
        XCTAssertEqual(Set(service.posts.map(\.slug)), Set(seedSlugsByOrder))
    }

    func testFirstVisitSeedFallbackLeadsWithEvergreen() async {
        // Fresh defaults — counter is 0, so this is a brand-new member.
        let service = CommunityFeedService(
            remoteFetch: { [] },
            presenceFetch: { nil }, // no Firestore traffic in unit tests
            seedBundle: .main,
            defaults: defaults,
            now: { self.date(2026, 7, 15) } // a Wednesday
        )

        await service.load()

        XCTAssertEqual(service.posts.first?.slug, "commitment-device", "evergreen premise piece greets a first visit")
        XCTAssertEqual(service.posts.dropFirst().first?.slug, "phone-face-down", "then today's anchored piece")
    }

    // MARK: - Failure is visible, never blank

    func testRemoteFailureShowsFailedStateWithSeedStillVisible() async {
        defaults.set(1, forKey: CommunityFeedTelemetry.localKey)
        let service = CommunityFeedService(
            remoteFetch: { () async throws -> [CommunityPost] in
                throw URLError(.notConnectedToInternet)
            },
            presenceFetch: { nil }, // no Firestore traffic in unit tests
            seedBundle: .main,
            defaults: defaults,
            now: { self.date(2026, 7, 16) } // a Thursday
        )

        await service.load()

        XCTAssertEqual(service.state, .failed, "failure must be visible (finding-#1 law)")
        XCTAssertEqual(service.posts.count, 8, "the surface is never blank — seed shows under the notice")
        XCTAssertEqual(service.posts.first?.slug, "didnt-miss-anything", "Thursday's piece still leads")
    }

    func testRetryAfterFailureRecovers() async {
        defaults.set(1, forKey: CommunityFeedTelemetry.localKey)
        var shouldFail = true
        let remote = [post("only", order: 0, anchor: nil)]
        let service = CommunityFeedService(
            remoteFetch: {
                if shouldFail { throw URLError(.timedOut) }
                return remote
            },
            presenceFetch: { nil }, // no Firestore traffic in unit tests
            seedBundle: .main,
            defaults: defaults,
            now: { self.date(2026, 7, 16) }
        )

        await service.load()
        XCTAssertEqual(service.state, .failed)

        shouldFail = false
        await service.load()
        XCTAssertEqual(service.state, .loaded)
        XCTAssertEqual(service.posts.map(\.slug), ["only"])
    }

    // MARK: - Aggregate presence (spec §2.1 — hide-when-absent at the service seam)

    /// A fresh, positive snapshot publishes the count for the presence line.
    func testPresencePublishesFreshCount() async {
        defaults.set(1, forKey: CommunityFeedTelemetry.localKey)
        let now = date(2026, 7, 15)
        let service = CommunityFeedService(
            remoteFetch: { [] },
            presenceFetch: {
                CommunityPresenceSnapshot(
                    practicingThisWeek: 5,
                    updatedAt: now.addingTimeInterval(-300) // rolled up 5 min ago
                )
            },
            seedBundle: .main,
            defaults: defaults,
            now: { now }
        )

        await service.load()

        XCTAssertEqual(service.practicingCount, 5)
    }

    /// A presence-fetch failure hides the line and NEVER touches the feed:
    /// no error state, no placeholder — the line simply does not exist.
    func testPresenceFetchFailureHidesLineAndLeavesFeedIntact() async {
        defaults.set(1, forKey: CommunityFeedTelemetry.localKey)
        let service = CommunityFeedService(
            remoteFetch: { [self.post("only", order: 0, anchor: nil)] },
            presenceFetch: { throw URLError(.notConnectedToInternet) },
            seedBundle: .main,
            defaults: defaults,
            now: { self.date(2026, 7, 15) }
        )

        await service.load()

        XCTAssertNil(service.practicingCount)
        XCTAssertEqual(service.state, .loaded, "presence failure must not degrade the feed")
        XCTAssertEqual(service.posts.map(\.slug), ["only"])
    }

    /// Zero (or absent) data renders nothing — no zero, no apology. The
    /// pure gate is table-tested in CommunityModelsTests; this pins the
    /// service actually routing through it.
    func testPresenceZeroHidesLine() async {
        defaults.set(1, forKey: CommunityFeedTelemetry.localKey)
        let now = date(2026, 7, 15)
        let service = CommunityFeedService(
            remoteFetch: { [] },
            presenceFetch: {
                CommunityPresenceSnapshot(practicingThisWeek: 0, updatedAt: now)
            },
            seedBundle: .main,
            defaults: defaults,
            now: { now }
        )

        await service.load()

        XCTAssertNil(service.practicingCount)
    }

    /// A count that was fresh on one appearance and stale on the next hides
    /// again — the decision re-runs on every load, never cached.
    func testPresenceGoesQuietWhenRollupGoesStale() async {
        defaults.set(1, forKey: CommunityFeedTelemetry.localKey)
        let stamp = date(2026, 7, 15)
        var now = stamp.addingTimeInterval(600) // 10 minutes after rollup
        let service = CommunityFeedService(
            remoteFetch: { [] },
            presenceFetch: {
                CommunityPresenceSnapshot(practicingThisWeek: 9, updatedAt: stamp)
            },
            seedBundle: .main,
            defaults: defaults,
            now: { now }
        )

        await service.load()
        XCTAssertEqual(service.practicingCount, 9)

        now = stamp.addingTimeInterval(CommunityPresence.staleAfter + 3600) // pipeline down
        await service.load()
        XCTAssertNil(service.practicingCount)
    }

    // MARK: - Firestore document mapping

    func testFirestoreMappingHandlesNullAnchorAndMissingStamp() {
        let mapped = CommunityFeedService.post(fromFirestore: [
            "slug": "x", "title": "T", "body": "B",
            "dayAnchor": NSNull(), "order": 3,
        ])
        XCTAssertNotNil(mapped)
        XCTAssertNil(mapped?.dayAnchor)
        XCTAssertEqual(mapped?.order, 3)
        XCTAssertEqual(mapped?.publishedAt, .distantPast)

        // Malformed document drops instead of failing the feed.
        XCTAssertNil(CommunityFeedService.post(fromFirestore: ["slug": "no-title"]))
    }

    // MARK: - Editorial derivations (excerpt, weekly quote, imagery contract)

    func testExcerptTakesFirstSentenceWhenOpenerCarries() {
        let body = "The first sentence carries the premise and runs long enough to stand alone as the excerpt. The second sentence never shows. Neither does the third."
        XCTAssertEqual(
            CommunityEditorial.excerpt(from: body),
            "The first sentence carries the premise and runs long enough to stand alone as the excerpt."
        )
    }

    func testExcerptBorrowsSecondSentenceWhenOpenerIsShort() {
        let body = "It works. The room stays quiet because presence, not applause, is the point of the practice. A third sentence."
        XCTAssertEqual(
            CommunityEditorial.excerpt(from: body),
            "It works. The room stays quiet because presence, not applause, is the point of the practice."
        )
    }

    func testExcerptPassesUnpunctuatedBodyThroughWhole() {
        let body = "a single unpunctuated line"
        XCTAssertEqual(CommunityEditorial.excerpt(from: body), body)
    }

    func testExcerptOfBlankBodyIsEmpty() {
        XCTAssertEqual(CommunityEditorial.excerpt(from: "   \n  "), "")
    }

    func testEveryBundledSeedPieceYieldsAnExcerpt() {
        for piece in CommunityFeedService.seedPosts(bundle: .main) {
            XCTAssertFalse(
                CommunityEditorial.excerpt(from: piece.body).isEmpty,
                "empty excerpt for \(piece.slug)"
            )
        }
    }

    func testWeeklyQuoteIndexRotatesAndWraps() {
        XCTAssertEqual(CommunityEditorial.weeklyQuoteIndex(week: 1, poolCount: 6), 0)
        XCTAssertEqual(CommunityEditorial.weeklyQuoteIndex(week: 6, poolCount: 6), 5)
        XCTAssertEqual(CommunityEditorial.weeklyQuoteIndex(week: 7, poolCount: 6), 0)
        XCTAssertEqual(CommunityEditorial.weeklyQuoteIndex(week: 53, poolCount: 6), 4)
        // Defensive floors — never trap on odd inputs.
        XCTAssertEqual(CommunityEditorial.weeklyQuoteIndex(week: 0, poolCount: 6), 0)
        XCTAssertEqual(CommunityEditorial.weeklyQuoteIndex(week: 5, poolCount: 0), 0)
    }

    func testWeeklyQuoteIsStableAcrossOneISOWeekAndDrawsFromLockedPool() {
        // Fixed-timezone ISO calendar so the assertion never depends on the
        // test host; production uses the member's timezone by default.
        var iso = Calendar(identifier: .iso8601)
        iso.timeZone = TimeZone(identifier: "UTC")!

        let monday = CommunityEditorial.weeklyQuote(for: date(2026, 7, 20), calendar: iso)
        let sunday = CommunityEditorial.weeklyQuote(for: date(2026, 7, 26), calendar: iso)
        let nextMonday = CommunityEditorial.weeklyQuote(for: date(2026, 7, 27), calendar: iso)

        XCTAssertNotNil(monday)
        XCTAssertEqual(monday, sunday, "one quote per ISO week, edge to edge")
        XCTAssertNotEqual(monday, nextMonday, "the week boundary rotates the quote")
        XCTAssertTrue(
            CopyBank.Redesign.Shield.quotePool.contains(monday!),
            "the feed writes no quote copy of its own — locked shield pool only"
        )
    }

    func testWeeklyQuoteOfEmptyPoolIsNil() {
        XCTAssertNil(CommunityEditorial.weeklyQuote(for: date(2026, 7, 20), pool: []))
    }

    func testImageNameFollowsAssetContract() {
        // Imagery is generated in parallel as `community-<piece id>`
        // imagesets; this pins the code side of that contract.
        let piece = post("phone-face-down", order: 3, anchor: "wednesday")
        XCTAssertEqual(CommunityEditorial.imageName(for: piece), "community-phone-face-down")
    }

    // MARK: - Telemetry (one counter, flat field)

    func testFeedViewedCounterIncrements() {
        XCTAssertEqual(CommunityFeedTelemetry.localCount(defaults: defaults), 0)
        CommunityFeedTelemetry.recordFeedViewed(defaults: defaults)
        CommunityFeedTelemetry.recordFeedViewed(defaults: defaults)
        XCTAssertEqual(CommunityFeedTelemetry.localCount(defaults: defaults), 2)
    }

    func testTelemetryFieldStaysFlat() {
        // ConsequenceTelemetry convention: underscores, never dots or spaces,
        // so setData(merge:) semantics stay unambiguous.
        XCTAssertFalse(CommunityFeedTelemetry.firestoreField.contains("."))
        XCTAssertFalse(CommunityFeedTelemetry.firestoreField.contains(" "))
        XCTAssertTrue(CommunityFeedTelemetry.firestoreField.hasPrefix("telemetry_"))
    }

    // MARK: - Purge coverage + legacy-key migration (2026-08-29)
    //
    // `AppGroupPurge.everything()` sweeps by the literal `tithe.` prefix — a
    // generic sweep, not a maintained key list (see its doc comment). The
    // 2026-08-26 shape of `localKey` ("telemetry.communityFeed.viewed")
    // carried no such prefix, so the counter survived account deletion,
    // violating the founder ruling "nothing survives account deletion"
    // (2026-08-13) — and, because `isFirstVisit` is `localCount == 0`, a
    // deleted-and-recreated account would not have been greeted as a first
    // visit. Same gap and same rekey as ConsequenceTelemetry's 2026-08-29
    // fix; the migration tests there are the pattern these follow.

    func testFeedViewedKeyCarriesTheTithePrefix() {
        XCTAssertTrue(CommunityFeedTelemetry.localKey.hasPrefix(AppGroupPurge.prefix),
                      "the feed-viewed counter must be purge-visible: \(CommunityFeedTelemetry.localKey)")
    }

    func testFeedViewedCounterIsSweptByAppGroupPurge() {
        CommunityFeedTelemetry.recordFeedViewed(defaults: defaults)
        XCTAssertEqual(CommunityFeedTelemetry.localCount(defaults: defaults), 1, "sanity: counted")

        AppGroupPurge.everything(in: defaults)

        XCTAssertEqual(CommunityFeedTelemetry.localCount(defaults: defaults), 0,
                       "the feed-viewed counter must not survive account deletion")
    }

    /// The legacy literal is hardcoded here on purpose — it pins the exact
    /// shape the 2026-08-26 build persisted, independent of whatever
    /// constant the implementation now uses.
    func testLegacyUnprefixedCounterMigratesAdditivelyOnRecord() {
        defaults.set(3, forKey: "telemetry.communityFeed.viewed")
        // A count already sitting under the new key (unreachable in the
        // normal flow, since every entry point migrates first — but the
        // migration must be safe against it, not silently destructive).
        defaults.set(1, forKey: CommunityFeedTelemetry.localKey)

        CommunityFeedTelemetry.recordFeedViewed(defaults: defaults)

        // Raw read, not localCount: localCount migrates too, and going
        // through it would hide a recordFeedViewed that forgot to.
        XCTAssertEqual(defaults.integer(forKey: CommunityFeedTelemetry.localKey), 5,
                       "legacy 3 + pre-existing 1 + this increment = 5; the merge is additive, never a clobber")
        XCTAssertNil(defaults.object(forKey: "telemetry.communityFeed.viewed"),
                     "legacy key must be deleted after migration")
    }

    /// `isFirstVisit` is `localCount == 0` — the read itself must migrate,
    /// or a member who opened the feed on the 2026-08-26 build would be
    /// greeted as a first visit again after updating.
    func testLocalCountReadMigratesLegacyKey() {
        defaults.set(5, forKey: "telemetry.communityFeed.viewed")
        XCTAssertEqual(CommunityFeedTelemetry.localCount(defaults: defaults), 5)
        XCTAssertNil(defaults.object(forKey: "telemetry.communityFeed.viewed"),
                     "legacy key must be deleted after migration")
    }

    /// The migration runs lazily from the feed's call sites, so a member
    /// who updates and deletes their account WITHOUT ever opening the feed
    /// again would still have the legacy unprefixed key sitting outside the
    /// purge's prefix sweep. The purge itself must therefore migrate first —
    /// this seeds the legacy key and calls ONLY the purge, no telemetry API.
    /// (Same silent-failure-hunter CRITICAL as ConsequenceTelemetry's.)
    func testPurgeSweepsLegacyKeyWithoutAnyPriorTelemetryCall() {
        defaults.set(7, forKey: "telemetry.communityFeed.viewed")

        AppGroupPurge.everything(in: defaults)

        XCTAssertNil(defaults.object(forKey: "telemetry.communityFeed.viewed"),
                     "the legacy counter must not survive account deletion even when no feed call ever migrated it")
    }
}
