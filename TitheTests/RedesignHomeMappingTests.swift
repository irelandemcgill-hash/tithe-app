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

    func test_reclaimedHeroLineUsesProseUnits() {
        XCTAssertEqual(RedesignHomeMapping.reclaimedHeroLine(durationSeconds: 38 * 60), "38 minutes came back to you.")
        XCTAssertEqual(RedesignHomeMapping.proseDuration(seconds: 60), "1 minute")
        XCTAssertEqual(RedesignHomeMapping.proseDuration(seconds: 3_600), "1 hour")
        XCTAssertEqual(RedesignHomeMapping.proseDuration(seconds: 2 * 3_600 + 30 * 60), "2 hours 30 minutes")
        XCTAssertEqual(RedesignHomeMapping.proseDuration(seconds: 20), "1 minute", "seconds still came back; never zero")
        XCTAssertEqual(RedesignHomeMapping.proseDuration(seconds: 7_200), "2 hours")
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

    /// *** NAMED MUTANT (d) — showing the widget after a completed session (nil pending amount) dies here. ***
    func test_reclaimedWidgetOnlyForAPendingEarlyExit() {
        XCTAssertNil(RedesignHomeMapping.reclaimedWidget(pendingAmount: nil))
        let widget = RedesignHomeMapping.reclaimedWidget(pendingAmount: 25)
        XCTAssertEqual(widget?.value, "$25")
        XCTAssertEqual(widget?.label, "moved to Future \u{2014} pending")
    }

    func test_fixtureSentencesMatchTheMappingsGrammar() {
        // The fixture route's literals (`ScreenFixtures.swift:180-191`) come out of the same
        // formatters, so the seeded and fixture routes share one grammar.
        XCTAssertEqual(RedesignHomeMapping.soonHeroLine(minutes: 20), ScreenFixtures.homeSoonHeroLine)
        XCTAssertEqual(RedesignHomeMapping.soonSubLine(appCount: 14, endTime: "22:00"), ScreenFixtures.homeSoonSubLine)
        XCTAssertEqual(RedesignHomeMapping.reclaimedHeroLine(durationSeconds: 38 * 60), ScreenFixtures.homeReclaimedHeroLine)
        XCTAssertEqual(RedesignHomeMapping.reclaimedWidget(pendingAmount: 25)?.label, ScreenFixtures.homeReclaimedWidgetLabel)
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
        XCTAssertEqual(RedesignHomeMapping.outstandingHeroSeconds(triggeredAt: t, sessions: sessions, now: t.addingTimeInterval(120)), 90 * 60,
                       "120 s is still within the last 120 s")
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
        XCTAssertEqual(entries, [minute, minute.addingTimeInterval(60), minute.addingTimeInterval(120),
                                 ended.addingTimeInterval(120), minute.addingTimeInterval(180)],
                       "the minutes, plus one entry at the deadline, in order")
        let plain = Array(HomeTimelineSchedule(rollAt: nil, calendar: calendar).entries(from: start, mode: .normal).prefix(3))
        XCTAssertEqual(plain, [minute, minute.addingTimeInterval(60), minute.addingTimeInterval(120)], "no deadline: minutes alone")
        // At the deadline entry the figure is gone.
        XCTAssertNil(RedesignHomeMapping.outstandingHeroSeconds(triggeredAt: ended, sessions: sessions,
                                                                now: ended.addingTimeInterval(120.5)))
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
            // Final review: the comparison line inside that figure block gates on its own value,
            // not on the figure's — a first-month member has a figure with no comparison to show.
            XCTAssertTrue(code.contains("if RedesignHomeContent.showsComparison(value: comparisonLabel)"), "\(path) gates its comparison line")
        }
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
        XCTAssertEqual(c.carriedProgressLabel, "1,100 of 1,500 steps")
        XCTAssertEqual(c.carriedProgressLabel,
                       String(format: CopyBank.Home.carriedProgressFormat, "1,100",
                              LedgerNarrative.movementPhrase(goalType: .steps, amount: 1_500)),
                       "the shipped Home's own composition, not a second one")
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
        XCTAssertEqual(fixture.upcomingNote, "")
        XCTAssertFalse(fixture.hasCarriedProgress)
        XCTAssertFalse(fixture.hasUpcoming)
    }

    /// Fitness is native units, never dollars (Do-NOT #12) — the unit comes from the goal type
    /// through the one unit source.
    func test_carriedProgressCarriesTheGoalTypesOwnUnitNeverDollars() {
        var s = fullSources()
        s.carriedProgress = .init(delivered: 12, target: 30, goalType: .exerciseMinutes)
        XCTAssertEqual(RedesignHomeMapping.content(s).carriedProgressLabel, "12 of 30 min")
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
        s.upcoming = .init(start: start, end: end, amount: "$25", pathName: "Future")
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
        XCTAssertEqual(c.upcomingNote, "$25 to Future if it ends early")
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
        XCTAssertEqual(c.carriedDeliveredLabel, CopyBank.Home.deliveredCaption)
        XCTAssertEqual(c.carriedEyebrowLabel, CopyBank.Home.carriedLabel)
        // Absent module, absent words.
        s.carriedProgress = nil
        let none = RedesignHomeMapping.content(s)
        XCTAssertEqual(none.carriedDeliveredLabel, "")
        XCTAssertEqual(none.carriedEyebrowLabel, "")
    }

    /// A Fitness slot carries no dollar figure, so the cell draws its TITLE alone rather than a
    /// fabricated amount (Do-NOT #12 and #8 at once).
    func test_theUpcomingNoteIsAbsentWithoutADollarStake() {
        let start = Date()
        var s = fullSources()
        s.upcoming = .init(start: start, end: start.addingTimeInterval(7_200), amount: nil, pathName: "Fitness")
        let c = RedesignHomeMapping.content(s)
        XCTAssertFalse(c.upcomingTitle.isEmpty)
        XCTAssertEqual(c.upcomingNote, "")
    }

    /// No scheduled session, no cell.
    func test_noUpcomingSessionLeavesTheCellAbsent() {
        let c = RedesignHomeMapping.content(fullSources())
        XCTAssertEqual(c.upcomingTitle, "")
        XCTAssertEqual(c.upcomingNote, "")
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
            upcoming: .init(start: start, end: start.addingTimeInterval(3_600), amount: nil, pathName: nil)
        )
        XCTAssertEqual(RedesignHomeMapping.content(s).upcomingNote, "",
                       "no amount, no path, no note — the cell draws its title alone")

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
        XCTAssertEqual(source.components(separatedBy: "DestinationNaming.destination(").count - 1, 1,
                       "HomeView resolves the destination exactly once per render")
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
        XCTAssertTrue(flow.contains("let linkedDestinationLabel = RedesignObligationMapping.destinationLabel(for: LinkedAccountStore().loadDestination())"))
        XCTAssertTrue(flow.contains("linkedAccountName: linkedDestinationLabel,"), "the headline reads the one label")
        XCTAssertFalse(flow.contains(".accountName"), "the raw Plaid account name reaches no destination string")
        let home = try Self.code("Tithe/Screens/Home/HomeView.swift")
        XCTAssertFalse(home.contains("loadDestination()?.accountName"))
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
