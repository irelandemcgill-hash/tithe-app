import SwiftUI

// MARK: - RedesignScheduleScreen (`schedNormal` / `schedEmpty` / `schedPerm` / `schedUnread`)
//
// Redesign Phase 8 (`_claude_code/screens/08-other-tabs.md`, the Schedule
// section). Ground truth `Tithe Tabs.dc.html:336-430` — its `isCalendar`
// block, which `Flow - Other Tabs.dc.html` imports all four Schedule nodes
// from via `Tithe Prototype.dc.html:538-541`.
//
// ONE view, four states, matching the source's own shape: `:1424-1427` derives
// `calNormal` / `calBlocked` / `calUnreadable` / `showRules` from a single
// `scheduleState` string, and `:1211` derives the week's events from it too
// (`weekEvents = ss === 'empty' ? [] : EVENTS`). `schedEmpty` is therefore the
// NORMAL layout with an empty event set, not a separate screen — which is why
// its reference shows the pager, the day strip and an empty grid rather than
// the bottom-anchored block `08-other-tabs.md`'s prose implies. REPORTED
// divergence; markup followed (07-DECISIONS §1).
//
// Nothing is zero-filled in that empty state, per the section's own acceptance
// line: the rules row is ABSENT (`showRules: ss !== 'empty'`), the agenda
// carries one 16pt line and no rows, and no "0 sessions" is invented.
//
// BOUNDARY: router-only visual. Day selection and shield toggles are LOCAL
// `@State` with fixture callbacks; this screen never touches `CalendarService`,
// EventKit, or any shipped store.
struct RedesignScheduleScreen: View {

    enum State: String {
        case normal, empty, permission, unreadable
    }

    let state: State

    /// Other tabs plan (2026-09-13), Task 1. `.fixture` renders byte-identical to the screen's
    /// own `Fixture`/`Copy` literals below (`RedesignScheduleContent.fixture` is built FROM
    /// them); `RedesignScheduleMapping.content(schedules:now:...)` supplies the live value. The
    /// three static routers below (`rulesLine`, `weekEvents`, `agendaRows`) take `state` AND
    /// `content`, and the body routes through them — so `OtherTabsPinTests` pins the rule the
    /// screen actually renders (final review, Important 4).
    var content: RedesignScheduleContent = .fixture
    /// Requests calendar access, or opens Settings when access was already denied — the shipped
    /// banner's own fork (G4). No-op by default (the fixture route and every existing call site).
    var permissionAction: () -> Void = {}
    /// Re-reads the calendar/schedule store. `schedUnread` never reaches the live tab (G3), so
    /// this is a no-op in the shell too — kept for the same shape as every other retry action.
    var retryAction: () -> Void = {}
    /// Plan 7 Task 2, same shape as plans 4/6's screens: `true`/`false` fixture defaults (byte-
    /// identical captures), `false`/`true` in-shell (the shipped shell already draws its own bar
    /// and owns the bottom inset).
    var showsTabBar: Bool = true
    var respectsBottomInset: Bool = false

    // MARK: - The render rules (single-sourced)
    //
    // Final review (Important 4): these three took `(_ state:)` and answered off `Fixture`, while
    // the body reimplemented the same conditions inline over `content` — so `OtherTabsPinTests`
    // pinned rules that nothing rendered, and either side could drift without a red test. They now
    // take the body's own two inputs, and the body calls them.

    /// `Tithe Tabs.dc.html:1427` — `showRules: ss !== 'empty'` — AND `:421-426`'s second
    /// condition: there is no rules row when there is no rule sentence (no enabled schedules).
    /// Returns the line to draw, or nil. Pure, so the suite can pin the DERIVATION without
    /// instantiating a view (the same convention `DebugScreenRouter.Resolution` states for itself).
    static func rulesLine(state: State, content: RedesignScheduleContent) -> String? {
        state == .empty ? nil : content.ruleLine
    }

    /// `:1211` — `weekEvents = ss === 'empty' ? [] : EVENTS`.
    static func weekEvents(state: State, content: RedesignScheduleContent) -> [RedesignScheduleContent.Event] {
        state == .empty ? [] : content.events
    }

    /// `:1423` — `agendaEmpty: dayEvents.length === 0`.
    static func agendaRows(state: State, content: RedesignScheduleContent) -> [RedesignScheduleContent.AgendaRow] {
        state == .empty ? [] : content.agendaRows
    }

    /// `Tithe Prototype.dc.html:820` — every `sched*` node is the calendar tab.
    static let activeTab: TitheTabBar.Tab = .schedule

    var body: some View {
        TitheTabSurface(activeTab: Self.activeTab, showsTabBar: showsTabBar, respectsBottomInset: respectsBottomInset) {
            switch state {
            case .normal, .empty:
                calendar
            case .permission:
                TitheDegradedBlock(
                    headline: Copy.permissionHeadline,
                    sub: Copy.permissionSub,
                    action: .filled(Copy.permissionCta),
                    tap: permissionAction
                )
            case .unreadable:
                // U-1 (2026-09-20 UX heuristic audit): `anchor` defaults to `.bottom` — the
                // deleted `.lowTop` used to put "Try again" past the content region's own clip.
                TitheDegradedBlock(
                    headline: Copy.unreadableHeadline,
                    sub: Copy.unreadableSub,
                    action: .outline(Copy.unreadableCta),
                    tap: retryAction
                )
            }
        }
    }

    /// The rendered event set and agenda: the single-sourced rules above, over the body's own
    /// `state` and `content`.
    private var effectiveEvents: [RedesignScheduleContent.Event] {
        Self.weekEvents(state: state, content: content)
    }

    private var effectiveAgendaRows: [RedesignScheduleContent.AgendaRow] {
        Self.agendaRows(state: state, content: content)
    }

    // MARK: - The calendar column (`:356-428`, the `calNormal` branch)

    private var calendar: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            dayStrip
            weekGrid
            agenda
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    /// `:357-370` — `padding:22px 16px 0`, column `gap:14px`.
    ///
    /// *(DATED CORRECTION 2026-09-16 — copy test, fix round 1, ruling R-C17a.)* The column's
    /// second child, `viewSegments`, is GONE with the control it drew; the block is now one row.
    /// `headerGap` is kept as the block's declared `gap` from `:357` and is inert at one child.
    private var header: some View {
        VStack(alignment: .leading, spacing: Metrics.headerGap) {
            // `:358` — `align-items:baseline; justify-content:space-between;
            // padding:0 14px`, i.e. a 14pt inset INSIDE the block's own 16.
            HStack(alignment: .lastTextBaseline, spacing: 0) {
                HStack(alignment: .lastTextBaseline, spacing: Metrics.titleGap) {
                    Text(Copy.title)
                        .font(TitheTypography.priceFigure)
                        .tracking(TitheTypography.RedesignTracking.priceFigure)
                        .foregroundStyle(TitheColors.statementInk)
                        .titheLineBox(.priceFigure)
                    // Medium 16 / 1.45 (`:361`). 02-TOKENS §3's only 16pt row
                    // is Roman ("Secondary CTA, choice line"), so the FACE is a
                    // reported table gap; the BOX is §3's own 16 x 1.45.
                    Text(content.month)
                        .font(Metrics.mediumBody)
                        .foregroundStyle(TitheDark.ink70)
                        .titheLineBox(.bodySmall)
                }
                Spacer(minLength: 0)
                // Ruling T3: the source label reads "Calendar" only when calendar sync is on;
                // the empty string (`content.source`'s live "absent" value) hides it entirely
                // rather than rendering an empty-shaped row.
                if !content.source.isEmpty {
                    Text(content.source)
                        .font(TitheTypography.subtitleSmall)
                        .foregroundStyle(TitheDark.ink62)
                        .titheLineBox(.subtitleSmall)
                }
            }
            .padding(.horizontal, Metrics.headerRowInset)
        }
        .padding(.top, Metrics.headerTop)
        .padding(.horizontal, Metrics.blockGutter)
    }

    // `:365-369` — the view segmented control STOOD HERE and is CUT.
    //
    // Copy test, fix round 1 (FD-85, ruling R-C17a, 2026-09-16). Task 2 cut the Day and Month
    // segments, which named views a member cannot open (findings 35, 36), and kept the track,
    // the `isOn` ternary and the segment geometry on the reasoning that a copy cut is not a
    // control rebuild. Looking at `schedNormal-t2head.png` settled it the other way: the
    // SELECTED segment's fill is the screen's own ground, so with one segment it covered the
    // whole track and "Week" sat alone inside a full-width rounded outline that reads as an
    // empty text field. A control that offers no choice tells the member nothing — the copy
    // test's own logic, applied to chrome rather than to words — and a control that looks like
    // an input the member can type into is worse than nothing. So the chrome goes with the
    // labels: `viewSegments`, `Copy.views`, `Copy.selectedView` and the five `Metrics.segment*`
    // values are all deleted. The week grid below states the span it is showing.
    //
    // ACCESSIBILITY: the control contributed nothing to carry over. It carried no
    // `accessibilityLabel`, `accessibilityValue`, `accessibilityAddTraits` or
    // `accessibilityElement` of any kind — the only accessibility modifier in this file is the
    // week grid's own `.accessibilityLabel(event.title)` — so the deletion removes no name, no
    // value and no trait from the tree. (Verified by `grep -n accessibility` over this file at
    // BASE f4dff71: one hit, the event block's.)
    //
    // Wiring Day and Month to real views is the larger call and the founder's; if it is ever
    // made, the control comes back whole rather than as a survivor of this cut.

    /// `:372-381` — `padding:16px 16px 0`, row `gap:2px`, `padding-left:26px`
    /// so the seven day columns line up with the grid's own 24pt hour gutter
    /// plus its 2pt gap.
    private var dayStrip: some View {
        HStack(spacing: Metrics.columnGap) {
            ForEach(Array(content.days.enumerated()), id: \.offset) { index, day in
                VStack(spacing: Metrics.dayStripGap) {
                    Text(day.letter)
                        .font(TitheTypography.subtitleSmall)
                        .tracking(Metrics.dayLetterTracking)
                        .foregroundStyle(TitheDark.ink70)
                        .titheLineBox(.dayLetter)
                    Text(day.number)
                        .font(Metrics.mediumBody13)
                        .foregroundStyle(index == content.selectedDay ? TitheDark.ground : TitheDark.ink70)
                        .frame(width: Metrics.dayPill, height: Metrics.dayPill)
                        .background(
                            Circle().fill(index == content.selectedDay ? TitheColors.statementInk : Color.clear)
                        )
                }
                .padding(.top, Metrics.dayStripPadTop)
                .padding(.bottom, Metrics.dayStripPadBottom)
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.leading, Metrics.hourGutter + Metrics.columnGap)
        .padding(.top, Metrics.dayStripTop)
        .padding(.horizontal, Metrics.blockGutter)
    }

    /// `:383-398` — `height:308px; overflow:hidden; padding-top:6px`, a 24pt
    /// hour gutter and seven columns. The hour rules are the source's own
    /// `repeating-linear-gradient(to bottom, gridLine 0 1px, transparent 1px
    /// 38px)`: a 1pt line every 38pt, i.e. every two `ROW`s (`:1069`,
    /// `START = 6, ROW = 19`).
    private var weekGrid: some View {
        HStack(alignment: .top, spacing: Metrics.columnGap) {
            ZStack(alignment: .topLeading) {
                Color.clear
                ForEach(Fixture.hourMarks, id: \.hour) { mark in
                    Text(mark.label)
                        .font(TitheTypography.subtitleSmall)
                        .foregroundStyle(TitheDark.ink62)
                        .titheLineBox(.subtitleSmall)
                        .offset(y: mark.top)
                }
            }
            .frame(width: Metrics.hourGutter, height: Metrics.gridHeight - Metrics.gridPadTop, alignment: .topLeading)

            ForEach(Array(content.days.enumerated()), id: \.offset) { index, _ in
                dayColumn(index: index)
            }
        }
        .padding(.top, Metrics.gridPadTop)
        .frame(height: Metrics.gridHeight, alignment: .top)
        .clipped()
        .padding(.horizontal, Metrics.blockGutter)
    }

    private func dayColumn(index: Int) -> some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: Metrics.columnRadius)
                .fill(index == content.selectedDay ? TitheDark.selectedColumn : Color.clear)
            // The hour rules, drawn as the gradient's own 1pt line every 38pt.
            VStack(spacing: 0) {
                ForEach(0..<Metrics.ruleCount, id: \.self) { _ in
                    Rectangle()
                        .fill(TitheDark.gridLine)
                        .frame(height: Metrics.ruleWidth)
                    Spacer().frame(height: Metrics.rulePitch - Metrics.ruleWidth)
                }
            }
            ForEach(effectiveEvents.filter { $0.day == index }) { event in
                    RoundedRectangle(cornerRadius: Metrics.eventRadius)
                        .fill(event.isShielded ? TitheDark.blue : TitheDark.plainBlock)
                        .overlay(
                            RoundedRectangle(cornerRadius: Metrics.eventRadius)
                                .strokeBorder(event.isFree ? TitheDark.blue : Color.clear,
                                              lineWidth: Metrics.eventBorderWidth)
                        )
                        .frame(height: event.height)
                        .padding(.horizontal, Metrics.eventInset)
                        .offset(y: event.top)
                        // A11y-corpus round, 2026-09-07: these blocks were
                        // unlabelled shapes, so the whole week grid read as
                        // nothing. `Tithe Tabs.dc.html:393` gives each event
                        // `aria-label="{{ e.title }}"` — the same `title` the
                        // fixture already carries from `:1049-1066`.
                        .accessibilityLabel(event.title)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .clipped()
    }

    /// `:400-427` — `padding:18px 30px 30px`, the only block on this screen at
    /// the 30pt gutter rather than 16.
    private var agenda: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .lastTextBaseline, spacing: 0) {
                // Neue Haas Medium 11 / 0.22em — NOT Futura. `:402` names no
                // family, so it inherits the frame root's face. See
                // `TitheMicroLabel.Variant`'s own doc comment.
                TitheMicroLabel(content.agendaLabel, variant: .surfaceEyebrow, tone: .strongDark,
                                ink: TitheColors.statementInk)
                Spacer(minLength: 0)
                if state != .empty {
                    Text(content.agendaCount)
                        .font(TitheTypography.subtitleSmall)
                        .foregroundStyle(TitheDark.ink70)
                        .titheLineBox(.subtitleSmall)
                }
            }

            Spacer().frame(height: Metrics.agendaHeadGap)

            if state == .empty {
                // `:417-419`. An empty day says so in one 16pt line — no empty
                // grid, no "0 sessions". 08-other-tabs' own acceptance line.
                Text(Copy.nothingScheduled)
                    .font(TitheTypography.bodySmall)
                    .foregroundStyle(TitheDark.ink70)
                    .titheLineBox(.bodySmall)
                    .padding(.top, Metrics.emptyPadTop)
                    .padding(.leading, Metrics.emptyPadLeading)
                    .padding(.bottom, Metrics.emptyPadBottom)
            } else {
                VStack(spacing: Metrics.agendaRowGap) {
                    ForEach(effectiveAgendaRows) { row in
                        agendaRow(row)
                    }
                }
            }

            // `:421-426` — the rules row is ABSENT when the schedule is empty
            // (`showRules: ss !== 'empty'`) or when there is no rule sentence
            // to show (`content.ruleLine == nil` — no enabled schedules).
            if let ruleLine = Self.rulesLine(state: state, content: content) {
                Spacer().frame(height: Metrics.rulesGap)
                rulesRow(ruleLine)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(.top, Metrics.agendaTop)
        .padding(.horizontal, Metrics.agendaGutter)
        .padding(.bottom, Metrics.agendaBottom)
    }

    private func agendaRow(_ row: RedesignScheduleContent.AgendaRow) -> some View {
        HStack(alignment: .center, spacing: Metrics.agendaRowGutter) {
            VStack(alignment: .leading, spacing: Metrics.agendaRowTextGap) {
                Text(row.title)
                    .font(Metrics.boldBody)
                    .foregroundStyle(TitheColors.statementInk)
                    .titheLineBox(.bodySmall)
                    .lineLimit(1)
                    .truncationMode(.tail)
                Text(row.time)
                    .font(TitheTypography.subtitleSmall)
                    .foregroundStyle(TitheDark.ink70)
                    .titheLineBox(.subtitleSmall)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            TitheMicroLabel(row.state, variant: .surfaceValue,
                            tone: row.isShielded ? .flat : .surfaceFaintest,
                            ink: row.isShielded ? TitheDark.blue : TitheColors.statementInk)
                .fixedSize()
        }
        .padding(.vertical, Metrics.agendaRowPadV)
        .padding(.horizontal, Metrics.agendaRowPadH)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: Metrics.agendaRowRadius)
                .fill(TitheDark.tile)
        )
    }

    private func rulesRow(_ line: String) -> some View {
        HStack(alignment: .center, spacing: Metrics.rulesGutter) {
            Text(line)
                .font(TitheTypography.subtitleSmall)
                .foregroundStyle(TitheDark.ink70)
                .titheLineBox(.subtitleSmall)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
            TitheMicroLabel(Copy.rulesTag, variant: .surfaceValue, tone: .strongDark,
                            ink: TitheColors.statementInk)
                .fixedSize()
        }
        .padding(.vertical, Metrics.agendaRowPadV)
        .padding(.horizontal, Metrics.agendaRowPadH)
        .background(
            RoundedRectangle(cornerRadius: Metrics.agendaRowRadius)
                .fill(TitheDark.segTrack)
        )
    }

    // MARK: - Copy (verbatim — `Tithe Tabs.dc.html`)

    enum Copy {
        static let title = "Schedule"
        static let month = "August"
        static let source = "Google Calendar"
        // `views` ("Day", "Week", "Month") and `selectedView` ("Week") stood here.
        //
        // Copy test, Task 2 (findings 35, 36, 2026-09-16) cut Day and Month; fix round 1
        // (ruling R-C17a, 2026-09-16) cuts the rest with the control that drew them. See the
        // note where `viewSegments` was, above. Nothing renders a view name on this screen now,
        // so no constant holds one.
        static let nothingScheduled = "Nothing scheduled."
        static let rulesTag = "Rules"
        /// `:1428`'s default `ruleLine`.
        static let ruleLine = "Morning routine, Deep work and Gym are shielded automatically, every week."

        // WRAP FIX (Phase 8 iteration 1 -> 2), the embedded-break precedent
        // this program already established on `problem` and `commitUnlock`. `:340`
        // carries `text-wrap:pretty` alongside its `max-width:300px`, and
        // Chromium's balanced wrap breaks a 289pt line inside a 300pt box:
        // MEASURED on `reference/schedPerm.png`, "Calendar access" runs
        // x 30.5-246.7 and "is off." x 31.0-91.9 on the next line, while the
        // build laid the whole string out at x 30.7-319.7 on ONE line — 289pt,
        // comfortably inside the measure, so no max-width can produce the
        // reference's break. Same words, same order, same punctuation; the
        // break is placed at the reference's own point.
        static let permissionHeadline = "Calendar access\nis off."
        static let permissionSub = "Tithe needs calendar access to shield your events."
        static let permissionCta = "Allow access"

        static let unreadableHeadline = "We can't read your calendar right now."
        static let unreadableSub = "Your events aren't shown. Nothing is changed."
        static let unreadableCta = "Try again"
    }

    // MARK: - Fixture (the prototype's own `DAYS` / `EVENTS` / `hourMarks`)
    //
    // Transcribed from `Tithe Tabs.dc.html:1044-1069`, not invented, so a diff
    // against the reference is a design difference and not a data difference
    // (05-VISUAL-VERIFICATION §2). Prototype layout data, so it lives with the
    // screen alongside `Copy`; `ScreenFixtures` carries the cross-screen
    // member-facing values.
    enum Fixture {
        struct Day {
            let letter: String
            let number: String
        }

        /// `:1044-1047`.
        static let days: [Day] = [
            .init(letter: "M", number: "10"), .init(letter: "T", number: "11"),
            .init(letter: "W", number: "12"), .init(letter: "T", number: "13"),
            .init(letter: "F", number: "14"), .init(letter: "S", number: "15"),
            .init(letter: "S", number: "16"),
        ]

        /// `:1103`'s initial state — `day: 2`, i.e. Wednesday 12.
        static let selectedDay = 2

        /// `START = 6, ROW = 19` (`:1069`) — the grid's own origin hour and
        /// per-hour height.
        static let gridStartHour: Double = 6
        static let hourHeight: CGFloat = 19

        struct Event: Identifiable {
            let id: String
            let day: Int
            let start: Double
            let end: Double
            let title: String
            let isShielded: Bool
            var isFree: Bool = false

            /// `top: (e.s - START) * ROW`.
            var top: CGFloat { CGFloat(start - gridStartHour) * hourHeight }
            /// `height: (e.e - e.s) * ROW - 2`.
            var height: CGFloat { CGFloat(end - start) * hourHeight - 2 }
        }

        /// `:1049-1066`, in the source's own order.
        static let events: [Event] = [
            .init(id: "a1", day: 0, start: 6.5, end: 7.5, title: "Morning routine", isShielded: true),
            .init(id: "a2", day: 0, start: 9, end: 12, title: "Deep work", isShielded: true),
            .init(id: "a3", day: 0, start: 18, end: 19, title: "Gym", isShielded: true),
            .init(id: "b1", day: 1, start: 8, end: 9, title: "Prep for review", isShielded: false),
            .init(id: "b2", day: 1, start: 13, end: 14, title: "Lunch with Maya", isShielded: false),
            .init(id: "b3", day: 1, start: 20.5, end: 21.5, title: "Night routine", isShielded: true),
            .init(id: "c1", day: 2, start: 6.5, end: 7.5, title: "Morning routine", isShielded: true),
            .init(id: "c2", day: 2, start: 9.5, end: 11.5, title: "Deep work", isShielded: true),
            .init(id: "c3", day: 2, start: 14, end: 15, title: "Prep for board meeting", isShielded: false),
            .init(id: "c4", day: 2, start: 19, end: 20, title: "Tithe hour", isShielded: true, isFree: true),
            .init(id: "d1", day: 3, start: 7, end: 8, title: "Run", isShielded: true),
            .init(id: "d2", day: 3, start: 11, end: 12.5, title: "Client review", isShielded: false),
            .init(id: "e1", day: 4, start: 9, end: 11, title: "Deep work", isShielded: true),
            .init(id: "e2", day: 4, start: 17.5, end: 18.5, title: "Meditation", isShielded: true),
            .init(id: "f1", day: 5, start: 10, end: 11, title: "Tennis", isShielded: false),
            .init(id: "g1", day: 6, start: 8, end: 9, title: "Long walk", isShielded: true),
        ]

        struct HourMark {
            let hour: Int
            let label: String
            let top: CGFloat
        }

        /// `:1418-1420` — `[6, 10, 14, 18, 22].map(h => ({ top: (h - START) *
        /// ROW, label: h > 12 ? (h - 12) + 'p' : h + 'a' }))`.
        static let hourMarks: [HourMark] = [6, 10, 14, 18, 22].map { hour in
            HourMark(hour: hour,
                     label: hour > 12 ? "\(hour - 12)p" : "\(hour)a",
                     top: CGFloat(Double(hour) - gridStartHour) * hourHeight)
        }

        struct AgendaRow: Identifiable {
            let id: String
            let title: String
            let time: String
            let state: String
            let isShielded: Bool
        }

        /// `:1229-1240` — the selected day's events, each with
        /// `fmt(e.s) + ' – ' + fmt(e.e)` (an en dash with spaces, `:1071-1076`)
        /// and `state: on ? 'Shielded' : 'Shield this'`.
        static let agendaRows: [AgendaRow] = events
            .filter { $0.day == selectedDay }
            .map { event in
                AgendaRow(id: event.id, title: event.title,
                          time: "\(fmt(event.start)) – \(fmt(event.end))",
                          state: event.isShielded ? "Shielded" : "Shield this",
                          isShielded: event.isShielded)
            }

        /// `:1421` — a literal in the source, not derived from `selectedDay`.
        static let agendaLabel = "Wednesday 12"

        /// `:1422` — `shieldedCount + ' of ' + dayEvents.length + ' shielded'`.
        /// Three of Wednesday's four events are shielded.
        static let agendaCount: String = {
            let day = events.filter { $0.day == selectedDay }
            return "\(day.filter(\.isShielded).count) of \(day.count) shielded"
        }()

        /// `:1071-1076`, transcribed: 12-hour clock, minutes only when
        /// non-zero, a space before the meridiem.
        static func fmt(_ hour: Double) -> String {
            let whole = Int(hour.rounded(.down))
            let minutes = Int(((hour - Double(whole)) * 60).rounded())
            let meridiem = whole >= 12 ? "PM" : "AM"
            let twelve = whole % 12 == 0 ? 12 : whole % 12
            let mm = minutes > 0 ? ":" + String(format: "%02d", minutes) : ""
            return "\(twelve)\(mm) \(meridiem)"
        }
    }

    enum Metrics {
        // Header (`:357-370`)
        static let headerTop: CGFloat = 22
        static let blockGutter: CGFloat = 16
        static let headerGap: CGFloat = 14
        static let headerRowInset: CGFloat = 14
        static let titleGap: CGFloat = 10
        // The segmented control's five values (`:365-368`) stood here and are CUT with the
        // control — copy test, fix round 1 (ruling R-C17a, 2026-09-16).
        // Day strip (`:372-380`)
        static let dayStripTop: CGFloat = 16
        static let dayStripGap: CGFloat = 4
        static let dayStripPadTop: CGFloat = 4
        static let dayStripPadBottom: CGFloat = 8
        static let dayPill: CGFloat = 24
        /// `letter-spacing:0.14em` at 14pt (`:376`).
        static let dayLetterTracking: CGFloat = 0.14 * 14
        // Week grid (`:384-396`)
        static let columnGap: CGFloat = 2
        static let hourGutter: CGFloat = 24
        static let gridHeight: CGFloat = 308
        static let gridPadTop: CGFloat = 6
        static let columnRadius: CGFloat = 6
        static let eventRadius: CGFloat = 5
        static let eventInset: CGFloat = 1
        static let eventBorderWidth: CGFloat = 1
        /// The gradient's own `0 1px` line and `1px 38px` gap (`:391`).
        static let ruleWidth: CGFloat = 1
        static let rulePitch: CGFloat = 38
        /// 308 − 6 of top padding, over a 38pt pitch, rounded up so the last
        /// rule is drawn before the column is clipped.
        static let ruleCount: Int = 9
        // Agenda (`:400-426`)
        static let agendaTop: CGFloat = 18
        static let agendaGutter: CGFloat = 30
        static let agendaBottom: CGFloat = 30
        static let agendaHeadGap: CGFloat = 12
        static let agendaRowGap: CGFloat = 6
        static let agendaRowGutter: CGFloat = 13
        static let agendaRowTextGap: CGFloat = 2
        static let agendaRowPadV: CGFloat = 15
        static let agendaRowPadH: CGFloat = 16
        static let agendaRowRadius: CGFloat = 16
        static let rulesGap: CGFloat = 16
        static let rulesGutter: CGFloat = 10
        static let emptyPadTop: CGFloat = 26
        static let emptyPadLeading: CGFloat = 2
        static let emptyPadBottom: CGFloat = 6

        /// Medium at two sizes the 02-TOKENS §3 table does not carry a
        /// Medium row for (16 / 13). §3's own escape hatch, the same one
        /// `SignInScreen` and `LinkConsentScreen` already use for their inline
        /// rungs; each is a reported table gap, not a minted role.
        ///
        /// *(DATED CORRECTION 2026-09-16 — copy test, fix round 1, ruling R-C17a.)* This read
        /// THREE sizes; `mediumBody14` was the segment label's face and is cut with the control.
        static let mediumBody = Font.custom(TitheTypography.Face.medium, size: 16, relativeTo: .subheadline)
        static let mediumBody13 = Font.custom(TitheTypography.Face.medium, size: 13, relativeTo: .footnote)
        /// Bold 16 / 1.45 — an agenda row's own title (`:410`).
        static let boldBody = Font.custom(TitheTypography.Face.bold, size: 16, relativeTo: .subheadline)
    }
}

#Preview("schedNormal") { RedesignScheduleScreen(state: .normal) }
#Preview("schedEmpty") { RedesignScheduleScreen(state: .empty) }
#Preview("schedPerm") { RedesignScheduleScreen(state: .permission) }
#Preview("schedUnread") { RedesignScheduleScreen(state: .unreadable) }
