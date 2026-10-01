import SwiftUI
import SwiftData

// MARK: - RedesignClarityTab
//
// Other tabs plan (2026-09-13), Task 2 (G8-G16, G21, G22; rulings T4-T7, T9, R-b, R-f, R-g). The
// seam between the redesign `RedesignClarityScreen` and the member's own record.
//
// WHAT IT READS (ruling R-b, and nothing else — pinned in `RedesignTabsFlowPinTests`):
//   · `FetchDescriptor<SchemaV4.FocusSession>` from the environment's context, the same fetch
//     `HomeView.refresh()` already makes, summed for the all-time figure, this week's figure and
//     the seven weekday bars. `LedgerNarrative.Period` is week/month/quarter only — there is no
//     all-time period to ask for, so the sum is made here rather than invented as a fourth window.
//   · `ConsequenceStore().isUnreadable` — Home's own unreadable rule, the ledger's read-failure
//     fact and nothing more. No record is loaded, no amount is read, no money decision is made.
//   · `AuditResultStore().load()` for the audit card's rows and its "Taken" stamp.
//   · `PatternsEngine(sessions:).weekdayPatternCopy()` for the single insight (G14).
//   · `HabitsService` for the habits card's state, its count and (Worthy Habits plan Task 1,
//     R-11) whether the register could be read at all.
//   · `RedesignHabitsWrites` for the card's own ROWS and their cues, and for the one write this
//     surface makes: a row's mark toggling (Worthy Habits plan Task 1 — the rows were fixture
//     until it). `HabitRecord` carries no cue and is deliberately not widened to carry one.
//
// BOUNDARY: no money-path type is named here. The record is history; the rail is not a Clarity
// read (global constraint 1).
struct RedesignClarityTab: View {

    /// Ruling T5 / R-a: `clarEmpty`'s "Start reclaiming" is a CROSS-TAB start — the setup flow
    /// lives on Home, so this moves the shell to Home and leaves an intent Home consumes on its
    /// next appear. The same two-step `ReceiptView` already uses for the ledger route.
    @Binding var selectedTab: Int

    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var habitsService: HabitsService
    /// Ruling R-g: `AuditRetakeView` reads this; a cover presented from here inherits the
    /// environment, and it is handed over explicitly so the dependency is visible at the seam.
    @EnvironmentObject private var auditService: AuditService

    /// Fix round 1, minor 5. `nil` until the first `reload()` — NOT `.empty`. The empty state is
    /// a takeover that tells the member they have never run a session; showing it for the frame
    /// before the record is read would say that to a member whose record is full. Chosen over
    /// resolving in `body` (the Community container's shape) because resolving here means a
    /// SwiftData fetch, and a fetch on every body evaluation is a different defect. While nil the
    /// surface draws its ground and the bar and nothing else.
    @State private var state: RedesignClarityScreen.State?
    @State private var content: RedesignClarityContent = .fixture
    @State private var habitsState: RedesignClarityScreen.HabitsState = .unset
    @State private var isPresentingRetake = false
    /// Worthy Habits plan (2026-09-14), Task 1. The pushed habits flow, nil until the card's
    /// own link or its unset link is pressed — the Community tab's `openedPiece` shape.
    @State private var habitsEntry: RedesignHabitsFlow.Entry?
    #if DEBUG
    @State private var hasSeeded = false
    #endif

    var body: some View {
        Group {
            if isSeedMode { seededScreen() } else { inShellScreen() }
        }
        .navigationDestination(item: $habitsEntry) { habitsDestination($0) }
        .onAppear {
            seedIfNeeded()
            reload()
        }
        .fullScreenCover(isPresented: $isPresentingRetake) {
            // G21: the SHIPPED retake flow, unchanged — the same cover `AuditHistoryView`
            // presents. On dismissal the card's rows and stamp re-read.
            AuditRetakeView()
                .environmentObject(auditService)
                .onDisappear { reload() }
                .titheTypeCeiling()
        }
    }

    /// Plan 4's H6 shape: the node draws its OWN bar and hides the shell's, so a seeded capture
    /// is comparable byte for byte with the fixture route's standalone frame. Fix round 1
    /// (Important 4): a named helper, so a pin can hold each arm's two values by name.
    private func seededScreen() -> some View {
        screen(showsTabBar: true, respectsBottomInset: false)
            .titheHidesShellTabBar()
    }

    /// G1: in-shell the shipped bar is the bar, and the surface respects its inset.
    private func inShellScreen() -> some View {
        screen(showsTabBar: false, respectsBottomInset: true)
    }

    /// H14: a push, carrying plan 7 Task 0's shared chrome (iOS 26 draws neither an
    /// auto-hidden tab bar nor a single back control without it), and the card re-reads on the
    /// way back so a habit marked inside the flow is marked on the card too.
    private func habitsDestination(_ entry: RedesignHabitsFlow.Entry) -> some View {
        RedesignHabitsFlow(entry: entry)
            .titheRedesignPush()
            .onDisappear { reload() }
    }

    @ViewBuilder
    private func screen(showsTabBar: Bool, respectsBottomInset: Bool) -> some View {
        if let state {
            RedesignClarityScreen(
                state: state,
                content: content,
                emptyAction: startReclaiming,
                retryAction: reload,
                retakeAuditAction: { isPresentingRetake = true },
                markHabitAction: toggleMark,
                allHabitsAction: { habitsEntry = .habits },
                takeQuizAction: { habitsEntry = .quiz },
                showsTabBar: showsTabBar,
                respectsBottomInset: respectsBottomInset,
                focus: seedFocus,
                habitsState: habitsState
            )
        } else {
            // Minor 5: the ground and the bar, no claim about the member's record, for the one
            // frame before `reload()` answers.
            TitheTabSurface(activeTab: RedesignClarityScreen.activeTab,
                            showsTabBar: showsTabBar,
                            respectsBottomInset: respectsBottomInset) { EmptyView() }
        }
    }

    // MARK: - The read

    /// One pass over the record. Called on appear, from the unreadable state's "Try again", and
    /// after the retake cover closes — never on a timer: nothing here ticks.
    private func reload() {
        // Fix round 1 (Important 1). A THROWN fetch is a store that cannot be read, which is the
        // unreadable takeover's own fact — never `.empty`, which would tell a member with a full
        // record that they have never run a session (Do-NOT #9: the empty state and the
        // unreadable state are different screens with different copy). `try?` collapsed exactly
        // those two into one.
        let sessions: [SchemaV4.FocusSession]
        let sessionsAreReadable: Bool
        do {
            sessions = try modelContext.fetch(FetchDescriptor<SchemaV4.FocusSession>())
            sessionsAreReadable = true
        } catch {
            TitheLog.session.error("RedesignClarityTab: session fetch failed — the record is unreadable, not empty: \(error.localizedDescription)")
            sessions = []
            sessionsAreReadable = false
        }

        // Worthy Habits plan (2026-09-14), Task 1. The card's own rows, with the cue that
        // belongs to each habit. Read through `RedesignHabitsWrites` rather than through
        // `HabitsService`: `HabitRecord` carries no cue and is deliberately NOT widened to
        // carry one — it is `Codable`/`Sendable` and crosses the binding-hook boundary, and
        // the cue is member-authored text that constraint 6 keeps on the device.
        var habitRecords: [SchemaV3.WorthyHabit] = []
        var habitsAreReadable = true
        do {
            habitRecords = try RedesignHabitsWrites.activeHabits(in: modelContext)
        } catch {
            TitheLog.general.error("RedesignClarityTab: habits fetch failed — the register is unreadable, not empty")
            habitsAreReadable = false
        }

        // ORDER MATTERS, and it is the reason these two reads are hoisted out of the content
        // assembly below: `HabitsService.isReadable` is set BY its fetches, so reading it
        // before they run reports the PREVIOUS pass (and, on the first pass, the `true`
        // default). Both accessors run here, ahead of the resolve that consumes the flag.
        let activeHabits = habitsService.activeHabits()
        let unmarkedToday = habitsService.unmarkedTodayCount()

        // R-11 (amendment vi): the habits card's unreadable IS the tab's unreadable. A
        // register that cannot be read must not draw as a member who has chosen nothing
        // (Do-NOT #9), and this surface already has the screen that says so — no new one.
        state = RedesignClarityResolver.resolve(
            isLedgerUnreadable: !sessionsAreReadable || !habitsAreReadable
                || !habitsService.isReadable || ConsequenceStore().isUnreadable,
            hasAnySession: !sessions.isEmpty
        )

        let totals = Self.reclaimedTotals(
            sessions: sessions.map { (endedAt: $0.endedAt, durationSeconds: $0.durationSeconds, outcome: $0.sessionOutcome) },
            now: Date()
        )
        let allTimeSeconds = totals.allTimeSeconds
        let weekSeconds = totals.weekSeconds
        let byWeekday = totals.byWeekday

        let audit = AuditResultStore().load()
        let patternLine = PatternsEngine(sessions: sessions.map(Self.value(from:))).weekdayPatternCopy()

        habitsState = RedesignClarityMapping.habitsState(
            activeCount: activeHabits.count,
            isBound: habitsService.isBound()
        )

        content = RedesignClarityContent(
            figure: RedesignClarityMapping.figure(allTimeFocusSeconds: allTimeSeconds),
            // Ruling T6: the chips are the node's own static text. The figure below them is
            // all-time focus, which is what `figureCaption` already says it is.
            figureCaption: RedesignClarityScreen.Copy.figureCaption,
            scope: RedesignClarityScreen.Copy.activeScope,
            lens: RedesignClarityScreen.Copy.activeLens,
            bars: RedesignClarityMapping.bars(sessionSeconds: byWeekday),
            // Ruling T7 (FD-48): `FocusSession` carries no path, so per-path hours do not exist
            // for a live member. The module disappears rather than zero-filling (Do-NOT #8).
            splits: [],
            stats: RedesignClarityMapping.stats(weekFocusSeconds: weekSeconds, allTimeFocusSeconds: allTimeSeconds),
            // Ruling T6: the standard track draws only under Time + Month, and the scope above is
            // All time, so it is absent. The parameters stay for the founder's Month alternative.
            standardFraction: nil,
            standardLabel: nil,
            insights: RedesignClarityMapping.insights(patternLine: patternLine),
            // `selectedPlatforms` is a Set: sorted so the row's order is the same on every read
            // rather than whatever the hash seed gives this launch.
            auditRows: RedesignClarityMapping.auditRows(
                platforms: audit.map { $0.selectedPlatforms.sorted() } ?? [],
                wants: audit?.wants ?? []
            ),
            auditTaken: RedesignClarityMapping.auditTaken(completedAt: audit?.completedAt, locale: .current),
            habitsCount: RedesignClarityMapping.habitsCount(
                total: activeHabits.count,
                unmarkedToday: unmarkedToday
            ),
            habitRows: RedesignClarityMapping.habitRows(
                records: habitRecords.map {
                    (id: $0.id.uuidString, name: $0.name, isCompletedToday: $0.isCompletedToday)
                },
                cues: Dictionary(
                    uniqueKeysWithValues: habitRecords.compactMap { habit in
                        habit.habitDescription.map { (habit.id.uuidString, $0) }
                    }
                )
            )
        )
    }

    // MARK: - The one habit write on this surface

    /// H5: the card's row is a toggle, the same toggle the habits view draws — a mis-tap on a
    /// card has a way back. PC-9's haptic is played by the write's own site in
    /// `RedesignHabitsFlow`; here the acknowledgement is the row redrawing.
    private func toggleMark(_ id: String) {
        guard let uuid = UUID(uuidString: id) else { return }
        do {
            try RedesignHabitsWrites.toggleTodayMark(habitID: uuid, in: modelContext)
            TitheHaptics.play(.tap)
            reload()
        } catch {
            TitheLog.general.error("RedesignClarityTab: a mark could not be written")
            // U-5 (UX audit 2026-09-20): a failed write is a store that cannot be read — the
            // same conclusion `RedesignHabitsFlow.setUnreadable()` reaches for a failed write
            // on this surface's own habit-marking screen. Raised directly rather than left to
            // an unconditional reload(), whose own fresh reads could well succeed and silently
            // draw the normal card back, as if the tap had landed.
            state = RedesignClarityResolver.resolve(isLedgerUnreadable: true, hasAnySession: true)
        }
    }

    // MARK: - This week, Sunday-first (pure)

    /// Fix round 1 (Important 2). This week's total and its seven buckets, over plain
    /// `(endedAt, durationSeconds)` pairs — static and value-only so the rule is testable without
    /// SwiftData, a model context, or a view.
    ///
    /// The week is calendar-aligned (the week CONTAINING `now`, not a rolling seven days — the
    /// same window rule `LedgerNarrative.window(for: .week, containing:)` states for itself) and
    /// it is **Sunday-first regardless of the device's locale**: the bar row's own letters are
    /// "SMTWTFS" (`RedesignClarityMapping.bars`), so on a Monday-first locale an inherited
    /// `Calendar.current` would both put Sunday's session in the WRONG bucket and drop it out of
    /// "this week" entirely. Bucketed by `endedAt` — a session is history when it ends.
    static func weekTotals(sessions: [(endedAt: Date, durationSeconds: Int)],
                           now: Date,
                           calendar: Calendar = .current) -> (weekSeconds: Int, byWeekday: [Int]) {
        var sundayFirst = calendar
        sundayFirst.firstWeekday = 1
        var byWeekday = Array(repeating: 0, count: 7)
        guard let week = sundayFirst.dateInterval(of: .weekOfYear, for: now) else { return (0, byWeekday) }
        var total = 0
        for session in sessions where week.contains(session.endedAt) {
            total += session.durationSeconds
            // `Calendar.weekday` is 1-based with 1 = Sunday, so the index is `weekday - 1`.
            let index = sundayFirst.component(.weekday, from: session.endedAt) - 1
            guard byWeekday.indices.contains(index) else { continue }
            byWeekday[index] += session.durationSeconds
        }
        return (total, byWeekday)
    }

    /// U2F, I1 (2026-10-01, U2 review): the figure, the week stat and the bars count time spent
    /// focused only (`SessionOutcome.countsAsFocusTime`, the rule `LedgerNarrative` counts by), so
    /// U2's "End now" (`.interrupted`) is not reclaimed time. The week is `weekTotals`'.
    static func reclaimedTotals(sessions: [(endedAt: Date, durationSeconds: Int, outcome: SessionOutcome)],
                                now: Date,
                                calendar: Calendar = .current) -> (allTimeSeconds: Int, weekSeconds: Int, byWeekday: [Int]) {
        let focused = sessions.filter { $0.outcome.countsAsFocusTime }
        let week = weekTotals(sessions: focused.map { (endedAt: $0.endedAt, durationSeconds: $0.durationSeconds) },
                              now: now, calendar: calendar)
        return (focused.reduce(0) { $0 + $1.durationSeconds }, week.weekSeconds, week.byWeekday)
    }

    // MARK: - The cross-tab start

    private func startReclaiming() {
        // Ruling T5: Home owns the setup flow, so the intent is persisted and the shell moved.
        // `HomeView` spends it on its next appear and only from idle (ruling R-a).
        UserDefaults.standard.set(true, forKey: HomeView.pendingSetupIntentKey)
        selectedTab = 0
    }

    // MARK: - Seeds (DEBUG)

    private var isSeedMode: Bool {
        #if DEBUG
        // Worthy Habits plan Task 2: a `-titheSeedHabits` launch is a seeded capture of this
        // surface too — `clarHabits` / `clarHabitsUnset` are the card, and for the pushed nodes
        // this is the surface the push sits on. Same H6 shape: the node draws its own bar.
        if HabitsSeed.node(arguments: ProcessInfo.processInfo.arguments) != nil { return true }
        guard let node = TabSeed.node(arguments: ProcessInfo.processInfo.arguments) else { return false }
        return TabSeed.tabIndex(for: node) == TabSeed.clarityTabIndex
        #else
        return false
        #endif
    }

    /// Worthy Habits plan Task 2. `.none` on every launch but a seeded `clarHabits` /
    /// `clarHabitsUnset`, and absent entirely in Release.
    private var seedFocus: RedesignClarityScreen.Focus {
        #if DEBUG
        return HabitsSeed.clarityFocus(arguments: ProcessInfo.processInfo.arguments)
        #else
        return .none
        #endif
    }

    private func seedIfNeeded() {
        #if DEBUG
        guard !hasSeeded else { return }
        // Worthy Habits plan Task 2 (R-13, R-17). The habits nodes seed FIRST: this surface is
        // where a `-titheSeedHabits` launch lands (the app's own seed hook selects this tab),
        // so the rows are on file before the push reads them, and `HabitsSeed.apply` is
        // once-per-process so the flow's own call is a no-op rather than a second write.
        if let habitsNode = HabitsSeed.node(arguments: ProcessInfo.processInfo.arguments) {
            hasSeeded = true
            HabitsSeed.apply(to: modelContext, node: habitsNode)
            TabSeed.restoreSeededLedgerIfPresent()
            if HabitsSeed.opensFlow(node: habitsNode) { habitsEntry = .habits }
            return
        }
        guard let node = TabSeed.node(arguments: ProcessInfo.processInfo.arguments),
              TabSeed.tabIndex(for: node) == TabSeed.clarityTabIndex else {
            // Fix round 1 (minor 9): a launch that is NOT seeding this tab undoes `clarUnread`'s
            // corrupt blob, so the simulator does not stay stuck on the unreadable takeover until
            // someone erases it. Byte-matched to the sentinel the seed wrote — a real member's
            // ledger is never touched, on any build.
            hasSeeded = true
            TabSeed.restoreSeededLedgerIfPresent()
            return
        }
        hasSeeded = true
        TabSeed.apply(to: modelContext, node: node)
        #endif
    }

    // MARK: - The model → the value type

    /// `PatternsEngine` consumes the value-type `FocusSession`; this is
    /// `LedgerNarrative.fetchSessions`' own mapping, kept here rather than reached for because
    /// that one is private to its own fetch.
    /// Internal since step 2, Task 12: `HomeView` reads H11's insight line through the same
    /// conversion, so Home and Clarity state the same weekday from the same sessions.
    static func value(from model: SchemaV4.FocusSession) -> FocusSession {
        FocusSession(
            id: model.id,
            startedAt: model.startedAt,
            endedAt: model.endedAt,
            durationSeconds: model.durationSeconds,
            targetDurationSeconds: model.targetDurationSeconds,
            selectedAppNames: model.selectedAppNames,
            outcome: model.sessionOutcome,
            source: model.source,
            fitnessAtRedirectStart: model.fitnessAtRedirectStart,
            fitnessAtUnlock: model.fitnessAtUnlock
        )
    }
}
