import Foundation

struct CalendarEventProxy: Codable, Equatable {
    let eventIdentifier: String
    /// EKCalendar.title — the CONTAINER the event lives on ("Work",
    /// "Personal"), never the event's own name. Kept for the fields that
    /// genuinely want the calendar (none currently render it to a member);
    /// display surfaces must use `eventTitle` instead — see the fix report
    /// for the regression this distinction guards (task 6 follow-up).
    let calendarTitle: String
    /// EKEvent.title — the scheduled item's own name ("Deep Work",
    /// "Team standup"). Defaulted to "" so existing call sites (and any
    /// already-persisted `AppGroup.Keys.calendarPendingEvent` JSON that
    /// predates this field) keep compiling/decoding; `CalendarService`
    /// always populates it with a real title or the "An event" fallback —
    /// see `CalendarService.eventTitle(from:)`.
    let eventTitle: String
    let startDate: Date
    let endDate: Date

    init(eventIdentifier: String, calendarTitle: String, eventTitle: String = "",
         startDate: Date, endDate: Date) {
        self.eventIdentifier = eventIdentifier
        self.calendarTitle = calendarTitle
        self.eventTitle = eventTitle
        self.startDate = startDate
        self.endDate = endDate
    }
}
