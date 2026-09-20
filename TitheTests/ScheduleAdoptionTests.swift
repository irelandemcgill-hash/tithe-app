import XCTest
import FamilyControls
import SwiftData
@testable import Tithe

// MARK: - ScheduleAdoptionTests
//
// Scheduled blocks are sessions (FD-119), Task 1: the pure policy that decides which enabled,
// in-progress, not-yet-consumed-today block should be adopted as a real session, for how many
// minutes, and the once-a-day mark that stops a member who ended early from being re-shielded by
// the same block today. No services, no UserDefaults, no Family Controls — every input is passed
// in (ruling B-2).

final class ScheduleAdoptionTests: XCTestCase {
    private var cal: Calendar = { var c = Calendar(identifier: .gregorian); c.timeZone = TimeZone(identifier: "America/New_York")!; return c }()
    private func date(_ s: String) -> Date { let f = ISO8601DateFormatter(); f.timeZone = cal.timeZone; return f.date(from: s)! }
    // 2026-09-18 is a Friday: Calendar weekday 6.
    private func block(_ id: UUID = UUID(), enabled: Bool = true, start: Int = 13 * 60, end: Int = 14 * 60, apps: Data? = Data([1])) -> ScheduleBlock {
        ScheduleBlock(id: id, isEnabled: enabled, interval: ScheduleInterval(weekday: 6, startMinutes: start, endMinutes: end), appSelectionData: apps)
    }

    func testABlockInProgressIsTheCandidate() {
        let b = block()
        XCTAssertEqual(ScheduleAdoption.candidate(in: [b], now: date("2026-09-18T13:20:00-04:00"), consumedOn: { _ in nil }, calendar: cal), b)
    }
    func testNothingIsACandidateOutsideItsInterval() {
        XCTAssertNil(ScheduleAdoption.candidate(in: [block()], now: date("2026-09-18T12:59:00-04:00"), consumedOn: { _ in nil }, calendar: cal))
        XCTAssertNil(ScheduleAdoption.candidate(in: [block()], now: date("2026-09-18T14:00:00-04:00"), consumedOn: { _ in nil }, calendar: cal))
    }
    func testADisabledBlockIsNeverACandidate() {
        XCTAssertNil(ScheduleAdoption.candidate(in: [block(enabled: false)], now: date("2026-09-18T13:20:00-04:00"), consumedOn: { _ in nil }, calendar: cal))
    }
    func testABlockWithNoAppsIsNeverACandidate() {
        XCTAssertNil(ScheduleAdoption.candidate(in: [block(apps: nil)], now: date("2026-09-18T13:20:00-04:00"), consumedOn: { _ in nil }, calendar: cal),
                     "the engine refuses an empty selection; a block with none is not offered to it")
    }
    func testABlockConsumedTodayIsNotAdoptedAgainToday() {
        let b = block(); let now = date("2026-09-18T13:40:00-04:00")
        XCTAssertNil(ScheduleAdoption.candidate(in: [b], now: now, consumedOn: { _ in "2026-09-18" }, calendar: cal),
                     "a member who ended early is never re-shielded by the same block")
        XCTAssertEqual(ScheduleAdoption.candidate(in: [b], now: now, consumedOn: { _ in "2026-09-11" }, calendar: cal), b,
                       "last Friday's mark does not consume this Friday's block")
    }
    func testTheEarliestStartedOverlappingBlockWins() {
        let a = block(start: 13 * 60, end: 14 * 60), c = block(start: 13 * 60 + 10, end: 15 * 60)
        XCTAssertEqual(ScheduleAdoption.candidate(in: [c, a], now: date("2026-09-18T13:20:00-04:00"), consumedOn: { _ in nil }, calendar: cal), a)
    }
    /// The brief settles the happy case (distinct start minutes); it does not settle a TIE. Two
    /// blocks that both started at the same minute and both contain `now` need a deterministic
    /// answer — `min(startMinutes:)` alone keeps whichever the caller happened to list first, which
    /// is not a decision, it is array order leaking into policy. Broken by `id.uuidString` ascending.
    func testTiesInStartTimeAreBrokenByIdAscending() {
        let lower = UUID(uuidString: "00000000-0000-0000-0000-000000000001")!
        let higher = UUID(uuidString: "FFFFFFFF-FFFF-FFFF-FFFF-FFFFFFFFFFFF")!
        let a = block(higher, start: 13 * 60, end: 14 * 60)
        let b = block(lower, start: 13 * 60, end: 14 * 60)
        let now = date("2026-09-18T13:20:00-04:00")
        XCTAssertEqual(ScheduleAdoption.candidate(in: [a, b], now: now, consumedOn: { _ in nil }, calendar: cal), b,
                       "equal start minutes: the smaller id.uuidString wins, regardless of array order")
        XCTAssertEqual(ScheduleAdoption.candidate(in: [b, a], now: now, consumedOn: { _ in nil }, calendar: cal), b,
                       "the same answer whichever order the blocks are listed in")
    }
    func testMinutesToEndRoundsDownAndNeverReturnsZeroOrLess() {
        let b = block()
        XCTAssertEqual(ScheduleAdoption.minutesToEnd(of: b, now: date("2026-09-18T13:20:30-04:00"), calendar: cal), 39)
        XCTAssertNil(ScheduleAdoption.minutesToEnd(of: b, now: date("2026-09-18T13:59:30-04:00"), calendar: cal), "under a minute left starts nothing")
    }
    // MARK: - The early exit inside a block (ruling B-6)
    //
    // The hole the consumed mark alone does not cover: a MANUAL session started before the block,
    // ended EARLY once the block was running. The block was never adopted, so it was never
    // consumed — and on the next foreground it is still in progress. Adopting it would re-shield
    // a member who has just paid to leave, which is the one thing this plan may never do.

    func testAnEarlyExitInsideTheBlockTodayStopsItBeingAdopted() {
        let b = block()
        XCTAssertNil(ScheduleAdoption.candidate(in: [b], now: date("2026-09-18T13:20:00-04:00"),
                                                consumedOn: { _ in nil }, calendar: cal,
                                                lastEarlyExit: date("2026-09-18T13:05:00-04:00")),
                     "they paid to leave five minutes ago, inside this block: the rest of it is not re-shielded")
    }
    func testAnEarlyExitInsideTheSameBlockLastWeekDoesNotStopTodaysBlock() {
        let b = block()
        XCTAssertEqual(ScheduleAdoption.candidate(in: [b], now: date("2026-09-18T13:20:00-04:00"),
                                                  consumedOn: { _ in nil }, calendar: cal,
                                                  lastEarlyExit: date("2026-09-11T13:05:00-04:00")), b,
                       "last Friday's exit is inside the same weekly interval but not the same occurrence")
    }
    func testAnEarlyExitBeforeTheBlockBeganDoesNotStopIt() {
        let b = block()
        XCTAssertEqual(ScheduleAdoption.candidate(in: [b], now: date("2026-09-18T13:20:00-04:00"),
                                                  consumedOn: { _ in nil }, calendar: cal,
                                                  lastEarlyExit: date("2026-09-18T11:30:00-04:00")), b,
                       "a session ended early this morning says nothing about this afternoon's block")
    }
    /// A session that ends NATURALLY mid-block leaves no early-exit record, and the rest of the
    /// block is still the member's own schedule.
    func testNoEarlyExitRecordLeavesTheBlockAdoptable() {
        let b = block()
        XCTAssertEqual(ScheduleAdoption.candidate(in: [b], now: date("2026-09-18T13:20:00-04:00"),
                                                  consumedOn: { _ in nil }, calendar: cal,
                                                  lastEarlyExit: nil), b)
    }

    // MARK: - The 15-minute adoption floor (ruling B-14)
    //
    // DeviceActivity refuses an interval under 15 minutes (`CalendarService.minimumIntervalSeconds`).
    // An adopted session registers a raw now…now+N interval, so a remainder shorter than that hands
    // shield ownership to a session whose interval the platform never creates — the block's own
    // `intervalDidEnd` then clears nothing, because the session, not the block, now owns the shield.

    func testABlockWithFewerThan15MinutesLeftIsNotACandidate() {
        let b = block()
        XCTAssertNil(ScheduleAdoption.candidate(in: [b], now: date("2026-09-18T13:46:00-04:00"), consumedOn: { _ in nil }, calendar: cal),
                     "14 whole minutes left is under DeviceActivity's 15-minute floor: the block keeps its own OS-owned interval instead of being handed to a session")
    }
    func testABlockWithExactly15MinutesLeftIsACandidate() {
        let b = block()
        XCTAssertEqual(ScheduleAdoption.candidate(in: [b], now: date("2026-09-18T13:45:00-04:00"), consumedOn: { _ in nil }, calendar: cal), b,
                       "15 whole minutes left meets the floor exactly")
    }

    func testTheDayStampIsTheLocalCalendarDay() {
        XCTAssertEqual(ScheduleAdoption.dayStamp(date("2026-09-18T23:59:00-04:00"), calendar: cal), "2026-09-18")
    }
    /// `dayStamp` must use the PASSED calendar, never `Calendar.current` — the process running the
    /// policy (main app vs. a background-refresh or extension context) must not change which day a
    /// block is marked consumed on. One instant, two calendars, two different local days.
    func testTheDayStampUsesThePassedCalendarNeverCalendarCurrent() {
        var utc = Calendar(identifier: .gregorian); utc.timeZone = TimeZone(identifier: "UTC")!
        let instant = date("2026-09-19T03:30:00Z")
        XCTAssertEqual(ScheduleAdoption.dayStamp(instant, calendar: cal), "2026-09-18",
                       "03:30 UTC is still 23:30 the evening before in America/New_York")
        XCTAssertEqual(ScheduleAdoption.dayStamp(instant, calendar: utc), "2026-09-19",
                       "the same instant, read in UTC, is already the next day")
    }
}

// MARK: - ScheduleIngestTests
//
// Scheduled blocks are sessions (FD-119), Task 2: `ScheduleService.ingest` — the one place a
// weekly block becomes a REAL session, through the engine's single chokepoint (an injected
// closure here; `TitheApp` wires the engine in Task 3).
//
// A session has money attached to it, so every negative below carries as much weight as the one
// positive: never start a session the member did not schedule, never start one twice, never
// re-shield a member who has just paid to leave, and never pass terms of this function's own
// choosing — the engine reads the member's STANDING terms itself.
//
// App Group hygiene (ruling B-2): every key these tests touch is saved before, removed after, and
// restored to whatever it held. Fixed calendar (gregorian, America/New_York) and fixed dates
// throughout — never `Calendar.current`, never `Date()`.

final class ScheduleIngestTests: XCTestCase {

    private var cal: Calendar = { var c = Calendar(identifier: .gregorian); c.timeZone = TimeZone(identifier: "America/New_York")!; return c }()
    private func date(_ s: String) -> Date { let f = ISO8601DateFormatter(); f.timeZone = cal.timeZone; return f.date(from: s)! }

    private var service: ScheduleService!
    private var center: MockDeviceActivityCenter!
    private var shields: MockShieldStore!
    private var saved: [String: Any] = [:]

    private static let volatileKeys = [AppGroup.Keys.shieldOwnerActivity, AppGroup.Keys.sessionIsActive]

    private func touchedKeys() -> [String] {
        Self.volatileKeys + AppGroup.defaults.dictionaryRepresentation().keys
            .filter { $0.hasPrefix(AppGroup.Keys.schedulePrefix) }
    }

    override func setUp() {
        super.setUp()
        center = MockDeviceActivityCenter()
        shields = MockShieldStore()
        service = ScheduleService(center: center, shieldStore: shields)
        let defaults = AppGroup.defaults
        let keys = touchedKeys()
        saved = keys.reduce(into: [:]) { out, key in
            if let value = defaults.object(forKey: key) { out[key] = value }
        }
        keys.forEach { defaults.removeObject(forKey: $0) }
    }

    override func tearDown() {
        let defaults = AppGroup.defaults
        touchedKeys().forEach { defaults.removeObject(forKey: $0) }
        saved.forEach { defaults.set($0.value, forKey: $0.key) }
        saved = [:]
        service = nil; center = nil; shields = nil
        super.tearDown()
    }

    // MARK: - Fixtures

    /// The decoded selection is a test double's argument, nothing more: the closure here is not
    /// the engine, and the ENGINE's own refusal of an empty selection is not this function's
    /// concern (Global Constraints: adoption runs only through `startSession`, whose gate decides).
    private static let emptySelection: Data = { (try? JSONEncoder().encode(FamilyActivitySelection())) ?? Data() }()

    /// 2026-09-18 is a Friday: Calendar weekday 6. Times are built in THIS calendar so the hour
    /// `ScheduleService.block(from:calendar:)` reads back is 13 whatever zone the test host sits in.
    private func schedule(start: (Int, Int) = (13, 0), end: (Int, Int) = (14, 0),
                          enabled: Bool = true, apps: Data? = ScheduleIngestTests.emptySelection) -> SchemaV4.FocusSchedule {
        let s = SchemaV4.FocusSchedule(
            dayOfWeek: 6,
            startTime: cal.date(from: DateComponents(year: 2026, month: 9, day: 18, hour: start.0, minute: start.1))!,
            endTime: cal.date(from: DateComponents(year: 2026, month: 9, day: 18, hour: end.0, minute: end.1))!)
        s.isEnabled = enabled
        s.appSelectionData = apps
        return s
    }

    private func consumedKey(_ id: UUID) -> String {
        "\(AppGroup.Keys.schedulePrefix)\(id.uuidString)\(AppGroup.Keys.scheduleConsumedOnSuffix)"
    }

    // MARK: - (a) The adoption

    @MainActor
    func testAnInProgressBlockIsAdoptedAsARealSessionForTheMinutesLeftToItsEnd() {
        let s = schedule()
        var minutes: [Int] = []
        var selections: [FamilyActivitySelection] = []
        service.startScheduledSession = { m, sel in minutes.append(m); selections.append(sel); return true }

        let adopted = service.ingest(schedules: [s], now: date("2026-09-18T13:20:30-04:00"), calendar: cal)

        XCTAssertEqual(adopted, s.id)
        XCTAssertEqual(minutes, [39], "the session runs to the block's END, not for the block's whole length")
        XCTAssertEqual(selections.count, 1, "the block's own apps are handed to the engine, decoded")
        XCTAssertEqual(AppGroup.defaults.string(forKey: consumedKey(s.id)), "2026-09-18",
                       "the block is marked consumed for today, in the calendar the decision was made in")
        XCTAssertEqual(AppGroup.defaults.string(forKey: AppGroup.Keys.shieldOwnerActivity),
                       ScheduleService.sessionActivityName,
                       "the SESSION owns the shield from here: the block's own intervalDidEnd must clear nothing")
    }

    /// The consumed stamp is written with `ScheduleAdoption.dayStamp` and the SAME calendar it is
    /// read back with (Task 1 review's minor). A stamp in any other shape reads as "not today" and
    /// the very next foreground adopts the same block again — a second session, on the same block.
    @MainActor
    func testASecondIngestAMinuteLaterAdoptsNothing() {
        let s = schedule()
        var calls = 0
        service.startScheduledSession = { _, _ in calls += 1; return true }

        XCTAssertEqual(service.ingest(schedules: [s], now: date("2026-09-18T13:20:00-04:00"), calendar: cal), s.id)
        XCTAssertNil(service.ingest(schedules: [s], now: date("2026-09-18T13:21:00-04:00"), calendar: cal))
        XCTAssertEqual(calls, 1, "one block, one session, once a day")
    }

    // MARK: - (b) The refusal (D-B3 is not ruled: adopt nothing, clear nothing, consume nothing)

    @MainActor
    func testAnEngineRefusalAdoptsNothingConsumesNothingAndHandsOverNoOwnership() {
        let s = schedule()
        var calls = 0
        service.startScheduledSession = { _, _ in calls += 1; return false }

        XCTAssertNil(service.ingest(schedules: [s], now: date("2026-09-18T13:20:00-04:00"), calendar: cal))
        XCTAssertEqual(calls, 1, "the start was attempted; the engine is what said no")
        XCTAssertNil(AppGroup.defaults.string(forKey: consumedKey(s.id)),
                     "a refused block is NOT spent: the next foreground may try again")
        XCTAssertNil(AppGroup.defaults.string(forKey: AppGroup.Keys.shieldOwnerActivity),
                     "no session started, so no session owns the shield")
        XCTAssertEqual(shields.clears, 0, "a refusal clears nothing")
    }

    /// Hunt #13 (2026-09-20). A refused adoption was a log line only — the member saw no block
    /// start and no reason. `ingest`'s closure only returns Bool, so the REASON is invisible to
    /// it; asking `ObligationPolicy.gatesNextSession` independently (the exact query
    /// `SessionService.obligationGate` itself runs) answers "is the outstanding-Tithe reason true
    /// right now?" honestly, without touching either gated file (`ObligationPolicy.swift`,
    /// `ConsequenceStore.swift` are read-only here). Only a genuinely outstanding obligation
    /// writes the breadcrumb Home's re-check reads.
    /// *** NAMED MUTANT (adoption-refusal-not-recorded) — drop the `defaults.set(now...,
    ///     forKey: AppGroup.Keys.lastAdoptionRefusalAt)` write: dies on the breadcrumb assertion. ***
    @MainActor
    func testARefusalWithAnOutstandingObligationRecordsTheBreadcrumbHomeReads() {
        let s = schedule()
        let consequenceRecordsKey = "tithe.consequence.records"
        let savedRecords = AppGroup.defaults.data(forKey: consequenceRecordsKey)
        let savedBreadcrumb = AppGroup.defaults.object(forKey: AppGroup.Keys.lastAdoptionRefusalAt)
        defer {
            if let savedRecords { AppGroup.defaults.set(savedRecords, forKey: consequenceRecordsKey) }
            else { AppGroup.defaults.removeObject(forKey: consequenceRecordsKey) }
            if let savedBreadcrumb { AppGroup.defaults.set(savedBreadcrumb, forKey: AppGroup.Keys.lastAdoptionRefusalAt) }
            else { AppGroup.defaults.removeObject(forKey: AppGroup.Keys.lastAdoptionRefusalAt) }
        }
        ConsequenceStore().clear()
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.lastAdoptionRefusalAt)
        let outstanding = ConsequenceRecord(id: UUID(), triggeredAt: ObligationPolicy.witnessLaunchDate.addingTimeInterval(3600),
                                            method: .future, amountOrGoal: 25, goalType: nil, outcome: .owed)
        ConsequenceStore().append(outstanding)
        service.startScheduledSession = { _, _ in false }

        XCTAssertNil(service.ingest(schedules: [s], now: date("2026-09-18T13:20:00-04:00"), calendar: cal))
        XCTAssertNotNil(AppGroup.defaults.object(forKey: AppGroup.Keys.lastAdoptionRefusalAt),
                        "an outstanding obligation is the true, statable reason — Home's re-check needs it on file")
    }

    /// The other half: a refusal with NO outstanding obligation (e.g. `.lifecycleInProgress`, a
    /// session already running elsewhere) writes no breadcrumb — `CopyBank.Obligation.refusalNotice`
    /// would be false for that reason, and Home must stay silent rather than guess.
    @MainActor
    func testARefusalWithNoOutstandingObligationRecordsNoBreadcrumb() {
        let s = schedule()
        let consequenceRecordsKey = "tithe.consequence.records"
        let savedRecords = AppGroup.defaults.data(forKey: consequenceRecordsKey)
        let savedBreadcrumb = AppGroup.defaults.object(forKey: AppGroup.Keys.lastAdoptionRefusalAt)
        defer {
            if let savedRecords { AppGroup.defaults.set(savedRecords, forKey: consequenceRecordsKey) }
            else { AppGroup.defaults.removeObject(forKey: consequenceRecordsKey) }
            if let savedBreadcrumb { AppGroup.defaults.set(savedBreadcrumb, forKey: AppGroup.Keys.lastAdoptionRefusalAt) }
            else { AppGroup.defaults.removeObject(forKey: AppGroup.Keys.lastAdoptionRefusalAt) }
        }
        ConsequenceStore().clear()
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.lastAdoptionRefusalAt)
        service.startScheduledSession = { _, _ in false }

        XCTAssertNil(service.ingest(schedules: [s], now: date("2026-09-18T13:20:00-04:00"), calendar: cal))
        XCTAssertNil(AppGroup.defaults.object(forKey: AppGroup.Keys.lastAdoptionRefusalAt),
                     "no outstanding obligation means no true reason to state — the breadcrumb stays unwritten")
    }

    /// Source pin for the read side: Home's re-check must actually consult the breadcrumb
    /// `ingest` writes, inside the redesign's existing flag site (no new `#if` added).
    /// *** NAMED MUTANT (home-adoption-refusal-unread) — delete the
    ///     `.onChange(of: homeScenePhase)` breadcrumb re-check from `HomeView.swift`: dies here. ***
    func testHomeReadsTheAdoptionRefusalBreadcrumb() throws {
        let source = try Self.code("Tithe/Screens/Home/HomeView.swift")
        XCTAssertTrue(source.contains("AppGroup.Keys.lastAdoptionRefusalAt"),
                      "HomeView must read the breadcrumb ScheduleService.ingest writes on a refused adoption")
    }

    /// Fix round 1, C3 (2026-09-20). The breadcrumb outlives settlement: `ScheduleService` cannot
    /// know whether the obligation it named later settled some other way, so Home's own re-check
    /// must ask live, not trust the breadcrumb's mere presence. Source-scanned because the
    /// `.onChange` body cannot be driven without a live view + scenePhase transition.
    /// *** NAMED MUTANT (c3-live-checks-dropped) — delete both the `Self.adoptionRefusalIsRecent(`
    ///     and `Self.obligationOutstandingNow()` calls from the breadcrumb `.onChange`: dies here. ***
    func testHomeChecksLiveBeforeShowingTheAdoptionRefusalBreadcrumb() throws {
        let source = try Self.code("Tithe/Screens/Home/HomeView.swift")
        guard let range = source.range(of: "AppGroup.Keys.lastAdoptionRefusalAt) as? Double") else {
            return XCTFail("HomeView must decode the breadcrumb as a timestamp, not just check presence")
        }
        let body = String(source[range.upperBound...].prefix(400))
        XCTAssertTrue(body.contains("AppGroup.defaults.removeObject(forKey: AppGroup.Keys.lastAdoptionRefusalAt)"),
                      "the breadcrumb is consumed (cleared) as soon as it is read")
        XCTAssertTrue(body.contains("Self.adoptionRefusalIsRecent("),
                      "a stale breadcrumb (no foreground since it was written) must not be trusted")
        XCTAssertTrue(body.contains("Self.obligationOutstandingNow()"),
                      "a settled obligation must not be restated as due")
    }

    // MARK: - (c)(d)(e)(g) The four ways nothing is started

    @MainActor
    func testABlockAlreadyConsumedTodayNeverReachesTheEngine() {
        let s = schedule()
        AppGroup.defaults.set("2026-09-18", forKey: consumedKey(s.id))
        var calls = 0
        service.startScheduledSession = { _, _ in calls += 1; return true }

        XCTAssertNil(service.ingest(schedules: [s], now: date("2026-09-18T13:40:00-04:00"), calendar: cal))
        XCTAssertEqual(calls, 0, "a member who ended early is never put back into the same block today")
    }

    @MainActor
    func testABlockThatIsNotRunningNeverReachesTheEngine() {
        let s = schedule()
        var calls = 0
        service.startScheduledSession = { _, _ in calls += 1; return true }

        XCTAssertNil(service.ingest(schedules: [s], now: date("2026-09-18T12:59:00-04:00"), calendar: cal))
        XCTAssertNil(service.ingest(schedules: [s], now: date("2026-09-18T14:00:00-04:00"), calendar: cal))
        XCTAssertEqual(calls, 0, "a session is never started for a block the member is not inside")
        XCTAssertNil(AppGroup.defaults.string(forKey: consumedKey(s.id)))
    }

    /// The default closure REFUSES. Unwired must never be the permissive answer here: a preview, a
    /// test or a future construction that never assigned the engine must not be able to start a
    /// session with money attached. (The same reasoning as `liveSessionHoldsShields`, in the
    /// opposite direction — there the safe default is "keep", here it is "start nothing".)
    @MainActor
    func testAServiceNobodyWiredAdoptsNothing() {
        let s = schedule()
        XCTAssertNil(service.ingest(schedules: [s], now: date("2026-09-18T13:20:00-04:00"), calendar: cal))
        XCTAssertNil(AppGroup.defaults.string(forKey: consumedKey(s.id)))
        XCTAssertNil(AppGroup.defaults.string(forKey: AppGroup.Keys.shieldOwnerActivity))
    }

    @MainActor
    func testASelectionThatWillNotDecodeStartsNothingAndConsumesNothing() {
        let s = schedule(apps: Data([0x00, 0x01, 0x02]))
        var calls = 0
        service.startScheduledSession = { _, _ in calls += 1; return true }

        XCTAssertNil(service.ingest(schedules: [s], now: date("2026-09-18T13:20:00-04:00"), calendar: cal))
        XCTAssertEqual(calls, 0, "no apps means no shield; a session that shields nothing is not started")
        XCTAssertNil(AppGroup.defaults.string(forKey: consumedKey(s.id)),
                     "an unreadable selection is a fault to heal, not a block the member has spent")
    }

    // MARK: - (B-6) The early exit inside the block

    @MainActor
    func testAnEarlyExitInsideTheBlockTodayStartsNothingAndSpendsTheBlock() {
        let s = schedule()
        var calls = 0
        service.startScheduledSession = { _, _ in calls += 1; return true }

        XCTAssertNil(service.ingest(schedules: [s], now: date("2026-09-18T13:20:00-04:00"), calendar: cal,
                                    lastEarlyExit: date("2026-09-18T13:05:00-04:00")))
        XCTAssertEqual(calls, 0, "they paid to leave inside this block: nothing re-shields them")
        XCTAssertEqual(AppGroup.defaults.string(forKey: consumedKey(s.id)), "2026-09-18",
                       "the block is spent on the skip, so the answer does not depend on that exit staying the most recent record")
    }

    @MainActor
    func testASessionThatEndedNaturallyMidBlockLeavesTheRestOfTheBlockAdoptable() {
        let s = schedule()
        var calls = 0
        service.startScheduledSession = { _, _ in calls += 1; return true }

        XCTAssertEqual(service.ingest(schedules: [s], now: date("2026-09-18T13:20:00-04:00"), calendar: cal,
                                      lastEarlyExit: nil), s.id,
                       "a natural end is not an exit paid for; the rest of the block is still the member's own schedule")
        XCTAssertEqual(calls, 1)
    }

    // MARK: - The 15-minute adoption floor (ruling B-14)

    @MainActor
    func testABlockWithFewerThan15MinutesLeftIsNotAdopted() {
        let s = schedule()
        var calls = 0
        service.startScheduledSession = { _, _ in calls += 1; return true }
        let ownerBefore = AppGroup.defaults.string(forKey: AppGroup.Keys.shieldOwnerActivity)

        XCTAssertNil(service.ingest(schedules: [s], now: date("2026-09-18T13:46:00-04:00"), calendar: cal),
                     "14 minutes left is under DeviceActivity's 15-minute floor")
        XCTAssertEqual(calls, 0, "the engine is never even asked to start a session that short")
        XCTAssertNil(AppGroup.defaults.string(forKey: consumedKey(s.id)),
                     "not consumed: the block keeps its own OS-owned interval, which the platform ends on its own")
        XCTAssertEqual(AppGroup.defaults.string(forKey: AppGroup.Keys.shieldOwnerActivity), ownerBefore,
                       "owner key untouched — the block's own intervalDidEnd is still the one that will fire")
    }

    @MainActor
    func testABlockWithExactly15MinutesLeftIsAdopted() {
        let s = schedule()
        var calls = 0
        service.startScheduledSession = { _, _ in calls += 1; return true }

        XCTAssertEqual(service.ingest(schedules: [s], now: date("2026-09-18T13:45:00-04:00"), calendar: cal), s.id)
        XCTAssertEqual(calls, 1)
    }

    // MARK: - (f) unregister

    func testUnregisterAlsoRemovesTheConsumedMark() {
        let s = schedule()
        AppGroup.defaults.set("2026-09-18", forKey: consumedKey(s.id))

        service.unregister(s)

        XCTAssertNil(AppGroup.defaults.string(forKey: consumedKey(s.id)),
                     "a schedule the member deleted or turned off leaves no mark behind to confuse the block that replaces it")
    }

    // MARK: - Source pins

    /// The session's DeviceActivity name is a `private static let` inside `ShieldEnforcementService`
    /// (`:37`), which this file may not edit and this service cannot reference. `ingest` therefore
    /// MIRRORS the string — and a mirror that drifts writes an owner nothing recognises, which puts
    /// the race in Gap Audit B6 straight back: the block's own `intervalDidEnd` would clear the
    /// store and set `tithe.session.isActive = false` under a live, paid session.
    func testTheSessionActivityNameMirrorsShieldEnforcementServicesOwn() throws {
        let source = try Self.code("Tithe/Services/ShieldEnforcementService.swift")
        XCTAssertTrue(source.contains("DeviceActivityName(\"\(ScheduleService.sessionActivityName)\")"),
                      "ScheduleService.sessionActivityName must be the literal ShieldEnforcementService monitors")
    }

    /// STANDING TERMS ONLY. `ingest` decides nothing about what an early exit costs: it calls the
    /// engine's chokepoint, and the engine reads the member's standing method and amount itself.
    /// A block's own `redirectMethod` / `redirectAmount` are a founder-gated question (D-B2), so
    /// the body is pinned to name neither — a reader of the diff cannot be the only guard on money.
    func testIngestReadsNoPerBlockTerms() throws {
        let body = try Self.slice(Self.code("Tithe/Services/ScheduleService.swift"),
                                  from: "func ingest(", to: "func makeWeeklySchedule")
        XCTAssertFalse(body.contains("redirectMethod"), "adoption passes no method: the engine writes the standing one")
        XCTAssertFalse(body.contains("redirectAmount"), "adoption passes no amount: early exit reads the standing one")
    }

    /// D-B2, ruled 2026-09-19 (founder: "D-B2 yes"; register §T addendum 4). The editor is the
    /// only schedule editor, and it no longer asks for terms it cannot honour: a block is adopted
    /// on the member's STANDING method and amount (`testIngestReadsNoPerBlockTerms` above), so a
    /// per-block Method picker or amount field is a price statement the system never charges.
    /// Source-scanned because the controls were `private var`s on a `View`, unreachable from here.
    /// *** NAMED MUTANT (db2-editor-terms-return) — restore the picker, the amount field, or
    /// either save assignment: dies here. ***
    func testTheScheduleEditorWritesNoPerBlockTerms() throws {
        let source = try Self.code("Tithe/Screens/Schedules/ScheduleEditorView.swift")
        XCTAssertFalse(source.contains("redirectMethod"),
                       "the editor states no per-block method: adoption uses the standing one")
        XCTAssertFalse(source.contains("redirectAmount"),
                       "the editor states no per-block amount: early exit costs the standing one")
        XCTAssertFalse(source.contains("REDIRECT"),
                       "the section goes with its controls — empty modules disappear, they are not emptied")
    }

    /// Reads a source file with `//` comments stripped — a pin a doc comment could satisfy proves
    /// nothing. Deliberately a local copy of `ShieldWayOutTests`' helper rather than a widening of
    /// that file's `private`, so every existing shield-way-out test stays byte-identical.
    private static func code(_ relativePath: String, from filePath: String = #filePath) throws -> String {
        var directory = URL(fileURLWithPath: filePath).deletingLastPathComponent()
        while directory.path != "/" {
            if FileManager.default.fileExists(atPath: directory.appendingPathComponent("Tithe.xcodeproj").path) {
                let raw = try String(contentsOf: directory.appendingPathComponent(relativePath), encoding: .utf8)
                return raw.split(separator: "\n", omittingEmptySubsequences: false)
                    .map { line -> Substring in
                        if let range = line.range(of: "//") { return line[line.startIndex..<range.lowerBound] }
                        return line
                    }
                    .joined(separator: "\n")
            }
            directory = directory.deletingLastPathComponent()
        }
        throw NSError(domain: "ScheduleIngestTests", code: 1, userInfo: [NSLocalizedDescriptionKey: "repo root not found"])
    }

    private static func slice(_ source: String, from: String, to: String) throws -> String {
        guard let start = source.range(of: from) else {
            throw NSError(domain: "ScheduleIngestTests", code: 2, userInfo: [NSLocalizedDescriptionKey: "block start not found: \(from)"])
        }
        guard let end = source.range(of: to, range: start.upperBound..<source.endIndex) else {
            throw NSError(domain: "ScheduleIngestTests", code: 3, userInfo: [NSLocalizedDescriptionKey: "block end not found after the start: \(to)"])
        }
        return String(source[start.lowerBound..<end.lowerBound])
    }
}

// MARK: - ScheduleWiringTests
//
// Scheduled blocks are sessions (FD-119), Task 3: the WIRING in `TitheApp.swift`. Adoption can now
// start a session with money attached to it, so what this file pins is not "does the function
// work" — Task 2 proved that — but three facts that live only in the app's lifecycle and that no
// unit test of a service can reach:
//
//   1. THE ORDER. `reconcile()` before anything adopts, `reRegisterAll` complete before `ingest`,
//      and `ingest` before the orphan sweep. A sweep above adoption tears down the very shield
//      about to become a session; an `ingest` above `reconcile()` starts a second session over a
//      persisted first one, because the engine's start gate reads the PHASE and a process iOS
//      launched in the background has `phase == .idle` until reconcile says otherwise (ruling B-7).
//   2. THE CHOKEPOINT. The injected closure calls `startSession(…, source: .scheduled)` and
//      nothing else — never `startSessionWithoutShields`, which would run a real consequence with
//      no apps blocked.
//   3. THE PAID EXIT. `lastEarlyExit:` is passed at EVERY call site. The parameter is defaulted,
//      so a site that forgets it compiles in silence and turns ruling B-6 off for that path — a
//      member who has just paid to leave is put straight back inside the block (ruling B-10 (2)).
//
// Source pins, because `TitheApp` is a `struct App` with no seam this target can drive, and
// because the defect in every case is an ORDER or an ARGUMENT, not a value any double could
// observe. Comments are stripped first: a pin a doc comment can satisfy proves nothing.
//
// `EarlyExitLookup` is the one piece with real behaviour, and it is tested against a real
// in-memory `ModelContainer`, not source-scanned.

final class ScheduleWiringTests: XCTestCase {

    // MARK: - (a) The order, in all three blocks

    /// COLD LAUNCH. *** NAMED MUTANT (b3-ingest-after-sweep) — move the `ingest` call below the
    /// sweep's `Task`: dies here. ***
    func testColdLaunchAdoptsAfterReconcileAndReRegistrationAndBeforeTheSweep() throws {
        let onAppear = try Self.onAppearBlock()
        XCTAssertLessThan(try Self.offset(of: "sessionService.reconcile()", in: onAppear),
                          try Self.offset(of: "reRegisterAll(", in: onAppear),
                          "cold launch: schedules are re-registered only after the engine has reconciled")
        XCTAssertLessThan(try Self.offset(of: "reRegisterAll(", in: onAppear),
                          try Self.offset(of: "ingest(", in: onAppear),
                          "cold launch: every schedule is registered BEFORE any block is adopted (ruling B-10 (4))")
        XCTAssertLessThan(try Self.offset(of: "ingest(", in: onAppear),
                          try Self.offset(of: "sweep(", in: onAppear),
                          "cold launch: adoption runs before the orphan sweep, or the sweep tears down the shield that was about to become a session")
    }

    /// EVERY FOREGROUND. Same order, same reasons — and it is a separate block of the file, so a
    /// fix applied to one and not the other is exactly the defect this catches.
    func testEveryForegroundAdoptsAfterReconcileAndReRegistrationAndBeforeTheSweep() throws {
        let sceneActive = try Self.sceneActiveBlock()
        XCTAssertLessThan(try Self.offset(of: "sessionService.reconcile()", in: sceneActive),
                          try Self.offset(of: "reRegisterAll(", in: sceneActive),
                          "foreground: schedules are re-registered only after the engine has reconciled")
        XCTAssertLessThan(try Self.offset(of: "reRegisterAll(", in: sceneActive),
                          try Self.offset(of: "ingest(", in: sceneActive),
                          "foreground: every schedule is registered BEFORE any block is adopted (ruling B-10 (4))")
        XCTAssertLessThan(try Self.offset(of: "ingest(", in: sceneActive),
                          try Self.offset(of: "sweep(", in: sceneActive),
                          "foreground: adoption runs before the orphan sweep")
    }

    /// BACKGROUND REFRESH (rulings B-7 and B-13). Two separate facts, in one order.
    ///
    /// `scheduleNextRescan()` is FIRST and stays first. It only builds a `BGAppRefreshTaskRequest`
    /// and submits it — it starts nothing, reads nothing, and cannot be affected by anything below
    /// it — and the 15-minute chain has to survive a pass that iOS cuts short by expiration. A wake
    /// that never re-chains is a wake that never happens again.
    ///
    /// `reconcile()` is second, and everything that can ADOPT is below it (ruling B-7). The
    /// pre-existing defect that closes: a process iOS launched in the background has
    /// `phase == .idle` and has reconciled nothing, while a session may be persisted as running —
    /// and `canStartSession` gates on the phase. Without the reconcile this path can start a second
    /// session over a live first one, which was already true of the calendar rescan below it.
    ///
    /// *(Flipped 2026-09-18, fix round 1, ruling B-13. The first version of this pin asserted
    /// `ingest(` BEFORE `scheduleNextRescan()`, which forced the re-chain to third place for no
    /// benefit: B-7 only ever required reconcile before `ingest` and before `rescanIfEnabled`.)*
    ///
    /// *** NAMED MUTANTS (b3-bg-no-reconcile) — delete the reconcile;
    /// (b3f-chain-after-reconcile) — move the re-chain below it: both die here. ***
    func testTheBackgroundRefreshChainsItsNextWakeThenReconcilesBeforeAdoptingOrRescanning() throws {
        let bg = try Self.backgroundRefreshBlock()
        XCTAssertLessThan(try Self.offset(of: "scheduleNextRescan()", in: bg),
                          try Self.offset(of: "reconcile()", in: bg),
                          "background refresh: the next wake is chained before any work that a cut-short pass could lose")
        XCTAssertLessThan(try Self.offset(of: "reconcile()", in: bg),
                          try Self.offset(of: "ingest(", in: bg),
                          "background refresh: the engine must know its own state before a block can become a session with money attached")
        XCTAssertLessThan(try Self.offset(of: "ingest(", in: bg),
                          try Self.offset(of: "rescanIfEnabled()", in: bg),
                          "background refresh: adoption runs before the calendar's own start path, as it does on every other launch")
    }

    // MARK: - (b) The chokepoint

    /// The wiring itself. `startScheduledSession` defaults to REFUSING, so an app that never
    /// assigns it adopts nothing at all — and it is assigned in `init()`, not in `.onAppear`,
    /// because a process iOS launches in the BACKGROUND may never appear a scene (ruling B-8).
    ///
    /// *** NAMED MUTANTS (b3-unwired) — delete the assignment; (b3-wrong-source) — `.adHoc`:
    /// both die here. ***
    /// *(F7, this fix wave: was a fixed `prefix(400)` scan, which can go vacuous — a body that
    /// grows past 400 characters would silently stop being checked. Now a brace-matched slice to
    /// the closure's own end, whatever its length.)*
    func testTheAppWiresTheSessionEngineIntoAdoptionInsideInit() throws {
        let source = try Self.code("Tithe/TitheApp.swift")
        guard let range = source.range(of: ".startScheduledSession = {") else {
            return XCTFail("TitheApp never assigns startScheduledSession — the default refuses, so no block is ever adopted")
        }
        XCTAssertLessThan(source.distance(from: source.startIndex, to: range.lowerBound),
                          try Self.offset(of: "var body: some Scene", in: source),
                          "the assignment lives in init(): a background launch may never appear a scene, and .onAppear would leave the background path unwired")
        let body = try Self.closureBody(after: ".startScheduledSession = {", in: source)
        XCTAssertTrue(body.contains("startSession("),
                      "adoption runs through the engine's ONE public chokepoint")
        XCTAssertTrue(body.contains("source: .scheduled"),
                      "the session must be recorded as what it is — a scheduled block, not an ad-hoc start")
    }

    /// *** NAMED MUTANT (b3-shieldless-start) — `startSessionWithoutShields`: dies here. ***
    ///
    /// The shieldless entry point exists for tests and DEBUG seeds. Reached from here it would run
    /// a real clock against a real stake with not one app blocked — the exact defect build 27
    /// removed from the watch path (`TitheApp.swift`, `onStartRequest`'s own note).
    ///
    /// *(F7, this fix wave: same brace-matched slice as the test above, replacing its own
    /// `prefix(400)`.)*
    func testAdoptionNeverStartsASessionWithoutShields() throws {
        let source = try Self.code("Tithe/TitheApp.swift")
        XCTAssertFalse(try Self.closureBody(after: ".startScheduledSession = {", in: source).contains("startSessionWithoutShields"),
                       "a scheduled block carries the member's standing terms; it may never run without shields")
    }

    // MARK: - (c) The paid exit reaches every call site

    /// Ruling B-10 (2). `lastEarlyExit:` is DEFAULTED on `ingest`, so a call site that omits it
    /// compiles, runs, and silently turns ruling B-6 off for that path.
    ///
    /// *** NAMED MUTANT (b3-drops-early-exit) — drop the argument at ONE site: dies here. ***
    ///
    /// *(w2, this fix wave: each site's argument list is also checked for `try?` — a call site
    /// could carry `lastEarlyExit:` and still silently turn ruling B-6 off by spelling it
    /// `lastEarlyExit: try? EarlyExitLookup.mostRecent(…)`, which compiles, never throws, and folds
    /// an unreadable record into "never paid to leave" instead of skipping adoption for the pass.)*
    func testEveryAdoptionCallSitePassesTheMembersLastPaidExit() throws {
        let source = try Self.code("Tithe/TitheApp.swift")
        let calls = Self.argumentLists(of: "ingest(", in: source)
        XCTAssertEqual(calls.count, 3,
                       "three call sites and no more: cold launch, every foreground, background refresh")
        for (index, arguments) in calls.enumerated() {
            XCTAssertTrue(arguments.contains("lastEarlyExit:"),
                          "ingest call site #\(index + 1) forgot lastEarlyExit: — a member who just paid to leave is put straight back inside the block")
            XCTAssertFalse(arguments.contains("try?"),
                           "ingest call site #\(index + 1) uses try? on the early-exit read — that silently turns 'we could not read' into 'never paid to leave' and re-shields somebody who has")
        }
    }

    /// w3 (parked, whole-plan review; closed this fix wave). A `do { … } catch { … return nil … }`
    /// written INSIDE `EarlyExitLookup.mostRecent`'s own body would fold a read failure into the
    /// one answer that re-shields somebody who paid to leave — the same defect a `try?` is, spelled
    /// with a keyword the w2 pin above cannot see (that pin reads the three CALL SITES in
    /// `TitheApp`, not the lookup's own body). Sliced from the function's opening brace to its
    /// matching closing brace, brace-depth counted — not a fixed prefix (F7). The function needs no
    /// catch at all today, so the assertion is simply that none exists.
    func testEarlyExitLookupsBodyHasNoCatchThatReturnsNil() throws {
        let source = try Self.code("Tithe/TitheApp.swift")
        let body = try Self.closureBody(after: "}) throws -> Date? {", in: source)
        XCTAssertFalse(body.contains("catch"),
                       "mostRecent's own body catches nothing — every read propagates, and the three call sites' own do/catch is the only place a failure becomes 'adopt nothing this pass'")
    }

    // MARK: - (d) No second gate

    /// Ruling B-10 (3). `SessionService.canStartSession` is the ONE gate, and it is the only place
    /// that knows the whole truth (the phase, and the outstanding obligation). A second gate in
    /// `TitheApp` — reading `tithe.session.isActive`, or the phase — would be a copy that drifts,
    /// and the flag in particular is already known to lie: the Fitness earn-back lock holds shields
    /// with it false.
    ///
    /// *(Widened 2026-09-18, fix round 1, review Minor 2. The first version watched only the text
    /// BETWEEN `reRegisterAll(` and `ingest(` — a gate placed anywhere else in the block, including
    /// inside `ingest`'s own argument list, would have passed it. It now scans from the START of
    /// each block through the CLOSING PARENTHESIS of the `ingest(` call, which is the whole of the
    /// path a launch or a foreground walks before a session can begin. Both blocks pass this wider
    /// scan today, so nothing had to be scoped around: neither reads `.phase` or `sessionIsActive`
    /// above adoption. The scene-active block's one legitimate `.phase` read — the behaviour-audit
    /// prompt — sits BELOW `ingest` and is outside the window by position, not by exemption.)*
    func testTitheAppAddsNoGateOfItsOwnAnywhereAboveAdoption() throws {
        for (label, block) in [("cold launch", try Self.onAppearBlock()), ("foreground", try Self.sceneActiveBlock())] {
            let above = try Self.prefixThroughCall(of: "ingest(", in: block)
            XCTAssertFalse(above.contains("sessionIsActive"),
                           "\(label): the engine's gate is the only gate — the isActive flag misses the Fitness earn-back lock")
            XCTAssertFalse(above.contains(".phase"),
                           "\(label): no phase read stands above adoption; canStartSession asks that question once, for everyone")
        }
    }

    // MARK: - (e) `EarlyExitLookup`, behaviourally

    private func makeContext() throws -> ModelContext {
        let container = try ModelContainer(for: Schema(versionedSchema: SchemaV4.self),
                                           configurations: [ModelConfiguration(isStoredInMemoryOnly: true)])
        return ModelContext(container)
    }

    private func insertSession(_ context: ModelContext, outcome: SessionOutcome, endedAt: Date) {
        context.insert(SchemaV4.FocusSession(
            startedAt: endedAt.addingTimeInterval(-600), endedAt: endedAt,
            durationSeconds: 600, targetDurationSeconds: 1800,
            selectedAppNames: [], outcome: outcome.rawValue))
    }

    private let noon = Date(timeIntervalSince1970: 1_789_000_000)

    /// A canonical App Group record, built in memory. Every test in this section injects one —
    /// including the tests that only care about the mirror, which pass an EMPTY canonical source
    /// (ruling B-2: a test never reads the shared App Group, and the real default would).
    private func canonical(_ pairs: [(SessionOutcome, Date)]) -> () -> [FocusSession] {
        { pairs.map { outcome, endedAt in
            FocusSession(id: UUID(), startedAt: endedAt.addingTimeInterval(-600), endedAt: endedAt,
                         durationSeconds: 600, targetDurationSeconds: 1800,
                         selectedAppNames: [], outcome: outcome)
        } }
    }
    private var noCanonical: () -> [FocusSession] { { [] } }

    /// No history at all is NOT an error, and it is not an early exit: `nil` means "the member has
    /// never paid to leave", and adoption proceeds.
    @MainActor
    func testAMemberWithNoHistoryHasNoLastPaidExit() throws {
        XCTAssertNil(try EarlyExitLookup.mostRecent(in: try makeContext(), canonicalSessions: noCanonical))
    }

    /// *** NAMED MUTANT (b3-early-exit-includes-completed) — the predicate matches any outcome:
    /// dies here. ***
    ///
    /// A completed session is the opposite of a paid exit. Counting one would spend a block the
    /// member never left — they would open Tithe inside their own scheduled time and find it idle.
    @MainActor
    func testACompletedSessionIsNotAPaidExit() throws {
        let context = try makeContext()
        insertSession(context, outcome: .completed, endedAt: noon)
        insertSession(context, outcome: .completed, endedAt: noon.addingTimeInterval(3600))
        XCTAssertNil(try EarlyExitLookup.mostRecent(in: context, canonicalSessions: noCanonical),
                     "only outcome == earlyExit is a paid exit")
    }

    /// An interrupted session is not a paid exit either — nothing was charged.
    @MainActor
    func testAnInterruptedSessionIsNotAPaidExit() throws {
        let context = try makeContext()
        insertSession(context, outcome: .interrupted, endedAt: noon)
        XCTAssertNil(try EarlyExitLookup.mostRecent(in: context, canonicalSessions: noCanonical))
    }

    /// The MOST RECENT one, by `endedAt` — the question ruling B-6 asks is "did the member pay to
    /// leave inside this block", and only the latest exit can be inside a block running now.
    @MainActor
    func testTheLastPaidExitIsTheMostRecentOne() throws {
        let context = try makeContext()
        let later = noon.addingTimeInterval(7200)
        insertSession(context, outcome: .earlyExit, endedAt: noon)
        insertSession(context, outcome: .earlyExit, endedAt: later)
        insertSession(context, outcome: .completed, endedAt: later.addingTimeInterval(3600))
        XCTAssertEqual(try EarlyExitLookup.mostRecent(in: context, canonicalSessions: noCanonical), later,
                       "sorted by endedAt descending, limit 1 — an older exit must never mask a newer one")
    }

    // MARK: - (f) The CANONICAL record (ruling B-12, fix round 1)
    //
    // `SchemaV4.FocusSession` is a MIRROR. The canonical session record is the App Group
    // `SessionStore` (`TitheApp`'s own dual-write comment says so: "App Group (canonical)"), and
    // the mirror is written by that dual-write, on a terminal phase, from `store.sessions.last`.
    //
    // Which leaves a hole the mirror alone cannot see. On the Fitness EARN-BACK path the early-exit
    // row is recorded to the canonical store at choose-time (`SessionService.swift:1311-1314`) and
    // the phase then HOLDS at `.fitnessConsequenceActive` — not terminal — for the length of the
    // earn-back window. If iOS terminates the app during that window, which is routine, the next
    // launch reconciles, auto-completes, and mirrors a NEW `.completed` row; the early exit is
    // never mirrored at all. A mirror-only lookup then answers "this member has never paid to
    // leave" about somebody who paid half an hour ago, and the block they left is adopted again.

    /// THE HOLE ITSELF. *** NAMED MUTANT (b3f-mirror-only) — read the mirror only: dies here. ***
    @MainActor
    func testAPaidExitTheMirrorNeverReceivedIsStillFound() throws {
        let paid = noon.addingTimeInterval(1800)
        XCTAssertEqual(try EarlyExitLookup.mostRecent(in: try makeContext(),
                                                      canonicalSessions: canonical([(.earlyExit, paid)])),
                       paid,
                       "the canonical App Group record is the one the member's money went through; an unmirrored exit still counts")
    }

    /// Both sources readable: the LATER date wins, whichever side it came from. Neither source is
    /// authoritative over the other — each can be missing a record the other has.
    @MainActor
    func testTheLaterOfTheMirrorAndTheCanonicalRecordWins() throws {
        let earlier = noon, later = noon.addingTimeInterval(3600)

        let mirrorIsLater = try makeContext()
        insertSession(mirrorIsLater, outcome: .earlyExit, endedAt: later)
        XCTAssertEqual(try EarlyExitLookup.mostRecent(in: mirrorIsLater,
                                                      canonicalSessions: canonical([(.earlyExit, earlier)])),
                       later, "the mirror held the newer exit")

        let canonicalIsLater = try makeContext()
        insertSession(canonicalIsLater, outcome: .earlyExit, endedAt: earlier)
        XCTAssertEqual(try EarlyExitLookup.mostRecent(in: canonicalIsLater,
                                                      canonicalSessions: canonical([(.earlyExit, later)])),
                       later, "the canonical store held the newer exit")
    }

    /// The canonical source is filtered by outcome exactly as the mirror is — a completed or
    /// interrupted session there is not a paid exit either, and must not mask the mirror's answer.
    @MainActor
    func testACanonicalRecordWithNoPaidExitFallsBackToTheMirror() throws {
        let context = try makeContext()
        insertSession(context, outcome: .earlyExit, endedAt: noon)
        XCTAssertEqual(try EarlyExitLookup.mostRecent(
            in: context,
            canonicalSessions: canonical([(.completed, noon.addingTimeInterval(7200)),
                                          (.interrupted, noon.addingTimeInterval(9000))])),
                       noon,
                       "a later COMPLETION in the canonical store is not a paid exit and must not answer this question")
    }

    /// Ruling B-9 survives B-12 unchanged: an unreadable MIRROR is still "we do not know", and
    /// unknown must not start a consequenced session — even when the canonical source read fine.
    ///
    /// SOURCE-PINNED, and the reason is a measured fact rather than a preference. The obvious
    /// behavioural test is a `ModelContext` whose container's schema omits `FocusSession`; that was
    /// written first and it FAILED, because SwiftData returns an EMPTY result for an unknown entity
    /// instead of throwing (`task-3-logs/fix1-red.log`, `XCTAssertThrowsError failed: did not throw
    /// an error`). Nothing else reachable from this target makes an in-memory fetch fail on demand.
    /// So what is pinned is the structure that carries the error: the mirror is fetched with a
    /// propagating `try`, BEFORE the canonical read, and the body swallows nothing. That is exactly
    /// the property a `try?` here would destroy, silently and permanently.
    ///
    /// *** NAMED MUTANT (b3f-swallows-mirror-error) — `try?` on the mirror fetch: dies here. ***
    func testAnUnreadableMirrorIsNotSwallowedByTheCanonicalMerge() throws {
        let source = try Self.code("Tithe/TitheApp.swift")
        XCTAssertTrue(source.contains("canonicalSessions: () throws -> [FocusSession]"),
                      "the injected canonical source can now fail too (ruling B-16, this fix wave) — mostRecent still THROWS: a read failure is never folded into nil")
        let mirrorRead = try Self.slice(source, from: "static func mostRecent(",
                                        to: ".filter { $0.outcome == .earlyExit }")
        XCTAssertTrue(mirrorRead.contains("try context.fetch("),
                      "the mirror is fetched with a propagating try, above the canonical read")
        XCTAssertFalse(mirrorRead.contains("try?"),
                       "a try? here turns 'we could not read' into 'the member never paid to leave' — the one answer that re-shields somebody who did")
    }

    // MARK: - (g) An unreadable CANONICAL source throws too (parked w1, this fix wave)
    //
    // `SessionStore.load()` returns `[]` on a decode failure, behind a PRIVATE flag this file may
    // not read (Global Constraints: `SessionStore.swift` is not edited). An unreadable canonical
    // record was therefore indistinguishable from "never paid to leave" — the one answer that
    // re-shields somebody who did. The injected closure now THROWS, and the default implementation
    // throws when the App Group's raw blob is present and non-empty but decoded to nothing.

    /// The seam itself: whatever the injected closure does, `mostRecent` propagates it.
    @MainActor
    func testAThrowingCanonicalSourceMakesMostRecentThrow() throws {
        struct Boom: Error {}
        XCTAssertThrowsError(try EarlyExitLookup.mostRecent(in: try makeContext(), canonicalSessions: { throw Boom() }))
    }

    /// The default closure's rule, pure and testable without the real App Group (ruling B-2): a
    /// blob that is there and has bytes, but decoded to zero sessions, is the one shape
    /// `SessionStore.load()`'s silent fallback cannot be told apart from "no history yet" without
    /// this check. Does NOT catch a blob that decodes PARTIALLY (some sessions, not all) — recorded
    /// as a known gap, not fixed here.
    func testCanonicalReadIsSuspectOnlyWhenABlobExistsHasBytesAndDecodedToNothing() {
        XCTAssertTrue(EarlyExitLookup.canonicalReadIsSuspect(blob: Data([1, 2, 3]), decodedCount: 0),
                      "bytes are there; nothing came out of them — the shape a decode failure leaves")
        XCTAssertFalse(EarlyExitLookup.canonicalReadIsSuspect(blob: Data([1, 2, 3]), decodedCount: 2),
                       "bytes are there and decoded fine")
        XCTAssertFalse(EarlyExitLookup.canonicalReadIsSuspect(blob: nil, decodedCount: 0),
                       "no blob at all is the ordinary first-launch case, not a failure")
        XCTAssertFalse(EarlyExitLookup.canonicalReadIsSuspect(blob: Data(), decodedCount: 0),
                       "zero-length data decodes to nothing legitimately; it is not a failure signature")
    }

    // MARK: - Source scanning

    /// The three blocks, sliced by anchors that cannot be confused with each other. `TitheApp` has
    /// three `.onAppear` modifiers and two `reconcile()` call sites, so a pin that read the whole
    /// file would pass on the wrong one.
    private static func onAppearBlock() throws -> String {
        try slice(code("Tithe/TitheApp.swift"), from: "await subscriptionService.setup()", to: ".alert(")
    }
    private static func sceneActiveBlock() throws -> String {
        try slice(code("Tithe/TitheApp.swift"), from: "if newPhase == .active {", to: "if newPhase == .background {")
    }
    private static func backgroundRefreshBlock() throws -> String {
        try slice(code("Tithe/TitheApp.swift"), from: "task.expirationHandler = { completeOnce(false) }", to: "private var bootIsReady")
    }

    /// Every argument list of a call to `needle`, by BALANCED parentheses — `contains("lastEarlyExit:")`
    /// over the whole file would be satisfied by one call site carrying it for all three.
    private static func argumentLists(of needle: String, in source: String) -> [String] {
        var out: [String] = []
        var search = source.startIndex..<source.endIndex
        while let found = source.range(of: needle, range: search) {
            var depth = 1
            var index = found.upperBound
            while index < source.endIndex, depth > 0 {
                if source[index] == "(" { depth += 1 }
                if source[index] == ")" { depth -= 1 }
                if depth > 0 { index = source.index(after: index) }
            }
            out.append(String(source[found.upperBound..<index]))
            search = found.upperBound..<source.endIndex
        }
        return out
    }

    /// The body of a brace block, from just after `needle`'s own trailing `{` to its MATCHING
    /// closing `}` — brace-depth counted, not a fixed-length guess that can run past the block's
    /// end into unrelated code, or (F7) go vacuous if the body outgrows a fixed prefix. `needle`
    /// must itself end in the opening `{` whose body is wanted.
    private static func closureBody(after needle: String, in source: String) throws -> String {
        guard let found = source.range(of: needle) else { throw fault("not in source: \(needle)") }
        var depth = 1
        var index = found.upperBound
        while index < source.endIndex, depth > 0 {
            if source[index] == "{" { depth += 1 }
            if source[index] == "}" { depth -= 1 }
            if depth > 0 { index = source.index(after: index) }
        }
        return String(source[found.upperBound..<index])
    }

    /// The block from its START through the CLOSING parenthesis of the first call to `needle` —
    /// everything the process runs before adoption can begin, argument list included.
    private static func prefixThroughCall(of needle: String, in block: String) throws -> String {
        guard let found = block.range(of: needle) else { throw fault("not in this block: \(needle)") }
        var depth = 1
        var index = found.upperBound
        while index < block.endIndex, depth > 0 {
            if block[index] == "(" { depth += 1 }
            if block[index] == ")" { depth -= 1 }
            index = block.index(after: index)
        }
        return String(block[block.startIndex..<index])
    }

    /// Deliberately a local copy of the same helpers `ScheduleIngestTests` and `ShieldWayOutTests`
    /// carry, rather than a widening of either file's `private`.
    private static func code(_ relativePath: String, from filePath: String = #filePath) throws -> String {
        var directory = URL(fileURLWithPath: filePath).deletingLastPathComponent()
        while directory.path != "/" {
            if FileManager.default.fileExists(atPath: directory.appendingPathComponent("Tithe.xcodeproj").path) {
                let raw = try String(contentsOf: directory.appendingPathComponent(relativePath), encoding: .utf8)
                return raw.split(separator: "\n", omittingEmptySubsequences: false)
                    .map { line -> Substring in
                        if let range = line.range(of: "//") { return line[line.startIndex..<range.lowerBound] }
                        return line
                    }
                    .joined(separator: "\n")
            }
            directory = directory.deletingLastPathComponent()
        }
        throw fault("repo root not found")
    }

    private static func slice(_ source: String, from: String, to: String) throws -> String {
        guard let start = source.range(of: from) else { throw fault("block start not found: \(from)") }
        guard let end = source.range(of: to, range: start.upperBound..<source.endIndex) else {
            throw fault("block end not found after the start: \(to)")
        }
        return String(source[start.upperBound..<end.lowerBound])
    }

    private static func offset(of needle: String, in block: String) throws -> Int {
        guard let found = block.range(of: needle) else { throw fault("not in this block: \(needle)") }
        return block.distance(from: block.startIndex, to: found.lowerBound)
    }

    private static func fault(_ message: String) -> NSError {
        NSError(domain: "ScheduleWiringTests", code: 1, userInfo: [NSLocalizedDescriptionKey: message])
    }
}
