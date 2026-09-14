import XCTest
@testable import Tithe

// MARK: - RedesignTabsMappingTests
//
// Other tabs plan (2026-09-13), Task 1. Pins the three content structs' `.fixture` statics
// against the screens' own `Fixture`/`Copy` values, the three pure resolvers' precedence, and the
// mapping functions row by row. `OtherTabsPinTests` keeps asserting the screens' own `Fixture`/
// `Copy` statics directly; this file is the new mapping layer they feed.
final class RedesignTabsMappingTests: XCTestCase {

    // MARK: - 1 · The three `.fixture` statics equal the screens' own Fixture/Copy, field for field

    func testScheduleContentFixtureMatchesTheScreensFixtureFieldForField() {
        let content = RedesignScheduleContent.fixture
        XCTAssertEqual(content.month, RedesignScheduleScreen.Copy.month)
        XCTAssertEqual(content.source, RedesignScheduleScreen.Copy.source)
        XCTAssertEqual(content.days.map(\.letter), RedesignScheduleScreen.Fixture.days.map(\.letter))
        XCTAssertEqual(content.days.map(\.number), RedesignScheduleScreen.Fixture.days.map(\.number))
        XCTAssertEqual(content.selectedDay, RedesignScheduleScreen.Fixture.selectedDay)
        XCTAssertEqual(content.events.count, RedesignScheduleScreen.Fixture.events.count)
        for (a, b) in zip(content.events, RedesignScheduleScreen.Fixture.events) {
            XCTAssertEqual(a.id, b.id)
            XCTAssertEqual(a.day, b.day)
            XCTAssertEqual(a.start, b.start)
            XCTAssertEqual(a.end, b.end)
            XCTAssertEqual(a.title, b.title)
            XCTAssertEqual(a.isShielded, b.isShielded)
            XCTAssertEqual(a.isFree, b.isFree)
            XCTAssertEqual(a.top, b.top)
            XCTAssertEqual(a.height, b.height)
        }
        XCTAssertEqual(content.agendaLabel, RedesignScheduleScreen.Fixture.agendaLabel)
        XCTAssertEqual(content.agendaRows.map(\.id), RedesignScheduleScreen.Fixture.agendaRows.map(\.id))
        // Final review (Minor 8): `title` was the one `AgendaRow` field the identity test did not
        // assert, and it is the row's only member-facing sentence.
        XCTAssertEqual(content.agendaRows.map(\.title), RedesignScheduleScreen.Fixture.agendaRows.map(\.title))
        XCTAssertEqual(content.agendaRows.map(\.time), RedesignScheduleScreen.Fixture.agendaRows.map(\.time))
        XCTAssertEqual(content.agendaRows.map(\.state), RedesignScheduleScreen.Fixture.agendaRows.map(\.state))
        XCTAssertEqual(content.agendaCount, RedesignScheduleScreen.Fixture.agendaCount)
        XCTAssertEqual(content.ruleLine, RedesignScheduleScreen.Copy.ruleLine)
    }

    func testClarityContentFixtureMatchesTheScreensFixtureFieldForField() {
        let content = RedesignClarityContent.fixture
        XCTAssertEqual(content.figure, RedesignClarityScreen.Copy.figure)
        XCTAssertEqual(content.figureCaption, RedesignClarityScreen.Copy.figureCaption)
        XCTAssertEqual(content.scope, RedesignClarityScreen.Copy.activeScope)
        XCTAssertEqual(content.lens, RedesignClarityScreen.Copy.activeLens)
        XCTAssertEqual(content.bars.map(\.height), RedesignClarityScreen.Fixture.bars.map(\.height))
        XCTAssertEqual(content.bars.map(\.day), RedesignClarityScreen.Fixture.bars.map(\.day))
        XCTAssertEqual(content.splits.map(\.label), RedesignClarityScreen.Fixture.splits.map(\.label))
        XCTAssertEqual(content.splits.map(\.value), RedesignClarityScreen.Fixture.splits.map(\.value))
        XCTAssertEqual(content.splits.map(\.fraction), RedesignClarityScreen.Fixture.splits.map(\.fraction))
        XCTAssertEqual(content.stats.map(\.value), RedesignClarityScreen.Fixture.stats.map(\.value))
        XCTAssertEqual(content.stats.map(\.label), RedesignClarityScreen.Fixture.stats.map(\.label))
        XCTAssertEqual(content.standardFraction, RedesignClarityScreen.Fixture.standardFraction)
        XCTAssertEqual(content.standardLabel, RedesignClarityScreen.Copy.standardLabel)
        XCTAssertEqual(content.insights.map(\.line), RedesignClarityScreen.Fixture.insights.map(\.line))
        XCTAssertEqual(content.insights.map(\.sub), RedesignClarityScreen.Fixture.insights.map(\.sub))
        XCTAssertEqual(content.auditRows.map(\.key), RedesignClarityScreen.Fixture.auditRows.map(\.key))
        XCTAssertEqual(content.auditRows.map(\.value), RedesignClarityScreen.Fixture.auditRows.map(\.value))
        XCTAssertEqual(content.auditTaken, RedesignClarityScreen.Copy.auditTaken)
        XCTAssertEqual(content.habitsCount, RedesignClarityScreen.Copy.habitsCount)
    }

    func testCommunityContentFixtureMatchesTheScreensFixtureFieldForField() {
        let content = RedesignCommunityContent.fixture
        XCTAssertEqual(content.presenceCount, RedesignCommunityScreen.Fixture.presenceCount)
        XCTAssertEqual(content.items.count, RedesignCommunityScreen.Fixture.items.count)
        for (a, b) in zip(content.items, RedesignCommunityScreen.Fixture.items) {
            XCTAssertEqual(a.id, b.id)
            XCTAssertEqual(a.asset, b.asset)
            XCTAssertEqual(a.alt, b.alt)
            XCTAssertEqual(a.height, b.height)
            XCTAssertEqual(a.line, b.line)
            XCTAssertEqual(a.byline, RedesignCommunityScreen.Fixture.displayName(b.member))
        }
    }

    // MARK: - 2 · RedesignScheduleResolver — four outcomes, precedence

    func testScheduleResolverPrecedenceUnreadableBeatsPermissionBeatsEmpty() {
        XCTAssertEqual(RedesignScheduleResolver.resolve(isStoreUnreadable: true, isCalendarPermissionMissing: true, hasEnabledSchedules: false), .unreadable)
        XCTAssertEqual(RedesignScheduleResolver.resolve(isStoreUnreadable: true, isCalendarPermissionMissing: false, hasEnabledSchedules: true), .unreadable)
        XCTAssertEqual(RedesignScheduleResolver.resolve(isStoreUnreadable: false, isCalendarPermissionMissing: true, hasEnabledSchedules: false), .permission)
        XCTAssertEqual(RedesignScheduleResolver.resolve(isStoreUnreadable: false, isCalendarPermissionMissing: true, hasEnabledSchedules: true), .permission)
        XCTAssertEqual(RedesignScheduleResolver.resolve(isStoreUnreadable: false, isCalendarPermissionMissing: false, hasEnabledSchedules: false), .empty)
        XCTAssertEqual(RedesignScheduleResolver.resolve(isStoreUnreadable: false, isCalendarPermissionMissing: false, hasEnabledSchedules: true), .normal)
    }

    // MARK: - 3 · RedesignScheduleMapping.content — two schedules, a Wednesday `now`

    // `Calendar.current` throughout — `RedesignScheduleMapping.agendaLabel(for:locale:)` takes no
    // calendar of its own (the brief's own signature) and resolves the date against the system
    // calendar, so every other calculation in these tests uses the same calendar to stay
    // consistent regardless of the machine's own time zone.
    private func makeWednesday() -> Date {
        var components = DateComponents()
        components.year = 2026
        components.month = 9
        components.day = 9 // 2026-09-09 is a Wednesday
        components.hour = 12
        return Calendar.current.date(from: components)!
    }

    func testScheduleMappingContentForTwoSchedulesOnAWednesday() {
        let monday = RedesignScheduleMapping.ScheduleInput(dayOfWeek: 2, startHour: 6, startMinute: 30, endHour: 7, endMinute: 30, isEnabled: true)
        let wednesday = RedesignScheduleMapping.ScheduleInput(dayOfWeek: 4, startHour: 9, startMinute: 30, endHour: 11, endMinute: 30, isEnabled: true)
        let content = RedesignScheduleMapping.content(
            schedules: [monday, wednesday], now: makeWednesday(), selectedDay: nil,
            calendarSyncEnabled: false, calendar: Calendar.current, locale: Locale(identifier: "en_US")
        )
        XCTAssertEqual(content.days.count, 7)
        XCTAssertEqual(content.days.map(\.letter), ["M", "T", "W", "T", "F", "S", "S"])
        XCTAssertEqual(content.days[2].number, "9") // Wednesday the 9th
        XCTAssertEqual(content.events.count, 2)
        XCTAssertEqual(content.selectedDay, 2, "Wednesday is index 2 in a Mon..Sun strip")
        XCTAssertTrue(content.agendaLabel.hasPrefix("Wednesday "), "\(content.agendaLabel)")
        XCTAssertEqual(content.agendaRows.count, 1)
        XCTAssertEqual(content.agendaRows[0].state, "Shielded")
        XCTAssertEqual(content.agendaRows[0].time, "9:30 AM – 11:30 AM")
        XCTAssertEqual(content.agendaCount, "1 of 1 shielded")
        XCTAssertNotNil(content.ruleLine)
        XCTAssertEqual(content.source, "", "sync disabled reads no source label")
    }

    /// Task 2 (ruling R-e): the month label is the month containing `now`, rendered by the
    /// mapping's own `LLLL` formatter — the one content field the Wednesday case above does not
    /// assert, and the one a locale change would silently move. A fixed August date proves it
    /// names the month rather than echoing `RedesignScheduleScreen.Copy.month`'s literal.
    ///
    /// *** NAMED MUTANT — returning `Copy.month` (or a "MMM" format) dies here. ***
    func testScheduleMappingMonthIsTheMonthContainingNow() {
        var components = DateComponents()
        components.year = 2026
        components.month = 8
        components.day = 12
        components.hour = 12
        let august = Calendar.current.date(from: components)!
        let content = RedesignScheduleMapping.content(
            schedules: [], now: august, selectedDay: nil,
            calendarSyncEnabled: false, calendar: Calendar.current, locale: Locale(identifier: "en_US")
        )
        XCTAssertEqual(content.month, "August")
    }

    func testScheduleMappingSourceIsCalendarOnlyWhenSyncIsEnabled() {
        let content = RedesignScheduleMapping.content(
            schedules: [], now: makeWednesday(), selectedDay: nil,
            calendarSyncEnabled: true, calendar: Calendar.current, locale: Locale(identifier: "en_US")
        )
        XCTAssertEqual(content.source, "Calendar")
        let disabled = RedesignScheduleMapping.content(
            schedules: [], now: makeWednesday(), selectedDay: nil,
            calendarSyncEnabled: false, calendar: Calendar.current, locale: Locale(identifier: "en_US")
        )
        XCTAssertEqual(disabled.source, "")
    }

    func testScheduleMappingRuleLineComesFromCopyBank() {
        let monday = RedesignScheduleMapping.ScheduleInput(dayOfWeek: 2, startHour: 6, startMinute: 30, endHour: 7, endMinute: 30, isEnabled: true)
        let content = RedesignScheduleMapping.content(
            schedules: [monday], now: makeWednesday(), selectedDay: nil,
            calendarSyncEnabled: false, calendar: Calendar.current, locale: Locale(identifier: "en_US")
        )
        let expectedName = ScheduleBoardCopy.scheduleName(dayName: ScheduleBoardCalendar.weekdayName(2), startHour: 6)
        XCTAssertEqual(content.ruleLine, CopyBank.ScheduleStates.ruleLine(names: [expectedName]))
    }

    func testScheduleMappingNoEnabledSchedulesGivesNilRuleLine() {
        let content = RedesignScheduleMapping.content(
            schedules: [], now: makeWednesday(), selectedDay: nil,
            calendarSyncEnabled: false, calendar: Calendar.current, locale: Locale(identifier: "en_US")
        )
        XCTAssertNil(content.ruleLine)
        XCTAssertTrue(content.events.isEmpty)
        XCTAssertTrue(content.agendaRows.isEmpty)
    }

    // MARK: - 4 · RedesignScheduleMapping.agendaLabel / agendaCount, directly

    func testScheduleMappingAgendaLabelIsWeekdayNameAndDayNumber() {
        let label = RedesignScheduleMapping.agendaLabel(for: makeWednesday(), locale: Locale(identifier: "en_US"))
        XCTAssertEqual(label, "Wednesday 9")
    }

    /// Mutant (c): `agendaCount` counting every row as shielded fails this — the mixed list must
    /// read "1 of 2", never "2 of 2".
    func testScheduleMappingAgendaCountCountsOnlyTheShieldedRows() {
        let rows = [
            RedesignScheduleContent.AgendaRow(id: "1", title: "A", time: "6 AM – 7 AM", state: "Shielded", isShielded: true),
            RedesignScheduleContent.AgendaRow(id: "2", title: "B", time: "8 AM – 9 AM", state: "Shield this", isShielded: false),
        ]
        XCTAssertEqual(RedesignScheduleMapping.agendaCount(rows: rows), "1 of 2 shielded")
        XCTAssertEqual(RedesignScheduleMapping.agendaCount(rows: []), "0 of 0 shielded")
    }

    // MARK: - 5 · RedesignClarityResolver — three outcomes

    func testClarityResolverThreeOutcomes() {
        XCTAssertEqual(RedesignClarityResolver.resolve(isLedgerUnreadable: true, hasAnySession: false), .unreadable)
        XCTAssertEqual(RedesignClarityResolver.resolve(isLedgerUnreadable: true, hasAnySession: true), .unreadable)
        XCTAssertEqual(RedesignClarityResolver.resolve(isLedgerUnreadable: false, hasAnySession: false), .empty)
        XCTAssertEqual(RedesignClarityResolver.resolve(isLedgerUnreadable: false, hasAnySession: true), .normal)
    }

    // MARK: - 6 · RedesignClarityMapping

    /// Mutant (b): mapping 0 to a 1pt bar fails this.
    func testClarityMappingBarsZeroDayIsHeightZero() {
        let bars = RedesignClarityMapping.bars(sessionSeconds: [0, 3600, 1800, 0, 900, 7200, 5400])
        XCTAssertEqual(bars.count, 7)
        XCTAssertEqual(bars[0].height, 0)
        XCTAssertEqual(bars[3].height, 0)
        XCTAssertEqual(bars.map(\.day).joined(), "SMTWTFS")
        XCTAssertGreaterThan(bars[5].height, 0, "the max day scales up, not to zero")
    }

    func testClarityMappingBarsAllZeroNeverDivesByZero() {
        let bars = RedesignClarityMapping.bars(sessionSeconds: Array(repeating: 0, count: 7))
        XCTAssertEqual(bars.map(\.height), Array(repeating: 0, count: 7))
    }

    func testClarityMappingFigureZeroSecondsIsZeroM() {
        XCTAssertEqual(RedesignClarityMapping.figure(allTimeFocusSeconds: 0), "0m")
    }

    func testClarityMappingStats() {
        let stats = RedesignClarityMapping.stats(weekFocusSeconds: 3700, allTimeFocusSeconds: 405_600)
        XCTAssertEqual(stats.map(\.label), ["redirected this week", "reclaimed all time"])
        XCTAssertEqual(stats[0].value, "1h 1m")
        XCTAssertEqual(stats[1].value, "112h 40m")
    }

    func testClarityMappingInsightsNilIsEmpty() {
        XCTAssertTrue(RedesignClarityMapping.insights(patternLine: nil).isEmpty)
        XCTAssertTrue(RedesignClarityMapping.insights(patternLine: "").isEmpty)
    }

    func testClarityMappingInsightsOneLineNoSub() {
        let insights = RedesignClarityMapping.insights(patternLine: "Your attention is clearest before noon.")
        XCTAssertEqual(insights.count, 1)
        XCTAssertEqual(insights[0].line, "Your attention is clearest before noon.")
        XCTAssertNil(insights[0].sub)
    }

    func testClarityMappingAuditRowsOmitsEmptyLists() {
        XCTAssertTrue(RedesignClarityMapping.auditRows(platforms: [], wants: []).isEmpty)
        let onlyWants = RedesignClarityMapping.auditRows(platforms: [], wants: ["Writing"])
        XCTAssertEqual(onlyWants.map(\.key), ["What matters"])
        let onlyPlatforms = RedesignClarityMapping.auditRows(platforms: ["Instagram"], wants: [])
        XCTAssertEqual(onlyPlatforms.map(\.key), ["Where it goes"])
        let both = RedesignClarityMapping.auditRows(platforms: ["Instagram", "TikTok"], wants: ["Writing"])
        XCTAssertEqual(both.map(\.key), ["Where it goes", "What matters"])
        XCTAssertEqual(both.map(\.value), ["Instagram, TikTok", "Writing"])
    }

    func testClarityMappingAuditTakenNilIsNil() {
        XCTAssertNil(RedesignClarityMapping.auditTaken(completedAt: nil, locale: Locale(identifier: "en_US")))
    }

    func testClarityMappingAuditTakenFormatsTakenPlusDayMonth() {
        let date = makeWednesday()
        let taken = RedesignClarityMapping.auditTaken(completedAt: date, locale: Locale(identifier: "en_US"))
        XCTAssertEqual(taken, "Taken 9 September")
    }

    func testClarityMappingHabitsCount() {
        XCTAssertEqual(RedesignClarityMapping.habitsCount(total: 5, unmarkedToday: 3), "2 of 5 today")
        XCTAssertEqual(RedesignClarityMapping.habitsCount(total: 5, unmarkedToday: 5), "0 of 5 today")
    }

    /// Mutant (d): `habitsState(0, false)` returning `.chosen` fails this.
    func testClarityMappingHabitsState() {
        XCTAssertEqual(RedesignClarityMapping.habitsState(activeCount: 0, isBound: false), .unset)
        XCTAssertEqual(RedesignClarityMapping.habitsState(activeCount: 3, isBound: true), .bound)
        XCTAssertEqual(RedesignClarityMapping.habitsState(activeCount: 3, isBound: false), .chosen)
    }

    // MARK: - 7 · RedesignCommunityResolver

    func testCommunityResolver() {
        XCTAssertEqual(RedesignCommunityResolver.resolve(isLoaded: true, postCount: 0), .quiet)
        XCTAssertEqual(RedesignCommunityResolver.resolve(isLoaded: false, postCount: 0), .normal)
        XCTAssertEqual(RedesignCommunityResolver.resolve(isLoaded: true, postCount: 3), .normal)
    }

    // MARK: - 8 · RedesignCommunityMapping

    /// Mutant (e): `items` setting a byline fails this — the live feed carries none (ruling T8).
    func testCommunityMappingItemsCarryNoByline() {
        let posts: [(slug: String, title: String, body: String)] = [
            ("morning-run", "A runner at dawn", "Six mornings off the feed, and the court by seven."),
        ]
        let items = RedesignCommunityMapping.items(posts: posts, assetExists: { _ in true })
        XCTAssertEqual(items.count, 1)
        XCTAssertNil(items[0].byline)
    }

    func testCommunityMappingItemsUseTheCandidateAssetWhenItExists() {
        let posts: [(slug: String, title: String, body: String)] = [("morning-run", "A runner at dawn", "Body")]
        let items = RedesignCommunityMapping.items(posts: posts, assetExists: { $0 == "community-morning-run" })
        XCTAssertEqual(items[0].asset, "community-morning-run")
        XCTAssertEqual(items[0].id, "morning-run")
        XCTAssertEqual(items[0].alt, "A runner at dawn")
        XCTAssertEqual(items[0].line, "Body")
    }

    func testCommunityMappingItemsFallBackWhenTheAssetDoesNotExist() {
        let posts: [(slug: String, title: String, body: String)] = [("morning-run", "A runner at dawn", "Body")]
        let items = RedesignCommunityMapping.items(posts: posts, assetExists: { _ in false })
        XCTAssertEqual(items[0].asset, RedesignCommunityMapping.fallbackAsset)
    }

    func testCommunityMappingPresence() {
        XCTAssertNil(RedesignCommunityMapping.presence(nil))
        XCTAssertEqual(RedesignCommunityMapping.presence(3), "3")
        XCTAssertEqual(RedesignCommunityMapping.presence(0), "0")
    }
}
