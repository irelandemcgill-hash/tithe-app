import XCTest
@testable import Tithe

/// SEAM: the whole screen edits ONE value. If the draft can hold a state the
/// engine cannot honor — a method with no destination, a window that ends
/// before it starts, an empty app selection — the screen can offer a session
/// that fails at the chokepoint. These pins make those states unrepresentable
/// or refused, in the draft, before any view exists.
final class TermsDraftTests: XCTestCase {

    func testAWindowThatEndsBeforeItStartsIsNotCommittable() {
        let start = Date(timeIntervalSince1970: 36_000)
        let draft = TermsDraft.fixture(start: start, end: start.addingTimeInterval(-60))
        XCTAssertEqual(draft.commitBlocker, .windowInverted,
                       "a window that ends before it starts must be refused, not silently reordered")
    }

    func testAnEmptySelectionBlocksTheBeginAction() {
        let draft = TermsDraft.fixture(meetsShieldRequirement: false)
        XCTAssertEqual(draft.commitBlocker, .noAppsSelected,
                       "starting with nothing shielded is the P0-1 class — the draft refuses it")
    }

    func testDurationIsDerivedFromTheWindowNeverStored() {
        let start = Date(timeIntervalSince1970: 36_000)
        let draft = TermsDraft.fixture(start: start, end: start.addingTimeInterval(90 * 60))
        XCTAssertEqual(draft.durationMinutes, 90,
                       "duration is a function of the window; storing both invites disagreement")
    }

    func testAValidDraftHasNoBlocker() {
        XCTAssertNil(TermsDraft.fixture().commitBlocker)
    }

    func testTheMethodOrderIsTheRuledOrder() {
        XCTAssertEqual(TermsDraft.selectableMethods, TitheMethod.allCases,
                       "R3/§2.1: Future -> Fitness -> Philanthropy, one source (TitheMethod.allCases)")
    }

    // MARK: - Weekday convention

    /// NOT a pin on `TermsDraft` — this test references no app symbol at all.
    /// It records Foundation's own weekday numbering (1 = Sunday) in one place,
    /// pinned to UTC so the fact is machine-independent. Verified by
    /// experiment: an explicit `TermsDraft` init that shifted `repeatDays` by
    /// -1 left this test passing; only
    /// `testRepeatDaysStayInTheOneToSevenBandCalendarCanMatch` below — which
    /// asserts a DRAFT'S STORED days survive as Calendar-derived values —
    /// caught the drift. Read this test as documentation of the convention
    /// this file relies on, not as a guard on the app re-basing it.
    func testRepeatDaysUseTheCalendarWeekdayConvention() throws {
        // 1970-01-04 00:00 UTC was a Sunday.
        //
        // The calendar is pinned to UTC deliberately. Read in the host's zone,
        // this instant is still Saturday the 3rd on any machine west of UTC —
        // the unpinned form failed here with ("7") is not equal to ("1") on an
        // America/New_York host, which is a fact about the TEST's timezone, not
        // about the app's convention. Pinning the zone keeps the assertion
        // pointed at Foundation's weekday numbering, which is the thing this
        // guards, and keeps it machine-independent in CI.
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "UTC"))
        let sunday = Date(timeIntervalSince1970: 3 * 86_400)
        let expected = calendar.component(.weekday, from: sunday)
        XCTAssertEqual(expected, 1, "the Sunday chip's stored value is Calendar's, not an app-local index")
    }

    /// The values survive as-is: Task 5 hands them to `FocusSchedule.dayOfWeek`
    /// verbatim, and `HomeView` matches that against `Calendar.component(.weekday:)`,
    /// which never returns 0. A 0-based Sunday would match no day, forever.
    func testRepeatDaysStayInTheOneToSevenBandCalendarCanMatch() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "UTC"))
        let sunday = calendar.component(.weekday, from: Date(timeIntervalSince1970: 3 * 86_400))
        XCTAssertEqual(sunday, 1, "the Sunday chip stores what Calendar reports, not a 0-based index")

        let draft = TermsDraft.fixture(repeatDays: [sunday, 3, 5])
        XCTAssertEqual(draft.repeatDays.sorted(), [1, 3, 5],
                       "stored verbatim — Task 5 is a pass-through, not a conversion")
        XCTAssertTrue(draft.repeatDays.allSatisfy { (1...7).contains($0) },
                      "0 is not a weekday Calendar can ever produce; such a schedule would silently never fire")
    }

    // MARK: - Short windows

    func testAWindowUnderOneMinuteIsNotCommittable() {
        let start = Date(timeIntervalSince1970: 36_000)
        let draft = TermsDraft.fixture(start: start, end: start.addingTimeInterval(59))
        XCTAssertEqual(draft.durationMinutes, 0, "59 seconds truncates to 0 minutes")
        XCTAssertEqual(draft.commitBlocker, .windowTooShort,
                       "startSession has no duration guard — 0 minutes would start a consequenced session with no time")
    }

    func testAOneMinuteWindowIsCommittable() {
        let start = Date(timeIntervalSince1970: 36_000)
        let draft = TermsDraft.fixture(start: start, end: start.addingTimeInterval(60))
        XCTAssertNil(draft.commitBlocker, "exactly one minute is the shortest honorable session, not a refusal")
    }

    /// M4: the rounding rule is chosen, not incidental — truncate, never round
    /// up, so a session is never sold as longer than the window drawn.
    func testDurationTruncatesRatherThanRoundingUp() {
        let start = Date(timeIntervalSince1970: 36_000)
        let draft = TermsDraft.fixture(start: start, end: start.addingTimeInterval(119))
        XCTAssertEqual(draft.durationMinutes, 1,
                       "119 seconds is 1 minute, not 2 — truncation toward zero is the rule")
    }

    // MARK: - Destination

    func testAMethodWithNoResolvedDestinationIsNotCommittable() {
        let draft = TermsDraft.fixture(method: .cause, hasDestination: false)
        XCTAssertEqual(draft.commitBlocker, .methodMissingDestination,
                       "a consequence with nowhere to land must not be offerable")
    }

    func testAWellbeingDraftWithNoGoalIsNotCommittable() {
        let draft = TermsDraft.fixture(method: .wellbeing, fitnessGoal: nil)
        XCTAssertEqual(draft.commitBlocker, .methodMissingDestination,
                       "for wellbeing the goal IS the destination — there is no account or charity to land in")
    }

    func testAWellbeingDraftWithAGoalIsCommittable() {
        let goal = FitnessDraftGoal(type: .steps, target: 8_000)
        let draft = TermsDraft.fixture(method: .wellbeing, fitnessGoal: goal)
        XCTAssertNil(draft.commitBlocker)
        XCTAssertEqual(draft.fitnessGoal?.target, 8_000,
                       "named target to match FitnessGoal.target, which Task 7 converts into")
    }

    /// The money figure must survive a round trip through the wellbeing path:
    /// the method picker lets a member move between paths, and Future ->
    /// Wellbeing -> Future must not forget the stake they already set.
    func testSwitchingMethodsKeepsBothPathsFigures() {
        let goal = FitnessDraftGoal(type: .steps, target: 8_000)
        var draft = TermsDraft.fixture(method: .future, amount: 25, fitnessGoal: goal)
        draft.method = .wellbeing
        draft.method = .future
        XCTAssertEqual(draft.amount, 25, "toggling away and back must not discard the amount")
        XCTAssertEqual(draft.fitnessGoal, goal, "nor the fitness goal")
    }

    // MARK: - Precedence

    /// M3: the order decides which copy the disabled button shows. Nothing else
    /// pins it, so a reorder would silently change the message the member reads.
    func testTheWindowBlockerOutranksTheSelectionBlocker() {
        let start = Date(timeIntervalSince1970: 36_000)
        let draft = TermsDraft.fixture(start: start, end: start.addingTimeInterval(-60),
                                       meetsShieldRequirement: false)
        XCTAssertEqual(draft.commitBlocker, .windowInverted,
                       "window inversion is reported before the empty selection — the button's copy depends on this order")
    }

    /// `.windowTooShort` was inserted between `.windowInverted` and
    /// `.noAppsSelected` with nothing pinning ITS rank in the chain — swap it
    /// below `.noAppsSelected` and the disabled-button copy silently changes
    /// for a sub-minute empty draft, with no other test failing.
    func testTheShortWindowBlockerOutranksTheSelectionBlocker() {
        let start = Date(timeIntervalSince1970: 36_000)
        let draft = TermsDraft.fixture(start: start, end: start.addingTimeInterval(59),
                                       meetsShieldRequirement: false)
        XCTAssertEqual(draft.commitBlocker, .windowTooShort,
                       "a sub-minute window is reported before the empty selection — reorder past .noAppsSelected and this fails")
    }
}

extension TermsDraft {
    /// Shared fixture. Not `private`: Task 5 reuses it, and a second fixture
    /// shape is exactly what the plan warned against.
    static func fixture(
        method: TitheMethod = .future,
        amount: Double = 25,
        fitnessGoal: FitnessDraftGoal? = nil,
        hasDestination: Bool = true,
        start: Date = Date(timeIntervalSince1970: 36_000),
        end: Date = Date(timeIntervalSince1970: 36_000 + 5_400),
        meetsShieldRequirement: Bool = true,
        repeatDays: Set<Int> = []
    ) -> TermsDraft {
        TermsDraft(method: method, amount: amount, fitnessGoal: fitnessGoal,
                   hasDestination: hasDestination,
                   windowStart: start, windowEnd: end,
                   meetsShieldRequirement: meetsShieldRequirement,
                   shieldDuringCalendarEvents: true, repeatDays: repeatDays)
    }
}
