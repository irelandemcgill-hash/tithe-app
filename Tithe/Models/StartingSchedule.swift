import Foundation

// MARK: - Starting Schedule
//
// Pure value types for the Starting Schedule feature (Phase 1).
// After the Algorithm Audit, Tithe hands the user a *starting schedule* — a
// set of recurring focus blocks built from what they told us, fully editable,
// with NO app-driven escalation. The user owns it from the first moment.
//
// CRITICAL framing (locked CMO rulings — do not relitigate without CMO):
//   - This is built from DECLARED signal (the intake answers), never MEASURED
//     signal. Apple's Screen Time model makes real usage unreadable by app
//     logic, and measurement-based generation would be "the algorithm calling
//     the algorithm manipulative" — exactly what the audit critiques.
//   - The output is a "considered starting point" (the tailor model: something
//     to react to), NOT a "realistic yet aspirational" plan (the personal-
//     trainer model — rejected as an imported productivity-app value system).
//   - Static, full stop. No escalation. The user escalates by consciously
//     editing; the friction of that edit is the mechanism. The builder must
//     never inflate the schedule based on audit "intensity" — that would be
//     the app deciding the user's future commitments.
//
// These types are intentionally free of SwiftData / Apple framework imports so
// the builder is a pure, fully unit-testable function. Acceptance (writing
// FocusSchedule rows via ScheduleService) happens in a later layer.

// MARK: - AttentionTiming

/// When the user reports their attention slips most. Maps to block *timing*.
/// Wording shown to the user is owned by the CMO — these are the parameter
/// values, not the question copy.
enum AttentionTiming: String, Codable, CaseIterable, Identifiable {
    case morning
    case workday
    case evening
    case lateNight

    var id: String { rawValue }
}

// MARK: - FocusAmount

/// How much focused time feels right to START with. Maps to block *count* and
/// *duration*. Deliberately capped — even `structuredDay` is two modest blocks,
/// never an all-day lockdown that sets the user up to fail (CMO "considered
/// starting point" rule).
enum FocusAmount: String, Codable, CaseIterable, Identifiable {
    case oneShortBlock
    case coupleBlocks
    case structuredDay

    var id: String { rawValue }
}

// MARK: - DayCoverage

/// Which days the starting schedule covers. Maps to `dayOfWeek` rows.
/// Day integers follow the Calendar/`DateComponents.weekday` convention used
/// throughout the app: 1 = Sunday … 7 = Saturday (weekdays = 2…6).
enum DayCoverage: Equatable {
    case everyDay
    case weekdays
    /// Explicit day set. Values are normalized (validated 1...7, deduped,
    /// sorted) by the builder; callers may pass any order.
    case custom([Int])
}

// MARK: - DayChoice

/// The day options offered in the intake UI. Maps to the builder's `DayCoverage`.
/// Phase 1 offers the three common cases; a freeform custom-day picker is a later
/// nicety. Weekends = Saturday + Sunday in the Calendar convention (1=Sun…7=Sat).
enum DayChoice: String, CaseIterable, Identifiable {
    case everyDay
    case weekdays
    case weekends

    var id: String { rawValue }

    var coverage: DayCoverage {
        switch self {
        case .everyDay: return .everyDay
        case .weekdays: return .weekdays
        case .weekends: return .custom([1, 7])
        }
    }
}

// MARK: - IntakeAnswers

/// The 3 core intake answers. A 4th/5th question (platform priority, purpose)
/// may be added later only if it earns its place; Phase 1 leans to 3 and infers
/// the rest. Final question wording is owned by the CMO.
struct IntakeAnswers: Equatable {
    let timing: AttentionTiming
    let amount: FocusAmount
    let days: DayCoverage
}

// MARK: - AuditSignal

/// Audit-derived context available at generation time. Carried for the review
/// surface ("built from what you told us") and Phase 2, and for future use.
///
/// IMPORTANT: Phase 1 deliberately does NOT use `selectedPlatformCount` to
/// scale block count or duration. Letting a heavier audit produce a heavier
/// schedule would be the app deciding the user should do more — the escalation
/// the locked rulings forbid. The schedule shape is driven solely by the
/// intake answers; the audit signal informs targeting/framing, not intensity.
struct AuditSignal: Equatable {
    /// Number of platforms the user selected in the audit (audit
    /// `selectedPlatforms.count`). Reserved — see note above.
    let selectedPlatformCount: Int

    /// The user's configured tithe method (rawValue stored on each block so it
    /// matches the existing `FocusSchedule.redirectMethod` string field).
    let titheMethod: String?

    /// The user's configured tithe amount, attached to each block.
    let titheAmount: Double

    /// The opaque `FamilyActivitySelection` blob (the exact app set to block).
    /// Reused as-is — no app names or usage needed, by Apple's design.
    let appSelectionData: Data?

    init(
        selectedPlatformCount: Int = 0,
        titheMethod: String? = nil,
        titheAmount: Double = 0,
        appSelectionData: Data? = nil
    ) {
        self.selectedPlatformCount = selectedPlatformCount
        self.titheMethod = titheMethod
        self.titheAmount = titheAmount
        self.appSelectionData = appSelectionData
    }
}

// MARK: - StartingScheduleBlock

/// A single draft focus block. NOT a SwiftData model — this is the builder's
/// output, held in memory and shown on the review surface. Only on user
/// acceptance is it converted to a `FocusSchedule` row via `ScheduleService`.
///
/// Time-of-day is represented as (hour, minute) + duration rather than `Date`
/// so the builder stays pure and timezone-free; the acceptance layer composes
/// `startTime`/`endTime` `Date`s from these components.
struct StartingScheduleBlock: Equatable, Identifiable {
    let id: UUID
    /// 1 = Sunday … 7 = Saturday (Calendar/`DateComponents.weekday`).
    let dayOfWeek: Int
    let startHour: Int
    let startMinute: Int
    let durationMinutes: Int
    /// `TitheMethod.rawValue`, mirrored onto `FocusSchedule.redirectMethod`.
    let redirectMethod: String?
    let redirectAmount: Double
    let appSelectionData: Data?

    init(
        id: UUID = UUID(),
        dayOfWeek: Int,
        startHour: Int,
        startMinute: Int,
        durationMinutes: Int,
        redirectMethod: String?,
        redirectAmount: Double,
        appSelectionData: Data?
    ) {
        self.id = id
        self.dayOfWeek = dayOfWeek
        self.startHour = startHour
        self.startMinute = startMinute
        self.durationMinutes = durationMinutes
        self.redirectMethod = redirectMethod
        self.redirectAmount = redirectAmount
        self.appSelectionData = appSelectionData
    }

    /// Equatable that ignores `id` (which is random per generation) so tests
    /// can assert on the meaningful shape of a block.
    static func == (lhs: StartingScheduleBlock, rhs: StartingScheduleBlock) -> Bool {
        lhs.dayOfWeek == rhs.dayOfWeek &&
        lhs.startHour == rhs.startHour &&
        lhs.startMinute == rhs.startMinute &&
        lhs.durationMinutes == rhs.durationMinutes &&
        lhs.redirectMethod == rhs.redirectMethod &&
        lhs.redirectAmount == rhs.redirectAmount &&
        lhs.appSelectionData == rhs.appSelectionData
    }
}

// MARK: - Shared time-range formatting

/// Cached formatter — allocating a DateFormatter per row render is the
/// classic list-scroll tax; both schedule surfaces share this one instance.
private let sharedTimeRangeFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.timeStyle = .short
    return formatter
}()

extension Date {
    /// "9:00 AM – 10:30 AM" — the one time-range format the schedule surfaces
    /// (StartingScheduleFlowView, ScheduleListView) render. Consolidated from
    /// two identical private implementations (2026-07 audit).
    func formattedTimeRange(to end: Date) -> String {
        "\(sharedTimeRangeFormatter.string(from: self)) – \(sharedTimeRangeFormatter.string(from: end))"
    }
}
