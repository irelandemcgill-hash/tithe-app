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

        init(reclaimedThisMonth: String? = nil, reclaimedComparison: String? = nil, activeEndTime: String? = nil,
             remainingSeconds: Int = 0, appCount: Int? = nil, stake: String? = nil, outstandingAmount: Double? = nil,
             outstandingReclaimedSeconds: Int? = nil, settledAmount: Double? = nil, carriedRemaining: String? = nil,
             carriedWindowLabel: String? = nil, boundHabitsLeft: Int? = nil) {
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
        }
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
            reclaimedComparisonLabel: s.reclaimedComparison ?? ""
        )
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
        static let reclaimedWidgetLabel = "moved to Future \u{2014} pending"
        static let pendingHeadlineFormat = "On its way to %@."
        static let attestedTodayFormat = "Today %@"
        static let minuteNoun = "minute"
        static let minutesNoun = "minutes"
        static let hourNoun = "hour"
        static let hoursNoun = "hours"
        static let appNoun = "app"
        static let appsNoun = "apps"
    }
}
