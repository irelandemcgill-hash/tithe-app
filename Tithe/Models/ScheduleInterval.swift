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

    func endDate(onOrAfter date: Date, calendar: Calendar = .current) -> Date? {
        guard contains(date, calendar: calendar) else { return nil }
        return calendar.date(bySettingHour: endMinutes / 60, minute: endMinutes % 60, second: 0, of: date)
    }
}
