import Foundation

// MARK: - StartingScheduleBuilder
//
// Pure generator for the Starting Schedule feature (Phase 1). Takes the user's
// declared intake answers + audit-derived signal and produces a draft set of
// focus blocks. No side effects, no persistence, no Apple framework imports —
// the output is held in memory and shown on the review surface; only on user
// acceptance is it converted to FocusSchedule rows via ScheduleService.
//
// Design rules (locked CMO rulings — see StartingSchedule.swift header):
//   - "Considered starting point": 1–2 modest blocks per day, never an all-day
//     lockdown. Even `structuredDay` is two ~1h blocks (≤2h/day total).
//   - Static: the audit signal does NOT scale the schedule. A heavier audit
//     never produces a heavier plan — that would be the app deciding the user
//     should do more (the escalation the rulings forbid).
//   - Built from DECLARED signal only (the 3 intake answers). The app set is
//     the opaque FamilyActivitySelection blob, reused as-is.

enum StartingScheduleBuilder {

    // MARK: - Block Template

    /// (startHour, startMinute) anchors per timing. Two anchors so the
    /// multi-block amounts have a deterministic, collision-free second slot.
    /// Evening/late-night use tighter spacing so the second block still lands
    /// before the day rolls over.
    private struct TimingAnchors {
        let first: (hour: Int, minute: Int)
        let second: (hour: Int, minute: Int)
    }

    private static func anchors(for timing: AttentionTiming) -> TimingAnchors {
        switch timing {
        case .morning:
            return TimingAnchors(first: (8, 0), second: (13, 0))
        case .workday:
            return TimingAnchors(first: (10, 0), second: (15, 0))
        case .evening:
            return TimingAnchors(first: (18, 0), second: (20, 0))
        case .lateNight:
            return TimingAnchors(first: (20, 0), second: (22, 0))
        }
    }

    /// Per-block duration in minutes, by amount. `oneShortBlock` is a single
    /// short block; `coupleBlocks` is two moderate blocks; `structuredDay` is
    /// two full blocks — still capped (never all-day) per the "considered
    /// starting point" rule.
    private static func durationMinutes(for amount: FocusAmount) -> Int {
        switch amount {
        case .oneShortBlock: return 30
        case .coupleBlocks:  return 45
        case .structuredDay: return 60
        }
    }

    /// How many blocks per day, by amount.
    private static func blockCount(for amount: FocusAmount) -> Int {
        switch amount {
        case .oneShortBlock: return 1
        case .coupleBlocks:  return 2
        case .structuredDay: return 2
        }
    }

    // MARK: - Day Resolution

    /// Resolves `DayCoverage` to a normalized, sorted, deduped list of day
    /// integers in the Calendar convention (1 = Sunday … 7 = Saturday).
    /// Out-of-range values in a custom set are dropped.
    static func resolveDays(_ coverage: DayCoverage) -> [Int] {
        switch coverage {
        case .everyDay:
            return [1, 2, 3, 4, 5, 6, 7]
        case .weekdays:
            // Monday(2) … Friday(6)
            return [2, 3, 4, 5, 6]
        case .custom(let days):
            return Array(Set(days.filter { (1...7).contains($0) })).sorted()
        }
    }

    // MARK: - Build

    /// Builds the draft starting schedule. Deterministic for a given
    /// (answers, signal) pair except for per-block UUIDs.
    ///
    /// Blocks are emitted grouped by day (ascending), and within a day by start
    /// time (ascending) — the order the review surface displays them.
    ///
    /// - Parameters:
    ///   - answers: the user's 3 declared intake answers.
    ///   - signal: audit-derived context + tithe method/amount + opaque app
    ///     selection. NOTE: `selectedPlatformCount` is intentionally unused in
    ///     generation (anti-escalation) — see AuditSignal docs.
    /// - Returns: draft blocks, or an empty array if the resolved day set is
    ///   empty (e.g. an empty custom coverage).
    static func build(answers: IntakeAnswers, signal: AuditSignal) -> [StartingScheduleBlock] {
        let days = resolveDays(answers.days)
        guard !days.isEmpty else { return [] }

        let anchors = anchors(for: answers.timing)
        let duration = durationMinutes(for: answers.amount)
        let count = blockCount(for: answers.amount)

        // The within-day slots, ascending. count is 1 or 2.
        let slots: [(hour: Int, minute: Int)] = count == 1
            ? [anchors.first]
            : [anchors.first, anchors.second]

        var blocks: [StartingScheduleBlock] = []
        for day in days {
            for slot in slots {
                blocks.append(
                    StartingScheduleBlock(
                        dayOfWeek: day,
                        startHour: slot.hour,
                        startMinute: slot.minute,
                        durationMinutes: duration,
                        redirectMethod: signal.titheMethod,
                        redirectAmount: signal.titheAmount,
                        appSelectionData: signal.appSelectionData
                    )
                )
            }
        }
        return blocks
    }

    // MARK: - Celebration Hour Derivation

    /// The earliest-starting block's 24-hour start hour, across every day
    /// the draft covers (Onboarding Redesign Task 11, OB-1: celebration's
    /// dynamic "You start reclaiming tomorrow at {hour}." derives from the
    /// draft's REAL earliest block, never a fixed illustrative one). Ties
    /// (two blocks starting at the same time on different days) all resolve
    /// to that same hour — only the time of day matters, not which day.
    ///
    /// `nil` for an empty draft — the "Start from nothing" reveal choice, or
    /// an empty resolved day set, produce no accepted blocks at all, and
    /// `CopyBank.Celebration.reclaimLine(startHour24:)` treats `nil` as
    /// "nothing true to report," never a fabricated default.
    ///
    /// Pure and minute-aware: a 7:45 block outranks an 8:00 block even
    /// though the member-facing sentence only ever states the hour.
    static func earliestStartHour(in blocks: [StartingScheduleBlock]) -> Int? {
        blocks.min { ($0.startHour, $0.startMinute) < ($1.startHour, $1.startMinute) }?.startHour
    }
}
