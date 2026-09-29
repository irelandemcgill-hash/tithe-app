import Foundation

// MARK: - RedesignHomeMapping
//
// Part 2 plan 4, Task 1 (G2, G3, G10; rulings H3, H4, H5, H8). The shipped `HomeStateResolver`
// answers which of the eleven states Home is in; the redesign screens render
// `RedesignHomeState` and `RedesignHomeContent`. This is the one place the two meet: a
// case-for-case rename of the state and the standing, and the eleven display strings built from
// the values the shipped heroes already read, through the shipped formatters. Pure, no clock of
// its own (`now` is a parameter), pinned row by row in `RedesignHomeMappingTests`.
//
// Lives in `Integration/`, not in a screen file: `HomeScreensPinTests
// .testPhase5ScreensNeverReferenceTheShippedHomeStateMachine` keeps the four redesign Home files
// clear of the shipped types, and this file is where that reference is allowed.
enum RedesignHomeMapping {

    // MARK: - state and standing (pure mirrors, `integration-recon.md:263-267`)

    static func state(_ shipped: HomeState) -> RedesignHomeState {
        switch shipped {
        case .shieldFailure: return .shieldFailure
        case .outstandingAction: return .actionOutstanding
        case .active: return .sessionActive
        case .startingSoon: return .startingSoon
        case .reclaimed: return .justReclaimed
        case .transferPending: return .transferPending
        case .transferSettled: return .transferSettled
        case .upcoming: return .upcomingRelevant
        case .idle: return .idle
        case .empty: return .empty
        case .unreadable: return .unreadable
        }
    }

    static func standing(_ shipped: FitnessStandingKind) -> RedesignFitnessStanding {
        switch shipped {
        case .none: return .none
        case .carried: return .carried
        case .alert: return .alert
        case .settled: return .settled
        }
    }

    // MARK: - header (ruling H3)

    /// "Saturday 26 September": the header is the date alone, `EEEE d MMMM` in the member's locale
    /// (uppercased at render).
    static func dateLabel(now: Date, locale: Locale = .current, calendar: Calendar = .current) -> String {
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.calendar = calendar
        formatter.dateFormat = "EEEE d MMMM"
        return formatter.string(from: now)
    }

    // MARK: - content (ruling H4)

    /// The values the shipped heroes read, gathered by the flow from the same sources
    /// (`HomeView.swift`'s own accessors) and handed here as data. Nil means "no truthful value",
    /// never zero.
    struct Sources: Equatable {
        /// `metricModel(from:)?.value` — nil when there is no history.
        var reclaimedThisMonth: String?
        /// `metricModel(from:)?.comparison` — nil unless both months have data.
        var reclaimedComparison: String?
        /// `activeEndText` ("11:00 AM"); nil when the phase carries no scheduled end.
        var activeEndTime: String?
        /// `sessionService.remainingSeconds`.
        var remainingSeconds: Int
        /// `activeAppCount` — nil when the persisted selection has no tokens (never "0 apps").
        var appCount: Int?
        /// `futureStakeText` — Future members with a stake only.
        var stake: String?
        /// The outstanding record's `amountOrGoal`.
        var outstandingAmount: Double?
        /// U-12 (UX audit group 3, PROPOSAL 2026-09-20). "N days left to move it.", computed at
        /// the call site the same way `carriedWindowLabel` above is (`Self.daysLeftToMoveLabel`
        /// through `ObligationPolicy.windowCloses(for:)`), Future path only — `nil` for
        /// Philanthropy/Fitness/no-record, and then the line is absent (Do-NOT #8).
        var outstandingWindowLabel: String?
        /// The time reclaimed before the early exit that raised the outstanding record, joined
        /// from the session that ended at the record's `triggeredAt` (ruling H8); nil when no
        /// session matches, and then the figure is not drawn.
        var outstandingReclaimedSeconds: Int?
        /// The receded record's `amountOrGoal`.
        var settledAmount: Double?
        /// `alertStanding(debt:).remainingText` ("1,500 steps") for the Day-7 card.
        var carriedRemaining: String?
        /// `RedesignObligationMapping.carriedWindowLabel(days:)` for the same Day-7 card's
        /// sub-line; nil when there is no carried debt to name a window for.
        var carriedWindowLabel: String?
        /// `HabitsService.unmarkedTodayCount()`; nil when habits are not bound.
        var boundHabitsLeft: Int?
        /// Fix plan A Task 2 (row A4): today's delivered count against the daily obligation, for
        /// the carried standing card the earn-back days 0 to 6 draw. Nil when there is no carried
        /// debt, or it has escalated past the Day-7 threshold (the alert card takes over) — the
        /// SHIPPED `HomeView.standingCards` owns that predicate and the flow passes its answer.
        var carriedProgress: CarriedProgress?
        /// The same card's window, in whole days (`HomeView.carriedDaysRemaining(endDate:now:)`).
        var carriedDaysRemaining: Int?
        /// Fix plan A Task 2 (row A5): the next scheduled session, when one is far enough out
        /// that `.upcomingRelevant` is the state. Nil otherwise, and the cell is absent.
        var upcoming: Upcoming?
        /// Home gift card (plan 2026-09-21-home-gift-card, Task 1; STAGED, unlanded). The method
        /// of the record the outstanding or settled card states, from the same resolved surface
        /// that supplies `outstandingAmount` / `settledAmount`. Nil when no record is surfaced.
        var obligationMethod: TitheMethod?
        /// Task 4b (step 2 rulings, addendum 36; D6). The ONE destination string every
        /// destination line on Home states, resolved once per render by the flow through
        /// `DestinationNaming.destination(method:causeName:linkedAccountName:memberName:)`.
        /// Defaults to the rulings' own fallback, never to "Future" or "your savings".
        var destination: String
        /// Step 2, Task 9. The destination of the member's CURRENT path, for H3's stake cell
        /// (P-101): `DestinationNaming.destination` over `onboardingState.selectedMethod`, where
        /// `destination` above takes the surfaced record's method.
        var stakeDestination: String
        /// Step 2, Task 8 (P-108). `recordComparisonLine(...)` over the month's narrative; nil
        /// unless both months have data.
        var recordComparison: String?
        /// Step 2, Task 12. H11's module cells, `redirects(records:now:destination:)` over the
        /// records the flow already holds; empty when no record this month has a figure.
        var redirectCells: [RedirectCell]
        /// Step 2, Task 12. Clarity's weekday pattern line (`PatternsEngine.weekdayPatternCopy`
        /// through `RedesignClarityMapping.insights`), nil when the engine has none.
        var insightLine: String?

        init(reclaimedThisMonth: String? = nil, reclaimedComparison: String? = nil, activeEndTime: String? = nil,
             remainingSeconds: Int = 0, appCount: Int? = nil, stake: String? = nil, outstandingAmount: Double? = nil,
             outstandingWindowLabel: String? = nil,
             outstandingReclaimedSeconds: Int? = nil, settledAmount: Double? = nil, carriedRemaining: String? = nil,
             carriedWindowLabel: String? = nil, boundHabitsLeft: Int? = nil,
             carriedProgress: CarriedProgress? = nil, carriedDaysRemaining: Int? = nil, upcoming: Upcoming? = nil,
             obligationMethod: TitheMethod? = nil,
             destination: String = DestinationNaming.noAccountFallback,
             stakeDestination: String = DestinationNaming.noAccountFallback,
             recordComparison: String? = nil,
             redirectCells: [RedirectCell] = [],
             insightLine: String? = nil) {
            self.reclaimedThisMonth = reclaimedThisMonth
            self.reclaimedComparison = reclaimedComparison
            self.activeEndTime = activeEndTime
            self.remainingSeconds = remainingSeconds
            self.appCount = appCount
            self.stake = stake
            self.outstandingAmount = outstandingAmount
            self.outstandingWindowLabel = outstandingWindowLabel
            self.outstandingReclaimedSeconds = outstandingReclaimedSeconds
            self.settledAmount = settledAmount
            self.carriedRemaining = carriedRemaining
            self.carriedWindowLabel = carriedWindowLabel
            self.boundHabitsLeft = boundHabitsLeft
            self.carriedProgress = carriedProgress
            self.carriedDaysRemaining = carriedDaysRemaining
            self.upcoming = upcoming
            self.obligationMethod = obligationMethod
            self.destination = destination
            self.stakeDestination = stakeDestination
            self.recordComparison = recordComparison
            self.redirectCells = redirectCells
            self.insightLine = insightLine
        }
    }

    /// The three facts the shipped `HomeView.carriedStanding` reads, as data. The unit noun is
    /// NOT carried here: it is derived from the goal type through `LedgerNarrative.movementUnit`,
    /// the one metric-to-noun mapping in the app, exactly as the shipped card derives it.
    struct CarriedProgress: Equatable {
        var delivered: Double
        var target: Double
        var goalType: FitnessGoalType?
    }

    /// The scheduled session the upcoming cell states: when it starts and ends, nothing else.
    /// Step 2, Task 12 (Task 11 review): `amount` and `pathName`, the retired note's two halves,
    /// are deleted with the note; the card is two lines (the board, her v2).
    struct Upcoming: Equatable {
        var start: Date
        var end: Date
    }

    /// The eleven display strings. An empty string means "absent": the screens omit the tile,
    /// figure or line it names rather than drawing a zero or a placeholder (`05-home.md`: "Empty
    /// modules disappear"). Every figure goes through the shipped formatter that renders it on
    /// the shipped Home today.
    static func content(_ s: Sources) -> RedesignHomeContent {
        // Step 2, Task 10: H3's figure is time left, so it rounds UP to the minute (the S5 dial's
        // `timeLeftLabel`); a running shield never reads "0m left to reclaim".
        let remaining = RedesignSessionLoopMapping.timeLeftLabel(seconds: s.remainingSeconds)
        return RedesignHomeContent(
            outstandingReclaimedLabel: s.outstandingReclaimedSeconds.map { LedgerNarrative.formatDuration(seconds: max(0, $0)) } ?? "",
            outstandingAmountLabel: s.outstandingAmount.map(LedgerNarrative.formatDollars) ?? "",
            outstandingWindowLabel: s.outstandingWindowLabel ?? "",
            // `Screen13`-style precedent: the shipped active hero's own sentence
            // (`CopyBank.Home.activeHeadlineFormat`, `HomeView.swift:704-707`), the end time when
            // the phase carries one, else the remaining duration.
            // Step 2, Task 9: the narrow no-break space Foundation puts before the meridiem is a
            // plain space, as `attestedValue` and `reclaimedSubLine` normalise theirs (capture:
            // "Protected until 2:03PM." drew the two runs touching).
            activeHeadline: String(format: CopyBank.Home.activeHeadlineFormat,
                                   s.activeEndTime.map { $0.replacingOccurrences(of: "\u{202F}", with: " ") } ?? remaining),
            activeRemainingLabel: remaining,
            appsShieldedLabel: s.appCount.map { String(format: Copy.appsFormat, $0) } ?? "",
            futureIfEndedLabel: s.stake ?? "",
            boundHabitsCountLabel: s.boundHabitsLeft.map(String.init) ?? "",
            settledFigureLabel: s.settledAmount.map(LedgerNarrative.formatDollars) ?? "",
            carriedRemainingLabel: s.carriedRemaining ?? "",
            carriedWindowLabel: s.carriedWindowLabel ?? "",
            reclaimedThisMonthLabel: s.reclaimedThisMonth ?? "",
            reclaimedComparisonLabel: s.reclaimedComparison ?? "",
            // Fix plan A Task 2 (row A4, ruling R-D). The shipped card's own composition, line
            // for line (`HomeView.swift:613-627`): the delivered count through `Int.formatted()`,
            // the obligation through `LedgerNarrative.movementPhrase` so the unit noun has one
            // source, both inside `CopyBank.Home.carriedProgressFormat`.
            //
            // Step 2, Task 12 (the board's H11 Carried): the same words on two lines, "7,000 of
            // 10,000" and "steps delivered". The unit moves from the end of the figure line to the
            // head of the delivered line; `LedgerNarrative.movementUnit` is still its one source.
            carriedProgressLabel: s.carriedProgress.map {
                String(format: CopyBank.Home.carriedProgressFormat,
                       Int(max(0, $0.delivered)).formatted(),
                       Int(max(0, $0.target)).formatted())
            } ?? "",
            // A target of zero cannot divide. 0 is the ABSENT fraction, not a rendered one: the
            // card itself is gated on the label, so the track never draws alone.
            carriedProgressFraction: s.carriedProgress.map { $0.target > 0 ? max(0, $0.delivered) / $0.target : 0 } ?? 0,
            carriedDaysRemainingLabel: s.carriedDaysRemaining.map {
                String(format: CopyBank.Home.carriedWindowFormat, "\($0)",
                       $0 == 1 ? CopyBank.Home.windowDayNoun : CopyBank.Home.windowDaysNoun)
            } ?? "",
            // Fix round 1 (ruling R-AB). The card's two fixed words come from the shipped bank
            // and travel as data; the screen file mints neither. They are supplied only when
            // there IS a carried standing, so an absent module stays empty end to end.
            carriedDeliveredLabel: s.carriedProgress.map {
                LedgerNarrative.movementUnit(goalType: $0.goalType) + " " + CopyBank.Home.deliveredCaption
            } ?? "",
            carriedEyebrowLabel: s.carriedProgress.map { _ in CopyBank.Home.carriedLabel } ?? "",
            // Fix plan A Task 2 (row A5, rulings R-C and R-X). CORRECTED 2026-09-15 (fix round
            // 1): round 0 took the title from the SHIPPED `HomeView.upcomingTimeLine`, which
            // renders "7:38 – 9:38 PM" — an interval with NO DAY. R-C's fallback was written the
            // other way round and the review found it inverted: the relevance window is 24 hours
            // (`HomeView.upcomingRelevanceWindow`), so a bare clock time cannot say WHICH day the
            // session is, and "8:00 PM" for a session tomorrow night is a line that misleads. The
            // prototype's own shape carries the day — `Tithe Commit Flow.dc.html:113-117`,
            // `'Thursday 20:00 to ' + end + ':00'` — and that is what this renders.
            upcomingTitle: s.upcoming.map { upcomingTitle(start: $0.start, end: $0.end) } ?? "",
            // Home gift card (plan 2026-09-21-home-gift-card, Task 1; STAGED, unlanded). A gift is
            // a `.cause` record and nothing else; Future, and no record at all, draw Future's
            // words as before. The gift's words themselves are PROPOSED, not approved.
            obligationIsGift: s.obligationMethod == .cause,
            destination: s.destination,
            stakeDestination: s.stakeDestination,
            recordComparisonLabel: s.recordComparison ?? "",
            redirectCells: s.redirectCells,
            insightLine: RedesignClarityMapping.insights(patternLine: s.insightLine).first?.line ?? ""
        )
    }

    // MARK: - H11's "Where it redirects" (step 2, Task 12)

    /// The module's cells, read from the consequence records and never entered by hand (her H11
    /// ruling). Pure and read-only: the records are the ones `HomeView` already loads for the
    /// obligation surface (`ConsequenceStore().loadAll()`), and each record's state is
    /// `ObligationPolicy.state(of:now:)`'s own answer, read and never recomputed.
    ///
    /// - Verified (P-109): money records the policy reads `.verified` (settled with no attestation:
    ///   a witnessed match, or a gift's own round trip), counted in the month they SETTLED; and the
    ///   exit-time gift (T addendum 41, 2026-09-29, superseding fix round 1's Pending reading): the
    ///   record is written only when Every.org's completion redirect returns
    ///   (`ConsequenceService.handleDonationComplete`), the same proof that already makes a settled
    ///   owed gift read Verified, and the ledger and the exit confirm screen already call it
    ///   settled. It reads `.notAnObligation` to the policy (`.completed`, no `settledAt`), so it is
    ///   counted here in the month it was triggered, under the cause.
    /// - Pending (P-110), her P-105 ("Only a matched transfer reads as verified"):
    ///   - money claimed and not yet matched (`.pendingWitness`): every claim OPEN NOW, whatever
    ///     month it was claimed in (fix round 1, controller ruling);
    ///   - money settled on the member's word (`.attested`), in the month it settled;
    /// - Delivered (P-111): steps only (fix round 1, her words "shows steps"): Fitness records with a
    ///   steps goal that was delivered (`outcome == .completed`, the only outcome
    ///   `FitnessConsequenceService.handleGoalMet` writes), in the month they were recorded, summed.
    ///   Other goal types are not drawn in this module. The primary goal only.
    ///
    /// A money cell is keyed by kind AND destination: each record names its own destination
    /// (`destination(record.method)`, the one resolver), so a month that mixes a gift and a savings
    /// transfer draws a cell per destination rather than one figure under one name. A figure of zero
    /// is no cell; no cell is no module. Order: Verified, Pending, then Delivered, each in the order
    /// its destination first appears.
    static func redirects(records: [ConsequenceRecord], now: Date, calendar: Calendar = .current,
                          destination: (TitheMethod) -> String) -> [RedirectCell] {
        guard let month = calendar.dateInterval(of: .month, for: now) else { return [] }
        var verified: [(String, Double)] = []
        var pending: [(String, Double)] = []
        var deliveredSteps: Double = 0
        func add(_ amount: Double, to list: inout [(String, Double)], at name: String) {
            if let i = list.firstIndex(where: { $0.0 == name }) { list[i].1 += amount } else { list.append((name, amount)) }
        }
        for record in records where record.amountOrGoal > 0 {
            switch record.method {
            case .future, .cause:
                let name = destination(record.method)
                switch ObligationPolicy.state(of: record, now: now) {
                case .verified:
                    if let settled = record.settledAt, month.contains(settled) { add(record.amountOrGoal, to: &verified, at: name) }
                case .attested:
                    if let settled = record.settledAt, month.contains(settled) { add(record.amountOrGoal, to: &pending, at: name) }
                case .pendingWitness:
                    add(record.amountOrGoal, to: &pending, at: name)
                case .notAnObligation:
                    if isExitTimeGift(record), month.contains(record.triggeredAt) {
                        add(record.amountOrGoal, to: &verified, at: name)
                    }
                case .outstanding, .lapsed:
                    break
                }
            case .wellbeing:
                guard record.outcome == .completed, record.goalType == .steps,
                      month.contains(record.triggeredAt) else { continue }
                deliveredSteps += record.amountOrGoal
            }
        }
        func money(_ kind: RedirectCell.Kind, _ list: [(String, Double)]) -> [RedirectCell] {
            list.filter { $0.1 > 0 }.map {
                RedirectCell(kind: kind, figure: LedgerNarrative.formatDollars($0.1),
                             line: String(format: HomeRedirectsModule.Copy.destinationFormat, $0.0))
            }
        }
        let fitness = deliveredSteps > 0
            ? [RedirectCell(kind: .delivered, figure: LedgerNarrative.movementPhrase(goalType: .steps, amount: deliveredSteps),
                            line: HomeRedirectsModule.Copy.stepsSource)]
            : []
        return money(.verified, verified) + money(.pending, pending) + fitness
    }

    /// The exit-time gift's shape as `ConsequenceService` writes it (donation completion): a
    /// `.cause` record, `.completed`, never settled. Read only; the policy's own state is untouched.
    static func isExitTimeGift(_ record: ConsequenceRecord) -> Bool {
        record.method == .cause && record.outcome == .completed && record.settledAt == nil
    }

    /// Ruling R-X. The prototype's own shape for the upcoming cell's title
    /// (`Tithe Commit Flow.dc.html:113-117`): weekday, start, "to", end. Not a new member-facing
    /// string — R-C settles it as the prototype's, composed here exactly as the markup composes
    /// it.
    ///
    /// **The one recorded divergence.** The markup's clock is 24-hour ("Thursday 20:00 to
    /// 22:00"); this renders the member's own locale short time style, so en_US reads "Thursday
    /// 7:38 PM to 9:38 PM". The prototype's 24-hour clock is a design-tool locale artefact, not
    /// copy (ruling R-X), and a hard-coded 24-hour clock would be the app's only one.
    ///
    /// **Why the day is required, and why the shipped formatter could not supply the title.**
    /// `HomeView.upcomingTimeLine` renders an interval with no day at all. Home surfaces an
    /// upcoming session for a full 24 hours (`HomeView.upcomingRelevanceWindow`), so a clock time
    /// alone genuinely cannot say which day it is — that is the defect the review found, not a
    /// style preference. The shipped card's own line is unchanged; this states the same session
    /// with the fact the shipped line omits.
    static func upcomingTitle(start: Date, end: Date,
                              locale: Locale = .current, calendar: Calendar = .current) -> String {
        let weekday = DateFormatter()
        weekday.locale = locale
        weekday.calendar = calendar
        weekday.setLocalizedDateFormatFromTemplate("EEEE")
        let clock = DateFormatter()
        clock.locale = locale
        clock.calendar = calendar
        clock.dateStyle = .none
        clock.timeStyle = .short
        return String(format: Copy.upcomingTitleFormat,
                      weekday.string(from: start), clock.string(from: start), clock.string(from: end))
    }

    // MARK: - the Commit Flow variants (ruling H5)

    /// "You start reclaiming in 20 minutes." — the frame's sentence with the live countdown.
    static func soonHeroLine(minutes: Int) -> String {
        let m = max(0, minutes)
        return String(format: Copy.soonHeroFormat, "\(m) " + (m == 1 ? Copy.minuteNoun : Copy.minutesNoun))
    }

    /// "14 apps will be shielded until 22:00." — nil when the slot has no countable apps (the
    /// frame's second line is then omitted, never "0 apps").
    static func soonSubLine(appCount: Int?, endTime: String) -> String? {
        guard let appCount, appCount > 0 else { return nil }
        return String(format: Copy.soonSubFormat, "\(appCount) " + (appCount == 1 ? Copy.appNoun : Copy.appsNoun), endTime)
    }

    /// "1h 30m came back to you." — the frame's sentence with the session's real duration.
    /// Step 2, Task 9: her durations rule ("Durations read "1h 27m", or "42m" under an hour") and
    /// the board's H5 ("1 hour 30 minutes" became "1h 30m") replace the prose units ("38
    /// minutes") this read before. `TitheType.fmtDur`, the house duration. Under a minute reads
    /// "1m": the sentence names what came back, and a session that ran seconds still came back
    /// (the prose form's rule, kept).
    static func reclaimedHeroLine(durationSeconds: Int) -> String {
        String(format: Copy.reclaimedHeroFormat, TitheType.fmtDur(max(minimumReclaimedSeconds, durationSeconds)))
    }

    /// One minute: the least a "came back to you" sentence states.
    static let minimumReclaimedSeconds = 60

    /// D-1 (copy test, Task 3; FD-85, 2026-09-16). The `after` state's sub line, with the
    /// session's REAL end stamp: `endedAt` is the most recent recorded session's own end
    /// (`SchemaV4.FocusSession.endedAt`, read into `HomeView.redesignSessionStamps`). Nil when
    /// the record carries no stamp — the screen then draws no line at all, exactly as
    /// `attestedValue` leaves `obPending`'s cell empty rather than printing a time that is not
    /// the member's. Before this the screen's own parameter default shipped the prototype's
    /// fixture literal, so every member read the same fabricated clock.
    ///
    /// The clock is formatted the way `attestedValue` formats its own: `.short` in the member's
    /// locale, with Foundation's narrow no-break space before the meridiem normalised to a plain
    /// space (a formatting choice, not copy — the frame's cells use a plain space).
    static func reclaimedSubLine(endedAt: Date?, locale: Locale = .current, calendar: Calendar = .current) -> String? {
        guard let endedAt else { return nil }
        let time = DateFormatter(); time.locale = locale; time.calendar = calendar
        // `DateFormatter` does NOT inherit its zone from the calendar it is given — it falls back
        // to the system zone — so the injected calendar's zone is set explicitly. Behaviour on
        // the live route is unchanged (`calendar` defaults to `.current`); what it buys is a test
        // that pins the clock rather than the simulator's region.
        time.timeZone = calendar.timeZone
        time.timeStyle = .short; time.dateStyle = .none
        let clock = time.string(from: endedAt).replacingOccurrences(of: "\u{202F}", with: " ")
        return String(format: Copy.reclaimedSubFormat, clock)
    }

    // MARK: - obPending (ruling H7) and the outstanding figure (ruling H8)

    /// "On its way to Savings account." — the frame's sentence (`Tithe Commit Flow.dc.html`'s
    /// `isMoved` variant) with the shipped destination label (`onboardingState.destinationType
    /// .label`, the same label the shipped settled hero names).
    static func pendingHeadline(destination: String) -> String {
        String(format: Copy.pendingHeadlineFormat, destination)
    }

    /// Step 2, Task 10 (D4, addendum 36). Which of H7's two forms the surface asks for: the
    /// `attested` bool `ObligationSurface.settledRecede` already carries (`ObligationSurface.swift:11,43`,
    /// `attestedAt != nil`), read and never recomputed. Every other surface answers false.
    static func settledIsAttested(_ surface: ObligationSurface) -> Bool {
        if case .settledRecede(_, let attested) = surface { return attested }
        return false
    }

    /// "Today 9:22 PM" the day the member claimed the transfer, "Thursday 9:22 PM" afterwards;
    /// nil when the record carries no claim stamp (then the cell shows nothing, never a
    /// fabricated time). The frame's own "Today 21:22" is the fixture literal.
    static func attestedValue(claimedAt: Date?, now: Date, locale: Locale = .current, calendar: Calendar = .current) -> String? {
        guard let claimedAt else { return nil }
        let time = DateFormatter(); time.locale = locale; time.calendar = calendar; time.timeStyle = .short; time.dateStyle = .none
        // Recent Foundation puts a narrow no-break space before the meridiem; the frame's cells
        // use a plain space, so the value is normalised to one (a formatting choice, not copy).
        let clock = time.string(from: claimedAt).replacingOccurrences(of: "\u{202F}", with: " ")
        if calendar.isDate(claimedAt, inSameDayAs: now) {
            return String(format: Copy.attestedTodayFormat, clock)
        }
        let day = DateFormatter(); day.locale = locale; day.calendar = calendar; day.setLocalizedDateFormatFromTemplate("EEEE")
        return "\(day.string(from: claimedAt)) \(clock)"
    }

    /// A recorded focus session's end and length, the two facts the H8 join reads.
    struct SessionStamp: Equatable {
        let endedAt: Date
        let durationSeconds: Int
    }

    /// The time reclaimed before the early exit that raised an obligation: the session whose end
    /// sits within `joinWindow` of the record's trigger (the shipped early-exit path stamps both
    /// from the same moment). No match, no figure.
    static let joinWindow: TimeInterval = 120

    static func outstandingReclaimedSeconds(triggeredAt: Date, sessions: [SessionStamp]) -> Int? {
        sessions
            .filter { abs($0.endedAt.timeIntervalSince(triggeredAt)) <= joinWindow }
            .min { abs($0.endedAt.timeIntervalSince(triggeredAt)) < abs($1.endedAt.timeIntervalSince(triggeredAt)) }?
            .durationSeconds
    }

    /// Step 2, Task 8. The founder's H2 rule (rulings 2026-09-29): "The hero is the reclaimed
    /// figure ("1h 30m / reclaimed") when a session ended within the last 120 s. Otherwise the
    /// month's record moves up to become the hero, as on H2b." Her 120 s, measured from `now`.
    static let reclaimedHeroWindow: TimeInterval = 120

    /// The H2 hero figure: the joined session's length (ruling H8, above), and only while the most
    /// recent recorded session ended within `reclaimedHeroWindow` of `now`. Past it, nil: the
    /// figure drops out and the record becomes the hero. Reads the recorded stamps only
    /// (`HomeView.redesignSessionStamps`, SwiftData, read-only); nothing is added to the session
    /// engine.
    ///
    /// `now` is the date of the `TimelineView` entry being drawn: a minute boundary, or the one
    /// extra entry `HomeTimelineSchedule` adds at `reclaimedHeroDeadline` (fix round 1: the minute
    /// cadence alone let the figure stand up to ~179 s). `abs()` because that entry's date can sit
    /// a moment BEFORE the stamp it is judged against: the first render after a session ends is a
    /// minute entry that began before the SwiftData mirror wrote `endedAt`, so the age reads
    /// slightly negative, and a negative age is "just ended", not "no session".
    ///
    /// Fix round 2: STRICT `<`. "Within the last 120 s" is under 120; at exactly 120 s the extra
    /// timeline entry lands (`reclaimedHeroDeadline` is latest + 120), and there the figure must
    /// already be gone, or it would stand until the next minute entry.
    static func outstandingHeroSeconds(triggeredAt: Date, sessions: [SessionStamp], now: Date) -> Int? {
        guard let latest = sessions.map(\.endedAt).max(),
              abs(now.timeIntervalSince(latest)) < reclaimedHeroWindow else { return nil }
        return outstandingReclaimedSeconds(triggeredAt: triggeredAt, sessions: sessions)
    }

    /// Fix round 1 (review finding 1). The moment the H2 hero must roll over to the record: the
    /// latest session's end plus her 120 s, while that moment is still ahead of `now`; nil once it
    /// has passed or with no session. `HomeView` adds it to its minute timeline as one extra entry.
    static func reclaimedHeroDeadline(sessions: [SessionStamp], now: Date) -> Date? {
        guard let latest = sessions.map(\.endedAt).max() else { return nil }
        let deadline = latest.addingTimeInterval(reclaimedHeroWindow)
        return deadline > now ? deadline : nil
    }

    /// Fix round 1 (review finding 2; controller ruling). H2b is the record's WINDOW having passed,
    /// not `ObligationSurface.lapsed`: foreground maintenance (`ObligationPolicy.lapse`) clears a
    /// Future record's `claimedAt`, which turns the surface back to `.outstanding` while the seven
    /// days are long gone. So: the record was lapsed (`lapsedAt`), or its window has passed by
    /// `ObligationPolicy`'s own clock (read-only). A gift past its window reads H2b too (P-114 and
    /// P-99; "Confirm on my word" is offered to it there, FD-130(b)).
    static func outstandingIsLapsed(record: ConsequenceRecord?, now: Date) -> Bool {
        guard let record else { return false }
        return record.lapsedAt != nil || ObligationPolicy.windowHasPassed(for: record, now: now)
    }

    /// P-108, "38h 2m in August": last month's reclaimed time and last month's name, whenever
    /// both months have data (her rule, "Comparison line"). `focusSecondsDelta` is the narrative's
    /// own "both windows have a session" fact (nil otherwise), so last month's total is
    /// `focusSeconds - focusSecondsDelta`. The month is the one before `now`'s, named the way the
    /// narrative names its comparison month (`Period.comparisonName`). Durations read "38h 2m"
    /// (`TitheType.fmtDur`).
    static func recordComparisonLine(focusSeconds: Int, focusSecondsDelta: Int?, now: Date,
                                     calendar: Calendar = .current) -> String? {
        guard let delta = focusSecondsDelta else { return nil }
        let previous = focusSeconds - delta
        guard previous > 0,
              let thisMonth = calendar.dateInterval(of: .month, for: now),
              let previousStart = calendar.date(byAdding: .month, value: -1, to: thisMonth.start) else { return nil }
        let month = LedgerNarrative.Period.month.comparisonName(
            for: DateInterval(start: previousStart, end: thisMonth.start), calendar: calendar)
        return RedesignHomeScreen.recordComparisonLine(duration: TitheType.fmtDur(previous), month: month)
    }

    /// The frame's own sentences and units (`ScreenFixtures.swift` carries the fixture route's
    /// values). Step 2, Task 9: the H5 widget's "moved to Future — pending" is deleted with the
    /// widget (her H5 ruling), and with it the family's one em dash.
    enum Copy {
        static let appsFormat = "%d apps"
        /// P-102 (step 2 rulings, addendum 36; H4). Replaces "You start reclaiming in %@ %@.": the
        /// argument is the whole span ("20 minutes"), so the sentence the member reads is unchanged.
        static let soonHeroFormat = "You start reclaiming in %@."
        /// P-103 (step 2 rulings, addendum 36; H4). Replaces "%@ %@ will be shielded until %@.":
        /// the first argument is the whole count ("14 apps"), the second the end time.
        static let soonSubFormat = "%@ will be shielded until %@."
        static let reclaimedHeroFormat = "%@ came back to you."
        /// D-1 (copy test, Task 3; FD-85, 2026-09-16). The frame's own sentence
        /// (`Tithe Commit Flow.dc.html:526`, "Finished at 21:22.") as the template it always
        /// was: the words are the prototype's, the clock is the member's. Its literal form
        /// stood as `HomeReclaimedScreen.subLine`'s parameter default and shipped 21:22 to
        /// every member; it exists nowhere in the app now.
        static let reclaimedSubFormat = "Finished at %@."
        /// P-104 (step 2 rulings, addendum 36; H6). Already this string; its argument is now the
        /// one resolved destination (`DestinationNaming.destination`), not the destination type.
        static let pendingHeadlineFormat = "On its way to %@."
        static let attestedTodayFormat = "Today %@"
        /// `Tithe Commit Flow.dc.html:113-117` — `'Thursday 20:00 to ' + end + ':00'`, i.e.
        /// weekday, start, "to", end. The prototype's own shape (rulings R-C, R-X).
        static let upcomingTitleFormat = "%@ %@ to %@"
        static let minuteNoun = "minute"
        static let minutesNoun = "minutes"
        static let appNoun = "app"
        static let appsNoun = "apps"
    }
}
