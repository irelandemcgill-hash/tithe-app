#if DEBUG
import Foundation
import SwiftData

/// Other tabs plan (2026-09-13), Task 2 (G22; ruling T9). `-titheSeedTab <node>` seeds INPUTS —
/// the member's real schedules, sessions and audit result, through the same public entry points
/// the app itself writes through (SwiftData inserts, `AuditResultStore.save`) — never a display
/// fake, the `ObligationSeed` discipline. The live resolvers and mappings then render the node
/// because the facts are real. `clarUnread`'s corrupt ledger blob is NOT written here: like
/// `homeUnreadable`, it is a container-level fact written before launch by the capture script's
/// own `corrupt_ledger` step (writing the app-group container's plist directly), because a
/// corrupt blob cannot be produced by writing a well-formed `AuditResult`/session through the
/// app's own encoders.
///
/// `schedPerm` cannot be seeded through `CalendarService` — it has no DEBUG status seam to fake
/// `EKEventStore.authorizationStatus` — so `forcesPermissionMissing(arguments:)` is a second,
/// narrower seam the Schedule container ORs into `RedesignScheduleResolver`'s own
/// `isCalendarPermissionMissing` input, the same shape `ObligationSeed.forcesAttestVisible` takes
/// for its own screen-only fact.
///
/// `commNormal`/`commQuiet` seed nothing here either — the Community container constructs its own
/// `CommunityFeedService` with injected `remoteFetch`/`presenceFetch` closures under `#if DEBUG`
/// (ruling R-d), since the feed's real seam is the service's own initializer, not a store this
/// type could reach into.
enum TabSeed {
    static let nodes: [String] = [
        "schedNormal", "schedEmpty", "schedPerm", "schedUnread",
        "clarNormal", "clarEmpty", "clarUnread",
        "commNormal", "commQuiet",
    ]

    /// Pure parser: the node named after `-titheSeedTab`, or nil when absent or unrecognized —
    /// `HomeSeed.node(arguments:)`'s own "no crash on a bad seed" discipline.
    static func node(arguments: [String]) -> String? {
        guard let name = arguments.value(after: "-titheSeedTab"), nodes.contains(name) else { return nil }
        return name
    }

    /// `-titheTab <node>` selects the node's TAB and nothing else: no row is written, no fact is
    /// forced, and the shipped bar stays drawn. This is the `-live` capture route — what a member
    /// on a real device state actually sees in the shell — so it deliberately does NOT satisfy
    /// `node(arguments:)`, and every seam keyed on that one (the seed writes, the forced
    /// permission fact, the forced quiet feed, the node's own drawn bar) stays inert under it.
    static func liveTabNode(arguments: [String]) -> String? {
        guard let name = arguments.value(after: "-titheTab"), nodes.contains(name) else { return nil }
        return name
    }

    /// `TitheTabShell`'s five fixed tab positions (home=0, schedule=1, clarity=2, community=3,
    /// profile=4) — `TitheApp.selectedTab`'s own encoding, named here so the containers and the
    /// shell's seed-selection agree on one number instead of three literals.
    static let scheduleTabIndex = 1
    static let clarityTabIndex = 2
    static let communityTabIndex = 3
    /// Apple token revocation fix round (2026-09-30): `SettingsSeed` opens on Profile.
    static let profileTabIndex = 4

    /// Philanthropy coming soon plan (2026-10-01), T9: `-titheSeedMethodSwitcher` opens the Settings
    /// tab and presents the method switcher on appear, so it can be captured without a tap.
    static func opensMethodSwitcher(arguments: [String]) -> Bool {
        arguments.contains("-titheSeedMethodSwitcher")
    }

    /// Every name `node(arguments:)` accepts maps to one of the three non-Home tabs this plan
    /// owns; the `default` arm is unreachable through that guard and returns Home's own index
    /// rather than crashing on a name the parser has already refused.
    static func tabIndex(for node: String) -> Int {
        switch node {
        case "schedNormal", "schedEmpty", "schedPerm", "schedUnread": return scheduleTabIndex
        case "clarNormal", "clarEmpty", "clarUnread": return clarityTabIndex
        case "commNormal", "commQuiet": return communityTabIndex
        default: return 0
        }
    }

    /// Ruling R-c: true only for `schedPerm`. The Schedule container reads this under `#if DEBUG`
    /// and ORs it into the resolver's `isCalendarPermissionMissing` input.
    static func forcesPermissionMissing(arguments: [String]) -> Bool {
        node(arguments: arguments) == "schedPerm"
    }

    /// Ruling R-d: true only for `commQuiet`. `CommunityFeedService` treats an EMPTY remote as a
    /// normal condition and falls back to the bundled seed pieces (`load()`'s own
    /// `remote.isEmpty ? seedPosts : remote`), so no injected fetch can produce a genuinely empty
    /// feed — the quiet node's fact is therefore forced at the resolver's own input, the narrow
    /// second seam `forcesPermissionMissing` already established for `schedPerm`.
    static func forcesQuietFeed(arguments: [String]) -> Bool {
        node(arguments: arguments) == "commQuiet"
    }

    /// Ruling R-d: the community nodes seed through `CommunityFeedService`'s own injectable
    /// sources (`init(remoteFetch:presenceFetch:seedBundle:)`) rather than through a store this
    /// type could write — an offline simulator's Firestore call would otherwise throw and land
    /// the feed in `.failed`, whose draw FD-50 has not yet ruled.
    ///
    ///   - `commNormal`: an empty remote (the bundled editorial pieces load, the same pieces a
    ///     real first-run member sees) and a fresh presence snapshot of 3.
    ///   - `commQuiet`: an empty remote too, with NO presence snapshot, so the presence block is
    ///     absent (G19) and `forcesQuietFeed` above empties the feed.
    ///
    /// Returns nil for every other node (and for no seed at all), where the container builds the
    /// service exactly as the shipped `CommunityFeedView` does.
    @MainActor
    static func communityService(arguments: [String]) -> CommunityFeedService? {
        switch node(arguments: arguments) {
        case "commNormal":
            return CommunityFeedService(
                remoteFetch: { [] },
                presenceFetch: { CommunityPresenceSnapshot(practicingThisWeek: 3, updatedAt: Date()) }
            )
        case "commQuiet":
            return CommunityFeedService(remoteFetch: { [] }, presenceFetch: { nil })
        default:
            return nil
        }
    }

    /// The ledger blob `ConsequenceStore` decodes. Its own `key` is private to that type — a
    /// money-path file this plan does not touch — so the string is repeated here, exactly as
    /// plan 4's capture script already repeats it when it corrupts the container from outside.
    private static let consequenceRecordsKey = "tithe.consequence.records"

    /// The exact bytes `clarUnread` writes. Named so the restore below can match on them and
    /// refuse to remove anything else.
    private static let corruptLedgerSentinel = Data("oops".utf8)

    /// Fix round 1 (minor 9). `clarUnread` leaves the app group's ledger blob undecodable, and it
    /// survives an app reinstall the way every app-group preference does — so without this, the
    /// simulator stays on the unreadable takeover until someone erases the device. Any launch
    /// that is NOT seeding the Clarity tab calls this, and it removes the key ONLY when its bytes
    /// are the sentinel above: a real ledger, or any other corruption, is left exactly as found.
    static func restoreSeededLedgerIfPresent() {
        guard AppGroup.defaults.data(forKey: consequenceRecordsKey) == corruptLedgerSentinel else { return }
        AppGroup.defaults.removeObject(forKey: consequenceRecordsKey)
    }

    /// Writes the real SwiftData rows / audit result / stored blob a node needs. A no-op for
    /// every node that seeds nothing (`schedEmpty`, `schedPerm`, `schedUnread`, `clarEmpty`,
    /// `commNormal`, `commQuiet`) — `schedPerm` seeds no schedule (an empty board with the
    /// permission fact forced is the node), and the community nodes seed through the feed
    /// service's own injected sources instead (`communityService(arguments:)`).
    static func apply(to modelContext: ModelContext, node: String) {
        switch node {
        case "schedNormal":
            for schedule in scheduleFixtures() { modelContext.insert(schedule) }
        case "clarNormal":
            for session in sessionFixtures() { modelContext.insert(session) }
            AuditResultStore().save(auditFixture())
        case "clarUnread":
            // A ledger that EXISTS and cannot be decoded — the one fact `ConsequenceStore
            // .isUnreadable` reports, and the only Clarity state a well-formed write cannot
            // produce. Plan 4 corrupted this blob from outside the app (`defaults write` against
            // the app-group container's plist); measured this session, that write did not reach
            // the container before launch on a fresh install — the plist did not exist yet — and
            // the node rendered EMPTY instead. Written from inside the app it is unambiguous: the
            // same suite of bytes, through the same defaults the store itself reads.
            //
            // TEARDOWN: this blob outlives the app's own container (an app-group preference
            // survives `simctl uninstall`). `restoreSeededLedgerIfPresent()` above removes it on
            // the next launch that is not seeding this tab, so no erase is needed.
            AppGroup.defaults.set(corruptLedgerSentinel, forKey: consequenceRecordsKey)
        default:
            break
        }
        try? modelContext.save()
    }

    // MARK: - Schedule fixtures

    /// `RedesignTabsMappingTests`' own two schedules (Mon 6:30–7:30, Wed 9:30–11:30) — reproduced
    /// as real `SchemaV4.FocusSchedule` rows so `schedNormal`'s live capture matches the pinned
    /// content exactly. Times are set on "today" — only the hour/minute components are read
    /// (`RedesignScheduleMapping.content`), never the calendar date itself.
    private static func scheduleFixtures() -> [SchemaV4.FocusSchedule] {
        let calendar = Calendar.current
        func time(_ hour: Int, _ minute: Int) -> Date {
            calendar.date(bySettingHour: hour, minute: minute, second: 0, of: Date()) ?? Date()
        }
        return [
            SchemaV4.FocusSchedule(dayOfWeek: 2, startTime: time(6, 30), endTime: time(7, 30)),
            SchemaV4.FocusSchedule(dayOfWeek: 4, startTime: time(9, 30), endTime: time(11, 30)),
        ]
    }

    // MARK: - Clarity fixtures

    /// One completed session per day of this week that has already HAPPENED (Sun..today),
    /// ascending duration, so `clarNormal`'s bar row draws a real shape and the all-time /
    /// this-week figures are both non-zero.
    ///
    /// No session is ever seeded into the future — a record of time already reclaimed is the one
    /// thing this surface states, and a session that has not happened yet would make it a lie.
    /// Today's own session is therefore ANCHORED BACKWARDS from `now` when 8am has not arrived
    /// yet (measured this session: a 06:17 capture run seeded only Sunday, and the node drew one
    /// bar), rather than skipped.
    private static func sessionFixtures() -> [SchemaV4.FocusSession] {
        // Fix round 1 (Important 2): Sunday-first, the same override
        // `RedesignClarityTab.weekTotals` makes, so the seeded week and the week the container
        // sums are the same week on a Monday-first locale as on a Sunday-first one.
        var calendar = Calendar.current
        calendar.firstWeekday = 1
        let now = Date()
        let weekday = calendar.component(.weekday, from: now)
        guard let sunday = calendar.date(byAdding: .day, value: -(weekday - 1), to: calendar.startOfDay(for: now)) else { return [] }
        return (0..<7).compactMap { offset -> SchemaV4.FocusSession? in
            guard let day = calendar.date(byAdding: .day, value: offset, to: sunday), day <= now else { return nil }
            let duration = 1_800 + offset * 300
            guard let morning = calendar.date(bySettingHour: 8, minute: 0, second: 0, of: day) else { return nil }
            let start = min(morning, now.addingTimeInterval(-TimeInterval(duration) - 60))
            guard start >= sunday else { return nil }
            return SchemaV4.FocusSession(
                startedAt: start,
                endedAt: start.addingTimeInterval(TimeInterval(duration)),
                durationSeconds: duration,
                targetDurationSeconds: duration,
                selectedAppNames: [],
                outcome: SessionOutcome.completed.rawValue
            )
        }
    }

    /// A month-old audit with two platforms and two wants, so the audit card's rows and "Taken"
    /// stamp both render.
    private static func auditFixture() -> AuditResult {
        AuditResult(
            selectedPlatforms: ["Instagram", "TikTok"],
            ratings: [:],
            commitments: [],
            wants: ["More sleep", "Less scrolling"],
            completedAt: Date().addingTimeInterval(-30 * 86_400)
        )
    }
}
#endif
