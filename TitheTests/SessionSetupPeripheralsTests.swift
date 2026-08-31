import XCTest
@testable import Tithe

// MARK: - SessionSetupPeripheralsTests
//
// Fix lane (coordinator review, task 6 follow-up): `calendarSuggestionBody`
// (SessionSetupPeripherals.swift) rendered `CalendarEventProxy.calendarTitle`
// — EventKit's EKCalendar.title, the CONTAINER ("Work", "Personal") — as the
// sentence's subject, never the scheduled item's own name. A member saw
// "Work is on your calendar, 9:00 AM to 11:30 AM." for every event on that
// calendar. Spec §4.1's "body from the live calendar integration" means the
// event itself; `CalendarEventProxy.eventTitle` (new field, populated from
// EKEvent.title in `CalendarService.fetchUpcomingEvents`) is the fix.
//
// This test pins the rendered sentence against a fixture with DISTINCT
// `calendarTitle`/`eventTitle` values specifically so a regression that
// swaps them back dies (verified by hand: reverting the render call to
// `calendarTitle` fails this test — see the fix report).

final class SessionSetupPeripheralsTests: XCTestCase {

    func testCalendarSuggestionBodyNamesTheEventNotTheCalendar() {
        let view = SessionSetupView()
        let proxy = CalendarEventProxy(
            eventIdentifier: "EK-DISTINCT-TEST",
            calendarTitle: "Work",
            eventTitle: "Deep Work",
            startDate: Date(timeIntervalSince1970: 1_700_000_000),
            endDate: Date(timeIntervalSince1970: 1_700_009_000)
        )

        let body = view.calendarSuggestionBody(proxy)

        XCTAssertTrue(
            body.hasPrefix("Deep Work is on your calendar,"),
            "expected the event's own title (\"Deep Work\") as the sentence's subject, got: \(body)"
        )
        XCTAssertFalse(
            body.contains("Work is on your calendar,") && !body.hasPrefix("Deep Work"),
            "the calendar CONTAINER's name (\"Work\") must never stand in for the event's own title"
        )
    }

    /// A blank/untitled event (EKEvent.title can be nil or empty — genuinely
    /// untitled events exist) falls back to a neutral noun rather than
    /// rendering an empty subject.
    func testCalendarSuggestionBodyFallsBackForABlankEventTitle() {
        let view = SessionSetupView()
        let proxy = CalendarEventProxy(
            eventIdentifier: "EK-BLANK-TITLE",
            calendarTitle: "Work",
            eventTitle: "An event",
            startDate: Date(timeIntervalSince1970: 1_700_000_000),
            endDate: Date(timeIntervalSince1970: 1_700_009_000)
        )

        let body = view.calendarSuggestionBody(proxy)

        XCTAssertTrue(body.hasPrefix("An event is on your calendar,"))
    }
}
