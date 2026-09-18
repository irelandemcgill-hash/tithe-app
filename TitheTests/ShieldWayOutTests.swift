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
        AppGroup.Keys.shieldLastForeignClear,
    ]
    private var saved: [String: Any] = [:]

    /// Task 3's own defaults (ruling R-SH3): `ForeignShieldService` takes an INJECTED suite, so
    /// none of its tests can touch the shared App Group container — one per test, removed after.
    private var suiteName = ""
    private var suite = UserDefaults.standard

    override func setUp() {
        super.setUp()
        suiteName = "tithe.tests.foreignshield.\(UUID().uuidString)"
        suite = UserDefaults(suiteName: suiteName)!
        let defaults = AppGroup.defaults
        saved = Self.volatileKeys.reduce(into: [:]) { out, key in
            if let value = defaults.object(forKey: key) { out[key] = value }
        }
        Self.volatileKeys.forEach { defaults.removeObject(forKey: $0) }
    }

    override func tearDown() {
        suite.removePersistentDomain(forName: suiteName)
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
        XCTAssertNotNil(AppGroup.defaults.string(forKey: AppGroup.Keys.shieldLastForeignClear),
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
        XCTAssertNil(AppGroup.defaults.string(forKey: AppGroup.Keys.shieldLastForeignClear))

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
        XCTAssertNil(AppGroup.defaults.string(forKey: AppGroup.Keys.shieldLastForeignClear),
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
        XCTAssertNil(AppGroup.defaults.string(forKey: AppGroup.Keys.shieldLastForeignClear))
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
        XCTAssertNil(AppGroup.defaults.string(forKey: AppGroup.Keys.shieldLastForeignClear))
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

    // MARK: - One rule for "may a shield be lifted at all" (ruling R-SH8)

    /// `ScheduleService.unregister`'s first two conjuncts and `ShieldOrphanPolicy.verdict`'s first
    /// branch were two spellings of one rule. They are now one call, and this table is the rule.
    /// All four rows, because the dangerous half is the three that must answer NO.
    func testMayLiftIsTheOneRuleForWhetherAShieldMayBeLiftedAtAll() {
        XCTAssertTrue(ShieldOrphanPolicy.mayLift(sessionIsActiveFlag: false, phaseHoldsShields: false),
                      "no flag and no holding phase is the ONLY row in which anything may be torn down")
        XCTAssertFalse(ShieldOrphanPolicy.mayLift(sessionIsActiveFlag: true, phaseHoldsShields: false),
                       "the engine's own flag alone keeps")
        XCTAssertFalse(ShieldOrphanPolicy.mayLift(sessionIsActiveFlag: false, phaseHoldsShields: true),
                       "the phase alone keeps — the Fitness earn-back lock holds shields with the flag FALSE")
        XCTAssertFalse(ShieldOrphanPolicy.mayLift(sessionIsActiveFlag: true, phaseHoldsShields: true),
                       "both keep")
    }

    // MARK: - The sweep (Task 3): a shield no live session owns
    //
    // Every test below injects its own `UserDefaults(suiteName:)` (ruling R-SH3), so nothing here
    // can reach the one App Group suite the rest of the app and this file's Task 1 and 2 tests use.

    /// The owner string IS the App Group key prefix for the schedule's per-schedule keys —
    /// `ScheduleService.register` writes `tithe.schedule.{uuid}.weekday` and the sweep reads it back.
    private static let scheduleOwner = "\(AppGroup.Keys.schedulePrefix)11111111-2222-3333-4444-555555555555"

    /// Seeds the injected suite the way a live registration leaves it. `interval: false` is the
    /// schedule an OLDER build registered, before Task 2 began writing the three interval keys.
    private func seedScheduleOwner(weekday: Int = 6, start: Int = 13 * 60, end: Int = 14 * 60, interval: Bool = true) {
        suite.set(Self.scheduleOwner, forKey: AppGroup.Keys.shieldOwnerActivity)
        guard interval else { return }
        suite.set(weekday, forKey: "\(Self.scheduleOwner).weekday")
        suite.set(start, forKey: "\(Self.scheduleOwner).startMinutes")
        suite.set(end, forKey: "\(Self.scheduleOwner).endMinutes")
    }

    @MainActor
    private func makeForeignShield(_ store: MockShieldStore) -> ForeignShieldService {
        ForeignShieldService(store: store, defaults: suite, calendar: cal)
    }

    /// (a) The everyday case the member is in RIGHT NOW when they open Tithe mid-block: a shield
    /// is up, no session is running, and the schedule that raised it is still inside its hours.
    /// Home must be able to name the end; the sweep must not touch it.
    @MainActor
    func testAScheduleShieldInsideItsOwnBlockIsStandingTheSweepNeverTouches() {
        let store = MockShieldStore()
        let service = makeForeignShield(store)
        seedScheduleOwner()
        let now = date("2026-09-18T13:20:00-04:00")   // Friday, inside 13:00–14:00

        XCTAssertEqual(service.standing(phase: .idle, now: now),
                       ForeignShieldService.Standing(endsAt: date("2026-09-18T14:00:00-04:00"), kind: .schedule),
                       "the member is owed the time their apps come back, not just the fact that they are gone")
        XCTAssertEqual(service.sweep(phase: .idle, calendarEventInProgress: true, now: now), .keep)
        XCTAssertEqual(store.clears, 0, "a block that is still running is not an orphan")
    }

    /// (b) The stranded shield F-26 is about: the block ended and nothing took the shield down
    /// (`intervalDidEnd` never arrived, or the schedule was deleted from under it).
    @MainActor
    func testAScheduleShieldPastItsBlocksEndIsSweptExactlyOnce() {
        let store = MockShieldStore()
        let service = makeForeignShield(store)
        seedScheduleOwner()
        let now = date("2026-09-18T14:30:00-04:00")   // Friday, after the 14:00 end

        guard case .clear = service.sweep(phase: .idle, calendarEventInProgress: true, now: now) else {
            return XCTFail("a schedule outside its interval, with nothing running, is the orphan this plan exists for")
        }
        XCTAssertEqual(store.clears, 1)
        XCTAssertNil(suite.string(forKey: AppGroup.Keys.shieldOwnerActivity),
                     "an owner key outliving the shield makes the NEXT sweep read a stranded owner")
        XCTAssertNotNil(suite.string(forKey: AppGroup.Keys.shieldLastForeignClear),
                        "every clear leaves a breadcrumb (plan Global Constraints)")
        XCTAssertNil(service.standing(phase: .idle, now: now),
                     "nothing is standing once it has been lifted")
    }

    /// (c) A running session. Nothing about a shield under a live session is this service's
    /// business — it neither reports it nor touches it.
    @MainActor
    func testALiveSessionPhaseHidesTheStandingAndIsNeverSwept() {
        let store = MockShieldStore()
        let service = makeForeignShield(store)
        seedScheduleOwner()
        let now = date("2026-09-18T14:30:00-04:00")   // outside the block, so only the PHASE keeps
        let phase = SessionPhase.active(scheduledEnd: now.addingTimeInterval(600))

        XCTAssertNil(service.standing(phase: phase, now: now))
        XCTAssertEqual(service.sweep(phase: phase, calendarEventInProgress: false, now: now), .keep)
        XCTAssertEqual(store.clears, 0)
    }

    /// (d) No shields. There is nothing to explain and nothing to tear down.
    @MainActor
    func testNoShieldMeansNoStandingAndNothingToSweep() {
        let store = MockShieldStore()
        store.shieldsUp = false
        let service = makeForeignShield(store)
        seedScheduleOwner()
        let now = date("2026-09-18T14:30:00-04:00")

        XCTAssertNil(service.standing(phase: .idle, now: now))
        XCTAssertEqual(service.sweep(phase: .idle, calendarEventInProgress: false, now: now), .keep)
        XCTAssertEqual(store.clears, 0, "clearing a store that is already empty is still a teardown call we never make")
    }

    /// (e) Shields up, nobody owns them, nothing is running. `ShieldEnforcementService.applyShields`
    /// writes no owner at all, so this is also what a session that died without its teardown leaves
    /// behind — and it is exactly the state the founder's phone was in.
    @MainActor
    func testAShieldNobodyOwnsIsStandingAndIsSwept() {
        let store = MockShieldStore()
        let service = makeForeignShield(store)
        let now = date("2026-09-18T14:30:00-04:00")

        XCTAssertEqual(service.standing(phase: .idle, now: now), ForeignShieldService.Standing(endsAt: nil, kind: .unowned),
                       "no owner means no end time to show — and, under R-SH13, no line either: Home names only a shield it can name")
        guard case .clear = service.sweep(phase: .idle, calendarEventInProgress: false, now: now) else {
            return XCTFail("shields up, no owner, no live session")
        }
        XCTAssertEqual(store.clears, 1)
    }

    /// (f) and the breadcrumb contract. `lift` is what Home's act (Task 5) calls, so it is tested
    /// on its own and not only through the sweep.
    @MainActor
    func testLiftClearsTheStoreRemovesTheOwnerAndLeavesADatedBreadcrumb() {
        let store = MockShieldStore()
        let service = makeForeignShield(store)
        seedScheduleOwner()
        suite.set(true, forKey: AppGroup.Keys.blockingConfirmed)   // seeded, so `false` is a WRITE

        service.lift(reason: "the member ended it")

        XCTAssertEqual(store.clears, 1)
        XCTAssertNil(suite.string(forKey: AppGroup.Keys.shieldOwnerActivity))
        XCTAssertEqual(suite.object(forKey: AppGroup.Keys.blockingConfirmed) as? Bool, false,
                       "written false, not merely absent — `bool(forKey:)` reads an absent key as false and would pass on a no-op")
        let breadcrumb = suite.string(forKey: AppGroup.Keys.shieldLastForeignClear)
        XCTAssertNotNil(breadcrumb, "a clear nobody can see afterwards is a clear nobody can debug")
        XCTAssertTrue(breadcrumb?.contains("the member ended it") == true, "the reason is half of the breadcrumb")
    }

    /// THE EARN-BACK LOCK, in the sweep. The member broke a wellbeing session and is walking off
    /// the goal: `tithe.session.isActive` is FALSE (`SessionService.swift:525`) while shields are
    /// held (`:1431`). If that member's block also happens to have ended, every input except the
    /// phase says "orphan" — and clearing it would end a consequence the member is mid-way through
    /// paying. The phase is the only thing standing between them and that.
    @MainActor
    func testTheFitnessEarnBackLockIsNeverSweptThoughItsBlockHasEndedAndTheFlagIsFalse() {
        let store = MockShieldStore()
        let service = makeForeignShield(store)
        seedScheduleOwner()
        let now = date("2026-09-18T14:30:00-04:00")   // the block ended at 14:00
        let phase = SessionPhase.fitnessConsequenceActive(scheduledEnd: now.addingTimeInterval(1800))

        XCTAssertEqual(service.sweep(phase: phase, calendarEventInProgress: false, now: now), .keep)
        XCTAssertEqual(store.clears, 0, "a member earning their way out of a consequence keeps their shield")
        XCTAssertNil(service.standing(phase: phase, now: now),
                     "and Home must not offer to end a lock the session engine owns")
    }

    /// THE RELAUNCH SHAPE, and the reason the flag is a SECOND guard rather than a redundant one.
    /// `tithe.session.isActive` is written on session start and survives the process; a cold launch
    /// therefore begins with phase `.idle` and the flag still TRUE, until `reconcile()` runs and
    /// resumes or completes the session. A sweep in that instant sees an idle app over a live
    /// session's shield — which is also why `TitheApp` sweeps AFTER `reconcile()`, pinned below.
    @MainActor
    func testAFlagLeftTrueByThePreviousProcessKeepsUntilReconcileHasRun() {
        let store = MockShieldStore()
        let service = makeForeignShield(store)
        suite.set(true, forKey: AppGroup.Keys.sessionIsActive)   // no owner: applyShields writes none
        let now = date("2026-09-18T14:30:00-04:00")

        XCTAssertEqual(service.sweep(phase: .idle, calendarEventInProgress: false, now: now), .keep)
        XCTAssertEqual(store.clears, 0, "the phase has not been reconciled yet; the flag is all there is")
        XCTAssertNil(service.standing(phase: .idle, now: now))
    }

    /// RULING R-SH4: a schedule registered by an older build carries NO interval keys (Task 2 is
    /// the first code that writes them). Absent is UNKNOWN, and unknown keeps — forever if need be.
    /// The member still has the way out: `unregister` when they disable the schedule, and Home's
    /// own act. What they must never get is an upgrade that tears down a live block.
    @MainActor
    func testAScheduleRegisteredByAnOlderBuildHasNoIntervalAndIsNeverSwept() {
        let store = MockShieldStore()
        let service = makeForeignShield(store)
        seedScheduleOwner(interval: false)
        let now = date("2026-09-18T14:30:00-04:00")

        XCTAssertEqual(service.sweep(phase: .idle, calendarEventInProgress: false, now: now), .keep,
                       "an unknown interval reads as in-interval; only a KNOWN interval that has ended is an orphan")
        XCTAssertEqual(store.clears, 0)
        XCTAssertEqual(service.standing(phase: .idle, now: now), ForeignShieldService.Standing(endsAt: nil, kind: .schedule),
                       "Home still shows the line and the way out, without a time it does not have")
    }

    /// And one partial write is as unknown as none: any ONE of the three keys missing keeps.
    @MainActor
    func testAPartiallyWrittenIntervalIsAsUnknownAsAMissingOne() {
        for missing in ["weekday", "startMinutes", "endMinutes"] {
            let store = MockShieldStore()
            let service = makeForeignShield(store)
            seedScheduleOwner()
            suite.removeObject(forKey: "\(Self.scheduleOwner).\(missing)")

            XCTAssertEqual(service.sweep(phase: .idle, calendarEventInProgress: false, now: date("2026-09-18T14:30:00-04:00")),
                           .keep, "\(missing) absent — the interval is not known, so it cannot be known to have ended")
            XCTAssertEqual(store.clears, 0)
            suite.removePersistentDomain(forName: suiteName)
        }
    }

    /// The whole phase table, through the sweep rather than through the policy: with every other
    /// input saying "orphan", the sweep clears for exactly the phases that do not hold shields.
    /// A new `SessionPhase` fails to compile in the policy; this is the half that pins what the
    /// EXISTING twelve mean to the one call that actually tears a store down.
    @MainActor
    func testEveryPhaseThatHoldsShieldsKeepsThemInASweep() {
        let now = date("2026-09-18T14:30:00-04:00")
        let every: [SessionPhase] = [
            .active(scheduledEnd: now), .earlyExitUnlock, .earlyExitPending, .earlyExitConfirm,
            .fitnessConsequenceActive(scheduledEnd: now),
            .idle, .setup, .earlyExit, .fitnessExitDecision, .completed,
            .fitnessConsequenceCompleted, .fitnessConsequenceExpired,
        ]
        XCTAssertEqual(every.count, 12)
        for phase in every {
            let store = MockShieldStore()
            let service = makeForeignShield(store)   // shields up, no owner, flag false
            let verdict = service.sweep(phase: phase, calendarEventInProgress: false, now: now)
            let holds = ShieldOrphanPolicy.phaseHoldsShields(phase)
            XCTAssertEqual(store.clears, holds ? 0 : 1,
                           "\(phase): a phase that holds shields must survive the sweep, and only one that does not may be cleared")
            XCTAssertEqual(verdict == .keep, holds, "\(phase): the verdict and the teardown must agree")
            suite.removePersistentDomain(forName: suiteName)
        }
    }

    /// THE ORDER, source-scanned. Two facts, both invisible to any unit test of the service:
    ///
    /// 1. The sweep runs AFTER `sessionService.reconcile()` in both places. Before reconcile, a
    ///    relaunch mid-session is phase `.idle` over a live shield (see the relaunch test above);
    ///    reconcile is what turns it back into `.active`. A sweep above it is the cardinal mistake.
    /// 2. `.onAppear` re-registers schedules and rescans the calendar at all. Until this task, both
    ///    ran ONLY from `.onChange(of: scenePhase)`, which has no `initial:` — so on a COLD launch
    ///    (Gap Audit S6) no schedule was ever re-registered and no calendar event was ever rescanned
    ///    until the app was backgrounded and brought forward again.
    func testTheAppSweepsAfterReconcileAndReRegistersSchedulesOnAColdLaunch() throws {
        let source = try Self.code("Tithe/TitheApp.swift")

        let onAppear = try Self.slice(source, from: "scheduleService.liveSessionHoldsShields = {", to: ".alert(")
        XCTAssertLessThan(try Self.offset(of: "sessionService.reconcile()", in: onAppear),
                          try Self.offset(of: "reRegisterAll(", in: onAppear),
                          ".onAppear: schedules are re-registered only after the session engine has reconciled")
        XCTAssertLessThan(try Self.offset(of: "sessionService.reconcile()", in: onAppear),
                          try Self.offset(of: "sweep(", in: onAppear),
                          ".onAppear: a sweep above reconcile() reads a resumed session as idle and can clear its shield")
        XCTAssertNotNil(onAppear.range(of: "rescanIfEnabled("),
                        ".onAppear: the cold-launch calendar rescan (Gap Audit S6) — the sweep runs after it, so a shield about to be adopted into a real session is not torn down first")

        let sceneActive = try Self.slice(source, from: "if newPhase == .active {", to: "if newPhase == .background {")
        XCTAssertLessThan(try Self.offset(of: "sessionService.reconcile()", in: sceneActive),
                          try Self.offset(of: "sweep(", in: sceneActive),
                          "scene active: same order, same reason")
    }

    /// RULING R-SH11 (a), from the Task 3 review. `ForeignShieldService` is built once per process
    /// and outlives a time-zone change or a DST transition; `Calendar.current` is a VALUE snapshot
    /// taken at init, while `ScheduleService.register` reads a fresh one every time it writes the
    /// interval keys. The two then disagree about what wall-clock minute it is, and the sweep's
    /// `contains(now)` misjudges a block in progress. `.autoupdatingCurrent` tracks the change.
    ///
    /// Source-scanned because the defect is the DEFAULT ARGUMENT: every test here injects its own
    /// calendar, so no behavioural test in this file can ever see which default ships.
    ///
    /// *** NAMED MUTANT (s4-frozen-calendar) — revert the default to `.current`: dies here. ***
    func testTheSweepsOwnCalendarFollowsTheDeviceAcrossAZoneOrDSTChange() throws {
        let source = try Self.code("Tithe/Services/ForeignShieldService.swift")
        XCTAssertTrue(source.contains("calendar: Calendar = .autoupdatingCurrent"),
                      "the service's default calendar must follow the device: it is built once and outlives a zone change")
    }

    // MARK: - Home sees the shield and ends it (Task 5; rulings R-SH13, R-SH14, D-S1)

    /// RULING R-SH13, the half the service owns: WHICH owner raised the shield, derived from the
    /// owner key's prefix and nowhere else. The view layer receives a `String?` and decides
    /// nothing, so this is the only place the three shapes are told apart.
    ///
    /// *** NAMED MUTANT `s5-unowned-kind` — answer `.schedule` for the session engine's own owner:
    /// dies here. ***
    @MainActor
    func testTheStandingNamesWhichOwnerRaisedTheShield() {
        let now = date("2026-09-18T13:20:00-04:00")
        let cases: [(owner: String?, kind: ForeignShieldService.Standing.Kind)] = [
            (Self.scheduleOwner, .schedule),
            ("\(ShieldIntervalArbitration.calendarPrefix)ABCD", .calendar),
            (nil, .unowned),
            // `ShieldEnforcementService` never writes an owner, but `SessionService.startSession`'s
            // own monitoring does — and a session whose teardown did not land leaves it behind.
            // It is NOT a shield Home may call "your schedule".
            ("tithe.focus.session", .unowned),
        ]
        for (owner, kind) in cases {
            let store = MockShieldStore()
            let service = makeForeignShield(store)
            if let owner { suite.set(owner, forKey: AppGroup.Keys.shieldOwnerActivity) }
            XCTAssertEqual(service.standing(phase: .idle, now: now)?.kind, kind,
                           "owner \(owner ?? "nil") must read as \(kind)")
            suite.removePersistentDomain(forName: suiteName)
        }
    }

    /// The line itself, at the boundary: P-46's two forms, and the silence R-SH13 requires. The
    /// time comes from `ShieldCopy.endsAtText` — the ONE formatter the OS shield's own P-45 uses —
    /// so the two surfaces can never name the same block at two different times. The expectation
    /// is built from that formatter's REAL output rather than a typed literal: en_US puts a NARROW
    /// NO-BREAK SPACE (U+202F) before the meridiem, and a test with a plain space would pin a
    /// string the app never produces (Task 4's finding).
    ///
    /// *** NAMED MUTANT `s5-calendar-timed` — let `.calendar` take the timed form: dies here. ***
    func testTheForeignShieldLineNamesTheEndOnlyForAScheduleThatHasOne() {
        let zone = TimeZone(identifier: "America/New_York")!
        let locale = Locale(identifier: "en_US")
        let ends = date("2026-09-18T14:00:00-04:00")
        let clock = ShieldCopy.endsAtText(ends, locale: locale, timeZone: zone)
        XCTAssertEqual(clock, "2:00\u{202F}PM", "the formatter's own output is the expectation, not a typed space")

        XCTAssertEqual(RedesignHomeMapping.foreignShieldLine(kind: .schedule, endsAt: ends, locale: locale, timeZone: zone),
                       "Your schedule is on until \(clock).",
                       "P-46 with the block's end, in the member's own clock")
        XCTAssertEqual(RedesignHomeMapping.foreignShieldLine(kind: .schedule, endsAt: nil, locale: locale, timeZone: zone),
                       "Your schedule is on.",
                       "a schedule registered by a build older than the interval keys has no end to name — "
                       + "the line is shown without one, never withheld")
        XCTAssertEqual(RedesignHomeMapping.foreignShieldLine(kind: .calendar, endsAt: ends, locale: locale, timeZone: zone),
                       "Your schedule is on.",
                       "a calendar start's end is not in the App Group at all; naming one would be inventing it")
        XCTAssertEqual(RedesignHomeMapping.foreignShieldLine(kind: .calendar, endsAt: nil, locale: locale, timeZone: zone),
                       "Your schedule is on.")
    }

    /// RULING R-SH13's silence. An ownerless shield — or one the session engine left behind — gets
    /// NO line, because "Your schedule is on." would be a claim about a schedule that did not raise
    /// it. That member is not stranded: it is exactly the shape `sweep` clears at the same launch
    /// or foreground (`testAShieldNobodyOwnsIsStandingAndIsSwept` above).
    ///
    /// *** NAMED MUTANT `s5-section-when-unowned` — return the timeless line for `.unowned`:
    /// dies here. ***
    func testHomeSaysNothingAboutAShieldItCannotName() {
        XCTAssertNil(RedesignHomeMapping.foreignShieldLine(kind: .unowned, endsAt: nil),
                     "an ownerless shield gets no line: the sweep is its way out, not a false sentence")
        XCTAssertNil(RedesignHomeMapping.foreignShieldLine(kind: .unowned,
                                                           endsAt: date("2026-09-18T14:00:00-04:00")),
                     "and an end time does not buy it one")
    }

    /// The wiring, source-scanned: `HomeView` reads the shield on the redesign route and hands the
    /// composed line to the flow, and the act calls `lift` with the reason the breadcrumb records.
    /// None of it is reachable from a unit test — the read happens inside a SwiftUI body.
    ///
    /// *** NAMED MUTANT `s5-act-does-nothing` — drop the `lift` call from the act: dies here. ***
    func testHomeReadsTheShieldOnTheMinuteTickAndItsActLiftsIt() throws {
        let source = try Self.code("Tithe/Screens/Home/HomeView.swift")

        // The read sits inside the flag's own region (this whole neighbourhood compiles only under
        // REDESIGN_ENABLED) and inside `redesignLiveSurface`, which `redesignSurface(state:now:)`
        // calls and which the `TimelineView(.everyMinute)` closure calls with its own `now` — the
        // tick that keeps the stated end honest. Both halves are pinned, since a call moved out of
        // that chain would still compile.
        XCTAssertNotNil(source.range(of: "foreignShield.standing(phase:"),
                        "HomeView must read the standing itself; the screens never see the service")
        let liveSurface = try Self.slice(source, from: "private func redesignLiveSurface(", to: "private func redesignActions(")
        XCTAssertNotNil(liveSurface.range(of: "foreignShield.standing(phase: sessionService.phase, now: now)"),
                        "the read must take the TICK's `now`, not `Date()` — the stated end is a live claim")
        XCTAssertNotNil(liveSurface.range(of: "RedesignHomeMapping.foreignShieldLine(kind:"),
                        "the KIND decision belongs to the mapping (R-SH13), not to a screen")
        XCTAssertNotNil(liveSurface.range(of: "foreignShieldLine: foreignShieldLine"),
                        "the composed line must reach RedesignHomeFlow")
        let timeline = try Self.slice(source, from: "TimelineView(.everyMinute) { context in", to: "private func heroContent(")
        XCTAssertNotNil(timeline.range(of: "redesignSurface(state: state, now: now)"),
                        "the redesign surface — and so the standing read below it — is driven by the minute tick")

        let actions = try Self.slice(source, from: "private func redesignActions(", to: "static let pendingLedgerRouteKey")
        XCTAssertNotNil(actions.range(of: #"foreignShield.lift(reason: "member ended it from Home")"#),
                        "P-47's act must lift the shield, with the reason the App Group breadcrumb records")
        XCTAssertNotNil(actions.range(of: "TitheHaptics.selection()"),
                        "the act is acknowledged at once and quietly (FD-67); the pill opts out so it is not felt twice")
        XCTAssertNotNil(actions.range(of: "foreignShieldLifts += 1"),
                        "and the render the tap causes is what makes the section leave now rather than at the next tick")
        XCTAssertNotNil(actions.range(of: "TitheAnimation.motion("),
                        "the fade is Reduce Motion aware")
    }

    /// The two surfaces that must NOT carry the section, pinned where the exclusion is written.
    /// `.sessionActive` is a live session's own shield — `standing` already answers nil there, so
    /// this is a second lock rather than the first — and `.shieldFailure` is the opposite condition
    /// entirely: nothing is shielded, so there is nothing to end.
    ///
    /// *** NAMED MUTANT `s5-section-during-session` — drop `state != .sessionActive` from
    /// `showsForeignShield`: dies here. ***
    func testHomeNeverOffersToEndAShieldALiveSessionOwns() throws {
        let screen = try Self.code("Tithe/Screens/Redesign/HomeScreen.swift")
        let gate = try Self.slice(screen, from: "private var showsForeignShield: Bool {", to: "}")
        XCTAssertNotNil(gate.range(of: "state != .sessionActive"),
                        "a live session owns its shield and states its own end; Home must not offer a free way out of it")
        XCTAssertNotNil(gate.range(of: "state != .shieldFailure"),
                        "nothing is shielded in the failure state; a way out of nothing is a lie")
        XCTAssertNotNil(screen.range(of: "if let foreignShieldLine, showsForeignShield {"),
                        "the section is gated on BOTH the line and the state")
    }

    /// RULING R-SH14. The capture seam, and the fact that it is compiled out of Release: Family
    /// Controls enforces nothing on a simulator, so `ManagedShieldStore.shieldsUp` can never answer
    /// true there and the state Home explains could not otherwise be photographed at all.
    func testTheForeignShieldSeedIsDebugOnlyAndSeedsABlockThatContainsNow() throws {
        let raw = try String(contentsOf: URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Tithe/Debug/HomeSeed.swift"), encoding: .utf8)
        XCTAssertTrue(raw.hasPrefix("#if DEBUG"), "the whole seed file is DEBUG-fenced; Release compiles none of it")
        XCTAssertTrue(raw.contains("-titheSeedForeignShield"), "the argument lives beside the -titheSeedHome* family")

        // The interval it writes must CONTAIN the moment it was written at, or the sweep would read
        // the seeded block as an orphan and clear it before a capture could be taken.
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/New_York")!
        let now = date("2026-09-18T13:20:00-04:00")
        let interval = ForeignShieldSeed.scheduleInterval(minutes: 40, now: now, calendar: calendar)
        XCTAssertTrue(interval.contains(now, calendar: calendar))
        XCTAssertEqual(interval.endDate(onOrAfter: now, calendar: calendar), date("2026-09-18T14:00:00-04:00"),
                       "40 minutes from 13:20 is the 14:00 the capture is meant to show")
        // And a seed that would cross midnight clamps rather than wrapping: `ScheduleInterval`
        // carries no overnight form (its own doc comment says why).
        let late = ForeignShieldSeed.scheduleInterval(minutes: 600, now: date("2026-09-18T23:30:00-04:00"), calendar: calendar)
        XCTAssertEqual(late.endMinutes, 23 * 60 + 59)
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

    /// The text between two anchors, so an order pin reads ONE block of a 1,200-line file rather
    /// than the whole thing: `TitheApp` calls `reconcile()` in two places, and a pin that could not
    /// tell them apart would pass on either one.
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
        NSError(domain: "ShieldWayOutTests", code: 2, userInfo: [NSLocalizedDescriptionKey: message])
    }
}
