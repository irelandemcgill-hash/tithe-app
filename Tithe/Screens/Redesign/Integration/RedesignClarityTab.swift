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
//   · `HabitsService` for the habits card's state and count (G16; the rows stay fixture until
//     plan 8).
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

    @State private var state: RedesignClarityScreen.State = .empty
    @State private var content: RedesignClarityContent = .fixture
    @State private var habitsState: RedesignClarityScreen.HabitsState = .unset
    @State private var isPresentingRetake = false
    #if DEBUG
    @State private var hasSeeded = false
    #endif

    var body: some View {
        Group {
            if isSeedMode {
                // Plan 4's H6 shape: the node's own bar, the shell's hidden, so the in-shell
                // capture is comparable to the fixture route's standalone frame.
                screen(showsTabBar: true, respectsBottomInset: false)
                    .toolbar(.hidden, for: .tabBar)
            } else {
                screen(showsTabBar: false, respectsBottomInset: true)
            }
        }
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
        }
    }

    private func screen(showsTabBar: Bool, respectsBottomInset: Bool) -> some View {
        RedesignClarityScreen(
            state: state,
            content: content,
            emptyAction: startReclaiming,
            retryAction: reload,
            retakeAuditAction: { isPresentingRetake = true },
            showsTabBar: showsTabBar,
            respectsBottomInset: respectsBottomInset,
            habitsState: habitsState
        )
    }

    // MARK: - The read

    /// One pass over the record. Called on appear, from the unreadable state's "Try again", and
    /// after the retake cover closes — never on a timer: nothing here ticks.
    private func reload() {
        let sessions = (try? modelContext.fetch(FetchDescriptor<SchemaV4.FocusSession>())) ?? []

        state = RedesignClarityResolver.resolve(
            isLedgerUnreadable: ConsequenceStore().isUnreadable,
            hasAnySession: !sessions.isEmpty
        )

        let calendar = Calendar.current
        let now = Date()
        let allTimeSeconds = sessions.reduce(0) { $0 + $1.durationSeconds }

        // This week, calendar-aligned (the week CONTAINING now, not a rolling seven days) — the
        // same window rule `LedgerNarrative.window(for: .week, containing:)` states for itself.
        // Bucketed by `endedAt`: a session is history when it ends.
        let week = calendar.dateInterval(of: .weekOfYear, for: now)
        let weekSessions = sessions.filter { week?.contains($0.endedAt) ?? false }
        let weekSeconds = weekSessions.reduce(0) { $0 + $1.durationSeconds }

        // Seven buckets, Sunday-first, matching `RedesignClarityMapping.bars`' own "SMTWTFS"
        // letters. `Calendar.weekday` is 1-based with 1 = Sunday, so the index is `weekday - 1`.
        var byWeekday = Array(repeating: 0, count: 7)
        for session in weekSessions {
            let index = calendar.component(.weekday, from: session.endedAt) - 1
            guard byWeekday.indices.contains(index) else { continue }
            byWeekday[index] += session.durationSeconds
        }

        let audit = AuditResultStore().load()
        let patternLine = PatternsEngine(sessions: sessions.map(Self.value(from:))).weekdayPatternCopy()
        let activeHabits = habitsService.activeHabits()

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
                unmarkedToday: habitsService.unmarkedTodayCount()
            )
        )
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
        guard let node = TabSeed.node(arguments: ProcessInfo.processInfo.arguments) else { return false }
        return TabSeed.tabIndex(for: node) == TabSeed.clarityTabIndex
        #else
        return false
        #endif
    }

    private func seedIfNeeded() {
        #if DEBUG
        guard !hasSeeded, let node = TabSeed.node(arguments: ProcessInfo.processInfo.arguments),
              TabSeed.tabIndex(for: node) == TabSeed.clarityTabIndex else { return }
        hasSeeded = true
        TabSeed.apply(to: modelContext, node: node)
        #endif
    }

    // MARK: - The model → the value type

    /// `PatternsEngine` consumes the value-type `FocusSession`; this is
    /// `LedgerNarrative.fetchSessions`' own mapping, kept here rather than reached for because
    /// that one is private to its own fetch.
    private static func value(from model: SchemaV4.FocusSession) -> FocusSession {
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
