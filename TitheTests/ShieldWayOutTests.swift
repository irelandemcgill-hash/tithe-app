import XCTest
import DeviceActivity
@testable import Tithe

// MARK: - ShieldWayOutTests
//
// Shield way out (F-26), Task 1: the three PURE policies every later task calls — who owns a
// shield, whether a weekly interval contains a moment, and whether a shield that is up is an
// orphan. Origin, on hardware: the founder's Messages app was shielded with nothing in Tithe to
// explain or end it, and the only remedy left was deleting the app.
//
// The plan's standing rule for everything pinned here is BIAS TO KEEP: wrongly clearing a live
// shield breaks the product's one promise, so every uncertainty resolves to `.keep`.

// MARK: - MockShieldStore
//
// The test double for the `ShieldStore` seam. File-scope, like `MockDeviceActivityCenter` in
// `ScheduleServiceTests.swift`, so Task 3's tests can reach it without a second file (the
// project has no file-system-synchronized groups; a new test file is four pbxproj edits).
final class MockShieldStore: ShieldStore {
    var shieldsUp = true
    private(set) var clears = 0
    func clearAll() { clears += 1; shieldsUp = false }
}

final class ShieldWayOutTests: XCTestCase {
    private var cal: Calendar = { var c = Calendar(identifier: .gregorian); c.timeZone = TimeZone(identifier: "America/New_York")!; return c }()
    private func date(_ s: String) -> Date { let f = ISO8601DateFormatter(); f.timeZone = cal.timeZone; return f.date(from: s)! }

    // MARK: - App Group hygiene (ruling R-SH3)
    //
    // `AppGroup.defaults` is ONE suite shared by the whole suite of tests. Every key these tests
    // write is saved before the test, removed after it, and restored to whatever it held.

    private static let volatileKeys = [
        AppGroup.Keys.shieldOwnerActivity,
        AppGroup.Keys.sessionIsActive,
        AppGroup.Keys.blockingConfirmed,
        "tithe.shield.lastForeignClear",
    ]
    private var saved: [String: Any] = [:]

    override func setUp() {
        super.setUp()
        let defaults = AppGroup.defaults
        saved = Self.volatileKeys.reduce(into: [:]) { out, key in
            if let value = defaults.object(forKey: key) { out[key] = value }
        }
        Self.volatileKeys.forEach { defaults.removeObject(forKey: $0) }
    }

    override func tearDown() {
        let defaults = AppGroup.defaults
        Self.volatileKeys.forEach { defaults.removeObject(forKey: $0) }
        saved.forEach { defaults.set($0.value, forKey: $0.key) }
        saved = [:]
        defaults.dictionaryRepresentation().keys
            .filter { $0.hasPrefix(AppGroup.Keys.schedulePrefix) }
            .forEach { defaults.removeObject(forKey: $0) }
        super.tearDown()
    }

    /// A weekly row, built the way `ScheduleServiceTests` builds one (no `ModelContainer`:
    /// `SchemaV4.FocusSchedule`'s memberwise init needs none).
    private func makeSchedule(dayOfWeek: Int = 6, start: (Int, Int) = (13, 0), end: (Int, Int) = (14, 30)) -> SchemaV4.FocusSchedule {
        let c = Calendar.current
        return SchemaV4.FocusSchedule(
            dayOfWeek: dayOfWeek,
            startTime: c.date(from: DateComponents(hour: start.0, minute: start.1))!,
            endTime: c.date(from: DateComponents(hour: end.0, minute: end.1))!
        )
    }

    // 2026-09-18 is a Friday: Calendar weekday 6.
    func testAScheduleIntervalContainsOnlyItsOwnWeekdayAndMinutes() {
        let block = ScheduleInterval(weekday: 6, startMinutes: 13 * 60, endMinutes: 14 * 60)
        XCTAssertTrue(block.contains(date("2026-09-18T13:00:00-04:00"), calendar: cal))
        XCTAssertTrue(block.contains(date("2026-09-18T13:59:00-04:00"), calendar: cal))
        XCTAssertFalse(block.contains(date("2026-09-18T14:00:00-04:00"), calendar: cal), "the end minute is outside")
        XCTAssertFalse(block.contains(date("2026-09-18T12:59:00-04:00"), calendar: cal))
        XCTAssertFalse(block.contains(date("2026-09-19T13:30:00-04:00"), calendar: cal), "Saturday is not Friday")
    }

    func testAScheduleIntervalNamesItsEnd() {
        let block = ScheduleInterval(weekday: 6, startMinutes: 13 * 60, endMinutes: 14 * 60)
        XCTAssertEqual(block.endDate(onOrAfter: date("2026-09-18T13:20:00-04:00"), calendar: cal), date("2026-09-18T14:00:00-04:00"))
    }

    /// The DST fall-back repeated hour (ruling R-SH5 c). On 2026-11-01 America/New_York runs
    /// 01:00–01:59 twice; `Calendar.date(bySettingHour:…)` resolves a repeated time to the FIRST
    /// occurrence, so a 01:00–01:45 block asked for its end during the SECOND 01:30 was handed a
    /// 01:45 that had already passed. A caller scheduling "lift at the end" on that would fire
    /// immediately, an hour early — so the end is clamped to never precede the moment asked about.
    func testAScheduleIntervalsEndIsNeverBeforeTheMomentItIsAskedAbout() {
        // 2026-11-01 is a Sunday: Calendar weekday 1.
        let block = ScheduleInterval(weekday: 1, startMinutes: 60, endMinutes: 105)
        let secondHalfPast = date("2026-11-01T01:30:00-05:00")   // EST — the repeat
        let end = block.endDate(onOrAfter: secondHalfPast, calendar: cal)
        XCTAssertNotNil(end, "01:30 is inside a 01:00–01:45 block whichever pass through the hour it is")
        XCTAssertGreaterThanOrEqual(end ?? .distantPast, secondHalfPast,
                                    "an end in the past is not an end; the repeated hour must not hand back 01:45 EDT")
    }

    /// The arbitration's two prefixes are MIRRORS of constants that live elsewhere (ruling
    /// R-SH5 b) — it restates them because the file compiles into the extensions, where
    /// `CalendarService` is unreachable. A drift makes every owner classify as session-owned.
    func testTheArbitrationsPrefixesAreTheAppsOwnConstants() {
        XCTAssertEqual(ShieldIntervalArbitration.schedulePrefix, AppGroup.Keys.schedulePrefix)
        XCTAssertEqual(ShieldIntervalArbitration.calendarPrefix, CalendarService.startActivityPrefix)
    }

    func testUnregisteringLiftsOnlyAShieldThatScheduleOwns() {
        let mine = "tithe.schedule.AAAA"
        XCTAssertTrue(ShieldIntervalArbitration.unregisterClears(ownerActivity: mine, unregisteringActivity: mine))
        XCTAssertFalse(ShieldIntervalArbitration.unregisterClears(ownerActivity: "tithe.focus.session", unregisteringActivity: mine),
                       "a running session's shield is never lifted by deleting a schedule")
        XCTAssertFalse(ShieldIntervalArbitration.unregisterClears(ownerActivity: "tithe.schedule.BBBB", unregisteringActivity: mine))
        XCTAssertFalse(ShieldIntervalArbitration.unregisterClears(ownerActivity: nil, unregisteringActivity: mine),
                       "no owner is the sweep's case, not unregister's")
    }

    func testTheOrphanVerdictIsBiasedToKeep() {
        typealias P = ShieldOrphanPolicy
        func v(up: Bool = true, holds: Bool = false, flag: Bool = false, owner: String? = nil, inInterval: Bool = false, cal: Bool = false) -> P.Verdict {
            P.verdict(shieldsUp: up, phaseHoldsShields: holds, sessionIsActiveFlag: flag, ownerActivity: owner,
                      ownerScheduleInInterval: inInterval, calendarEventInProgress: cal)
        }
        XCTAssertEqual(v(up: false), .keep)
        XCTAssertEqual(v(holds: true), .keep, "a live phase always keeps")
        XCTAssertEqual(v(flag: true), .keep, "the engine's own flag always keeps")
        XCTAssertEqual(v(owner: "tithe.schedule.A", inInterval: true), .keep)
        XCTAssertEqual(v(owner: "tithe.calendar.session.1.E", cal: true), .keep)
        if case .clear = v(owner: "tithe.schedule.A", inInterval: false) {} else { XCTFail("a schedule outside its interval is an orphan") }
        if case .clear = v(owner: "tithe.calendar.session.1.E", cal: false) {} else { XCTFail() }
        if case .clear = v(owner: nil) {} else { XCTFail("shields up, nobody owns them, nothing is running") }
        if case .clear = v(owner: "tithe.focus.session") {} else { XCTFail("a session-owned shield with no live session") }
    }

    // MARK: - The phase table
    //
    // One row per `SessionPhase` case, constructed with a representative associated value. The
    // policy's own switch is exhaustive with no `default:`, so a NEW phase fails to compile
    // there; this table is the other half — it pins what each EXISTING phase decided, and the
    // file:line that justifies it. (`SessionPhase.shieldsUp`, `SessionPhase.swift:140-149`,
    // reaches the same 12 answers today; the policy states them independently on purpose,
    // because a change to the session engine's own property must not silently change what the
    // orphan sweep is willing to clear.)
    func testEveryPhaseDecidesWhetherShieldsAreLegitimatelyUp() {
        let end = Date().addingTimeInterval(600)

        // Shields legitimately up.
        XCTAssertTrue(ShieldOrphanPolicy.phaseHoldsShields(.active(scheduledEnd: end)),
                      "a running session (SessionPhase.swift:17; SessionService.swift:253-255 refuses a new start)")
        XCTAssertTrue(ShieldOrphanPolicy.phaseHoldsShields(.earlyExitUnlock),
                      "commitUnlock — shields stay up while the member looks at the door (SessionPhase.swift:19-25)")
        XCTAssertTrue(ShieldOrphanPolicy.phaseHoldsShields(.earlyExitPending),
                      "confirmEarlyExit() does not clear on entry (SessionPhase.swift:113-119)")
        XCTAssertTrue(ShieldOrphanPolicy.phaseHoldsShields(.earlyExitConfirm),
                      "confirmTitheAndExit() clears only on the way OUT (SessionPhase.swift:113-119)")
        XCTAssertTrue(ShieldOrphanPolicy.phaseHoldsShields(.fitnessConsequenceActive(scheduledEnd: end)),
                      "the earn-back lock (SessionPhase.swift:48-50; SessionService.swift:1455)")

        // Shields already down, or never raised.
        XCTAssertFalse(ShieldOrphanPolicy.phaseHoldsShields(.idle),
                       "no session (SessionService.swift:250-252 lets a new one start)")
        XCTAssertFalse(ShieldOrphanPolicy.phaseHoldsShields(.setup),
                       "configuring, not started (SessionService.swift:241, :250-252)")
        XCTAssertFalse(ShieldOrphanPolicy.phaseHoldsShields(.earlyExit),
                       "clearShields() precedes phase = .earlyExit (SessionService.swift:601, :635)")
        XCTAssertFalse(ShieldOrphanPolicy.phaseHoldsShields(.fitnessExitDecision),
                       "clearShields() precedes phase = .fitnessExitDecision (SessionService.swift:524, :544)")
        XCTAssertFalse(ShieldOrphanPolicy.phaseHoldsShields(.completed),
                       "completeNaturally() clears first (SessionService.swift:1534, :1571)")
        XCTAssertFalse(ShieldOrphanPolicy.phaseHoldsShields(.fitnessConsequenceCompleted),
                       "shields already cleared by FitnessConsequenceService (SessionService.swift:1458-1463)")
        XCTAssertFalse(ShieldOrphanPolicy.phaseHoldsShields(.fitnessConsequenceExpired),
                       "shields cleared by intervalDidEnd (SessionService.swift:1466-1471)")
    }

    /// The other half of the phase table (ruling R-SH5 a): the policy's twelve answers and
    /// `SessionPhase.shieldsUp`'s twelve answers AGREE, today, case for case.
    ///
    /// The duplicate is deliberate, and the reason is not that `shieldsUp` gates anything: it has
    /// ZERO production callers (the Live Activity seam gates on `carriesLiveActivity`,
    /// `SessionService.swift:1869`). It is that the sweep's teardown decision — the most
    /// dangerous act in this plan — must not hang on a property nothing in production depends on
    /// and nothing would therefore notice changing. This assertion is what makes any future
    /// divergence a decision someone has to take, rather than a silent drift.
    func testThePolicyAndTheEnginesOwnPropertyStillAgreeOnEveryPhase() {
        let end = Date().addingTimeInterval(600)
        let every: [SessionPhase] = [
            .active(scheduledEnd: end), .earlyExitUnlock, .earlyExitPending, .earlyExitConfirm,
            .fitnessConsequenceActive(scheduledEnd: end),
            .idle, .setup, .earlyExit, .fitnessExitDecision, .completed,
            .fitnessConsequenceCompleted, .fitnessConsequenceExpired,
        ]
        XCTAssertEqual(every.count, 12, "the same twelve cases the table above pins, one by one")
        for phase in every {
            XCTAssertEqual(ShieldOrphanPolicy.phaseHoldsShields(phase), phase.shieldsUp,
                           "\(phase) — the sweep and the session engine disagree about whether shields are legitimately up")
        }
    }

    // MARK: - Unregistering a schedule (F-26, the stranded shield)
    //
    // `stopMonitoring` delivers no `intervalDidEnd`, so before this task NOTHING ever lifted a
    // shield a schedule had raised: the member's one intuitive fix — turn the schedule off —
    // left Messages closed with no way back but deleting the app.

    func testDisablingTheOwningScheduleLiftsItsShield() {
        let store = MockShieldStore()
        let service = ScheduleService(center: MockDeviceActivityCenter(), shieldStore: store)
        service.liveSessionHoldsShields = { false }   // the default now KEEPS; say so explicitly
        let schedule = makeSchedule()
        AppGroup.defaults.set("\(AppGroup.Keys.schedulePrefix)\(schedule.id.uuidString)",
                              forKey: AppGroup.Keys.shieldOwnerActivity)
        AppGroup.defaults.set(true, forKey: AppGroup.Keys.blockingConfirmed)   // seeded, so `false` is a WRITE

        service.unregister(schedule)

        XCTAssertEqual(store.clears, 1, "the schedule that owned the shield is the one being removed")
        XCTAssertNil(AppGroup.defaults.string(forKey: AppGroup.Keys.shieldOwnerActivity),
                     "the owner key outliving the shield would make the next sweep read a stranded owner")
        XCTAssertNotNil(AppGroup.defaults.string(forKey: "tithe.shield.lastForeignClear"),
                        "every clear leaves a breadcrumb (plan Global Constraints)")
        XCTAssertEqual(AppGroup.defaults.object(forKey: AppGroup.Keys.blockingConfirmed) as? Bool, false,
                       "written false, not merely absent — `bool(forKey:)` reads an absent key as false and would pass on a no-op")
    }

    /// The name is earned by the FIRST case below (ruling R-SH6). A session can be running on a
    /// shield the SCHEDULE owns: `canStartSession` gates on phase and obligation, not on who owns
    /// the store, and `ShieldEnforcementService.applyShields` (`:45-49`) never rewrites
    /// `tithe.shield.ownerActivity` — the extension's `intervalDidStart` would, but a short
    /// session registers no interval at all (`ShieldEnforcementService.swift:57-64`). So a member
    /// who starts a session inside a schedule's hours and then turns that schedule off from
    /// Settings was, before this fix, unshielded mid-session with the clock and the consequence
    /// still running.
    func testDisablingAScheduleNeverTouchesARunningSessionsShield() {
        let store = MockShieldStore()
        let service = ScheduleService(center: MockDeviceActivityCenter(), shieldStore: store)
        service.liveSessionHoldsShields = { false }   // the phase says nothing; the FLAG must be enough
        let schedule = makeSchedule()
        let mine = "\(AppGroup.Keys.schedulePrefix)\(schedule.id.uuidString)"

        // (a) THE CRITICAL: this schedule really does own the shield, and a session is running on it.
        AppGroup.defaults.set(mine, forKey: AppGroup.Keys.shieldOwnerActivity)
        AppGroup.defaults.set(true, forKey: AppGroup.Keys.sessionIsActive)
        service.unregister(schedule)
        XCTAssertEqual(store.clears, 0, "ownership is not enough: a live session's shield is never lifted by editing a schedule")
        XCTAssertEqual(AppGroup.defaults.string(forKey: AppGroup.Keys.shieldOwnerActivity), mine,
                       "and the owner key stays, so the session's own teardown still knows what to clear")
        XCTAssertNil(AppGroup.defaults.string(forKey: "tithe.shield.lastForeignClear"))

        // (b) A shield the monitor extension raised for a real session.
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.sessionIsActive)
        AppGroup.defaults.set("tithe.focus.session", forKey: AppGroup.Keys.shieldOwnerActivity)
        service.unregister(schedule)
        XCTAssertEqual(store.clears, 0)
        XCTAssertEqual(AppGroup.defaults.string(forKey: AppGroup.Keys.shieldOwnerActivity), "tithe.focus.session")

        // (c) And a session the APP applied: `applyShields` writes no owner at all, so there is
        // nobody to compare against. `unregisterClears` refusing a missing owner is what protects
        // it here; the sweep, which can also see the phase, is that case's home.
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.shieldOwnerActivity)
        AppGroup.defaults.set(true, forKey: AppGroup.Keys.sessionIsActive)
        service.unregister(schedule)
        XCTAssertEqual(store.clears, 0, "no owner is not this predicate's case, and a session is running")
        XCTAssertNil(AppGroup.defaults.string(forKey: "tithe.shield.lastForeignClear"),
                     "nothing was cleared, so nothing is recorded as cleared")
    }

    /// The flag alone is NOT enough, which is why the phase question exists. The Fitness
    /// earn-back lock holds shields with `tithe.session.isActive` FALSE: the wellbeing early exit
    /// sets the flag false (`SessionService.swift:525`) and the earn-back choice then reapplies
    /// shields (`:1431`) for `.fitnessConsequenceActive`. `ScheduleService` cannot see a phase, so
    /// it asks one injected question instead.
    func testTheFitnessEarnBackLockKeepsItsShieldThoughTheFlagIsFalse() {
        let store = MockShieldStore()
        let service = ScheduleService(center: MockDeviceActivityCenter(), shieldStore: store)
        service.liveSessionHoldsShields = { true }
        let schedule = makeSchedule()
        AppGroup.defaults.set("\(AppGroup.Keys.schedulePrefix)\(schedule.id.uuidString)",
                              forKey: AppGroup.Keys.shieldOwnerActivity)
        // The flag is false — deliberately not set.

        service.unregister(schedule)

        XCTAssertEqual(store.clears, 0, "a phase that legitimately holds shields keeps them, flag or no flag")
        XCTAssertNil(AppGroup.defaults.string(forKey: "tithe.shield.lastForeignClear"))
    }

    /// Unwired means KEEP. The closure defaults to `{ true }` — "a live session holds shields" —
    /// so a `ScheduleService` nobody has wired to a `SessionService` never lifts anything. Bias to
    /// keep is the plan's standing rule, and a default of `{ false }` would make every unwired
    /// construction (a preview, a test, a future call site someone adds) a shield-clearing one.
    func testAScheduleServiceNobodyWiredNeverLifts() {
        let store = MockShieldStore()
        let service = ScheduleService(center: MockDeviceActivityCenter(), shieldStore: store)
        let schedule = makeSchedule()
        AppGroup.defaults.set("\(AppGroup.Keys.schedulePrefix)\(schedule.id.uuidString)",
                              forKey: AppGroup.Keys.shieldOwnerActivity)

        service.unregister(schedule)

        XCTAssertEqual(store.clears, 0, "the default answer is 'a session holds them', so nothing is lifted")
        XCTAssertNil(AppGroup.defaults.string(forKey: "tithe.shield.lastForeignClear"))
    }

    /// And the wiring itself, source-scanned: the default keeps, so an app that never assigns the
    /// closure ships a fix that can never fire. `TitheApp` is a `View` with no reachable seam from
    /// this target, so this is the same source pin the extension prefixes use.
    func testTheAppWiresTheLiveSessionQuestionIntoScheduleService() throws {
        let source = try Self.code("Tithe/TitheApp.swift")
        let assignment = "scheduleService.liveSessionHoldsShields = {"
        guard let range = source.range(of: assignment) else {
            return XCTFail("TitheApp never assigns liveSessionHoldsShields — the default keeps, so the lift never fires")
        }
        let body = source[range.upperBound...].prefix(400)
        XCTAssertTrue(body.contains("ShieldOrphanPolicy.phaseHoldsShields("),
                      "the assignment must answer from the session PHASE — the flag alone misses the Fitness earn-back lock")
    }

    /// `register` writes the interval the shield extension and Home later read (Task 3's
    /// `ownerScheduleInInterval`, Task 4's end time). Same prefix scheme the extension already
    /// reads `.appsData` by, so one spelling serves all of them.
    func testRegisterWritesTheIntervalTheShieldAndHomeRead() {
        let service = ScheduleService(center: MockDeviceActivityCenter(), shieldStore: MockShieldStore())
        let schedule = makeSchedule(dayOfWeek: 3, start: (9, 15), end: (10, 45))

        service.register(schedule)

        let p = "\(AppGroup.Keys.schedulePrefix)\(schedule.id.uuidString)"
        XCTAssertEqual(AppGroup.defaults.integer(forKey: "\(p).weekday"), schedule.dayOfWeek)
        XCTAssertEqual(AppGroup.defaults.object(forKey: "\(p).startMinutes") as? Int, 9 * 60 + 15)
        XCTAssertEqual(AppGroup.defaults.object(forKey: "\(p).endMinutes") as? Int, 10 * 60 + 45,
                       "absent means UNKNOWN to Task 3's sweep, which then keeps forever — the end must be written")

        // And unregister takes them away with the other three: a stale interval under a deleted
        // schedule's UUID would tell a later sweep to keep a shield for a row that no longer exists.
        service.unregister(schedule)
        for suffix in ["weekday", "startMinutes", "endMinutes"] {
            XCTAssertNil(AppGroup.defaults.object(forKey: "\(p).\(suffix)"), "\(suffix) survived unregister")
        }
    }

    // MARK: - Why `ScheduleInterval` has no overnight wrap

    /// A weekly block cannot cross midnight, and the proof is not the editor's error message but
    /// the REGISTRATION: `ScheduleService.makeWeeklySchedule` puts the SAME weekday on
    /// `intervalStart` and `intervalEnd` (`ScheduleService.swift:134-144`), so a 23:00–01:00 row
    /// would register as a 23:00–01:00 interval on one weekday, not as an overnight one. That is
    /// why `ScheduleInterval.contains` tests a single weekday with `start <= now < end`.
    func testAWeeklyBlockIsRegisteredEntirelyWithinOneWeekday() {
        let service = ScheduleService(center: MockDeviceActivityCenter())
        let c = Calendar.current
        let schedule = SchemaV4.FocusSchedule(
            dayOfWeek: 6,
            startTime: c.date(from: DateComponents(hour: 23, minute: 0))!,
            endTime: c.date(from: DateComponents(hour: 1, minute: 0))!
        )
        let registered = service.makeWeeklySchedule(for: schedule)
        XCTAssertEqual(registered.intervalStart.weekday, 6)
        XCTAssertEqual(registered.intervalEnd.weekday, 6, "the end never lands on the next weekday")
    }

    /// The other half of the same fact, source-scanned because `ScheduleEditorView.save()` is a
    /// `private func` on a `View` and cannot be called from here: the editor REFUSES a row whose
    /// end is not after its start (`ScheduleEditorView.swift:297-300`).
    func testTheScheduleEditorRefusesAnEndThatIsNotAfterItsStart() throws {
        let source = try Self.code("Tithe/Screens/Schedules/ScheduleEditorView.swift")
        XCTAssertTrue(source.contains("guard endMinutes > startMinutes else"),
                      "the editor's own rejection of an overnight or zero-length block")
    }

    /// The monitor extension writes `tithe.shield.ownerActivity` from its OWN private literals
    /// and is unreachable from this target, so the policy's prefixes are pinned against that
    /// file's text. If the extension's spelling drifts, every owner classification silently
    /// becomes "session-owned" and the sweep starts clearing live schedule shields.
    func testTheMonitorExtensionsOwnerPrefixesMatchTheAppsConstants() throws {
        let source = try Self.code("DeviceActivityMonitorExtension/DeviceActivityMonitorExtension.swift")
        XCTAssertTrue(source.contains("private let schedulePrefix = \"\(AppGroup.Keys.schedulePrefix)\""))
        XCTAssertTrue(source.contains("private let calendarPrefix = \"\(CalendarService.startActivityPrefix)\""))
    }

    // MARK: - Source scanning (house convention, no ViewInspector)

    private static func code(_ relativePath: String, from filePath: String = #filePath) throws -> String {
        var directory = URL(fileURLWithPath: filePath).deletingLastPathComponent()
        while directory.path != "/" {
            if FileManager.default.fileExists(atPath: directory.appendingPathComponent("Tithe.xcodeproj").path) {
                let raw = try String(contentsOf: directory.appendingPathComponent(relativePath), encoding: .utf8)
                // Strip `//` comments: a pin a doc comment can satisfy proves nothing.
                return raw.split(separator: "\n", omittingEmptySubsequences: false)
                    .map { line -> Substring in
                        if let range = line.range(of: "//") { return line[line.startIndex..<range.lowerBound] }
                        return line
                    }
                    .joined(separator: "\n")
            }
            directory = directory.deletingLastPathComponent()
        }
        throw NSError(domain: "ShieldWayOutTests", code: 1, userInfo: [NSLocalizedDescriptionKey: "repo root not found"])
    }
}
