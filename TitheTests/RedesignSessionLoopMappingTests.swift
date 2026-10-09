import XCTest
@testable import Tithe

/// Part 2 plan 5, Task 1. Every fixture string the router draws for the session-loop nodes
/// (`ScreenFixtures.swift:279-341`) is a row here against the live mapping, so a seeded route
/// through the real cover reproduces the fixture route (ruling L12), plus the edge rows and the
/// PROPOSED forms (P-1 to P-4) the founder reviews in the packet.
final class RedesignSessionLoopMappingTests: XCTestCase {

    private let utc = TimeZone(identifier: "UTC")!
    private var utcCalendar: Calendar { var c = Calendar(identifier: .gregorian); c.timeZone = utc; return c }

    private func date(hour: Int, minute: Int = 0) -> Date {
        var calendar = Calendar(identifier: .gregorian); calendar.timeZone = utc
        return calendar.date(from: DateComponents(year: 2025, month: 8, day: 28, hour: hour, minute: minute))!
    }

    // MARK: - commitReview

    /// Step 3, Task 5 (DATED CORRECTION, 2026-09-30): P-158 replaces the spelled-out hours (P-1).
    func test_reviewHeadlineIsTheFmtDurLength() {
        XCTAssertEqual(RedesignSessionLoopMapping.reviewHeadline(durationMinutes: 120), ScreenFixtures.commitReviewHeadline)
        XCTAssertEqual(RedesignSessionLoopMapping.reviewHeadline(durationMinutes: 120), "2h. Reclaim them.")
        XCTAssertEqual(RedesignSessionLoopMapping.reviewHeadline(durationMinutes: 150), "2h 30m. Reclaim them.")
        XCTAssertEqual(RedesignSessionLoopMapping.reviewHeadline(durationMinutes: 25), "25m. Reclaim them.")
    }

    func test_reviewCellsReproduceTheFixtureRow() {
        let cells = RedesignSessionLoopMapping.reviewCells(
            start: date(hour: 20), durationMinutes: 120, shieldedCount: ScreenFixtures.shieldedAppCount,
            method: .future, amount: 25, fitnessTarget: 1_500, goalType: .steps,
            destination: ScreenFixtures.homeDestination, timeZone: utc)
        XCTAssertEqual(cells, ScreenFixtures.commitReviewCells)
        XCTAssertEqual(cells.map(\.value), ["8:00 PM to 10:00 PM", "14 apps", "$25", "Chase Savings"])
    }

    func test_reviewCellsOnFitnessShowTheGoalInNativeUnits() {
        let cells = RedesignSessionLoopMapping.reviewCells(
            start: date(hour: 9, minute: 30), durationMinutes: 90, shieldedCount: 1,
            method: .wellbeing, amount: 25, fitnessTarget: 1_500, goalType: .steps,
            destination: "Chase Savings", timeZone: utc)
        XCTAssertEqual(cells.map(\.value), ["9:30 AM to 11:00 AM", "1 app", "1,500 steps", "Apple Health"])
    }

    func test_timeRangeCrossesMidnightInTwelveHourForm() {
        XCTAssertEqual(RedesignSessionLoopMapping.timeRange(start: date(hour: 23), durationMinutes: 120, timeZone: utc), "11:00 PM to 1:00 AM")
    }

    // MARK: - shield

    func test_shieldStringsReproduceTheFixture() {
        XCTAssertEqual(RedesignSessionLoopMapping.sessionName(scheduleLabel: nil, now: date(hour: 19), calendar: utcCalendar), ScreenFixtures.shieldSessionName)
        XCTAssertEqual(RedesignShieldFlow.dialLabel(remainingSeconds: 72 * 60), ScreenFixtures.shieldClockLabel)
    }

    func test_sessionNameFollowsTheClockUnlessAScheduleLabelExists() {   // P-2
        XCTAssertEqual(RedesignSessionLoopMapping.sessionName(scheduleLabel: nil, now: date(hour: 5), calendar: utcCalendar), "Morning")
        XCTAssertEqual(RedesignSessionLoopMapping.sessionName(scheduleLabel: nil, now: date(hour: 11, minute: 59), calendar: utcCalendar), "Morning")
        XCTAssertEqual(RedesignSessionLoopMapping.sessionName(scheduleLabel: nil, now: date(hour: 12), calendar: utcCalendar), "Afternoon")
        XCTAssertEqual(RedesignSessionLoopMapping.sessionName(scheduleLabel: nil, now: date(hour: 17), calendar: utcCalendar), "Evening")
        XCTAssertEqual(RedesignSessionLoopMapping.sessionName(scheduleLabel: nil, now: date(hour: 22), calendar: utcCalendar), "Night")
        XCTAssertEqual(RedesignSessionLoopMapping.sessionName(scheduleLabel: nil, now: date(hour: 3), calendar: utcCalendar), "Night")
        XCTAssertEqual(RedesignSessionLoopMapping.sessionName(scheduleLabel: " Deep work ", now: date(hour: 3), calendar: utcCalendar), "Deep work")
        XCTAssertEqual(RedesignSessionLoopMapping.sessionName(scheduleLabel: "  ", now: date(hour: 3), calendar: utcCalendar), "Night")
    }

    /// Step 2 (her durations rule, 2026-09-29): "Durations read "1h 27m", or "42m" under an hour.
    /// Wherever a member reads time left, never use a clock-style countdown like "1:27"." The S5
    /// dial's time left goes through `RedesignShieldFlow.dialLabel`; `clockLabel` ("1:27") is
    /// deleted, with its old pin `test_clockLabelPadsMinutesAndDropsSeconds`.
    ///
    /// *** NAMED MUTANT `9-dial-clock`: restore `clockLabel` and have `dialLabel` return it; dies
    /// on the first two assertions ("1:27", "0:42"). ***
    func test_theShieldDialReadsADurationNeverAClock() {
        XCTAssertEqual(RedesignShieldFlow.dialLabel(remainingSeconds: 5_220), "1h 27m")
        XCTAssertEqual(RedesignShieldFlow.dialLabel(remainingSeconds: 2_520), "42m")
        // Step 2, Task 10 (controller ruling on Task 9's review): time left rounds UP to the minute.
        XCTAssertEqual(RedesignShieldFlow.dialLabel(remainingSeconds: 62 * 60 + 59), "1h 3m", "time left rounds up")
        XCTAssertEqual(RedesignShieldFlow.dialLabel(remainingSeconds: 3_600), "1h")
        XCTAssertEqual(RedesignShieldFlow.dialLabel(remainingSeconds: -5), "0m", "never negative")
        XCTAssertFalse(ScreenFixtures.shieldClockLabel.contains(":"), "the fixture dial reads a duration too")
    }

    /// Step 2, Task 10 (controller ruling, carried from Task 9's review). "Time-left surfaces
    /// round UP to the whole minute so a running shield never reads "0m left to reclaim"."
    /// Elapsed and reclaimed figures keep rounding down (`durationLabel`, `fmtDur`).
    ///
    /// *** NAMED MUTANT `10-time-left-floor`: `timeLeftLabel` floors (`fmtDur(seconds)`); the
    /// 59 s and 61 s rows die. ***
    func test_timeLeftRoundsUpToTheMinuteAndElapsedStillRoundsDown() {
        XCTAssertEqual(RedesignShieldFlow.dialLabel(remainingSeconds: 59), "1m", "a running shield never reads 0m")
        XCTAssertEqual(RedesignShieldFlow.dialLabel(remainingSeconds: 60), "1m")
        XCTAssertEqual(RedesignShieldFlow.dialLabel(remainingSeconds: 61), "2m")
        XCTAssertEqual(RedesignShieldFlow.dialLabel(remainingSeconds: 5_220), "1h 27m")
        XCTAssertEqual(RedesignShieldFlow.dialLabel(remainingSeconds: 0), "0m", "at zero the session has ended")
        XCTAssertEqual(RedesignSessionLoopMapping.durationLabel(seconds: 59), "0m", "elapsed keeps rounding down")
        XCTAssertEqual(RedesignSessionLoopMapping.durationLabel(seconds: 61), "1m", "elapsed keeps rounding down")
    }

    /// Step 2, Task 10 fix round 1 (controller ruling): E2's "still yours" and the fitness exit's
    /// remaining time are time left too, and read `RedesignExitChain.remainingLabel`, which rounds up.
    ///
    /// *** NAMED MUTANT `10r1-exit-floor`: `remainingLabel` returns `durationLabel` (floor); dies. ***
    func test_theExitChainsTimeLeftRoundsUp() throws {
        XCTAssertEqual(RedesignExitChain.remainingLabel(seconds: 30), "1m")
        XCTAssertEqual(RedesignExitChain.remainingLabel(seconds: 61), "2m")
        XCTAssertEqual(RedesignExitChain.remainingLabel(seconds: 3 * 3_600), "3h")
        let code = RedesignSourceScan.codeOnly(
            try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/Integration/RedesignExitChain.swift"))
        // 2026-09-30 (step 3, M1): the board's E6 draws no time left, so E2 is the one reader.
        XCTAssertEqual(code.components(separatedBy: "remainingLabel: remainingLabel(seconds: sessionService.remainingSeconds)").count - 1, 1,
                       "E2 reads the rounded-up label")
        XCTAssertFalse(code.contains("durationLabel(seconds: sessionService.remainingSeconds)"))
    }


    // MARK: - commitUnlock (addendum 48 reverses ruling L7: the tiles project the hero figure)

    /// Step 3 picture fixes, T5 (her review, addendum 48). The tiles project what the member has
    /// ACTUALLY reclaimed, the hero figure, × 4 and × 52. 2026-09-30 correction: ruling L7 had them
    /// project the full length (38m of a 2h hour read "8h" / "104h"); her review reverses it, so the
    /// old `XCTAssertNotEqual(labels.month, fmtDur(38 * 60 * 4))` row is retired, not inverted in place.
    ///
    /// *** NAMED MUTANT `fixb-t5-duration`: project the length (`durationMinutes`) again; the 38m row dies. ***
    /// *** NAMED MUTANT `fixb-t5-no-zero-guard`: drop the zero guard (R2); the 60 s row dies. ***
    /// *** NAMED MUTANT `fixb-t5-seconds`: project the raw seconds, not the hero's minutes; the 38m 5s row dies. ***
    func test_unlockTilesProjectTheReclaimedFigure() {
        let labels = RedesignSessionLoopMapping.unlockLabels(elapsedSeconds: 38 * 60)
        XCTAssertEqual(labels.reclaimed, "38m")
        XCTAssertEqual(labels.month, "2h 32m")
        XCTAssertEqual(labels.year, "32h 56m")
        XCTAssertEqual(labels.yearHours, "32")
        XCTAssertEqual(labels.reclaimed, ScreenFixtures.commitUnlockReclaimedLabel)
        XCTAssertEqual(labels.month, ScreenFixtures.commitUnlockMonthLabel)
        XCTAssertEqual(labels.year, ScreenFixtures.commitUnlockYearLabel)
        XCTAssertEqual(labels.yearHours, ScreenFixtures.commitUnlockYearHoursLabel)

        // The tiles multiply the whole minutes the hero shows: a live clock a few seconds past 38
        // minutes still reads "32h 56m", never "33h" beside "38m".
        XCTAssertEqual(RedesignSessionLoopMapping.unlockLabels(elapsedSeconds: 38 * 60 + 5), labels)
        XCTAssertEqual(RedesignSessionLoopMapping.unlockLabels(elapsedSeconds: 38 * 60 + 59), labels)

        // R2: while the year rounds to 0 h, no tile and no P-157 line (no zero-value cell).
        let firstMinute = RedesignSessionLoopMapping.unlockLabels(elapsedSeconds: 60)
        XCTAssertEqual(firstMinute, .init(reclaimed: "1m", month: nil, year: nil, yearHours: nil))
        XCTAssertNil(RedesignSessionLoopMapping.unlockLabels(elapsedSeconds: 119).yearHours)
        XCTAssertEqual(RedesignSessionLoopMapping.unlockLabels(elapsedSeconds: 0),
                       .init(reclaimed: "0m", month: nil, year: nil, yearHours: nil))
        XCTAssertEqual(RedesignSessionLoopMapping.unlockLabels(elapsedSeconds: -5).reclaimed, "0m")
        // Two whole minutes is the first hero whose year reaches a whole hour: the projection shows.
        XCTAssertEqual(RedesignSessionLoopMapping.unlockLabels(elapsedSeconds: 120),
                       .init(reclaimed: "2m", month: "8m", year: "1h 44m", yearHours: "1"))
    }

    /// Step 3, Task 9 (P-157, Q10). E1's line quotes the year tile in whole hours, rounded down as
    /// the board rounds "28h 36m" to "28 hours" (never up to an hour not yet reclaimed). T5: the
    /// year is now the reclaimed figure × 52, so 33 minutes reclaimed is the board's "28 hours".
    ///
    /// *** NAMED MUTANT `s3t9-hours-nearest`: round to the nearest hour (33 min a week reads 29); dies. ***
    func test_unlockLineQuotesTheYearTileInWholeHours() {
        let board = RedesignSessionLoopMapping.unlockLabels(elapsedSeconds: 33 * 60)
        XCTAssertEqual(board.year, "28h 36m")
        XCTAssertEqual(board.yearHours, "28")
        XCTAssertEqual(ScreenFixtures.commitUnlockYearHoursLabel, "32")
        XCTAssertEqual(RedesignSessionLoopMapping.unlockLabels(elapsedSeconds: 90 * 60).yearHours, "78")
        XCTAssertEqual(RedesignSessionLoopMapping.unlockLabels(elapsedSeconds: 120 * 60).yearHours, "104")
    }

    /// Step 3, Task 9 (P-126, Q12). E3's primary names the path's verb: a gift is given.
    ///
    /// *** NAMED MUTANT `s3t9-act`: `.cause` answers `.move`; dies. ***
    func test_exitConfirmActIsGiveOnlyForACause() {
        XCTAssertEqual(RedesignSessionLoopMapping.exitConfirmAct(method: .cause), .give)
        XCTAssertEqual(RedesignSessionLoopMapping.exitConfirmAct(method: .future), .move)
        XCTAssertEqual(RedesignSessionLoopMapping.exitConfirmAct(method: .wellbeing), .move)
        XCTAssertEqual(RedesignSessionLoopMapping.exitConfirmAct(method: nil), .move)
    }

    // MARK: - exit chain and completion

    func test_exitChainFiguresReproduceTheFixture() {
        XCTAssertEqual(RedesignSessionLoopMapping.durationLabel(seconds: 3 * 3_600), ScreenFixtures.sessionRemainingLabel)
        XCTAssertEqual(RedesignSessionLoopMapping.durationLabel(seconds: 3 * 3_600), ScreenFixtures.sessionDurationLabel)
        XCTAssertEqual(RedesignSessionLoopMapping.amountLabel(amount: 25), ScreenFixtures.futureAmountLabel)
        XCTAssertEqual(RedesignSessionLoopMapping.amountLabel(amount: 12.5), "$12.50")
        XCTAssertEqual(RedesignSessionLoopMapping.durationLabel(seconds: -30), "0m")
    }

    /// Step 3, Task 2 (P-127, P-156; her "never hard-code Future or your savings", addendum 36).
    /// The E3 line names the ONE resolved destination, so the fixture table's Future row is the
    /// resolver's account name, not "your savings".
    ///
    /// *** NAMED MUTANT `s3t2-savings`: the Future arm returns "Into your savings, moved by you."; dies. ***
    func test_exitConfirmHeadlineByPathMatchesTheFixtureTable() {
        XCTAssertEqual(RedesignSessionLoopMapping.exitConfirmHeadline(method: .future, destination: ScreenFixtures.homeDestination),
                       ScreenFixtures.exitConfirmHeadline(for: .future))
        XCTAssertEqual(ScreenFixtures.exitConfirmHeadline(for: .future), "Into Chase Savings, moved by you.")
        XCTAssertEqual(RedesignSessionLoopMapping.exitConfirmHeadline(method: .cause, destination: "American Red Cross"),
                       ScreenFixtures.exitConfirmHeadline(for: .philanthropy))
        XCTAssertEqual(RedesignSessionLoopMapping.exitConfirmHeadline(method: .wellbeing, destination: "Chase Savings"),
                       ScreenFixtures.exitConfirmHeadline(for: .fitness))
        XCTAssertEqual(RedesignSessionLoopMapping.exitConfirmHeadline(method: nil, destination: DestinationNaming.noAccountFallback),
                       "Into your financial future, moved by you.")
        XCTAssertEqual(RedesignSessionLoopMapping.exitConfirmHeadline(method: .cause, destination: "Feeding America"),
                       "To Feeding America, given by you.")
    }

    /// Step 3, Task 2. The exit chain's destination (E3's line and E4's headline) is
    /// `DestinationNaming.destination` over the same names Home reads, for every money method and
    /// every name combination; Fitness names its path (the resolver has no Fitness arm).
    ///
    /// *** NAMED MUTANT `s3t2-future-fallback`: a blank linked name falls back to the path name "Future"; dies. ***
    func test_theExitChainsDestinationIsTheResolvers() {
        let names: [String?] = [nil, "", "  ", "Ally Bank Savings", "Rainy day fund"]
        for method in [TitheMethod.future, .cause, nil] as [TitheMethod?] {
            for cause in names { for linked in names { for member in names {
                XCTAssertEqual(
                    RedesignSessionLoopMapping.confirmDestination(method: method, causeName: cause,
                                                                  linkedAccountName: linked, memberName: member),
                    DestinationNaming.destination(method: method, causeName: cause, linkedAccountName: linked, memberName: member))
            } } }
        }
        XCTAssertEqual(RedesignSessionLoopMapping.confirmDestination(method: .future, causeName: nil,
                                                                     linkedAccountName: "", memberName: nil),
                       "your financial future")
        XCTAssertEqual(RedesignSessionLoopMapping.confirmDestination(method: .future, causeName: nil,
                                                                     linkedAccountName: nil, memberName: "Rainy day fund"),
                       "Rainy day fund")
        XCTAssertEqual(RedesignSessionLoopMapping.confirmDestination(method: .wellbeing, causeName: nil,
                                                                     linkedAccountName: nil, memberName: nil), "Fitness")
    }

    // MARK: - carried block

    /// RETIRED 2026-09-30 (B2 review minor): the carriedBlock tests went with `carriedBlock`; E8's
    /// rows and E8c's line are pinned by `test_aCompoundGoalDrawsEachGoalStillShortAndNoOther` and
    /// `test_noGoalShortDrawsNothingOnE8OrE8c`.
    func test_noGoalShortDrawsNothingOnE8OrE8c() {
        typealias C = RedesignSessionLoopMapping.FitnessComponent
        let met = [C(type: .steps, target: 8_000, current: 9_000), C(type: .exerciseMinutes, target: 30, current: 30)]
        XCTAssertEqual(RedesignSessionLoopMapping.carriedRows(components: met), [], "never a met goal's row")
        // DATED CORRECTION 2026-10-01 (her handoff): E8c reads carriedRows; passedLine is retired.
        XCTAssertEqual(RedesignSessionLoopMapping.carriedRows(components: [C(type: .steps, target: 0, current: 0)]), [])
    }


    // RETIRED 2026-10-01 (her handoff, addendum 56): E8c draws the delivered figure as its hero (pinned by test_e8cFollowsHerHandoff), so passedLine and its test are gone. Mutant s3t14-passed's job passes to e8c-no-hero.

    /// B1 review minor (2026-09-30): E8's "steps delivered" line is H11 Carried's composition.
    ///
    /// *** NAMED MUTANT `e8-caption`: `deliveredLabel` drops the unit; dies. ***
    func test_e8DeliveredLineIsBuiltAsH11Carried() {
        XCTAssertEqual(RedesignSessionLoopMapping.deliveredLabel(goalType: .steps), ScreenFixtures.carriedDeliveredCaption)
        XCTAssertEqual(RedesignSessionLoopMapping.deliveredLabel(goalType: .exerciseMinutes), "min delivered")
        XCTAssertEqual(RedesignSessionLoopMapping.targetFigure(target: 1_500), ScreenFixtures.carriedTargetFigure)
    }

    func test_windowLineSingularAndClosed() {   // P-3
        XCTAssertEqual(RedesignSessionLoopMapping.windowLine(daysLeft: 2), "2 days remaining")
        XCTAssertEqual(RedesignSessionLoopMapping.windowLine(daysLeft: 1), "1 day remaining")
        XCTAssertEqual(RedesignSessionLoopMapping.windowLine(daysLeft: 0), "Closed")
        XCTAssertEqual(RedesignSessionLoopMapping.windowLine(daysLeft: -3), "Closed")
    }

    func test_daysLeftCountsDownFromTheCarryForwardWindow() {
        let start = date(hour: 9)
        XCTAssertEqual(RedesignSessionLoopMapping.daysLeft(debtStart: start, now: start), 2)
        XCTAssertEqual(RedesignSessionLoopMapping.daysLeft(debtStart: start, now: start.addingTimeInterval(86_400 + 60)), 1)
        XCTAssertEqual(RedesignSessionLoopMapping.daysLeft(debtStart: start, now: start.addingTimeInterval(5 * 86_400)), 0)
    }

    /// Final fix wave (2026-09-30): `carryValue` retired with its rows (no caller outside tests).
    func test_targetInNativeUnits() {
        XCTAssertEqual(RedesignSessionLoopMapping.targetLabel(target: 30, goalType: .exerciseMinutes), "30 min")
    }

    // MARK: - conseqConfirm (ruling L11)

    /// 2026-09-30 (B3 fix round): the prototype headline ("$25 to American Red Cross.") is retired
    /// with the board's E4; the destination rows stand.
    func test_confirmHeadlineReproducesTheFixtureAndProposesTheFutureForm() {
        XCTAssertEqual(RedesignSessionLoopMapping.confirmDestination(method: .cause, causeName: "American Red Cross",
                                                                     linkedAccountName: nil, memberName: nil),
                       "American Red Cross")
        XCTAssertEqual(RedesignSessionLoopMapping.confirmDestination(method: .future, causeName: nil,
                                                                     linkedAccountName: "Ally Bank Savings", memberName: nil),
                       "Ally Bank Savings")   // P-4
    }

    // MARK: - fitnessExit choice (G14)

    /// Step 3, M1 / Task 12 (REWRITTEN 2026-09-30: the two-card deck and its index retired with
    /// the prototype node). E6's lines at the board's figures, the card order, and the CTA acting
    /// on the selected card.
    func test_fitnessExitLabelsReproduceTheBoardAndTheCardsKeepItsOrder() throws {
        let board = try XCTUnwrap(RedesignSessionLoopMapping.fitnessExitLabels(target: 8_000, current: 3_200, goalType: .steps))
        XCTAssertEqual(board.delivered, ScreenFixtures.fitnessExitDeliveredLine)
        XCTAssertEqual(board.moveNow, ScreenFixtures.fitnessExitMoveNowLine)
        XCTAssertEqual(board.carry, ScreenFixtures.fitnessExitCarryLine)
        XCTAssertEqual(board.delivered, "3,200 of 8,000 steps delivered.")
        XCTAssertEqual(board.moveNow, "Apps stay shielded until 8,000 steps.")
        // 2026-09-30 (picture fixes T7, her ruling 5 in addendum 48): the per-day figure carries its
        // unit, so a single steps goal reads "2,400 steps a day", never a bare "2,400 a day".
        //
        // *** NAMED MUTANT `fixb-t7-bare-steps`: the single-steps special case back (bare figure); dies. ***
        XCTAssertEqual(board.carry, "2,400 steps a day for the next 2 days.")
        XCTAssertEqual(board.carry, String(format: FitnessExitScreen.Copy.carryLineFormat, "2,400 steps", "2"))
        // The FINAL strings verbatim for one steps goal.
        XCTAssertEqual(board.delivered, String(format: FitnessExitScreen.Copy.deliveredFormat, "3,200", "8,000"))
        XCTAssertEqual(board.moveNow, String(format: FitnessExitScreen.Copy.moveNowLineFormat, "8,000"))
        // Another unit never reads "steps" (the derived form, reported for her word).
        let minutes = try XCTUnwrap(RedesignSessionLoopMapping.fitnessExitLabels(target: 30, current: 10, goalType: .exerciseMinutes))
        XCTAssertEqual(minutes.delivered, "10 of 30 min delivered.")
        XCTAssertEqual(minutes.moveNow, "Apps stay shielded until 30 min.")
        XCTAssertEqual(minutes.carry, "10 min a day for the next 2 days.")
        XCTAssertEqual(FitnessExitScreen.Card.allCases, [.moveNow, .carryForward])
        XCTAssertEqual(FitnessExitScreen.Metrics.defaultCard, .carryForward, "the board draws Carry it forward selected")
        XCTAssertEqual(FitnessExitScreen.choice(for: .moveNow), .moveNow)
        XCTAssertEqual(FitnessExitScreen.choice(for: .carryForward), .carryForward)
    }

    /// B2 fix round (controller ruling): each goal still short, in its own unit, never a met or
    /// zero component; the "until" and per-day lines name every goal still short, joined "and".
    ///
    /// *** NAMED MUTANT `b2f-primary-always`: `shortComponents` keeps the primary regardless; dies. ***
    func test_aCompoundGoalDrawsEachGoalStillShortAndNoOther() throws {
        typealias C = RedesignSessionLoopMapping.FitnessComponent
        // Primary met, secondary unmet: only minutes.
        let stepsMet = try XCTUnwrap(RedesignSessionLoopMapping.fitnessExitLabels(components: [
            C(type: .steps, target: 8_000, current: 8_000), C(type: .exerciseMinutes, target: 30, current: 10)]))
        XCTAssertEqual(stepsMet.delivered, "10 of 30 min delivered.")
        XCTAssertEqual(stepsMet.moveNow, "Apps stay shielded until 30 min.")
        XCTAssertEqual(stepsMet.carry, "10 min a day for the next 2 days.")
        for line in [stepsMet.delivered, stepsMet.moveNow, stepsMet.carry] {
            XCTAssertFalse(line.contains("steps"), "a met goal is never drawn: \(line)")
            XCTAssertFalse(line.hasPrefix("0 "), "no zero component: \(line)")
        }
        // Both unmet: both, joined with "and".
        let both = try XCTUnwrap(RedesignSessionLoopMapping.fitnessExitLabels(components: [
            C(type: .steps, target: 8_000, current: 3_200), C(type: .exerciseMinutes, target: 30, current: 10)]))
        XCTAssertEqual(both.delivered, "3,200 of 8,000 steps and 10 of 30 min delivered.")
        XCTAssertEqual(both.moveNow, "Apps stay shielded until 8,000 steps and 30 min.")
        XCTAssertEqual(both.carry, "2,400 steps and 10 min a day for the next 2 days.")
        // Secondary absent: the FINAL single-goal lines.
        let single = try XCTUnwrap(RedesignSessionLoopMapping.fitnessExitLabels(components: [C(type: .steps, target: 8_000, current: 3_200)]))
        XCTAssertEqual(single.delivered, ScreenFixtures.fitnessExitDeliveredLine)
        // E8 and E8c follow the same rule.
        XCTAssertEqual(RedesignSessionLoopMapping.carriedRows(components: [
            C(type: .steps, target: 8_000, current: 8_000), C(type: .exerciseMinutes, target: 30, current: 10)]).map(\.deliveredLabel),
                       ["min delivered"])
        XCTAssertEqual(RedesignSessionLoopMapping.carriedRows(components: [
            C(type: .steps, target: 8_000, current: 3_200), C(type: .exerciseMinutes, target: 30, current: 10)]).count, 2)
        // DATED CORRECTION 2026-10-01 (her handoff): E8c reads carriedRows; passedLine is retired.
    }

    /// B2 fix round (minor): nothing short (no goal on record, or every goal met) draws no lines, so
    /// E6 takes its one-action variant, never "0 of 0".
    func test_noGoalShortDrawsTheOneActionVariant() {
        XCTAssertNil(RedesignSessionLoopMapping.fitnessExitLabels(target: 0, current: 0, goalType: .steps))
        XCTAssertNil(RedesignSessionLoopMapping.fitnessExitLabels(target: 8_000, current: 9_000, goalType: .steps))
        XCTAssertNil(RedesignSessionLoopMapping.fitnessExitLabels(target: -1, current: 0, goalType: nil))
    }

    /// B2 fix round (minor): the per-day steps figure is `movementPhrase`'s own figure (both are
    /// `Int(amount)`), so E6's "2,400 steps a day" and the ledger's "2,400 steps" never differ.
    func test_thePerDayFigureMatchesMovementPhrase() {
        for amount in [2_400.0, 2_400.5, 2_400.99, 0.4] {
            XCTAssertEqual(RedesignSessionLoopMapping.movementFigure(amount) + " steps",
                           LedgerNarrative.movementPhrase(goalType: .steps, amount: amount))
        }
        XCTAssertEqual(RedesignSessionLoopMapping.fitnessExitLabels(target: 8_001, current: 3_200, goalType: .steps)?.carry,
                       "2,400 steps a day for the next 2 days.")   // T7: the unit, her ruling 5
    }

    /// Step 3, Task 13 (E7): P-136 and P-137 verbatim for one steps goal; the derived "and" form
    /// for a compound goal; a met goal is never drawn.
    ///
    /// *** NAMED MUTANT `e7-primary-always`: the hero is the primary even when it is met; dies. ***
    func test_earnBackLabelsFollowTheBoardAndTheShortGoalRule() throws {
        typealias C = RedesignSessionLoopMapping.FitnessComponent
        var calendar = Calendar(identifier: .gregorian); calendar.timeZone = utc
        let end = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 9, day: 30, hour: 17, minute: 30)))
        let single = RedesignSessionLoopMapping.earnBackLabels(components: [C(type: .steps, target: 8_000, current: 3_200)],
                                                               scheduledEnd: end, timeZone: utc)
        XCTAssertEqual(single.figure, "4,800")
        XCTAssertEqual(single.figureLabel, "steps to go")                                         // P-136
        XCTAssertEqual(single.untilLine, "Apps stay shielded until 8,000 steps, or until 5:30 PM.")  // P-137
        XCTAssertEqual(single.untilLine, String(format: EarnBackScreen.Copy.untilFormat, "8,000", "5:30 PM"))
        // 2026-09-30 (picture fixes T6, addendum 48): each goal carries its own line and track.
        XCTAssertEqual(single.goals, [.init(line: nil, fraction: 0.4)])
        let both = RedesignSessionLoopMapping.earnBackLabels(components: [
            C(type: .steps, target: 8_000, current: 3_200), C(type: .exerciseMinutes, target: 30, current: 10)],
                                                             scheduledEnd: end, timeZone: utc)
        XCTAssertEqual(both.figure, "4,800")
        // The hero's line is its figure label; the second goal's line sits over its own track.
        XCTAssertEqual(both.goals, [.init(line: nil, fraction: 0.4), .init(line: "20 min to go", fraction: 0.33)])
        XCTAssertEqual(both.untilLine, "Apps stay shielded until 8,000 steps and 30 min, or until 5:30 PM.")
        let stepsMet = RedesignSessionLoopMapping.earnBackLabels(components: [
            C(type: .steps, target: 8_000, current: 8_000), C(type: .exerciseMinutes, target: 30, current: 10)],
                                                                 scheduledEnd: end, timeZone: utc)
        XCTAssertEqual(stepsMet.figure, "20")
        XCTAssertEqual(stepsMet.figureLabel, "min to go")
        XCTAssertEqual(stepsMet.untilLine, "Apps stay shielded until 30 min, or until 5:30 PM.")
        XCTAssertEqual(stepsMet.goals, [.init(line: nil, fraction: 0.33)], "a met goal draws no track")
        // Every goal met: no figure, each goal's full track, and no line.
        let allMet = RedesignSessionLoopMapping.earnBackLabels(components: [
            C(type: .steps, target: 8_000, current: 8_000), C(type: .exerciseMinutes, target: 30, current: 30)],
                                                               scheduledEnd: end, timeZone: utc)
        XCTAssertNil(allMet.figure)
        XCTAssertEqual(allMet.goals, [.init(line: nil, fraction: 1), .init(line: nil, fraction: 1)])
    }

    /// U2F, a11y (b) (2026-10-01): the time left as VoiceOver says it, rounded up to the minute
    /// as the figure is (`timeLeftLabel`). Formatter output, not register copy.
    ///
    /// *** NAMED MUTANT `u2b-abbreviated` (`.abbreviated` units): "1h 27m" again; dies. ***
    func test_spokenDurationIsFullWordsRoundedUp() {
        let us = Locale(identifier: "en_US")
        XCTAssertEqual(RedesignSessionLoopMapping.spokenDuration(seconds: 5_220, locale: us), "1 hour, 27 minutes")
        XCTAssertEqual(RedesignSessionLoopMapping.spokenDuration(seconds: 5_161, locale: us), "1 hour, 27 minutes", "rounded up, as the figure")
        XCTAssertEqual(RedesignSessionLoopMapping.timeLeftLabel(seconds: 5_161), "1h 27m", "the figure it speaks")
        XCTAssertEqual(RedesignSessionLoopMapping.spokenDuration(seconds: 2_520, locale: us), "42 minutes")
        XCTAssertEqual(RedesignSessionLoopMapping.spokenDuration(seconds: 3_600, locale: us), "1 hour")
        XCTAssertEqual(RedesignSessionLoopMapping.spokenDuration(seconds: 59, locale: us), "1 minute")
    }

    /// T7b (2026-10-01, seen in the M4 restore pictures): with no goal readable (no goal keys in the
    /// App Group, so the one component has a zero target), E7 drew "Apps stay shielded until , or
    /// until 9:54 AM." The until-line is nil and E7 draws none; no new words.
    ///
    /// DATED CORRECTION 2026-10-01 (U2F, I4, U2 review): with no line E7 was the photograph, the
    /// eyebrow and the link. The line's place now carries the existing FINAL unreadable sub
    /// ("Nothing is lost. It just can't be shown yet."), referenced from
    /// `RedesignClarityScreen.Copy.unreadableSub` through `EarnBackScreen.Copy.unreadableSub`, not
    /// retyped. Still no new words, and still no broken P-137.
    ///
    /// DATED CORRECTION 2026-10-01 (her handoff, addendum 56): with no goal readable E7 draws
    /// her no-goal frame (`EarnBackScreen.noGoalColumn`), so the until-line is nil again and the
    /// unreadable sub is drawn there as her headline and line. The time-only end line is P-182
    /// (PROPOSED).
    ///
    /// *** NAMED MUTANTS `t7b-always-format` (format the until-line whatever the goals) and
    /// `t7b-end-missing` (`endTimeLine` empty): each dies. ***
    func test_earnBackWithNoGoalReadableDrawsNoUntilLine() throws {
        typealias C = RedesignSessionLoopMapping.FitnessComponent
        let end = try XCTUnwrap(utcCalendar.date(from: DateComponents(year: 2026, month: 10, day: 1, hour: 9, minute: 54)))
        let unread = RedesignSessionLoopMapping.earnBackLabels(components: [C(type: .steps, target: 0, current: 4_500)],
                                                               scheduledEnd: end, timeZone: utc)
        XCTAssertNil(unread.untilLine, "no goal: no P-137")
        XCTAssertEqual(unread.endTimeLine, "Apps stay shielded until 9:54 AM.")
        XCTAssertTrue(unread.goals.isEmpty)
        XCTAssertNil(RedesignSessionLoopMapping.earnBackLabels(components: [], scheduledEnd: end, timeZone: utc).untilLine)
        // DATED CORRECTION 2026-10-01 (her handoff, addendum 56): the pin on
        // `static var unreadableSub` is retired. T4 removes that property by design; the words now
        // reach E7 through `unreadableHeadline` and `unreadableLine`, split from Clarity's FINAL
        // constant (pinned in `test_e7WordsComeFromTheirSources`).
        XCTAssertEqual(RedesignSessionLoopMapping.earnBackLabels(components: [C(type: .steps, target: 8_000, current: 3_200)],
                                                                 scheduledEnd: end, timeZone: utc).untilLine,
                       "Apps stay shielded until 8,000 steps, or until 9:54 AM.", "a goal on record keeps P-137")
        // The view: the line is optional and drawn only when present.
        let screens = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/ConsequenceScreens.swift"))
        let view = try XCTUnwrap(screens.range(of: "private var untilLineView: some View {").map { String(screens[$0.upperBound...].prefix(400)) })
        XCTAssertTrue(view.contains("if let untilLine {\n            Text(untilLine)"))
        XCTAssertEqual(screens.components(separatedBy: "Text(untilLine)").count - 1, 1, "one place draws it")
    }

    /// M1 test (c): each E6 choice makes its own engine call.
    ///
    /// *** NAMED MUTANT `m1-swap`: `.moveNow` and `.carryForward` swapped in `fitnessCall`; dies. ***
    func test_eachFitnessChoiceMakesItsOwnEngineCall() {
        XCTAssertEqual(RedesignExitChain.fitnessCall(for: .moveNow), .earnBack)
        XCTAssertEqual(RedesignExitChain.fitnessCall(for: .carryForward), .carryForward)
        XCTAssertEqual(RedesignExitChain.fitnessCall(for: .keepReclaiming), .keepReclaiming)
    }

    /// Her rule (addendum 56): before the first read E7 says "Reading your steps."; two ticks (60 s)
    /// with no read fall to the no-goal frame; a read at any time brings the figure (R-E7-1); no
    /// goal on record is the no-goal frame at once.
    ///
    /// *** NAMED MUTANTS `e7r-no-timeout` (never `.noGoal` while waiting), `e7r-one-tick` (timeout
    /// 30) and `e7r-wait-beats-no-goal` (`.reading` with no goal): each dies. ***
    func test_earnBackFrameReadsThenFallsThroughAfterTwoTicks() {
        typealias M = RedesignSessionLoopMapping
        let since = Date(timeIntervalSince1970: 1_000)
        XCTAssertEqual(M.earnBackFirstReadTimeout, 60)
        XCTAssertEqual(M.earnBackFrame(hasGoal: true, isAwaitingFirstRead: false, readingSince: since, now: since), .counting)
        XCTAssertEqual(M.earnBackFrame(hasGoal: true, isAwaitingFirstRead: true, readingSince: since, now: since), .reading)
        XCTAssertEqual(M.earnBackFrame(hasGoal: true, isAwaitingFirstRead: true, readingSince: since, now: since + 30), .reading, "one tick")
        XCTAssertEqual(M.earnBackFrame(hasGoal: true, isAwaitingFirstRead: true, readingSince: since, now: since + 60), .noGoal, "two ticks")
        XCTAssertEqual(M.earnBackFrame(hasGoal: true, isAwaitingFirstRead: false, readingSince: since, now: since + 600), .counting, "a late read")
        XCTAssertEqual(M.earnBackFrame(hasGoal: false, isAwaitingFirstRead: true, readingSince: since, now: since), .noGoal)
        XCTAssertEqual(M.earnBackFrame(hasGoal: false, isAwaitingFirstRead: false, readingSince: since, now: since), .noGoal)
    }

    /// Fix round 1, I4: coming back to the front restarts the wait only if E7 was still reading when
    /// the app left; the no-goal frame, once reached, is not wound back, and a counting frame has no
    /// wait to restart.
    ///
    /// *** NAMED MUTANT `i4-reset-always` (the frame is ignored): dies. ***
    func test_theReadingWaitRestartsOnlyWhileStillReading() {
        typealias M = RedesignSessionLoopMapping
        XCTAssertTrue(M.restartsReadingWait(isActive: true, frameWhenLeft: .reading))
        XCTAssertFalse(M.restartsReadingWait(isActive: true, frameWhenLeft: .noGoal), "once reached, not wound back")
        XCTAssertFalse(M.restartsReadingWait(isActive: true, frameWhenLeft: .counting))
        XCTAssertFalse(M.restartsReadingWait(isActive: false, frameWhenLeft: .reading), "only on becoming active")
    }

    /// Fix round 2, N2: the frame the wait restarts from is recorded only when the app LEAVES the
    /// front (active to anything), never on the inactive step back, which on a long absence would
    /// overwrite it with the already-fallen-through frame. The full sequence: active, inactive,
    /// background, (60 s or more), inactive, active, while still reading: the wait restarts and
    /// E7 does not show a false no-goal frame.
    ///
    /// *** NAMED MUTANT `n2-record-on-inactive` (record on every step that is not becoming active): dies. ***
    func test_theReadingWaitSurvivesTheInactiveStepBackAfterALongAbsence() {
        typealias M = RedesignSessionLoopMapping
        var recorded: EarnBackScreen.Frame = .reading
        var restarts: [Bool] = []
        // (wasActive, isActive, the frame the clock would draw at that instant)
        let steps: [(Bool, Bool, EarnBackScreen.Frame)] = [
            (true, false, .reading),   // active to inactive, 10 s in
            (false, false, .reading),  // inactive to background
            (false, false, .noGoal),   // background to inactive, 100 s in: the clock has run past 60
            (false, true, .noGoal),    // inactive to active
        ]
        for (wasActive, isActive, now) in steps {
            let step = M.readingWaitStep(wasActive: wasActive, isActive: isActive, frameWhenLeft: recorded, frameNow: now)
            recorded = step.frameWhenLeft
            restarts.append(step.restartsWait)
        }
        XCTAssertEqual(recorded, .reading, "still the frame it was left in")
        XCTAssertEqual(restarts, [false, false, false, true], "restarts once, on becoming active")
        // Left already fallen through: not wound back.
        let late = M.readingWaitStep(wasActive: false, isActive: true, frameWhenLeft: .noGoal, frameNow: .noGoal)
        XCTAssertFalse(late.restartsWait)
        // A quick background and back (leaving while reading) restarts too.
        let leave = M.readingWaitStep(wasActive: true, isActive: false, frameWhenLeft: .reading, frameNow: .reading)
        XCTAssertEqual(leave.frameWhenLeft, .reading)
    }

    /// P-142 and the unreadable sub split at their sentence ends, never inside "Every.org".
    ///
    /// *** NAMED MUTANT `split-on-dot` (split on "." alone): "Every" and "org." come apart; dies. ***
    func test_sentencesSplitAtSentenceEndsOnly() {
        XCTAssertEqual(RedesignSessionLoopMapping.sentences(of: "Nothing is lost. It just can't be shown yet."),
                       ["Nothing is lost.", "It just can't be shown yet."])
        XCTAssertEqual(RedesignSessionLoopMapping.sentences(of: "The gift opens on Every.org. Tithe never touches it."),
                       ["The gift opens on Every.org.", "Tithe never touches it."])
        XCTAssertEqual(RedesignSessionLoopMapping.sentences(of: "One line."), ["One line."])
    }

    // MARK: - Step 3 picture fixes, T3 (her review, addendum 48): S3's refusal without "due", at 16

    /// Her review withdrew "due" from S3's refusal. The `.obligationOutstanding` line is S3's own
    /// P-124a redraft (FINAL by addendum 51); Home's `CopyBank.Obligation.refusalNotice` is a separate surface
    /// and keeps its words. The line is drawn at `bodySmall` 16 in its own line box (R1).
    ///
    /// *** NAMED MUTANTS `fixa-refusal-bank` (the mapping names `CopyBank.Obligation.refusalNotice`
    /// again): dies on the equality row; `fixa-refusal-14` (the notice back on `subtitleSmall`):
    /// dies on the source rows. ***
    func test_s3RefusalSaysMoveYourLastTitheFirstAtSixteen() throws {
        let line = try XCTUnwrap(RedesignSessionLoopMapping.startRefusalNotice(started: false, refusal: .obligationOutstanding))
        XCTAssertEqual(line, "Move your last Tithe first. Reclaiming starts again once it's moved.")   // P-124a
        XCTAssertEqual(RedesignSessionLoopMapping.Copy.startRefusalOutstanding, line)
        XCTAssertFalse(line.lowercased().contains("due"), "addendum 48 withdrew \"due\"")
        for banned in ["session", "window", "owed", "unlock", "failure", "\u{2014}", "!"] {
            XCTAssertFalse(line.lowercased().contains(banned), "\(line) carries \(banned)")
        }
        XCTAssertEqual(CopyBank.Obligation.refusalNotice, "Your Tithe is due. Reclaiming starts again once you move it.",
                       "Home's notice is a separate surface and is untouched")
        let code = RedesignSourceScan.codeOnly(
            try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/CommitFlowSessionScreens.swift"))
        let notice = try XCTUnwrap(code.range(of: "if let refusalNotice {").map { String(code[$0.upperBound...].prefix(400)) })
        XCTAssertTrue(notice.contains(".font(TitheTypography.bodySmall)"))
        XCTAssertTrue(notice.contains(".titheLineBox(.bodySmall)"))
        XCTAssertFalse(notice.contains("subtitleSmall"))
    }

    // MARK: P-184 (FINAL, addendum 65): E7 names steps only when every goal is steps

    private func c184(_ type: FitnessGoalType, _ target: Double = 10) -> RedesignSessionLoopMapping.FitnessComponent {
        .init(type: type, target: target, current: 0)
    }

    func testP184_aStepsOnlyGoalReadsSteps() {
        XCTAssertEqual(RedesignSessionLoopMapping.readingLine(for: [c184(.steps, 8_000)]), "Reading your steps.")
    }

    /// *** NAMED MUTANT `p184-any-steps` (`contains` for `allSatisfy`): the compound reads steps. Dies. ***
    func testP184_anyOtherGoalReadsMovement() {
        for goal in [[c184(.activeCalories)], [c184(.exerciseMinutes)], [c184(.specificWorkout)],
                     [c184(.steps, 8_000), c184(.exerciseMinutes, 30)]] {
            XCTAssertEqual(RedesignSessionLoopMapping.readingLine(for: goal), "Reading your movement.")
        }
    }

    func testP184_noGoalAtAllReadsMovement() {
        // Unreachable in the app (no goal draws the no-goal frame); pinned so it is a decision (review).
        XCTAssertEqual(RedesignSessionLoopMapping.readingLine(for: []), "Reading your movement.")
        XCTAssertEqual(RedesignSessionLoopMapping.readingLine(for: [c184(.steps, 0)]), "Reading your movement.")
    }

    func testP184_aZeroTargetComponentDoesNotCount() {
        XCTAssertEqual(RedesignSessionLoopMapping.readingLine(for: [c184(.steps, 8_000), c184(.exerciseMinutes, 0)]),
                       "Reading your steps.")
    }
}
