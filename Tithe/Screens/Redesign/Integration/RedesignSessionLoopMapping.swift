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
        /// `06-session-loop.md` §commitReview: "Two hours. Reclaim them." The node spells the
        /// whole-hour duration out; P-1 proposes the other values (below `hourWords`).
        static let reviewHeadlineFormat = "%@. Reclaim them."
        static let timeRangeFormat = "%@ to %@"
        static let appsFormat = "%d apps"
        static let appFormat = "%d app"
        static let reviewKeyTime = "Time"
        static let reviewKeyShielded = "Shielded"
        static let reviewKeyTithe = "Tithe"
        static let reviewKeyRedirects = "Redirects to"
        /// §shield: "Redirecting to Future".
        static let pathLineFormat = "Redirecting to %@"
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
        static let causeDestinationFallback = "your chosen cause"
        /// P-1: whole hours in words for the review headline; anything else falls back to the
        /// `fmtDur` figure ("2h 30m").
        static let hourWords: [Int: String] = [
            1: "One hour", 2: "Two hours", 3: "Three hours", 4: "Four hours", 5: "Five hours",
            6: "Six hours", 7: "Seven hours", 8: "Eight hours", 9: "Nine hours", 10: "Ten hours",
            11: "Eleven hours", 12: "Twelve hours",
        ]
    }

    // MARK: - commitReview (G5)

    static func reviewHeadline(durationMinutes: Int) -> String {
        let minutes = max(0, durationMinutes)
        let phrase: String
        if minutes % 60 == 0, let words = Copy.hourWords[minutes / 60] {
            phrase = words
        } else {
            phrase = TitheType.fmtDur(minutes * 60)
        }
        return String(format: Copy.reviewHeadlineFormat, phrase)
    }

    /// "20:00 to 22:00" — the node draws a bare 24-hour range (§sessionSetup "no window").
    static func timeRange(start: Date, durationMinutes: Int, timeZone: TimeZone = .current) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = timeZone
        formatter.dateFormat = "HH:mm"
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

    static func redirectLabel(method: TitheMethod?) -> String {
        RedesignPathMapping.path(for: method ?? .future).name
    }

    static func reviewCells(start: Date, durationMinutes: Int, shieldedCount: Int, method: TitheMethod?, amount: Double,
                            fitnessTarget: Double, goalType: FitnessGoalType?, timeZone: TimeZone = .current) -> [TermsCell] {
        [
            .init(key: Copy.reviewKeyTime, value: timeRange(start: start, durationMinutes: durationMinutes, timeZone: timeZone)),
            .init(key: Copy.reviewKeyShielded, value: shieldedLabel(count: shieldedCount)),
            .init(key: Copy.reviewKeyTithe, value: titheLabel(method: method, amount: amount, fitnessTarget: fitnessTarget, goalType: goalType)),
            .init(key: Copy.reviewKeyRedirects, value: redirectLabel(method: method)),
        ]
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
    static func pathDestinations(linkedDestinationName: String?,
                                 destinationLabel: String,
                                 goalType: FitnessGoalType?,
                                 goalTarget: Double,
                                 charityName: String?) -> [RedesignOnboardingPath: String] {
        [
            .future: linkedDestinationName ?? destinationLabel,
            .fitness: goalType.map { LedgerNarrative.movementPhrase(goalType: $0, amount: goalTarget) }
                ?? Copy.fitnessDestinationFallback,
            .philanthropy: charityName ?? Copy.causeDestinationFallback,
        ]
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

    static func pathLine(method: TitheMethod?) -> String {
        String(format: Copy.pathLineFormat, redirectLabel(method: method))
    }

    static func progress(elapsedSeconds: Int, totalSeconds: Int) -> Double {
        guard totalSeconds > 0 else { return 0 }
        return min(1, max(0, Double(elapsedSeconds) / Double(totalSeconds)))
    }

    // MARK: - commitUnlock (G9, ruling L7: the tiles follow the spec, duration × 4 and × 52)

    struct UnlockLabels: Equatable {
        let reclaimed: String
        let month: String
        let year: String
        /// Step 3, Task 9 (P-157): the year tile in whole hours for E1's line, rounded DOWN as
        /// the board rounds "28h 36m" to "28 hours" (never an hour not yet reclaimed).
        let yearHours: String
    }

    static func unlockLabels(elapsedSeconds: Int, durationMinutes: Int) -> UnlockLabels {
        let duration = max(0, durationMinutes) * 60
        let yearSeconds = duration * 52
        return UnlockLabels(reclaimed: TitheType.fmtDur(max(0, elapsedSeconds)),
                            month: TitheType.fmtDur(duration * 4),
                            year: TitheType.fmtDur(yearSeconds),
                            yearHours: String(yearSeconds / secondsPerHour))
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

    struct CarriedBlock: Equatable {
        let delivered: String
        let target: String
        let fraction: Double
        let shortfall: String
        let window: String
    }

    static func carriedBlock(target: Double, current: Double, goalType: FitnessGoalType?, daysLeft: Int) -> CarriedBlock {
        let delivered = max(0, min(current, target))
        let gap = FitnessDebt.remainingGap(target: target, current: current)
        return CarriedBlock(
            delivered: Int(delivered).formatted(),
            target: LedgerNarrative.movementPhrase(goalType: goalType, amount: target),
            fraction: target > 0 ? (min(1, max(0, delivered / target)) * 100).rounded() / 100 : 0,   // whole percent, as the node's '73%'
            shortfall: LedgerNarrative.movementPhrase(goalType: goalType, amount: gap),
            window: windowLine(daysLeft: daysLeft)
        )
    }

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

    /// What would carry if the member stepped away now, whole. E6's card shows the per-day figure
    /// instead (`fitnessCarryPerDay`); this stays for the carried surfaces.
    static func carryValue(target: Double, current: Double, goalType: FitnessGoalType?) -> String {
        LedgerNarrative.movementPhrase(goalType: goalType, amount: FitnessDebt.remainingGap(target: target, current: current))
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
    /// "2,400 a day for the next 2 days."). Every other shape is a DERIVED form, reported for her
    /// word: another unit carries its own ("10 of 30 min delivered."), and a compound goal names
    /// each short goal joined with "and" ("3,200 of 8,000 steps and 10 of 30 min delivered.",
    /// "Apps stay shielded until 8,000 steps and 30 min.", "2,400 steps and 10 min a day for the
    /// next 2 days.").
    static func fitnessExitLabels(components: [FitnessComponent]) -> FitnessExitLabels? {
        let short = shortComponents(components)
        guard !short.isEmpty else { return nil }
        let unitless: (String) -> String = { $0.replacingOccurrences(of: " steps", with: "") }
        let perDayFigures: [String] = short.map { c in
            let perDay = fitnessCarryPerDay(target: c.target, current: c.current)
            return short.count == 1 && c.type == .steps
                ? movementFigure(perDay)
                : LedgerNarrative.movementPhrase(goalType: c.type, amount: perDay)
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

    /// E8c's P-155 line over the goals still short: "1,100 of 1,500 steps delivered. It stays on
    /// the record."; a compound or non-steps goal takes the derived form E6 takes. With no short
    /// goal (nothing should reach E8c then) it states the goals on record, never "0 of 0".
    static func passedLine(components: [FitnessComponent]) -> String {
        let short = shortComponents(components)
        let drawn = short.isEmpty ? components.filter { $0.target > 0 } : short
        let suffix = ConsequenceCarriedScreen.Copy.passedFormat.components(separatedBy: " delivered.").last ?? ""
        return drawn.map(deliveredClause).joined(separator: " and ") + " delivered." + suffix
    }

    static func passedLine(target: Double, current: Double, goalType: FitnessGoalType?) -> String {
        passedLine(components: [FitnessComponent(type: goalType ?? .steps, target: target, current: current)])
    }

    /// E8's block rows: one per goal still short (else every goal on record), each "3,200" /
    /// "of 8,000" / "steps delivered" / its own track, as H11 Carried draws one.
    static func carriedRows(components: [FitnessComponent]) -> [ConsequenceCarriedScreen.Row] {
        let short = shortComponents(components)
        let drawn = short.isEmpty ? components.filter { $0.target > 0 } : short
        return drawn.map { c in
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
        /// Any further goal still short, one line each ("20 min to go"): one display number per
        /// screen, so a compound goal's second goal is a line, not a second figure.
        let otherGoals: [String]
        /// One track per goal drawn (delivered / target).
        let fractions: [Double]
        /// P-137, or its derived "and" form for a compound goal.
        let untilLine: String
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
            otherGoals: short.dropFirst().map { LedgerNarrative.movementPhrase(goalType: $0.type, amount: toGo($0)) + " " + EarnBackScreen.Copy.toGoSuffix },
            fractions: drawn.map { $0.target > 0 ? min(1, max(0, $0.current / $0.target)) : 0 },
            untilLine: String(format: unitless(EarnBackScreen.Copy.untilFormat), goals, formatter.string(from: scheduledEnd))
        )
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
