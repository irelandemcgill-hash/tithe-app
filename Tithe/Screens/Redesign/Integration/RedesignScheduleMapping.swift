import SwiftUI

// MARK: - RedesignScheduleContent / RedesignScheduleResolver / RedesignScheduleMapping
//
// Other tabs plan (2026-09-13), Task 1 (G2, G6, G7; rulings T2, T3). `RedesignScheduleScreen`
// stays router-only visual and names no service (house rule, same shape as `ObligationScreens`);
// this file is the one place the screen's own `Fixture`/`Copy` shapes meet the member's real
// schedules. `RedesignScheduleContent.fixture` is built FROM `RedesignScheduleScreen.Fixture` and
// `.Copy` field for field, so the screen's default parameter renders byte-identical to today.
//
// `ScheduleInput` is plain values (`dayOfWeek`, `startHour`, ...), not `SchemaV4.FocusSchedule` —
// the mapping takes plain values so callers hand it primitives, never a SwiftData model or a
// service reference. Pinned row by row in `RedesignTabsMappingTests`.
struct RedesignScheduleContent: Equatable {
    struct Day: Equatable {
        let letter: String
        let number: String
    }

    struct Event: Identifiable, Equatable {
        /// `RedesignScheduleScreen.Fixture`'s own origin hour and per-hour height
        /// (`START = 6, ROW = 19`), duplicated here so this type's `top`/`height`
        /// need no outside constant — the brief's "move the geometry constants
        /// to where both can reach them" resolved by giving the content type its
        /// own copy rather than reaching back into the screen's `Fixture`.
        static let gridStartHour: Double = 6
        static let hourHeight: CGFloat = 19

        let id: String
        let day: Int
        let start: Double
        let end: Double
        let title: String
        let isShielded: Bool
        var isFree: Bool = false

        var top: CGFloat { CGFloat(start - Self.gridStartHour) * Self.hourHeight }
        var height: CGFloat { CGFloat(end - start) * Self.hourHeight - 2 }
    }

    struct AgendaRow: Identifiable, Equatable {
        let id: String
        let title: String
        let time: String
        let state: String
        let isShielded: Bool
    }

    let month: String
    let source: String
    let days: [Day]
    let selectedDay: Int
    let events: [Event]
    let agendaLabel: String
    let agendaRows: [AgendaRow]
    let agendaCount: String
    let ruleLine: String?

    /// Exactly `RedesignScheduleScreen.Fixture`'s (and `.Copy`'s) own values, transcribed field
    /// for field — never re-derived — so the screen's `.fixture` default renders the same pixels
    /// it always has. `Fixture`/`Copy` themselves are untouched by this plan (pins read them).
    static let fixture = RedesignScheduleContent(
        month: RedesignScheduleScreen.Copy.month,
        source: RedesignScheduleScreen.Copy.source,
        days: RedesignScheduleScreen.Fixture.days.map { Day(letter: $0.letter, number: $0.number) },
        selectedDay: RedesignScheduleScreen.Fixture.selectedDay,
        events: RedesignScheduleScreen.Fixture.events.map {
            Event(id: $0.id, day: $0.day, start: $0.start, end: $0.end,
                  title: $0.title, isShielded: $0.isShielded, isFree: $0.isFree)
        },
        agendaLabel: RedesignScheduleScreen.Fixture.agendaLabel,
        agendaRows: RedesignScheduleScreen.Fixture.agendaRows.map {
            AgendaRow(id: $0.id, title: $0.title, time: $0.time, state: $0.state, isShielded: $0.isShielded)
        },
        agendaCount: RedesignScheduleScreen.Fixture.agendaCount,
        ruleLine: RedesignScheduleScreen.Copy.ruleLine
    )
}

/// G2, ruling T2: `unreadable > permission > empty > normal`, the shipped
/// `unreadable > empty` order (`ScheduleMonthView.swift:131-143`) with `permission` inserted
/// between unreadable and empty because FD-9 keeps the takeover drawn as-is.
enum RedesignScheduleResolver {
    static func resolve(isStoreUnreadable: Bool, isCalendarPermissionMissing: Bool, hasEnabledSchedules: Bool) -> RedesignScheduleScreen.State {
        if isStoreUnreadable { return .unreadable }
        if isCalendarPermissionMissing { return .permission }
        if !hasEnabledSchedules { return .empty }
        return .normal
    }
}

/// Ruling T3: the week grid shows the member's own enabled `FocusSchedule`s only — no calendar
/// events (FD-46) — one event per enabled schedule, always shielded (a `FocusSchedule` IS the
/// member's shield rule); the source label is "Calendar" only when calendar sync is on, else the
/// empty string (absent — `RedesignScheduleScreen` hides it rather than rendering nothing-shaped).
enum RedesignScheduleMapping {

    struct ScheduleInput: Equatable {
        /// Calendar's own convention, 1 = Sunday … 7 = Saturday
        /// (`ScheduleBoardCalendar.weekdayName`, `StartingScheduleBuilder.resolveDays`).
        let dayOfWeek: Int
        let startHour: Int
        let startMinute: Int
        let endHour: Int
        let endMinute: Int
        let isEnabled: Bool
    }

    static func content(schedules: [ScheduleInput], now: Date, selectedDay: Int?, calendarSyncEnabled: Bool,
                         calendar: Calendar = .current, locale: Locale = .current) -> RedesignScheduleContent {
        var cal = calendar
        cal.locale = locale
        let days = Self.days(ofWeekContaining: now, calendar: cal, locale: locale)

        let todayWeekday = cal.component(.weekday, from: now)
        let todayIndex = ScheduleBoardCalendar.mondayFirstIndex(ofWeekday: todayWeekday)
        let selected = selectedDay ?? todayIndex

        // The shipped rule card's own order (`ScheduleMonthView.swift:534-541`):
        // `sortedForOverview` — Monday-first day, then start time — reproduced here over plain
        // values since this mapping never reaches for `SchemaV4.FocusSchedule`.
        let enabled = schedules.filter(\.isEnabled).sorted { lhs, rhs in
            let l = ScheduleBoardCalendar.mondayFirstIndex(ofWeekday: lhs.dayOfWeek)
            let r = ScheduleBoardCalendar.mondayFirstIndex(ofWeekday: rhs.dayOfWeek)
            if l != r { return l < r }
            if lhs.startHour != rhs.startHour { return lhs.startHour < rhs.startHour }
            return lhs.startMinute < rhs.startMinute
        }

        let events: [RedesignScheduleContent.Event] = enabled.map { schedule in
            let dayIndex = ScheduleBoardCalendar.mondayFirstIndex(ofWeekday: schedule.dayOfWeek)
            let title = ScheduleBoardCopy.scheduleName(
                dayName: ScheduleBoardCalendar.weekdayName(schedule.dayOfWeek),
                startHour: schedule.startHour
            )
            return RedesignScheduleContent.Event(
                id: "\(schedule.dayOfWeek)-\(schedule.startHour)-\(schedule.startMinute)-\(schedule.endHour)-\(schedule.endMinute)",
                day: dayIndex,
                start: Double(schedule.startHour) + Double(schedule.startMinute) / 60,
                end: Double(schedule.endHour) + Double(schedule.endMinute) / 60,
                title: title,
                isShielded: true
            )
        }

        // ZIP INVARIANT (Task 2, ruling R-e). The two sequences below are the SAME schedules in
        // the SAME order, filtered by the same predicate on the same `selected` index: `events`
        // is `enabled.map` (order-preserving, one event per enabled schedule) and `daySchedules`
        // is `enabled.filter`. So `zip` pairs each schedule with its own event, never with a
        // neighbour's, and neither side can be longer than the other. Recorded rather than
        // restructured because the pairing is what makes each agenda row's `id` (the event's) and
        // its `time` (the schedule's) belong to one rule — if `events` ever stops being a
        // one-for-one map of `enabled`, this zip must become a lookup by id, not a longer zip.
        let daySchedules = enabled.filter { ScheduleBoardCalendar.mondayFirstIndex(ofWeekday: $0.dayOfWeek) == selected }
        let agendaRows: [RedesignScheduleContent.AgendaRow] = zip(daySchedules, events.filter { $0.day == selected }).map { schedule, event in
            RedesignScheduleContent.AgendaRow(
                id: event.id,
                title: event.title,
                time: agendaTime(startHour: schedule.startHour, startMinute: schedule.startMinute,
                                  endHour: schedule.endHour, endMinute: schedule.endMinute),
                state: "Shielded",
                isShielded: true
            )
        }

        var seen = Set<String>()
        let names = enabled.map { schedule in
            ScheduleBoardCopy.scheduleName(dayName: ScheduleBoardCalendar.weekdayName(schedule.dayOfWeek), startHour: schedule.startHour)
        }.filter { seen.insert($0).inserted }

        let selectedDate = cal.date(byAdding: .day, value: selected - todayIndex, to: cal.startOfDay(for: now)) ?? now

        return RedesignScheduleContent(
            month: monthLabel(for: now, calendar: cal, locale: locale),
            source: calendarSyncEnabled ? "Calendar" : "",
            days: days,
            selectedDay: selected,
            events: events,
            agendaLabel: agendaLabel(for: selectedDate, locale: locale),
            agendaRows: agendaRows,
            agendaCount: agendaCount(rows: agendaRows),
            ruleLine: CopyBank.ScheduleStates.ruleLine(names: names)
        )
    }

    /// Mon..Sun letters and day numbers for the week containing `now` — the day strip's own
    /// shape (`RedesignScheduleScreen.Fixture.days`), derived rather than transcribed.
    static func days(ofWeekContaining now: Date, calendar: Calendar, locale: Locale) -> [RedesignScheduleContent.Day] {
        var cal = calendar
        cal.locale = locale
        let weekday = cal.component(.weekday, from: now)
        let mondayIndex = ScheduleBoardCalendar.mondayFirstIndex(ofWeekday: weekday)
        let startOfDay = cal.startOfDay(for: now)
        guard let monday = cal.date(byAdding: .day, value: -mondayIndex, to: startOfDay) else { return [] }
        let symbols = cal.veryShortWeekdaySymbols
        return (0..<7).compactMap { offset -> RedesignScheduleContent.Day? in
            guard let date = cal.date(byAdding: .day, value: offset, to: monday) else { return nil }
            let weekday = cal.component(.weekday, from: date)
            let letter = symbols.indices.contains(weekday - 1) ? symbols[weekday - 1] : ""
            return RedesignScheduleContent.Day(letter: letter, number: String(cal.component(.day, from: date)))
        }
    }

    /// "Wednesday 12" (P-10) — the selected day's full weekday name and day number.
    static func agendaLabel(for date: Date, locale: Locale) -> String {
        var cal = Calendar.current
        cal.locale = locale
        let weekday = cal.component(.weekday, from: date)
        let name = cal.weekdaySymbols.indices.contains(weekday - 1) ? cal.weekdaySymbols[weekday - 1] : ""
        return "\(name) \(cal.component(.day, from: date))"
    }

    /// `:1422`'s own arithmetic — `shieldedCount + ' of ' + dayEvents.length + ' shielded'`.
    static func agendaCount(rows: [RedesignScheduleContent.AgendaRow]) -> String {
        "\(rows.filter(\.isShielded).count) of \(rows.count) shielded"
    }

    /// Reproduces `RedesignScheduleScreen.Fixture.fmt`'s own rules (12-hour clock, minutes only
    /// when non-zero, a space before the meridiem) joined with an en dash and spaces — the
    /// fixture's own "6:30 AM – 7:30 AM" shape. `RedesignScheduleRowMapping.timeRange` was
    /// checked against this and differs (no spaces around its dash, and it collapses a shared
    /// meridiem to one), so this is its own small formatter rather than a reuse.
    static func agendaTime(startHour: Int, startMinute: Int, endHour: Int, endMinute: Int) -> String {
        "\(clock(hour: startHour, minute: startMinute)) – \(clock(hour: endHour, minute: endMinute))"
    }

    private static func clock(hour: Int, minute: Int) -> String {
        let meridiem = hour >= 12 ? "PM" : "AM"
        let twelve = hour % 12 == 0 ? 12 : hour % 12
        let mm = minute > 0 ? ":" + String(format: "%02d", minute) : ""
        return "\(twelve)\(mm) \(meridiem)"
    }

    private static func monthLabel(for date: Date, calendar: Calendar, locale: Locale) -> String {
        var cal = calendar
        cal.locale = locale
        let formatter = DateFormatter()
        formatter.calendar = cal
        formatter.locale = locale
        formatter.dateFormat = "LLLL"
        return formatter.string(from: date)
    }
}
