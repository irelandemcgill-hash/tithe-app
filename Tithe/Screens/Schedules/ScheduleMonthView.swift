import SwiftUI
import SwiftData

// MARK: - ScheduleMonthView (mid-fi board 01A — Schedule tab home)
//
// OUTLINE for the Tuesday demo. The Schedule tab's home: a Month View toggle
// pill + Add Schedule in the top bar, the current month as a Monday-first
// grid (today = espresso circle, cream numeral; scheduled days dotted), and
// the shared "Schedule Overview" section below. Tapping a dotted day pushes
// ScheduleDayView (board 01B).
//
// DATA — read-only: the same SwiftData `@Query` ScheduleListView uses.
// Grid dots and day pushes derive from ENABLED schedules (a paused schedule
// protects nothing that day); the overview lists every schedule with its
// read-only Active/Paused pill.
//
// CREATE ROUTE — exact reuse of ScheduleListView's: a sheet presenting
// `NavigationStack { ScheduleEditorView(schedule:) }` with ScheduleService
// injected. No new create flow, no writes in this file.
//
// Wired into the tab bar by the orchestrator — nothing here mounts itself.

struct ScheduleMonthView: View {

    @Query private var schedules: [SchemaV4.FocusSchedule]
    @EnvironmentObject private var scheduleService: ScheduleService
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var showingEditor = false
    @State private var selectedSchedule: SchemaV4.FocusSchedule?
    @State private var monthExpanded = true
    @State private var pushedDay: PushedDay?

    /// Date is Hashable but not Identifiable; this wrapper carries the tapped
    /// day through `navigationDestination(item:)`.
    private struct PushedDay: Identifiable, Hashable {
        let date: Date
        var id: Date { date }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: TitheSpacing.xxl) {
                topBar
                monthSection

                if schedules.isEmpty {
                    emptyState
                } else {
                    ScheduleOverviewSection(schedules: schedules) { schedule in
                        selectedSchedule = schedule
                        showingEditor = true
                    }
                }
            }
            .padding(.horizontal, TitheSpacing.xxl)
            .padding(.top, TitheSpacing.md)
            .padding(.bottom, TitheSpacing.bottom)
        }
        .background(TitheColors.background.ignoresSafeArea())
        .navigationTitle(CopyBank.Redesign.Navigation.scheduleTab)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingEditor) {
            NavigationStack {
                ScheduleEditorView(schedule: selectedSchedule)
                    .environmentObject(scheduleService)
            }
        }
        .navigationDestination(item: $pushedDay) { day in
            ScheduleDayView(date: day.date)
        }
    }

    // MARK: - Top bar (board 01A)

    private var topBar: some View {
        HStack(spacing: TitheSpacing.md) {
            monthViewToggle
            Spacer(minLength: TitheSpacing.sm)
            addScheduleButton
        }
    }

    private var monthViewToggle: some View {
        Button {
            withAnimation(TitheAnimation.motion(TitheAnimation.standard, reduceMotion: reduceMotion)) {
                monthExpanded.toggle()
            }
        } label: {
            HStack(spacing: TitheSpacing.sm) {
                Text(ScheduleBoardCopy.monthViewToggle)
                    .font(TitheTypography.labelSmall)
                    .foregroundColor(TitheColors.primaryText)
                Image(systemName: monthExpanded ? "chevron.up" : "chevron.down")
                    .font(TitheTypography.iconChevron)
                    .foregroundColor(TitheColors.secondaryText)
            }
            .padding(.horizontal, TitheSpacing.lg)
            .padding(.vertical, TitheSpacing.sm)
            .background(Capsule().fill(TitheColors.surface))
            .overlay(
                Capsule().strokeBorder(TitheColors.border, lineWidth: TitheLayout.hairline * 2)
            )
            .frame(minHeight: TitheLayout.minTapTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(TithePrimaryButtonStyle())
        .accessibilityLabel(ScheduleBoardCopy.monthViewToggle)
        .accessibilityValue(
            monthExpanded
                ? ScheduleBoardCopy.monthToggleExpanded
                : ScheduleBoardCopy.monthToggleCollapsed
        )
        .accessibilityHint(ScheduleBoardCopy.monthToggleHint)
    }

    private var addScheduleButton: some View {
        Button {
            selectedSchedule = nil
            showingEditor = true
        } label: {
            HStack(spacing: TitheSpacing.xs) {
                Image(systemName: "plus")
                    .font(TitheTypography.iconBadge)
                Text(ScheduleBoardCopy.addSchedule)
                    .font(TitheTypography.labelSmall)
            }
            .foregroundColor(TitheColors.accentForeground)
            .padding(.horizontal, TitheSpacing.lg)
            .padding(.vertical, TitheSpacing.sm)
            .background(Capsule().fill(TitheColors.accent))
            .frame(minHeight: TitheLayout.minTapTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(TithePrimaryButtonStyle())
        .accessibilityLabel(ScheduleBoardCopy.addSchedule)
    }

    // MARK: - Month section

    private var monthSection: some View {
        VStack(alignment: .leading, spacing: TitheSpacing.lg) {
            HStack(spacing: TitheSpacing.sm) {
                Text(monthTitle)
                    .font(TitheTypography.headlineSmall)
                    .foregroundColor(TitheColors.primaryText)
                // Static month navigation at outline level — the chevron is
                // decorative until month paging lands.
                Image(systemName: "chevron.down")
                    .font(TitheTypography.iconChevron)
                    .foregroundColor(TitheColors.secondaryText)
                    .accessibilityHidden(true)
            }
            .accessibilityAddTraits(.isHeader)

            if monthExpanded {
                monthGrid
            }
        }
    }

    private var monthGrid: some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible()), count: 7),
            spacing: TitheSpacing.xs
        ) {
            // Weekday header row (Monday-first, single letters; VoiceOver
            // reads the full names).
            ForEach(Array(ScheduleBoardCalendar.mondayFirstVeryShortSymbols.enumerated()), id: \.offset) { index, letter in
                Text(letter)
                    .font(TitheTypography.captionLarge)
                    .foregroundColor(TitheColors.secondaryText)
                    .frame(maxWidth: .infinity)
                    .accessibilityLabel(ScheduleBoardCalendar.mondayFirstWeekdayNames[index])
            }

            // Leading blanks align day 1 under its weekday column.
            ForEach(0..<leadingBlankCount, id: \.self) { _ in
                Color.clear.frame(height: MonthBoardMetrics.gridRowHeight)
            }

            ForEach(monthDays) { day in
                dayCell(day)
            }
        }
    }

    @ViewBuilder
    private func dayCell(_ day: MonthDay) -> some View {
        let content = dayCellContent(day)
        if day.blockCount > 0 {
            Button {
                pushedDay = PushedDay(date: day.date)
            } label: {
                content
            }
            .buttonStyle(TithePrimaryButtonStyle())
            .accessibilityLabel(dayCellAccessibilityLabel(day))
            .accessibilityHint(ScheduleBoardCopy.dayCellHint)
        } else {
            content
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(dayCellAccessibilityLabel(day))
        }
    }

    private func dayCellContent(_ day: MonthDay) -> some View {
        VStack(spacing: TitheSpacing.xs) {
            ZStack {
                if day.isToday {
                    Circle()
                        .fill(TitheColors.accent) // espresso circle in light mode
                        .frame(
                            width: MonthBoardMetrics.todayCircle,
                            height: MonthBoardMetrics.todayCircle
                        )
                }
                Text("\(day.day)")
                    .font(TitheTypography.bodySmall)
                    .foregroundColor(day.isToday ? TitheColors.accentForeground : TitheColors.primaryText)
            }
            .frame(height: MonthBoardMetrics.todayCircle)

            Circle()
                .fill(TitheColors.accent)
                .frame(width: MonthBoardMetrics.blockDot, height: MonthBoardMetrics.blockDot)
                .opacity(day.blockCount > 0 ? TitheOpacity.full : 0)
        }
        .frame(maxWidth: .infinity, minHeight: MonthBoardMetrics.gridRowHeight)
        .contentShape(Rectangle())
    }

    private func dayCellAccessibilityLabel(_ day: MonthDay) -> String {
        ScheduleBoardCopy.dayAccessibilityLabel(
            monthDay: monthDayAccessibilityFormatter.string(from: day.date),
            blockCount: day.blockCount,
            isToday: day.isToday
        )
    }

    // MARK: - Empty state (board Schedule Create 01A)

    private var emptyState: some View {
        VStack(spacing: TitheSpacing.lg) {
            Text(ScheduleBoardCopy.emptyTitle)
                .font(TitheTypography.headlineSmall)
                .foregroundColor(TitheColors.primaryText)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            Text(ScheduleBoardCopy.emptySubtitle)
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.secondaryText)
                .multilineTextAlignment(.center)

            Button {
                selectedSchedule = nil
                showingEditor = true
            } label: {
                Text(ScheduleBoardCopy.emptyCTA)
                    .font(TitheTypography.bodySmall)
                    .foregroundColor(TitheColors.accentForeground)
                    .padding(.horizontal, TitheSpacing.xxxl)
                    .padding(.vertical, TitheSpacing.lg)
                    .frame(minHeight: TitheLayout.minTapTarget)
                    .background(Capsule().fill(TitheColors.accent)) // the espresso pill
            }
            .buttonStyle(TithePrimaryButtonStyle())
            .accessibilityLabel(ScheduleBoardCopy.emptyCTA)
            .padding(.top, TitheSpacing.sm)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, TitheSpacing.xxxl)
    }

    // MARK: - Month model

    private struct MonthDay: Identifiable {
        let day: Int
        let date: Date
        let weekday: Int
        let blockCount: Int
        let isToday: Bool
        var id: Int { day }
    }

    /// Enabled schedules per Calendar weekday — the grid's dot source.
    private var enabledBlockCountByWeekday: [Int: Int] {
        Dictionary(grouping: schedules.filter(\.isEnabled), by: \.dayOfWeek)
            .mapValues(\.count)
    }

    private var monthDays: [MonthDay] {
        let calendar = Calendar.current
        let now = Date()
        guard
            let monthInterval = calendar.dateInterval(of: .month, for: now),
            let dayRange = calendar.range(of: .day, in: .month, for: now)
        else { return [] }

        let blockCounts = enabledBlockCountByWeekday
        return dayRange.compactMap { day in
            guard let date = calendar.date(byAdding: .day, value: day - 1, to: monthInterval.start) else {
                return nil
            }
            let weekday = calendar.component(.weekday, from: date)
            return MonthDay(
                day: day,
                date: date,
                weekday: weekday,
                blockCount: blockCounts[weekday] ?? 0,
                isToday: calendar.isDate(date, inSameDayAs: now)
            )
        }
    }

    private var leadingBlankCount: Int {
        guard let first = monthDays.first else { return 0 }
        return ScheduleBoardCalendar.mondayFirstIndex(ofWeekday: first.weekday)
    }

    private var monthTitle: String {
        monthTitleFormatter.string(from: Date())
    }
}

// MARK: - Metrics

/// Design-token candidates — migrate into TitheDesignSystem at the next token
/// pass (design-system files are frozen for this task). Named here so the view
/// body holds no raw values.
private enum MonthBoardMetrics {
    /// Diameter of today's espresso circle.
    static let todayCircle: CGFloat = 34
    /// Scheduled-day dot marker diameter.
    static let blockDot: CGFloat = 5
    /// Grid cell minimum height — the 44pt tap floor.
    static let gridRowHeight: CGFloat = TitheLayout.minTapTarget
}

// MARK: - Cached formatters

private let monthTitleFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.setLocalizedDateFormatFromTemplate("MMMM y")
    return formatter
}()

private let monthDayAccessibilityFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.setLocalizedDateFormatFromTemplate("MMMM d")
    return formatter
}()
