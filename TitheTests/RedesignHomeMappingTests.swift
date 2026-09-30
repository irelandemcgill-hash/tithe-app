import XCTest
@testable import Tithe

/// Part 2 plan 4, Task 1 (G2, G3, G10; rulings H3, H4, H5, H8). Pins the state and standing
/// mirrors row by row, the eleven content strings against their sources through the shipped
/// formatters, and the Commit Flow variants' sentences.
final class RedesignHomeMappingTests: XCTestCase {

    // MARK: - state and standing tables

    /// *** NAMED MUTANT (a) — mapping `.outstandingAction` to `.idle` dies on its row. ***
    func test_stateMapsEveryShippedCaseToItsRedesignCase() {
        let table: [(HomeState, RedesignHomeState)] = [
            (.shieldFailure, .shieldFailure), (.outstandingAction, .actionOutstanding), (.active, .sessionActive),
            (.startingSoon, .startingSoon), (.reclaimed, .justReclaimed), (.transferPending, .transferPending),
            (.transferSettled, .transferSettled), (.upcoming, .upcomingRelevant), (.idle, .idle),
            (.empty, .empty), (.unreadable, .unreadable),
        ]
        XCTAssertEqual(table.count, 11)
        for (shipped, redesign) in table {
            XCTAssertEqual(RedesignHomeMapping.state(shipped), redesign, "\(shipped)")
        }
    }

    func test_standingMapsEveryShippedCase() {
        XCTAssertEqual(RedesignHomeMapping.standing(.none), .none)
        XCTAssertEqual(RedesignHomeMapping.standing(.carried), .carried)
        XCTAssertEqual(RedesignHomeMapping.standing(.alert), .alert)
        XCTAssertEqual(RedesignHomeMapping.standing(.settled), .settled)
    }

    // MARK: - header

    func test_dateLabelIsTheWeekdayDayAndMonth() {
        // The board's header: "SATURDAY 26 SEPTEMBER" (uppercased at render).
        var components = DateComponents(); components.year = 2026; components.month = 9; components.day = 26
        let calendar = Calendar(identifier: .gregorian)
        let date = calendar.date(from: components)!
        XCTAssertEqual(RedesignHomeMapping.dateLabel(now: date, locale: Locale(identifier: "en_US"), calendar: calendar), "Saturday 26 September")
        XCTAssertEqual(RedesignHomeMapping.dateLabel(now: date, locale: Locale(identifier: "en_GB"), calendar: calendar), "Saturday 26 September")
    }

    // MARK: - content

    private func fullSources() -> RedesignHomeMapping.Sources {
        RedesignHomeMapping.Sources(
            reclaimedThisMonth: "42h 18m", reclaimedComparison: "+8h 12m from July", activeEndTime: "11:00 AM",
            remainingSeconds: 2 * 3_600 + 52 * 60, appCount: 4, stake: "$25", outstandingAmount: 25,
            outstandingReclaimedSeconds: 73 * 60, settledAmount: 25, carriedRemaining: "1,500 steps", boundHabitsLeft: 3
        )
    }

    /// Step 2, Task 10 (D4). H7's form comes from the surface's own `attested` bool
    /// (`ObligationSurface.settledRecede(_, attested:)`), and from nothing else; every other surface
    /// answers false (the matched form is the board's, and it is never drawn off `.settledRecede`).
    ///
    /// *** NAMED MUTANT `10-attested-constant`: return `false` always; the attested row dies. ***
    func test_h7sFormIsTheSurfacesAttestedBool() {
        let record = ConsequenceRecord(id: UUID(), triggeredAt: Date(timeIntervalSince1970: 1_800_000_000),
                                       method: .future, amountOrGoal: 40, goalType: nil, outcome: .owed)
        XCTAssertTrue(RedesignHomeMapping.settledIsAttested(.settledRecede(record, attested: true)))
        XCTAssertFalse(RedesignHomeMapping.settledIsAttested(.settledRecede(record, attested: false)))
        XCTAssertFalse(RedesignHomeMapping.settledIsAttested(.pending(record)))
        XCTAssertFalse(RedesignHomeMapping.settledIsAttested(.none))
    }

    /// Step 2, Task 10 (controller ruling, carried from Task 9's review): H3's figure is time
    /// left, and rounds UP to the minute, so a running shield never reads "0m left to reclaim".
    /// *** NAMED MUTANT `10-time-left-floor` (the same mutant as the dial's pin) dies here too. ***
    func test_h3sTimeLeftRoundsUpToTheMinute() {
        for (seconds, label) in [(59, "1m"), (60, "1m"), (61, "2m"), (5_220, "1h 27m"), (0, "0m")] {
            var s = fullSources(); s.remainingSeconds = seconds
            XCTAssertEqual(RedesignHomeMapping.content(s).activeRemainingLabel, label, "\(seconds) s")
        }
    }

    func test_contentRendersEveryValueThroughTheShippedFormatters() {
        let c = RedesignHomeMapping.content(fullSources())
        XCTAssertEqual(c.outstandingReclaimedLabel, "1h 13m")
        XCTAssertEqual(c.outstandingAmountLabel, "$25")
        XCTAssertEqual(c.activeHeadline, String(format: CopyBank.Home.activeHeadlineFormat, "11:00 AM"))
        XCTAssertEqual(c.activeRemainingLabel, "2h 52m")
        XCTAssertEqual(c.appsShieldedLabel, "4 apps")
        XCTAssertEqual(c.futureIfEndedLabel, "$25")
        XCTAssertEqual(c.boundHabitsCountLabel, "3")
        XCTAssertEqual(c.settledFigureLabel, "$25")
        XCTAssertEqual(c.carriedRemainingLabel, "1,500 steps")
        XCTAssertEqual(c.reclaimedThisMonthLabel, "42h 18m")
        XCTAssertEqual(c.reclaimedComparisonLabel, "+8h 12m from July")
    }

    /// Step 2, Task 9 (H3's stake cell, P-101; carried from Task 5's review). The stake names the
    /// member's CURRENT path's destination, which `HomeView` resolves with `onboardingState
    /// .selectedMethod`, and never the surfaced record's (a gift receding while a Future session
    /// runs would otherwise name the cause). The mapping carries the two apart; the screen draws
    /// the stake's.
    ///
    /// *** NAMED MUTANT `9-stake-record-method`: resolve `stakeDestination` in `HomeView` with the
    /// record's method (`outstanding?.method ?? settledMethod ?? pendingRecord?.method`); dies on the
    /// source assertion. `9-stake-uses-destination`: draw `content.destination` in the stake cell;
    /// dies on the screen assertion. ***
    func test_theStakeCellNamesTheCurrentPathsDestinationNotTheRecords() throws {
        var s = fullSources()
        s.destination = "Hope Fund"
        s.stakeDestination = "Chase Savings"
        let c = RedesignHomeMapping.content(s)
        XCTAssertEqual(c.destination, "Hope Fund")
        XCTAssertEqual(c.stakeDestination, "Chase Savings")
        // P-100's clock: Foundation's narrow no-break space before the meridiem reads as a space.
        s.activeEndTime = "2:03\u{202F}PM"
        XCTAssertEqual(RedesignHomeMapping.content(s).activeHeadline, "Protected until 2:03 PM.")
        XCTAssertEqual(RedesignHomeScreen.stakeIfEndedLabel(destination: c.stakeDestination),
                       "to Chase Savings if ended early")

        let view = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Home/HomeView.swift"))
        let compact = view.replacingOccurrences(of: " ", with: "").replacingOccurrences(of: "\n", with: "")
        XCTAssertTrue(compact.contains("letstakeDestination=DestinationNaming.destination(method:onboardingState.selectedMethod,"),
                      "the stake's destination is resolved with the member's current path")
        XCTAssertTrue(compact.contains("stakeDestination:stakeDestination,"), "and handed to the mapping")
        let home = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/HomeScreen.swift"))
        XCTAssertTrue(home.contains("Copy.stakeIfEndedLabel(destination: content.stakeDestination)"),
                      "H3's stake cell draws the current path's destination")
        XCTAssertFalse(home.contains("Copy.stakeIfEndedLabel(destination: content.destination)"))
    }

    /// Step 2, Task 9. Her H3 ruling: ""End early" goes through the same cover the shield uses."
    /// The shield's "Unlock options" is `requestUnlockOptions()` (`RedesignShieldFlow`), whose
    /// `.earlyExitUnlock` presents E1 in `TitheApp`'s exit-chain cover; H3's "End early" calls the
    /// same method, where it called `requestEarlyExit()` (E2 directly, skipping E1). Her H4 ruling:
    /// ""View terms" opens the Schedule tab", through the shell's selection.
    ///
    /// *** NAMED MUTANTS `9-end-early-skips-e1` (`requestEarlyExit()` back) and
    /// `9-terms-pushes-month` (`showSchedule = true` in place of `selectTab(.schedule)`): each dies
    /// on its own assertion. ***
    func test_h3EndEarlyTakesTheShieldsRouteAndH4TermsOpenTheScheduleTab() throws {
        let view = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Home/HomeView.swift"))
        guard let start = view.range(of: "private func redesignActions(surface: ObligationSurface) -> RedesignHomeActions {"),
              let end = view.range(of: "private var heroRollAt: Date? {", range: start.upperBound..<view.endIndex) else {
            return XCTFail("could not isolate redesignActions — the scan broke, not the code")
        }
        let actions = String(view[start.upperBound..<end.lowerBound])
        XCTAssertTrue(actions.contains("endEarly: { sessionService.requestUnlockOptions() }"),
                      "H3's End early takes the shield's own route to E1")
        XCTAssertFalse(actions.contains("requestEarlyExit()"), "H3's End early skips E1 again")
        XCTAssertTrue(actions.contains("selectTab(.schedule)"), "H4's View terms selects the Schedule tab")
        XCTAssertTrue(actions.contains("sessionCoverHidden = false"), "H3's View terms still lifts the shield cover")
        let shield = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/Integration/RedesignShieldFlow.swift"))
        XCTAssertTrue(shield.contains("endEarlyAction: { sessionService.requestUnlockOptions() }"),
                      "the shield's own route is the one H3 now shares")
    }

    /// Home gift card (plan `2026-09-21-home-gift-card.md`, Task 1; STAGED, unlanded; the words it
    /// selects are PROPOSED, not approved). The surfaced record's method decides which words the
    /// two obligation cards draw: a gift (`.cause`) is a gift, Future is not, and so is no record
    /// at all, which is what every fixture and every existing `Sources` call site passes.
    ///
    /// *** NAMED MUTANT `m2-mapping-always-false` (`obligationIsGift: false` in `content`): dies
    /// on the first assertion here. ***
    func test_obligationIsGiftFollowsTheSurfacedRecordsMethod() {
        var s = fullSources(); s.obligationMethod = .cause
        XCTAssertTrue(RedesignHomeMapping.content(s).obligationIsGift)
        s.obligationMethod = .future
        XCTAssertFalse(RedesignHomeMapping.content(s).obligationIsGift)
        s.obligationMethod = nil
        XCTAssertFalse(RedesignHomeMapping.content(s).obligationIsGift)
        XCTAssertFalse(RedesignHomeMapping.content(fullSources()).obligationIsGift,
                       "a Sources that names no method must draw Future's words, as today")
    }

    /// *** NAMED MUTANT (b) — rendering a comparison when the delta line is nil dies here. ***
    func test_comparisonIsAbsentWithoutBothMonths() {
        var s = fullSources(); s.reclaimedComparison = nil
        XCTAssertEqual(RedesignHomeMapping.content(s).reclaimedComparisonLabel, "")
    }

    /// *** NAMED MUTANT (c) — "0 apps" on a nil count dies here. ***
    func test_appsTileIsAbsentOnANilCountNeverZero() {
        var s = fullSources(); s.appCount = nil
        XCTAssertEqual(RedesignHomeMapping.content(s).appsShieldedLabel, "")
        s.appCount = 0
        XCTAssertEqual(RedesignHomeMapping.content(s).appsShieldedLabel, "0 apps", "a zero the caller passes is rendered as given; the flow passes nil for no tokens, as the shipped accessor does")
    }

    func test_stakeTileIsAbsentForNonFutureMembers() {
        var s = fullSources(); s.stake = nil
        XCTAssertEqual(RedesignHomeMapping.content(s).futureIfEndedLabel, "")
    }

    func test_activeHeadlineFallsBackToRemainingWhenNoEndTime() {
        var s = fullSources(); s.activeEndTime = nil
        XCTAssertEqual(RedesignHomeMapping.content(s).activeHeadline, String(format: CopyBank.Home.activeHeadlineFormat, "2h 52m"))
    }

    func test_outstandingFigureIsAbsentWhenNoSessionMatchesTheRecord() {
        var s = fullSources(); s.outstandingReclaimedSeconds = nil
        XCTAssertEqual(RedesignHomeMapping.content(s).outstandingReclaimedLabel, "", "ruling H8: no fabricated reclaimed time")
    }

    func test_dollarsKeepCentsOnlyWhenPresent() {
        var s = fullSources(); s.outstandingAmount = 12.5; s.settledAmount = 40
        let c = RedesignHomeMapping.content(s)
        XCTAssertEqual(c.outstandingAmountLabel, "$12.50")
        XCTAssertEqual(c.settledFigureLabel, "$40")
    }

    // MARK: - the Commit Flow variants (ruling H5)

    func test_soonHeroLineAndSubLine() {
        XCTAssertEqual(RedesignHomeMapping.soonHeroLine(minutes: 20), "You start reclaiming in 20 minutes.")
        XCTAssertEqual(RedesignHomeMapping.soonHeroLine(minutes: 1), "You start reclaiming in 1 minute.")
        XCTAssertEqual(RedesignHomeMapping.soonSubLine(appCount: 14, endTime: "22:00"), "14 apps will be shielded until 22:00.")
        XCTAssertEqual(RedesignHomeMapping.soonSubLine(appCount: 1, endTime: "9:30 PM"), "1 app will be shielded until 9:30 PM.")
        XCTAssertNil(RedesignHomeMapping.soonSubLine(appCount: nil, endTime: "22:00"))
        XCTAssertNil(RedesignHomeMapping.soonSubLine(appCount: 0, endTime: "22:00"))
    }

    /// Step 2, Task 9 (DATED CORRECTION, 2026-09-29; was `test_reclaimedHeroLineUsesProseUnits`).
    /// Her durations rule and the board's H5 note ("1 hour 30 minutes" became "1h 30m"): the hero
    /// states the session's length as a duration. Under a minute still reads one minute.
    ///
    /// *** NAMED MUTANT `9-h5-prose`: put the prose units back; dies on the first assertion. ***
    func test_reclaimedHeroLineReadsADuration() {
        XCTAssertEqual(RedesignHomeMapping.reclaimedHeroLine(durationSeconds: 90 * 60), "1h 30m came back to you.")
        XCTAssertEqual(RedesignHomeMapping.reclaimedHeroLine(durationSeconds: 38 * 60), "38m came back to you.")
        XCTAssertEqual(RedesignHomeMapping.reclaimedHeroLine(durationSeconds: 7_200), "2h came back to you.")
        XCTAssertEqual(RedesignHomeMapping.reclaimedHeroLine(durationSeconds: 20), "1m came back to you.",
                       "seconds still came back; never zero")
    }

    /// D-1 (copy test, Task 3; FD-85, 2026-09-16). The `after` state's sub line states the
    /// session's own finish time, and states nothing when there is no stamp. Before this the
    /// sentence was a FIXTURE LITERAL standing as `HomeReclaimedScreen.subLine`'s parameter
    /// default, which the live route never overrode, so every member who finished a session read
    /// "Finished at 21:22." whatever the clock had said.
    ///
    /// The locale and calendar are fixed here on purpose: the formatter reads
    /// `Locale.current` in production, so a test that asserted a clock string without pinning
    /// the locale would pass or fail with the simulator's region rather than with the code.
    ///
    /// *** NAMED MUTANT `t3-reclaimed-default` — the fixture literal back as the parameter
    /// default: dies in `HomeCopyPinTests`. ***
    func test_reclaimedSubLineCarriesTheRecordsOwnEndTimeOrNothing() {
        let utc = TimeZone(identifier: "UTC")!
        var calendar = Calendar(identifier: .gregorian); calendar.timeZone = utc
        let uk = Locale(identifier: "en_GB")     // 24-hour, as the frame's own "21:22" is
        let us = Locale(identifier: "en_US")     // 12-hour, the meridiem path

        // 2026-09-16 21:22:00 UTC.
        var components = DateComponents()
        components.year = 2026; components.month = 9; components.day = 16
        components.hour = 21; components.minute = 22
        let endedAt = calendar.date(from: components)!

        XCTAssertEqual(
            RedesignHomeMapping.reclaimedSubLine(endedAt: endedAt, locale: uk, calendar: calendar),
            "Finished at 21:22.",
            "the frame's own sentence, with the record's real stamp rather than the frame's clock"
        )
        XCTAssertEqual(
            RedesignHomeMapping.reclaimedSubLine(endedAt: endedAt, locale: us, calendar: calendar),
            "Finished at 9:22 PM.",
            "the member's locale sets the clock; the narrow no-break space before the meridiem "
            + "is normalised to a plain one, exactly as attestedValue normalises its own"
        )
        XCTAssertNil(
            RedesignHomeMapping.reclaimedSubLine(endedAt: nil, locale: uk, calendar: calendar),
            "NO STAMP, NO LINE. This is the whole of D-1: the screen draws nothing rather than a "
            + "time that is not the member's, the same rule attestedValue follows on obPending "
            + "and this screen's own widget follows for an amount"
        )
        // The words stay the prototype's; only the clock is the member's.
        XCTAssertEqual(RedesignHomeMapping.Copy.reclaimedSubFormat, "Finished at %@.")
    }

    /// Step 2, Task 9 (DATED CORRECTION, 2026-09-29; was `test_reclaimedWidgetOnlyForAPendingEarlyExit`).
    /// Her H5 ruling: "The "moved to Future, pending" widget is removed." Gone from the mapping, the
    /// flow's variants, the screen and the fixtures, so it cannot come back through any route.
    func test_theH5WidgetIsGoneFromEveryRoute() throws {
        for file in ["Tithe/Screens/Redesign/Integration/RedesignHomeMapping.swift",
                     "Tithe/Screens/Redesign/Integration/RedesignHomeFlow.swift",
                     "Tithe/Screens/Redesign/HomeCommitFlowScreens.swift",
                     "Tithe/Screens/Home/HomeView.swift",
                     "Tithe/Debug/ScreenFixtures.swift", "Tithe/Debug/HomeSeed.swift",
                     "Tithe/Debug/DebugScreenRouter.swift"] {
            let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile(file))
            XCTAssertFalse(code.contains("reclaimedWidget"), "\(file): the H5 widget is back")
            XCTAssertFalse(code.contains("widgetValue"), "\(file): the H5 widget is back")
            XCTAssertFalse(code.contains("moved to Future"), "\(file): the widget's words are back")
        }
    }

    func test_fixtureSentencesMatchTheMappingsGrammar() {
        // The fixture route's literals (`ScreenFixtures.swift:180-191`) come out of the same
        // formatters, so the seeded and fixture routes share one grammar.
        XCTAssertEqual(RedesignHomeMapping.soonHeroLine(minutes: 20), ScreenFixtures.homeSoonHeroLine)
        XCTAssertEqual(RedesignHomeMapping.soonSubLine(appCount: 14, endTime: "22:00"), ScreenFixtures.homeSoonSubLine)
        XCTAssertEqual(RedesignHomeMapping.reclaimedHeroLine(durationSeconds: 38 * 60), ScreenFixtures.homeReclaimedHeroLine)
    }

    // MARK: - obPending values and the outstanding-figure join (rulings H7, H8)

    func test_pendingHeadlineNamesTheDestination() {
        XCTAssertEqual(RedesignHomeMapping.pendingHeadline(destination: "Savings account"), "On its way to Savings account.")
    }

    func test_attestedValueReadsTodayOrTheWeekday() {
        let calendar = Calendar(identifier: .gregorian)
        let locale = Locale(identifier: "en_US")
        var c = DateComponents(); c.year = 2025; c.month = 8; c.day = 28; c.hour = 21; c.minute = 22
        let stamp = calendar.date(from: c)!
        let laterSameDay = stamp.addingTimeInterval(3_600)
        XCTAssertEqual(RedesignHomeMapping.attestedValue(claimedAt: stamp, now: laterSameDay, locale: locale, calendar: calendar), "Today 9:22 PM")
        let nextDay = stamp.addingTimeInterval(36 * 3_600)
        XCTAssertEqual(RedesignHomeMapping.attestedValue(claimedAt: stamp, now: nextDay, locale: locale, calendar: calendar), "Thursday 9:22 PM")
        XCTAssertNil(RedesignHomeMapping.attestedValue(claimedAt: nil, now: nextDay, locale: locale, calendar: calendar))
    }

    // MARK: - Step 2, Task 8: her 120 s rule and P-108

    /// Her H2 rule (rulings 2026-09-29): "The hero is the reclaimed figure ("1h 30m / reclaimed")
    /// when a session ended within the last 120 s. Otherwise the month's record moves up to become
    /// the hero." The figure is the joined session's length, and only while the latest recorded
    /// session ended within 120 s of now.
    ///
    /// *** NAMED MUTANTS: `8-window-wide` (`reclaimedHeroWindow` 120 -> 1200) dies on the 121 s
    /// assertion; `8-no-recency` (the recency guard dropped) dies on the same; `8-latest-wrong`
    /// (`.min()` for `.max()`) dies on the older-session assertion. ***
    func test_theReclaimedHeroHoldsOnlyWithinHer120Seconds() {
        XCTAssertEqual(RedesignHomeMapping.reclaimedHeroWindow, 120, "her 120 s")
        let t = Date(timeIntervalSince1970: 1_800_000_000)
        let ended = RedesignHomeMapping.SessionStamp(endedAt: t, durationSeconds: 90 * 60)
        let older = RedesignHomeMapping.SessionStamp(endedAt: t.addingTimeInterval(-86_400), durationSeconds: 600)
        let sessions = [older, ended]
        XCTAssertEqual(RedesignHomeMapping.outstandingHeroSeconds(triggeredAt: t, sessions: sessions, now: t.addingTimeInterval(5)), 90 * 60)
        // Fix round 2 (DATED CORRECTION): the window is strict. 119 s is within the last 120 s;
        // 120 s exactly is not (`test_theHeroRollsAtHer120SecondsNotAtTheNextMinute`).
        XCTAssertEqual(RedesignHomeMapping.outstandingHeroSeconds(triggeredAt: t, sessions: sessions, now: t.addingTimeInterval(119)), 90 * 60,
                       "119 s is within the last 120 s")
        XCTAssertNil(RedesignHomeMapping.outstandingHeroSeconds(triggeredAt: t, sessions: sessions, now: t.addingTimeInterval(121)),
                     "past 120 s the figure drops out and the record is the hero")
        XCTAssertNil(RedesignHomeMapping.outstandingHeroSeconds(triggeredAt: t, sessions: sessions, now: t.addingTimeInterval(3_600)))
        XCTAssertNil(RedesignHomeMapping.outstandingHeroSeconds(triggeredAt: t, sessions: [older], now: t.addingTimeInterval(5)),
                     "an old session is not a recent one")
        XCTAssertNil(RedesignHomeMapping.outstandingHeroSeconds(triggeredAt: t, sessions: [], now: t))
        // Past the window the content carries no figure, so the screen's hero is the record.
        var s = RedesignHomeMapping.Sources(outstandingAmount: 40)
        s.outstandingReclaimedSeconds = RedesignHomeMapping.outstandingHeroSeconds(triggeredAt: t, sessions: sessions, now: t.addingTimeInterval(121))
        XCTAssertEqual(RedesignHomeMapping.content(s).outstandingReclaimedLabel, "")
        s.outstandingReclaimedSeconds = RedesignHomeMapping.outstandingHeroSeconds(triggeredAt: t, sessions: sessions, now: t.addingTimeInterval(30))
        XCTAssertEqual(RedesignHomeMapping.content(s).outstandingReclaimedLabel, "1h 30m", "Durations read \"1h 30m\"")
    }

    /// Fix round 1 (review finding 1). The hero used to hold until the next minute entry (~179 s).
    /// The deadline is the latest end plus 120 s while still ahead, and Home's timeline carries it
    /// as one extra entry between minute boundaries, the minute cadence unchanged.
    ///
    /// *** NAMED MUTANTS: `fr1-no-entry` (`HomeTimelineSchedule` ignores `rollAt`) dies on the
    /// entry assertion; `fr1-deadline-late` (`+ 180`) dies on the deadline assertion. ***
    func test_theHeroRollsAtHer120SecondsNotAtTheNextMinute() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        let ended = Date(timeIntervalSince1970: 1_800_000_010)   // 10 s past a minute boundary
        let sessions = [RedesignHomeMapping.SessionStamp(endedAt: ended, durationSeconds: 5_400)]
        XCTAssertEqual(RedesignHomeMapping.reclaimedHeroDeadline(sessions: sessions, now: ended.addingTimeInterval(5)),
                       ended.addingTimeInterval(120))
        XCTAssertNil(RedesignHomeMapping.reclaimedHeroDeadline(sessions: sessions, now: ended.addingTimeInterval(121)),
                     "past the deadline there is nothing to schedule")
        XCTAssertNil(RedesignHomeMapping.reclaimedHeroDeadline(sessions: [], now: ended))
        let start = ended.addingTimeInterval(5)
        let schedule = HomeTimelineSchedule(rollAt: ended.addingTimeInterval(120), calendar: calendar)
        let entries = Array(schedule.entries(from: start, mode: .normal).prefix(5))
        let minute = calendar.dateInterval(of: .minute, for: start)!.start
        // 2026-09-29 DATED CORRECTION (step 2 final review, item 2): the first entry used to be
        // `minute` (the start of the current minute, BEFORE `start`). That was the bug: the
        // schedule is rebuilt on each body evaluation, so a rebuild past the deadline drew a past
        // instant and the hero held or came back for up to ~59 s. The first entry is `start`.
        XCTAssertEqual(entries, [start, minute.addingTimeInterval(60), minute.addingTimeInterval(120),
                                 ended.addingTimeInterval(120), minute.addingTimeInterval(180)],
                       "now, then the minutes, plus one entry at the deadline, in order")
        let plain = Array(HomeTimelineSchedule(rollAt: nil, calendar: calendar).entries(from: start, mode: .normal).prefix(3))
        XCTAssertEqual(plain, [start, minute.addingTimeInterval(60), minute.addingTimeInterval(120)], "no deadline: now, then minutes")
        // Fix round 2: at the deadline entry itself (exactly 120 s) the figure is gone; a tenth
        // of a second before, it stands. *** NAMED MUTANT `fr2-inclusive` (`<` back to `<=`) dies
        // on the first assertion. ***
        XCTAssertNil(RedesignHomeMapping.outstandingHeroSeconds(triggeredAt: ended, sessions: sessions,
                                                                now: ended.addingTimeInterval(120)),
                     "at exactly 120 s, the deadline entry, the record is the hero")
        XCTAssertEqual(RedesignHomeMapping.outstandingHeroSeconds(triggeredAt: ended, sessions: sessions,
                                                                  now: ended.addingTimeInterval(119.9)), 5_400)
        let entry = RedesignHomeMapping.reclaimedHeroDeadline(sessions: sessions, now: ended.addingTimeInterval(5))
        XCTAssertNotNil(entry)
        XCTAssertNil(entry.flatMap { RedesignHomeMapping.outstandingHeroSeconds(triggeredAt: ended, sessions: sessions, now: $0) },
                     "the scheduled entry's own date draws no figure")
    }

    /// Step 2 final review, item 2. Ended at :10 and re-rendered at +130 s: the rebuilt schedule
    /// (its `rollAt` recomputed, now nil or stale) must draw +130 s, not the minute's start at
    /// +110 s, where the figure would come back until +170 s.
    ///
    /// *** NAMED MUTANT `ff2-minute-start` (the first entry back to the start of the current
    /// minute) dies on both `.first` assertions. ***
    func test_aRebuiltTimelinePastTheDeadlineNeverDrawsAPastMoment() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        let ended = Date(timeIntervalSince1970: 1_800_000_010)
        let sessions = [RedesignHomeMapping.SessionStamp(endedAt: ended, durationSeconds: 5_400)]
        let rebuiltAt = ended.addingTimeInterval(130)
        let rollAt = RedesignHomeMapping.reclaimedHeroDeadline(sessions: sessions, now: rebuiltAt)
        XCTAssertNil(rollAt, "past the deadline, nothing to roll")
        let first = HomeTimelineSchedule(rollAt: rollAt, calendar: calendar).entries(from: rebuiltAt, mode: .normal).next()
        XCTAssertEqual(first, rebuiltAt, "the first entry is the moment the timeline was built at")
        XCTAssertNil(first.flatMap { RedesignHomeMapping.outstandingHeroSeconds(triggeredAt: ended, sessions: sessions, now: $0) },
                     "so the record is the hero, not the reclaimed figure")
        // A stale (past) deadline is dropped, and the first entry is still now.
        let stale = HomeTimelineSchedule(rollAt: ended.addingTimeInterval(120), calendar: calendar)
        XCTAssertEqual(Array(stale.entries(from: rebuiltAt, mode: .normal).prefix(2)),
                       [rebuiltAt, calendar.dateInterval(of: .minute, for: rebuiltAt)!.start.addingTimeInterval(60)])
        // A deadline ON a minute boundary is drawn once, not twice.
        let boundary = calendar.dateInterval(of: .minute, for: ended)!.start.addingTimeInterval(120)
        let onBoundary = Array(HomeTimelineSchedule(rollAt: boundary, calendar: calendar)
            .entries(from: ended, mode: .normal).prefix(3))
        XCTAssertEqual(onBoundary, [ended, boundary.addingTimeInterval(-60), boundary], "ascending, no repeat")
    }

    /// Fix round 1 (review finding 2; controller ruling). H2b keys on the record's window having
    /// passed. `ObligationPolicy.lapse` clears a Future record's `claimedAt`, so the surface reads
    /// `.outstanding` again; the window is still gone and the picture is H2b.
    ///
    /// *** NAMED MUTANT `fr1-surface-key` (`outstandingIsLapsed` returns `lapsedAt != nil` only)
    /// dies on the past-window-no-claim assertion. ***
    func test_h2bKeysOnTheWindowHavingPassedNotOnTheSurface() {
        let trigger = Date(timeIntervalSince1970: 1_800_000_000)
        let open = ConsequenceRecord(id: UUID(), triggeredAt: trigger, method: .future, amountOrGoal: 40,
                                     goalType: nil, outcome: .owed)
        XCTAssertFalse(RedesignHomeMapping.outstandingIsLapsed(record: open, now: trigger.addingTimeInterval(86_400)), "day 1: H2")
        XCTAssertTrue(RedesignHomeMapping.outstandingIsLapsed(record: open, now: trigger.addingTimeInterval(8 * 86_400)),
                      "past the window with claimedAt nil (maintenance cleared it): H2b")
        XCTAssertEqual(ObligationPolicy.state(of: open, now: trigger.addingTimeInterval(8 * 86_400)), .outstanding,
                       "the surface alone would have said outstanding here")
        let lapsed = ConsequenceRecord(id: UUID(), triggeredAt: trigger, method: .future, amountOrGoal: 40,
                                       goalType: nil, outcome: .owed, lapsedAt: trigger.addingTimeInterval(86_400))
        XCTAssertTrue(RedesignHomeMapping.outstandingIsLapsed(record: lapsed, now: trigger.addingTimeInterval(2 * 86_400)),
                      "a record marked lapsed is H2b")
        let gift = ConsequenceRecord(id: UUID(), triggeredAt: trigger, method: .cause, amountOrGoal: 10,
                                     goalType: nil, outcome: .owed, claimedAt: trigger)
        XCTAssertTrue(RedesignHomeMapping.outstandingIsLapsed(record: gift, now: trigger.addingTimeInterval(8 * 86_400)),
                      "finding 3: a gift past its window reads H2b too")
        XCTAssertFalse(RedesignHomeMapping.outstandingIsLapsed(record: nil, now: trigger))
    }

    /// P-108 ("%@ in %@"), her "Comparison line": "Whenever both months have data, P-108 shows on
    /// the record card". Last month's figure is `focusSeconds - focusSecondsDelta`; nil delta is
    /// the narrative's own "one of the months has no session".
    ///
    /// *** NAMED MUTANTS: `8-month-same` (`value: -1` -> `0`, this month's name) dies on
    /// "August"; `8-no-delta` (last month = `focusSeconds`) dies on "38h 2m". ***
    func test_recordComparisonLineNamesLastMonthWhenBothMonthsHaveData() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/New_York")!
        let now = calendar.date(from: DateComponents(year: 2026, month: 9, day: 26, hour: 9, minute: 41))!
        let thisMonth = 42 * 3_600 + 18 * 60
        let lastMonth = 38 * 3_600 + 2 * 60
        XCTAssertEqual(RedesignHomeMapping.recordComparisonLine(focusSeconds: thisMonth, focusSecondsDelta: thisMonth - lastMonth,
                                                                now: now, calendar: calendar),
                       "38h 2m in August")
        XCTAssertNil(RedesignHomeMapping.recordComparisonLine(focusSeconds: thisMonth, focusSecondsDelta: nil, now: now, calendar: calendar),
                     "one month without data: no line")
        XCTAssertNil(RedesignHomeMapping.recordComparisonLine(focusSeconds: thisMonth, focusSecondsDelta: thisMonth, now: now, calendar: calendar),
                     "a last month of zero is not data")
        let january = calendar.date(from: DateComponents(year: 2027, month: 1, day: 3))!
        XCTAssertEqual(RedesignHomeMapping.recordComparisonLine(focusSeconds: 7_200, focusSecondsDelta: 3_600, now: january, calendar: calendar),
                       "1h in December", "the year turns")
        // Carried through the content, absent by default.
        var s = RedesignHomeMapping.Sources()
        XCTAssertEqual(RedesignHomeMapping.content(s).recordComparisonLabel, "")
        s.recordComparison = "38h 2m in August"
        XCTAssertEqual(RedesignHomeMapping.content(s).recordComparisonLabel, "38h 2m in August")
    }

    /// *** NAMED MUTANT (e) — taking the latest session instead of the one that ended at the
    /// record's trigger dies here. ***
    func test_outstandingReclaimedSecondsJoinsTheSessionThatEndedAtTheTrigger() {
        let t = Date(timeIntervalSince1970: 1_800_000_000)
        let sessions: [RedesignHomeMapping.SessionStamp] = [
            .init(endedAt: t.addingTimeInterval(-86_400), durationSeconds: 3_000),
            .init(endedAt: t.addingTimeInterval(20), durationSeconds: 73 * 60),
            .init(endedAt: t.addingTimeInterval(7_200), durationSeconds: 900),
        ]
        XCTAssertEqual(RedesignHomeMapping.outstandingReclaimedSeconds(triggeredAt: t, sessions: sessions), 73 * 60)
        XCTAssertNil(RedesignHomeMapping.outstandingReclaimedSeconds(triggeredAt: t.addingTimeInterval(600), sessions: sessions), "no session within the join window: no figure")
        XCTAssertNil(RedesignHomeMapping.outstandingReclaimedSeconds(triggeredAt: t, sessions: []))
    }

    func test_theReclaimedRecordIsAbsentWhenTheLabelIsEmpty() {
        XCTAssertFalse(RedesignHomeMapping.content(.init()).hasReclaimedRecord, "no history → no record module")
        XCTAssertTrue(RedesignHomeMapping.content(.init(reclaimedThisMonth: "2h 30m")).hasReclaimedRecord)
        XCTAssertFalse(RedesignHomeContent.showsReclaimedBlock(value: ""))
        XCTAssertTrue(RedesignHomeContent.showsReclaimedBlock(value: "42h 18m"))
        // Final review: the comparison line has its own guard, independent of the figure block —
        // a first-month member has a non-empty reclaimed figure but no comparison to draw.
        XCTAssertFalse(RedesignHomeContent.showsComparison(value: ""))
        XCTAssertTrue(RedesignHomeContent.showsComparison(value: "+1h from August"))
    }

    func test_everyRecordSiteGatesOnTheRecordPredicate() throws {
        let home = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/HomeScreen.swift"))
        XCTAssertTrue(home.contains("&& content.hasReclaimedRecord"), "the standard screen's showsRecord requires a record")
        for path in ["Tithe/Screens/Redesign/HomeIdleScreen.swift", "Tithe/Screens/Redesign/HomeCommitFlowScreens.swift"] {
            let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile(path))
            XCTAssertTrue(code.contains("if RedesignHomeContent.showsReclaimedBlock(value: reclaimedValueLabel)"), "\(path) gates its figure block")
        }
        // Final review: the comparison line inside that figure block gates on its own value,
        // not on the figure's — a first-month member has a figure with no comparison to show.
        // Step 2, Task 9 (DATED CORRECTION, 2026-09-29): H4 and H5 draw the shared `HomeRecordCard`,
        // which owns that gate now. Step 2, Task 12: H11 draws it too (the display figure).
        let idle = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/HomeIdleScreen.swift"))
        XCTAssertTrue(idle.contains("HomeRecordCard(figure: reclaimedValueLabel, comparison: comparisonLabel, isDisplay: true)"),
                      "H11 draws the shared record card with P-108")
        let commit = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/HomeCommitFlowScreens.swift"))
        XCTAssertTrue(commit.contains("HomeRecordCard(figure: reclaimedValueLabel, comparison: comparisonLabel)"),
                      "H4 and H5 draw the shared record card with P-108")
        XCTAssertTrue(home.contains("if RedesignHomeContent.showsComparison(value: comparison)"),
                      "the shared record card gates P-108 on its own value")
    }

    // MARK: - Fix plan A, Task 2 (gap-audit rows A4, A5; rulings R-C, R-D)

    /// A4. Home was silent for the whole earn-back: `HomeScreen.standingCard` drew `EmptyView()`
    /// for `.carried` (days 0 to 6) while the SHIPPED route drew the progress card from
    /// `CopyBank.Home.carriedProgressFormat` / `carriedWindowFormat` (`HomeView.swift:610-626`).
    /// The mapping now formats the same three values from the same inputs, through the same
    /// shipped formatters (`LedgerNarrative.movementPhrase` for the unit).
    ///
    /// *** NAMED MUTANT (a) — dropping the CopyBank format, or reconstructing the unit noun
    /// here instead of through `movementPhrase`, dies on this row. ***
    func test_carriedStandingMapsProgressAndDaysRemaining() {
        var s = fullSources()
        s.carriedProgress = .init(delivered: 1_100, target: 1_500, goalType: .steps)
        s.carriedDaysRemaining = 2
        let c = RedesignHomeMapping.content(s)
        // Step 2, Task 12 (DATED CORRECTION, 2026-09-29): the board's H11 Carried lays the same words
        // on two lines, "1,100 of 1,500" and "steps delivered"; the unit heads the second line.
        XCTAssertEqual(c.carriedProgressLabel, "1,100 of 1,500")
        XCTAssertEqual(c.carriedProgressLabel,
                       String(format: CopyBank.Home.carriedProgressFormat, "1,100", "1,500"),
                       "the shipped format, not a second one")
        XCTAssertEqual(c.carriedDeliveredLabel, "steps delivered")
        XCTAssertEqual(c.carriedProgressFraction, 1_100.0 / 1_500.0, accuracy: 0.001)
        XCTAssertEqual(c.carriedDaysRemainingLabel,
                       String(format: CopyBank.Home.carriedWindowFormat, "2", CopyBank.Home.windowDaysNoun))
        XCTAssertEqual(c.carriedDaysRemainingLabel, "2 days remaining")
    }

    /// The singular noun is the shipped bank's, not an "s" stripped here.
    func test_carriedWindowUsesTheSingularNounOnTheClosingDay() {
        var s = fullSources()
        s.carriedProgress = .init(delivered: 400, target: 1_500, goalType: .steps)
        s.carriedDaysRemaining = 1
        XCTAssertEqual(RedesignHomeMapping.content(s).carriedDaysRemainingLabel,
                       String(format: CopyBank.Home.carriedWindowFormat, "1", CopyBank.Home.windowDayNoun))
    }

    /// An absent carried standing is an ABSENT card — never a zeroed one (`05-home.md`: "Empty
    /// modules disappear"). Do-NOT #8.
    ///
    /// *** NAMED MUTANT (b) — defaulting the fraction to anything but 0, or the labels to a
    /// placeholder, dies here. ***
    func test_noCarriedStandingLeavesTheCardAbsentNotZeroed() {
        let c = RedesignHomeMapping.content(fullSources())
        XCTAssertEqual(c.carriedProgressLabel, "")
        XCTAssertEqual(c.carriedProgressFraction, 0, accuracy: 0.0001)
        XCTAssertEqual(c.carriedDaysRemainingLabel, "")
        XCTAssertFalse(c.hasCarriedProgress)
        // The STRUCT's own defaults, not only the mapping's `?? ""` / `?? 0`: the fixture route
        // constructs `RedesignHomeContent` directly and sets none of these five fields, so a
        // default that was not the absent value would put a card on every reference capture.
        let fixture = ScreenFixtures.homeContent(for: .idle)
        XCTAssertEqual(fixture.carriedProgressLabel, "")
        XCTAssertEqual(fixture.carriedProgressFraction, 0, accuracy: 0.0001)
        XCTAssertEqual(fixture.carriedDaysRemainingLabel, "")
        XCTAssertEqual(fixture.upcomingTitle, "")
        XCTAssertFalse(fixture.hasCarriedProgress)
        XCTAssertFalse(fixture.hasUpcoming)
    }

    /// Step 2 final review, item 3. The content's destination defaults are the rulings' fallback,
    /// never a bank's name; the fixture routes pass the board's "Chase Savings" explicitly.
    ///
    /// *** NAMED MUTANT `ff3-bank-default` (`destination` defaulted back to "Chase Savings") dies
    /// on the first assertion. ***
    func test_theContentsDestinationDefaultsAreTheFallbackAndFixturesNameTheirOwn() {
        let bare = RedesignHomeContent(
            outstandingReclaimedLabel: "", outstandingAmountLabel: "", activeHeadline: "",
            activeRemainingLabel: "", appsShieldedLabel: "", futureIfEndedLabel: "",
            boundHabitsCountLabel: "", settledFigureLabel: "", carriedRemainingLabel: "",
            carriedWindowLabel: "", reclaimedThisMonthLabel: "", reclaimedComparisonLabel: "")
        XCTAssertEqual(bare.destination, DestinationNaming.noAccountFallback)
        XCTAssertEqual(bare.stakeDestination, DestinationNaming.noAccountFallback)
        let fixture = ScreenFixtures.homeContent(for: .actionOutstanding)
        XCTAssertEqual(fixture.destination, "Chase Savings", "the board's name, passed by the fixture")
        XCTAssertEqual(fixture.stakeDestination, "Chase Savings")
        XCTAssertEqual(ScreenFixtures.obPendingHeadline, "On its way to Chase Savings.")
    }

    /// Fitness is native units, never dollars (Do-NOT #12) — the unit comes from the goal type
    /// through the one unit source.
    func test_carriedProgressCarriesTheGoalTypesOwnUnitNeverDollars() {
        var s = fullSources()
        s.carriedProgress = .init(delivered: 12, target: 30, goalType: .exerciseMinutes)
        XCTAssertEqual(RedesignHomeMapping.content(s).carriedProgressLabel, "12 of 30")
        XCTAssertEqual(RedesignHomeMapping.content(s).carriedDeliveredLabel, "min delivered")
        XCTAssertFalse(RedesignHomeMapping.content(s).carriedProgressLabel.contains("$"))
    }

    /// A target of zero cannot divide; the fraction is 0 and the card still states the figures.
    func test_aZeroTargetNeverDividesByZero() {
        var s = fullSources()
        s.carriedProgress = .init(delivered: 0, target: 0, goalType: .steps)
        XCTAssertEqual(RedesignHomeMapping.content(s).carriedProgressFraction, 0, accuracy: 0.0001)
    }

    /// A5 + rulings R-C and R-X. CORRECTED 2026-09-15 (fix round 1): this asserted the title
    /// EQUALS the shipped `HomeView.upcomingTimeLine`, which renders "8:00 – 10:00 PM" — a clock
    /// interval with no day, on a relevance window that runs a full 24 hours. R-C's fallback
    /// exists for exactly that and round 0 applied it inverted. The title is now the prototype's
    /// own shape (`Tithe Commit Flow.dc.html:113-117`, weekday + start + "to" + end); the note is
    /// unchanged and still the prototype's composition (`:533-534`).
    ///
    /// *** NAMED MUTANT (c) — drop the weekday from the composed title: dies on the first row. ***
    func test_upcomingCellMapsTheShippedLines() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/New_York")!
        let start = calendar.date(from: DateComponents(year: 2026, month: 9, day: 17, hour: 20))!
        let end = calendar.date(from: DateComponents(year: 2026, month: 9, day: 17, hour: 22))!
        var s = fullSources()
        s.upcoming = .init(start: start, end: end)
        let c = RedesignHomeMapping.content(s)
        // 17 September 2026 is a THURSDAY — the prototype's own example day, seeded deliberately.
        XCTAssertTrue(c.upcomingTitle.hasPrefix("Thursday"),
                      "the cell must say WHICH day: the window is 24h and a bare clock cannot (ruling R-X). Got: \(c.upcomingTitle)")
        XCTAssertTrue(c.upcomingTitle.contains(" to "), "the prototype's own separator")
        XCTAssertEqual(c.upcomingTitle,
                       RedesignHomeMapping.upcomingTitle(start: start, end: end),
                       "one composer, called the same way from the mapping")
        // The clock is the LOCALE's short time (the recorded divergence: the prototype's 24-hour
        // clock is a design-tool artefact). Asserted against the same formatter the app would
        // use, not against a hard-coded string, so the pin travels.
        let clock = DateFormatter()
        clock.dateStyle = .none
        clock.timeStyle = .short
        XCTAssertTrue(c.upcomingTitle.contains(clock.string(from: start)), "the start time, in the member's own clock")
        XCTAssertTrue(c.upcomingTitle.contains(clock.string(from: end)), "and the end time")
        XCTAssertTrue(c.hasUpcoming)
    }

    /// Ruling R-AB. "delivered" and "Carried" are `CopyBank.Home`'s, carried as data so no screen
    /// file mints a member-facing string.
    ///
    /// *** NAMED MUTANT (u) — re-mint either literal in the mapping: dies. ***
    func test_theCarriedCardsTwoFixedWordsComeFromTheBank() {
        var s = fullSources()
        s.carriedProgress = .init(delivered: 1_100, target: 1_500, goalType: .steps)
        let c = RedesignHomeMapping.content(s)
        XCTAssertEqual(c.carriedDeliveredLabel,
                       LedgerNarrative.movementUnit(goalType: .steps) + " " + CopyBank.Home.deliveredCaption)
        XCTAssertEqual(c.carriedEyebrowLabel, CopyBank.Home.carriedLabel)
        // Absent module, absent words.
        s.carriedProgress = nil
        let none = RedesignHomeMapping.content(s)
        XCTAssertEqual(none.carriedDeliveredLabel, "")
        XCTAssertEqual(none.carriedEyebrowLabel, "")
    }

    /// Step 2, Task 12 (Task 11 review). The upcoming card is two lines ("Upcoming" and the slot),
    /// as the board and her v2 draw it. Its third line, the note "%@ to %@ if it ends early", is
    /// deleted end to end: the field, the mapping arm and the template. It was unreachable (the
    /// shipped route passes no stake, FD-D-B2-a) and its template named a path.
    ///
    /// *** NAMED MUTANT (t12-note-back): restore `upcomingNoteFormat` in the mapping: dies. ***
    func test_theUpcomingCardHasNoNoteLine() throws {
        for path in ["Tithe/Screens/Redesign/RedesignHomeContent.swift",
                     "Tithe/Screens/Redesign/Integration/RedesignHomeMapping.swift",
                     "Tithe/Screens/Redesign/HomeScreen.swift"] {
            let code = try Self.code(path)
            XCTAssertFalse(code.contains("upcomingNote"), "\(path) still carries the upcoming note")
            XCTAssertFalse(code.contains("if it ends early"), "\(path) still carries the note's template")
        }
    }

    /// No scheduled session, no cell.
    func test_noUpcomingSessionLeavesTheCellAbsent() {
        let c = RedesignHomeMapping.content(fullSources())
        XCTAssertEqual(c.upcomingTitle, "")
        XCTAssertFalse(c.hasUpcoming)
    }

    /// FD-D-B2-a. The note read "$25 to Your Future if it ends early" from the SLOT'S OWN stored
    /// amount (`HomeView.swift:296-297` → `HomeScheduleSlot.redirectAmount`). Since FD-119 ending
    /// an adopted block early costs the member's STANDING amount, so the cell was naming a figure
    /// the early exit does not charge. The mapping keeps its "empty means absent" rule: with no
    /// amount the cell draws its title alone.
    /// *** NAMED MUTANT (db2-upcoming-note-returns) — pass an amount and a path again: dies here. ***
    func test_theUpcomingCellQuotesNoPerBlockPrice() throws {
        let start = Date(timeIntervalSince1970: 1_700_000_000)
        let s = RedesignHomeMapping.Sources(
            upcoming: .init(start: start, end: start.addingTimeInterval(3_600))
        )
        XCTAssertFalse(RedesignHomeMapping.content(s).upcomingTitle.isEmpty, "the cell states when, and only when")

        let source = try Self.code("Tithe/Screens/Home/HomeView.swift")
        XCTAssertFalse(source.contains("amount: $0.stake"),
                       "the redesign arm passes no slot stake into the upcoming cell")
    }

    // MARK: - Task 4b: the one destination (step 2 rulings, addendum 36; D6)

    /// The mapping carries the flow's one destination string through untouched, and a caller that
    /// passes none reads the rulings' fallback, never "Future" or "your savings".
    /// *** NAMED MUTANT (4b-content-drops-destination) — `content` passes a literal instead of
    ///     `s.destination`: dies on the first assertion. ***
    func test_theContentCarriesTheOneDestinationTheFlowResolved() {
        XCTAssertEqual(RedesignHomeMapping.content(.init(destination: "the house")).destination, "the house")
        XCTAssertEqual(RedesignHomeMapping.content(.init()).destination, "your financial future")
        XCTAssertEqual(RedesignHomeMapping.pendingHeadline(destination: "Chase Savings"), "On its way to Chase Savings.")
    }

    /// The live flow resolves the destination once, through the resolver, from the two CACHED
    /// names, and nowhere hands the pending headline the destination TYPE's label again.
    ///
    /// CORRECTED 2026-09-29 (controller ruling on Task 4b): the first version pinned the
    /// resolver reading `LinkedAccountStore()` and `OnboardingStore()` inline, which put a Keychain
    /// read in a render path the `TimelineView` re-runs every second. The reads now live in
    /// `refresh()` and the render reads `@State`; this pin holds both halves structurally.
    ///
    /// *** NAMED MUTANT `4b-keychain-in-render`: put `LinkedAccountStore().loadDestination()` back
    /// as the resolver's `linkedAccountName:` inside `redesignLiveSurface`; dies on the
    /// render-path assertions. ***
    func test_homeViewResolvesTheDestinationOnceFromCachedNames() throws {
        let source = try Self.code("Tithe/Screens/Home/HomeView.swift")
        // Step 2, Task 9 (DATED CORRECTION, 2026-09-29): twice. The second is H3's stake, resolved
        // with the member's CURRENT path from the same cached names
        // (`test_theStakeCellNamesTheCurrentPathsDestinationNotTheRecords`).
        // Step 2, Task 12 (DATED CORRECTION, 2026-09-29): three. The third names each "Where it
        // redirects" cell's own record's destination (`RedesignHomeMapping.redirects`).
        XCTAssertEqual(source.components(separatedBy: "DestinationNaming.destination(").count - 1, 3,
                       "HomeView resolves the record's destination, the stake's and the redirect cells', once each per render")
        // Step 3, Task 3 (DATED CORRECTION, 2026-09-30): four. The fourth hands the same cached
        // name to the S5 shield cover (`RedesignShieldFlow`), whose stake resolves it itself.
        // Step 3, Task 5 (DATED CORRECTION, 2026-09-30): seven. HomeView hands the same cached name
        // to the setup cover's three constructions (`redesignSetupFlow`: the seed route, the
        // DEBUG default and the Release one), whose S1 and S3 resolve it themselves.
        XCTAssertEqual(source.components(separatedBy: "linkedAccountName: cachedLinkedDestinationLabel").count - 1, 7,
                       "both read the cached name, never the Keychain in the render path")
        XCTAssertTrue(source.contains("linkedAccountName: cachedLinkedDestinationLabel"))
        XCTAssertTrue(source.contains("memberName: cachedMemberDestinationName"))
        XCTAssertTrue(source.contains("causeName: onboardingState.selectedCharity?.name"))
        XCTAssertTrue(source.contains("destination: destination"))
        XCTAssertFalse(source.contains("pendingHeadline(destination: onboardingState.destinationType.label)"),
                       "P-104's destination is the resolver's, not the destination type's label")

        // The render path: `redesignLiveSurface` reads no store.
        let render = try Self.functionBody(named: "private func redesignLiveSurface(", in: source)
        XCTAssertTrue(render.contains("DestinationNaming.destination("), "the extraction found the render path")
        XCTAssertFalse(render.contains("LinkedAccountStore("), "the Keychain is read in the per-second render path")
        XCTAssertFalse(render.contains("OnboardingStore("), "a store is read in the per-second render path")

        // The refresh path: the one place HomeView reads the linked destination, through the
        // same label the B4 Into row draws.
        XCTAssertEqual(source.components(separatedBy: "LinkedAccountStore(").count - 1, 1,
                       "HomeView reads LinkedAccountStore in exactly one place")
        let refresh = try Self.functionBody(named: "func refresh() {", in: source)
        XCTAssertTrue(refresh.contains(
            "cachedLinkedDestinationLabel = RedesignObligationMapping.destinationLabel(for: LinkedAccountStore().loadDestination())"))
        XCTAssertTrue(refresh.contains("cachedMemberDestinationName = OnboardingStore().loadDestinationName()"))
    }

    /// Controller ruling (2026-09-29, on D6): the linked destination's name is the label the B4
    /// Into row draws ("Chase Savings"), never the raw Plaid `accountName`. For one linked
    /// account, HomeView's destination input, the Into row and the resolved destination are the
    /// same string, and both call sites take it from the one function.
    ///
    /// *** NAMED MUTANT `4b-raw-account-name`: `destinationLabel(for:)` returns `$0.accountName`;
    /// dies on the first assertion ("Plaid Saving" != "Chase Savings"). ***
    func test_theLinkedDestinationNameIsTheIntoRowsLabel() throws {
        let account = LinkedAccount(institutionName: "Chase", accountName: "Plaid Saving",
                                    accountMask: "7734", accountType: "savings")
        let label = RedesignObligationMapping.destinationLabel(for: account)
        XCTAssertEqual(label, "Chase Savings")
        // Step 2 fix round 1: the Into row is gone (her sheet draws Amount and From); the label is
        // the headline's destination through the resolver.
        XCTAssertEqual(DestinationNaming.destination(method: .future, causeName: nil,
                                                     linkedAccountName: label, memberName: "the house"),
                       "Chase Savings", "the headline's destination is the linked account's label")
        XCTAssertNil(RedesignObligationMapping.destinationLabel(for: nil))

        let flow = try Self.code("Tithe/Screens/Redesign/Integration/RedesignFulfillFlow.swift")
        // 2026-09-29 DATED CORRECTION (step 2 final review, item 5): the label is read once, on
        // creation, into `StoredNames` (`test_theB4SheetReadsTheStoresOnceAtCreationAndIsNeverBlank`), not in `body`.
        XCTAssertTrue(flow.contains("linkedDestinationLabel: RedesignObligationMapping.destinationLabel(for: LinkedAccountStore().loadDestination())"))
        XCTAssertTrue(flow.contains("linkedAccountName: linkedDestinationLabel,"), "the headline reads the one label")
        XCTAssertFalse(flow.contains(".accountName"), "the raw Plaid account name reaches no destination string")
        let home = try Self.code("Tithe/Screens/Home/HomeView.swift")
        XCTAssertFalse(home.contains("loadDestination()?.accountName"))
    }

    /// Step 2 final review, item 5. The B4 sheet read the Keychain (and the onboarding store) in
    /// its `body`, again on every state change, the check's `working` flips included. The stores
    /// are now read once, when the sheet is created, into a `@StateObject` holder (its autoclosure
    /// runs once per sheet identity), as `HomeView.refresh()` caches its names.
    ///
    /// 2026-09-29 DATED CORRECTION (scoped re-review): the first version read them in `.onAppear`
    /// on a `Group` that was EMPTY until the read landed, with the names optional. `.onAppear` on
    /// an empty `Group` need not fire, which could leave B4 blank with no buttons. The names are
    /// now never optional and `body` draws the sheet unconditionally.
    ///
    /// *** NAMED MUTANTS: `ff5-body-read` (`sheet(_:)` reads `StoredNames.read()` itself in place
    /// of its parameter) dies on the "nowhere else" count; `ff5-blank` (the optional `Group` +
    /// `.onAppear` body restored) dies on the body assertion. ***
    func test_theB4SheetReadsTheStoresOnceAtCreationAndIsNeverBlank() throws {
        let flow = try Self.code("Tithe/Screens/Redesign/Integration/RedesignFulfillFlow.swift")
        XCTAssertTrue(flow.contains("@StateObject private var storedNames = StoredNamesHolder()"))
        XCTAssertTrue(flow.contains("init(names: StoredNames = StoredNames.read()) { self.names = names }"),
                      "read once, when the holder is created")
        XCTAssertEqual(flow.components(separatedBy: "StoredNames.read()").count - 1, 1, "and nowhere else")
        XCTAssertTrue(flow.contains("""
            var body: some View {
                sheet(storedNames.names)
            }
        """), "the sheet is drawn unconditionally: never blank")
        XCTAssertFalse(flow.contains(".onAppear"), "no read waits on an appearance")
        guard let bodyStart = flow.range(of: "var body: some View {"),
              let renderEnd = flow.range(of: "private var attestVisible: Bool {", range: bodyStart.upperBound..<flow.endIndex),
              let readStart = flow.range(of: "static func read() -> StoredNames {"),
              let readEnd = flow.range(of: "final class StoredNamesHolder", range: readStart.upperBound..<flow.endIndex) else {
            return XCTFail("could not isolate body and the one read")
        }
        let renderPath = flow[bodyStart.upperBound..<renderEnd.lowerBound]
        XCTAssertFalse(renderPath.contains("LinkedAccountStore("), "the render path reads no Keychain")
        XCTAssertFalse(renderPath.contains("OnboardingStore("), "the render path reads no store")
        let reads = flow[readStart.upperBound..<readEnd.lowerBound]
        XCTAssertEqual(reads.components(separatedBy: "LinkedAccountStore(").count - 1, 2, "both Keychain reads live in read()")
        XCTAssertEqual(flow.components(separatedBy: "LinkedAccountStore(").count - 1, 2, "and nowhere else in the flow")
        // The holder keeps exactly what it was given (the seam the one read goes through).
        let names = RedesignFulfillFlow.StoredNames(linkedDestinationLabel: "Chase Savings",
                                                    memberDestinationName: "the house", sourceLabel: "Chase Checking")
        XCTAssertEqual(RedesignFulfillFlow.StoredNamesHolder(names: names).names, names)
    }

    // MARK: - H11's "Where it redirects" (step 2, Task 12)
    //
    // Her words: "A cell shows only when it has a record, and zeros are never drawn. With no
    // records, the module is absent. The figures are read from records and never entered by hand."
    // Controller ruling (2026-09-29): Verified is money settled by a witnessed match; Pending is
    // money claimed and not yet matched, and money settled on the member's word with no match (her
    // P-105, "Only a matched transfer reads as verified"); Delivered is the goal delivered on this
    // month's Fitness records, not HealthKit's raw month total.

    private static let redirectCalendar: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }()

    private static func day(_ month: Int, _ day: Int) -> Date {
        redirectCalendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: 12))!
    }

    private static let redirectNow = day(9, 26)

    private static func money(_ amount: Double, method: TitheMethod = .future, triggered: Date,
                              outcome: ConsequenceOutcome, settledAt: Date? = nil, claimedAt: Date? = nil,
                              witnessed: String? = nil, attestedAt: Date? = nil) -> ConsequenceRecord {
        ConsequenceRecord(id: UUID(), triggeredAt: triggered, method: method, amountOrGoal: amount, goalType: nil,
                          outcome: outcome, settledAt: settledAt, claimedAt: claimedAt,
                          witnessedTransactionID: witnessed, attestedAt: attestedAt)
    }

    private static func fitness(_ goal: Double, _ type: FitnessGoalType = .steps, on date: Date,
                                outcome: ConsequenceOutcome = .completed) -> ConsequenceRecord {
        ConsequenceRecord(id: UUID(), triggeredAt: date, method: .wellbeing, amountOrGoal: goal, goalType: type,
                          outcome: outcome)
    }

    private static func redirects(_ records: [ConsequenceRecord], now: Date = redirectNow) -> [RedirectCell] {
        RedesignHomeMapping.redirects(records: records, now: now, calendar: redirectCalendar) { method in
            method == .cause ? "Water.org" : "Chase Savings"
        }
    }

    /// Her v2 picture's three cells, from records: two matched transfers ($80 + $40), one claimed
    /// and unmatched ($25) and one settled on the member's word ($15), two delivered step goals.
    ///
    /// *** NAMED MUTANTS `12-attested-verified` (count an attested record as Verified) and
    /// `12-delivered-any-outcome` (sum every Fitness record, not the delivered ones): each dies. ***
    func test_redirects_theThreeCellsAreReadFromTheMonthsRecords() {
        let cells = Self.redirects([
            Self.money(80, triggered: Self.day(9, 9), outcome: .completed, settledAt: Self.day(9, 10), witnessed: "tx-1"),
            Self.money(40, triggered: Self.day(9, 11), outcome: .completed, settledAt: Self.day(9, 12), witnessed: "tx-2"),
            Self.money(25, triggered: Self.day(9, 23), outcome: .owed, claimedAt: Self.day(9, 24)),
            Self.money(15, triggered: Self.day(9, 19), outcome: .completed, settledAt: Self.day(9, 20), attestedAt: Self.day(9, 20)),
            Self.fitness(10_000, on: Self.day(9, 5)),
            Self.fitness(14_000, on: Self.day(9, 20)),
            Self.fitness(9_000, on: Self.day(9, 21), outcome: .pending),
            Self.fitness(9_000, on: Self.day(9, 22), outcome: .expired),
        ])
        XCTAssertEqual(cells, [
            RedirectCell(kind: .verified, figure: "$120", line: "Chase Savings"),
            RedirectCell(kind: .pending, figure: "$40", line: "Chase Savings"),
            RedirectCell(kind: .delivered, figure: "24,000 steps", line: "read from Apple Health"),
        ])
    }

    /// An attested record alone is Pending, never Verified (her P-105).
    func test_redirects_aTransferOnTheMembersWordReadsPending() {
        let cells = Self.redirects([
            Self.money(40, triggered: Self.day(9, 19), outcome: .completed, settledAt: Self.day(9, 20), attestedAt: Self.day(9, 20)),
        ])
        XCTAssertEqual(cells.map(\.kind), [.pending])
    }

    /// With no record this month the module is absent: last month's settlement, an unclaimed
    /// outstanding record, a lapsed claim, Fitness records not delivered, last month's delivered
    /// goal and a zero figure all draw nothing.
    ///
    /// *** NAMED MUTANT `12-any-month` (drop the month check): dies here. ***
    func test_redirects_nothingThisMonthIsTheAbsentModule() {
        let cells = Self.redirects([
            Self.money(60, triggered: Self.day(8, 28), outcome: .completed, settledAt: Self.day(8, 30), witnessed: "tx-0"),
            Self.money(30, triggered: Self.day(9, 20), outcome: .owed),
            Self.money(30, triggered: Self.day(9, 1), outcome: .owed, claimedAt: Self.day(9, 2)),
            Self.money(0, triggered: Self.day(9, 3), outcome: .completed, settledAt: Self.day(9, 4), witnessed: "tx-z"),
            Self.fitness(9_000, on: Self.day(9, 21), outcome: .pending),
            Self.fitness(9_000, on: Self.day(9, 22), outcome: .expired),
            Self.fitness(12_000, on: Self.day(8, 20)),
        ])
        XCTAssertEqual(cells, [], "no figure this month: no cell, and no module")
    }

    /// A month that mixes a gift and a savings transfer names each destination: the cell carries
    /// the record's own destination (the resolver per record's method), so Verified and Pending may
    /// differ, and two destinations under one kind are two cells.
    func test_redirects_eachCellNamesItsRecordsOwnDestination() {
        let cells = Self.redirects([
            Self.money(50, triggered: Self.day(9, 9), outcome: .completed, settledAt: Self.day(9, 10), witnessed: "tx-1"),
            Self.money(25, method: .cause, triggered: Self.day(9, 11), outcome: .completed, settledAt: Self.day(9, 12)),
            Self.money(10, method: .cause, triggered: Self.day(9, 23), outcome: .owed, claimedAt: Self.day(9, 24)),
        ])
        XCTAssertEqual(cells, [
            RedirectCell(kind: .verified, figure: "$50", line: "Chase Savings"),
            RedirectCell(kind: .verified, figure: "$25", line: "Water.org"),
            RedirectCell(kind: .pending, figure: "$10", line: "Water.org"),
        ])
    }

    /// Fix round 1 (controller ruling, her words "shows steps"): Delivered counts steps goals only.
    /// A minutes, calories, workouts or unset goal draws no Delivered cell in this module.
    ///
    /// *** NAMED MUTANT `12f-any-unit` (drop the `.steps` filter): the minutes row dies. ***
    func test_redirects_deliveredIsStepsOnly() {
        XCTAssertEqual(Self.redirects([Self.fitness(30, .exerciseMinutes, on: Self.day(9, 6))]), [],
                       "a minutes goal draws no Delivered cell")
        XCTAssertEqual(Self.redirects([
            Self.fitness(300, .activeCalories, on: Self.day(9, 6)),
            Self.fitness(2, .specificWorkout, on: Self.day(9, 7)),
            Self.fitness(8_000, .steps, on: Self.day(9, 5)),
        ]), [RedirectCell(kind: .delivered, figure: "8,000 steps", line: "read from Apple Health")])
    }

    /// The live exit-time gift (`ConsequenceService`'s donation completion) writes a `.cause` record
    /// `.completed` with no `settledAt`, which `ObligationPolicy.state` reads `.notAnObligation`.
    /// Fix round 1 read it Pending; DATED CORRECTION 2026-09-29 (T addendum 41): it reads Verified,
    /// in the month it was triggered, under the cause's name, because the record exists only once
    /// Every.org's completion redirect has returned (the same proof that settles an owed gift).
    /// Last month's gift draws nothing.
    ///
    /// *** NAMED MUTANT `12f-gift-dropped` (remove the exit-time gift arm): dies. ***
    /// *** NAMED MUTANT `a41-gift-pending` (the arm adds to `pending` again): dies. ***
    func test_redirects_anExitTimeGiftReadsVerifiedUnderItsCause() {
        let gift = ConsequenceRecord(id: UUID(), triggeredAt: Self.day(9, 20), method: .cause, amountOrGoal: 25,
                                     goalType: nil, outcome: .completed)
        let lastMonth = ConsequenceRecord(id: UUID(), triggeredAt: Self.day(8, 20), method: .cause, amountOrGoal: 40,
                                          goalType: nil, outcome: .completed)
        XCTAssertEqual(ObligationPolicy.state(of: gift, now: Self.redirectNow), .notAnObligation, "the policy's own reading")
        XCTAssertEqual(Self.redirects([gift, lastMonth]),
                       [RedirectCell(kind: .verified, figure: "$25", line: "Water.org")])
    }

    /// Fix round 1 (controller ruling). Pending is the claims OPEN NOW, whatever month they were
    /// claimed in: a claim made 30 August and still inside its window on 3 September shows.
    /// Verified stays this month's settlements.
    ///
    /// *** NAMED MUTANT `12f-pending-by-month` (gate the claim on the month again): dies. ***
    func test_redirects_anOpenClaimReadsPendingWhateverMonthItWasClaimed() {
        let claim = Self.money(30, triggered: Self.day(8, 29), outcome: .owed, claimedAt: Self.day(8, 30))
        let settledLastMonth = Self.money(60, triggered: Self.day(8, 20), outcome: .completed,
                                          settledAt: Self.day(8, 21), witnessed: "tx-8")
        let now = Self.day(9, 3)
        XCTAssertEqual(ObligationPolicy.state(of: claim, now: now), .pendingWitness)
        XCTAssertEqual(Self.redirects([claim, settledLastMonth], now: now),
                       [RedirectCell(kind: .pending, figure: "$30", line: "Chase Savings")],
                       "the open claim shows; last month's settlement does not")
    }

    /// The content carries the cells as given and the FIRST insight line, empty when none.
    func test_content_carriesTheRedirectCellsAndClaritysInsightLine() {
        let cell = RedirectCell(kind: .verified, figure: "$120", line: "Chase Savings")
        var s = fullSources()
        s.redirectCells = [cell]
        s.insightLine = "Tuesdays are your most focused day."
        let c = RedesignHomeMapping.content(s)
        XCTAssertEqual(c.redirectCells, [cell])
        XCTAssertEqual(c.insightLine, "Tuesdays are your most focused day.")
        XCTAssertTrue(c.hasRedirects && c.hasInsight)
        s.redirectCells = []
        s.insightLine = nil
        let none = RedesignHomeMapping.content(s)
        XCTAssertFalse(none.hasRedirects)
        XCTAssertEqual(none.insightLine, "")
        XCTAssertEqual(CopyBank.Redesign.Clarity.weekdayPattern(weekdayName: "Tuesday"),
                       "Tuesdays are your most focused day.", "the line is Clarity's existing string, not new copy")
    }

    /// The board's grid: money cells two to a row, each Delivered cell on its own full row.
    func test_redirectsModule_layoutAndLabels() {
        let v = RedirectCell(kind: .verified, figure: "$120", line: "Chase Savings")
        let p = RedirectCell(kind: .pending, figure: "$40", line: "Chase Savings")
        let d = RedirectCell(kind: .delivered, figure: "24,000 steps", line: "read from Apple Health")
        XCTAssertEqual(HomeRedirectsModule.rows(of: [v, p, d]), [[v, p], [d]])
        XCTAssertEqual(HomeRedirectsModule.rows(of: [p]), [[p]])
        XCTAssertEqual(HomeRedirectsModule.rows(of: [d]), [[d]])
        XCTAssertEqual(HomeRedirectsModule.rows(of: []), [])
        XCTAssertEqual([v, p, d].map(\.label), ["Verified", "Pending", "Delivered"], "P-109, P-110, P-111")
        XCTAssertEqual(HomeRedirectsModule.Copy.heading, "Where it redirects")
    }

    /// The text of one function: from its signature to the next declaration at the same
    /// four-space indentation. Throws when the signature is missing, so a rename fails loudly.
    private static func functionBody(named signature: String, in source: String) throws -> String {
        guard let start = source.range(of: signature) else {
            throw NSError(domain: "RedesignHomeMappingTests", code: 2,
                          userInfo: [NSLocalizedDescriptionKey: "\(signature) not found"])
        }
        let rest = source[start.upperBound...]
        let next = rest.range(of: "\\n    (private |fileprivate |static |@ViewBuilder )*(func|var) ",
                              options: .regularExpression)
        return String(rest[..<(next?.lowerBound ?? rest.endIndex)])
    }

    /// Reads a source file with `//` comments stripped — a pin a doc comment could satisfy proves
    /// nothing. Deliberately a local copy of `ScheduleAdoptionTests`' helper (`:409-411`) rather
    /// than a widening of that file's `private`, so every existing test there stays byte-identical.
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
        throw NSError(domain: "RedesignHomeMappingTests", code: 1, userInfo: [NSLocalizedDescriptionKey: "repo root not found"])
    }
}
