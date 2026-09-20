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
// normal) plus the calendar-permission BANNER fact (a separate overlay over
// the working board, never a screen state — reviewer ruling): the pure
// selection function, the permission fact, the banner flag, the rule-line
// grammar, and the copy pins that keep "empty" and "unreadable" two
// different sentences. Lives in this file rather than its own — same
// Schedule domain, and the project has no file-system-synchronized groups
// (a new test file means hand-editing project.pbxproj in four sections).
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

    // MARK: - The banner fact (pure)

    /// Calendar permission is an overlay over a working board, not a screen
    /// state (reviewer ruling): the banner shows in BOTH normal and empty
    /// when the permission fact holds, and never otherwise. The unreadable
    /// cell was left open by the reviewer; absent is the documented choice —
    /// the takeover already reports the graver fact (the screen cannot read
    /// its own store), the board the banner belongs above is not rendered
    /// there, and a calendar demand on top of that admission would rank the
    /// lesser fact over the graver one.
    func testCalendarPermissionBannerTable() {
        typealias Row = (
            state: ScheduleMonthView.DisplayState, missing: Bool,
            expected: Bool, because: String
        )
        let rows: [Row] = [
            (.normal, true, true,
             "permission missing over a working board is the banner's whole reason to exist"),
            (.empty, true, true,
             "the empty state keeps its Add CTA with the banner above it — suppressing the banner here hides the condition from exactly the first-run member the reviewer named"),
            (.unreadable, true, false,
             "no banner over the unreadable takeover — the screen already reports the graver fact (documented choice)"),
            (.normal, false, false, "permission held: no banner"),
            (.empty, false, false, "permission held on empty: no banner"),
            (.unreadable, false, false, "permission held on unreadable: no banner"),
        ]
        for row in rows {
            XCTAssertEqual(
                ScheduleMonthView.showsCalendarPermissionBanner(
                    displayState: row.state,
                    isCalendarPermissionMissing: row.missing
                ),
                row.expected,
                row.because
            )
        }

        // Never when sync is off — composed through the permission fact the
        // banner flag derives from: sync off means the fact is false
        // whatever the OS says, so no banner however hard access is denied.
        XCTAssertFalse(
            ScheduleMonthView.showsCalendarPermissionBanner(
                displayState: .normal,
                isCalendarPermissionMissing: ScheduleMonthView.isCalendarPermissionMissing(
                    syncEnabled: false,
                    authorizationStatus: .denied
                )
            ),
            "sync off: the member never asked for calendar sessions, so the banner must not show whatever the OS says"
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

    /// The permission banner reuses the calendar-connection idiom Settings
    /// already carries — ONE copy source. The title and action ARE the
    /// CalendarSync constants; only the body line is tab-specific, and it
    /// lives beside them, never in a second bank. The body carries BOTH
    /// exits: allow access again, or turn sync off — the member who revoked
    /// deliberately gets a stated way out of a persistent banner.
    func testPermissionBannerSharesTheSettingsCopySource() {
        XCTAssertEqual(CopyBank.CalendarSync.deniedTitle, "Calendar access is off.")
        XCTAssertEqual(CopyBank.CalendarSync.deniedPrimary, "Open Settings")
        XCTAssertEqual(
            CopyBank.CalendarSync.scheduleTabDeniedBody,
            "Calendar sync is on, but calendar access is off in iPhone Settings. Sessions from your calendar can't start until it's allowed again — or turn off Sync with Calendar in Tithe's Settings."
        )
        XCTAssertTrue(
            CopyBank.CalendarSync.scheduleTabDeniedBody.contains(CopyBank.CalendarSync.syncToggleLabel),
            "the second exit names the actual toggle — \(CopyBank.CalendarSync.syncToggleLabel) — verbatim, so the member can find it"
        )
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
}

// MARK: - HomeRefusalNoticeArmTests (hunt #21 and #13, 2026-09-20)

/// Hunt #21 and #13 (2026-09-20). Home's refusal notice hangs off
/// `.onChange(of: sessionService.lastStartRefusal)` (`HomeView.swift`, inside the redesign's
/// `#if REDESIGN_ENABLED` flag site), which does not fire when a second identical refusal leaves
/// the value unchanged; and a refused scheduled-block adoption (`ScheduleService.swift`) was a log
/// line. `SessionService.startSession` sets `.obligationOutstanding`
/// (`SessionService.swift:263`), so the block case rides the SAME notice once the re-arm exists —
/// the line is true for it ("Your Tithe is due. Reclaiming starts again once you move it.": the
/// block did not start, and the reason is the outstanding Tithe).
final class HomeRefusalNoticeArmTests: XCTestCase {

    /// *** NAMED MUTANT (refusal-notice-fires-once) — make the arm return nil whenever
    ///     `refusal == previous` (a "must differ" guard, reproducing hunt #21 inside the pure
    ///     function itself): dies on the second-refusal assertion. ***
    func test_aSecondIdenticalRefusalRaisesTheNoticeAgain() {
        var raised: [String] = []
        let arm = HomeView.refusalNoticeArm(previous: nil, refusal: .obligationOutstanding, count: 1, obligationOutstandingNow: true)
        XCTAssertEqual(arm, CopyBank.Obligation.refusalNotice); raised.append(arm!)
        XCTAssertEqual(HomeView.refusalNoticeArm(previous: .obligationOutstanding, refusal: .obligationOutstanding, count: 2, obligationOutstandingNow: true),
                       CopyBank.Obligation.refusalNotice, "the same refusal, a second time, still says so")
        XCTAssertNil(HomeView.refusalNoticeArm(previous: .obligationOutstanding, refusal: nil, count: 2, obligationOutstandingNow: true))
        XCTAssertEqual(raised.count, 1)
    }

    /// `.lifecycleInProgress` means a session lifecycle is already running — the member is
    /// looking at THAT session, not at Home — and `CopyBank.Obligation.refusalNotice` would be
    /// stating something untrue for it. The arm must stay silent for every refusal reason except
    /// the outstanding-Tithe one, no matter how many times it repeats.
    func test_aLifecycleInProgressRefusalStaysSilentNoMatterHowManyTimes() {
        XCTAssertNil(HomeView.refusalNoticeArm(previous: nil, refusal: .lifecycleInProgress, count: 1, obligationOutstandingNow: true))
        XCTAssertNil(HomeView.refusalNoticeArm(previous: .lifecycleInProgress, refusal: .lifecycleInProgress, count: 2, obligationOutstandingNow: true))
    }

    /// F9 (whole-plan review, 2026-09-20). `obligationOutstandingNow` decodes the whole ledger
    /// from `AppGroup.defaults` on the main thread — every setup-cover close and refusal change,
    /// even when `refusal != .obligationOutstanding` and the result is discarded. `@autoclosure`
    /// defers that decode into the guard's own short-circuit, so a refusal reason other than
    /// `.obligationOutstanding` never evaluates it at all.
    /// *** NAMED MUTANT (f9-autoclosure-dropped) — remove `@autoclosure` from
    ///     `obligationOutstandingNow`'s parameter: dies here (the flag flips for `.lifecycleInProgress`). ***
    func test_theLiveLedgerCheckIsNotEvaluatedForARefusalItCannotChangeTheAnswerFor() {
        var evaluated = false
        func flagAndReturn() -> Bool { evaluated = true; return true }
        _ = HomeView.refusalNoticeArm(previous: nil, refusal: .lifecycleInProgress, count: 1,
                                       obligationOutstandingNow: flagAndReturn())
        XCTAssertFalse(evaluated, "the ledger decode must not run when the refusal reason already rules the notice out")
    }

    // MARK: - Fix round 1, C2 (2026-09-20)
    //
    // The cover-close re-arm trusted `sessionService.lastStartRefusal` alone, which clears only
    // on a SUCCESSFUL start — never when the named obligation settles some other way (the Ledger,
    // Settings, a direct charity gift). Table: stale refusal + nothing outstanding now → no
    // notice; a successful-start's cleared refusal → no notice regardless of the live check; a
    // live obligation with a prior refusal → notice.

    /// *** NAMED MUTANT (c2-live-check-dropped) — drop `obligationOutstandingNow` from the arm's
    ///     guard (trust `refusal` alone again): dies on the settled-ledger assertion. ***
    func test_refusalNoticeArmRequiresBothARefusalReasonAndALiveObligation() {
        // stale refusal + nothing outstanding now (the obligation settled since the refusal) → silent
        XCTAssertNil(HomeView.refusalNoticeArm(previous: nil, refusal: .obligationOutstanding, count: 1, obligationOutstandingNow: false),
                     "refused → settle → open setup → Close must not restate a settled ledger as due")
        // cover closed after a SUCCESSFUL start (refusal cleared to nil) → silent, whatever the live check says
        XCTAssertNil(HomeView.refusalNoticeArm(previous: .obligationOutstanding, refusal: nil, count: 2, obligationOutstandingNow: true))
        // cover closed by Close with a live obligation and a prior refusal → notice
        XCTAssertEqual(HomeView.refusalNoticeArm(previous: .obligationOutstanding, refusal: .obligationOutstanding, count: 2, obligationOutstandingNow: true),
                       CopyBank.Obligation.refusalNotice)
    }

    /// I4. A source pin that the setup cover's dismissal path really calls the re-check — the
    /// table tests above pass even with the whole `.onChange(of: showingSetup)` view block
    /// deleted, since they call `HomeView.refusalNoticeArm` directly. Comment-stripped scan, house
    /// convention (`RedesignSourceScan`), so a doc comment cannot satisfy it.
    /// *** NAMED MUTANT (i4-cover-close-unwired) — delete the `.onChange(of: showingSetup)` block
    ///     from `HomeView.swift`: dies here. ***
    func test_theSetupCoverCloseReallyCallsTheReArm() throws {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Home/HomeView.swift"))
        guard let range = code.range(of: ".onChange(of: showingSetup) { _, isShowing in") else {
            return XCTFail("the setup-cover-close observer is missing from HomeView.swift")
        }
        let body = String(code[range.upperBound...].prefix(500))
        XCTAssertTrue(body.contains("Self.refusalNoticeArm("), "the cover's close must call the re-arm")
        XCTAssertTrue(body.contains("obligationOutstandingNow: Self.obligationOutstandingNow()"),
                      "and must pass the LIVE check, not the stale refusal value alone (C2)")
    }

    // MARK: - Fix round 1, C3 (2026-09-20)
    //
    // The `lastAdoptionRefusalAt` breadcrumb has no expiry of its own. Table: fresh breadcrumb
    // (just under the cap) → recent; a breadcrumb exactly at or past the 24h cap → stale.

    /// *** NAMED MUTANT (c3-cap-off-by-one) — change `<` to `<=` in `adoptionRefusalIsRecent`:
    ///     dies on the exactly-at-the-cap assertion. ***
    func test_adoptionRefusalIsRecentAtTheTwentyFourHourBoundary() {
        let recordedAt = Date(timeIntervalSince1970: 1_000_000)
        XCTAssertTrue(HomeView.adoptionRefusalIsRecent(recordedAt: recordedAt,
                                                        now: recordedAt.addingTimeInterval(HomeView.adoptionRefusalStaleAfter - 1)),
                      "a breadcrumb just under 24h old is still recent")
        XCTAssertFalse(HomeView.adoptionRefusalIsRecent(recordedAt: recordedAt,
                                                         now: recordedAt.addingTimeInterval(HomeView.adoptionRefusalStaleAfter)),
                       "a breadcrumb exactly 24h old answers for nothing trustworthy any more")
        XCTAssertFalse(HomeView.adoptionRefusalIsRecent(recordedAt: recordedAt,
                                                         now: recordedAt.addingTimeInterval(HomeView.adoptionRefusalStaleAfter + 3600)),
                       "well past the cap is certainly stale")
    }
}
