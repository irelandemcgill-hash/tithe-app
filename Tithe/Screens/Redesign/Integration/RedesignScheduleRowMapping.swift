import Foundation

// MARK: - RedesignScheduleRowMapping
//
// Part 2 plan 3, Task 3 (G9; ruling C3). The shipped draft is `[StartingScheduleBlock]`, one
// block per day per slot, unnamed (`StartingScheduleBuilder.swift:112-131`); the redesign reveal
// draws `RedesignScheduleRow`s (label, trailing value, note), three of them in the frame
// (`Tithe Prototype.dc.html:1270-1274`). This is the one place the two meet, pure so every rule
// below is pinned directly (`RedesignScheduleRowMappingTests`):
//
//   grouping  one row per distinct (startHour, startMinute, durationMinutes), in the order the
//             slot first appears in the draft (the builder emits days ascending, slots ascending
//             within a day, so this is slot order);
//   label     `CopyBank.StartingSchedule.timingLabel(answers.timing)`, the member's own declared
//             answer in the shipped words — existing copy, never a new string. A two-block amount
//             yields two rows with the same label and different notes (FD-28, founder);
//   value     the group's day set: all seven "Daily", exactly Monday to Friday "Mon–Fri" (both
//             frame-verbatim), exactly Saturday and Sunday "Sat–Sun" (PROPOSED, the frame draws
//             no weekend draft), anything else the abbreviated weekday names joined by ", "
//             (total; the intake's three choices never produce it);
//   note      the compact range the frame draws, "7:00–8:30 AM": en dash, no spaces, the
//             meridiem once when both ends share it and on each end when they do not
//             ("11:30 AM–1:00 PM"). Arithmetic, not `DateFormatter`, so the note reads the same
//             in every locale the way the frame's literal does.
enum RedesignScheduleRowMapping {

    static func rows(answers: IntakeAnswers, blocks: [StartingScheduleBlock]) -> [RedesignScheduleRow] {
        let label = CopyBank.StartingSchedule.timingLabel(answers.timing)
        return groups(in: blocks).map { group in
            RedesignScheduleRow(
                label: label,
                value: coverageLabel(days: group.days),
                note: timeRange(startHour: group.startHour, startMinute: group.startMinute, durationMinutes: group.durationMinutes)
            )
        }
    }

    // MARK: - grouping

    struct SlotGroup: Equatable {
        let startHour: Int
        let startMinute: Int
        let durationMinutes: Int
        var days: Set<Int>
    }

    /// One group per distinct slot, first-appearance order, each carrying the days it covers.
    static func groups(in blocks: [StartingScheduleBlock]) -> [SlotGroup] {
        var groups: [SlotGroup] = []
        for block in blocks {
            if let i = groups.firstIndex(where: {
                $0.startHour == block.startHour && $0.startMinute == block.startMinute && $0.durationMinutes == block.durationMinutes
            }) {
                groups[i].days.insert(block.dayOfWeek)
            } else {
                groups.append(SlotGroup(startHour: block.startHour, startMinute: block.startMinute,
                                        durationMinutes: block.durationMinutes, days: [block.dayOfWeek]))
            }
        }
        return groups
    }

    // MARK: - trailing value

    /// Calendar weekday integers, 1 = Sunday … 7 = Saturday (`StartingScheduleBuilder.resolveDays`).
    static func coverageLabel(days: Set<Int>) -> String {
        if days == Set(1...7) { return Copy.daily }
        if days == Set(2...6) { return Copy.monFri }
        if days == Set([1, 7]) { return Copy.satSun }
        let symbols = Calendar.current.shortWeekdaySymbols
        return days.sorted().compactMap { (1...7).contains($0) ? symbols[$0 - 1] : nil }.joined(separator: ", ")
    }

    // MARK: - note

    static func timeRange(startHour: Int, startMinute: Int, durationMinutes: Int) -> String {
        let startTotal = startHour * 60 + startMinute
        let endTotal = (startTotal + durationMinutes) % (24 * 60)
        let start = clock(minutesFromMidnight: startTotal)
        let end = clock(minutesFromMidnight: endTotal)
        if start.meridiem == end.meridiem {
            return "\(start.time)\(Copy.dash)\(end.time) \(end.meridiem)"
        }
        return "\(start.time) \(start.meridiem)\(Copy.dash)\(end.time) \(end.meridiem)"
    }

    private static func clock(minutesFromMidnight total: Int) -> (time: String, meridiem: String) {
        let hour24 = total / 60
        let minute = total % 60
        let hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12
        return ("\(hour12):" + String(format: "%02d", minute), hour24 < 12 ? Copy.am : Copy.pm)
    }

    /// The frame's own trailing values (`Tithe Prototype.dc.html:1271-1273`) and the note's
    /// punctuation; `satSun` is PROPOSED (FD-28).
    enum Copy {
        static let daily = "Daily"
        static let monFri = "Mon–Fri"
        static let satSun = "Sat–Sun"
        static let dash = "–"
        static let am = "AM"
        static let pm = "PM"
    }
}
