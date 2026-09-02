import SwiftUI
import FamilyControls

// MARK: - Schedule board shared layer (mid-fi boards 01A / 01B)
//
// Shared pieces for the Schedule calendar suite outline: the "Schedule
// Overview" row + section, the member's read-only method + rate summary,
// and the Monday-first calendar helpers.
//
// Task 12 (MONTH → WEEK rebuild): ScheduleMonthView's week board now shows
// its own per-day agenda inline (day-strip/grid selection drives
// `ScheduleOverviewSection` filtered to the selected day) rather than
// pushing to a separate day screen — the comp's own day-strip tap does the
// same thing (sets selection state, no navigation). ScheduleDayView (board
// 01B) is UNREFERENCED as of this task — its month-grid push site was
// retired, and no other call site exists (grepped). Left in place rather
// than deleted (out of this task's file list) and disclosed for the
// refactor-cleaner queue, per this codebase's established practice of
// disclosing rather than silently deleting or silently carrying dead code.
//
// DATA IS READ-ONLY here. Rows display `SchemaV4.FocusSchedule` (the same
// SwiftData source ScheduleListView queries) and never mutate it — the
// enable/disable Toggle from ScheduleListView is deliberately NOT ported;
// its place is taken by the read-only Active/Paused pill. Editing flows
// through the existing ScheduleEditorView route owned by the host views.
//
// METHOD + RATE are the member's GLOBAL values (OnboardingStore), not the
// per-schedule redirect fields — founder ruling, DESIGNER-FEEDBACK-UX-PASS-2
// §2: one method per member at launch; the boards' method step is a
// read-only summary. Never a hardcoded dollar figure.

// MARK: - ScheduleBoardCopy

/// CopyBank candidate — migrate at next CopyBank pass.
/// Board-driven strings for the Schedule calendar suite. Register: warm for
/// the world (empty state), clear for the method + rate summary. Standard
/// capitalization, no exclamation points, no em dashes (voice v2).
enum ScheduleBoardCopy {

    // Board 01A — top bar (task 12: week board — comp `calViews`/day-strip)
    static let addSchedule = "Add Schedule"

    /// Week-paging accessibility labels (task 12 — the comp draws no
    /// prev/next control for this board; real, working paging added per
    /// the plan's Screen Interrogation requirement rather than shipping a
    /// third decorative chevron — the pre-task-12 month grid's own chevron
    /// was explicitly "static until month paging lands", and
    /// ScheduleDayView.dayHeader's still is, in the now-unreferenced file).
    static let previousWeek = "Previous week"
    static let nextWeek = "Next week"

    // Board 01A/01B — overview section
    static let overviewHeader = "Schedule Overview"
    static let activePill = "Active"
    static let pausedPill = "Paused"

    // Board Schedule Create 01A — empty state
    static let emptyTitle = "Your attention has no protected time yet."
    static let emptySubtitle = "Add a schedule to change that."
    static let emptyCTA = "Add a schedule"

    // Board 01B — day view
    static let dayEmptyOverview = "No schedules on this day yet."

    /// "Monday morning" — the derived display name for a schedule (the model
    /// has no name field; the name is honest derivation from the member's
    /// chosen day + start hour).
    static func scheduleName(dayName: String, startHour: Int) -> String {
        "\(dayName) \(ScheduleBoardCalendar.daypart(forHour: startHour))"
    }

    /// "Mondays, 9:00 AM – 10:30 AM"
    static func daysTimeLine(dayName: String, timeRange: String) -> String {
        "\(dayName)s, \(timeRange)"
    }

    /// "Protects 3 apps" / "Protects 1 app" / "No apps chosen yet"
    static func appsSummary(count: Int?) -> String {
        guard let count, count > 0 else { return "No apps chosen yet" }
        return count == 1 ? "Protects 1 app" : "Protects \(count) apps"
    }

    /// "Future, $25 rate" — the member's global method + rate, read-only.
    static func methodRateLine(label: String, amount: Int) -> String {
        "\(label), $\(amount) rate"
    }

    // Accessibility
    static let rowHint = "Opens the schedule editor"
    static let todaySuffix = "today"

    /// "July 21, 2 scheduled blocks" (+ ", today" when applicable).
    static func dayAccessibilityLabel(monthDay: String, blockCount: Int, isToday: Bool) -> String {
        var label = monthDay
        if blockCount > 0 {
            label += blockCount == 1 ? ", 1 scheduled block" : ", \(blockCount) scheduled blocks"
        } else {
            label += ", no scheduled blocks"
        }
        if isToday { label += ", \(todaySuffix)" }
        return label
    }
}

// MARK: - ScheduleBoardCalendar

/// Monday-first calendar helpers shared by the month grid and the week strip.
/// Weekday integers follow the app-wide Calendar/`DateComponents.weekday`
/// convention: 1 = Sunday … 7 = Saturday (see StartingSchedule.swift).
enum ScheduleBoardCalendar {

    /// Monday-first column index (0…6) for a Calendar weekday (1=Sun…7=Sat).
    static func mondayFirstIndex(ofWeekday weekday: Int) -> Int {
        (weekday + 5) % 7
    }

    /// Full weekday name for a Calendar weekday integer ("Monday").
    static func weekdayName(_ weekday: Int) -> String {
        guard weekday >= 1, weekday <= 7 else { return "" }
        return Calendar.current.weekdaySymbols[weekday - 1]
    }

    /// Single-letter weekday headers, Monday-first (locale-derived, M T W …).
    static var mondayFirstVeryShortSymbols: [String] {
        let symbols = Calendar.current.veryShortWeekdaySymbols // starts Sunday
        return Array(symbols[1...]) + [symbols[0]]
    }

    /// Full weekday names, Monday-first (VoiceOver labels for the headers).
    static var mondayFirstWeekdayNames: [String] {
        let symbols = Calendar.current.weekdaySymbols
        return Array(symbols[1...]) + [symbols[0]]
    }

    /// "morning" / "afternoon" / "evening" / "night" for a start hour —
    /// feeds the derived schedule display name.
    static func daypart(forHour hour: Int) -> String {
        switch hour {
        case 5..<12: return "morning"
        case 12..<17: return "afternoon"
        case 17..<22: return "evening"
        default: return "night"
        }
    }

    /// The Monday-first week `offset` weeks from the week containing
    /// `referenceDate` (0 = this week, -1 = last week, 1 = next week). Pure
    /// and testable — the week board's day-strip and hourly grid (task 12)
    /// both read this for their 7 dates; `ScheduleDayView.weekDays` used to
    /// duplicate this same math as a private instance computed var before
    /// this task centralized it here alongside its sibling calendar helpers.
    /// Real date math only — `FocusSchedule` is weekday-recurring, not
    /// date-specific, so paging weeks changes which calendar dates the
    /// strip shows without changing which schedules render on them (this is
    /// the honest shape of the data, not a bug: see task-12-report).
    static func weekDates(offset: Int, referenceDate: Date, calendar: Calendar = .current) -> [Date] {
        let weekday = calendar.component(.weekday, from: referenceDate)
        let mondayOffset = mondayFirstIndex(ofWeekday: weekday)
        guard
            let thisMonday = calendar.date(
                byAdding: .day, value: -mondayOffset,
                to: calendar.startOfDay(for: referenceDate)
            ),
            let targetMonday = calendar.date(byAdding: .day, value: offset * 7, to: thisMonday)
        else { return [] }
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: targetMonday) }
    }

    /// Deterministic overview ordering: Monday-first day, then start time.
    static func sortedForOverview(_ schedules: [SchemaV4.FocusSchedule]) -> [SchemaV4.FocusSchedule] {
        let calendar = Calendar.current
        return schedules.sorted { lhs, rhs in
            let lhsDay = mondayFirstIndex(ofWeekday: lhs.dayOfWeek)
            let rhsDay = mondayFirstIndex(ofWeekday: rhs.dayOfWeek)
            if lhsDay != rhsDay { return lhsDay < rhsDay }
            let lhsComps = calendar.dateComponents([.hour, .minute], from: lhs.startTime)
            let rhsComps = calendar.dateComponents([.hour, .minute], from: rhs.startTime)
            let lhsMinutes = (lhsComps.hour ?? 0) * 60 + (lhsComps.minute ?? 0)
            let rhsMinutes = (rhsComps.hour ?? 0) * 60 + (rhsComps.minute ?? 0)
            return lhsMinutes < rhsMinutes
        }
    }
}

// MARK: - ScheduleRedirectSummary

/// Resolves the member's global method + rate into the row's display line.
/// Reads OnboardingStore (App-Group canonical state) — never per-schedule
/// fields, never a literal amount. Returns nil when onboarding has not set a
/// method yet; the row omits the line gracefully.
enum ScheduleRedirectSummary {

    static func methodRateLine(store: OnboardingStore = OnboardingStore()) -> String? {
        guard let method = store.loadSelectedMethod() else { return nil }
        let label = CopyBank.Redesign.Onboarding.redirectLabel(for: method)
        guard method != .wellbeing else { return label } // fitness carries no dollar rate
        let amount = store.loadTitheAmount() ?? TitheAmountPolicy.floor
        return ScheduleBoardCopy.methodRateLine(label: label, amount: Int(amount.rounded()))
    }
}

// MARK: - ScheduleOverviewSection

/// The "Schedule Overview" section both boards share: header + rows, or a
/// quiet empty line (day view). The month view's full empty state lives in
/// ScheduleMonthView, not here.
struct ScheduleOverviewSection: View {

    let schedules: [SchemaV4.FocusSchedule]
    var emptyLine: String? = nil
    let onSelect: (SchemaV4.FocusSchedule) -> Void

    private var methodRateLine: String? { ScheduleRedirectSummary.methodRateLine() }

    var body: some View {
        VStack(alignment: .leading, spacing: TitheSpacing.md) {
            Text(ScheduleBoardCopy.overviewHeader)
                .font(TitheTypography.captionLarge)
                .foregroundColor(TitheColors.secondaryText)
                .tracking(1.0)
                .accessibilityAddTraits(.isHeader)

            if schedules.isEmpty {
                if let emptyLine {
                    Text(emptyLine)
                        .font(TitheTypography.bodySmall)
                        .foregroundColor(TitheColors.secondaryText)
                        .padding(.vertical, TitheSpacing.sm)
                }
            } else {
                VStack(spacing: TitheSpacing.md) {
                    ForEach(ScheduleBoardCalendar.sortedForOverview(schedules)) { schedule in
                        ScheduleOverviewRow(
                            schedule: schedule,
                            methodRateLine: methodRateLine,
                            onSelect: { onSelect(schedule) }
                        )
                    }
                }
            }
        }
    }
}

// MARK: - ScheduleOverviewRow

/// One schedule, board-style: derived name, apps summary, days + time,
/// method + rate, and the read-only Active/Paused pill. Adapted from
/// ScheduleListView's row (same data, same editor-on-tap) with the write-path
/// Toggle intentionally left behind.
struct ScheduleOverviewRow: View {

    let schedule: SchemaV4.FocusSchedule
    let methodRateLine: String?
    let onSelect: () -> Void

    private var startHour: Int {
        Calendar.current.component(.hour, from: schedule.startTime)
    }

    private var dayName: String {
        ScheduleBoardCalendar.weekdayName(schedule.dayOfWeek)
    }

    private var displayName: String {
        ScheduleBoardCopy.scheduleName(dayName: dayName, startHour: startHour)
    }

    private var appsLine: String {
        ScheduleBoardCopy.appsSummary(count: appCount)
    }

    private var appCount: Int? {
        guard let data = schedule.appSelectionData,
              let selection = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data)
        else { return nil }
        return selection.applicationTokens.count + selection.categoryTokens.count
    }

    private var daysTimeLine: String {
        ScheduleBoardCopy.daysTimeLine(
            dayName: dayName,
            timeRange: schedule.startTime.formattedTimeRange(to: schedule.endTime)
        )
    }

    var body: some View {
        Button(action: onSelect) {
            HStack(alignment: .top, spacing: TitheSpacing.md) {
                VStack(alignment: .leading, spacing: TitheSpacing.xs) {
                    Text(displayName)
                        .font(TitheTypography.labelLarge)
                        .foregroundColor(TitheColors.primaryText)

                    Text(appsLine)
                        .font(TitheTypography.captionLarge)
                        .foregroundColor(TitheColors.secondaryText)

                    Text(daysTimeLine)
                        .font(TitheTypography.captionLarge)
                        .foregroundColor(TitheColors.secondaryText)

                    if let methodRateLine {
                        Text(methodRateLine)
                            .font(TitheTypography.captionLarge)
                            .foregroundColor(TitheColors.secondaryText)
                    }
                }

                Spacer(minLength: TitheSpacing.sm)

                statusPill
            }
            .padding(TitheSpacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(TitheColors.surface)
            .cornerRadius(TitheRadius.md)
            .contentShape(RoundedRectangle(cornerRadius: TitheRadius.md))
        }
        .buttonStyle(TithePrimaryButtonStyle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilitySummary)
        .accessibilityHint(ScheduleBoardCopy.rowHint)
    }

    private var statusPill: some View {
        Text(schedule.isEnabled ? ScheduleBoardCopy.activePill : ScheduleBoardCopy.pausedPill)
            .font(TitheTypography.captionLarge)
            .foregroundColor(schedule.isEnabled ? TitheColors.success : TitheColors.secondaryText)
            .padding(.horizontal, TitheSpacing.md)
            .padding(.vertical, TitheSpacing.xs)
            .background(
                Capsule().fill(
                    schedule.isEnabled
                        ? TitheColors.success.opacity(TitheOpacity.light)
                        : Color.clear
                )
            )
            .overlay(
                Capsule().strokeBorder(
                    schedule.isEnabled ? Color.clear : TitheColors.border,
                    lineWidth: TitheLayout.hairline * 2
                )
            )
    }

    private var accessibilitySummary: String {
        var parts = [displayName, appsLine, daysTimeLine]
        if let methodRateLine { parts.append(methodRateLine) }
        parts.append(schedule.isEnabled ? ScheduleBoardCopy.activePill : ScheduleBoardCopy.pausedPill)
        return parts.joined(separator: ", ")
    }
}
