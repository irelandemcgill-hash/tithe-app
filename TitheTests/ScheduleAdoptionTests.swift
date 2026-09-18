import XCTest
import FamilyControls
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
