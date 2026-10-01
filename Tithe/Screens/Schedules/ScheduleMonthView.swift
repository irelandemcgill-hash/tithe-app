import SwiftUI
import SwiftData
import EventKit

// MARK: - ScheduleMonthView (mid-fi board 01A — Schedule tab home)
//
// OUTLINE for the Tuesday demo. The Schedule tab's home: a Month View toggle
// pill + Add Schedule in the top bar, the current month as a Monday-first
// grid (today = espresso circle, cream numeral; scheduled days dotted), and
// the shared "Schedule Overview" section below. Tapping a dotted day pushes
// ScheduleDayView (board 01B).
//
// STATES (UI spec §19; comp `scheduleState`) — the tab renders one of THREE
// honest screen states, chosen by the pure `displayState` function below:
// unreadable > empty > normal. Calendar permission is NOT a screen state
// here: this tab renders FocusSchedule data from SwiftData, and calendar
// access governs a different feature (calendar-sync session starts), so a
// missing permission must never blank a working board. It is a separate
// overlay fact — `showsCalendarPermissionBanner` — rendered as a persistent,
// non-dismissible banner pinned above the board in both normal and empty.
// (The comp's calBlocked takeover was justified because ITS tab rendered
// calendar events; ours doesn't — reviewer ruling, closeout of Slice C.)
//
// DATA — read-only: the same SwiftData `@Query` ScheduleListView uses.
// Grid dots, day pushes, and the rule card derive from ENABLED schedules
// (a paused schedule protects nothing that day); the overview lists every
// schedule with its read-only Active/Paused pill. Nothing on this screen is
// invented — no sample blocks, no placeholder rule line.
//
// CREATE ROUTE — exact reuse of ScheduleListView's: a sheet presenting
// `NavigationStack { ScheduleEditorView(schedule:) }` with ScheduleService
// injected. No new create flow, no writes in this file.
//
// Wired into the tab bar by the orchestrator — nothing here mounts itself.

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
    @State private var monthExpanded = true
    @State private var pushedDay: PushedDay?

    /// The permission fact, refreshed on appear and on every return to
    /// foreground (the member's path back runs through Settings.app, so the
    /// state must clear the moment they return with access restored).
    @State private var calendarPermissionMissing = false

    /// Date is Hashable but not Identifiable; this wrapper carries the tapped
    /// day through `navigationDestination(item:)`.
    private struct PushedDay: Identifiable, Hashable {
        let date: Date
        var id: Date { date }
    }

    var body: some View {
        let state = Self.displayState(
            isUnreadable: isStoreUnreadable,
            scheduleCount: schedules.count
        )
        let showsBanner = Self.showsCalendarPermissionBanner(
            displayState: state,
            isCalendarPermissionMissing: calendarPermissionMissing
        )
        Group {
            switch state {
            case .unreadable: unreadableState
            case .empty:      scheduleBoard(isEmpty: true)
            case .normal:     scheduleBoard(isEmpty: false)
            }
        }
        // The banner is an overlay fact, not a fourth screen state — ONE
        // derived flag, one inset, no parallel condition chain. It pins
        // above the board (persistent, non-dismissible) and the grid,
        // overview and Add pill stay intact beneath it.
        .safeAreaInset(edge: .top, spacing: 0) {
            if showsBanner {
                calendarPermissionBanner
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
            .titheTypeCeiling()
        }
        .navigationDestination(item: $pushedDay) { day in
            ScheduleDayView(date: day.date)
        }
        .onAppear(perform: refreshCalendarPermission)
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { refreshCalendarPermission() }
        }
    }

    // MARK: - Display state (static for testability)

    /// Which of the three honest screen states this tab is in (UI spec §19).
    ///
    /// Precedence is severity order, and every arm is a DIFFERENT fact:
    /// unreadable outranks empty (an unreadable store decodes to zero
    /// schedules, so a screen that only knows "empty" would tell the member
    /// they protect nothing when the truth is that we could not read it);
    /// empty vs normal is the schedule count.
    ///
    /// Calendar permission is deliberately NOT an arm here (reviewer ruling):
    /// this tab renders SwiftData schedules, calendar access governs a
    /// different feature, and a state that blanked the working board for it
    /// was an incomplete adaptation of the comp. The permission fact lives
    /// in `showsCalendarPermissionBanner` below.
    ///
    /// Static because "unreadable outranks empty" is a rule, not a rendering
    /// detail — LedgerView.displayState is the precedent, and collapsing the
    /// two states is audit history in this codebase.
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

    /// The banner flag — the ONE derived fact the calendar-permission banner
    /// keys off. True whenever the permission fact holds and the board is
    /// actually rendered (normal AND empty — a first-run member with sync on
    /// and access revoked sees the Add CTA with the banner above it, not a
    /// calendar demand instead of it).
    ///
    /// Absent in `.unreadable`, deliberately: the takeover already reports
    /// the graver fact — the screen cannot read its own store — and a banner
    /// demanding calendar action on top of that admission would rank the
    /// lesser fact over the graver one. This is a severity ranking, not a
    /// layout constraint (`.safeAreaInset` COULD render over the takeover);
    /// nothing is suppressed permanently — the fact re-derives on every
    /// appear/foreground, so the banner returns the moment the store reads.
    static func showsCalendarPermissionBanner(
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
    /// applies before reading events.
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

    // MARK: - Normal / empty board

    private func scheduleBoard(isEmpty: Bool) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: TitheSpacing.xxl) {
                topBar(showsAddPill: !isEmpty)
                monthSection

                if isEmpty {
                    emptyState
                } else {
                    ScheduleOverviewSection(schedules: schedules) { schedule in
                        selectedSchedule = schedule
                        showingEditor = true
                    }

                    if let line = ruleLineText {
                        ruleCard(line)
                    }
                }
            }
            .padding(.horizontal, TitheSpacing.xxl)
            .padding(.top, TitheSpacing.md)
            .padding(.bottom, TitheSpacing.bottom)
        }
    }

    // MARK: - Top bar (board 01A)

    /// The Add Schedule pill hides in the empty state so the screen carries
    /// exactly ONE action FOR ITS OWN CONDITION (§19.1) — the empty block's
    /// own CTA — instead of the same verb twice. The calendar-permission
    /// banner may add a second button above it for a DIFFERENT condition
    /// with a different remedy; §19.1's concern is duplicate verbs, not the
    /// coexistence of two distinct facts.
    private func topBar(showsAddPill: Bool) -> some View {
        HStack(spacing: TitheSpacing.md) {
            monthViewToggle
            Spacer(minLength: TitheSpacing.sm)
            if showsAddPill {
                addScheduleButton
            }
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

    // MARK: - Unreadable state (comp calUnreadable; ledger-unreadable register)

    /// States the condition and stops. The comp shows a "Try again" button
    /// here; omitted deliberately — the failure is store-level
    /// (ModelContainerLoader's ladder, resolved once at launch), so there is
    /// no in-view retry that could truthfully do anything. Ledger's
    /// unreadable register (sentence, no action) is the house precedent.
    private var unreadableState: some View {
        stateRegister(
            headline: CopyBank.ScheduleStates.unreadable,
            body: CopyBank.ScheduleStates.unreadableBody
        )
    }

    // MARK: - Calendar-permission banner (comp calBlocked, demoted; §19.3)

    /// The calendar-connection idiom Settings already uses — same title,
    /// same action, ONE copy source (CopyBank.CalendarSync). Cause-specific,
    /// actionable, never blaming. A banner rather than the comp's takeover:
    /// the board beneath it is fully working, so it stays visible.
    /// Persistent and non-dismissible — the condition clears it, not a
    /// close button (refreshCalendarPermission re-reads on every return to
    /// foreground, and the body copy states the deliberate exit).
    private var calendarPermissionBanner: some View {
        VStack(alignment: .leading, spacing: TitheSpacing.sm) {
            Text(CopyBank.CalendarSync.deniedTitle)
                .font(TitheTypography.labelSmall)
                .foregroundColor(TitheTabsTheme.ink)
                .accessibilityAddTraits(.isHeader)

            Text(CopyBank.CalendarSync.scheduleTabDeniedBody)
                .font(TitheTypography.captionLarge)
                .foregroundColor(TitheTabsTheme.inkFaint)
                .fixedSize(horizontal: false, vertical: true)

            // Comp divergence (calBlocked CTA, comp ~320): the comp says
            // "Allow access" — shipped is `deniedPrimary` ("Open Settings"),
            // correct because iOS cannot re-present the calendar prompt
            // after a denial; Settings.app is the only truthful path back.
            Button(action: openSystemSettings) {
                Text(CopyBank.CalendarSync.deniedPrimary)
                    .font(TitheTypography.bodySmall)
                    .foregroundColor(TitheColors.accentForeground)
                    .padding(.horizontal, TitheSpacing.lg)
                    .frame(minHeight: TitheLayout.minTapTarget)
                    .background(Capsule().fill(TitheColors.accent))
            }
            .buttonStyle(TithePrimaryButtonStyle())
            .accessibilityLabel(CopyBank.CalendarSync.deniedPrimary)
            .padding(.top, TitheSpacing.xs)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(TitheSpacing.lg)
        .background(
            RoundedRectangle(cornerRadius: TitheRadius.md)
                .fill(TitheTabsTheme.cardFill)
        )
        .overlay(
            RoundedRectangle(cornerRadius: TitheRadius.md)
                .strokeBorder(TitheTabsTheme.hairline, lineWidth: TitheLayout.hairline * 2)
        )
        .padding(.horizontal, TitheSpacing.xxl)
        .padding(.vertical, TitheSpacing.md)
        // Opaque ground behind the inset so the board scrolls under it,
        // not through it.
        .background(TitheColors.background)
    }

    private func openSystemSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }

    /// Comp state layout (calUnreadable): bottom-anchored headline +
    /// supporting line. Divergence from the comp, toward an existing role
    /// rather than a new one: the comp headline is 30–32px bold — no bridged
    /// bold role at that size, so `headlineLarge` (32 Medium) is the nearest
    /// type token. (The comp's other takeover, calBlocked, is deliberately
    /// NOT rendered through this register anymore — it demoted to
    /// `calendarPermissionBanner` above, reviewer ruling.)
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
                .frame(maxWidth: MonthBoardMetrics.stateTextMaxWidth, alignment: .leading)
                .accessibilityAddTraits(.isHeader)

            Text(bodyText)
                .font(TitheTypography.bodyMedium)
                .foregroundColor(TitheTabsTheme.inkFaint)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: MonthBoardMetrics.stateTextMaxWidth, alignment: .leading)
                .padding(.top, TitheSpacing.md)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, TitheSpacing.xxl)
        .padding(.bottom, TitheSpacing.bottom)
    }

    // MARK: - Rule card (comp ruleLine)

    /// "Monday morning and Thursday evening are shielded automatically,
    /// every week." — the enabled schedules' derived names, overview order,
    /// deduplicated (two Monday-morning schedules are one name, not a
    /// stutter). Nil — and no card — when nothing is enabled: no invented
    /// rules (§2.3).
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

    /// Comp: a dashed hairline card, the line at reading weight, a small
    /// tracked-cap "Rules" tag. The comp sets the line itself in the
    /// micro-label face; spec §20 reserves Futura for genuinely micro
    /// tracked-cap labels, so the sentence takes a text role and only the
    /// tag takes the micro-label role.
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
                        dash: MonthBoardMetrics.ruleCardDash
                    )
                )
        )
        .accessibilityElement(children: .combine)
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
    /// State-register text measure — the comp caps its state headline/body
    /// at ~300pt so the sentence wraps as set rather than running the bezel.
    static let stateTextMaxWidth: CGFloat = 300
    /// Rule card border dash pattern (comp: 1px dashed hairline).
    static let ruleCardDash: [CGFloat] = [4, 4]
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
