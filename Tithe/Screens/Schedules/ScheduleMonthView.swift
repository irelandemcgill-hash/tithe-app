import SwiftUI
import SwiftData
import EventKit

// MARK: - ScheduleMonthView (task 12 — MONTH → WEEK rebuild, J.3)
//
// Schedule tab home (verified: TitheApp.swift wires THIS view into the tab
// bar's `schedule:` slot; ScheduleListView remains the separate,
// settings-reachable management list — see TitheApp.swift's own comment at
// the tab wiring site, and SettingsView.swift's NavigationLink. The file
// name is retained per this task's file list even though "month" is no
// longer accurate — a rename would touch three call sites for no behavior
// change and is left to a future cleanup pass.
//
// WEEK BOARD — comp `Tithe Tabs.dc.html:336-430` (`isCalendar`/`calNormal`):
// a Monday-first day-strip, an hourly grid with one column per day, an
// agenda list for the selected day, and a dashed "Rules" card. Real week
// paging (prev/next) was ADDED — the comp draws no such control for this
// board, but the plan's Screen Interrogation requires testing it, and the
// old month grid's chevron was explicitly decorative ("static until month
// paging lands"); this task makes the equivalent control real instead of
// shipping a second decorative one.
//
// DATA — the grid and agenda render `SchemaV4.FocusSchedule` (the same
// read-only SwiftData source ScheduleListView/ScheduleOverviewRow use), NOT
// EventKit calendar events. This is a deliberate, disclosed divergence from
// the comp's literal per-event grid (which draws fictional sample events
// with a per-event shield toggle): no read API exists in this codebase for
// a week's worth of real calendar events (`CalendarService.
// fetchUpcomingEvents` is a private 15-minute DETECTION horizon, not a
// display feed), and no per-event shield-toggle persistence model exists —
// building either would be new business logic outside a "read paths only"
// boundary. FocusSchedule is the real, already-shipped "shielded time"
// object (ScheduleService/DeviceActivity), and the comp's `ruleLine` is
// exactly what it already produces (`ruleLineText` below) — see
// task-12-report for the full reasoning.
//
// PERMISSION TAKEOVER — comp `calBlocked`. See `permissionTakeover` and the
// dated note on `CopyBank.CalendarSync` for what changed (J.3) and what
// didn't (the "Open Settings" CTA divergence from the comp's literal
// "Allow access" — iOS cannot re-present a denied prompt).
//
// CREATE ROUTE — exact reuse of the prior surface's: a sheet presenting
// `NavigationStack { ScheduleEditorView(schedule:) }` with ScheduleService
// injected. No new create flow, no writes in this file.

struct ScheduleMonthView: View {

    /// True when the SwiftData store this view's `@Query` reads could not be
    /// opened (`StoreLoadOutcome.ephemeral`). TitheApp currently blocks the
    /// whole TabView in that outcome, so this arm is defensive today — but
    /// the register must exist (§19.2) and outrank empty: an unreadable
    /// store decodes to zero schedules, and a screen that only knows "empty"
    /// would tell the member they protect nothing when the truth is that we
    /// could not read it.
    var isStoreUnreadable = false

    @Query private var schedules: [SchemaV4.FocusSchedule]
    @EnvironmentObject private var scheduleService: ScheduleService
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase

    @State private var showingEditor = false
    @State private var selectedSchedule: SchemaV4.FocusSchedule?

    /// Which calendar week the day-strip/grid show (0 = the week containing
    /// today). Real paging — see the file header note.
    @State private var weekOffset = 0
    /// The selected day within the displayed week — drives the agenda list.
    /// Defaults to today; unaffected by paging (see `daySelectorCell`).
    @State private var selectedDate = Date()

    /// The permission fact, refreshed on appear and on every return to
    /// foreground (the member's path back runs through Settings.app, so the
    /// state must clear the moment they return with access restored).
    @State private var calendarPermissionMissing = false

    var body: some View {
        let state = Self.displayState(
            isUnreadable: isStoreUnreadable,
            scheduleCount: schedules.count
        )
        let showsTakeover = Self.showsPermissionTakeover(
            displayState: state,
            isCalendarPermissionMissing: calendarPermissionMissing
        )

        Group {
            if state == .unreadable {
                unreadableState
            } else if showsTakeover {
                permissionTakeover
            } else if state == .empty {
                emptyState
            } else {
                weekBoard
            }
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
        .onAppear(perform: refreshCalendarPermission)
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { refreshCalendarPermission() }
        }
    }

    // MARK: - Display state (static for testability)

    /// Which of the three honest screen states this tab is in (UI spec §19).
    /// Unchanged by task 12 — the permission fact moved from a banner
    /// overlay to a full-screen takeover (`showsPermissionTakeover` below),
    /// but this three-state register (unreadable > empty > normal) and its
    /// precedence are untouched.
    enum DisplayState: Equatable {
        case unreadable
        case empty
        case normal
    }

    static func displayState(
        isUnreadable: Bool,
        scheduleCount: Int
    ) -> DisplayState {
        if isUnreadable { return .unreadable }
        return scheduleCount == 0 ? .empty : .normal
    }

    /// The takeover flag — the ONE derived fact `permissionTakeover` keys
    /// off. True whenever the permission fact holds, REGARDLESS of whether
    /// the board would otherwise be normal or empty (a first-run member
    /// with sync on and access revoked sees the takeover, not the empty
    /// board's Add CTA — this is the behavior change task 12/J.3 makes: the
    /// prior banner deliberately let both through to the working board
    /// beneath it; the takeover replaces the board instead).
    ///
    /// Absent in `.unreadable`, unchanged from before: the unreadable
    /// register already reports the graver fact — the screen cannot read
    /// its own store — and a calendar demand on top of that admission would
    /// rank the lesser fact over the graver one. Nothing is suppressed
    /// permanently: the fact re-derives on every appear/foreground, so the
    /// takeover returns the moment the store reads again.
    static func showsPermissionTakeover(
        displayState: DisplayState,
        isCalendarPermissionMissing: Bool
    ) -> Bool {
        isCalendarPermissionMissing && displayState != .unreadable
    }

    /// The permission fact, pure: calendar sync is ON (the member enabled
    /// it — CalendarService writes that flag only after access was actually
    /// granted) but full calendar access is no longer held. This is the
    /// revoked-later condition; anything short of `.fullAccess` counts as
    /// missing, matching the guard CalendarService.fetchUpcomingEvents
    /// applies before reading events. Unchanged by task 12.
    static func isCalendarPermissionMissing(
        syncEnabled: Bool,
        authorizationStatus: EKAuthorizationStatus
    ) -> Bool {
        syncEnabled && authorizationStatus != .fullAccess
    }

    private func refreshCalendarPermission() {
        calendarPermissionMissing = Self.isCalendarPermissionMissing(
            syncEnabled: AppGroup.defaults.bool(forKey: AppGroup.Keys.calendarSyncEnabled),
            authorizationStatus: EKEventStore.authorizationStatus(for: .event)
        )
    }

    // MARK: - Week board (comp calNormal)

    private var weekBoard: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: TitheSpacing.xxl) {
                weekHeader
                daySelectorStrip
                hourlyGrid
                agendaSection

                if let line = ruleLineText {
                    ruleCard(line)
                }
            }
            .padding(.horizontal, TitheSpacing.xxl)
            .padding(.top, TitheSpacing.md)
            .padding(.bottom, TitheSpacing.bottom)
        }
    }

    // MARK: - Week header (title + real prev/next paging + Add Schedule)

    private var weekHeader: some View {
        HStack(spacing: TitheSpacing.sm) {
            weekNavButton(systemName: "chevron.left", accessibilityLabel: ScheduleBoardCopy.previousWeek) {
                pageWeek(by: -1)
            }
            Text(weekRangeTitle)
                .font(TitheTypography.headlineSmall)
                .foregroundColor(TitheColors.primaryText)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
            weekNavButton(systemName: "chevron.right", accessibilityLabel: ScheduleBoardCopy.nextWeek) {
                pageWeek(by: 1)
            }
            addScheduleButton
        }
    }

    private func weekNavButton(
        systemName: String, accessibilityLabel: String, action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(TitheTypography.iconChevron)
                .foregroundColor(TitheColors.secondaryText)
                .frame(width: TitheLayout.minTapTarget, height: TitheLayout.minTapTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(TithePrimaryButtonStyle())
        .accessibilityLabel(accessibilityLabel)
    }

    private func pageWeek(by delta: Int) {
        withAnimation(TitheAnimation.motion(TitheAnimation.standard, reduceMotion: reduceMotion)) {
            weekOffset += delta
        }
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

    // MARK: - Day-strip (comp `days`)

    private var daySelectorStrip: some View {
        HStack(spacing: TitheSpacing.xs) {
            ForEach(weekDayModels) { day in
                daySelectorCell(day)
            }
        }
    }

    private func daySelectorCell(_ day: WeekDayModel) -> some View {
        Button {
            withAnimation(TitheAnimation.motion(TitheAnimation.standard, reduceMotion: reduceMotion)) {
                selectedDate = day.date
            }
        } label: {
            VStack(spacing: TitheSpacing.xs) {
                Text(day.letter)
                    .font(TitheTypography.captionLarge)
                    .foregroundColor(TitheColors.secondaryText)
                ZStack {
                    if day.isSelected {
                        Circle().fill(TitheColors.accent)
                    }
                    Text("\(day.number)")
                        .font(TitheTypography.bodySmall)
                        .foregroundColor(day.isSelected ? TitheColors.accentForeground : TitheColors.primaryText)
                }
                .frame(width: WeekBoardMetrics.dayCircle, height: WeekBoardMetrics.dayCircle)
                .overlay(
                    Circle().strokeBorder(
                        day.isToday && !day.isSelected ? TitheColors.accent : Color.clear,
                        lineWidth: TitheLayout.hairline * 2
                    )
                )
            }
            .frame(maxWidth: .infinity, minHeight: TitheLayout.minTapTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(TithePrimaryButtonStyle())
        .accessibilityLabel(dayAccessibilityLabel(day))
        .accessibilityAddTraits(day.isSelected ? [.isSelected] : [])
    }

    private func dayAccessibilityLabel(_ day: WeekDayModel) -> String {
        ScheduleBoardCopy.dayAccessibilityLabel(
            monthDay: dayAccessibilityFormatter.string(from: day.date),
            blockCount: scheduleBlocks(for: day.date, range: Self.gridHourRange(schedules: schedules)).count,
            isToday: day.isToday
        )
    }

    // MARK: - Hourly grid (comp: per-day event blocks on a shared hour rail)

    private var hourlyGrid: some View {
        let range = Self.gridHourRange(schedules: schedules)
        let totalHeight = CGFloat(range.end - range.start) * WeekBoardMetrics.rowHeight
        return HStack(alignment: .top, spacing: WeekBoardMetrics.columnGap) {
            hourGutter(range: range, totalHeight: totalHeight)
            ForEach(weekDayModels) { day in
                dayColumn(day, range: range, totalHeight: totalHeight)
            }
        }
    }

    private func hourGutter(range: (start: Int, end: Int), totalHeight: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            ForEach(Self.hourMarks(range: range), id: \.hour) { mark in
                Text(mark.label)
                    .font(TitheTypography.captionSmall)
                    .foregroundColor(TitheColors.secondaryText)
                    .offset(y: CGFloat(mark.hour - range.start) * WeekBoardMetrics.rowHeight)
            }
        }
        .frame(width: WeekBoardMetrics.hourLabelWidth, height: totalHeight, alignment: .topLeading)
        .accessibilityHidden(true) // decorative scale; the day-strip carries the date, the agenda carries the content
    }

    /// One day's column: a tappable background (selects the day, matching
    /// the comp's block-tap behavior — see the file header's block-tap
    /// note) with non-interactive schedule blocks layered on top. Blocks
    /// are NOT independently tappable — the comp's own `e.tap` sets the
    /// same `day` state the strip's `d.pick` does, never opening an editor
    /// from the grid; the agenda row below is the one real edit entry
    /// point, unchanged from before this task.
    private func dayColumn(
        _ day: WeekDayModel, range: (start: Int, end: Int), totalHeight: CGFloat
    ) -> some View {
        let blocks = scheduleBlocks(for: day.date, range: range)
        return Button {
            withAnimation(TitheAnimation.motion(TitheAnimation.standard, reduceMotion: reduceMotion)) {
                selectedDate = day.date
            }
        } label: {
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: TitheRadius.sm)
                    .fill(day.isSelected ? TitheColors.accent.opacity(TitheOpacity.light) : TitheColors.surface)

                ForEach(Self.hourMarks(range: range), id: \.hour) { mark in
                    Rectangle()
                        .fill(TitheColors.divider)
                        .frame(height: TitheLayout.hairline)
                        .offset(y: CGFloat(mark.hour - range.start) * WeekBoardMetrics.rowHeight)
                }

                ForEach(blocks) { block in
                    RoundedRectangle(cornerRadius: TitheRadius.sm)
                        .fill(block.schedule.isEnabled ? TitheColors.accent : Color.clear)
                        .overlay(
                            RoundedRectangle(cornerRadius: TitheRadius.sm)
                                .strokeBorder(
                                    block.schedule.isEnabled ? Color.clear : TitheColors.border,
                                    lineWidth: TitheLayout.hairline * 2
                                )
                        )
                        .frame(height: block.height)
                        .padding(.horizontal, WeekBoardMetrics.blockInset)
                        .offset(y: block.top)
                }
            }
            .frame(height: totalHeight)
            .contentShape(Rectangle())
        }
        .buttonStyle(TithePrimaryButtonStyle())
        .accessibilityLabel(dayAccessibilityLabel(day))
        .accessibilityAddTraits(day.isSelected ? [.isSelected] : [])
    }

    // MARK: - Agenda (comp: selected day's list — reuses the shared section)

    private var agendaSection: some View {
        ScheduleOverviewSection(
            schedules: daySchedules,
            emptyLine: ScheduleBoardCopy.dayEmptyOverview
        ) { schedule in
            selectedSchedule = schedule
            showingEditor = true
        }
    }

    private var daySchedules: [SchemaV4.FocusSchedule] {
        let weekday = Calendar.current.component(.weekday, from: selectedDate)
        return ScheduleBoardCalendar.sortedForOverview(schedules.filter { $0.dayOfWeek == weekday })
    }

    // MARK: - Empty state (board Schedule Create 01A) — unchanged by task 12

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

    // MARK: - Unreadable state (comp calUnreadable; ledger-unreadable register)

    /// States the condition and stops. The comp shows a "Try again" button
    /// here; omitted deliberately — the failure is store-level
    /// (ModelContainerLoader's ladder, resolved once at launch), so there is
    /// no in-view retry that could truthfully do anything. Ledger's
    /// unreadable register (sentence, no action) is the house precedent.
    /// Unchanged by task 12 — this remains a DIFFERENT fact from calendar
    /// permission (see the file header's data note): the store this state
    /// describes holds FocusSchedule, never EventKit events.
    private var unreadableState: some View {
        stateRegister(
            headline: CopyBank.ScheduleStates.unreadable,
            body: CopyBank.ScheduleStates.unreadableBody
        )
    }

    private func stateRegister(
        headline: String,
        body bodyText: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer()

            Text(headline)
                .font(TitheTypography.headlineLarge)
                .foregroundColor(TitheTabsTheme.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: WeekBoardMetrics.stateTextMaxWidth, alignment: .leading)
                .accessibilityAddTraits(.isHeader)

            Text(bodyText)
                .font(TitheTypography.bodyMedium)
                .foregroundColor(TitheTabsTheme.inkFaint)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: WeekBoardMetrics.stateTextMaxWidth, alignment: .leading)
                .padding(.top, TitheSpacing.md)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, TitheSpacing.xxl)
        .padding(.bottom, TitheSpacing.bottom)
    }

    // MARK: - Calendar-permission takeover (comp calBlocked; task 12, J.3)
    //
    // Retires the persistent banner this screen shipped after an earlier
    // reviewer ruling — see the dated note on `CopyBank.CalendarSync` for
    // the full history and the tension this reopens (disclosed, not
    // silently resolved): the week board above is FocusSchedule-derived,
    // not EventKit-derived, so this takeover can block a fully working
    // board for a permission the board itself does not read.
    //
    // CANNOT TRAP (interrogated, not assumed): this view replaces only the
    // Schedule tab's OWN content. TitheApp's tab container is the parent of
    // every tab's NavigationStack, not a child of this view, and nothing in
    // this file calls `.toolbar(.hidden, for: .tabBar)` or any other
    // tab-bar-hiding modifier (grepped — zero matches in this file). A
    // member who declines calendar access forever can always leave through
    // Home/Clarity/Community/Profile in the tab bar, which this view never
    // covers or disables. The takeover also never dead-ends on its own
    // terms: `openSystemSettings()` is a real, working exit, and
    // `scheduleTabDeniedBody` states the second exit in words (turning
    // Sync with Calendar off in Settings) for the member who revoked
    // deliberately and does not want to re-grant.
    private var permissionTakeover: some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer()

            Text(CopyBank.CalendarSync.deniedTitle)
                .font(TitheType.title34Bold)
                .tracking(TitheType.Tracking.title34Bold)
                .foregroundColor(TitheTabsTheme.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: WeekBoardMetrics.stateTextMaxWidth, alignment: .leading)
                .accessibilityAddTraits(.isHeader)

            Text(CopyBank.CalendarSync.scheduleTabDeniedBody)
                .font(TitheType.body17)
                .foregroundColor(TitheTabsTheme.inkFaint)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: WeekBoardMetrics.stateTextMaxWidth, alignment: .leading)
                .padding(.top, TitheSpacing.md)

            Button(action: openSystemSettings) {
                Text(CopyBank.CalendarSync.deniedPrimary)
                    .font(TitheType.ctaLabel17)
                    .tracking(TitheType.Tracking.ctaLabel17)
                    .foregroundColor(TitheColors.accentForeground)
                    .frame(maxWidth: .infinity, minHeight: WeekBoardMetrics.takeoverCTAHeight)
                    .background(Capsule().fill(TitheColors.accent))
            }
            .buttonStyle(TithePrimaryButtonStyle())
            .accessibilityLabel(CopyBank.CalendarSync.deniedPrimary)
            .padding(.top, TitheSpacing.xxl)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, TitheSpacing.xxl)
        .padding(.bottom, TitheSpacing.bottom)
    }

    private func openSystemSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }

    // MARK: - Rule card (comp `ruleLine`) — unchanged by task 12

    /// "Monday morning and Thursday evening are shielded automatically,
    /// every week." — the enabled schedules' derived names, overview order,
    /// deduplicated (two Monday-morning schedules are one name, not a
    /// stutter). Nil — and no card — when nothing is enabled: no invented
    /// rules (§2.3). The comp's own comment ties this to "CalendarService's
    /// real shielded-events source" — that is imprecise against the real
    /// code: the real shielded-time source in this app is
    /// ScheduleService/`FocusSchedule` (DeviceActivity monitoring), not
    /// CalendarService (which governs calendar-triggered SESSIONS, a
    /// different feature — see the file header). This function already
    /// read the correct, real source before this task; unchanged here.
    private var ruleLineText: String? {
        let names = ScheduleBoardCalendar.sortedForOverview(schedules.filter(\.isEnabled)).map { schedule in
            ScheduleBoardCopy.scheduleName(
                dayName: ScheduleBoardCalendar.weekdayName(schedule.dayOfWeek),
                startHour: Calendar.current.component(.hour, from: schedule.startTime)
            )
        }
        var seen = Set<String>()
        let unique = names.filter { seen.insert($0).inserted }
        return CopyBank.ScheduleStates.ruleLine(names: unique)
    }

    private func ruleCard(_ line: String) -> some View {
        HStack(alignment: .center, spacing: TitheSpacing.md) {
            Text(line)
                .font(TitheTypography.labelSmall)
                .foregroundColor(TitheTabsTheme.inkFaint)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: TitheSpacing.sm)

            Text(CopyBank.ScheduleStates.rulesTag)
                .font(TitheTypography.Handoff.eyebrow)
                .tracking(TitheTypography.Handoff.Track.eyebrow)
                .textCase(.uppercase)
                .foregroundColor(TitheTabsTheme.inkFaint)
        }
        .padding(TitheSpacing.lg)
        .overlay(
            RoundedRectangle(cornerRadius: TitheRadius.md)
                .strokeBorder(
                    TitheTabsTheme.hairline,
                    style: StrokeStyle(
                        lineWidth: TitheLayout.hairline * 2,
                        dash: WeekBoardMetrics.ruleCardDash
                    )
                )
        )
        .accessibilityElement(children: .combine)
    }

    // MARK: - Week model (pure where testable — see ScheduleStateCopyTests)

    private struct WeekDayModel: Identifiable {
        let date: Date
        let letter: String
        let number: Int
        let isToday: Bool
        let isSelected: Bool
        var id: Date { date }
    }

    private struct WeekBlock: Identifiable {
        let schedule: SchemaV4.FocusSchedule
        let top: CGFloat
        let height: CGFloat
        var id: UUID { schedule.id }
    }

    private var weekDayModels: [WeekDayModel] {
        let calendar = Calendar.current
        let today = Date()
        let letters = ScheduleBoardCalendar.mondayFirstVeryShortSymbols
        return ScheduleBoardCalendar.weekDates(offset: weekOffset, referenceDate: today, calendar: calendar)
            .enumerated()
            .map { index, date in
                WeekDayModel(
                    date: date,
                    letter: index < letters.count ? letters[index] : "",
                    number: calendar.component(.day, from: date),
                    isToday: calendar.isDate(date, inSameDayAs: today),
                    isSelected: calendar.isDate(date, inSameDayAs: selectedDate)
                )
            }
    }

    private func scheduleBlocks(for date: Date, range: (start: Int, end: Int)) -> [WeekBlock] {
        let calendar = Calendar.current
        let weekday = calendar.component(.weekday, from: date)
        return schedules
            .filter { $0.dayOfWeek == weekday }
            .map { schedule in
                let frame = Self.blockFrame(
                    startTime: schedule.startTime, endTime: schedule.endTime,
                    gridStartHour: range.start, rowHeight: WeekBoardMetrics.rowHeight
                )
                return WeekBlock(schedule: schedule, top: frame.top, height: frame.height)
            }
            .sorted { $0.top < $1.top }
    }

    /// The grid's hour window — comp default 6 AM–10 PM, WIDENED (never
    /// narrowed) to include every real schedule's start/end hour so a real
    /// schedule outside the comp's typical window is never clipped off the
    /// grid. Pure and testable.
    static func gridHourRange(
        schedules: [SchemaV4.FocusSchedule], calendar: Calendar = .current
    ) -> (start: Int, end: Int) {
        var start = WeekBoardMetrics.defaultStartHour
        var end = WeekBoardMetrics.defaultEndHour
        for schedule in schedules {
            let startHour = calendar.component(.hour, from: schedule.startTime)
            let endComponents = calendar.dateComponents([.hour, .minute], from: schedule.endTime)
            let endHour = ((endComponents.minute ?? 0) > 0)
                ? (endComponents.hour ?? end) + 1
                : (endComponents.hour ?? end)
            start = min(start, startHour)
            end = max(end, endHour)
        }
        return (max(start, 0), min(max(end, start + 1), 24))
    }

    /// One schedule's vertical position on the grid, in points — pure.
    /// `gridStartHour` anchors zero. Height floors at the 44pt tap target
    /// so even a short block (a 15-minute wind-down) stays legible.
    static func blockFrame(
        startTime: Date, endTime: Date, gridStartHour: Int, rowHeight: CGFloat,
        calendar: Calendar = .current
    ) -> (top: CGFloat, height: CGFloat) {
        let startComponents = calendar.dateComponents([.hour, .minute], from: startTime)
        let endComponents = calendar.dateComponents([.hour, .minute], from: endTime)
        let startMinutes = (startComponents.hour ?? 0) * 60 + (startComponents.minute ?? 0)
        let endMinutes = (endComponents.hour ?? 0) * 60 + (endComponents.minute ?? 0)
        let gridStartMinutes = gridStartHour * 60
        let top = CGFloat(startMinutes - gridStartMinutes) / 60 * rowHeight
        let height = max(
            TitheLayout.minTapTarget,
            CGFloat(max(endMinutes - startMinutes, 0)) / 60 * rowHeight
        )
        return (top, height)
    }

    /// Hour-mark labels at the comp's 4-hour cadence (6a/10a/2p/6p/10p),
    /// starting at `range.start` and continuing through `range.end`. Pure.
    /// No explicit guard needed: `stride(from:through:by:)` already returns
    /// exactly one element for a zero-width range (`from == through`) and
    /// safely returns none for an invalid one (`through < from`) without
    /// crashing — see ScheduleStateCopyTests for both edges pinned.
    static func hourMarks(range: (start: Int, end: Int)) -> [(hour: Int, label: String)] {
        return stride(from: range.start, through: range.end, by: 4).map { hour in
            (hour, hourMarkLabel(hour))
        }
    }

    private static func hourMarkLabel(_ hour: Int) -> String {
        let normalized = hour % 24
        if normalized == 0 { return "12a" }
        if normalized == 12 { return "12p" }
        return normalized > 12 ? "\(normalized - 12)p" : "\(normalized)a"
    }

    private var weekRangeTitle: String {
        guard let first = weekDayModels.first?.date, let last = weekDayModels.last?.date else {
            return ""
        }
        let calendar = Calendar.current
        if calendar.isDate(first, equalTo: last, toGranularity: .month) {
            return "\(weekRangeMonthDayFormatter.string(from: first)) – \(weekRangeDayFormatter.string(from: last))"
        }
        return "\(weekRangeMonthDayFormatter.string(from: first)) – \(weekRangeMonthDayFormatter.string(from: last))"
    }
}

// MARK: - Metrics

/// Design-token candidates — migrate into TitheDesignSystem at the next token
/// pass (design-system files are frozen for this task). Named here so the view
/// body holds no raw values.
private enum WeekBoardMetrics {
    /// Day-strip selected-day circle diameter.
    static let dayCircle: CGFloat = 34
    /// One grid hour, in points (comp: `ROW = 19`).
    static let rowHeight: CGFloat = 19
    /// Grid default window (comp: `START = 6`, drawn through 10 PM) —
    /// widened per `gridHourRange` when a real schedule falls outside it.
    static let defaultStartHour = 6
    static let defaultEndHour = 22
    /// Width reserved for the hour-mark gutter.
    static let hourLabelWidth: CGFloat = 28
    /// Gap between the hour gutter and the first day column, and between
    /// day columns.
    static let columnGap: CGFloat = 2
    /// Horizontal inset of a schedule block within its day column.
    static let blockInset: CGFloat = 1
    /// State-register / takeover text measure — the comp caps its
    /// headline/body at ~300pt so the sentence wraps as set rather than
    /// running the bezel.
    static let stateTextMaxWidth: CGFloat = 300
    /// Rule card border dash pattern (comp: 1px dashed hairline).
    static let ruleCardDash: [CGFloat] = [4, 4]
    /// Permission-takeover primary CTA height (comp: 58px).
    static let takeoverCTAHeight: CGFloat = 58
}

// MARK: - Cached formatters

private let dayAccessibilityFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.setLocalizedDateFormatFromTemplate("EEEEMMMMd")
    return formatter
}()

private let weekRangeMonthDayFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.setLocalizedDateFormatFromTemplate("MMMd")
    return formatter
}()

private let weekRangeDayFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.setLocalizedDateFormatFromTemplate("d")
    return formatter
}()
