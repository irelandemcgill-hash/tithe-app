import Foundation

/// A weekly block as `ScheduleService.makeWeeklySchedule` registers it: one Calendar weekday
/// (`FocusSchedule.dayOfWeek`), start and end as minutes after midnight.
///
/// No overnight wrap, and that is a reading of the code rather than a simplification.
/// `makeWeeklySchedule` (`ScheduleService.swift:134-144`) puts the SAME `weekday` on
/// `intervalStart` and `intervalEnd`, so a block that crossed midnight could not be registered
/// as one; `ScheduleEditorView.save()` (`:297-300`) refuses `endMinutes <= startMinutes` before
/// it ever gets that far, and the generated starting schedule tops out at 22:00 + 60 minutes
/// (`StartingScheduleBuilder.swift:33-55`). Both facts are pinned in `ShieldWayOutTests`.
struct ScheduleInterval: Equatable {
    let weekday: Int
    let startMinutes: Int
    let endMinutes: Int

    func contains(_ date: Date, calendar: Calendar = .current) -> Bool {
        let c = calendar.dateComponents([.weekday, .hour, .minute], from: date)
        guard let wd = c.weekday, let h = c.hour, let m = c.minute, wd == weekday else { return false }
        let now = h * 60 + m
        return now >= startMinutes && now < endMinutes
    }

    /// The block's end, never earlier than the moment asked about.
    ///
    /// The clamp is not defensive padding. `Calendar.date(bySettingHour:…)` resolves a REPEATED
    /// wall-clock time to its first occurrence, so during a DST fall-back (America/New_York,
    /// 2026-11-01, 01:00–01:59 twice) a 01:00–01:45 block asked for its end at the second 01:30
    /// was handed a 01:45 that had already passed — and a caller scheduling "lift at the end" on
    /// that fires an hour early. Pinned in `ShieldWayOutTests`.
    func endDate(onOrAfter date: Date, calendar: Calendar = .current) -> Date? {
        guard contains(date, calendar: calendar) else { return nil }
        guard let end = calendar.date(bySettingHour: endMinutes / 60, minute: endMinutes % 60, second: 0, of: date) else { return nil }
        return max(end, date)
    }
}
