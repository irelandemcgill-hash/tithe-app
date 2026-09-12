import Foundation

/// Part 2 plan 3, Task 4 (G13; ruling C4). `OnboardingState.startingScheduleEarliestHour` is a
/// 24-hour value (`StartingScheduleBuilder.earliestStartHour`, `:147-149`); the node's sub line
/// prints a bare 12-hour number with no minutes and no meridiem ("You start reclaiming tomorrow
/// at 7.", `Tithe Prototype.dc.html:1284`). This is the retired lane's
/// `CopyBank.Celebration.reclaimLine(startHour24:)` rule (`e322721`), carried as a pure mapping
/// rather than as copy: midnight and noon read 12, everything else `hour % 12`; nil stays nil so
/// the screen drops the line (its own pinned no-draft behaviour).
enum RedesignCelebrationMapping {
    static func displayHour(from24 hour: Int?) -> Int? {
        guard let hour else { return nil }
        let twelve = hour % 12
        return twelve == 0 ? 12 : twelve
    }
}
