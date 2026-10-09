import Foundation

// MARK: - RedesignSessionLoopMapping
//
// Part 2 plan 5, Task 1 (Gap Audit G5, G7, G9, G11, G13, G15; rulings L6, L7, L11). Pure
// functions from the values the shipped session covers already read (`SessionService.phase`,
// `durationMinutes`, `remainingSeconds`, `activeSessionStartedAt`, `OnboardingState.selectedMethod`,
// `titheAmount`, `selectedCharity`, the App Group fitness figures, the stored `FitnessDebt`) to
// the strings the redesign session screens draw. The screens themselves may not name any of
// those types (`SessionLoopPinTests.testPhase6NeverTouchesTheShippedSessionEngineOrTheMoneyPath`),
// so every read-to-string step lives here, on the Integration side, as plans 1 to 4 did.
//
// Nothing here settles, transfers, starts or ends a session: inputs in, labels out. Every
// fixture value the router draws (`ScreenFixtures.swift:279-341`) is a test row against these
// functions, so the seeded route through the real cover reproduces the fixture route byte for
// byte (ruling L12).
//
// PROPOSED copy (founder review, plan 5 packet P-1 to P-4) is marked at each site.

enum RedesignSessionLoopMapping {

    enum Copy {
        /// P-158 (step 3, FINAL, addendum 47): "%@. Reclaim them." with the length from `fmtDur`
        /// ("2h 30m. Reclaim them."); replaces the spelled-out "Two hours. Reclaim them." and P-1.
        static let reviewHeadlineFormat = "%@. Reclaim them."
        static let timeRangeFormat = "%@ to %@"
        static let appsFormat = "%d apps"
        static let appFormat = "%d app"
        static let reviewKeyTime = "Time"
        static let reviewKeyShielded = "Shielded"
        /// P-122 (step 3, FINAL): "Your Tithe", replacing "Tithe".
        static let reviewKeyTithe = "Your Tithe"
        /// P-123 (step 3, FINAL): "To", replacing "Redirects to". Its value is the resolver's
        /// destination (`DestinationNaming.destination`), never the path name.
        static let reviewKeyRedirects = "To"
        /// P-124, FINAL 2026-10-01 (register addendum 51; was PROPOSED, drafted 2026-09-30) (plan Q5; S3's notice when the engine refuses the
        /// start). One line per reason `SessionService` publishes in `lastStartRefusal`, and one for
        /// a refusal that publishes none (onboarding incomplete, nothing to shield, the selection
        /// not saved).
        /// P-124a, `.obligationOutstanding`. CORRECTED 2026-09-30 (step 3 picture fixes, T3): it
        /// used to reuse Home's FINAL `CopyBank.Obligation.refusalNotice` ("Your Tithe is due.");
        /// her review (addendum 48) withdrew "due" here, so S3 has its own line. Home's notice is a
        /// separate surface and keeps its words.
        /// P-124a (FINAL, addendum 51; drafted in the step 3 picture fixes, addendum 48).
        static let startRefusalOutstanding = "Move your last Tithe first. Reclaiming starts again once it's moved."
        /// P-124b, `.lifecycleInProgress`.
        static let refusalLifecycleInProgress = "You are already reclaiming. This can start once that time ends."
        /// P-124c, no published reason.
        static let refusalUnspecified = "This could not start. Nothing is shielded and nothing moves."
        /// §exitConfirm (E3), by path. Step 3, Task 2: both money lines name the ONE resolved
        /// destination (`DestinationNaming.destination`, through `confirmDestination`), never a
        /// hard-coded one (addendum 36). P-127 (FINAL, addendum 47) replaces the board's
        /// savings line; P-156 (FINAL) is the Philanthropy line.
        static let exitConfirmFutureFormat = "Into %@, moved by you."
        static let exitConfirmPhilanthropyFormat = "To %@, given by you."
        static let exitConfirmFitness = "Carried until you deliver it."
        /// §conseqActive / §conseqExpired window lines.
        static let windowClosed = "Closed"
        static let windowDaysFormat = "%d days remaining"
        /// P-3: the one-day form, which the node never draws.
        static let windowDayFormat = "%d day remaining"
        /// P-2: the shield's session name when the session did not come from a labelled
        /// schedule block (the markup's "Evening" is a literal, `ScreenFixtures.swift:324`).
        static let morning = "Morning"
        static let afternoon = "Afternoon"
        static let evening = "Evening"
        static let night = "Night"
        /// F-12: the two fallbacks the SHIPPED terms screen's own destination line already
        /// draws (`SessionSetupView.swift:146`, `:144`). Named here, not minted here.
        static let fitnessDestinationFallback = "Apple Health"
        /// P-121 (step 3, FINAL): S2's Fitness panel, "%@ steps, Apple Health". Composed as the
        /// goal's own phrase then ", Apple Health" (`fitnessPanelLine`), which is P-121 exactly for
        /// a steps goal and names the unit for the others ("30 min, Apple Health").
        static let fitnessPanelFormat = "%@, Apple Health"
        /// S1 (step 3, Task 7). The destination line, "To %@" (P-123's word, with the resolver's
        /// destination).
        static let setupDestinationFormat = "To %@"
        /// Q1: the start is always now. The shipped terms screen's own value for this row.
        static let setupStartsNow = "Now"
        /// P-118 (step 3, FINAL): "End early and %@ moves to %@, by you." (resolver; replaces the
        /// board's "to your savings").
        static let setupMoneyConsequenceFormat = "End early and %@ moves to %@, by you."
        /// P-161 (step 3, FINAL): "End early and %@ steps are yours to deliver." Composed over the
        /// goal's own phrase (`setupFitnessConsequence`), which is P-161 exactly for a steps goal.
        static let setupFitnessConsequenceFormat = "End early and %@ are yours to deliver."
    }

    // MARK: - commitReview (G5)

    /// P-158: "2h 30m. Reclaim them.", the length through `fmtDur`.
    static func reviewHeadline(durationMinutes: Int) -> String {
        String(format: Copy.reviewHeadlineFormat, TitheType.fmtDur(max(0, durationMinutes) * 60))
    }

    /// "9:00 AM to 11:30 AM" — S3's 12-hour range (step 3, Task 5; the board's Time cell).
    static func timeRange(start: Date, durationMinutes: Int, timeZone: TimeZone = .current) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = timeZone
        formatter.dateFormat = "h:mm a"
        let end = start.addingTimeInterval(TimeInterval(max(0, durationMinutes) * 60))
        return String(format: Copy.timeRangeFormat, formatter.string(from: start), formatter.string(from: end))
    }

    static func shieldedLabel(count: Int) -> String {
        let n = max(0, count)
        return String(format: n == 1 ? Copy.appFormat : Copy.appsFormat, n)
    }

    /// The TITHE cell: dollars on a money path, the goal in native units on Fitness.
    static func titheLabel(method: TitheMethod?, amount: Double, fitnessTarget: Double, goalType: FitnessGoalType?) -> String {
        switch method {
        case .wellbeing: return LedgerNarrative.movementPhrase(goalType: goalType, amount: fitnessTarget)
        case .future, .cause, .none: return LedgerNarrative.formatDollars(amount)
        }
    }

    /// S3's 2x2 (step 3, Task 5): Time, Shielded (the red edge), Your Tithe (P-122), To (P-123).
    /// "To" is `destination`, which the caller resolves with `DestinationNaming.destination` over
    /// the CURRENT method; a Fitness member's Tithe is the goal in native units and its "To" is
    /// Apple Health (`Copy.fitnessDestinationFallback`, the shipped words), never money. No count,
    /// no amount and no goal each draw no cell (no zero-value cells).
    static func reviewCells(start: Date, durationMinutes: Int, shieldedCount: Int, method: TitheMethod?, amount: Double,
                            fitnessTarget: Double, goalType: FitnessGoalType?,
                            destination: String = DestinationNaming.noAccountFallback,
                            timeZone: TimeZone = .current) -> [TermsCell] {
        var cells: [TermsCell] = [
            .init(key: Copy.reviewKeyTime, value: timeRange(start: start, durationMinutes: durationMinutes, timeZone: timeZone)),
        ]
        if let shielded = shieldedCellValue(count: shieldedCount) {
            cells.append(.init(key: Copy.reviewKeyShielded, value: shielded, isFigure: true, marksShield: true))
        }
        switch method {
        case .wellbeing:
            if let goalType, fitnessTarget > 0 {
                cells.append(.init(key: Copy.reviewKeyTithe,
                                   value: LedgerNarrative.movementPhrase(goalType: goalType, amount: fitnessTarget), isFigure: true))
                cells.append(.init(key: Copy.reviewKeyRedirects, value: Copy.fitnessDestinationFallback))
            }
        case .future, .cause, .none:
            if amount > 0 {
                cells.append(.init(key: Copy.reviewKeyTithe, value: LedgerNarrative.formatDollars(amount), isFigure: true))
                cells.append(.init(key: Copy.reviewKeyRedirects, value: destination))
            }
        }
        return cells
    }

    /// Register section T addendum 55, fix round (2026-10-02). The reason S3 may state after a
    /// refused start. The `SetupFlowView` backstop refuses a stored coming-soon path BEFORE
    /// `startSession`, so `SessionService.lastStartRefusal` (which clears only on a successful
    /// start) would still hold an earlier refusal's reason. When the backstop refused
    /// (`storedMethodMayStart` false) no engine reason applies: nil, so S3 shows P-124c.
    static func commitRefusal(published: SessionService.StartRefusal?,
                              storedMethodMayStart: Bool) -> SessionService.StartRefusal? {
        storedMethodMayStart ? published : nil
    }

    /// S3's refusal notice (Q5): nil when the start went ahead; otherwise one P-124 line for the
    /// reason `SessionService.lastStartRefusal` published, read after the refused call.
    static func startRefusalNotice(started: Bool, refusal: SessionService.StartRefusal?) -> String? {
        guard !started else { return nil }
        switch refusal {
        case .obligationOutstanding: return Copy.startRefusalOutstanding
        case .lifecycleInProgress: return Copy.refusalLifecycleInProgress
        case .none: return Copy.refusalUnspecified
        }
    }

    // MARK: - commitPaths (F-12)

    /// The three panels on the `.paths` chooser name the member's OWN destinations, not the
    /// node's `pathData` literals ("Vanguard brokerage" / "10,000 steps" / "Direct Relief"),
    /// which the build-29 device pass saw drawn to every member whoever they were.
    ///
    /// Every value and every fallback is a shipped one, out of the pair the terms screen's own
    /// destination line already reads (`SessionSetupView.swift:141-147`): the linked destination
    /// account's display name else the destination type's account label, the goal in native units
    /// through `LedgerNarrative.movementPhrase`, the chosen charity's name else "your chosen
    /// cause". No member-facing string is minted (ruling S-3), and no money rail is touched —
    /// the linked account is READ for its display name, nothing more.
    ///
    /// A nil `goalType` is NO goal, not a zero goal (ruling S-6): the Fitness panel takes the
    /// shipped "Apple Health" fallback the terms screen draws, never `movementPhrase(goalType:
    /// nil, amount: 0)`'s "0 goal". The caller composes the goal from the review's own chain —
    /// what the member just chose, else their durable `OnboardingStore` goal — so the chooser
    /// and the review can never name different goals.
    ///
    /// A2 fix round, item 4 (DATED CORRECTION 2026-09-30): the Future panel names the destination
    /// through `DestinationNaming.destination`, the one resolver S1, S3 and S5 use (the linked
    /// account's name, else the member's own name for it, else "your financial future"), in place
    /// of ruling S-3's shipped fallback, the destination type's account label ("Savings account").
    /// The Philanthropy panel goes through the same resolver (final fix wave, DATED CORRECTION
    /// 2026-09-30: it read its own "your chosen cause").
    static func pathDestinations(linkedDestinationName: String?,
                                 memberDestinationName: String?,
                                 goalType: FitnessGoalType?,
                                 goalTarget: Double,
                                 charityName: String?) -> [RedesignOnboardingPath: String] {
        [
            .future: DestinationNaming.destination(method: .future, causeName: nil,
                                                   linkedAccountName: linkedDestinationName,
                                                   memberName: memberDestinationName),
            .fitness: goalType.map { fitnessPanelLine(goalType: $0, target: goalTarget) }
                ?? Copy.fitnessDestinationFallback,
            // Step 3 final fix wave: the resolver's cause arm (the name, else `noCauseFallback`,
            // "your cause"), the one fallback S1, S3, S5 and the B4 sheet read.
            .philanthropy: DestinationNaming.destination(method: .cause, causeName: charityName,
                                                         linkedAccountName: nil, memberName: nil),
        ]
    }

    /// S1's destination line: "To Chase Savings".
    static func setupDestinationLine(_ destination: String) -> String {
        String(format: Copy.setupDestinationFormat, destination)
    }

    /// P-118: "End early and $40 moves to Chase Savings, by you."
    static func setupMoneyConsequence(amount: String, destination: String) -> String {
        String(format: Copy.setupMoneyConsequenceFormat, amount, destination)
    }

    /// P-161: "End early and 8,000 steps are yours to deliver."
    static func setupFitnessConsequence(goalType: FitnessGoalType, target: Double) -> String {
        String(format: Copy.setupFitnessConsequenceFormat, LedgerNarrative.movementPhrase(goalType: goalType, amount: target))
    }

    /// P-121: "8,000 steps, Apple Health".
    static func fitnessPanelLine(goalType: FitnessGoalType, target: Double) -> String {
        String(format: Copy.fitnessPanelFormat, LedgerNarrative.movementPhrase(goalType: goalType, amount: target))
    }

    // MARK: - shield / sessionActive (G7, ruling L6)

    /// A labelled schedule block wins; otherwise P-2 from the clock.
    static func sessionName(scheduleLabel: String?, now: Date, calendar: Calendar = .current) -> String {
        if let label = scheduleLabel?.trimmingCharacters(in: .whitespacesAndNewlines), !label.isEmpty { return label }
        switch calendar.component(.hour, from: now) {
        case 5..<12: return Copy.morning
        case 12..<17: return Copy.afternoon
        case 17..<22: return Copy.evening
        default: return Copy.night
        }
    }

    /// S5's shielded cell (step 3, Task 3): "14 apps", or no cell when there is no count to state
    /// (no zero-value cells). "Redirecting to Future" (`pathLine`) went with the Commit Flow panel.
    static func shieldedCellValue(count: Int?) -> String? {
        guard let count, count > 0 else { return nil }
        return shieldedLabel(count: count)
    }

    /// S5's stake cell (step 3, Task 3). Money paths: the member's amount "to" the destination
    /// the caller resolved with `DestinationNaming.destination` over the CURRENT method. Fitness:
    /// the goal in its own units and no destination line (her Q3 and the brief: never money,
    /// never a zero). No amount, or no goal with a known unit, is no cell.
    static func shieldStake(method: TitheMethod?, amount: Double, fitnessTarget: Double,
                            goalType: FitnessGoalType?, destination: String) -> ShieldScreen.Stake? {
        switch method {
        case .wellbeing:
            guard let goalType, fitnessTarget > 0 else { return nil }
            return .init(value: LedgerNarrative.movementPhrase(goalType: goalType, amount: fitnessTarget), destinationLine: nil)
        case .future, .cause, .none:
            guard amount > 0 else { return nil }
            return .init(value: LedgerNarrative.formatDollars(amount), destinationLine: ShieldScreen.Copy.destinationLine(destination))
        }
    }

    // MARK: - commitUnlock (G9; the tiles project the reclaimed figure, addendum 48)
    //
    // 2026-09-30 correction (step 3 picture fixes T5, her review in addendum 48): ruling L7 had the
    // tiles project the hour's full LENGTH × 4 and × 52 (38m of a 2h hour read "8h" / "104h").
    // Her review reverses it: the tiles project what the member has actually reclaimed, the hero
    // figure, in the whole minutes it shows. R2: while the year rounds to 0 h (under 2 minutes
    // reclaimed, since 1m × 52 is 52m) the tiles and the P-157 line are absent (nil) rather than
    // drawn at zero.

    struct UnlockLabels: Equatable {
        let reclaimed: String
        /// nil when the year projection rounds to 0 h (R2): E1 draws no tiles.
        let month: String?
        let year: String?
        /// Step 3, Task 9 (P-157): the year tile in whole hours for E1's line, rounded DOWN as
        /// the board rounds "28h 36m" to "28 hours" (never an hour not yet reclaimed). nil with
        /// the tiles (R2): E1 draws no line.
        let yearHours: String?
    }

    static func unlockLabels(elapsedSeconds: Int) -> UnlockLabels {
        // The whole minutes the hero shows (`fmtDur` floors), so the tiles are exactly the hero
        // × 4 and × 52: 38 min 5 s reads "38m" / "32h 56m", never "38m" / "33h".
        let reclaimed = max(0, elapsedSeconds) / secondsPerMinute * secondsPerMinute
        let yearSeconds = reclaimed * 52
        let hidesProjection = yearSeconds / secondsPerHour == 0
        return UnlockLabels(reclaimed: TitheType.fmtDur(reclaimed),
                            month: hidesProjection ? nil : TitheType.fmtDur(reclaimed * 4),
                            year: hidesProjection ? nil : TitheType.fmtDur(yearSeconds),
                            yearHours: hidesProjection ? nil : String(yearSeconds / secondsPerHour))
    }

    private static let secondsPerHour = 3_600

    // MARK: - exitPending / exitConfirm / sessionComplete (G10, G11, G16)

    /// "1h 27m", "42m" under an hour (`TitheType.fmtDur`). Step 2: also the S5 shield dial's time
    /// left, which read "1:27" through the deleted `clockLabel` until her durations rule.
    static func durationLabel(seconds: Int) -> String {
        TitheType.fmtDur(max(0, seconds))
    }

    /// Time LEFT, "1h 27m" / "42m", rounded UP to the whole minute (step 2, Task 10; controller
    /// ruling on Task 9's review), so a running shield never reads "0m left to reclaim": 59 s and
    /// 60 s read "1m", 61 s reads "2m". Zero reads "0m", the session's end. Elapsed and reclaimed
    /// figures keep `durationLabel`'s rounding down. The S5 dial and H3's figure read this.
    static func timeLeftLabel(seconds: Int) -> String {
        let clamped = max(0, seconds)
        let wholeMinutes = (clamped + secondsPerMinute - 1) / secondsPerMinute
        return TitheType.fmtDur(wholeMinutes * secondsPerMinute)
    }

    private static let secondsPerMinute = 60

    /// U2F, a11y (b) (2026-10-01): the time left as VoiceOver says it, "1 hour, 27 minutes" for the
    /// figure "1h 27m", rounded up to the minute exactly as `timeLeftLabel` is. This is the
    /// system formatter's output in the member's locale (`DateComponentsFormatter`, `.full`, hours
    /// and minutes), not register copy: no member-facing words are written here.
    static func spokenDuration(seconds: Int, locale: Locale = .current) -> String {
        let wholeMinutes = (max(0, seconds) + secondsPerMinute - 1) / secondsPerMinute
        var calendar = Calendar.current
        calendar.locale = locale
        let formatter = DateComponentsFormatter()
        formatter.calendar = calendar
        formatter.unitsStyle = .full
        formatter.allowedUnits = [.hour, .minute]
        formatter.zeroFormattingBehavior = .dropAll
        return formatter.string(from: TimeInterval(wholeMinutes * secondsPerMinute)) ?? timeLeftLabel(seconds: seconds)
    }

    static func amountLabel(amount: Double) -> String {
        LedgerNarrative.formatDollars(amount)
    }

    /// E3's primary verb (P-126, Q12): a cause's Tithe is given; every other path's is moved.
    static func exitConfirmAct(method: TitheMethod?) -> ExitConfirmScreen.Act {
        method == .cause ? .give : .move
    }

    /// E3's line. `destination` is `confirmDestination(...)`'s, resolved once by the caller.
    static func exitConfirmHeadline(method: TitheMethod?, destination: String) -> String {
        switch method {
        case .cause: return String(format: Copy.exitConfirmPhilanthropyFormat, destination)
        case .wellbeing: return Copy.exitConfirmFitness
        case .future, .none: return String(format: Copy.exitConfirmFutureFormat, destination)
        }
    }

    // MARK: - conseqActive / conseqExpired / conseqCompleted (G15)

    // RETIRED 2026-09-30 (step 3, B2 review minor): `CarriedBlock` / `carriedBlock`, the prototype
    // E8's single-goal block; E8 draws `carriedRows(components:)` (one row per goal still short).

    static func windowLine(daysLeft: Int) -> String {
        switch daysLeft {
        case ..<1: return Copy.windowClosed
        case 1: return String(format: Copy.windowDayFormat, 1)
        default: return String(format: Copy.windowDaysFormat, daysLeft)
        }
    }

    /// Days left in the carry-forward window: `FitnessDebt.carryForwardDays` less the whole days
    /// since the debt started, floored at zero (the same arithmetic as Home's carried standing).
    static func daysLeft(debtStart: Date, now: Date, calendar: Calendar = .current) -> Int {
        let carried = max(0, calendar.dateComponents([.day], from: debtStart, to: now).day ?? 0)
        return max(0, FitnessDebt.carryForwardDays - carried)
    }

    // MARK: - fitnessExit, E6 (M1)

    struct FitnessExitLabels: Equatable {
        let delivered: String
        let moveNow: String
        let carry: String
    }

    /// E6's per-day carry figure: what the mint stores (`FitnessDebt.carriedDailyGap`, the gap
    /// over `carryForwardDays`), never the whole gap.
    static func fitnessCarryPerDay(target: Double, current: Double) -> Double {
        FitnessDebt.carriedDailyGap(target: target, current: current)
    }

    /// One goal of a (possibly compound) fitness goal: the member's chosen metric, and the optional
    /// exercise-minutes secondary `CompoundFitnessGoal.fromOnboarding` adds when
    /// `activeMinutesEnabled`. The mint and earn back honour both.
    struct FitnessComponent: Equatable {
        let type: FitnessGoalType
        let target: Double
        let current: Double
    }

    /// B2 fix round (controller ruling): E6, E8 and E8c draw each goal STILL SHORT, in its own
    /// unit, never a met or zero component (the shipped view's rule, `FitnessExitDecisionView
    /// .carriedGapPhrase`). Primary first, as the shipped view orders them.
    static func shortComponents(_ components: [FitnessComponent]) -> [FitnessComponent] {
        components.filter { $0.target > 0 && $0.current < $0.target }
    }

    /// The bare figure `movementPhrase` prints (`Int(amount)`, the same rounding the ledger and
    /// Home's carried figures use), for the board's unitless "2,400 a day".
    static func movementFigure(_ amount: Double) -> String {
        Int(amount).formatted()
    }

    /// "3,200 of 8,000 steps", "10 of 30 min": what was delivered of one short goal.
    static func deliveredClause(_ c: FitnessComponent) -> String {
        movementFigure(max(0, min(c.current, c.target))) + " of " + LedgerNarrative.movementPhrase(goalType: c.type, amount: c.target)
    }

    /// E6's three lines over the goals still short; nil when none is (no goal on record, or every
    /// goal met): E6 then draws its one-action variant, never "0 of 0" or a met component.
    ///
    /// The FINAL strings (P-132, P-134, P-135, addendum 47) name one steps goal and draw verbatim
    /// for one ("3,200 of 8,000 steps delivered.", "Apps stay shielded until 8,000 steps.",
    /// "2,400 steps a day for the next 2 days.", P-135 filled with the figure and its unit by her
    /// ruling 5, addendum 48). Every other shape is a DERIVED form, reported for her
    /// word: another unit carries its own ("10 of 30 min delivered."), and a compound goal names
    /// each short goal joined with "and" ("3,200 of 8,000 steps and 10 of 30 min delivered.",
    /// "Apps stay shielded until 8,000 steps and 30 min.", "2,400 steps and 10 min a day for the
    /// next 2 days.").
    static func fitnessExitLabels(components: [FitnessComponent]) -> FitnessExitLabels? {
        let short = shortComponents(components)
        guard !short.isEmpty else { return nil }
        let unitless: (String) -> String = { $0.replacingOccurrences(of: " steps", with: "") }
        // 2026-09-30 (picture fixes T7, her ruling 5 in addendum 48): every per-day figure carries
        // its unit, a single steps goal included ("2,400 steps a day", never a bare "2,400 a day").
        let perDayFigures: [String] = short.map { c in
            LedgerNarrative.movementPhrase(goalType: c.type, amount: fitnessCarryPerDay(target: c.target, current: c.current))
        }
        return FitnessExitLabels(
            delivered: short.map(deliveredClause).joined(separator: " and ") + " delivered.",
            moveNow: String(format: unitless(FitnessExitScreen.Copy.moveNowLineFormat),
                            short.map { LedgerNarrative.movementPhrase(goalType: $0.type, amount: $0.target) }
                                 .joined(separator: " and ")),
            carry: String(format: FitnessExitScreen.Copy.carryLineFormat, perDayFigures.joined(separator: " and "),
                          String(FitnessDebt.carryForwardDays))
        )
    }

    /// One steps-or-other goal, the pre-compound call shape (tests and the router's fixtures).
    static func fitnessExitLabels(target: Double, current: Double, goalType: FitnessGoalType?) -> FitnessExitLabels? {
        fitnessExitLabels(components: [FitnessComponent(type: goalType ?? .steps, target: target, current: current)])
    }

    // RETIRED 2026-10-01 (her handoff, addendum 56): E8c's figure is its hero (carriedRows).

    /// E8's block rows: one per goal still short (none when every goal is met; never a met goal), each "3,200" /
    /// "of 8,000" / "steps delivered" / its own track, as H11 Carried draws one.
    static func carriedRows(components: [FitnessComponent]) -> [ConsequenceCarriedScreen.Row] {
        // B2 review minor: no goal short draws no row, never a met goal.
        return shortComponents(components).map { c in
            ConsequenceCarriedScreen.Row(
                delivered: movementFigure(max(0, min(c.current, c.target))),
                target: targetFigure(target: c.target),
                deliveredLabel: deliveredLabel(goalType: c.type),
                fraction: c.target > 0 ? (min(1, max(0, c.current / c.target)) * 100).rounded() / 100 : 0)
        }
    }

    // MARK: - E7, earn back (step 3, Task 13)

    struct EarnBackLabels: Equatable {
        /// The display figure: what the first goal still short needs ("4,800"); nil when none is.
        let figure: String?
        /// "steps to go" (P-136) under the figure; another unit carries its own word.
        let figureLabel: String
        /// One entry per goal drawn, each its line over its own track (2026-09-30, picture fixes T6,
        /// addendum 48: the tracks had all stacked after the lines, unpaired from their goals). The
        /// hero's line is nil (its line is the figure label); any further goal still short is a
        /// line ("20 min to go"): one display number per screen, so a second goal is not a figure.
        let goals: [EarnBackGoal]
        /// P-137, or its derived "and" form for a compound goal. With no goal readable (T7b,
        /// 2026-10-01) the line had drawn "Apps stay shielded until , or until 9:54 AM."; since
        /// U2F, I4 (2026-10-01) it was the existing FINAL unreadable sub.
        /// DATED CORRECTION 2026-10-01 (her handoff): nil with no goal; the no-goal frame draws her
        /// words. Optional so a fixture can draw no line.
        let untilLine: String?
        /// P-182 (FINAL, addendum 65; R-H4): the time-only form of P-137, for the no-goal frame. The end is
        /// always known, so it is always composed.
        let endTimeLine: String
    }

    /// One goal on E7: its line (nil for the hero, whose words are the figure's label) and its
    /// track, delivered / target to the hundredth as E8's rows draw it.
    struct EarnBackGoal: Equatable {
        let line: String?
        let fraction: Double
    }

    /// E7 over the goals still short (the E6 rule, B2 fix round). "4,800" / "steps to go" and
    /// "Apps stay shielded until 8,000 steps, or until 5:30 PM." (P-136, P-137, FINAL) for one
    /// steps goal; another unit or a compound goal takes the derived forms ("20 min to go",
    /// "Apps stay shielded until 8,000 steps and 30 min, or until 5:30 PM."), reported for her word.
    static func earnBackLabels(components: [FitnessComponent], scheduledEnd: Date,
                               timeZone: TimeZone = .current) -> EarnBackLabels {
        let short = shortComponents(components)
        let drawn = short.isEmpty ? components.filter { $0.target > 0 } : short
        let toGo: (FitnessComponent) -> Double = { max(0, $0.target - $0.current) }
        let hero = short.first
        let unitless: (String) -> String = { $0.replacingOccurrences(of: " steps", with: "") }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = timeZone
        formatter.dateFormat = "h:mm a"
        let goals = drawn.map { LedgerNarrative.movementPhrase(goalType: $0.type, amount: $0.target) }.joined(separator: " and ")
        return EarnBackLabels(
            figure: hero.map { movementFigure(toGo($0)) },
            figureLabel: hero.map { toGoLabel(type: $0.type) } ?? "",
            goals: drawn.enumerated().map { index, c in
                // `drawn` is `short` whenever a goal is short, so index 0 is the hero; with every
                // goal met there is no figure and no line, only each goal's full track.
                let line = short.isEmpty || index == 0 ? nil
                    : LedgerNarrative.movementPhrase(goalType: c.type, amount: toGo(c)) + " " + EarnBackScreen.Copy.toGoSuffix
                let fraction = c.target > 0 ? (min(1, max(0, c.current / c.target)) * 100).rounded() / 100 : 0
                return EarnBackGoal(line: line, fraction: fraction)
            },
            untilLine: drawn.isEmpty
                ? nil
                : String(format: unitless(EarnBackScreen.Copy.untilFormat), goals, formatter.string(from: scheduledEnd)),
            endTimeLine: String(format: EarnBackScreen.Copy.untilTimeFormat, formatter.string(from: scheduledEnd))
        )
    }

    /// Her rule (addendum 56): two of E7's ticks with no read fall through to the no-goal frame.
    static let earnBackFirstReadTimeout: TimeInterval = 2 * RedesignExitChain.earnBackRefreshSeconds

    /// E7's frame. No drawable goal is the no-goal frame; a read (or no wait) counts; a wait shows
    /// the reading line (`readingLine(for:)`: P-176 or P-184) until the timeout. R-E7-1: a late read brings the figure back.
    static func earnBackFrame(hasGoal: Bool, isAwaitingFirstRead: Bool, readingSince: Date, now: Date) -> EarnBackScreen.Frame {
        guard hasGoal else { return .noGoal }
        guard isAwaitingFirstRead else { return .counting }
        return now.timeIntervalSince(readingSince) >= earnBackFirstReadTimeout ? .noGoal : .reading
    }

    /// P-184 (FINAL, addendum 65): E7's reading line names steps only when every goal on record is
    /// steps; any calories, minutes or workout goal, alone or in a compound, reads "movement". It reads
    /// every goal on record, met or not, so the line does not change under the member mid-wait. No goal
    /// at all reads "movement"; unreachable (no goal is the no-goal frame), pinned so it is a decision.
    static func readingLine(for components: [FitnessComponent]) -> String {
        let types = components.filter { $0.target > 0 }.map(\.type)
        return !types.isEmpty && types.allSatisfy { $0 == .steps }
            ? EarnBackScreen.Copy.readingSteps : EarnBackScreen.Copy.readingMovement
    }

    /// Fix round 1, I4: coming back to the front restarts the reading wait (R-E7-2) only if E7 was
    /// still reading when the app left. Once the no-goal frame has been reached it is not wound back.
    static func restartsReadingWait(isActive: Bool, frameWhenLeft: EarnBackScreen.Frame) -> Bool {
        isActive && frameWhenLeft == .reading
    }

    /// Fix round 2, N2: one scene-phase step of the reading wait. The frame as left is recorded only
    /// when the app LEAVES the front (it was active), never on the inactive step back, which after a
    /// long absence would overwrite it with a frame the clock has already run past. Returns the
    /// frame to keep and whether the wait restarts now.
    static func readingWaitStep(wasActive: Bool, isActive: Bool, frameWhenLeft: EarnBackScreen.Frame,
                                frameNow: EarnBackScreen.Frame) -> (frameWhenLeft: EarnBackScreen.Frame, restartsWait: Bool) {
        let kept = wasActive ? frameNow : frameWhenLeft
        return (kept, restartsReadingWait(isActive: isActive, frameWhenLeft: kept))
    }

    /// A FINAL string's sentences, each with its full stop, split only where a sentence ends
    /// (". "), so "Every.org" stays whole. Her handoff draws two FINAL strings one sentence per line.
    static func sentences(of text: String) -> [String] {
        let parts = text.components(separatedBy: ". ")
        return parts.enumerated().map { index, part in index == parts.count - 1 ? part : part + "." }
    }

    /// "steps to go" (P-136) for steps; the unit's own word otherwise ("min to go").
    static func toGoLabel(type: FitnessGoalType) -> String {
        type == .steps ? EarnBackScreen.Copy.stepsToGo
                       : LedgerNarrative.movementUnit(goalType: type) + " " + EarnBackScreen.Copy.toGoSuffix
    }

    /// E8's "steps delivered" line, built exactly as H11 Carried builds it
    /// (`RedesignHomeMapping`: the unit and `CopyBank.Home.deliveredCaption`). No new words.
    static func deliveredLabel(goalType: FitnessGoalType?) -> String {
        LedgerNarrative.movementUnit(goalType: goalType) + " " + CopyBank.Home.deliveredCaption
    }

    /// E8's bare target figure ("1,500"); the unit rides on `deliveredLabel`.
    static func targetFigure(target: Double) -> String {
        Int(max(0, target)).formatted()
    }

    static func targetLabel(target: Double, goalType: FitnessGoalType?) -> String {
        LedgerNarrative.movementPhrase(goalType: goalType, amount: target)
    }

    // MARK: - conseqConfirm (G13, ruling L11)
    //
    // RETIRED 2026-09-30 (step 3, B3 fix round): `confirmHeadline` ("$25 to American Red Cross.")
    // and its format drew the prototype's E4 headline, which the board's E4 replaced ("$N" over
    // "to %@"); they were test-only and are removed, with `ScreenFixtures.conseqConfirmHeadline`.

    /// The exit chain's one destination (E3's line, E4's headline). Step 3, Task 2 (her rule,
    /// addendum 36): a money method reads `DestinationNaming.destination` over the same names Home
    /// reads (the cause's name on `.cause`; else the linked account's, else the member's own, else
    /// "your financial future"), so it never falls back to the path's name "Future". Fitness has no
    /// account and keeps its path's name; the chain never draws a Fitness destination today.
    static func confirmDestination(method: TitheMethod?, causeName: String?,
                                   linkedAccountName: String?, memberName: String?) -> String {
        if method == .wellbeing { return RedesignOnboardingPath.fitness.name }
        return DestinationNaming.destination(method: method, causeName: causeName,
                                             linkedAccountName: linkedAccountName, memberName: memberName)
    }
}
