import Foundation

/// A weekly block as the adoption policy sees it: a value, so the policy is pure and testable
/// without SwiftData. Built from `SchemaV4.FocusSchedule` by `ScheduleService`.
struct ScheduleBlock: Equatable {
    let id: UUID
    let isEnabled: Bool
    let interval: ScheduleInterval
    let appSelectionData: Data?
}

/// Which scheduled block, if any, should become a real session right now (FD-119: a scheduled
/// block IS a session). Pure: every input is passed in.
enum ScheduleAdoption {
    /// DeviceActivity refuses to monitor an interval shorter than 15 minutes
    /// (`CalendarService.minimumIntervalSeconds`). An adopted session registers a raw
    /// now…now+N interval with the platform (`ShieldEnforcementService.startMonitoring`), so a
    /// remainder under this floor would hand shield ownership to a session whose interval never
    /// exists — the block's own `intervalDidEnd` then clears nothing, and the shield stays up
    /// until the member relaunches (ruling B-14). The OS-guaranteed lift at the block's own end
    /// beats a session record for the last quarter hour.
    static let minimumAdoptableMinutes = 15

    /// Whether the member ended a session EARLY inside THIS occurrence of the block (ruling B-6).
    ///
    /// The consumed mark alone does not cover it: a manual session started before the block and
    /// ended early once the block was running was never adopted, so the block was never marked —
    /// and it is still in progress. Adopting it there would re-shield a member who has just paid
    /// to leave. Same local day AND inside the interval, so last week's exit through the same
    /// weekly interval, and this morning's exit before the block began, both leave it adoptable.
    static func leftEarly(during block: ScheduleBlock, lastEarlyExit: Date?, now: Date, calendar: Calendar) -> Bool {
        guard let exit = lastEarlyExit, dayStamp(exit, calendar: calendar) == dayStamp(now, calendar: calendar) else { return false }
        return block.interval.contains(exit, calendar: calendar)
    }

    /// Enabled, its interval contains `now`, it names apps, it has not already been adopted today,
    /// and the member did not pay to leave inside it today. Of several, the one that started
    /// earliest; a tie in start minute is broken by `id.uuidString` ascending so the choice does
    /// not depend on array order.
    static func candidate(in blocks: [ScheduleBlock], now: Date, consumedOn: (UUID) -> String?, calendar: Calendar, lastEarlyExit: Date? = nil) -> ScheduleBlock? {
        let today = dayStamp(now, calendar: calendar)
        return blocks
            .filter { $0.isEnabled && $0.appSelectionData != nil && $0.interval.contains(now, calendar: calendar) && consumedOn($0.id) != today
                      && !leftEarly(during: $0, lastEarlyExit: lastEarlyExit, now: now, calendar: calendar)
                      && (minutesToEnd(of: $0, now: now, calendar: calendar) ?? 0) >= minimumAdoptableMinutes }
            .min { a, b in
                if a.interval.startMinutes != b.interval.startMinutes {
                    return a.interval.startMinutes < b.interval.startMinutes
                }
                return a.id.uuidString < b.id.uuidString
            }
    }

    /// Whole minutes from `now` to the block's end; nil when less than one remains.
    static func minutesToEnd(of block: ScheduleBlock, now: Date, calendar: Calendar) -> Int? {
        guard let end = block.interval.endDate(onOrAfter: now, calendar: calendar) else { return nil }
        let minutes = Int(end.timeIntervalSince(now) / 60)
        return minutes >= 1 ? minutes : nil
    }

    /// The local calendar day, in the PASSED calendar — never `Calendar.current`, so which process
    /// (app, background refresh, extension) runs this never changes which day a block is marked
    /// consumed on.
    static func dayStamp(_ date: Date, calendar: Calendar) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }
}
