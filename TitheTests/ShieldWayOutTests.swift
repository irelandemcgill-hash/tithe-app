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
final class ShieldWayOutTests: XCTestCase {
    private var cal: Calendar = { var c = Calendar(identifier: .gregorian); c.timeZone = TimeZone(identifier: "America/New_York")!; return c }()
    private func date(_ s: String) -> Date { let f = ISO8601DateFormatter(); f.timeZone = cal.timeZone; return f.date(from: s)! }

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
