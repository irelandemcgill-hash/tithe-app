import SwiftUI
import SwiftData
import FamilyControls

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

struct HomeView: View {

    @EnvironmentObject var onboardingState: OnboardingState
    @EnvironmentObject var authService: AuthService
    @EnvironmentObject var sessionService: SessionService
    @EnvironmentObject var focusAuthService: FocusAuthorizationService
    @EnvironmentObject var subscriptionService: SubscriptionService
    @EnvironmentObject var settlementService: SettlementService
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
    @State private var showSavePresetSheet = false
    @State private var presetNameInput = ""
    @State private var presetDurationMinutes = 25
    @State private var presetAppNames: [String] = []
    @State private var showLedgerFromReceipt = false
    @State private var showLedgerFromLine = false
    /// Set by a tap on the Day-10 alert card (Task 1) — the ONE tappable
    /// standing card (comp: only `showCarriedAlert` has an `onClick`).
    /// Task 4 wires this to the mini settle-sheet (`DebtSettleMiniSheet`,
    /// comp: `settleSheetOpen`) — NOT directly to `DebtSettleView`. The
    /// comp's own `settle` handler opens that same sheet from both this
    /// tap AND Settings' "Fitness balance… Settle" row
    /// (`Tithe Tabs.dc.html:1393`); only the sheet's "Settle another way"
    /// row proceeds to the full deck, via `isPresentingDebtSettleDeck`
    /// below.
    @State private var isPresentingDebtSettle = false
    /// Set by the mini settle-sheet's "Settle another way" row — presents
    /// `DebtSettleView`'s full deck (Task 4).
    @State private var isPresentingDebtSettleDeck = false
    /// Set by a tap on a `.carried`/`.settled` standing card (Tabs &
    /// Surfaces Task 7, §L.1) — the trio's dedicated destination screen.
    /// The `.alert` card keeps its own separate route above
    /// (`isPresentingDebtSettle`) — the comp's `showCarriedAlert` is a
    /// different section with a different destination (the settle sheet,
    /// not a statement screen).
    @State private var consequenceStandingContent: ConsequenceStandingContent?
    @State private var showSchedule = false
    @State private var showClarityFromInsight = false
    @State private var showUpsellModal = false
    // Slice 5 — the obligation surface's working state and one-render notices.
    @State private var obligationRecords: [ConsequenceRecord] = []
    @State private var obligationNotice: String?
    @State private var lastCheckCapability: WitnessCapability?
    @State private var obligationWorking = false
    /// Dismiss suppression for `LapsedObligationView` (Tabs & Surfaces Task
    /// 8) — same idiom `sessionCoverHidden` establishes for
    /// `activeCoverBinding` above: a tap on the escalation screen's back
    /// chevron sets this true so the cover doesn't immediately re-present
    /// itself the next render pass. Reset in `refresh()` the moment the
    /// obligation stops being lapsed (claimed, given, withdrawn, or a fresh
    /// non-lapsed record takes the gating slot) so a FUTURE lapse — the same
    /// record recurring is not possible per `ObligationPolicy`, but a
    /// different one later is — presents again rather than staying
    /// suppressed for the rest of the app's lifetime.
    @State private var lapsedCoverHidden = false
    @AppStorage("tithe.upsell.dismissed") private var hasSeenUpsell = false

    /// Set by ReceiptView before returnToIdle; consumed in the phase onChange
    /// below so "Back to history" lands on Tithe History. The KEY STRING is
    /// the dashboard's, kept verbatim — it is a persisted UserDefaults key
    /// and renaming it would strand a flag written by an older build.
    static let pendingLedgerRouteKey = "dashboard.pendingLedgerRoute"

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
    ///                           the re-authorization cover in TitheApp sits
    ///                           over the same condition today — this state is
    ///                           what a member sees the moment that cover is
    ///                           rethought, and previews/tests see it now)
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
        let progressText = String(
            format: CopyBank.Home.carriedProgressFormat,
            Int(max(0, delivered)).formatted(),
            LedgerNarrative.movementPhrase(goalType: goalType, amount: dailyGap)
        )
        return .carried(
            progressText: progressText,
            fraction: max(0, delivered) / dailyGap,
            window: carriedWindowText(endDate: endDate, now: now)
        )
    }

    /// The summary card's own window line — CORRECTED 2026-09-02 (dated
    /// scope addition, Task 11, from Task 7's review): the OLD arithmetic's
    /// `max(1, ...)` floor meant `endDate.timeIntervalSince(now)` going
    /// negative (the 2-day window closed, `now >= endDate`) still clamped to
    /// 1 — the card read "1 day remaining" for the entire stretch between
    /// the window closing and the Day-10 alert, a fabricated countdown for a
    /// window that had already ended (`standingDestination`'s own WIRING-FLAG
    /// comment, still above, disclosed this exact gap when Task 7 found it).
    ///
    /// Closed now states THAT — reusing `ConseqStanding.expiredWindowClosed`
    /// ("Closed") verbatim, the SAME string this card's own tap destination
    /// (`standingDestination` → conseqExpired, Task 7) already renders for a
    /// closed window, so the summary card and the screen it opens can never
    /// disagree again. Open renders the ceil'd day count, unchanged.
    static func carriedWindowText(endDate: Date, now: Date) -> String {
        guard now < endDate else { return CopyBank.ConseqStanding.expiredWindowClosed }
        // The dashboard line's own day arithmetic, moved with it: ceil keeps
        // "1 day remaining" true through the closing day; the policy constant
        // caps a window that started mid-day from reading a day long. The
        // `max(1, ...)` floor is now reachable only from the open side
        // (`now < endDate`), where the interval is already positive — it
        // guards a same-second edge, not the closed window any more.
        let daysLeft = min(
            FitnessDebt.carryForwardDays,
            max(1, Int(ceil(endDate.timeIntervalSince(now) / 86_400)))
        )
        return String(
            format: CopyBank.Home.carriedWindowFormat,
            "\(daysLeft)",
            daysLeft == 1 ? CopyBank.Home.windowDayNoun : CopyBank.Home.windowDaysNoun
        )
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

    // MARK: - Standing card tap destination (Tabs & Surfaces Task 7, §L.1)

    /// Maps a tapped standing card to its dedicated destination screen's
    /// content — conseqActive for an open `.carried` window, conseqExpired
    /// for a `.carried` window that has closed but not yet escalated to the
    /// Day-10 alert, conseqCompleted for `.settled`.
    ///
    /// Every figure/unit in the result is parsed straight out of THIS card's
    /// own `progressText`/`line` — never re-derived from `debt`'s own
    /// break-time fields — so a compound debt's secondary-metric card (index
    /// 1 in the ForEach that calls this) automatically names its own unit
    /// without this function needing to know which metric it is.
    ///
    /// WIRING-FLAG RESOLVED (2026-09-02, Task 11, dated scope addition from
    /// Task 7's review): this comment used to disclose that `carriedStanding`
    /// floored `daysLeft` at 1 forever, so the summary card kept reading "1
    /// day remaining" after the window closed while THIS function's own
    /// `now >= debt.endDate` check already routed the tap to conseqExpired —
    /// the two surfaces could disagree. `carriedStanding` now calls the same
    /// `carriedWindowText(endDate:now:)` this task added, which renders
    /// `ConseqStanding.expiredWindowClosed` ("Closed") once `now >= endDate`
    /// — the identical wording and the identical threshold this function
    /// already used below, so the card and the screen it opens now agree by
    /// construction, not by coincidence.
    static func standingDestination(
        for standing: HomeStanding,
        debt: FitnessDebt?,
        now: Date
    ) -> ConsequenceStandingContent {
        switch standing {
        case let .carried(progressText, fraction, window):
            // `carriedProgressFormat` ("%@ of %@") is built exactly this way
            // at the one call site (`carriedStanding` above) — splitting on
            // " of " recovers the figure/caption pair the node renders as
            // two separate text elements, without re-deriving either half.
            let parts = progressText.components(separatedBy: " of ")
            let value = parts.first ?? progressText
            let ofCaption = parts.count > 1 ? "of \(parts[1])" : ""

            if let debt, now >= debt.endDate, !debt.isPastAlertThreshold(now: now) {
                // The footnote's undelivered figure is this SAME card's own
                // pair — dailyGap minus delivered, the exact arithmetic the
                // OLD authority's `def()` used (`group(target-1100)+' '+unit
                // +' was not delivered...'`, where `target`/`1100` are the
                // SAME `carried.of`/`carried.value` the progress figures
                // show) — never re-derived from the debt's own break-time
                // deficit, which would answer a different question (the
                // WHOLE original gap, not what THIS card is reporting).
                let footnote = CopyBank.ConseqStanding.expiredFootnote(
                    amount: Self.undeliveredAmount(delivered: value, ofCaption: ofCaption),
                    unit: Self.unit(fromOfCaption: ofCaption)
                )
                return ConsequenceStandingContent(kind: .expired(
                    valueText: value, ofCaption: ofCaption, fraction: fraction, footnote: footnote
                ))
            }
            return ConsequenceStandingContent(kind: .active(
                valueText: value, ofCaption: ofCaption, fraction: fraction, window: window
            ))

        case let .settled(line):
            return ConsequenceStandingContent(kind: .completed(headline: line))

        case .alert:
            // The alert card routes through `isPresentingDebtSettle`
            // (unchanged) — this branch is unreachable from the ForEach
            // above, which only iterates `cards` (never includes `.alert`).
            return ConsequenceStandingContent(kind: .active(
                valueText: "", ofCaption: "", fraction: 0, window: ""
            ))
        }
    }

    /// Parses "1,500 steps" (from `ofCaption`, minus its leading "of ") into
    /// its unit word — everything after the first space.
    private static func unit(fromOfCaption ofCaption: String) -> String {
        let target = ofCaption.hasPrefix("of ") ? String(ofCaption.dropFirst(3)) : ofCaption
        guard let spaceIndex = target.firstIndex(of: " ") else { return "" }
        return String(target[target.index(after: spaceIndex)...])
    }

    /// `dailyGap - delivered`, both parsed straight out of the SAME two
    /// strings the progress figures already render — comma-formatted
    /// integers in, a comma-formatted integer out, clamped so a fully
    /// (or over-) delivered day never reads a negative undelivered amount.
    private static func undeliveredAmount(delivered: String, ofCaption: String) -> String {
        let numberFormatter = NumberFormatter()
        numberFormatter.numberStyle = .decimal
        let deliveredValue = numberFormatter.number(from: delivered)?.doubleValue ?? 0
        let target = ofCaption.hasPrefix("of ") ? String(ofCaption.dropFirst(3)) : ofCaption
        let targetNumberString = target.firstIndex(of: " ").map { String(target[..<$0]) } ?? target
        let targetValue = numberFormatter.number(from: targetNumberString)?.doubleValue ?? 0
        return Int(max(0, targetValue - deliveredValue)).formatted()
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
                refresh()
                #if DEBUG
                // Session-screen verification hand-off (was the dashboard's).
                if ProcessInfo.processInfo.environment["TITHE_SESSION_PHASE"] == "setup" {
                    showingSetup = true
                }
                #endif
            }
            .onChange(of: homeScenePhase) { _, newPhase in
                // Returning from Safari (charity settle) or any background →
                // active cycle refreshes the record so it reflects the world.
                if newPhase == .active { refresh() }
            }
            .onChange(of: sessionService.phase) { oldPhase, newPhase in
                handlePhaseChange(from: oldPhase, to: newPhase)
            }
            .task { evaluateUpsell() }
            .onChange(of: subscriptionService.isInTrial) { _, inTrial in
                // Fallback: if .task fired before setup() completed, trigger
                // the upsell once isInTrial updates (dashboard's own note).
                if inTrial { evaluateUpsell() }
            }
            .fullScreenCover(isPresented: $showingSetup) { setupCover }
            .fullScreenCover(isPresented: activeCoverBinding) { activeCover }
            .fullScreenCover(isPresented: terminalCoverBinding) { terminalCover }
            .fullScreenCover(isPresented: $showUpsellModal) { upsellCover }
            .sheet(isPresented: $showSavePresetSheet) { savePresetSheet }
            .sheet(isPresented: $isPresentingDebtSettle) { debtSettleMiniSheet }
            .fullScreenCover(isPresented: $isPresentingDebtSettleDeck) { debtSettleDeck }
            .fullScreenCover(item: $consequenceStandingContent) { content in
                ConsequenceStandingView(content: content) {
                    consequenceStandingContent = nil
                }
            }
            .fullScreenCover(isPresented: lapsedCoverBinding) { lapsedCover }
            .navigationDestination(isPresented: $showLedgerFromReceipt) { LedgerView() }
            .navigationDestination(isPresented: $showLedgerFromLine) { LedgerView() }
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
            TimelineView(.everyMinute) { context in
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
            }
        }
    }

    // MARK: - Act I hero (the one switch — renders heroKind's answer)

    @ViewBuilder
    private func heroContent(for kind: HomeHeroKind, now: Date) -> some View {
        switch kind {
        case .repair:
            // §8.22 Repair, node-verbatim (Task 11 Step 3 — dated correction
            // of Task B3's original choice, see `CopyBank.Home`'s own doc:
            // `hsFailure` carries ONE fixed eyebrow/headline/body regardless
            // of failure type; `ScreenTimeFailure`'s per-bucket detail stays
            // reserved for surfaces that need it, e.g. Screen7's priming
            // flow, untouched by this change).
            HomeRepairHero(
                headline: CopyBank.Home.failureHeadline,
                bodyText: CopyBank.Home.failureBody,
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
                    ctaTitle: Self.obligationCTATitle(record: record, unlinked: unlinked),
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
                    note: capability.map(CopyBank.Obligation.capabilityLine) ?? CopyBank.Home.pendingWatchingLine,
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
                        Button {
                            isPresentingDebtSettle = true
                        } label: {
                            HomeStandingCard(standing: alertCard)
                        }
                        .buttonStyle(.plain)
                    }
                    ForEach(Array(cards.enumerated()), id: \.offset) { _, standing in
                        // 2026-09-01 §L.1: the comp's own "`.carried`/`.settled`
                        // stay non-interactive" note (above, on the alert card)
                        // is superseded here — the All-Flows authority adds
                        // dedicated destination screens for these two states
                        // (conseqActive/conseqCompleted, register §L), and
                        // Task 7 routes their tap there. See
                        // `standingDestination(for:debt:now:)`.
                        Button {
                            consequenceStandingContent = Self.standingDestination(
                                for: standing, debt: storedDebt, now: now
                            )
                        } label: {
                            HomeStandingCard(standing: standing)
                        }
                        .buttonStyle(.plain)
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
    private var activeAppCount: Int? {
        guard let selection = BlockedApps.persistedSelection else { return nil }
        let count = selection.applicationTokens.count
        return count > 0 ? count : nil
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
        let surface = ObligationSurface.resolve(records: obligationRecords, now: now)
        if case .settledRecede(let r, _) = surface,
           AppGroup.defaults.bool(forKey: "tithe.witness.recedeDismissed.\(r.id.uuidString)") {
            return .none
        }
        return surface
    }

    /// True only for `.lapsed` (Tabs & Surfaces Task 8) — the ONE predicate
    /// `lapsedCoverBinding` keys off, pulled out as a pure `static func` so
    /// it is table-testable without a render pass, same convention
    /// `standingDestination` above already establishes. The named mutant
    /// this guards: widening the case match to `.outstanding` as well
    /// (e.g. `case .outstanding, .lapsed:`) would make the full-screen
    /// escalation fire for a record that has NOT yet missed its window —
    /// `HomeViewTests` pins both directions (a `.lapsed` surface answers
    /// true, an `.outstanding` one answers false) so that mutant dies.
    static func isLapsed(_ surface: ObligationSurface) -> Bool {
        if case .lapsed = surface { return true }
        return false
    }

    /// Deterministic precedence between the two automatic full-screen covers
    /// (dated scope addition 2, Task 11, 2026-09-01, from Task 8's review):
    /// `activeCoverBinding` and `lapsedCoverBinding` are independent
    /// `fullScreenCover`s on the same view (`body`, below), each keyed off
    /// its own condition. A `.pending` record can age into `.lapsed` while a
    /// still-running session keeps `phase.isActive == true` (foreground
    /// maintenance can lapse a window mid-session — the exact seam
    /// `HomeStateResolver`'s own doc comment names). If both flip true in the
    /// same render pass, which one SwiftUI actually presents is a race, not
    /// a rule.
    ///
    /// RULING: the session cover wins. This is not a new judgment call — it
    /// is `HomeStateResolver.resolve`'s own ranking, read literally: rank 2
    /// (`.outstandingAction`, which `.lapsed` feeds) only fires
    /// `if !i.sessionActive`; rank 3 (`.active`) is reached precisely when a
    /// session is running, REGARDLESS of a lapsed/outstanding obligation —
    /// the resolver's own comment states why: "a gating obligation never
    /// displaces the RUNNING session: it gates the NEXT one... The End-early
    /// control must survive." A lapsed obligation does not lose anything by
    /// waiting — `lapsedCoverHidden` stays false, so the ONLY effect of
    /// suppression here is that the escalation presents on the very next
    /// render pass where the session cover is no longer showing (the phase
    /// leaves `.active`, or the member dismisses it). Nothing is lost; the
    /// escalation simply waits its turn, exactly as the resolver's own hero
    /// already does for the page state.
    ///
    /// Pulled out as a pure `static func`, same convention `isLapsed` and
    /// `standingDestination` already establish, so the race is
    /// table-testable without constructing a live `HomeView` render pass.
    static func lapsedCoverShouldShow(
        surface: ObligationSurface,
        sessionCoverShowing: Bool,
        lapsedCoverHidden: Bool
    ) -> Bool {
        isLapsed(surface) && !lapsedCoverHidden && !sessionCoverShowing
    }

    /// The unlinked/cause-aware CTA verb — ONE computation shared by the
    /// inline `HomeOutstandingHero` card (`.outstanding` case above) and
    /// `LapsedObligationView`'s full-screen escalation (Task 8), so the two
    /// surfaces can never disagree about what tapping the primary pill
    /// does. Lapsed-ness itself does not change the verb — only
    /// unlinked/cause do — which is why this takes `record`/`unlinked`,
    /// not the surface case.
    static func obligationCTATitle(record: ConsequenceRecord, unlinked: Bool) -> String {
        if unlinked { return CopyBank.Obligation.linkCTA }
        if record.method == .cause { return CopyBank.Obligation.giveCTA }
        return CopyBank.Obligation.claimCTA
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

    @MainActor
    private func applyObligationResult(_ result: SettlementService.SettleResult) {
        obligationWorking = false
        switch result {
        case .settled, .attested, .notEligible:
            break   // the store re-resolve renders the truth
        case .pendingWitness:
            // The capability of the check that just ran — shown for this
            // render only (Ruling C: nothing survives a foreground).
            lastCheckCapability = settlementService.lastWitnessCapability
        case .withdrawn:
            obligationNotice = CopyBank.Obligation.withdrawnNotice
        case .needsRelink:
            obligationNotice = CopyBank.Obligation.linkInstruction
        case .failed:
            obligationNotice = CopyBank.Obligation.checkFailedNotice
        case .attestationRefused:
            // The witness can operate; the card simply keeps watching.
            lastCheckCapability = .available
        case .awaitingDonation:
            break   // the charity round trip owns its own surface
        }
        refresh()
    }

    private func dismissRecede(_ record: ConsequenceRecord) {
        AppGroup.defaults.set(true, forKey: "tithe.witness.recedeDismissed.\(record.id.uuidString)")
        refresh()
    }

    private func beginSetupFlow() {
        TitheHaptics.action()
        sessionService.beginSetup()
        showingSetup = true
    }

    // MARK: - Data loading (dashboard cadence: appear + foreground)

    func refresh() {
        let store = ConsequenceStore()
        // A ledger that exists but cannot be decoded must never read as a
        // clean slate — the isUnreadable read is what keeps §8.19 true.
        ledgerUnreadable = store.isUnreadable
        unsettledTotal = store.outstandingTotal()
        unsettledCount = store.outstandingDollarCount()
        obligationRecords = store.loadAll()   // the surface's one input (Slice 5)
        // Self-heals the escalation's dismiss-suppression (Task 8) once the
        // obligation stops being lapsed — see `lapsedCoverHidden`'s own doc
        // comment for why this can't just stay hidden forever.
        if lapsedContext == nil { lapsedCoverHidden = false }

        storedDebt = FitnessDebtManager.loadStoredDebt()
        if storedDebt != nil {
            // The standing card states delivered-against-owed; refresh the
            // day values it reads. Guarded inside the service.
            Task { await healthKit.refreshAll() }
        }

        let schedules = (try? modelContext.fetch(FetchDescriptor<SchemaV4.FocusSchedule>())) ?? []
        upcoming = Self.nextUpcoming(slots: schedules.map(Self.slot(from:)), now: Date())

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

private extension HomeView {

    /// Build 24 (founder ruling): the session cover is DISMISSIBLE — a
    /// running session no longer locks the member out of the app. Dismissing
    /// hides the cover only; the session, shields, and timer continue. The
    /// active hero's "View terms" returns the member to the cover, and any
    /// phase change out of `.active` resets the suppression.
    ///
    /// Read by `lapsedCoverBinding` too (dated scope addition 2, Task 11,
    /// 2026-09-01, from Task 8's review) — see that binding's own doc for
    /// the precedence this establishes between the two automatic covers.
    private var sessionCoverShowing: Bool {
        sessionService.phase.isActive && !sessionCoverHidden
    }

    var activeCoverBinding: Binding<Bool> {
        Binding(
            get: { sessionCoverShowing },
            set: { shown in
                if !shown && sessionService.phase.isActive { sessionCoverHidden = true }
            }
        )
    }

    var terminalCoverBinding: Binding<Bool> {
        Binding(get: { sessionService.phase.isTerminal }, set: { _ in })
    }

    // MARK: - obLapsed full-screen escalation (Tabs & Surfaces Task 8)
    //
    // Fires automatically whenever `ObligationSurface.resolve` answers
    // `.lapsed` — the plan's own framing: "already the `.outstandingAction`
    // Home state per `HomeStateResolver` — this task's screen IS the
    // `.outstandingAction` hero's lapsed-specific full-screen cover, not a
    // new resolver arm." `HomeStateResolver`/`heroKind(for:)` are UNTOUCHED;
    // the inline `HomeOutstandingHero` card underneath keeps rendering
    // exactly as it did before this task (Screen Interrogation: dismissing
    // this cover reveals that same card, not a blank Home).

    /// The lapsed record and its `othersCount`, or nil when the surface is
    /// not `.lapsed` right now — the ONE place this task reads the surface
    /// for cover purposes, so the binding and the cover content can never
    /// disagree about whether a lapsed record exists.
    private var lapsedContext: (record: ConsequenceRecord, others: Int)? {
        guard case .lapsed(let record, let others) = obligationSurface(now: Date()) else { return nil }
        return (record, others)
    }

    /// See `Self.lapsedCoverShouldShow`'s own doc for the precedence rule
    /// against `activeCoverBinding` (dated scope addition 2, Task 11).
    var lapsedCoverBinding: Binding<Bool> {
        Binding(
            get: {
                Self.lapsedCoverShouldShow(
                    surface: obligationSurface(now: Date()),
                    sessionCoverShowing: sessionCoverShowing,
                    lapsedCoverHidden: lapsedCoverHidden
                )
            },
            set: { shown in if !shown { lapsedCoverHidden = true } }
        )
    }

    /// Defensive arrival (Screen Interrogation): if `lapsedContext` is nil
    /// at the moment this closure evaluates — a state race between the
    /// binding's `get` and this render, since both call the same pure
    /// `obligationSurface(now:)` at slightly different instants — this
    /// renders nothing rather than force-unwrapping into a crash. The
    /// binding will resolve `false` on the very next render pass and the
    /// cover tears itself down.
    @ViewBuilder
    var lapsedCover: some View {
        if let context = lapsedContext {
            let unlinked = context.record.method == .future && !settlementService.hasLinkedDestination
            LapsedObligationView(
                ctaTitle: Self.obligationCTATitle(record: context.record, unlinked: unlinked),
                isWorking: obligationWorking,
                primaryAction: { obligationPrimaryAction(record: context.record, unlinked: unlinked) },
                // Same "View details" destination the inline card's own
                // unlinked path already uses (`obligationPrimaryAction`) —
                // ONE flag, ONE Ledger `navigationDestination`, never a
                // second parallel route. `showLedgerFromLine`'s own
                // `navigationDestination` is attached to `homeSurface`, NOT
                // to this cover — so this action ALSO dismisses the cover
                // (`lapsedCoverHidden = true`) in the same update, the exact
                // shape the `.navigationDestination(isPresented:
                // $showLedgerFromReceipt)` hand-off from `ReceiptView`
                // (also a `fullScreenCover`) already establishes: the
                // destination only becomes reachable once the surface
                // presenting the trigger is itself out of the way.
                viewDetails: {
                    lapsedCoverHidden = true
                    showLedgerFromLine = true
                },
                onDismiss: { lapsedCoverHidden = true }
            )
        }
    }

    var setupCover: some View {
        // Task 7 of the core-loop rebuild (spec §5): the setup cover now
        // hosts the three-step flow (sessionSetup → commitPaths →
        // commitReview) instead of `SessionSetupView` directly. The four
        // environment objects are unchanged — `SetupFlowView`'s child steps
        // read them exactly as `SessionSetupView` always has.
        SetupFlowView()
            .environmentObject(sessionService)
            .environmentObject(onboardingState)
            .environmentObject(focusAuthService)
            .environmentObject(calendarService)
    }

    var activeCover: some View {
        ActiveSessionView()
            .environmentObject(sessionService)
            .environmentObject(onboardingState)
            .interactiveDismissDisabled(true)
    }

    /// The early-exit terminal is the money receipt (16); all other terminals
    /// keep the acknowledgment screen. The method guard is load-bearing
    /// (audit 2026-07-31, Area 2): three FITNESS paths also land
    /// `phase == .earlyExit`, and without it a fitness member got the money
    /// receipt with step goals summed as dollars.
    @ViewBuilder
    var terminalCover: some View {
        if sessionService.phase == .earlyExit && onboardingState.selectedMethod != .wellbeing {
            ReceiptView()
                .environmentObject(sessionService)
                .environmentObject(onboardingState)
        } else {
            SessionCompleteView()
                .environmentObject(sessionService)
                .environmentObject(onboardingState)
        }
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

    // MARK: - Debt settle flow (Task 4: mini sheet -> DebtSettleView)

    /// The comp's `settleSheetOpen` (Task 4, `DebtSettleMiniSheet`). Guards
    /// on `storedDebt` rather than force-unwrapping: the sheet can only be
    /// presented from a tap on the alert card, which only renders while
    /// `storedDebt` is non-nil and past the Day-10 threshold, but a defensive
    /// nil here renders nothing rather than crash if that invariant ever
    /// drifts.
    @ViewBuilder
    private var debtSettleMiniSheet: some View {
        if let debt = storedDebt {
            DebtSettleMiniSheet(
                daysCarried: Self.daysCarried(debt, now: Date()),
                remainingText: LedgerNarrative.movementPhrase(
                    goalType: debt.goalType, amount: debt.remainingDeficit
                ),
                keepAccruing: {
                    // Comp: `closeSettleSheet` — dismiss only, no state change.
                    isPresentingDebtSettle = false
                },
                settleAnotherWay: {
                    // Comp: `settleProceed` — close this sheet, open the deck.
                    isPresentingDebtSettle = false
                    isPresentingDebtSettleDeck = true
                }
            )
            .presentationDetents([.height(340)])
            .presentationDragIndicator(.hidden)
        }
    }

    /// `DebtSettleView`'s full deck (Task 4) — the mini sheet's "Settle
    /// another way" destination.
    @ViewBuilder
    private var debtSettleDeck: some View {
        if let debt = storedDebt {
            DebtSettleView(debt: debt)
                .environmentObject(onboardingState)
        }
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
