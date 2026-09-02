import SwiftUI
import SwiftData

// MARK: - ScheduleDayView (mid-fi board 01B — day time-blocks + week strip)
//
// UNREFERENCED as of task 12 (MONTH → WEEK rebuild): ScheduleMonthView's
// week board now shows the selected day's agenda inline instead of pushing
// here (grepped — no call site remains anywhere in the target). Left in
// place rather than deleted (outside this task's file list); disclosed for
// the refactor-cleaner queue rather than silently carried. Compiles and
// behaves as before if something re-adopts it.
//
// OUTLINE for the Tuesday demo. A single day's schedule: the boards' 7-day
// week strip as the header (one treatment covers the "week overview"
// inventory row — tapping a strip day switches the displayed date), the
// weekday + date title, a 6 AM–10 PM hour rail with the day's enabled
// schedule blocks positioned by start/end time (skye-tinted, on a creamDark
// card surface), a rouge "now" line when the displayed day is today, and the
// shared "Schedule Overview" section below the rail.
//
// DATA — read-only: the same SwiftData `@Query` ScheduleListView uses.
// All-day/misc entries are omitted: `FocusSchedule` has no all-day concept
// (blocks always carry start/end times), so there is nothing truthful to
// render above the rail.
//
// Editing reuses the exact ScheduleEditorView sheet route from
// ScheduleListView. No writes in this file.

struct ScheduleDayView: View {

    /// The date this view was pushed with (a dotted month-grid day).
    let date: Date

    @Query private var schedules: [SchemaV4.FocusSchedule]
    @EnvironmentObject private var scheduleService: ScheduleService

    @State private var displayedDate: Date
    @State private var showingEditor = false
    @State private var selectedSchedule: SchemaV4.FocusSchedule?

    /// Explicit init — `displayedDate`'s initial value derives from `date`,
    /// so the synthesized memberwise init cannot carry it (the same seam
    /// documented on `FocusSession.sessionIntent`).
    init(date: Date) {
        self.date = date
        _displayedDate = State(initialValue: date)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: TitheSpacing.xxl) {
                weekStrip
                dayHeader
                railCard

                ScheduleOverviewSection(
                    schedules: daySchedules,
                    emptyLine: ScheduleBoardCopy.dayEmptyOverview
                ) { schedule in
                    selectedSchedule = schedule
                    showingEditor = true
                }
            }
            .padding(.horizontal, TitheSpacing.xxl)
            .padding(.top, TitheSpacing.md)
            .padding(.bottom, TitheSpacing.bottom)
        }
        .background(TitheColors.background.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingEditor) {
            NavigationStack {
                ScheduleEditorView(schedule: selectedSchedule)
                    .environmentObject(scheduleService)
            }
        }
    }

    // MARK: - Week strip (boards' 7-day date strip — "21 WED" style)

    private var weekStrip: some View {
        HStack(spacing: TitheSpacing.xs) {
            ForEach(weekDays) { day in
                stripCell(day)
            }
        }
    }

    private func stripCell(_ day: StripDay) -> some View {
        Button {
            displayedDate = day.date
        } label: {
            VStack(spacing: TitheSpacing.xs) {
                Text("\(day.dayNumber)")
                    .font(TitheTypography.labelMedium)
                Text(day.weekdayAbbreviation)
                    .font(TitheTypography.captionSmall)
                    .tracking(1.0)
            }
            .foregroundColor(day.isSelected ? TitheColors.accentForeground : TitheColors.primaryText)
            .frame(maxWidth: .infinity, minHeight: DayBoardMetrics.stripCellHeight)
            .background(
                RoundedRectangle(cornerRadius: TitheRadius.md)
                    .fill(day.isSelected ? TitheColors.accent : Color.clear)
            )
            .overlay(
                RoundedRectangle(cornerRadius: TitheRadius.md)
                    .strokeBorder(
                        day.isToday && !day.isSelected ? TitheColors.accent : Color.clear,
                        lineWidth: TitheLayout.hairline * 2
                    )
            )
            .contentShape(RoundedRectangle(cornerRadius: TitheRadius.md))
        }
        .buttonStyle(TithePrimaryButtonStyle())
        .accessibilityLabel(stripAccessibilityLabel(day))
        .accessibilityAddTraits(day.isSelected ? [.isSelected] : [])
    }

    private func stripAccessibilityLabel(_ day: StripDay) -> String {
        var label = dayTitleFormatter.string(from: day.date)
        if day.isToday { label += ", \(ScheduleBoardCopy.todaySuffix)" }
        return label
    }

    // MARK: - Day header

    private var dayHeader: some View {
        HStack(spacing: TitheSpacing.sm) {
            Text(dayTitleFormatter.string(from: displayedDate))
                .font(TitheTypography.headlineSmall)
                .foregroundColor(TitheColors.primaryText)
            // Static at outline level — the week strip is the navigation.
            Image(systemName: "chevron.down")
                .font(TitheTypography.iconChevron)
                .foregroundColor(TitheColors.secondaryText)
                .accessibilityHidden(true)
        }
        .accessibilityAddTraits(.isHeader)
    }

    // MARK: - Hour rail (6 AM – 10 PM)

    private var railCard: some View {
        ZStack(alignment: .topLeading) {
            hourRows

            ForEach(railBlocks) { block in
                blockView(block)
                    .offset(y: block.offsetY)
                    .padding(.leading, DayBoardMetrics.hourLabelWidth + TitheSpacing.md)
            }

            if let offset = nowLineOffset {
                Rectangle()
                    .fill(TitheColors.rouge)
                    .frame(height: DayBoardMetrics.nowLineHeight)
                    .padding(.leading, DayBoardMetrics.hourLabelWidth + TitheSpacing.md)
                    .offset(y: offset)
                    .accessibilityHidden(true)
            }
        }
        .padding(TitheSpacing.lg)
        .background(TitheColors.surface)
        .cornerRadius(TitheRadius.card)
    }

    private var hourRows: some View {
        VStack(spacing: 0) {
            ForEach(DayBoardMetrics.railStartHour...DayBoardMetrics.railEndHour, id: \.self) { hour in
                hourBoundary(hour)
                    .frame(
                        height: hour == DayBoardMetrics.railEndHour ? nil : DayBoardMetrics.hourHeight,
                        alignment: .top
                    )
            }
        }
        .accessibilityHidden(true) // decorative scale; blocks carry the content
    }

    private func hourBoundary(_ hour: Int) -> some View {
        HStack(alignment: .top, spacing: TitheSpacing.md) {
            Text(hourLabel(hour))
                .font(TitheTypography.captionSmall)
                .foregroundColor(TitheColors.secondaryText)
                .frame(width: DayBoardMetrics.hourLabelWidth, alignment: .trailing)
            Rectangle()
                .fill(TitheColors.divider)
                .frame(height: TitheLayout.hairline)
                .padding(.top, DayBoardMetrics.hourLineOffset)
        }
    }

    private func hourLabel(_ hour: Int) -> String {
        let calendar = Calendar.current
        let base = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: displayedDate)
        return hourLabelFormatter.string(from: base ?? displayedDate)
    }

    private func blockView(_ block: RailBlock) -> some View {
        Button {
            selectedSchedule = block.schedule
            showingEditor = true
        } label: {
            VStack(alignment: .leading, spacing: TitheSpacing.xs) {
                Text(block.name)
                    .font(TitheTypography.labelSmall)
                    .foregroundColor(TitheColors.espresso)
                    .lineLimit(1)
                Text(block.timeRange)
                    .font(TitheTypography.captionSmall)
                    .foregroundColor(TitheColors.skyeDeep)
                    .lineLimit(1)
            }
            .padding(TitheSpacing.sm)
            .frame(maxWidth: .infinity, alignment: .topLeading)
            .frame(height: block.height, alignment: .topLeading)
            .background(
                RoundedRectangle(cornerRadius: TitheRadius.sm)
                    .fill(TitheColors.skye) // skye-tinted block on the creamDark card
            )
            .overlay(
                RoundedRectangle(cornerRadius: TitheRadius.sm)
                    .strokeBorder(
                        TitheColors.skyeMid.opacity(TitheOpacity.medium),
                        lineWidth: TitheLayout.hairline * 2
                    )
            )
            .clipped()
            .contentShape(RoundedRectangle(cornerRadius: TitheRadius.sm))
        }
        .buttonStyle(TithePrimaryButtonStyle())
        .accessibilityLabel("\(block.name), \(block.timeRange)")
        .accessibilityHint(ScheduleBoardCopy.rowHint)
    }

    // MARK: - Day model

    private struct StripDay: Identifiable {
        let date: Date
        let dayNumber: Int
        let weekdayAbbreviation: String
        let isToday: Bool
        let isSelected: Bool
        var id: Date { date }
    }

    private struct RailBlock: Identifiable {
        let schedule: SchemaV4.FocusSchedule
        let name: String
        let timeRange: String
        let offsetY: CGFloat
        let height: CGFloat
        var id: UUID { schedule.id }
    }

    /// The Monday-first week containing the displayed date.
    private var weekDays: [StripDay] {
        let calendar = Calendar.current
        let weekday = calendar.component(.weekday, from: displayedDate)
        let offsetToMonday = ScheduleBoardCalendar.mondayFirstIndex(ofWeekday: weekday)
        guard let monday = calendar.date(
            byAdding: .day,
            value: -offsetToMonday,
            to: calendar.startOfDay(for: displayedDate)
        ) else { return [] }

        return (0..<7).compactMap { dayOffset in
            guard let dayDate = calendar.date(byAdding: .day, value: dayOffset, to: monday) else {
                return nil
            }
            let dayWeekday = calendar.component(.weekday, from: dayDate)
            return StripDay(
                date: dayDate,
                dayNumber: calendar.component(.day, from: dayDate),
                weekdayAbbreviation: calendar.shortWeekdaySymbols[dayWeekday - 1].uppercased(),
                isToday: calendar.isDate(dayDate, inSameDayAs: Date()),
                isSelected: calendar.isDate(dayDate, inSameDayAs: displayedDate)
            )
        }
    }

    /// Every schedule on the displayed weekday (enabled and paused) — the
    /// overview section shows status via the Active/Paused pill.
    private var daySchedules: [SchemaV4.FocusSchedule] {
        let weekday = Calendar.current.component(.weekday, from: displayedDate)
        return schedules.filter { $0.dayOfWeek == weekday }
    }

    /// Enabled schedules laid out on the rail, clamped to the 6 AM–10 PM
    /// window and floored at the 44pt tap target.
    private var railBlocks: [RailBlock] {
        let calendar = Calendar.current
        let weekday = calendar.component(.weekday, from: displayedDate)
        let railStartMinutes = DayBoardMetrics.railStartHour * 60
        let railEndMinutes = DayBoardMetrics.railEndHour * 60

        return schedules
            .filter { $0.isEnabled && $0.dayOfWeek == weekday }
            .compactMap { schedule in
                let startComps = calendar.dateComponents([.hour, .minute], from: schedule.startTime)
                let endComps = calendar.dateComponents([.hour, .minute], from: schedule.endTime)
                let startMinutes = (startComps.hour ?? 0) * 60 + (startComps.minute ?? 0)
                let endMinutes = (endComps.hour ?? 0) * 60 + (endComps.minute ?? 0)

                let clampedStart = max(startMinutes, railStartMinutes)
                let clampedEnd = min(endMinutes, railEndMinutes)
                guard clampedEnd > clampedStart else { return nil }

                let offsetY = CGFloat(clampedStart - railStartMinutes) / 60 * DayBoardMetrics.hourHeight
                let height = max(
                    DayBoardMetrics.minBlockHeight,
                    CGFloat(clampedEnd - clampedStart) / 60 * DayBoardMetrics.hourHeight
                )

                return RailBlock(
                    schedule: schedule,
                    name: ScheduleBoardCopy.scheduleName(
                        dayName: ScheduleBoardCalendar.weekdayName(schedule.dayOfWeek),
                        startHour: startComps.hour ?? 0
                    ),
                    timeRange: schedule.startTime.formattedTimeRange(to: schedule.endTime),
                    offsetY: offsetY,
                    height: height
                )
            }
            .sorted { $0.offsetY < $1.offsetY }
    }

    /// The rouge "now" line — only when the displayed day is today and the
    /// current time falls inside the rail window.
    private var nowLineOffset: CGFloat? {
        let calendar = Calendar.current
        let now = Date()
        guard calendar.isDate(displayedDate, inSameDayAs: now) else { return nil }
        let comps = calendar.dateComponents([.hour, .minute], from: now)
        let minutes = (comps.hour ?? 0) * 60 + (comps.minute ?? 0)
        let railStartMinutes = DayBoardMetrics.railStartHour * 60
        let railEndMinutes = DayBoardMetrics.railEndHour * 60
        guard minutes >= railStartMinutes, minutes <= railEndMinutes else { return nil }
        return CGFloat(minutes - railStartMinutes) / 60 * DayBoardMetrics.hourHeight
    }
}

// MARK: - Metrics

/// Design-token candidates — migrate into TitheDesignSystem at the next token
/// pass (design-system files are frozen for this task). Named here so the view
/// body holds no raw values.
private enum DayBoardMetrics {
    /// One rail hour in points.
    static let hourHeight: CGFloat = 56
    /// Rail window — 6 AM to 10 PM.
    static let railStartHour = 6
    static let railEndHour = 22
    /// Width reserved for the hour labels.
    static let hourLabelWidth: CGFloat = 52
    /// Optical offset that centers the hour hairline on its label.
    static let hourLineOffset: CGFloat = 7
    /// Block height floor — the 44pt tap target.
    static let minBlockHeight: CGFloat = TitheLayout.minTapTarget
    /// The rouge "now" line thickness.
    static let nowLineHeight: CGFloat = 2
    /// Week-strip cell height (≥ 44pt target).
    static let stripCellHeight: CGFloat = 56
}

// MARK: - Cached formatters

private let dayTitleFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.setLocalizedDateFormatFromTemplate("EEEEMMMMd")
    return formatter
}()

private let hourLabelFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.setLocalizedDateFormatFromTemplate("j")
    return formatter
}()
