#if DEBUG
import Foundation

/// Part 2 plan 5, Task 2 (G21, ruling L12): `-titheSeedSession <node>` makes the REAL session
/// covers show a session-loop node from seeded engine and store values, so a capture through
/// the shipped cover can be compared byte for byte with the fixture route (`-titheScreen <node>`).
/// The seed sets inputs (durations, remaining time, amount, method, charity, goal figures, a
/// stored debt); every string on screen still comes from `RedesignSessionLoopMapping` over the
/// same reads the live route makes. Launch with `TITHE_SESSION_PHASE=<phase>` in the environment
/// as well: that is the existing DEBUG gate bypass (`TitheApp.debugSessionPhaseActive`,
/// `OnboardingState`, `FocusAuthorizationService`) and `SessionService`'s phase seam, which reads
/// this file's values when the argument is present. DEBUG-only; never compiled into Release.
enum SessionSeed {
    static let nodes: [String] = ["sessionSetup", "commitPaths", "commitReview", "sessionActive", "commitUnlock",
                                  "exitPending", "exitConfirm", "sessionComplete", "fitnessExit",
                                  "conseqActive", "conseqCompleted", "conseqExpired", "conseqConfirm",
                                  // Step 3, Task 3: S5 for a Fitness member (the stake cell states the goal).
                                  "sessionActiveFitness",
                                  // Step 3, A1 review: S5's 112pt figure at the board's "1h 27m" and a
                                  // long "12h 30m", to see the figure scale down rather than wrap.
                                  "sessionActiveBoard", "sessionActiveLong",
                                  // Step 3, Task 5: S3 for a Fitness member (the goal in its units).
                                  "commitReviewFitness",
                                  // Step 3, Task 7: S1 for a Fitness member (the goal in the hero).
                                  "sessionSetupFitness",
                                  // Picture fixes T5 (R2): E1 at 40 seconds reclaimed, where the year
                                  // rounds to 0 h and the tiles and the P-157 line are absent.
                                  "commitUnlockFirstMinute"]

    static func node(arguments: [String]) -> String? {
        guard let name = arguments.value(after: "-titheSeedSession"), nodes.contains(name) else { return nil }
        return name
    }

    /// The picker's tokens are opaque, so the SHIELDED count is the one input a seed supplies
    /// directly (as `-titheSeedHomeUpcoming` supplies minutes): the mapping still formats it.
    static func shieldedCount(arguments: [String]) -> Int? {
        guard let raw = arguments.value(after: "-titheSeedSessionShieldedCount"), let n = Int(raw), (0...999).contains(n) else { return nil }
        return n
    }

    /// Step 3, Task 5 (Q5): `-titheSeedStartRefusal obligationOutstanding|lifecycleInProgress|none`
    /// draws S3's refusal line for a capture, composed by the live mapping (the simulator's engine
    /// starts, so the refusal itself cannot be produced there).
    static func refusalNotice(arguments: [String]) -> String? {
        switch arguments.value(after: "-titheSeedStartRefusal") {
        case "obligationOutstanding": return RedesignSessionLoopMapping.startRefusalNotice(started: false, refusal: .obligationOutstanding)
        case "lifecycleInProgress": return RedesignSessionLoopMapping.startRefusalNotice(started: false, refusal: .lifecycleInProgress)
        case "none": return RedesignSessionLoopMapping.startRefusalNotice(started: false, refusal: nil)
        default: return nil
        }
    }

    /// Step 3, Task 8: `-titheSeedHealthGate` opens S1h over the seeded setup step for a capture.
    static func showsHealthGate(arguments: [String]) -> Bool {
        arguments.contains("-titheSeedHealthGate")
    }

    /// Step 3 picture fixes, T2 (addendum 48): `-titheSeedTerminal healthUnverified` with the
    /// `conseqActive` node (phase `earlyExit`) writes what `SessionService.chooseFitnessEarnBack`
    /// leaves behind when Apple Health could not be read: the verdict an explicit `false`, a goal
    /// on record, nothing delivered, and no debt minted. The live terminal flow then draws E9's
    /// Health form. (The fixture route's `-titheSeedTerminal nofigure|shieldRestoreFailed` values
    /// are `DebugScreenRouter`'s and unchanged.)
    static func seedsHealthUnverified(arguments: [String]) -> Bool {
        node(arguments: arguments) == "conseqActive" && arguments.value(after: "-titheSeedTerminal") == "healthUnverified"
    }

    /// U2 (step 3, Task 19): `-titheSeedShieldPaused` draws S5's paused state on the live cover.
    static func seedsShieldPaused(arguments: [String]) -> Bool {
        arguments.contains("-titheSeedShieldPaused")
    }

    /// R-H2 spike aid: draw U2's line 1 with the inline name whatever the switch (her phone only;
    /// the simulator has no app tokens).
    static func seedsInlineAppName(arguments: [String]) -> Bool {
        arguments.contains("-titheSeedInlineAppName")
    }

    static func forcesConsequenceConfirm(arguments: [String]) -> Bool {
        node(arguments: arguments) == "conseqConfirm"
    }

    struct Values: Equatable {
        /// The `TITHE_SESSION_PHASE` vocabulary (`SessionService.applyDebugSessionPhaseIfNeeded`).
        let phase: String
        let durationMinutes: Int
        let remainingSeconds: Int
        let elapsedSeconds: Int
        let lastSessionDurationSeconds: Int
    }

    /// Per node, the engine values that make the live mapping reproduce the fixture strings
    /// (`ScreenFixtures.swift:279-341`): "1:12" on the dial at the markup's 0.42 progress, "38m" /
    /// "2h 32m" / "32h 56m" on unlock (picture fixes T5), "1h 22m" on E2 (T8), "3h" on E3 and
    /// completion; the review's range starts now (T8).
    static func values(for node: String) -> Values {
        switch node {
        case "sessionSetup", "commitPaths", "commitReview", "commitReviewFitness", "sessionSetupFitness":
            return Values(phase: "setup", durationMinutes: 120, remainingSeconds: 120 * 60, elapsedSeconds: 0, lastSessionDurationSeconds: 0)
        case "sessionActive", "sessionActiveFitness":
            // 125 min total; 0.42 elapsed = 3,150 s (the dial's progress). Step 2, Task 10: time left
            // rounds up to the minute, so the fixture dial's "1h 12m" is 72 whole minutes, 4,320 s
            // (it was 4,350 s, which floored to 1h 12m and now rounds to 1h 13m).
            return Values(phase: "active", durationMinutes: 125, remainingSeconds: 4_320, elapsedSeconds: 3_150, lastSessionDurationSeconds: 0)
        case "sessionActiveBoard":
            return Values(phase: "active", durationMinutes: 120, remainingSeconds: 87 * 60, elapsedSeconds: 33 * 60, lastSessionDurationSeconds: 0)
        case "sessionActiveLong":
            return Values(phase: "active", durationMinutes: 780, remainingSeconds: 750 * 60, elapsedSeconds: 30 * 60, lastSessionDurationSeconds: 0)
        case "commitUnlock":
            return Values(phase: "earlyExitUnlock", durationMinutes: 120, remainingSeconds: 82 * 60, elapsedSeconds: 38 * 60, lastSessionDurationSeconds: 0)
        case "commitUnlockFirstMinute":
            return Values(phase: "earlyExitUnlock", durationMinutes: 120, remainingSeconds: 120 * 60 - 40, elapsedSeconds: 40, lastSessionDurationSeconds: 0)
        case "exitPending":
            // Picture fixes T8 (addendum 48): 38 minutes into a 2-hour hour, as E1 before it, so
            // E2's "still yours" is the 1h 22m a member would have left (it read the whole 3h of
            // a seed with nothing elapsed). Elapsed plus remaining is the length.
            return Values(phase: "earlyExitPending", durationMinutes: 120, remainingSeconds: 82 * 60, elapsedSeconds: 38 * 60, lastSessionDurationSeconds: 0)
        case "exitConfirm":
            return Values(phase: "earlyExitConfirm", durationMinutes: 180, remainingSeconds: 3 * 3_600, elapsedSeconds: 0, lastSessionDurationSeconds: 0)
        case "sessionComplete":
            return Values(phase: "sessionComplete", durationMinutes: 180, remainingSeconds: 0, elapsedSeconds: 3 * 3_600, lastSessionDurationSeconds: 3 * 3_600)
        case "fitnessExit":
            return Values(phase: "fitnessExitDecision", durationMinutes: 180, remainingSeconds: 3 * 3_600, elapsedSeconds: 0, lastSessionDurationSeconds: 0)
        case "conseqActive":
            return Values(phase: "earlyExit", durationMinutes: 180, remainingSeconds: 0, elapsedSeconds: 38 * 60, lastSessionDurationSeconds: 38 * 60)
        case "conseqCompleted":
            return Values(phase: "fitnessConsequenceCompleted", durationMinutes: 180, remainingSeconds: 0, elapsedSeconds: 0, lastSessionDurationSeconds: 38 * 60)
        case "conseqExpired":
            return Values(phase: "fitnessConsequenceExpired", durationMinutes: 180, remainingSeconds: 0, elapsedSeconds: 0, lastSessionDurationSeconds: 38 * 60)
        default:   // conseqConfirm: cover 5 over an idle Home
            return Values(phase: "idle", durationMinutes: 180, remainingSeconds: 0, elapsedSeconds: 0, lastSessionDurationSeconds: 0)
        }
    }

    /// The three-step setup flow's starting step for the three setup nodes.
    static func setupStep(for node: String) -> Int {
        switch node {
        case "commitPaths": return 1
        case "commitReview", "commitReviewFitness": return 2
        default: return 0
        }
    }

    static func method(for node: String) -> TitheMethod {
        switch node {
        case "fitnessExit", "conseqActive", "conseqCompleted", "conseqExpired", "sessionActiveFitness",
             "commitReviewFitness", "sessionSetupFitness": return .wellbeing
        case "conseqConfirm": return .cause
        default: return .future
        }
    }

    /// The shield's clock for the session name (P-2): the fixture's "Evening" is 19:00 local.
    /// A seeded clock, not a seeded string: the mapping still names the hour.
    static func shieldClock(now: Date = Date(), calendar: Calendar = .current) -> Date {
        calendar.date(bySettingHour: 19, minute: 0, second: 0, of: now) ?? now
    }

    /// S3's start. Picture fixes T8 (R3, addendum 48): S1 states "Now" and its "Ends" is the clock
    /// plus the length (`SessionSetupView.endsTimeText`), so S3's range starts on the same clock
    /// and its end is S1's "Ends", as a member's would be. (It was a fixed 20:00, which drew S3's
    /// times against S1's "Now".)
    static func reviewStart(now: Date = Date()) -> Date {
        now
    }

    static let charityName = "American Red Cross"

    /// The member's cause for the seeds that draw it: S2's Philanthropy panel and S3's "To" cell
    /// (`commitPaths`, `commitReview`; picture fixes T8, which read "your cause" without one) and
    /// E4's Philanthropy (`conseqConfirm`). Every other node seeds none, as before.
    static func charity(for node: String) -> Charity? {
        switch node {
        case "commitPaths", "commitReview", "conseqConfirm":
            return Charity(name: charityName, category: "Humanitarian", everyOrgSlug: "american-red-cross")
        default:
            return nil
        }
    }
    static let stepTarget: Double = 1_500

    /// The store values behind the node, written through the same stores the app reads.
    @discardableResult
    static func applyOnboarding(to state: OnboardingState, arguments: [String]) -> Bool {
        guard let node = node(arguments: arguments) else { return false }
        state.isOnboardingComplete = true
        state.selectedMethod = method(for: node)
        // Philanthropy coming soon plan (2026-10-01), T9: `-titheSeedMethod <name>` overrides the
        // node's method, so S2 can be captured for a member who still holds `.cause`.
        if let m = arguments.value(after: "-titheSeedMethod").flatMap(OnboardingSeed.method(named:)) {
            state.selectedMethod = m
        }
        state.titheAmount = 25
        if let charity = charity(for: node) {
            state.selectedCharity = charity
        }
        let defaults = AppGroup.defaults
        defaults.set("steps", forKey: AppGroup.Keys.fitnessGoalType)
        defaults.set(stepTarget, forKey: AppGroup.Keys.fitnessGoalTarget)
        defaults.removeObject(forKey: AppGroup.Keys.fitnessGoalSecondaryType)
        let values = values(for: node)
        SessionPreferencesStore().saveDuration(values.durationMinutes)
        if seedsHealthUnverified(arguments: arguments) {
            defaults.set(false, forKey: AppGroup.Keys.healthReadsVerified)
            defaults.set(0.0, forKey: AppGroup.Keys.fitnessGoalCurrent)
            FitnessDebtManager.clearDebt()
            return true
        }
        switch node {
        case "fitnessExit":
            defaults.set(0.0, forKey: AppGroup.Keys.fitnessGoalCurrent)
        case "conseqActive", "conseqExpired":
            defaults.set(1_100.0, forKey: AppGroup.Keys.fitnessGoalCurrent)
            let start = node == "conseqActive" ? Date() : Date().addingTimeInterval(-3 * 86_400)
            FitnessDebtManager.saveDebt(FitnessDebt(goalType: .steps, originalGoal: stepTarget, completedProgress: 1_100,
                                                    startDate: start, weeklyBreakCount: 1, latestBreakDate: start))
        case "conseqCompleted":
            defaults.set(stepTarget, forKey: AppGroup.Keys.fitnessGoalCurrent)
        default:
            break
        }
        return true
    }
}
#endif
