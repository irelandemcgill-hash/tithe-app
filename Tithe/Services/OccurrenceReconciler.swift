import Foundation

// MARK: - OccurrenceReconciler

/// Turns enabled schedules into settled occurrences, once each.
///
/// Materialises BACKWARD from a watermark rather than forward at
/// schedule-creation time: forward materialisation drifts the moment a schedule
/// changes and leaves orphans when one is deleted.
enum OccurrenceReconciler {

    /// Start-of-day dates strictly after `after` and on or before `through`
    /// whose weekday matches the schedule's.
    ///
    /// `SchemaV4.FocusSchedule.dayOfWeek` is a single `Int` — one schedule is
    /// ONE weekday, not a set.
    static func datesNeedingOccurrences(
        scheduleDayOfWeek: Int,
        after: Date,
        through: Date,
        calendar: Calendar
    ) -> [Date] {
        var result: [Date] = []
        var cursor = calendar.startOfDay(for: after)
        let end = calendar.startOfDay(for: through)

        // ADVANCE BEFORE APPENDING. `after` (the watermark) is already evaluated
        // — this loop must never consider it again. Advancing `cursor` to the
        // next day before ever checking/appending it is what excludes the
        // watermark day, not the `<` on the loop condition above. Reordering
        // this to check-then-advance would silently re-judge settled history:
        // it would evaluate `cursor == after` on the first pass and, if that
        // day's weekday matches, re-append a day that was already recorded.
        while cursor < end {
            guard let next = calendar.date(byAdding: .day, value: 1, to: cursor) else { break }
            cursor = next
            if cursor > end { break }
            if calendar.component(.weekday, from: cursor) == scheduleDayOfWeek {
                result.append(cursor)
            }
        }
        return result
    }

    /// The concrete window for a scheduled time-of-day on a given date, or nil
    /// when that clock time does not exist on that date.
    ///
    /// Daylight saving, spring forward: the nominal time is skipped entirely by
    /// the calendar. §2.3 — absence over invention. A window that could not
    /// have happened is not a window a member failed to keep, so it produces no
    /// record at all rather than a `.notStarted` they could never have avoided.
    ///
    /// Fall back (the time occurs twice): `Calendar` returns the FIRST, which is
    /// what we want — the earlier of two identical clock readings is the one a
    /// member would have acted on.
    static func plannedWindow(
        on day: Date,
        startTime: Date,
        endTime: Date,
        calendar: Calendar
    ) -> (start: Date, end: Date)? {
        let dayComponents = calendar.dateComponents([.year, .month, .day], from: day)
        let startClock = calendar.dateComponents([.hour, .minute], from: startTime)
        let endClock = calendar.dateComponents([.hour, .minute], from: endTime)

        var startComponents = DateComponents()
        startComponents.year = dayComponents.year
        startComponents.month = dayComponents.month
        startComponents.day = dayComponents.day
        startComponents.hour = startClock.hour
        startComponents.minute = startClock.minute

        var endComponents = startComponents
        endComponents.hour = endClock.hour
        endComponents.minute = endClock.minute

        // `Calendar.date(from:)` does NOT return nil for a clock time skipped by
        // daylight saving — it silently snaps to the nearest valid instant. These
        // re-reads are the only thing that detects the skip: if the hour we get
        // back doesn't match the hour we asked for, the requested time never
        // existed on this date.
        guard let start = calendar.date(from: startComponents),
              let end = calendar.date(from: endComponents),
              calendar.component(.hour, from: start) == startClock.hour,
              calendar.component(.hour, from: end) == endClock.hour
        else { return nil }

        return (start, end)
    }
}
