import XCTest
import DeviceActivity
import EventKit
@testable import Tithe

// MARK: - MockDeviceActivityCenter

final class MockDeviceActivityCenter: DeviceActivityCenterProtocol {
    var startMonitoringCallCount = 0
    var startMonitoringActivities: [DeviceActivityName] = []
    var startMonitoringSchedules: [DeviceActivitySchedule] = []
    var stopMonitoringCallCount = 0
    var stopMonitoringActivities: [[DeviceActivityName]] = []
    var shouldThrowExcessiveActivities = false

    /// Mirrors the real center's replace-by-name registration semantics so the
    /// D19 reconcile (which reads `activities` as its source of truth) can be
    /// pinned deterministically.
    var activities: [DeviceActivityName] = []

    func startMonitoring(_ activity: DeviceActivityName, during schedule: DeviceActivitySchedule) throws {
        startMonitoringCallCount += 1
        startMonitoringActivities.append(activity)
        startMonitoringSchedules.append(schedule)
        if shouldThrowExcessiveActivities {
            throw DeviceActivityCenter.MonitoringError.excessiveActivities
        }
        activities.removeAll { $0 == activity }
        activities.append(activity)
    }

    func stopMonitoring(_ stopped: [DeviceActivityName]) {
        stopMonitoringCallCount += 1
        stopMonitoringActivities.append(stopped)
        activities.removeAll { stopped.contains($0) }
    }
}

// MARK: - ScheduleServiceTests

final class ScheduleServiceTests: XCTestCase {

    var service: ScheduleService!
    var mockCenter: MockDeviceActivityCenter!

    override func setUp() {
        super.setUp()
        mockCenter = MockDeviceActivityCenter()
        service = ScheduleService(center: mockCenter)
    }

    override func tearDown() {
        // Clean up any AppGroup keys written during tests
        let defaults = AppGroup.defaults
        defaults.dictionaryRepresentation().keys
            .filter { $0.hasPrefix(AppGroup.Keys.schedulePrefix) }
            .forEach { defaults.removeObject(forKey: $0) }
        service = nil
        mockCenter = nil
        super.tearDown()
    }

    // MARK: - Test 1: Schedule Creation

    func testScheduleCreation() {
        let calendar = Calendar.current
        let startTime = calendar.date(from: DateComponents(hour: 9, minute: 0))!
        let endTime = calendar.date(from: DateComponents(hour: 10, minute: 30))!
        let schedule = SchemaV4.FocusSchedule(
            dayOfWeek: 2, // Monday
            startTime: startTime,
            endTime: endTime
        )

        XCTAssertEqual(schedule.dayOfWeek, 2)
        XCTAssertEqual(schedule.startTime, startTime)
        XCTAssertEqual(schedule.endTime, endTime)
        XCTAssertNil(schedule.appSelectionData)
        XCTAssertNil(schedule.redirectMethod)
        XCTAssertEqual(schedule.redirectAmount, 0)
        XCTAssertTrue(schedule.isEnabled)
    }

    // MARK: - Test 2: Per-Schedule Config

    func testPerScheduleConfig() {
        let calendar = Calendar.current
        let startTime = calendar.date(from: DateComponents(hour: 9, minute: 0))!
        let endTime = calendar.date(from: DateComponents(hour: 10, minute: 0))!
        let schedule = SchemaV4.FocusSchedule(
            dayOfWeek: 3,
            startTime: startTime,
            endTime: endTime
        )
        let testData = "test-apps".data(using: .utf8)!
        schedule.appSelectionData = testData
        schedule.redirectMethod = "future"
        schedule.redirectAmount = 5.0

        service.register(schedule)

        let prefix = AppGroup.Keys.schedulePrefix
        let uuid = schedule.id.uuidString
        let defaults = AppGroup.defaults

        let readData = defaults.data(forKey: "\(prefix)\(uuid).appsData")
        XCTAssertEqual(readData, testData)

        let readMethod = defaults.string(forKey: "\(prefix)\(uuid).redirectMethod")
        XCTAssertEqual(readMethod, "future")

        let readAmount = defaults.double(forKey: "\(prefix)\(uuid).redirectAmount")
        XCTAssertEqual(readAmount, 5.0)
    }

    // MARK: - Test 3: Weekly Schedule Components

    func testWeeklyScheduleComponents() {
        let calendar = Calendar.current
        let startTime = calendar.date(from: DateComponents(hour: 14, minute: 30))!
        let endTime = calendar.date(from: DateComponents(hour: 15, minute: 45))!
        let schedule = SchemaV4.FocusSchedule(
            dayOfWeek: 4, // Wednesday
            startTime: startTime,
            endTime: endTime
        )

        let deviceSchedule = service.makeWeeklySchedule(for: schedule)

        // intervalStart should have weekday, hour, minute only
        XCTAssertEqual(deviceSchedule.intervalStart.weekday, 4)
        XCTAssertEqual(deviceSchedule.intervalStart.hour, 14)
        XCTAssertEqual(deviceSchedule.intervalStart.minute, 30)
        XCTAssertNil(deviceSchedule.intervalStart.year)
        XCTAssertNil(deviceSchedule.intervalStart.month)
        XCTAssertNil(deviceSchedule.intervalStart.day)

        // intervalEnd should have weekday, hour, minute only
        XCTAssertEqual(deviceSchedule.intervalEnd.weekday, 4)
        XCTAssertEqual(deviceSchedule.intervalEnd.hour, 15)
        XCTAssertEqual(deviceSchedule.intervalEnd.minute, 45)

        XCTAssertTrue(deviceSchedule.repeats)
    }

    // MARK: - Test 4: SessionSource Enum

    func testQuickFocusAdHoc() {
        XCTAssertEqual(SessionSource.adHoc.rawValue, "adHoc")
        XCTAssertEqual(SessionSource.preset.rawValue, "preset")
        XCTAssertEqual(SessionSource.scheduled.rawValue, "scheduled")
        XCTAssertEqual(SessionSource.calendar.rawValue, "calendar")

        // Verify exactly 4 cases by exhaustive switch
        let source: SessionSource = .adHoc
        switch source {
        case .adHoc, .preset, .scheduled, .calendar:
            break // All cases covered — compiler enforces exhaustiveness
        }
    }

    // MARK: - Test 5: reRegisterAll Idempotent

    func testReRegisterAllIsIdempotent() {
        let calendar = Calendar.current
        let startTime = calendar.date(from: DateComponents(hour: 9, minute: 0))!
        let endTime = calendar.date(from: DateComponents(hour: 10, minute: 0))!
        let schedule = SchemaV4.FocusSchedule(
            dayOfWeek: 2,
            startTime: startTime,
            endTime: endTime
        )
        schedule.isEnabled = true

        service.reRegisterAll(schedules: [schedule])
        service.reRegisterAll(schedules: [schedule])

        // startMonitoring called twice (replace, not additive)
        XCTAssertEqual(mockCenter.startMonitoringCallCount, 2)

        // Also verify no crash from excessiveActivities
        mockCenter.shouldThrowExcessiveActivities = true
        service.reRegisterAll(schedules: [schedule])
        // Should not crash — excessiveActivities caught and logged
        XCTAssertEqual(mockCenter.startMonitoringCallCount, 3)
    }

    // MARK: - Test 6: Disabled Schedule Stops Monitoring

    func testDisabledScheduleStopsMonitoring() {
        let calendar = Calendar.current
        let startTime = calendar.date(from: DateComponents(hour: 9, minute: 0))!
        let endTime = calendar.date(from: DateComponents(hour: 10, minute: 0))!
        let schedule = SchemaV4.FocusSchedule(
            dayOfWeek: 5,
            startTime: startTime,
            endTime: endTime
        )
        schedule.isEnabled = false

        service.reRegisterAll(schedules: [schedule])

        XCTAssertEqual(mockCenter.startMonitoringCallCount, 0)
        XCTAssertEqual(mockCenter.stopMonitoringCallCount, 1)
    }
}

// MARK: - ScheduleStateCopyTests
//
// The Schedule tab's three-state register (UI spec §19: unreadable > empty >
// normal) plus the calendar-permission TAKEOVER fact (task 12, J.3 — a
// full-screen replacement of the board, not a screen state itself, and no
// longer the banner overlay a since-superseded reviewer ruling shipped —
// see the dated note on `CopyBank.CalendarSync`): the pure selection
// function, the permission fact, the takeover flag, the rule-line grammar,
// the week-board geometry (task 12: `gridHourRange`/`blockFrame`/
// `hourMarks`/`ScheduleBoardCalendar.weekDates`), and the copy pins that
// keep "empty" and "unreadable" two different sentences.
//
// DATED CORRECTION (task 12): the plan for this task asked for a NEW file
// `TitheTests/ScheduleStateCopyTests.swift`. That class already existed
// here, nested in this file, for the reason its own comment states below —
// the project has no file-system-synchronized groups, so a genuinely new
// file means hand-editing project.pbxproj across four sections (verified:
// `grep -c PBXFileSystemSynchronizedRootGroup project.pbxproj` returns 0).
// That constraint is unchanged, so this task EXPANDS the existing class in
// place rather than risk a hand-edited pbxproj for zero functional
// difference — the plan's "(new)" was a stale assumption, corrected here
// rather than followed blindly, per this codebase's established practice.
final class ScheduleStateCopyTests: XCTestCase {

    // MARK: - State selection (pure)

    /// The whole truth table. The empty↔unreadable rows carry messages naming
    /// the exact confusion this codebase has already shipped once: a store
    /// that will not decode reads as zero records, and a screen that only
    /// knows "empty" lies about it.
    func testDisplayStateTable() {
        typealias Row = (
            unreadable: Bool, count: Int,
            expected: ScheduleMonthView.DisplayState, because: String
        )
        let rows: [Row] = [
            (true, 0, .unreadable,
             "an unreadable store decodes to zero schedules — this row reading .empty is the empty↔unreadable collapse (audit history)"),
            (true, 3, .unreadable,
             "unreadable outranks a nonzero count — the count came from a store we could not read"),
            (false, 0, .empty,
             "no schedules on a readable store is the true empty state — this row reading .unreadable is the swap in the other direction"),
            (false, 1, .normal,
             "one schedule renders the board"),
            (false, 3, .normal,
             "several schedules render the board"),
        ]
        for row in rows {
            XCTAssertEqual(
                ScheduleMonthView.displayState(
                    isUnreadable: row.unreadable,
                    scheduleCount: row.count
                ),
                row.expected,
                row.because
            )
        }
    }

    // MARK: - The takeover fact (pure)

    /// Task 12 (J.3): calendar permission now drives a full-screen TAKEOVER
    /// that REPLACES the board, not a banner overlaid above it. The flag
    /// fires in BOTH normal and empty when the permission fact holds, and
    /// never otherwise — unchanged truth table from the prior banner flag,
    /// only the presentation changed (see `ScheduleMonthView.
    /// permissionTakeover` and the dated note on `CopyBank.CalendarSync`).
    /// The unreadable cell stays false, unchanged: the unreadable screen
    /// already reports the graver fact (the store cannot be read), and a
    /// calendar demand on top of that admission would rank the lesser fact
    /// over the graver one.
    func testShowsPermissionTakeoverTable() {
        typealias Row = (
            state: ScheduleMonthView.DisplayState, missing: Bool,
            expected: Bool, because: String
        )
        let rows: [Row] = [
            (.normal, true, true,
             "permission missing over a working board is the takeover's whole reason to exist"),
            (.empty, true, true,
             "the empty state's Add CTA is replaced by the takeover too — task 12/J.3 changed this from the prior banner's 'both show' behavior to 'takeover instead of the board', in both normal and empty"),
            (.unreadable, true, false,
             "no takeover over the unreadable register — the screen already reports the graver fact (documented choice, unchanged)"),
            (.normal, false, false, "permission held: no takeover"),
            (.empty, false, false, "permission held on empty: no takeover"),
            (.unreadable, false, false, "permission held on unreadable: no takeover"),
        ]
        for row in rows {
            XCTAssertEqual(
                ScheduleMonthView.showsPermissionTakeover(
                    displayState: row.state,
                    isCalendarPermissionMissing: row.missing
                ),
                row.expected,
                row.because
            )
        }

        // Never when sync is off — composed through the permission fact the
        // takeover flag derives from: sync off means the fact is false
        // whatever the OS says, so no takeover however hard access is
        // denied. This is the mutant that guards against the takeover ever
        // trapping a member who never opted into calendar sessions at all.
        XCTAssertFalse(
            ScheduleMonthView.showsPermissionTakeover(
                displayState: .normal,
                isCalendarPermissionMissing: ScheduleMonthView.isCalendarPermissionMissing(
                    syncEnabled: false,
                    authorizationStatus: .denied
                )
            ),
            "sync off: the member never asked for calendar sessions, so the takeover must not show whatever the OS says"
        )
    }

    // MARK: - The permission fact (pure)

    /// Sync ON + anything short of `.fullAccess` is the missing-permission
    /// condition; sync OFF never is, whatever the OS says — a member who
    /// never asked for calendar sessions must not be told to grant access.
    func testCalendarPermissionMissingTable() {
        let heldOrIrrelevant: [(Bool, EKAuthorizationStatus, String)] = [
            (false, .denied, "sync off: OS denial is irrelevant, the member never asked"),
            (false, .fullAccess, "sync off with access held"),
            (false, .notDetermined, "sync off, never prompted"),
            (true, .fullAccess, "sync on with full access is the healthy state"),
        ]
        for (sync, status, because) in heldOrIrrelevant {
            XCTAssertFalse(
                ScheduleMonthView.isCalendarPermissionMissing(syncEnabled: sync, authorizationStatus: status),
                because
            )
        }

        let missing: [(EKAuthorizationStatus, String)] = [
            (.denied, "revoked in iPhone Settings after enabling — the state this register exists for"),
            (.restricted, "restricted counts as missing"),
            (.writeOnly, "write-only cannot read events, so sessions cannot start"),
            (.notDetermined, "flag on without a grant (e.g. reinstall keeping App Group defaults) — access is genuinely not held"),
        ]
        for (status, because) in missing {
            XCTAssertTrue(
                ScheduleMonthView.isCalendarPermissionMissing(syncEnabled: true, authorizationStatus: status),
                because
            )
        }
    }

    // MARK: - Copy pins

    /// `empty` and `unreadable` are two DIFFERENT facts (§19.2). Pinned
    /// verbatim, asserted distinct — from each other and from the ledger's
    /// unreadable sentence, which describes a different store.
    func testEmptyAndUnreadableSentencesAreDistinctAndPinned() {
        XCTAssertEqual(CopyBank.ScheduleStates.unreadable,
                       "We can't read your schedules right now.")
        XCTAssertEqual(CopyBank.ScheduleStates.unreadableBody,
                       "Your schedules aren't shown. Nothing is changed.")
        XCTAssertEqual(ScheduleBoardCopy.emptyTitle,
                       "Your attention has no protected time yet.")

        XCTAssertNotEqual(CopyBank.ScheduleStates.unreadable, ScheduleBoardCopy.emptyTitle,
                          "having no schedules and not being able to read them are different facts and must never share a sentence")
        XCTAssertNotEqual(CopyBank.ScheduleStates.unreadable, CopyBank.Ledger.unreadable,
                          "the schedule store and the tithe ledger are different stores; a shared sentence would claim the wrong thing is unreadable")
    }

    /// The permission takeover reuses the calendar-connection idiom Settings
    /// already carries — ONE copy source. The title and action ARE the
    /// CalendarSync constants; only the body line is tab-specific, and it
    /// lives beside them, never in a second bank. The body carries BOTH
    /// exits: allow access again, or turn sync off — the member who revoked
    /// deliberately gets a stated way out of a full-screen surface, the same
    /// discipline the prior banner carried (task 12/J.3 changed the
    /// presentation, not this guarantee).
    func testPermissionTakeoverSharesTheSettingsCopySource() {
        XCTAssertEqual(CopyBank.CalendarSync.deniedTitle, "Calendar access is off.")
        XCTAssertEqual(CopyBank.CalendarSync.deniedPrimary, "Open Settings")
        // FIX (task 12 review, 2026-09-02): pin retargeted — the em dash
        // before "or turn off" (a pre-existing brand-voice violation this
        // takeover promoted to a full-screen surface's sole content) is
        // replaced by the exact comma-"or" construction CopyBank.
        // ScreenTimeFailure already uses for the identical shape. See the
        // dated note on `CopyBank.CalendarSync.scheduleTabDeniedBody`.
        XCTAssertEqual(
            CopyBank.CalendarSync.scheduleTabDeniedBody,
            "Calendar sync is on, but calendar access is off in iPhone Settings. Sessions from your calendar can't start until it's allowed again, or turn off Sync with Calendar in Tithe's Settings."
        )
        XCTAssertTrue(
            CopyBank.CalendarSync.scheduleTabDeniedBody.contains(CopyBank.CalendarSync.syncToggleLabel),
            "the second exit names the actual toggle — \(CopyBank.CalendarSync.syncToggleLabel) — verbatim, so the member can find it"
        )
    }

    // MARK: - Brand-voice sweep (task 12 review, 2026-09-02)

    /// The reviewed MEDIUM: `scheduleTabDeniedBody` carried an em dash,
    /// pre-existing but promoted from a secondary banner line to a
    /// full-screen surface's SOLE content by this task's takeover. No
    /// repo-wide brand-voice sweep test covers CopyBank generally (each
    /// domain pins its own live strings — see LedgerViewTests/
    /// CommunityModelsTests/WitnessConsentTests for the same house
    /// pattern this follows); this is that pin for the Schedule tab's own
    /// copy surface, so a future em dash or exclamation point anywhere in
    /// it dies here rather than shipping again.
    func testScheduleTabCopyNeverCarriesAnEmDashOrExclamation() {
        let liveStrings = [
            CopyBank.CalendarSync.deniedTitle,
            CopyBank.CalendarSync.deniedBody,
            CopyBank.CalendarSync.deniedPrimary,
            CopyBank.CalendarSync.deniedDismiss,
            CopyBank.CalendarSync.scheduleTabDeniedBody,
            CopyBank.CalendarSync.googleSourceHint,
            CopyBank.CalendarSync.historySourceLine,
            CopyBank.ScheduleStates.unreadable,
            CopyBank.ScheduleStates.unreadableBody,
            CopyBank.ScheduleStates.rulesTag,
            ScheduleBoardCopy.emptyTitle,
            ScheduleBoardCopy.emptySubtitle,
            ScheduleBoardCopy.emptyCTA,
            ScheduleBoardCopy.dayEmptyOverview,
            ScheduleBoardCopy.overviewHeader,
            ScheduleBoardCopy.activePill,
            ScheduleBoardCopy.pausedPill,
            ScheduleBoardCopy.addSchedule,
            ScheduleBoardCopy.previousWeek,
            ScheduleBoardCopy.nextWeek,
        ]
        for line in liveStrings {
            XCTAssertFalse(line.contains("\u{2014}"), "Em dash found in: \(line)")
            XCTAssertFalse(line.contains("!"), "Exclamation found in: \(line)")
        }

        // ruleLine is a function of the member's real enabled-schedule
        // names, not a fixed string — sweep representative arities (the
        // grammar test above already pins the exact wording for 1/2/3).
        for names in [["Monday morning"], ["Monday morning", "Thursday evening"],
                      ["Morning routine", "Deep work", "Gym"]] {
            if let ruleLine = CopyBank.ScheduleStates.ruleLine(names: names) {
                XCTAssertFalse(ruleLine.contains("\u{2014}"), "Em dash found in: \(ruleLine)")
                XCTAssertFalse(ruleLine.contains("!"), "Exclamation found in: \(ruleLine)")
            }
        }
    }

    // MARK: - Rule line grammar

    /// The comp's register — "Morning routine, Deep work and Gym are
    /// shielded automatically, every week." — no Oxford comma, verb agrees
    /// with the count, nil (not an empty sentence) when nothing is enabled.
    func testRuleLineGrammarTable() {
        XCTAssertNil(CopyBank.ScheduleStates.ruleLine(names: []),
                     "no enabled schedules means NO rule card — absence over false completeness (§2.3), never an empty sentence")

        XCTAssertEqual(
            CopyBank.ScheduleStates.ruleLine(names: ["Monday morning"]),
            "Monday morning is shielded automatically, every week.",
            "one name takes the singular verb"
        )
        XCTAssertEqual(
            CopyBank.ScheduleStates.ruleLine(names: ["Monday morning", "Thursday evening"]),
            "Monday morning and Thursday evening are shielded automatically, every week.",
            "two names join with a bare 'and'"
        )
        XCTAssertEqual(
            CopyBank.ScheduleStates.ruleLine(names: ["Morning routine", "Deep work", "Gym"]),
            "Morning routine, Deep work and Gym are shielded automatically, every week.",
            "three names reproduce the comp's exact line — comma-separated, no Oxford comma before the 'and'"
        )
    }

    // MARK: - Week-board geometry (task 12, pure)

    /// `ScheduleBoardCalendar.weekDates` — Monday-first, 7 dates, offset by
    /// whole weeks. Uses a fixed Wednesday reference so the assertion does
    /// not depend on the day this test happens to run.
    func testWeekDatesIsMondayFirstAndOffsets() {
        let calendar = Calendar(identifier: .gregorian)
        // 2026-08-12 is a Wednesday.
        let reference = calendar.date(from: DateComponents(year: 2026, month: 8, day: 12))!

        let thisWeek = ScheduleBoardCalendar.weekDates(offset: 0, referenceDate: reference, calendar: calendar)
        XCTAssertEqual(thisWeek.count, 7, "a full Monday-first week")
        XCTAssertEqual(
            calendar.component(.day, from: thisWeek[0]), 10,
            "Monday of the week containing Wed Aug 12 is Aug 10 — index 0 must be Monday, not the reference day itself"
        )
        XCTAssertEqual(calendar.component(.day, from: thisWeek[6]), 16, "index 6 is Sunday")

        let nextWeek = ScheduleBoardCalendar.weekDates(offset: 1, referenceDate: reference, calendar: calendar)
        XCTAssertEqual(calendar.component(.day, from: nextWeek[0]), 17, "offset 1 is exactly 7 days later")

        let lastWeek = ScheduleBoardCalendar.weekDates(offset: -1, referenceDate: reference, calendar: calendar)
        XCTAssertEqual(calendar.component(.day, from: lastWeek[0]), 3, "offset -1 is exactly 7 days earlier")
    }

    /// `ScheduleMonthView.gridHourRange` — the comp's 6 AM–10 PM default,
    /// WIDENED (never narrowed) to include every real schedule's hours. The
    /// clipping mutant this guards: a schedule outside 6–22 silently losing
    /// its block off the top/bottom of the grid.
    func testGridHourRangeWidensForOutOfDefaultSchedules() {
        let calendar = Calendar(identifier: .gregorian)

        let defaultRange = ScheduleMonthView.gridHourRange(schedules: [])
        XCTAssertEqual(defaultRange.start, 6, "no schedules: the comp's own default start")
        XCTAssertEqual(defaultRange.end, 22, "no schedules: the comp's own default end")

        let lateNight = SchemaV4.FocusSchedule(
            dayOfWeek: 2,
            startTime: calendar.date(from: DateComponents(hour: 23, minute: 0))!,
            endTime: calendar.date(from: DateComponents(hour: 23, minute: 45))!
        )
        let widened = ScheduleMonthView.gridHourRange(schedules: [lateNight])
        XCTAssertGreaterThanOrEqual(
            widened.end, 24,
            "an 11 PM–11:45 PM schedule must not be clipped by a grid that stops at 10 PM — this is the exact regression a min/narrow mutant would reintroduce"
        )

        let earlyMorning = SchemaV4.FocusSchedule(
            dayOfWeek: 2,
            startTime: calendar.date(from: DateComponents(hour: 5, minute: 0))!,
            endTime: calendar.date(from: DateComponents(hour: 5, minute: 30))!
        )
        let widenedStart = ScheduleMonthView.gridHourRange(schedules: [earlyMorning])
        XCTAssertLessThanOrEqual(widenedStart.start, 5, "a 5 AM schedule widens the start earlier than the 6 AM default")

        let typical = SchemaV4.FocusSchedule(
            dayOfWeek: 2,
            startTime: calendar.date(from: DateComponents(hour: 9, minute: 0))!,
            endTime: calendar.date(from: DateComponents(hour: 10, minute: 0))!
        )
        let unwidened = ScheduleMonthView.gridHourRange(schedules: [typical])
        XCTAssertEqual(unwidened.start, 6, "a schedule fully inside the default window never widens the start")
        XCTAssertEqual(unwidened.end, 22, "a schedule fully inside the default window never widens the end")
    }

    /// `ScheduleMonthView.blockFrame` — pure vertical geometry. Pinned
    /// against hand-computed values so an off-by-something in the
    /// minutes/points conversion fails loudly rather than only looking
    /// slightly wrong on a real device.
    func testBlockFrameMatchesHandComputedGeometry() {
        let calendar = Calendar(identifier: .gregorian)
        let start = calendar.date(from: DateComponents(hour: 9, minute: 0))!
        let end = calendar.date(from: DateComponents(hour: 12, minute: 30))!

        let frame = ScheduleMonthView.blockFrame(
            startTime: start, endTime: end, gridStartHour: 6, rowHeight: 19, calendar: calendar
        )
        // 9:00 is 3 hours after a 6 AM grid start: 3 * 19 = 57pt.
        XCTAssertEqual(frame.top, 57, accuracy: 0.01)
        // 3.5 hours at 19pt/hour = 66.5pt — above the 44pt tap floor, so
        // the raw geometry (not the floor) must win here.
        XCTAssertEqual(frame.height, 66.5, accuracy: 0.01)

        let shortStart = calendar.date(from: DateComponents(hour: 21, minute: 30))!
        let shortEnd = calendar.date(from: DateComponents(hour: 21, minute: 45))!
        let shortFrame = ScheduleMonthView.blockFrame(
            startTime: shortStart, endTime: shortEnd, gridStartHour: 6, rowHeight: 19, calendar: calendar
        )
        XCTAssertEqual(
            shortFrame.height, TitheLayout.minTapTarget,
            "a 15-minute block floors at the 44pt tap target rather than rendering an untappable sliver"
        )
    }

    /// `ScheduleMonthView.hourMarks` — the comp's 4-hour cadence
    /// (6a/10a/2p/6p/10p), generated from whatever range is passed in.
    func testHourMarksFollowsFourHourCadence() {
        let marks = ScheduleMonthView.hourMarks(range: (start: 6, end: 22))
        XCTAssertEqual(marks.map(\.label), ["6a", "10a", "2p", "6p", "10p"], "the comp's exact default cadence")

        XCTAssertEqual(
            ScheduleMonthView.hourMarks(range: (start: 5, end: 5)).count, 1,
            "a zero-width range still returns its single boundary mark, not an empty or crashing stride"
        )
        XCTAssertTrue(
            ScheduleMonthView.hourMarks(range: (start: 5, end: 4)).isEmpty,
            "an invalid (end before start) range returns no marks rather than trapping on a reversed stride"
        )
    }
}
