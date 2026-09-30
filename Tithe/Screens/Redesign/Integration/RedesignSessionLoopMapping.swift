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
        /// P-124, PROPOSED, drafted 2026-09-30 (plan Q5; S3's notice when the engine refuses the
        /// start). One line per reason `SessionService` publishes in `lastStartRefusal`, and one for
        /// a refusal that publishes none (onboarding incomplete, nothing to shield, the selection
        /// not saved). Not FINAL: they go to the founder before landing.
        /// P-124a, `.obligationOutstanding`: the FINAL `CopyBank.Obligation.refusalNotice`, reused
        /// rather than re-worded (`startRefusalNotice` names it).
        /// P-124b, `.lifecycleInProgress`.
        static let refusalLifecycleInProgress = "You are already reclaiming. This can start once that time ends."
        /// P-124c, no published reason.
        static let refusalUnspecified = "This could not start. Nothing is shielded and nothing moves."
        /// §exitConfirm, by path. The philanthropy line names the charity.
        static let exitConfirmFuture = "Into your savings, moved by you."
        static let exitConfirmPhilanthropyFormat = "To %@, given by you."
        static let exitConfirmFitness = "Carried until you deliver it."
        /// §conseqActive / §conseqExpired window lines.
        static let windowClosed = "Closed"
        static let windowDaysFormat = "%d days remaining"
        /// P-3: the one-day form, which the node never draws.
        static let windowDayFormat = "%d day remaining"
        /// §conseqConfirm: "$25 to American Red Cross."
        static let confirmHeadlineFormat = "%@ to %@."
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
        static let causeDestinationFallback = "your chosen cause"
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

    static func redirectLabel(method: TitheMethod?) -> String {
        RedesignPathMapping.path(for: method ?? .future).name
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

    /// S3's refusal notice (Q5): nil when the start went ahead; otherwise one P-124 line for the
    /// reason `SessionService.lastStartRefusal` published, read after the refused call.
    static func startRefusalNotice(started: Bool, refusal: SessionService.StartRefusal?) -> String? {
        guard !started else { return nil }
        switch refusal {
        case .obligationOutstanding: return CopyBank.Obligation.refusalNotice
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
            .philanthropy: charityName ?? Copy.causeDestinationFallback,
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

    static func progress(elapsedSeconds: Int, totalSeconds: Int) -> Double {
        guard totalSeconds > 0 else { return 0 }
        return min(1, max(0, Double(elapsedSeconds) / Double(totalSeconds)))
    }

    // MARK: - commitUnlock (G9, ruling L7: the tiles follow the spec, duration × 4 and × 52)

    struct UnlockLabels: Equatable {
        let reclaimed: String
        let month: String
        let year: String
    }

    static func unlockLabels(elapsedSeconds: Int, durationMinutes: Int) -> UnlockLabels {
        let duration = max(0, durationMinutes) * 60
        return UnlockLabels(reclaimed: TitheType.fmtDur(max(0, elapsedSeconds)),
                            month: TitheType.fmtDur(duration * 4),
                            year: TitheType.fmtDur(duration * 52))
    }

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

    static func exitConfirmHeadline(method: TitheMethod?, charityName: String?) -> String {
        switch method {
        case .cause:
            let name = charityName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            return String(format: Copy.exitConfirmPhilanthropyFormat, name.isEmpty ? RedesignOnboardingPath.philanthropy.name : name)
        case .wellbeing: return Copy.exitConfirmFitness
        case .future, .none: return Copy.exitConfirmFuture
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

    /// The `fitnessExit` card's carry value: what would carry if the member stepped away now.
    static func carryValue(target: Double, current: Double, goalType: FitnessGoalType?) -> String {
        LedgerNarrative.movementPhrase(goalType: goalType, amount: FitnessDebt.remainingGap(target: target, current: current))
    }

    static func targetLabel(target: Double, goalType: FitnessGoalType?) -> String {
        LedgerNarrative.movementPhrase(goalType: goalType, amount: target)
    }

    // MARK: - conseqConfirm (G13, ruling L11)

    /// "$25 to American Red Cross." The destination is the charity's name on a cause, and on
    /// Future the linked account's display name when there is one, else the path name (P-4).
    static func confirmHeadline(amount: Double, destination: String) -> String {
        String(format: Copy.confirmHeadlineFormat, amountLabel(amount: amount), destination)
    }

    static func confirmDestination(method: TitheMethod?, charityName: String?, linkedAccountName: String?) -> String {
        let clean: (String?) -> String? = { raw in
            let s = raw?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            return s.isEmpty ? nil : s
        }
        switch method {
        case .cause: return clean(charityName) ?? RedesignOnboardingPath.philanthropy.name
        case .future, .none: return clean(linkedAccountName) ?? RedesignOnboardingPath.future.name
        case .wellbeing: return RedesignOnboardingPath.fitness.name
        }
    }
}
