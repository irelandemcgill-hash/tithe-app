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

    /// "Thursday, Aug 28": the frame's header grammar, in the member's locale.
    static func dateLabel(now: Date, locale: Locale = .current, calendar: Calendar = .current) -> String {
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.calendar = calendar
        formatter.setLocalizedDateFormatFromTemplate("EEEEMMMd")
        return formatter.string(from: now)
    }

    /// The first letter of the member's given name, uppercased; the mark's own initial when no
    /// name is known (Apple credentials carry the name on the first sign-in only,
    /// `AuthService.swift:19`). The fallback was PROPOSED (plan 4, H3) and ruled final by the founder on 2026-09-13 with the Home packet.
    static func monogram(givenName: String?) -> String {
        guard let first = givenName?.trimmingCharacters(in: .whitespacesAndNewlines).first else { return Copy.monogramFallback }
        return String(first).uppercased()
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

        init(reclaimedThisMonth: String? = nil, reclaimedComparison: String? = nil, activeEndTime: String? = nil,
             remainingSeconds: Int = 0, appCount: Int? = nil, stake: String? = nil, outstandingAmount: Double? = nil,
             outstandingReclaimedSeconds: Int? = nil, settledAmount: Double? = nil, carriedRemaining: String? = nil,
             carriedWindowLabel: String? = nil, boundHabitsLeft: Int? = nil,
             carriedProgress: CarriedProgress? = nil, carriedDaysRemaining: Int? = nil, upcoming: Upcoming? = nil) {
            self.reclaimedThisMonth = reclaimedThisMonth
            self.reclaimedComparison = reclaimedComparison
            self.activeEndTime = activeEndTime
            self.remainingSeconds = remainingSeconds
            self.appCount = appCount
            self.stake = stake
            self.outstandingAmount = outstandingAmount
            self.outstandingReclaimedSeconds = outstandingReclaimedSeconds
            self.settledAmount = settledAmount
            self.carriedRemaining = carriedRemaining
            self.carriedWindowLabel = carriedWindowLabel
            self.boundHabitsLeft = boundHabitsLeft
            self.carriedProgress = carriedProgress
            self.carriedDaysRemaining = carriedDaysRemaining
            self.upcoming = upcoming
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

    /// The scheduled session the upcoming cell states. `amount`/`pathName` are the NOTE's two
    /// halves and are optional together: a slot with no dollar stake (Fitness is native units,
    /// never dollars) draws the title alone rather than a fabricated figure.
    struct Upcoming: Equatable {
        var start: Date
        var end: Date
        var amount: String?
        var pathName: String?
    }

    /// The eleven display strings. An empty string means "absent": the screens omit the tile,
    /// figure or line it names rather than drawing a zero or a placeholder (`05-home.md`: "Empty
    /// modules disappear"). Every figure goes through the shipped formatter that renders it on
    /// the shipped Home today.
    static func content(_ s: Sources) -> RedesignHomeContent {
        let remaining = LedgerNarrative.formatDuration(seconds: max(0, s.remainingSeconds))
        return RedesignHomeContent(
            outstandingReclaimedLabel: s.outstandingReclaimedSeconds.map { LedgerNarrative.formatDuration(seconds: max(0, $0)) } ?? "",
            outstandingAmountLabel: s.outstandingAmount.map(LedgerNarrative.formatDollars) ?? "",
            // `Screen13`-style precedent: the shipped active hero's own sentence
            // (`CopyBank.Home.activeHeadlineFormat`, `HomeView.swift:704-707`), the end time when
            // the phase carries one, else the remaining duration.
            activeHeadline: String(format: CopyBank.Home.activeHeadlineFormat, s.activeEndTime ?? remaining),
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
            carriedProgressLabel: s.carriedProgress.map {
                String(format: CopyBank.Home.carriedProgressFormat,
                       Int(max(0, $0.delivered)).formatted(),
                       LedgerNarrative.movementPhrase(goalType: $0.goalType, amount: $0.target))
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
            carriedDeliveredLabel: s.carriedProgress.map { _ in CopyBank.Home.deliveredCaption } ?? "",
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
            upcomingNote: s.upcoming.flatMap { u -> String? in
                guard let amount = u.amount, let path = u.pathName else { return nil }
                return String(format: Copy.upcomingNoteFormat, amount, path)
            } ?? ""
        )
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
        return String(format: Copy.soonHeroFormat, "\(m)", m == 1 ? Copy.minuteNoun : Copy.minutesNoun)
    }

    /// "14 apps will be shielded until 22:00." — nil when the slot has no countable apps (the
    /// frame's second line is then omitted, never "0 apps").
    static func soonSubLine(appCount: Int?, endTime: String) -> String? {
        guard let appCount, appCount > 0 else { return nil }
        return String(format: Copy.soonSubFormat, "\(appCount)", appCount == 1 ? Copy.appNoun : Copy.appsNoun, endTime)
    }

    /// "38 minutes came back to you." — the frame's sentence with the session's real duration,
    /// in prose units (the frame writes "38 minutes", not the record idiom's "38m").
    static func reclaimedHeroLine(durationSeconds: Int) -> String {
        String(format: Copy.reclaimedHeroFormat, proseDuration(seconds: durationSeconds))
    }

    /// "38 minutes" / "1 hour" / "2 hours 30 minutes" / "1 minute". Under a minute reads as
    /// "1 minute": the sentence names what came back, and a session that ran seconds still
    /// came back.
    static func proseDuration(seconds: Int) -> String {
        let totalMinutes = max(1, Int((Double(max(0, seconds)) / 60).rounded()))
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60
        var parts: [String] = []
        if hours > 0 { parts.append("\(hours) " + (hours == 1 ? Copy.hourNoun : Copy.hoursNoun)) }
        if minutes > 0 || hours == 0 { parts.append("\(minutes) " + (minutes == 1 ? Copy.minuteNoun : Copy.minutesNoun)) }
        return parts.joined(separator: " ")
    }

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

    // MARK: - the foreign-shield standing (F-26, Task 5; rulings R-SH13, D-S1)

    /// P-46, FINAL 2026-09-18 (founder, verbatim: "strings approved as proposed"). Home's ONE line
    /// for a shield that is up which no live session owns — the state F-26 is about, where the
    /// founder's Messages app was shielded and Home said "Start reclaiming" over it.
    ///
    /// The ONE decision about WHICH shields Home speaks for lives here, not in a screen (ruling
    /// R-SH13): a schedule names its end when the App Group knows one, a calendar start is always
    /// timeless (its end is not in the App Group at all), and `.unowned` — an absent owner, or the
    /// session engine's own `tithe.focus.session` left behind — draws NOTHING. The screens receive
    /// this `String?` and a closure; they never see the service, the phase, or `Standing`.
    ///
    /// The time is the member's own clock, through the ONE formatter that already renders it on
    /// the OS shield (`ShieldCopy.endsAtText`, P-45). Two surfaces, one time.
    static func foreignShieldLine(kind: ForeignShieldService.Standing.Kind, endsAt: Date?,
                                  locale: Locale = .current, timeZone: TimeZone = .current) -> String? {
        switch kind {
        case .unowned:
            return nil
        case .calendar:
            return Copy.foreignShieldLine
        case .schedule:
            guard let endsAt else { return Copy.foreignShieldLine }
            return String(format: Copy.foreignShieldTimedFormat,
                          ShieldCopy.endsAtText(endsAt, locale: locale, timeZone: timeZone))
        }
    }

    /// The reclaimed variant's "$25 / moved to Future, pending" widget renders only for an early
    /// exit whose transfer is pending (the frame's `isMoved` variant); after a completed session
    /// there is nothing moved and the widget is absent.
    static func reclaimedWidget(pendingAmount: Double?) -> (value: String, label: String)? {
        guard let pendingAmount else { return nil }
        return (LedgerNarrative.formatDollars(pendingAmount), Copy.reclaimedWidgetLabel)
    }

    // MARK: - obPending (ruling H7) and the outstanding figure (ruling H8)

    /// "On its way to Savings account." — the frame's sentence (`Tithe Commit Flow.dc.html`'s
    /// `isMoved` variant) with the shipped destination label (`onboardingState.destinationType
    /// .label`, the same label the shipped settled hero names).
    static func pendingHeadline(destination: String) -> String {
        String(format: Copy.pendingHeadlineFormat, destination)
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

    /// The frame's own sentences and units (`ScreenFixtures.swift:180-191` carry the same
    /// literals for the fixture route). The widget label keeps the frame's em dash: a frame
    /// literal, listed under FD-32 for the founder (the brand rule bars em dashes in app copy).
    enum Copy {
        static let monogramFallback = "T"
        static let appsFormat = "%d apps"
        static let soonHeroFormat = "You start reclaiming in %@ %@."
        static let soonSubFormat = "%@ %@ will be shielded until %@."
        static let reclaimedHeroFormat = "%@ came back to you."
        /// D-1 (copy test, Task 3; FD-85, 2026-09-16). The frame's own sentence
        /// (`Tithe Commit Flow.dc.html:526`, "Finished at 21:22.") as the template it always
        /// was: the words are the prototype's, the clock is the member's. Its literal form
        /// stood as `HomeReclaimedScreen.subLine`'s parameter default and shipped 21:22 to
        /// every member; it exists nowhere in the app now.
        static let reclaimedSubFormat = "Finished at %@."
        static let reclaimedWidgetLabel = "moved to Future \u{2014} pending"
        /// P-46, FINAL 2026-09-18. Two forms of ONE line: with the owning block's end when the
        /// App Group knows it, without when it does not. Not a prototype string — a founder
        /// decision recorded in the copy register (shield way out, Task 5).
        static let foreignShieldTimedFormat = "Your schedule is on until %@."
        static let foreignShieldLine = "Your schedule is on."
        static let pendingHeadlineFormat = "On its way to %@."
        static let attestedTodayFormat = "Today %@"
        /// `Tithe Commit Flow.dc.html:534` — `money + ' to ' + path + ' if it ends early'`. The
        /// prototype's own string (ruling R-C), composed here exactly as the markup composes it.
        static let upcomingNoteFormat = "%@ to %@ if it ends early"
        /// `Tithe Commit Flow.dc.html:113-117` — `'Thursday 20:00 to ' + end + ':00'`, i.e.
        /// weekday, start, "to", end. The prototype's own shape (rulings R-C, R-X).
        static let upcomingTitleFormat = "%@ %@ to %@"
        static let minuteNoun = "minute"
        static let minutesNoun = "minutes"
        static let hourNoun = "hour"
        static let hoursNoun = "hours"
        static let appNoun = "app"
        static let appsNoun = "apps"
    }
}
