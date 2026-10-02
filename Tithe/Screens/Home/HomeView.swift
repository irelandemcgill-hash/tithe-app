import SwiftUI
import SwiftData
import FamilyControls
import ManagedSettings

// MARK: - HomeView — the Home tab root (UI spec §8, Slice B Task B3)
//
// One rule above all others: THIS VIEW RENDERS EXACTLY WHAT
// `HomeStateResolver.resolve` ANSWERS. The resolver (Task B1, §8.21
// table-tested) is the single precedence authority; the body consumes its
// answer through ONE switch (`heroContent(for:)`, driven by the pure
// `heroKind(for:)` mapping pinned in `HomeViewTests`). There are no parallel
// condition chains deciding what Home shows — the Slice C anti-pattern ruling
// binds here.
//
// LAYOUT (§8.20, Acts I–III, transcribed from the comp's Home branch):
//   Act I   — the `homeHero` imagery slot (R9) with the current state's hero
//             INSIDE `EditorialImageView`'s `content:` closure, via the
//             `HomeHero` wrapper. Never a bare ZStack ground with copy as a
//             sibling: the closure is what routes copy through
//             `placedContent`'s band enforcement (imagery re-review
//             2026-08-12). Mounting this is why `ImagerySlot.homeHero`'s
//             `mounted` flag is now true — flag and call site are a
//             hand-maintained pair.
//   Act II  — solid espresso surface: carried standing (when a debt window is
//             open, §8.7), the reclaimed metric + member-set standard module
//             (§8.11/§8.13, monthly-standard lane), Where It Redirects
//             (§8.14–8.15), and the quiet unsettled standing line (locked CMO
//             Ruling A, kept from the dashboard — see the retirement notes).
//   Act III — reflective surface: the contextual upcoming session (§8.4).
//             Task B4 mounts the one Clarity insight (§8.16) above it; until
//             then the panel renders only when it has something true to hold.
//
// DASHBOARDVIEW RETIREMENT (this task). `DashboardView.swift` is deleted; this
// file is the tab-0 root. What MOVED here (flows Home still owes the member,
// not dashboard body): the Session Setup cover (R5's CTA destination), the
// dismissible active-session cover (founder ruling build 24), the terminal
// covers with the fitness-method receipt guard (audit 2026-07-31 Area 2), the
// `pendingLedgerRouteKey` hand-off from ReceiptView, the save-preset sheet +
// review-prompt gate on completion, the trial upsell modal, and the
// TITHE_DEMO_DATA narrative seeds (records through the same pure `compute`,
// never display strings). What RETIRED with the body (§22's scope guardrail —
// greeting/presence, quote card, stats row, Attention Ledger summary, weekly
// recap, method/shield/context modules, audit + habit cards, trial banner):
// none of it is "needed now", none of it "materially shows what attention
// produced" better than the comp's own modules do.
//
// EVERY INPUT'S SOURCE is documented at `makeInputs` — the ONE place live
// state becomes `HomeInputs`. The three engine-gated transfer inputs read
// from `TransferEngineGate` and NOWHERE else (B1's ruling, re-pinned through
// this wiring in `HomeViewTests`).

// MARK: - Pure wiring seams (assertable without a render pass)

/// Which hero Act I mounts for a resolver answer — 1:1 with `HomeState` by
/// construction, so "the view rendered a state the resolver didn't answer"
/// is a table row failing in `HomeViewTests`, not a render-pass hope.
enum HomeHeroKind: Equatable {
    case repair, outstanding, active, startingSoon, reclaimed, pending,
         settled, upcoming, idle, empty, unreadable
}

/// Value mirror of one `SchemaV4.FocusSchedule` row, so the next-occurrence
/// arithmetic stays pure (no SwiftData in the testable layer — the
/// `LedgerNarrative.compute` pattern).
struct HomeScheduleSlot: Equatable {
    let dayOfWeek: Int      // 1 = Sunday … 7 = Saturday (Calendar.weekday)
    let startTime: Date     // time-of-day carrier; components read at resolve
    let endTime: Date
    let isEnabled: Bool
    let appCount: Int?      // decoded selection's app-token count, or nil
    let redirectMethod: String?
    let redirectAmount: Double
}

/// The next relevant scheduled session, resolved to real wall-clock dates.
struct HomeUpcomingSession: Equatable {
    let start: Date
    let end: Date
    let appCount: Int?
    /// "$25" — present only when the slot redirects money to Future, because
    /// the card's stake caption names Future (§8.4; a Fitness slot's number
    /// is a goal, not a stake, and would render dollars over steps).
    let stake: String?
}

/// The metric card's renderables — nil when there is no history to state
/// (§8.18: no wall of zeros). The `standard` field passes through
/// `LedgerNarrative.monthlyStandard` UNTOUCHED: nil stays nil (§8.13/R7);
/// fabricating a stand-in here is the named mutant `HomeViewTests` kills.
struct HomeMetricModel: Equatable {
    let value: String
    let periodWord: String
    let comparison: String?
    let standard: LedgerNarrative.MonthlyStandard?
}

// MARK: - The view

/// Fix round 1 (review finding 1). Home's timeline: every minute, as before, plus at most ONE
/// extra entry at `rollAt` (the H2 hero's 120 s deadline, `RedesignHomeMapping
/// .reclaimedHeroDeadline`), so the hero rolls to the record at her 120 s rather than at the next
/// minute boundary (up to ~179 s). The minute cadence itself is unchanged. Entries are ascending:
/// `startDate` itself, then each minute boundary after it, with `rollAt` (when still ahead)
/// slotted in before the first minute boundary after it (and not repeated when it IS one).
///
/// Final review fix (2026-09-29): the first entry used to be the start of the CURRENT minute,
/// which is before `startDate`. `heroRollAt` is recomputed on each body evaluation, so after the
/// deadline the schedule rebuilds, and the first `context.date` was a past instant: the hero held
/// (or came back) for up to ~59 s past her 120 s. The first entry is now `startDate`, so the
/// timeline never draws a moment earlier than the one it was built at.
struct HomeTimelineSchedule: TimelineSchedule {
    let rollAt: Date?
    var calendar: Calendar = .current

    func entries(from startDate: Date, mode: TimelineScheduleMode) -> AnyIterator<Date> {
        let minuteStart = calendar.dateInterval(of: .minute, for: startDate)?.start ?? startDate
        var first: Date? = startDate
        var next = minuteStart.addingTimeInterval(60)
        var pending = rollAt.flatMap { $0 > startDate ? $0 : nil }
        return AnyIterator {
            if let now = first {
                first = nil
                return now
            }
            if let extra = pending, extra <= next {
                pending = nil
                if extra < next { return extra }
            }
            defer { next = next.addingTimeInterval(60) }
            return next
        }
    }
}

struct HomeView: View {

    @EnvironmentObject var onboardingState: OnboardingState
    @EnvironmentObject var authService: AuthService
    @EnvironmentObject var sessionService: SessionService
    @EnvironmentObject var focusAuthService: FocusAuthorizationService
    @EnvironmentObject var subscriptionService: SubscriptionService
    @EnvironmentObject var settlementService: SettlementService
    #if REDESIGN_ENABLED
    /// Must-fix 17: the consequence phase is the one signal that follows the record's append.
    @EnvironmentObject var consequenceService: ConsequenceService
    #else
    // Release: the shipped receipt's Done refreshes after the append; nothing to observe.
    #endif
    @EnvironmentObject var calendarService: CalendarService
    @ObservedObject var healthKit: HealthKitService

    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var homeScenePhase

    /// Lifetime stats source for the trial upsell's `TrialStats` only —
    /// nothing on the Home surface itself reads it (the stats row retired).
    @StateObject private var sessionStore = SessionStore()

    // Record-section state, recomputed per appear/foreground (the dashboard's
    // own cadence — never cached beyond the view's lifetime).
    @State private var ledgerNarrative: LedgerNarrative?
    @State private var ledgerUnreadable = false
    @State private var unsettledTotal: Double = 0
    @State private var unsettledCount: Int = 0
    @State private var upcoming: HomeUpcomingSession?
    @State private var storedDebt: FitnessDebt?

    // Session-flow presentation (moved from DashboardView at retirement).
    @State private var showingSetup = false
    /// Session cover suppressed by the member (build 24: the cover is
    /// dismissible; the session keeps running). Reset when the phase leaves
    /// `.active` so the next session presents normally.
    @State private var sessionCoverHidden = false
    /// Hunt #21 (2026-09-20). `sessionService.lastStartRefusal` does not change on a second
    /// identical refusal, so an `.onChange` keyed on it alone never re-fires for "tried again,
    /// refused again". This counter is bumped on every re-check (the value changing, and the
    /// setup cover closing) so each check is its own event to `refusalNoticeArm`, which is
    /// itself pure and does not depend on the count to decide what to draw.
    @State private var startRefusalCount = 0
    @State private var showSavePresetSheet = false
    @State private var presetNameInput = ""
    @State private var presetDurationMinutes = 25
    @State private var presetAppNames: [String] = []
    @State private var showLedgerFromReceipt = false
    @State private var showLedgerFromLine = false
    /// Set by a tap on the Day-10 alert card (Task 1) — the ONE tappable
    /// standing card (comp: only `showCarriedAlert` has an `onClick`).
    /// Obligation plan Task 2 wires this to `RedesignDebtSettleFlow` under the flag; Release
    /// attaches no destination, as before.
    @State private var isPresentingDebtSettle = false
    /// Obligation plan Task 2 (fix round 1, F1): the fulfill push, presented the same
    /// `isPresented` + separately-held-record way `isPresentingDebtSettle`/`storedDebt` already
    /// are — not `.navigationDestination(item:)`, which would require `ConsequenceRecord` to
    /// conform to `Hashable`, and money models are not touched even for a conformance (ruling).
    @State private var isPresentingFulfill = false
    /// The record `RedesignFulfillFlow` pushes for. Declared unconditionally (like
    /// `isPresentingDebtSettle`/`storedDebt` above) since `ConsequenceRecord` carries no redesign
    /// dependency; only the destination attached to it is flagged.
    @State private var fulfillRecord: ConsequenceRecord?
    @State private var showSchedule = false
    @State private var showClarityFromInsight = false
    @State private var showUpsellModal = false
    // Slice 5 — the obligation surface's working state and one-render notices.
    @State private var obligationRecords: [ConsequenceRecord] = []
    @State private var obligationNotice: String?
    /// Fix plan A Task 2, fix round 1 (ruling R-V); REDEFINED in the whole-plan fix wave
    /// (ruling W-1, 2026-09-16). Whether the notice currently in `obligationNotice` has been
    /// DRAWN — raised by the screens themselves through `RedesignHomeFlow.onNoticeShown`, lowered
    /// by `setObligationNotice(_:)` on every write and by `refresh()` when it retires one. It
    /// used to mean "has survived a `refresh()`", which counted refreshes rather than renders and
    /// let the fulfill pop's own refresh retire a notice nobody had seen.
    /// Declared unconditionally (a `@State` the Release build simply never reads, like this
    /// view's other cross-route state) so the flag site count stays at the arms that actually
    /// branch behaviour.
    @State private var obligationNoticeHasRendered = false
    /// Step 2 controller ruling (2026-09-29, on Task 4b). The two stored names the destination
    /// resolver reads, cached by `refresh()` (appear, scene active, after an obligation result),
    /// so the redesign surface, which `TimelineView` re-renders every minute, never reads the
    /// Keychain in its render path. Declared unconditionally like the state above; only the
    /// flagged arm of `refresh()` writes them.
    @State private var cachedLinkedDestinationLabel: String?
    @State private var cachedMemberDestinationName: String?
    @State private var lastCheckCapability: WitnessCapability?
    @State private var obligationWorking = false
    @AppStorage("tithe.upsell.dismissed") private var hasSeenUpsell = false

    #if REDESIGN_ENABLED
    // MARK: - Redesign surface (Part 2 plan 4, ruling H1)
    //
    // Under the flag this view keeps every piece of orchestration above and below (inputs,
    // refresh, the minute timeline, the covers, the destinations, the money-path obligation
    // actions) and renders the redesign Home surface in place of its own hero-and-record
    // surface. Nothing here decides anything about money: the redesign screens receive the
    // same closures the shipped heroes call, verbatim, and data built by
    // `RedesignHomeMapping` from the same accessors the shipped heroes read.

    /// The attestation-only habits register the tab shell already injects
    /// (`TitheApp.swift`, `.environmentObject(habitsService)`; `part2-entry-notes.md`), read for
    /// the active card's bound-habits cell. Nothing else on Home reads it.
    @EnvironmentObject var habitsService: HabitsService
    /// The recorded sessions' end stamps and lengths, refreshed with the record, for the
    /// outstanding state's reclaimed figure (ruling H8: joined to the session that ended at the
    /// record's trigger, or absent).
    @State private var redesignSessionStamps: [RedesignHomeMapping.SessionStamp] = []
    /// Step 2, Task 12. H11's insight line: Clarity's weekday pattern over the same recorded
    /// sessions (`PatternsEngine.weekdayPatternCopy`), read on the refresh cadence with them; nil
    /// when the engine has no line or the sessions cannot be read.
    @State private var redesignPatternLine: String?
    /// Step 2, Task 9 (her H4 ruling: ""View terms" opens the Schedule tab"). The shell's own
    /// selection, handed down by `TitheTabShell`; nil outside the shell (tests, previews).
    @Environment(\.titheSelectTab) private var selectTab

    @ViewBuilder
    private func redesignSurface(state: HomeState, now: Date) -> some View {
        let surface = obligationSurface(now: now)
        let mappedState = RedesignHomeMapping.state(state)
        let standing = RedesignHomeMapping.standing(Self.fitnessStanding(for: storedDebt, now: now))
        let actions = redesignActions(surface: surface)
        #if DEBUG
        if let node = HomeSeed.node(arguments: ProcessInfo.processInfo.arguments) {
            // Ruling H6: the fixture's values on the real route, the drawn bar in place of the
            // shell's, so the capture can be byte-identical to the fixture route.
            let fixture = HomeSeed.fixture(for: node)
            RedesignHomeFlow(state: mappedState, standing: standing, content: fixture.content, variants: fixture.variants,
                             dateLabel: fixture.dateLabel, habitsBound: fixture.habitsBound,
                             actions: actions, showsTabBar: true)
                .titheHidesShellTabBar()
        } else {
            // Step 2, Task 8: the `obLapsed` seed no longer takes a seed-mode shape of its own. Its
            // special case existed because the shell's bar covered `ObLapsedScreen`'s "View details";
            // H2b is now the standard screen's card, with no "View details", in the live shape.
            redesignLiveSurface(state: mappedState, standing: standing, surface: surface, actions: actions, now: now)
        }
        #else
        redesignLiveSurface(state: mappedState, standing: standing, surface: surface, actions: actions, now: now)
        #endif
    }

    private func redesignLiveSurface(state: RedesignHomeState, standing: RedesignFitnessStanding, surface: ObligationSurface,
                                     actions: RedesignHomeActions, now: Date, showsTabBar: Bool = false) -> some View {
        let metric = Self.metricModel(from: ledgerNarrative)
        let outstanding = obligationCard(surface)?.0
        let settledAmount: Double? = { if case .settledRecede(let r, _) = surface { return r.amountOrGoal } else { return nil } }()
        let pendingRecord: ConsequenceRecord? = { if case .pending(let r) = surface { return r } else { return nil } }()
        // Home gift card (plan 2026-09-21-home-gift-card, Task 1; STAGED, unlanded). The settled
        // card's record, read from the same case `settledAmount` reads, for its method alone.
        let settledMethod: TitheMethod? = { if case .settledRecede(let r, _) = surface { return r.method } else { return nil } }()
        // Task 4b (step 2 rulings, addendum 36; D6). The ONE destination string every
        // destination line on this surface states. The record's method comes from whichever case
        // the surface resolved (at most one is non-nil); with no record the method is nil and the
        // account name on record is used. The two stored names are the CACHED ones `refresh()`
        // reads (controller ruling, 2026-09-29): no store is read here, on a path the
        // `TimelineView` re-runs every minute (and once at the H2 hero's deadline). The resolver
        // itself is pure.
        let destination = DestinationNaming.destination(
            method: outstanding?.method ?? settledMethod ?? pendingRecord?.method,
            causeName: onboardingState.selectedCharity?.name,
            linkedAccountName: cachedLinkedDestinationLabel,
            memberName: cachedMemberDestinationName
        )
        // Step 2, Task 9 (H3's stake cell, P-101; Task 5 review). The stake is what ending THIS
        // session would move, so it names the member's CURRENT path's destination, never the
        // surfaced record's: a gift receding while a Future session runs must not name the cause.
        let stakeDestination = DestinationNaming.destination(
            method: onboardingState.selectedMethod,
            causeName: onboardingState.selectedCharity?.name,
            linkedAccountName: cachedLinkedDestinationLabel,
            memberName: cachedMemberDestinationName
        )
        let carried: String? = storedDebt.flatMap { debt in
            guard debt.isPastAlertThreshold(now: now), case .alert(let remaining, _) = Self.alertStanding(debt: debt) else { return nil }
            return remaining
        }
        let habitsBound = habitsService.isBound()
        // Obligation plan Task 2, site (vi): the Day-7 alert card's sub-line. This function only
        // ever compiles under REDESIGN_ENABLED (the enclosing `#if` at the top of the file), so
        // the nested flag below documents this one behavioral addition on its own, matching the
        // house one-flag-per-change convention (`RedesignHomeFlowPinTests
        // .test_homeViewFlagSitesEachCarryAReleaseBranch`); its `#else` never compiles either way.
        var carriedWindowLabel: String? = nil
        #if REDESIGN_ENABLED
        // Plan 6 final-review fix, item 4 (deferred minor, now fixed): this used the
        // `TimelineView`-driven `now` parameter, which free-runs a per-second tick
        // (`redesignSurface`'s own caller) and so drifts from the calendar-day boundary the
        // shipped Day-7 card (`:624`) and the debt-settle eyebrow both key off of `Date()`. A
        // member could see "carried 8 days" on the shipped card and "Carried 7 days" here for the
        // same debt, depending on exactly when in the second the tick landed relative to midnight.
        // `Date()` agrees with both shipped call sites.
        carriedWindowLabel = storedDebt.map { CopyBank.Home.carriedDaysLabel(Self.daysCarried($0, now: Date())) }
        #else
        #endif
        let sources = RedesignHomeMapping.Sources(
            reclaimedThisMonth: metric?.value,
            reclaimedComparison: metric?.comparison,
            activeEndTime: activeEndText,
            remainingSeconds: sessionService.remainingSeconds,
            appCount: activeAppCount,
            stake: futureStakeText,
            outstandingAmount: outstanding?.amountOrGoal,
            // U-12 (UX audit group 3). Future path only: a gift has no deadline in code (FD-129(c))
            // and Fitness is never a money obligation (`ObligationPolicy.state`), so neither passes
            // a value. H2 draws it again (founder, 2026-09-29, T addendum 40); the B4 sheet keeps
            // its own line (`RedesignFulfillFlow`). Past the window the label is nil (H2b).
            outstandingWindowLabel: outstanding.flatMap { record in
                record.method == .future
                    ? RedesignObligationMapping.daysLeftToMoveLabel(now: now, windowCloses: ObligationPolicy.windowCloses(for: record))
                    : nil
            },
            // Step 2, Task 8 (H2): the figure is the hero only while the most recent recorded
            // session ended within her 120 s (`RedesignHomeMapping.reclaimedHeroWindow`). `now` is
            // the timeline entry's date: minute boundaries plus one entry at the deadline
            // (`HomeTimelineSchedule`, fix round 1), so the record takes the hero's place at 120 s.
            outstandingReclaimedSeconds: outstanding.flatMap {
                RedesignHomeMapping.outstandingHeroSeconds(triggeredAt: $0.triggeredAt, sessions: redesignSessionStamps, now: now)
            },
            settledAmount: settledAmount,
            carriedRemaining: carried,
            carriedWindowLabel: carriedWindowLabel,
            boundHabitsLeft: habitsBound ? habitsService.unmarkedTodayCount() : nil,
            // Fix plan A Task 2 (gap-audit row A4). The SHIPPED predicate decides whether there
            // is a carried standing to state at all — `standingCards` returns [] once the debt
            // has escalated past the Day-7 threshold (the alert card takes over) or the gap is
            // zero — so the redesign card appears on exactly the days the Release card appears,
            // with the same delivered read (`healthKit.dayValue(for:)`, today's HealthKit value).
            // Primary metric only, as the Day-7 card already is: a compound debt's secondary
            // metric is a REPORTED gap, not something invented here.
            carriedProgress: Self.standingCards(
                debt: storedDebt,
                deliveredPrimary: storedDebt.map { healthKit.dayValue(for: $0.goalType) } ?? 0,
                deliveredSecondary: storedDebt?.secondaryGoalType.map { healthKit.dayValue(for: $0) } ?? 0,
                now: now
            ).isEmpty ? nil : storedDebt.map {
                RedesignHomeMapping.CarriedProgress(delivered: max(0, healthKit.dayValue(for: $0.goalType)),
                                                    target: $0.carriedDailyGap,
                                                    goalType: $0.goalType)
            },
            carriedDaysRemaining: storedDebt.map { Self.carriedDaysRemaining(endDate: $0.endDate, now: now) },
            // FD-D-B2-a (D-B2's sibling, ruled 2026-09-19). The cell states WHEN, never what it
            // costs: the slot's stored `redirectAmount` is not what ending the adopted session
            // charges — the member's standing amount is (FD-119; `ScheduleService.ingest` reads
            // no per-block terms). The card is two lines, "Upcoming" and the slot; its note is
            // deleted (step 2, Task 12).
            upcoming: upcoming.map {
                RedesignHomeMapping.Upcoming(start: $0.start, end: $0.end)
            },
            // Home gift card (same plan). The surface is ONE case, so at most one of these two is
            // non-nil: the outstanding or lapsed card's record, else the settled card's. The
            // mapping turns `.cause` into the gift's words (PROPOSED, not approved); Future and
            // no record draw Future's words as before.
            obligationMethod: outstanding?.method ?? settledMethod,
            destination: destination,
            stakeDestination: stakeDestination,
            // Step 2, Task 8 (P-108): last month's figure and name, from the same month narrative
            // the record figure reads; nil unless both months have data.
            recordComparison: ledgerNarrative.flatMap {
                RedesignHomeMapping.recordComparisonLine(focusSeconds: $0.focusSeconds,
                                                         focusSecondsDelta: $0.focusSecondsDelta, now: now)
            },
            // Step 2, Task 12 (her H11 ruling: "The figures are read from records and never entered
            // by hand"). The consequence records `refresh()` already loaded for the obligation
            // surface, read-only; each cell names its own record's destination through the one
            // resolver (the cached names, as `destination` above).
            redirectCells: RedesignHomeMapping.redirects(records: obligationRecords, now: now) { method in
                DestinationNaming.destination(
                    method: method,
                    causeName: onboardingState.selectedCharity?.name,
                    linkedAccountName: cachedLinkedDestinationLabel,
                    memberName: cachedMemberDestinationName
                )
            },
            insightLine: redesignPatternLine
        )
        var variants = RedesignHomeVariants()
        let minutes = Self.minutesToImminent(upcoming, now: now) ?? 0
        variants.soonHeroLine = RedesignHomeMapping.soonHeroLine(minutes: minutes)
        variants.soonSubLine = RedesignHomeMapping.soonSubLine(
            appCount: upcoming?.appCount,
            endTime: upcoming.map { $0.end.formatted(date: .omitted, time: .shortened).replacingOccurrences(of: "\u{202F}", with: " ") } ?? ""
        )
        variants.reclaimedHeroLine = RedesignHomeMapping.reclaimedHeroLine(durationSeconds: sessionService.lastSessionDurationSeconds)
        // D-1 (copy test, Task 3; FD-85, 2026-09-16). The real finish time, from the recorded
        // sessions this view already reads for ruling H8's outstanding figure: the most recent
        // `endedAt`, which on `.justReclaimed` is the session that just ended (`TitheApp` mirrors
        // the App Group's latest session into SwiftData on every terminal phase). No stamp — an
        // unreadable record, or a mirror that has not landed — leaves it nil and the screen draws
        // no line, rather than the fixture literal every member used to read.
        variants.reclaimedSubLine = RedesignHomeMapping.reclaimedSubLine(
            endedAt: redesignSessionStamps.map(\.endedAt).max()
        )
        // Step 2, Task 9: the "moved to Future, pending" widget is removed (her H5 ruling); it
        // was always nil here, since `.completed` is never an early exit.
        variants.pendingFigure = pendingRecord.map { LedgerNarrative.formatDollars($0.amountOrGoal) } ?? ""
        // P-104 (step 2 rulings): the destination is the resolver's, not the destination type's label.
        variants.pendingHeadline = RedesignHomeMapping.pendingHeadline(destination: destination)
        variants.pendingAttestedValue = RedesignHomeMapping.attestedValue(claimedAt: pendingRecord?.claimedAt, now: now) ?? ""
        // D4 (step 2, Task 10): H7 reads "On your word" until a match, from the surface's own bool.
        variants.settledIsAttested = RedesignHomeMapping.settledIsAttested(surface)
        // Obligation plan Task 2, site (v): the lapsed variant of `.actionOutstanding`. Same
        // nested-flag reasoning as site (vi) above — this function only compiles under
        // REDESIGN_ENABLED already.
        #if REDESIGN_ENABLED
        // Fix round 1 (review finding 2; controller ruling): H2b keys on the record's window having
        // passed, not on `ObligationSurface.lapsed`, which maintenance erases for Future records.
        variants.outstandingIsLapsed = RedesignHomeMapping.outstandingIsLapsed(record: outstanding, now: now)
        #else
        #endif
        return RedesignHomeFlow(
            state: state, standing: standing, content: RedesignHomeMapping.content(sources), variants: variants,
            dateLabel: RedesignHomeMapping.dateLabel(now: now),
            habitsBound: habitsBound, actions: actions, showsTabBar: showsTabBar,
            // Fix plan A Task 2 (row A3, ruling R-B). The notice `applyObligationResult` already
            // writes; before this it had exactly one renderer, inside the `#else` arm below, so
            // under the flag a withdrawn transfer or a failed check said nothing at all.
            notice: obligationNotice,
            // Fix wave (ruling W-1, 2026-09-16). The render half of the latch: whichever of the
            // six redesign captions draws the notice reports it here, and only then may
            // `refresh()` retire it. Without this hop the retirement counted refreshes, and the
            // fulfill pop's own refresh (`RedesignFulfillFlow.claim` dismisses BEFORE it calls
            // `onResult`) retired the notice before a member could read it.
            onNoticeShown: { obligationNoticeHasRendered = true }
        )
    }

    /// The shipped heroes' closures, verbatim (`heroContent(for:now:)` below), handed to the
    /// redesign screens. `completeTransfer` resolves the same record and the same unlinked fact
    /// the shipped outstanding hero resolves; `viewTerms` on the starting-soon variant reaches
    /// the schedule (the shipped soon hero has no terms surface; the upcoming card's own reach).
    private func redesignActions(surface: ObligationSurface) -> RedesignHomeActions {
        RedesignHomeActions(
            // Step 2, Task 7 (D3): H1's "Restore access" does what the full-screen gate's CTA does
            // (`TitheApp`'s `GateScreenTimeScreen` primaryAction, ruling R15): it opens Settings,
            // where a member who turned Screen Time access off turns it back on.
            restoreAccess: {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            },
            completeTransfer: {
                // Obligation plan Task 2, site (iv): the card opens `RedesignFulfillFlow` (which
                // claims via `settlementService.settle` itself) rather than settling directly from
                // Home. Step 2, Task 8b: as B4's sheet; this is the one Release writer. Same nested-flag reasoning as sites (v)/(vi): this whole
                // function only compiles under REDESIGN_ENABLED already.
                #if REDESIGN_ENABLED
                guard let (record, _, _) = obligationCard(surface) else { return }
                fulfillRecord = record
                isPresentingFulfill = true
                #else
                #endif
            },
            // H3 (a running session): the shield cover IS the terms, so "View terms" lifts it. H4
            // and the upcoming cell: step 2, Task 9, her H4 ruling, ""View terms" opens the
            // Schedule tab" through the shell's own selection (the pushed shipped month view only
            // outside the shell, where there is no tab to select).
            viewTerms: {
                if sessionService.phase.isRunningFocusSession {
                    sessionCoverHidden = false
                } else if let selectTab {
                    selectTab(.schedule)
                } else {
                    showSchedule = true
                }
            },
            // Step 2, Task 9 (her H3 ruling: ""End early" goes through the same cover the shield
            // uses"). The shield's "Unlock options" calls `requestUnlockOptions()`, whose
            // `.earlyExitUnlock` presents E1 (commitUnlock) in `TitheApp`'s one exit-chain cover;
            // H3 calls the same method, so E1 comes first here too ("Keep reclaiming" returns to
            // H3). It was `requestEarlyExit()`, which skipped E1 for E2. No `SessionService` change.
            endEarly: { sessionService.requestUnlockOptions() },
            startReclaiming: beginSetupFlow,
            settledDone: { if case .settledRecede(let record, _) = surface { dismissRecede(record) } },
            // Step 2, Task 10 (her H6 ruling): "Done" dismisses the screen; it no longer opens the
            // ledger, which stays reachable from Clarity.
            pendingDone: { if case .pending(let record) = surface { dismissPending(record) } },
            tryAgain: refresh,
            carriedAlertTap: { isPresentingDebtSettle = true }
        )
    }
    /// Fix round 1 (review finding 1): the one extra timeline entry, at the H2 hero's 120 s.
    private var heroRollAt: Date? {
        RedesignHomeMapping.reclaimedHeroDeadline(sessions: redesignSessionStamps, now: Date())
    }
    #else
    // Release: no redesign surface; the shipped surface below is the whole Home.
    /// No hero to roll in Release: the timeline is the minute alone.
    private var heroRollAt: Date? { nil }
    #endif

    /// Set by ReceiptView before returnToIdle; consumed in the phase onChange
    /// below so "Back to history" lands on Tithe History. The KEY STRING is
    /// the dashboard's, kept verbatim — it is a persisted UserDefaults key
    /// and renaming it would strand a flag written by an older build.
    static let pendingLedgerRouteKey = "dashboard.pendingLedgerRoute"

    /// Other tabs plan (2026-09-13), Task 2 (rulings T5 / R-a). Set by `RedesignClarityTab` when
    /// the member taps `clarEmpty`'s "Start reclaiming" — a CROSS-TAB start, because the setup
    /// flow lives here and nowhere else. Consumed on this view's next appear (below), once.
    /// Declared unconditionally, alongside its sibling above and for the same reason: it is a
    /// persisted UserDefaults key, and the `dashboard.` prefix is the family's, kept verbatim.
    static let pendingSetupIntentKey = "dashboard.pendingSetupIntent"

    // MARK: Wiring constants (judgment calls, named so they are findable)

    /// §8.4: surface an upcoming session "when it is sufficiently relevant".
    /// Relevance here = it starts within the next 24 hours; further out, the
    /// Schedule tab already owns it (§8.3's own argument).
    static let upcomingRelevanceWindow: TimeInterval = 24 * 60 * 60

    /// §8.4: "If the session is imminent, timing becomes more prominent."
    /// Imminent here = within the hour; the starting-soon hero takes over.
    static let imminentThresholdMinutes = 60

    // MARK: - Inputs (the ONE place live state becomes HomeInputs)

    /// Builds the resolver's inputs from explicit values. Static and pure so
    /// `HomeViewTests` can hold two things without a render pass: the
    /// source-of-truth mapping below, and the rule that the three
    /// engine-gated inputs come from `TransferEngineGate` and NOWHERE else.
    ///
    /// Source map (every input, its live source, read in `body`/`refresh`):
    ///   shieldFailure         ← !focusAuthService.isAuthorized (§8.21 rank 1;
    ///                           since step 2 D3 (2026-09-29) TitheApp's
    ///                           cover presents only on
    ///                           `ScreenTimeGate.showsFullScreenGate`, so a
    ///                           member who granted access and later turned
    ///                           it off sees this state, H1, on Home)
    ///   pendingTransferAction ← TransferEngineGate.pendingTransferAction
    ///                           (§8.8 — CONSTANT false until the self-
    ///                           transfer engine lands; absence, not
    ///                           fabrication)
    ///   sessionActive         ← sessionService.phase.isRunningFocusSession
    ///                           (§8.5; deliberately NOT `.isActive`, which is
    ///                           also true during a fitness consequence —
    ///                           audit P0-3's exact lesson)
    ///   startingSoonMinutes   ← minutesToImminent(upcoming) — derived from
    ///                           SwiftData FocusSchedule rows via
    ///                           `nextUpcoming` (§8.4 imminence)
    ///   justReclaimed         ← sessionService.phase == .completed (§8.21
    ///                           rank 5; the completion cover presents over
    ///                           it, so this state mostly backs that cover)
    ///   transferPending       ← TransferEngineGate.transferPending (§8.9)
    ///   transferSettled       ← TransferEngineGate.transferSettled (§8.10)
    ///   upcomingSession       ← nextUpcoming(...) presence (§8.21 rank 7)
    ///   fitnessStanding       ← FitnessDebtManager.loadStoredDebt(), carried
    ///                           once its window closes too — deletion at
    ///                           `endDate` was removed (Task 1) — through the
    ///                           Day-10 alert threshold, where it escalates to
    ///                           `.alert` (§8.7; a SECTION, not a page state —
    ///                           resolver ignores it by design)
    ///   ledgerUnreadable      ← ConsequenceStore().isUnreadable (§8.19)
    ///   noHistory             ← ledgerNarrative.reclaimed.isEmpty (§8.18 —
    ///                           the R4 hero's own emptiness rule; false
    ///                           while the narrative has not loaded, so a
    ///                           slow read never flashes the empty state)
    static func makeInputs(
        isShieldAuthorized: Bool,
        phase: SessionPhase,
        upcoming: HomeUpcomingSession?,
        debt: FitnessDebt?,
        ledgerUnreadable: Bool,
        reclaimedIsEmpty: Bool,
        obligation: ObligationSurface = .none,
        now: Date = Date()
    ) -> HomeInputs {
        HomeInputs(
            shieldFailure: !isShieldAuthorized,
            obligation: obligation,
            sessionActive: phase.isRunningFocusSession,
            startingSoonMinutes: minutesToImminent(upcoming, now: now),
            justReclaimed: phase == .completed,
            upcomingSession: upcoming.map { _ in .stub },
            fitnessStanding: Self.fitnessStanding(for: debt, now: now),
            ledgerUnreadable: ledgerUnreadable,
            noHistory: reclaimedIsEmpty
        )
    }

    /// A debt no longer stops being a standing once its 2-day earn-back window
    /// closes (Task 1 — `expireStaleFitnessDebtIfNeeded` stops deleting it at
    /// `endDate`); it stays `.carried` until the Day-10 escalation, then
    /// `.alert`. No debt at all is the only `.none`.
    static func fitnessStanding(for debt: FitnessDebt?, now: Date) -> FitnessStandingKind {
        guard let debt else { return .none }
        return debt.isPastAlertThreshold(now: now) ? .alert : .carried
    }

    // MARK: - State → layout (pure)

    /// The 1:1 state→hero mapping the body renders through. Pinned row-by-row
    /// in `HomeViewTests`; the named mutant (one arm answering a different
    /// component) dies there.
    ///
    /// `.upcoming` maps to its own kind, and the body renders it as the idle
    /// hero PLUS the Act III upcoming card — §8.4 reserves no permanent hero
    /// for a future session; the context surfaces below, the entry stays
    /// primary (§8.3).
    static func heroKind(for state: HomeState) -> HomeHeroKind {
        switch state {
        case .shieldFailure:     return .repair
        case .outstandingAction: return .outstanding
        case .active:            return .active
        case .startingSoon:      return .startingSoon
        case .reclaimed:         return .reclaimed
        case .transferPending:   return .pending
        case .transferSettled:   return .settled
        case .upcoming:          return .upcoming
        case .idle:              return .idle
        case .empty:             return .empty
        case .unreadable:        return .unreadable
        }
    }

    /// §8.18/§8.19: empty and unreadable are the two states with NO record
    /// section — an empty account gets one line and one action, an unreadable
    /// one gets the condition stated and nothing impersonating a ledger.
    /// Every operational state keeps the record (§8.19's own rule: an active
    /// session still renders while the record shows its trouble inline).
    static func showsRecord(for state: HomeState) -> Bool {
        switch state {
        case .empty, .unreadable: return false
        default:                  return true
        }
    }

    /// §8.16's mount gate (Task B4): the insight renders exactly where the
    /// record does. The insight is a record-derived conclusion, and the two
    /// record-less states are the two places a conclusion would be a
    /// fabrication — `.empty` has nothing to conclude from and `.unreadable`
    /// has nothing READABLE to conclude from (§2.3: behavioral conclusions
    /// are on the never-fabricate list). Delegating to `showsRecord` rather
    /// than re-listing states means B4 can never widen B3's page logic by
    /// drifting out of sync with it; `HomeInsightTests` pins the equality in
    /// both directions.
    ///
    /// (The comp's own `showRecord` also excludes the shield-failure state;
    /// B3 deliberately diverged there — §8.19's inline-trouble rule keeps
    /// the record during operational trouble — and the insight follows B3's
    /// gate, not the comp's, per the task's do-not-widen/do-not-fork rule.)
    static func showsInsight(for state: HomeState) -> Bool {
        showsRecord(for: state)
    }

    /// §8.18: the one-line count under the empty hero — `.empty` and only
    /// `.empty`. Extracted from the body (review closeout, Important-2) so
    /// the header's one-switch claim holds: every state→module gate is a
    /// pinned pure function, none is an inline condition the tests can't
    /// reach. Named mutant: the arm widened to include `.idle` (a count line
    /// fabricated for an account with history) dies in `HomeViewTests`.
    static func showsEmptyCountLine(for state: HomeState) -> Bool {
        state == .empty
    }

    /// §8.4's Act III gate: the contextual upcoming-session card renders for
    /// `.active` (comp: inside the reflective panel) and `.upcoming` — the
    /// two states with a next window worth contextualizing — and nowhere
    /// else. Extracted from `actThree` (review closeout, Important-2), same
    /// rationale as `showsEmptyCountLine`. Neither this gate nor
    /// `showsInsight` widens the other (B4's do-not-widen rule). Named
    /// mutant: an arm flipped (`.startingSoon` added, or `.upcoming`
    /// dropped) dies in `HomeViewTests`.
    static func showsUpcomingContext(for state: HomeState) -> Bool {
        state == .active || state == .upcoming
    }

    // MARK: - Record models (pure)

    /// Metric card model, or nil when there is no history (§8.18). The
    /// standard passes through UNTOUCHED — nil in, nil out (§8.13/R7).
    static func metricModel(from narrative: LedgerNarrative?) -> HomeMetricModel? {
        guard let narrative, !narrative.reclaimed.isEmpty else { return nil }
        return HomeMetricModel(
            value: metricAnchorText(narrative),
            periodWord: narrative.periodLabel.lowercased(),
            comparison: narrative.focusDeltaLine,
            standard: narrative.monthlyStandard
        )
    }

    /// The anchor figure in the app's duration idiom ("2h 30m" / "45m" /
    /// "0m"). Reads `focusSeconds`, NOT `Int(focusHours * 3600)` — the round
    /// trip through `Double` loses a second on most whole-minute totals
    /// (3,900 came back 3,899, so exactly 65 minutes rendered "1h 4m").
    ///
    /// MOVED from `DashboardView.heroAnchorText` at retirement; static so
    /// WHICH FIELD the metric reads stays assertable (`LedgerViewTests`).
    static func metricAnchorText(_ narrative: LedgerNarrative) -> String {
        LedgerNarrative.formatDuration(seconds: narrative.focusSeconds)
    }

    /// Destination cards from the lifetime unified accounting (§8.14: only
    /// paths the member has actually used — a zero is an unused path and
    /// renders NO card). Money cards carry the "all time" timeframe label so
    /// the window is named (§8.14); movement stays in its native unit through
    /// `LedgerNarrative.movementUnit` — never dollars, never summed across
    /// metrics. One Fitness card: the leading nonzero metric in the
    /// narrative's own stable order (a member who switched metrics has both
    /// accounted in the reclaimed line and the ledger; the card states one
    /// true figure rather than inventing a combined one).
    static func destinations(from reclaimed: LedgerNarrative.Reclaimed) -> [HomeDestination] {
        var out: [HomeDestination] = []
        if reclaimed.dollarsToFuture > 0 {
            out.append(HomeDestination(
                method: .future,
                value: LedgerNarrative.formatDollars(reclaimed.dollarsToFuture),
                unit: CopyBank.Home.destinationTimeframe
            ))
        }
        if let movement = reclaimed.movement.first(where: { $0.amount > 0 }) {
            out.append(HomeDestination(
                method: .wellbeing,
                value: Int(movement.amount).formatted(),
                unit: LedgerNarrative.movementUnit(goalType: movement.goalType)
            ))
        }
        if reclaimed.dollarsToCauses > 0 {
            out.append(HomeDestination(
                method: .cause,
                value: LedgerNarrative.formatDollars(reclaimed.dollarsToCauses),
                unit: CopyBank.Home.destinationTimeframe
            ))
        }
        return out
    }

    /// Carried standing cards from the stored debt (§8.7, ruling R2). One
    /// card per carried metric — a compound debt carries BOTH metrics, and
    /// showing only the primary understated what a member owes by half
    /// (the dashboard line's audited defect, not repeated here). Empty when
    /// there is no debt, the window has closed, or the gap is zero.
    ///
    /// `delivered` values are today's HealthKit reads for each metric
    /// (`dayValue(for:)` — the same source the earn-back flow polls), so the
    /// bar states delivered-against-owed, never a fabricated fraction.
    ///
    /// Stops rendering the detailed progress card once the debt escalates past
    /// the Day-10 threshold (Task 1) — NOT at `endDate` any more, since the
    /// debt is carried well past its 2-day window now. The alert card
    /// (`alertStanding`) takes over at that point; `recordSection` renders
    /// exactly one of the two, never both.
    static func standingCards(
        debt: FitnessDebt?,
        deliveredPrimary: Double,
        deliveredSecondary: Double,
        now: Date
    ) -> [HomeStanding] {
        guard let debt, !debt.isPastAlertThreshold(now: now) else { return [] }
        var cards: [HomeStanding] = []
        if debt.carriedDailyGap > 0 {
            cards.append(carriedStanding(
                goalType: debt.goalType, dailyGap: debt.carriedDailyGap,
                delivered: deliveredPrimary, endDate: debt.endDate, now: now
            ))
        }
        if let secondaryType = debt.secondaryGoalType,
           let secondaryGap = debt.secondaryCarriedDailyGap, secondaryGap > 0 {
            cards.append(carriedStanding(
                goalType: secondaryType, dailyGap: secondaryGap,
                delivered: deliveredSecondary, endDate: debt.endDate, now: now
            ))
        }
        return cards
    }

    private static func carriedStanding(
        goalType: FitnessGoalType,
        dailyGap: Double,
        delivered: Double,
        endDate: Date,
        now: Date
    ) -> HomeStanding {
        let daysLeft = carriedDaysRemaining(endDate: endDate, now: now)
        let progressText = String(
            format: CopyBank.Home.carriedProgressFormat,
            Int(max(0, delivered)).formatted(),
            LedgerNarrative.movementPhrase(goalType: goalType, amount: dailyGap)
        )
        let window = String(
            format: CopyBank.Home.carriedWindowFormat,
            "\(daysLeft)",
            daysLeft == 1 ? CopyBank.Home.windowDayNoun : CopyBank.Home.windowDaysNoun
        )
        return .carried(
            progressText: progressText,
            fraction: max(0, delivered) / dailyGap,
            window: window
        )
    }

    /// The dashboard line's own day arithmetic, moved with it: ceil keeps "1 day remaining" true
    /// through the closing day; the policy constant caps a window that started mid-day from
    /// reading a day long.
    ///
    /// Fix plan A Task 2 (row A4): EXTRACTED verbatim from `carriedStanding` above, which now
    /// calls it, so the redesign surface reads the same arithmetic rather than a second copy of
    /// it. Pure, behaviour-identical, and Release-identical — `carriedStanding` computed exactly
    /// this expression inline before the extraction.
    static func carriedDaysRemaining(endDate: Date, now: Date) -> Int {
        min(FitnessDebt.carryForwardDays, max(1, Int(ceil(endDate.timeIntervalSince(now) / 86_400))))
    }

    /// The Day-10 alert card (Task 1, spec §3 L-tier obDayTen). One card, the
    /// primary metric only — the comp's `showCarriedAlert` renders a single
    /// `carriedRemaining` figure, not a per-metric list like `.carried`.
    static func alertStanding(debt: FitnessDebt) -> HomeStanding {
        .alert(
            remainingText: LedgerNarrative.movementPhrase(
                goalType: debt.goalType, amount: debt.remainingDeficit
            ),
            window: CopyBank.Home.carriedDaysLabel(Self.daysCarried(debt, now: Date()))
        )
    }

    /// Whole days since the debt started — grows without bound once a debt is
    /// no longer deleted at `endDate` (Task 1), unlike `carriedStanding`'s
    /// `daysLeft`, which counts down and caps at `carryForwardDays`.
    static func daysCarried(_ debt: FitnessDebt, now: Date) -> Int {
        max(0, Calendar.current.dateComponents([.day], from: debt.startDate, to: now).day ?? 0)
    }

    /// The quiet unsettled standing line, or nil when there is nothing to
    /// say (§8.6: silence is enough; no permanent reassurance widget). Locked
    /// CMO copy and Ruling A behavior, moved verbatim from the dashboard.
    /// When the ledger is unreadable it states THAT — "$0 unsettled" and
    /// "we can't read it" are different facts (§8.6), and this line is how an
    /// operational state (say, an active session) still shows the record's
    /// trouble inline (§8.19).
    static func unsettledLine(total: Double, count: Int, unreadable: Bool) -> String? {
        if unreadable { return CopyBank.Ledger.unreadable }
        guard total > 0 else { return nil }
        let amount = LedgerNarrative.formatDollars(total)
        if count > 1 {
            return String(format: CopyBank.Home.unsettledAcrossFormat, amount, "\(count)")
        }
        return String(format: CopyBank.Home.unsettledFormat, amount)
    }

    // MARK: - Upcoming-session resolution (pure)

    /// The next enabled schedule occurrence within the relevance window, or
    /// nil. Weekly schedules only carry a weekday + times of day; this
    /// resolves the nearest real date on/after `now`.
    static func nextUpcoming(
        slots: [HomeScheduleSlot],
        now: Date,
        calendar: Calendar = .current
    ) -> HomeUpcomingSession? {
        let candidates = slots.filter(\.isEnabled).compactMap { slot in
            resolveOccurrence(of: slot, onOrAfter: now, calendar: calendar)
        }
        guard let next = candidates.min(by: { $0.start < $1.start }),
              next.start.timeIntervalSince(now) <= upcomingRelevanceWindow
        else { return nil }
        return next
    }

    private static func resolveOccurrence(
        of slot: HomeScheduleSlot,
        onOrAfter now: Date,
        calendar: Calendar
    ) -> HomeUpcomingSession? {
        let startParts = calendar.dateComponents([.hour, .minute], from: slot.startTime)
        let endParts = calendar.dateComponents([.hour, .minute], from: slot.endTime)
        for dayOffset in 0...7 {
            guard
                let day = calendar.date(byAdding: .day, value: dayOffset,
                                        to: calendar.startOfDay(for: now)),
                calendar.component(.weekday, from: day) == slot.dayOfWeek,
                let start = calendar.date(bySettingHour: startParts.hour ?? 0,
                                          minute: startParts.minute ?? 0,
                                          second: 0, of: day),
                let end = calendar.date(bySettingHour: endParts.hour ?? 0,
                                        minute: endParts.minute ?? 0,
                                        second: 0, of: day)
            else { continue }
            guard start >= now else { continue }   // already begun today → next week
            let stake: String? =
                (slot.redirectMethod == TitheMethod.future.rawValue && slot.redirectAmount > 0)
                ? LedgerNarrative.formatDollars(slot.redirectAmount)
                : nil
            return HomeUpcomingSession(
                start: start, end: end, appCount: slot.appCount, stake: stake
            )
        }
        return nil
    }

    /// Minutes until an imminent upcoming session, or nil when none is
    /// within `imminentThresholdMinutes` (§8.4's prominence rule).
    static func minutesToImminent(_ upcoming: HomeUpcomingSession?, now: Date) -> Int? {
        guard let upcoming else { return nil }
        let minutes = Int(upcoming.start.timeIntervalSince(now) / 60)
        return minutes <= imminentThresholdMinutes ? max(0, minutes) : nil
    }

    /// "Today" / "Tomorrow" / the weekday name — relative-day words from the
    /// bank, weekday names from the calendar (data, not copy).
    static func upcomingWhenLine(
        for start: Date, now: Date, calendar: Calendar = .current
    ) -> String {
        if calendar.isDate(start, inSameDayAs: now) { return CopyBank.Home.upcomingToday }
        if let tomorrow = calendar.date(byAdding: .day, value: 1, to: now),
           calendar.isDate(start, inSameDayAs: tomorrow) {
            return CopyBank.Home.upcomingTomorrow
        }
        return start.formatted(.dateTime.weekday(.wide))
    }

    /// "8:00 – 11:00 AM" — the locale's own interval rendering.
    static func upcomingTimeLine(start: Date, end: Date) -> String {
        (start..<end).formatted(date: .omitted, time: .shortened)
    }

    /// Value mirror of a SwiftData schedule row. App count decodes the same
    /// persisted `FamilyActivitySelection` the schedule flow wrote
    /// (`ScheduleOverviewRow`'s pattern); a slot with nothing countable
    /// carries nil and the terms tile is absent, never "0 apps".
    static func slot(from schedule: SchemaV4.FocusSchedule) -> HomeScheduleSlot {
        let appCount: Int? = schedule.appSelectionData
            .flatMap { try? JSONDecoder().decode(FamilyActivitySelection.self, from: $0) }
            .map(\.applicationTokens.count)
            .flatMap { $0 > 0 ? $0 : nil }
        return HomeScheduleSlot(
            dayOfWeek: schedule.dayOfWeek,
            startTime: schedule.startTime,
            endTime: schedule.endTime,
            isEnabled: schedule.isEnabled,
            appCount: appCount,
            redirectMethod: schedule.redirectMethod,
            redirectAmount: schedule.redirectAmount
        )
    }

    // MARK: - Body

    var body: some View {
        homeSurface
            .onAppear {
                #if DEBUG
                // Fix wave (ruling W-1, 2026-09-16). The LIVE-route capture seam for the
                // obligation notice, and nothing else. `-titheSeedHomeNotice` already gave the
                // caption a FIXTURE photograph (`HomeSeed.notice(arguments:)`, Task 2's ruling
                // R-AB); row A3's defect is about the LIVE route, so the live route needs its own
                // walk — and the money path may not be driven to get one.
                //
                // It stands BEFORE `refresh()` on purpose, because the ORDER is the defect.
                // `RedesignFulfillFlow.claim` calls `dismiss()` and then `onResult`, so
                // `applyObligationResult` writes the notice and refreshes while the destination
                // is being popped, and the pop then re-fires this very `.onAppear` — a second
                // refresh before any screen has drawn the notice. Write-then-refresh here,
                // followed by the appear's own `refresh()` below, reproduces exactly that
                // sequence through the SAME setter and the SAME function the settle path uses.
                // (Measured: on a pop SwiftUI runs this `.onAppear` BEFORE the popped
                // destination's `.onDisappear`, so a seam hung off the destination could not
                // reproduce the order — the first attempt did that and both latches kept the
                // caption, which is how the placement was settled.)
                //
                // It writes the shipped `CopyBank.Obligation.withdrawnNotice` STRING and nothing
                // else: no `SettleResult`, no `ConsequenceRecord`, no settlement, no money
                // movement of any kind.
                if let seeded = HomeSeed.notice(arguments: ProcessInfo.processInfo.arguments) {
                    setObligationNotice(seeded)
                    refresh()
                }
                #endif
                refresh()
                #if REDESIGN_ENABLED
                // Other tabs plan, Task 2 (rulings T5 / R-a): the Clarity tab's "Start
                // reclaiming" left an intent and moved the shell here. Spend it once — the key is
                // removed BEFORE the flow opens, so a cover the member dismisses does not reopen
                // on the next appear — and only from idle: a member who started or finished a
                // session between the tap and this appear is not dropped into setup over the top
                // of what they already have running.
                if UserDefaults.standard.bool(forKey: Self.pendingSetupIntentKey) {
                    UserDefaults.standard.removeObject(forKey: Self.pendingSetupIntentKey)
                    if case .idle = sessionService.phase { beginSetupFlow() }
                }
                #else
                #endif
                #if DEBUG
                // Session-screen verification hand-off (was the dashboard's).
                if ProcessInfo.processInfo.environment["TITHE_SESSION_PHASE"] == "setup" {
                    showingSetup = true
                }
                // Plan 4 (ruling H6): capture the active Home surface itself, under the cover
                // the member can dismiss.
                if HomeSeed.coverHidden(arguments: ProcessInfo.processInfo.arguments) {
                    sessionCoverHidden = true
                }
                #endif
            }
            .onChange(of: homeScenePhase) { _, newPhase in
                // Returning from Safari (charity settle) or any background →
                // active cycle refreshes the record so it reflects the world.
                if newPhase == .active { refresh() }
            }
            .onChange(of: sessionService.fitnessDebtRevision) { _, _ in
                // R10 fix round, issue 4: the delivery detector's close lands
                // asynchronously, after the .onAppear / scenePhase refresh above
                // has already run. Without this, a settled or lapsed debt stayed
                // on screen for the rest of the same foreground.
                refresh()
            }
            .onChange(of: sessionService.phase) { oldPhase, newPhase in
                handlePhaseChange(from: oldPhase, to: newPhase)
            }
            // Fix plan A Task 2 (gap-audit row A7; ruling R-F). `SessionService` has recorded
            // WHY a start was refused since Slice 5 (`SessionService.lastStartRefusal`) and
            // nothing read it, so a refused start was refused in silence and
            // `CopyBank.Obligation.refusalNotice` had no call site at all.
            //
            // Only `.obligationOutstanding` is stated. `.lifecycleInProgress` means a session
            // lifecycle is already running — the member is looking at that session, not at
            // Home — and the bank carries no string for it; writing "Your Tithe is due" there
            // would be Home stating something untrue. Reported as a P-item, not papered over.
            //
            // MOVED UNDER THE FLAG in the whole-plan fix wave (ruling W-2, 2026-09-16). Round 0
            // put this observer outside every `#if`, reading Slice 5's contract as covering both
            // routes. The final review found what that costs on Release: the shipped route has
            // no retirement for `obligationNotice` at all (the `#else` arm's inline `Text` in
            // `homeSurface` says it clears on the next refresh and nothing does), so a Release
            // member who was refused once would carry that sentence on Home until the process
            // died — including after the record it names was settled somewhere else, where the
            // line is simply false. Release therefore keeps the silence it shipped with, which
            // is the founder's call to change; the flag route keeps the notice, under the render
            // latch in `refresh()`. The `#if` wraps the MODIFIER, not its body (plan 5's final
            // review, Minor 5: a condition inside the closure still compiles an `.onChange` into
            // Release), and carries a bare `#else` like every other site in this file.
            //
            // Hunt #21 (2026-09-20). `lastStartRefusal` does not CHANGE on a second identical
            // refusal, so this `.onChange` alone never re-fired for "tried again, refused again"
            // — a member's second attempt was met with silence. `SessionService.swift` is
            // hard-gated and is not edited; the fix is entirely on this side, re-checking the
            // same value at the moment a second attempt just happened. Every attempt inside the
            // setup cover ends by dismissing it (`RedesignSetupFlow.commitAction`,
            // `SetupFlowView.commitAndStartSession`), refused or not, so `showingSetup` closing is
            // that moment — the hunt's own recommended fix, needing no `SessionService` change.
            // Fix round 1, C2 (2026-09-20). `lastStartRefusal` clears only on a SUCCESSFUL start
            // — never when the named obligation settles some other way (the Ledger, Settings, a
            // direct charity gift). Without a live check, refused → settle → open setup → Close
            // would draw "Your Tithe is due." over a ledger that is no longer outstanding. Both
            // call sites below now also ask `Self.obligationOutstandingNow()` — the exact query
            // `ScheduleService.ingest` runs (`ObligationPolicy.gatesNextSession`, digest-pinned,
            // called never edited) — so the notice states only what is true right now.
            #if REDESIGN_ENABLED
            .onChange(of: sessionService.lastStartRefusal) { previous, refusal in
                startRefusalCount += 1
                if let notice = Self.refusalNoticeArm(previous: previous, refusal: refusal, count: startRefusalCount,
                                                       obligationOutstandingNow: Self.obligationOutstandingNow()) {
                    setObligationNotice(notice)
                }
            }
            .onChange(of: showingSetup) { _, isShowing in
                guard !isShowing else { return }
                startRefusalCount += 1
                if let notice = Self.refusalNoticeArm(previous: sessionService.lastStartRefusal,
                                                       refusal: sessionService.lastStartRefusal,
                                                       count: startRefusalCount,
                                                       obligationOutstandingNow: Self.obligationOutstandingNow()) {
                    setObligationNotice(notice)
                }
            }
            // Hunt #13 (2026-09-20). A scheduled block's own adoption attempt
            // (`ScheduleService.ingest`) runs with no setup cover and often no Home in the view
            // hierarchy at all (a background refresh, or a cold launch before Home appears), so
            // neither `.onChange` above ever sees it. `ScheduleService` writes
            // `AppGroup.Keys.lastAdoptionRefusalAt` only when it independently confirmed the
            // outstanding-Tithe reason (see its own doc comment); foregrounding is the honest
            // re-check point.
            //
            // Fix round 1, C3 (2026-09-20). The breadcrumb has no expiry of its own and
            // `ScheduleService` cannot know whether the obligation it named later settled some
            // other way — the same staleness class C2 closed for the setup-cover path. Two
            // guards, both live at the moment of drawing, never cached: `Self.obligationOutstandingNow()`
            // (C2's exact rule) and `Self.adoptionRefusalIsRecent(recordedAt:now:)` (a breadcrumb
            // older than 24h answers for nothing trustworthy any more). WHO clears the breadcrumb
            // and WHEN: unconditionally, right after this first read, whether or not either guard
            // passes — consume-and-clear, so a settled or stale breadcrumb is discarded silently
            // rather than re-asked on every later foreground.
            .onChange(of: homeScenePhase) { _, newPhase in
                guard newPhase == .active,
                      let recordedAt = (AppGroup.defaults.object(forKey: AppGroup.Keys.lastAdoptionRefusalAt) as? Double)
                          .map(Date.init(timeIntervalSince1970:))
                else { return }
                AppGroup.defaults.removeObject(forKey: AppGroup.Keys.lastAdoptionRefusalAt)
                if Self.adoptionRefusalIsRecent(recordedAt: recordedAt, now: Date()), Self.obligationOutstandingNow() {
                    setObligationNotice(CopyBank.Obligation.refusalNotice)
                }
            }
            #else
            #endif
            #if REDESIGN_ENABLED
            .onChange(of: consequenceService.consequencePhase) { _, newPhase in
                if RedesignTerminalFlow.refreshesHome(consequencePhase: newPhase) { refresh() }
            }
            // Step 3, B3 fix round (controller rulings): a result E4 or E5 reached with the rail
            // is stated here through the SAME path B4's results reach, `applyObligationResult`
            // (the link instruction on `.needsRelink`, the capability on `.pendingWitness`, the
            // check-failed notice on a gift that did not open).
            // B3 fix re-review: the DELIVERED value, applied once (the relay stores nothing).
            .titheReceivesConsequenceResults { result in applyObligationResult(result) }
            #else
            #endif
            .task { evaluateUpsell() }
            .onChange(of: subscriptionService.isInTrial) { _, inTrial in
                // Fallback: if .task fired before setup() completed, trigger
                // the upsell once isInTrial updates (dashboard's own note).
                if inTrial { evaluateUpsell() }
            }
            // T11 (2026-09-30): presented content does not inherit the root's text-size cap, so
            // each cover and sheet applies `titheTypeCeiling()` to its own content.
            .fullScreenCover(isPresented: $showingSetup) { setupCover.titheTypeCeiling() }
            .fullScreenCover(isPresented: activeCoverBinding) { activeCover.titheTypeCeiling() }
            .fullScreenCover(isPresented: terminalCoverBinding) { terminalCover.titheTypeCeiling() }
            .fullScreenCover(isPresented: $showUpsellModal) { upsellCover.titheTypeCeiling() }
            .sheet(isPresented: $showSavePresetSheet) { savePresetSheet.titheTypeCeiling() }
            // Obligation plan Task 2, site (i): both ledger destinations render the redesign push
            // under the flag; Release keeps the shipped `LedgerView()` at both, unchanged.
            //
            // Plan 6 final-review fix (item 6): `RedesignLedgerFlow` now reads the store once in
            // its own `init` rather than in `.onAppear`, so `destinationName`/`charityName` (its
            // `onboardingState`-derived values) are resolved here, where `onboardingState` is
            // already available, and passed in as plain parameters.
            #if REDESIGN_ENABLED
            // Step 3, Task 16: B7 reads its own records and the stored names once, when created, and
            // resolves every destination through `DestinationNaming.destination`.
            .navigationDestination(isPresented: $showLedgerFromReceipt) { RedesignLedgerFlow() }
            .navigationDestination(isPresented: $showLedgerFromLine) { RedesignLedgerFlow() }
            #else
            .navigationDestination(isPresented: $showLedgerFromReceipt) { LedgerView() }
            .navigationDestination(isPresented: $showLedgerFromLine) { LedgerView() }
            #endif
            // Obligation plan Task 2, site (ii): the fulfill destination. Release has none for
            // `isPresentingFulfill` — the shipped card still settles directly via
            // `obligationPrimaryAction`, unchanged.
            //
            // Step 2, Task 8b (the founder's B4 ruling, 2026-09-29): a SHEET, not a push. "Large
            // detent only. Espresso surface #2E1F13 with a 28pt top radius, matching G2e ... The
            // pill opens B4 as a sheet. The sheet never opens by itself." The card's pill is the
            // one Release writer of `isPresentingFulfill` (`redesignActions.completeTransfer`); the
            // DEBUG capture seed in `refresh()` is the other (pinned). `RedesignFulfillFlow`'s
            // `dismiss()` after a result closes the sheet, and the swipe-down closes it with nothing
            // claimed.
            #if REDESIGN_ENABLED
            .sheet(isPresented: $isPresentingFulfill) {
                if let fulfillRecord {
                    RedesignFulfillFlow(record: fulfillRecord, onResult: applySheetResult)
                        .presentationDetents([.large])
                        .presentationBackground(TitheDark.tile)
                        .presentationCornerRadius(TitheDark.sheetTopRadius)
                        .presentationDragIndicator(.visible)
                        .titheTypeCeiling()
                }
            }
            #else
            #endif
            // Obligation plan Task 2, site (iii): the Day-7/10 alert card's destination
            // (`obDebtSettle`). Release: nothing, as today.
            #if REDESIGN_ENABLED
            .navigationDestination(isPresented: $isPresentingDebtSettle) {
                if let storedDebt { RedesignDebtSettleFlow(debt: storedDebt) }
            }
            #else
            #endif
            .navigationDestination(isPresented: $showSchedule) {
                // Contextual entry per R11 — the Schedule tab stays the
                // owner; this is the upcoming card's "View schedule" reach.
                ScheduleMonthView()
            }
            .navigationDestination(isPresented: $showClarityFromInsight) {
                // §8.16: the insight's tap routes to Clarity — same R11
                // contextual-entry idiom as the schedule reach above.
                ClarityHomeView()
            }
    }

    private var homeSurface: some View {
        GeometryReader { geo in
            // .everyMinute so the starting-soon countdown and the imminence
            // boundary stay honest while the screen is up — the resolver
            // re-answers with a fresh `now` once a minute, not per frame.
            // Fix round 1: plus one entry at the H2 hero's 120 s deadline (`HomeTimelineSchedule`).
            TimelineView(HomeTimelineSchedule(rollAt: heroRollAt)) { context in
                let now = context.date
                let inputs = Self.makeInputs(
                    isShieldAuthorized: focusAuthService.isAuthorized,
                    phase: sessionService.phase,
                    upcoming: upcoming,
                    debt: storedDebt,
                    ledgerUnreadable: ledgerUnreadable,
                    reclaimedIsEmpty: ledgerNarrative.map(\.reclaimed.isEmpty) ?? false,
                    obligation: obligationSurface(now: now),
                    now: now
                )
                let state = HomeStateResolver.resolve(inputs)

                #if REDESIGN_ENABLED
                redesignSurface(state: state, now: now)
                #else
                ZStack {
                    // The comp's Home ground — espresso in BOTH modes (the
                    // photo-surface rule EditorialImageView documents; R8
                    // darkened the comp's #241A16 at the imagery lane).
                    FocusHomePalette.espresso800.ignoresSafeArea()

                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 0) {
                            // ACT I — the slot, hero content INSIDE the
                            // content closure (band-enforced; forward-note).
                            //
                            // DIVERGENCE (recorded, not an omission): the
                            // comp ("Tithe Tabs.dc.html", the `homeDate` top
                            // bar row over the photo) is deliberately not
                            // built. A date row at the photo's top edge sits
                            // outside `placedContent`'s legibility band —
                            // that open question is task #50; build it there
                            // or not at all, never as a bare sibling here.
                            HomeHero {
                                heroContent(for: Self.heroKind(for: state), now: now)
                                    .padding(.horizontal, 26)
                                    .padding(.bottom, 30)
                            }
                            .frame(height: max(geo.size.height * 0.92, 560))

                            if let notice = obligationNotice {
                                // One-render notice (Slice 5): withdrawn /
                                // check-failed / start-refusal. Cleared on
                                // the next refresh, never a modal.
                                Text(notice)
                                    .font(HomeType.captionSmall)
                                    .foregroundStyle(HomeOnPhoto.inkNote)
                                    .padding(.horizontal, 26)
                                    .padding(.top, 18)
                                    .accessibilityLabel(notice)
                            }

                            if Self.showsEmptyCountLine(for: state) {
                                // §8.18: one line below the hero, nothing else.
                                HomeEmptyCountLine()
                                    .padding(.horizontal, 26)
                                    .padding(.top, 40)
                            }

                            if Self.showsRecord(for: state) {
                                recordSection(now: now)
                            }

                            actThree(for: state, now: now)
                        }
                        .padding(.bottom, 44)
                    }
                    .ignoresSafeArea(edges: .top)
                }
                #endif
            }
        }
    }

    // MARK: - Act I hero (the one switch — renders heroKind's answer)

    @ViewBuilder
    private func heroContent(for kind: HomeHeroKind, now: Date) -> some View {
        switch kind {
        case .repair:
            // §8.22 Repair. Headline/body reuse the ScreenTimeFailure buckets
            // (one copy source for the four failure shapes — the FC lane's);
            // only the CTA is Home's own. With no recorded failure the
            // generic bucket states the condition without inventing a cause.
            let failure = focusAuthService.lastFailure ?? .generic
            HomeRepairHero(
                headline: CopyBank.ScreenTimeFailure.headline(for: failure),
                bodyText: CopyBank.ScreenTimeFailure.body(for: failure),
                restoreAccess: { Task { await focusAuthService.requestAuthorization() } }
            )

        case .outstanding:
            // §8.8, live (Slice 5): the record is the payload — never the
            // configured stake, never the last session's duration.
            let surface = obligationSurface(now: now)
            if let (record, lapsed, others) = obligationCard(surface) {
                let unlinked = record.method == .future && !settlementService.hasLinkedDestination
                HomeOutstandingHero(
                    reclaimedValue: nil,
                    stake: String(format: "$%.0f", record.amountOrGoal),
                    note: obligationNote(record: record, lapsed: lapsed, unlinked: unlinked, others: others),
                    ctaTitle: unlinked ? CopyBank.Obligation.linkCTA
                             : record.method == .cause ? CopyBank.Obligation.giveCTA
                             : CopyBank.Obligation.claimCTA,
                    completeTransfer: { obligationPrimaryAction(record: record, unlinked: unlinked) }
                )
                .opacity(obligationWorking ? 0.5 : 1)
                .disabled(obligationWorking
                          || (record.method == .future && !unlinked && settlementService.hasRecentBilledCheck(record)))
            }

        case .active:
            HomeActiveHero(
                headline: String(
                    format: CopyBank.Home.activeHeadlineFormat,
                    activeEndText ?? LedgerNarrative.formatDuration(
                        seconds: max(0, sessionService.remainingSeconds))
                ),
                remainingText: LedgerNarrative.formatDuration(
                    seconds: max(0, sessionService.remainingSeconds)),
                appCount: activeAppCount,
                stake: futureStakeText,
                viewTerms: { sessionCoverHidden = false },   // the cover IS the terms surface
                endEarly: { sessionService.requestEarlyExit() }
            )

        case .startingSoon:
            let minutes = Self.minutesToImminent(upcoming, now: now) ?? 0
            HomeStartingSoonHero(
                sessionName: upcoming.map { Self.upcomingTimeLine(start: $0.start, end: $0.end) } ?? "",
                countdownText: LedgerNarrative.formatDuration(seconds: minutes * 60),
                appCount: upcoming?.appCount,
                stake: upcoming?.stake,
                startNow: beginSetupFlow   // one door into a session (build 26)
            )

        case .reclaimed:
            HomeReclaimedHero(
                value: LedgerNarrative.formatDuration(
                    seconds: sessionService.lastSessionDurationSeconds),
                line: nil,   // no witness-line generator exists; absence over fabrication
                done: { sessionService.returnToIdle() },
                protectMore: beginSetupFlow
            )

        case .pending:
            // §8.9, live (Slice 5). The capability line renders only for the
            // render that follows a check — never from anything stored.
            if case .pending(let record) = obligationSurface(now: now) {
                let capability = lastCheckCapability.flatMap { $0 == .available ? nil : $0 }
                HomeStatusHero(
                    amount: String(format: "$%.0f", record.amountOrGoal),
                    note: capability.map(CopyBank.Obligation.capabilityLine) ?? CopyBank.Obligation.watchingLine,
                    secondaryTitle: capability != nil ? CopyBank.Obligation.attestCTA : nil,
                    secondaryAction: { obligationAttest(record: record) },
                    viewDetails: { showLedgerFromLine = true }
                )
                .opacity(obligationWorking ? 0.5 : 1)
                .disabled(obligationWorking)
            }

        case .settled:
            // §8.10, live (Slice 5): recedes after a day, or on Done.
            if case .settledRecede(let record, let attested) = obligationSurface(now: now) {
                HomeSettledHero(
                    amount: String(format: "$%.0f", record.amountOrGoal),
                    caption: attested ? CopyBank.Obligation.attestedCaption
                            : CopyBank.Obligation.reachedCaption(destination: onboardingState.destinationType.label),
                    done: { dismissRecede(record) }
                )
            }

        case .upcoming:
            // §8.4: no permanent hero for a future session — the default
            // entry stays primary; the context renders in Act III below.
            HomeIdleHero(setTerms: beginSetupFlow)

        case .idle:
            HomeIdleHero(setTerms: beginSetupFlow)

        case .empty:
            HomeEmptyHero(setTerms: beginSetupFlow)

        case .unreadable:
            HomeUnreadableHero(tryAgain: refresh)
        }
    }

    // MARK: - Act II record section

    @ViewBuilder
    private func recordSection(now: Date) -> some View {
        let cards = Self.standingCards(
            debt: storedDebt,
            deliveredPrimary: storedDebt.map { healthKit.dayValue(for: $0.goalType) } ?? 0,
            deliveredSecondary: storedDebt?.secondaryGoalType.map { healthKit.dayValue(for: $0) } ?? 0,
            now: now
        )
        let metric = Self.metricModel(from: ledgerNarrative)
        let destinations = ledgerNarrative.map { Self.destinations(from: $0.reclaimed) } ?? []
        // Mutually exclusive with `cards`: `standingCards` already returns []
        // once the debt is past the Day-10 threshold (Task 1), so at most one
        // of `cards`/`alertCard` is non-empty for any given debt.
        let alertCard: HomeStanding? = storedDebt.flatMap { debt in
            debt.isPastAlertThreshold(now: now) ? Self.alertStanding(debt: debt) : nil
        }

        VStack(alignment: .leading, spacing: 0) {
            if !cards.isEmpty || alertCard != nil {
                Spacer().frame(height: 26)
                VStack(spacing: 12) {
                    if let alertCard {
                        // Comp: only `showCarriedAlert`'s div carries an
                        // `onClick` — `.carried`/`.settled` stay non-interactive.
                        //
                        // Fix plan A Task 2 (gap-audit row A6; ruling R-E). The tap's ONLY
                        // destination is `.navigationDestination(isPresented: $isPresentingDebtSettle)`,
                        // which is itself behind the redesign flag (site (iii), `:852`) — so on
                        // today's Release build this was a live button that set a state nothing
                        // read: a control that answers a tap by doing nothing. Release draws the
                        // card and nothing else; the card still SAYS what it said.
                        // (The flag token is deliberately not spelled out in this comment: the
                        // count pin scans raw source, so a prose mention would be counted as a
                        // twentieth site.)
                        #if REDESIGN_ENABLED
                        Button {
                            isPresentingDebtSettle = true
                        } label: {
                            HomeStandingCard(standing: alertCard)
                        }
                        .buttonStyle(.plain)
                        #else
                        HomeStandingCard(standing: alertCard)
                        #endif
                    }
                    ForEach(Array(cards.enumerated()), id: \.offset) { _, standing in
                        HomeStandingCard(standing: standing)
                    }
                }
            }

            if let metric {
                Spacer().frame(height: 56)
                HomeMetricCard(
                    value: metric.value,
                    periodWord: metric.periodWord,
                    comparison: metric.comparison,
                    standard: metric.standard
                )
            }

            if !destinations.isEmpty {
                Spacer().frame(height: 56)
                HomeDestinationsSection(destinations: destinations)
            }

            if let line = Self.unsettledLine(
                total: unsettledTotal, count: unsettledCount, unreadable: ledgerUnreadable
            ) {
                Spacer().frame(height: 32)
                // Ruling A, unchanged in the move: informational, tappable to
                // the place a member goes to look, never a badge or a banner.
                Button { showLedgerFromLine = true } label: {
                    Text(line)
                        .font(HomeType.captionSmall)
                        .foregroundStyle(HomeOnPhoto.inkFaint)
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(line)
                .accessibilityHint("Opens Tithe History")
            }
        }
        .padding(.horizontal, 26)
    }

    // MARK: - Act III reflective surface

    /// The comp's reflective panel (#3A2A1E, rounded top — kept verbatim: the
    /// value is neither the ground family R8 remapped nor its derivative, the
    /// `tabBarFill`/`cardWash` precedent). It holds the one Clarity insight
    /// (§8.16, Task B4) above the contextual upcoming session (§8.4, comp:
    /// inside the panel for the active state) — the comp's own stacking, 44pt
    /// between them. Renders only when it has content — an empty reflective
    /// surface is an empty module (§8.2), and the insight's own absence is
    /// the §8.16 rule, not a loading state.
    ///
    /// The insight passes through `showsInsight(for:)` (== `showsRecord`);
    /// the upcoming card keeps B3's narrower gate, now the pinned
    /// `showsUpcomingContext(for:)`. Neither widens the other's states.
    @ViewBuilder
    private func actThree(for state: HomeState, now: Date) -> some View {
        let insight = Self.showsInsight(for: state) ? ledgerNarrative?.insight : nil
        let upcomingContext = Self.showsUpcomingContext(for: state) ? upcoming : nil
        if insight != nil || upcomingContext != nil {
            VStack(alignment: .leading, spacing: 0) {
                if let insight {
                    HomeInsightCard(
                        insight: insight,
                        // Contextual entry, the R11 precedent the upcoming
                        // card's "View schedule" set: Clarity's tab stays
                        // the owner; §8.16's tap routes there from here.
                        seePatterns: { showClarityFromInsight = true }
                    )
                }
                if insight != nil, upcomingContext != nil {
                    Spacer().frame(height: 44)   // comp: the panel's block gap
                }
                if let upcomingContext {
                    HomeUpcomingCard(
                        name: Self.upcomingWhenLine(for: upcomingContext.start, now: now),
                        whenLine: Self.upcomingTimeLine(start: upcomingContext.start, end: upcomingContext.end),
                        appCount: upcomingContext.appCount,
                        stake: upcomingContext.stake,
                        viewSchedule: { showSchedule = true }
                    )
                }
            }
            .padding(.top, 36)
            .padding(.horizontal, 26)
            .padding(.bottom, 48)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                UnevenRoundedRectangle(
                    topLeadingRadius: 30, topTrailingRadius: 30, style: .continuous
                )
                .fill(Color(hex: "3A2A1E"))
            )
            .padding(.top, 56)
        }
    }

    // MARK: - Live reads the hero payloads need

    /// The member's configured per-session stake — the only true dollar the
    /// app can name for the engine-gated states, and the active state's tile.
    private var configuredStakeText: String {
        LedgerNarrative.formatDollars(onboardingState.titheAmount)
    }

    /// Stake tile value — Future members only: the tile's caption ("Future if
    /// ended early") is a claim about where the money goes, and rendering it
    /// for a Fitness or Philanthropy member would be false (§2.3).
    private var futureStakeText: String? {
        guard onboardingState.selectedMethod == .future, onboardingState.titheAmount > 0
        else { return nil }
        return configuredStakeText
    }

    /// Shielded-app count from the persisted selection — real tokens, the
    /// same source a session start requires (names are display strings and
    /// are never parsed back into counts; audit P0-1's lesson).
    ///
    /// Step 3 final fix wave (review, Important): `BlockedApps.shieldedCount`, apps + categories,
    /// the ONE count S1 and S3 state. It read `applicationTokens` alone, so "5 apps" on S3 became
    /// "3 apps" on S5 (and H3), and a categories-only pick drew no Shielded cell.
    private var activeAppCount: Int? {
        guard let selection = BlockedApps.persistedSelection else { return nil }
        let count = BlockedApps.shieldedCount(selection)
        return count > 0 ? count : nil
    }

    /// R-H2 (spike, register addendum 56): the one app this hour shields, when the persisted
    /// selection is exactly one app and no category. A token, never a name. Fix round 3: read the
    /// persisted selection only when the switch (or the DEBUG spike aid) is on, not on every render.
    private var activeSoleAppToken: ApplicationToken? {
        var namesTheApp = ShieldScreen.namesTheOneApp
        #if DEBUG
        if SessionSeed.seedsInlineAppName(arguments: ProcessInfo.processInfo.arguments) { namesTheApp = true }
        #endif
        guard namesTheApp, let selection = BlockedApps.persistedSelection else { return nil }
        return ShieldScreen.soleApp(applications: selection.applicationTokens, categoryCount: selection.categoryTokens.count)
    }

    /// S5's shielded count (step 3, Task 3): `activeAppCount`, or the DEBUG session seed's count, the
    /// one input a capture cannot reach (the picker's tokens are opaque), as the setup cover takes it.
    private var shieldCoverAppCount: Int? {
        #if DEBUG
        if let seeded = SessionSeed.shieldedCount(arguments: ProcessInfo.processInfo.arguments) { return seeded }
        #endif
        return activeAppCount
    }

    /// "11:00 AM" — the active session's scheduled end, from the phase.
    private var activeEndText: String? {
        guard case .active(let scheduledEnd) = sessionService.phase else { return nil }
        return scheduledEnd.formatted(date: .omitted, time: .shortened)
    }

    // MARK: - Slice 5: the obligation surface's derivations and actions

    /// The surface for this render — the pure resolver's answer, minus a
    /// settled card the member already dismissed.
    private func obligationSurface(now: Date) -> ObligationSurface {
        Self.visibleSurface(
            records: obligationRecords, now: now,
            isPendingDismissed: { AppGroup.defaults.bool(forKey: Self.pendingDismissedKey(for: $0)) },
            isRecedeDismissed: { AppGroup.defaults.bool(forKey: "tithe.witness.recedeDismissed.\($0.uuidString)") }
        )
    }

    /// Step 2, Task 10 (her H6 ruling: ""Done" dismisses the screen (today it opens the ledger)").
    /// The surface Home draws, pure so it pins without a view: the resolver's answer over the
    /// records, less any record whose PENDING state the member dismissed with H6's "Done", and
    /// less a settled card the member dismissed with H7's "Done" (unchanged). The pending
    /// dismissal hides that record only while `ObligationPolicy` still reads it as
    /// `.pendingWitness` (read only), so the state beneath shows now and, once the record is
    /// matched or lapses, its next state surfaces as before. No record is read or written here.
    ///
    /// Fix round 1 (review finding 1): the dismissal is of the CLAIM, not the record.
    /// `isPendingDismissed` receives the whole record so the caller can key on its `claimedAt`
    /// (`pendingDismissedKey(for:)`): a withdrawal sets `claimedAt` back to nil and keeps the id, so
    /// a second claim on the same record is a new claim and shows H6 again.
    ///
    /// Not flag-gated: the shipped (Release) Home resolves its surface through this too. There
    /// nothing writes the pending key (its only writer is the redesign H6's "Done"), so the filter
    /// removes nothing and the shipped surface is exactly `ObligationSurface.resolve` less the
    /// settled card's dismissal, as before.
    static func visibleSurface(records: [ConsequenceRecord], now: Date,
                               isPendingDismissed: (ConsequenceRecord) -> Bool,
                               isRecedeDismissed: (UUID) -> Bool) -> ObligationSurface {
        let shown = records.filter { record in
            !(isPendingDismissed(record) && ObligationPolicy.state(of: record, now: now) == .pendingWitness)
        }
        let surface = ObligationSurface.resolve(records: shown, now: now)
        if case .settledRecede(let r, _) = surface, isRecedeDismissed(r.id) {
            return .none
        }
        return surface
    }

    /// Home's own flag for a dismissed H6, one per CLAIM (fix round 1): the record's id and its
    /// `claimedAt` in whole seconds since 1970, beside the settled card's
    /// `tithe.witness.recedeDismissed.<id>`. A record with no claim has no pending state to
    /// dismiss and keys as `.unclaimed`. A display preference Home owns: nothing on the money path
    /// reads it.
    static func pendingDismissedKey(for record: ConsequenceRecord) -> String {
        let claim = record.claimedAt.map { String(Int($0.timeIntervalSince1970)) } ?? "unclaimed"
        return "tithe.witness.pendingDismissed.\(record.id.uuidString).\(claim)"
    }

    /// Unpacks the two gating cases into one card payload.
    private func obligationCard(_ surface: ObligationSurface) -> (ConsequenceRecord, Bool, Int)? {
        switch surface {
        case .outstanding(let r, let others): return (r, false, others)
        case .lapsed(let r, let others): return (r, true, others)
        default: return nil
        }
    }

    private func obligationNote(record: ConsequenceRecord, lapsed: Bool, unlinked: Bool, others: Int) -> String {
        var note: String
        if lapsed { note = CopyBank.Obligation.lapsedLine }
        else if unlinked { note = CopyBank.Obligation.linkInstruction }
        else if record.method == .cause {
            note = CopyBank.Obligation.giveInstruction(
                amount: Int(record.amountOrGoal),
                cause: onboardingState.selectedCharity?.name ?? "your cause")
        } else {
            note = CopyBank.Obligation.putInstruction(
                amount: Int(record.amountOrGoal),
                destination: onboardingState.destinationType.label)
        }
        if others > 0 { note += " " + CopyBank.Obligation.andMore(others) }
        return note
    }

    private func obligationPrimaryAction(record: ConsequenceRecord, unlinked: Bool) {
        TitheHaptics.action()
        if unlinked {
            // S5-8: linking is the fix, not a word. The Ledger's row keeps
            // the second path; onboarding's Screen9B owns the link flow.
            showLedgerFromLine = true
            return
        }
        guard !obligationWorking else { return }
        obligationWorking = true
        obligationNotice = nil
        let userId = authService.currentUser?.uid ?? ""
        Task { @MainActor in
            let result = await settlementService.settle(record: record, userId: userId)
            applyObligationResult(result)
        }
    }

    private func obligationAttest(record: ConsequenceRecord) {
        guard !obligationWorking else { return }
        obligationWorking = true
        let userId = authService.currentUser?.uid ?? ""
        Task { @MainActor in
            let result = await settlementService.attestWithLiveCapability(record: record, userId: userId)
            applyObligationResult(result)
        }
    }

    /// Step 2 fix round 1 (controller ruling A). B4's results, as the sheet reports them. A failed
    /// check is stated INSIDE the sheet (P-98, "Moves off Home and into the sheet as the result of
    /// a failed check"), so Home does not write it as its notice too: it only refreshes, in case
    /// the attempt touched the record. Every other result goes to `applyObligationResult`, whose
    /// body is unchanged.
    @MainActor
    func applySheetResult(_ result: SettlementService.SettleResult) {
        if RedesignFulfillFlow.keepsSheetOpen(after: result) {
            refresh()
        } else {
            applyObligationResult(result)
        }
    }

    // Obligation plan Task 2: loses `private` so the fulfill flow can report into it from the
    // fulfill destination above (site (ii)). Body unchanged. Step 2 Task 8b / fix round 1: that
    // destination is B4's `.sheet(isPresented: $isPresentingFulfill)`, and the flow reports through
    // `applySheetResult`, which forwards every result but a failed check here. (Never `item:`,
    // since that would need `ConsequenceRecord` to conform to `Identifiable`.)
    @MainActor
    func applyObligationResult(_ result: SettlementService.SettleResult) {
        obligationWorking = false
        switch result {
        case .settled, .attested, .notEligible:
            break   // the store re-resolve renders the truth
        case .pendingWitness:
            // The capability of the check that just ran — shown for this
            // render only (Ruling C: nothing survives a foreground).
            lastCheckCapability = settlementService.lastWitnessCapability
        case .withdrawn:
            setObligationNotice(CopyBank.Obligation.withdrawnNotice)
        case .needsRelink:
            setObligationNotice(CopyBank.Obligation.linkInstruction)
        case .failed:
            setObligationNotice(CopyBank.Obligation.checkFailedNotice)
        case .attestationRefused:
            // The witness can operate; the card simply keeps watching.
            lastCheckCapability = .available
        case .awaitingDonation:
            break   // the charity round trip owns its own surface
        }
        refresh()
    }

    /// Hunt #21 (2026-09-20). `lastStartRefusal` does not change on a second identical refusal, so
    /// the `.onChange` above never fired twice and the member's second refused attempt was met
    /// with silence. The observed value carries a monotonically increasing count (`count`) so a
    /// caller can re-check the SAME refusal as a distinct event — this function itself is pure and
    /// does not gate on `previous` or `count` to decide what to draw (a "must differ from
    /// previous" guard here would silently reproduce the bug it exists to fix), so it is pinned
    /// without a view.
    ///
    /// Only `.obligationOutstanding` is stated, matching the fix-wave comment above:
    /// `.lifecycleInProgress` means a session lifecycle is already running — the member is
    /// looking at THAT session, not at Home — and the bank carries no string for it.
    ///
    /// Fix round 1, C2 (2026-09-20). `refusal` alone is not enough: `lastStartRefusal` clears
    /// only on a SUCCESSFUL start, never when the obligation it named gets settled some other
    /// way. `obligationOutstandingNow` is the live answer (`Self.obligationOutstandingNow()`,
    /// below) — a caller passes it in so this function stays pure and pinnable without a view.
    /// Both conditions must hold: a fresh `.obligationOutstanding` refusal over an obligation
    /// that has since settled draws nothing, matching a REAL notice's own truth requirement.
    ///
    /// CORRECTED 2026-09-20 (whole-plan review F9): `obligationOutstandingNow` was a plain `Bool`,
    /// so both call sites decoded the whole ledger from `AppGroup.defaults` on the main thread
    /// EVERY setup-cover close and refusal change, even when `refusal != .obligationOutstanding`
    /// and the result was discarded. `@autoclosure` defers the decode into the guard, where the
    /// `,`-chain's own short-circuit already skips it whenever the first condition is false.
    static func refusalNoticeArm(previous: SessionService.StartRefusal?, refusal: SessionService.StartRefusal?,
                                  count: Int, obligationOutstandingNow: @autoclosure () -> Bool) -> String? {
        guard refusal == .obligationOutstanding, obligationOutstandingNow() else { return nil }
        return CopyBank.Obligation.refusalNotice
    }

    /// Fix round 1, C2 (2026-09-20). The exact query `ScheduleService.ingest` already asks
    /// (`ObligationPolicy.gatesNextSession`, over `ConsequenceStore().outstandingOwed()`) — both
    /// digest-pinned files, called here and never edited. One definition of "is an obligation
    /// outstanding RIGHT NOW," shared by every live re-check in this arm (C2's setup-cover path
    /// and C3's scheduled-block breadcrumb path both ask this, not a cached flag).
    static func obligationOutstandingNow(now: Date = Date()) -> Bool {
        ObligationPolicy.gatesNextSession(records: ConsequenceStore().outstandingOwed(), now: now)
    }

    /// Fix round 1, C3 (2026-09-20). `AppGroup.Keys.lastAdoptionRefusalAt` has no expiry of its
    /// own — a breadcrumb from days ago (a foreground that never happened, a debug build left
    /// running) answers for nothing trustworthy any more. The smallest honest form the stored
    /// timestamp can take: past this cap, treat it as though it were absent.
    static let adoptionRefusalStaleAfter: TimeInterval = 86_400   // 24 hours

    static func adoptionRefusalIsRecent(recordedAt: Date, now: Date) -> Bool {
        now.timeIntervalSince(recordedAt) < Self.adoptionRefusalStaleAfter
    }

    /// Fix wave (ruling W-1, 2026-09-16). The ONE write path for `obligationNotice`, so a new
    /// notice always starts undrawn: `obligationNoticeHasRendered` describes the notice that is
    /// in the property now, and a write that left a predecessor's raised latch standing would
    /// have the next `refresh()` retire the new notice before it was seen — the same class of
    /// defect the render latch exists to close. Writes the string and nothing else: no record,
    /// no settlement, no money movement (the money path is `SettlementService`'s, reached only
    /// through `applyObligationResult`'s `SettleResult`).
    ///
    /// Not flag-gated: on Release the latch is written and never read, so Release behaviour is
    /// exactly what it shipped with.
    @MainActor
    private func setObligationNotice(_ text: String) {
        obligationNotice = text
        obligationNoticeHasRendered = false
    }

    private func dismissRecede(_ record: ConsequenceRecord) {
        AppGroup.defaults.set(true, forKey: "tithe.witness.recedeDismissed.\(record.id.uuidString)")
        refresh()
    }

    /// Step 2, Task 10: H6's "Done". Writes Home's own display flag for this record's claim and
    /// re-resolves; the record, the witness check and the settlement are untouched (the check still
    /// runs on every foreground, `TitheApp`'s `checkPendingTransfers`).
    private func dismissPending(_ record: ConsequenceRecord) {
        AppGroup.defaults.set(true, forKey: Self.pendingDismissedKey(for: record))
        refresh()
    }

    private func beginSetupFlow() {
        TitheHaptics.action()
        sessionService.beginSetup()
        showingSetup = true
    }

    // MARK: - Data loading (dashboard cadence: appear + foreground)

    func refresh() {
        #if REDESIGN_ENABLED
        // Fix plan A Task 2, fix round 1 (ruling R-V; ruling A-2's `notice -> noNotice`),
        // REWRITTEN in the whole-plan fix wave (ruling W-1, 2026-09-16). The contract is
        // unchanged: a one-render notice must be retired. What changed is WHAT COUNTS AS THE
        // RENDER.
        //
        // Round 1 counted REFRESHES: the first `refresh()` after a write raised
        // `obligationNoticeHasRendered`, the next retired the notice. The final review found
        // that a refresh is not a member's render. `RedesignFulfillFlow.claim` calls `dismiss()`
        // and then `onResult`, so `HomeView.applyObligationResult` writes the notice and calls
        // this function (latch up) BEFORE the pop re-fires `HomeView.body`'s
        // `.onAppear { refresh() }` — and that second refresh retired the notice before any
        // screen had drawn it. Row A3 was silent on exactly the route it was written for.
        //
        // The latch is now raised by the RENDER. Each of the six redesign notice captions calls
        // `RedesignHomeFlow.onNoticeShown` from an `.onAppear` INSIDE its own `notice.isEmpty`
        // gate; `redesignLiveSurface` passes a closure that raises the latch. So this retires a
        // notice that HAS been drawn and never one that has not, however many refreshes run in
        // between. `setObligationNotice(_:)` lowers the latch on every write, so each notice is
        // measured on its own render rather than on its predecessor's.
        //
        // Flag-gated with a bare `#else` because RELEASE BEHAVIOUR IS NOT THIS PLAN'S TO CHANGE.
        // The shipped `#else` arm's own inline notice `Text` in `HomeView.homeSurface` claims
        // "Cleared on the next refresh" and is wrong about its own route: nothing clears
        // `obligationNotice` there. Carried to the founder as a shipped defect, not fixed here.
        if obligationNoticeHasRendered {
            obligationNotice = nil
            obligationNoticeHasRendered = false
        }
        // Step 2 controller ruling (2026-09-29, on Task 4b). The destination resolver's two
        // stored inputs, read here on the refresh cadence and never in the render path.
        // `LinkedAccountStore` is gated and is only read, through its existing
        // `loadDestination()`; the label is the one the B4 Into row draws.
        cachedLinkedDestinationLabel = RedesignObligationMapping.destinationLabel(for: LinkedAccountStore().loadDestination())
        cachedMemberDestinationName = OnboardingStore().loadDestinationName()
        #else
        // Release: the shipped notice renderer keeps the behaviour it shipped with.
        #endif
        let store = ConsequenceStore()
        // A ledger that exists but cannot be decoded must never read as a
        // clean slate — the isUnreadable read is what keeps §8.19 true.
        ledgerUnreadable = store.isUnreadable
        unsettledTotal = store.outstandingTotal()
        unsettledCount = store.outstandingDollarCount()
        obligationRecords = store.loadAll()   // the surface's one input (Slice 5)

        storedDebt = FitnessDebtManager.loadStoredDebt()
        if storedDebt != nil {
            // The standing card states delivered-against-owed; refresh the
            // day values it reads. Guarded inside the service.
            Task { await healthKit.refreshAll() }
        }

        // Fix plan A Task 2 (gap-audit row A8). Both fetches below were `try?`: a store that
        // cannot be read answered "no schedules" / "no sessions", which is indistinguishable on
        // screen from a member who has none — §8.19's exact failure, on the read rather than the
        // ledger. They route to the SAME unreadable path the ledger's own `isUnreadable` uses,
        // so Home says it cannot read rather than saying there is nothing there.
        do {
            let schedules = try modelContext.fetch(FetchDescriptor<SchemaV4.FocusSchedule>())
            upcoming = Self.nextUpcoming(slots: schedules.map(Self.slot(from:)), now: Date())
        } catch {
            TitheLog.schedule.error("Home could not read the schedule store: \(error.localizedDescription, privacy: .public)")
            upcoming = nil
            ledgerUnreadable = true
        }
        #if DEBUG
        // Plan 4 (ruling H6): capture seeds for the two Home states a simulator cannot reach on
        // its own, an imminent scheduled session and an aged fitness debt. Launch arguments,
        // read here only, applied on every refresh so a scene change never clears them.
        if let minutes = HomeSeed.upcomingMinutes(arguments: ProcessInfo.processInfo.arguments) {
            let start = Date().addingTimeInterval(TimeInterval(minutes * 60))
            upcoming = HomeUpcomingSession(start: start, end: start.addingTimeInterval(2 * 3_600), appCount: 14, stake: "$25")
        }
        if let days = HomeSeed.debtDays(arguments: ProcessInfo.processInfo.arguments) {
            let start = Date().addingTimeInterval(-TimeInterval(days) * 86_400)
            storedDebt = FitnessDebt(goalType: .steps, originalGoal: 1_500, completedProgress: 0,
                                     startDate: start, weeklyBreakCount: 1, latestBreakDate: start)
        }
        // Obligation plan Task 2: the push trigger for the three seeded nodes that need one.
        // Step 2, Task 8b: the fulfill seeds open B4's SHEET, the only writer of
        // `isPresentingFulfill` besides the card's pill (pinned); DEBUG only, so in Release the
        // sheet never opens by itself.
        // `ObligationSeed.apply` (run once from `OnboardingState`'s DEBUG init) already wrote the
        // real records/accounts/debt these read; this only opens the destination that shows them.
        // `obLapsed` needs no trigger — it renders in-shell as Home's own live `.actionOutstanding`
        // state once the lapsed record is present, no push involved.
        if let node = ObligationSeed.node(arguments: ProcessInfo.processInfo.arguments) {
            switch node {
            case "fulfillLinked", "fulfillNotLinked", "fulfillLapsed":
                // Fix round 1 (review finding 5): once per launch, not on every `refresh()`.
                if !ObligationSeed.hasOpenedFulfill, let (record, _, _) = obligationCard(obligationSurface(now: Date())) {
                    ObligationSeed.hasOpenedFulfill = true
                    fulfillRecord = record
                    isPresentingFulfill = true
                }
            case "obDebtSettle":
                isPresentingDebtSettle = true
            case "ledger":
                showLedgerFromLine = true
            default:
                break
            }
        }
        #endif
        #if REDESIGN_ENABLED
        // Plan 4 (ruling H8): the record's sessions, for the outstanding state's reclaimed figure.
        do {
            let sessions = try modelContext.fetch(FetchDescriptor<SchemaV4.FocusSession>())
            redesignSessionStamps = sessions
                .map { RedesignHomeMapping.SessionStamp(endedAt: $0.endedAt, durationSeconds: $0.durationSeconds) }
            // Step 2, Task 12: H11's insight line, Clarity's own read over the same sessions.
            redesignPatternLine = PatternsEngine(sessions: sessions.map(RedesignClarityTab.value(from:))).weekdayPatternCopy()
        } catch {
            TitheLog.storage.error("Home could not read the recorded sessions: \(error.localizedDescription, privacy: .public)")
            redesignSessionStamps = []
            redesignPatternLine = nil
            ledgerUnreadable = true
        }
        #else
        // Release: nothing to read; the shipped Home never joins this figure.
        #endif

        #if DEBUG
        // Demo mode seeds RECORDS, not display strings (moved verbatim from
        // the dashboard): the narrative is built by the same pure `compute`
        // the live path calls, so a demo build shows what a member with that
        // history would actually see. Opt-in via TITHE_DEMO_DATA only.
        if ProcessInfo.processInfo.environment["TITHE_DEMO_DATA"] != nil {
            ledgerNarrative = LedgerNarrative.compute(
                period: .month,
                sessions: Self.demoSessions(now: Date()),
                records: Self.demoRecords(now: Date()),
                selectedCharity: DonationStore().loadSelectedCharity(),
                // The member's REAL stored standard, same as the live path —
                // a demo device with a set standard shows the real module.
                monthlyStandardHours: OnboardingStore().loadMonthlyStandardHours(),
                now: Date()
            )
            return
        }
        #endif
        ledgerNarrative = LedgerNarrative.fetch(period: .month, from: modelContext)
    }

    // MARK: - Demo seeds (moved verbatim from DashboardView; DEBUG only)

    #if DEBUG
    /// Anchored INSIDE the calendar month containing `now`, clamped to `now`,
    /// so the demo never seeds the previous window or the future.
    private static func demoAnchor(_ hoursIntoMonth: Int, now: Date) -> Date {
        let calendar = Calendar.current
        let monthStart = calendar.dateInterval(of: .month, for: now)?.start ?? now
        let anchor = calendar.date(byAdding: .hour, value: hoursIntoMonth, to: monthStart) ?? now
        return min(anchor, now)
    }

    static func demoSessions(now: Date) -> [FocusSession] {
        let calendar = Calendar.current
        let recent = demoAnchor(33, now: now)      // day 2 of this month
        let earlierThisMonth = demoAnchor(9, now: now)
        let lastMonth = calendar.date(byAdding: .month, value: -1, to: recent) ?? now
        let older = calendar.date(byAdding: .month, value: -4, to: recent) ?? now

        func session(_ endedAt: Date, _ seconds: Int) -> FocusSession {
            FocusSession(
                id: UUID(),
                startedAt: endedAt.addingTimeInterval(-Double(seconds)),
                endedAt: endedAt,
                durationSeconds: seconds,
                targetDurationSeconds: seconds,
                selectedAppNames: ["Instagram"],
                outcome: .completed
            )
        }

        // 10h lifetime, of which 2h 30m this month and 1h 30m last — so the
        // delta chip has two real windows to compare and reads "1h more".
        return [
            session(recent, 5_400),
            session(earlierThisMonth, 3_600),
            session(lastMonth, 5_400),
            session(older, 21_600),
        ]
    }

    static func demoRecords(now: Date) -> [ConsequenceRecord] {
        let calendar = Calendar.current
        let recent = demoAnchor(30, now: now)
        let older = calendar.date(byAdding: .month, value: -2, to: recent) ?? now

        func record(
            _ triggeredAt: Date,
            _ method: TitheMethod,
            _ amount: Double,
            _ goalType: FitnessGoalType? = nil
        ) -> ConsequenceRecord {
            ConsequenceRecord(
                id: UUID(),
                triggeredAt: triggeredAt,
                method: method,
                amountOrGoal: amount,
                goalType: goalType,
                outcome: .completed
            )
        }

        // Nine redirects per money path at $25 = $225 each; twelve movement
        // obligations at 2,000 steps = 24,000 steps.
        let money = (0..<9).flatMap { index -> [ConsequenceRecord] in
            let when = index < 2 ? recent : older
            return [record(when, .future, 25), record(when, .cause, 25)]
        }
        let movement = (0..<12).map { index in
            record(index < 3 ? recent : older, .wellbeing, 2_000, .steps)
        }
        return money + movement
    }
    #endif
}

// MARK: - Session flows (moved from DashboardView at retirement)
//
// These are FLOWS the member is owed as the tab-0 root, not dashboard body:
// the plan's retirement keeps the plumbing, deletes the modules.

extension HomeView {
    /// The active cover's getter (U2F, M2, 2026-10-01): shown during an active phase unless the
    /// member stepped it aside, and a paused hour brings it back even then (R-U2-2), because H1
    /// has no way back to it and "End now" lives there.
    static func activeCoverShown(isActive: Bool, hidden: Bool, paused: Bool) -> Bool {
        isActive && (!hidden || paused)
    }
}

private extension HomeView {

    /// Build 24 (founder ruling): the session cover is DISMISSIBLE — a
    /// running session no longer locks the member out of the app. Dismissing
    /// hides the cover only; the session, shields, and timer continue. The
    /// active hero's "View terms" returns the member to the cover, and any
    /// phase change out of `.active` resets the suppression.
    var activeCoverBinding: Binding<Bool> {
        Binding(
            // U2 (R-U2-2, step 3 2026-10-01): a paused hour brings the cover back even if it was
            // stepped aside, because Home's H1 has no way back to it and "End now" lives there.
            get: { Self.activeCoverShown(isActive: sessionService.phase.isActive,
                                         hidden: sessionCoverHidden,
                                         paused: ShieldPause.isPaused(phase: sessionService.phase, isAuthorized: focusAuthService.isAuthorized)) },
            set: { shown in
                if !shown && sessionService.phase.isActive { sessionCoverHidden = true }
            }
        )
    }

    var terminalCoverBinding: Binding<Bool> {
        #if REDESIGN_ENABLED
        // Plan 5, ruling L9: a money early exit has no in-app terminal under the flag (the design
        // routes the money gate straight to Home's obligation state; cover 5 carries the
        // confirmation). Every other terminal presents exactly as shipped.
        Binding(get: { RedesignTerminalFlow.presentsCover(phase: sessionService.phase, method: onboardingState.selectedMethod) },
                set: { _ in })
        #else
        Binding(get: { sessionService.phase.isTerminal }, set: { _ in })
        #endif
    }

    var setupCover: some View {
        // Task 7 of the core-loop rebuild (spec §5): the setup cover now
        // hosts the three-step flow (sessionSetup → commitPaths →
        // commitReview) instead of `SessionSetupView` directly. The four
        // environment objects are unchanged — `SetupFlowView`'s child steps
        // read them exactly as `SessionSetupView` always has.
        #if REDESIGN_ENABLED
        // Plan 5 (rulings L1, L3): the same cover, the same four environment objects; the content
        // is the redesign setup flow (the shipped terms builder, then the redesign paths and
        // review screens). The DEBUG seeds feed the two inputs a capture cannot reach.
        redesignSetupFlow
            .environmentObject(sessionService)
            .environmentObject(onboardingState)
            .environmentObject(focusAuthService)
            .environmentObject(calendarService)
            .environmentObject(healthKit)
        #else
        SetupFlowView()
            .environmentObject(sessionService)
            .environmentObject(onboardingState)
            .environmentObject(focusAuthService)
            .environmentObject(calendarService)
            .environmentObject(healthKit)
        #endif
    }

    #if REDESIGN_ENABLED
    private var redesignSetupFlow: RedesignSetupFlow {
        #if DEBUG
        let arguments = ProcessInfo.processInfo.arguments
        if let node = SessionSeed.node(arguments: arguments) {
            return RedesignSetupFlow(initialStep: SessionSeed.setupStep(for: node),
                                     shieldedCountOverride: SessionSeed.shieldedCount(arguments: arguments),
                                     reviewStart: SessionSeed.reviewStart(),
                                     linkedAccountName: cachedLinkedDestinationLabel,
                                     memberDestinationName: cachedMemberDestinationName,
                                     seededRefusalNotice: SessionSeed.refusalNotice(arguments: arguments),
                                     seededHealthGate: SessionSeed.showsHealthGate(arguments: arguments))
        }
        return RedesignSetupFlow(linkedAccountName: cachedLinkedDestinationLabel,
                                 memberDestinationName: cachedMemberDestinationName)
        #else
        return RedesignSetupFlow(linkedAccountName: cachedLinkedDestinationLabel,
                                 memberDestinationName: cachedMemberDestinationName)
        #endif
    }
    #else
    #endif

    var activeCover: some View {
        #if REDESIGN_ENABLED
        // Plan 5 (rulings L1, L6): the shield screen over the same phase, same dismiss rule.
        // Step 3, Task 3 (S5): the stake's destination names and the shielded count are the ones
        // this view already holds (the cached names `refresh()` reads; `activeAppCount`).
        RedesignShieldFlow(linkedAccountName: cachedLinkedDestinationLabel,
                           memberDestinationName: cachedMemberDestinationName,
                           shieldedCount: shieldCoverAppCount,
                           soleAppToken: activeSoleAppToken)
            .environmentObject(sessionService)
            .environmentObject(onboardingState)
            .environmentObject(focusAuthService)
            .interactiveDismissDisabled(true)
        #else
        ActiveSessionView()
            .environmentObject(sessionService)
            .environmentObject(onboardingState)
            .interactiveDismissDisabled(true)
        #endif
    }

    /// The early-exit terminal is the money receipt (16); all other terminals
    /// keep the acknowledgment screen. The method guard is load-bearing
    /// (audit 2026-07-31, Area 2): three FITNESS paths also land
    /// `phase == .earlyExit`, and without it a fitness member got the money
    /// receipt with step goals summed as dollars.
    @ViewBuilder
    var terminalCover: some View {
        #if REDESIGN_ENABLED
        // Plan 5 (rulings L8, L9, L10): one redesign screen per terminal phase.
        RedesignTerminalFlow()
            .environmentObject(sessionService)
            .environmentObject(onboardingState)
        #else
        if sessionService.phase == .earlyExit && onboardingState.selectedMethod != .wellbeing {
            ReceiptView()
                .environmentObject(sessionService)
                .environmentObject(onboardingState)
        } else {
            SessionCompleteView()
                .environmentObject(sessionService)
                .environmentObject(onboardingState)
        }
        #endif
    }

    var upsellCover: some View {
        UpsellModalView(
            trialDaysRemaining: subscriptionService.trialDaysRemaining,
            trialStats: TrialStats(
                trialDays: 14 - subscriptionService.trialDaysRemaining,
                totalHours: Double(sessionStore.totalFocusMinutes) / 60.0,
                totalSessions: sessionStore.totalSessions
            ),
            selectedMethod: onboardingState.selectedMethod?.rawValue ?? "",
            titheAmount: onboardingState.titheAmount
        )
        .environmentObject(subscriptionService)
    }

    func evaluateUpsell() {
        if subscriptionService.isInTrial
            && subscriptionService.trialDaysRemaining <= 3
            && !showUpsellModal && !hasSeenUpsell {
            showUpsellModal = true
            hasSeenUpsell = true
        }
    }

    func handlePhaseChange(from oldPhase: SessionPhase, to newPhase: SessionPhase) {
        // Cover suppression resets whenever the session stops being active.
        if !newPhase.isActive { sessionCoverHidden = false }
        #if REDESIGN_ENABLED
        // Plan 5, ruling L9: the money receipt's Done, made on entry. The consequence was
        // triggered and awaited before the engine set `.earlyExit` (`confirmTitheAndExit`), so
        // Home's obligation state and cover 5 already carry what the member needs to see.
        if RedesignTerminalFlow.autoReturnsToIdle(phase: newPhase, method: onboardingState.selectedMethod) {
            sessionService.returnToIdle()
        }
        #else
        #endif

        if case .completed = oldPhase, case .idle = newPhase {
            presetNameInput = "\(sessionService.durationMinutes) min session"
            presetDurationMinutes = sessionService.durationMinutes
            presetAppNames = sessionService.selectedAppNames
            showSavePresetSheet = true
            // A kept session is the one right moment to let the OS ask for a
            // rating — hard-gated inside. Never fires near a money moment.
            ReviewPromptGate.maybeRequest()
        }
        if case .idle = newPhase,
           UserDefaults.standard.bool(forKey: Self.pendingLedgerRouteKey) {
            // ReceiptView's "Back to history" honors its own label: the cover
            // dismisses to idle, then we push the ledger.
            UserDefaults.standard.removeObject(forKey: Self.pendingLedgerRouteKey)
            showLedgerFromReceipt = true
        }
        // Refresh the record after any terminal — the session that just ended
        // is history now, and the metric should say so on the next look.
        if newPhase.isTerminal || (oldPhase.isTerminal && newPhase == .idle) {
            refresh()
        }
    }

    /// Moved verbatim from the dashboard (only the local state names moved
    /// with it) — the sheet is a session-completion flow, not dashboard body.
    var savePresetSheet: some View {
        VStack(spacing: TitheSpacing.xxl) {
            Text("Save as Preset")
                .font(TitheTypography.headlineSmall)
                .foregroundColor(TitheColors.primaryText)

            TextField("Preset name", text: presetNameBinding)
                .font(TitheTypography.bodyMedium)
                .padding(14)
                .background(TitheColors.surface)
                .cornerRadius(TitheRadius.md)

            HStack(spacing: TitheSpacing.lg) {
                Button("Skip") {
                    showSavePresetSheet = false
                }
                .font(TitheTypography.labelMedium)
                .foregroundColor(TitheColors.secondaryText)

                Button("Save") {
                    TitheHaptics.tap()
                    let trimmed = presetNameInput.trimmingCharacters(in: .whitespaces)
                    let preset = SessionPreset(
                        id: UUID(),
                        name: trimmed.isEmpty
                            ? "\(presetDurationMinutes) min session"
                            : trimmed,
                        durationMinutes: presetDurationMinutes,
                        selectedAppNames: presetAppNames,
                        lastUsedAt: nil
                    )
                    var presets = PresetStore().load()
                    presets.append(preset)
                    PresetStore().save(presets)
                    showSavePresetSheet = false
                }
                .font(TitheTypography.labelMedium)
                .foregroundColor(TitheColors.accentForeground)
                .padding(.horizontal, 28)
                .padding(.vertical, 14)
                .background(TitheColors.accent)
                .cornerRadius(TitheSpacing.radiusPill)
            }
        }
        .padding(TitheSpacing.xxxl)
        .presentationDetents([.height(280)])
        .presentationDragIndicator(.visible)
        .background(TitheColors.background)
    }

    private var presetNameBinding: Binding<String> {
        Binding(get: { presetNameInput }, set: { presetNameInput = $0 })
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        HomeView(healthKit: HealthKitService())
            .environmentObject(OnboardingState())
            .environmentObject(AuthService())
            .environmentObject(SessionService())
            .environmentObject(FocusAuthorizationService())
            .environmentObject(SubscriptionService())
            .environmentObject(CalendarService())
    }
}
