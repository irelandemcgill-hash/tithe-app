import XCTest
@testable import Tithe

final class OnboardingSeedTests: XCTestCase {
    func test_seedSetsScreenAndMethod() {
        let state = OnboardingState()
        let applied = OnboardingSeed.apply(to: state, arguments: ["x", "-titheSeedOnboarding", "theDeal", "-titheSeedMethod", "cause"])
        XCTAssertTrue(applied)
        XCTAssertEqual(state.currentScreen, .theDeal)
        XCTAssertEqual(state.selectedMethod, .cause)
        XCTAssertFalse(state.isOnboardingComplete)
    }
    func test_noArgumentIsNoOp() {
        let state = OnboardingState()
        let before = state.currentScreen
        XCTAssertFalse(OnboardingSeed.apply(to: state, arguments: ["x"]))
        XCTAssertEqual(state.currentScreen, before)
    }
    func test_everyScreenNameResolves() {
        for s in OnboardingScreen.allCases { XCTAssertEqual(OnboardingSeed.screen(named: "\(s)"), s) }
    }

    // MARK: - Task 2 (plan 2): amount seed

    /// Byte-identity gate: the seeded `.amount` route must show the SAME figure the fixture
    /// route shows (`DebugScreenRouter`'s `ScreenFixtures.redesignAmountInitialValue`), or the
    /// two captures diverge and the `cmp` check fails.
    func test_amountSeedSetsTitheAmountToTheFixtureValue() {
        let state = OnboardingState()
        let applied = OnboardingSeed.apply(to: state, arguments: ["x", "-titheSeedOnboarding", "amount", "-titheSeedMethod", "future"])
        XCTAssertTrue(applied)
        XCTAssertEqual(state.currentScreen, .amount)
        XCTAssertEqual(state.titheAmount, ScreenFixtures.redesignAmountInitialValue)
    }

    /// Every other seeded screen must leave `titheAmount` untouched — the seed only overrides
    /// it for `.amount`, the one node whose capture depends on it.
    func test_nonAmountSeedLeavesTitheAmountUntouched() {
        let state = OnboardingState()
        let before = state.titheAmount
        XCTAssertTrue(OnboardingSeed.apply(to: state, arguments: ["x", "-titheSeedOnboarding", "theDeal", "-titheSeedMethod", "cause"]))
        XCTAssertEqual(state.titheAmount, before)
    }

    // MARK: - Task 3: audit sub-flow seeding

    func test_auditStepReadsTheFlag() {
        XCTAssertEqual(OnboardingSeed.auditStep(arguments: ["x", "-titheSeedAuditStep", "commitments"]), "commitments")
    }

    func test_auditStepIsNilWhenTheFlagIsAbsent() {
        XCTAssertNil(OnboardingSeed.auditStep(arguments: ["x"]))
    }

    func test_auditPlatformsParsesTheCommaSeparatedList() {
        XCTAssertEqual(OnboardingSeed.auditPlatforms(arguments: ["x", "-titheSeedAuditPlatforms", "Instagram,TikTok"]),
                       ["Instagram", "TikTok"])
    }

    func test_auditPlatformsIsNilWhenTheFlagIsAbsent() {
        XCTAssertNil(OnboardingSeed.auditPlatforms(arguments: ["x"]))
    }

    // MARK: - Task 5: cover 1 (gateScreenTime) revoked-Screen-Time seed

    func test_revokedScreenTimeSeedDetectsTheFlag() {
        XCTAssertTrue(OnboardingSeed.isRevokedScreenTimeSeeded(arguments: ["x", "-titheSeedRevokedScreenTime"]))
    }

    func test_revokedScreenTimeSeedIsFalseWhenAbsent() {
        XCTAssertFalse(OnboardingSeed.isRevokedScreenTimeSeeded(arguments: ["x", "-titheSeedOnboarding", "theDeal"]))
    }

    func test_revokedScreenTimeSeedIgnoresAnUnrelatedArgument() {
        // Guards the exact-match contract: a similarly-named or partially-matching argument
        // must not be mistaken for the flag itself.
        XCTAssertFalse(OnboardingSeed.isRevokedScreenTimeSeeded(arguments: ["x", "-titheSeedRevoked"]))
        XCTAssertFalse(OnboardingSeed.isRevokedScreenTimeSeeded(arguments: ["x", "-titheSeedRevokedScreenTimeExtra"]))
    }

    // MARK: - Task 3: appSelection display-count seed

    func test_appSelectionSetSeedParsesCounts() {
        XCTAssertEqual(OnboardingSeed.appSelectionSet(arguments: ["x", "-titheSeedAppSelectionSet", "4,1"]).map { [$0.apps, $0.categories] }, [4, 1])
        XCTAssertNil(OnboardingSeed.appSelectionSet(arguments: ["x"]))
        XCTAssertNil(OnboardingSeed.appSelectionSet(arguments: ["x", "-titheSeedAppSelectionSet", "four"]))
        // Addition beyond the brief's verbatim text (disclosed in the task report): the brief's
        // three assertions above cannot discriminate mutant (c) ("the parser accepts a single
        // value alone") from the correct `parts.count == 2` guard, because none of the three
        // inputs is a single bare value. This line closes that gap.
        XCTAssertNil(OnboardingSeed.appSelectionSet(arguments: ["x", "-titheSeedAppSelectionSet", "4"]))
    }

    // MARK: - Task 3: permissions node seeding

    func test_permissionsSeedParses() {
        let s = OnboardingSeed.permissions(arguments: ["x", "-titheSeedPermissions", "health", "-titheSeedPermissionsDenied", "-titheSeedPermissionsGrants", "1,0,1"])
        XCTAssertEqual(s?.step, .health); XCTAssertEqual(s?.denied, true)
        XCTAssertEqual(s.map { [$0.grants.0, $0.grants.1, $0.grants.2] }, [true, false, true])
        XCTAssertNil(OnboardingSeed.permissions(arguments: ["x"]))
        XCTAssertNil(OnboardingSeed.permissions(arguments: ["x", "-titheSeedPermissions", "sleep"]))
    }

    /// Final review M-9: `RedesignPermissionsFlow.initialDeniedLine(seed:)` used
    /// `ScreenFixtures.permissionsDeniedLine` (the Screen Time prototype line) for a denied seed
    /// on ANY step. A `-titheSeedPermissions notifications -titheSeedPermissionsDenied` capture
    /// must show the settled Notifications/Health line, not the Screen Time fixture text.
    func test_seededDeniedLineFollowsTheStep() {
        XCTAssertEqual(RedesignPermissionsFlow.initialDeniedLine(seed: (step: .screenTime, denied: true, grants: (false, false, false))),
                       ScreenFixtures.permissionsDeniedLine)
        XCTAssertEqual(RedesignPermissionsFlow.initialDeniedLine(seed: (step: .notifications, denied: true, grants: (false, false, false))),
                       PermissionsSequence.deniedLine(for: .notifications))
        XCTAssertEqual(RedesignPermissionsFlow.initialDeniedLine(seed: (step: .health, denied: true, grants: (false, false, false))),
                       PermissionsSequence.deniedLine(for: .health))
        XCTAssertNil(RedesignPermissionsFlow.initialDeniedLine(seed: (step: .done, denied: true, grants: (false, false, false))))
        XCTAssertNil(RedesignPermissionsFlow.initialDeniedLine(seed: (step: .notifications, denied: false, grants: (false, false, false))))
        XCTAssertNil(RedesignPermissionsFlow.initialDeniedLine(seed: nil))
    }

    // MARK: - Task 3 (plan 2): fitness node seeding

    func test_fitnessSeedParsesStepAndUnit() {
        let s = OnboardingSeed.fitness(arguments: ["x", "-titheSeedFitness", "fitTarget", "-titheSeedFitnessUnit", "minutes"])
        XCTAssertEqual(s?.step, .fitTarget)
        XCTAssertEqual(s?.unit, .minutes)
        XCTAssertNil(s?.dial)
    }

    /// `-titheSeedFitnessUnit` absent -> `.steps`, matching `FitGoalScreen`'s own default
    /// selection and `ScreenFixtures.redesignFitnessUnit`.
    func test_fitnessSeedDefaultsUnitToSteps() {
        let s = OnboardingSeed.fitness(arguments: ["x", "-titheSeedFitness", "fitGoal"])
        XCTAssertEqual(s?.step, .fitGoal)
        XCTAssertEqual(s?.unit, .steps)
    }

    func test_fitnessSeedParsesTheDialOverride() {
        let s = OnboardingSeed.fitness(arguments: ["x", "-titheSeedFitness", "fitTarget",
                                                    "-titheSeedFitnessUnit", "steps",
                                                    "-titheSeedFitnessDial", "500,5000,250,1500"])
        XCTAssertEqual(s?.dial?.min, 500)
        XCTAssertEqual(s?.dial?.max, 5000)
        XCTAssertEqual(s?.dial?.step, 250)
        XCTAssertEqual(s?.dial?.value, 1500)
    }

    func test_fitnessSeedIsNilWhenTheFlagIsAbsent() {
        XCTAssertNil(OnboardingSeed.fitness(arguments: ["x"]))
    }

    func test_fitnessSeedIsNilOnAnUnrecognizedStep() {
        XCTAssertNil(OnboardingSeed.fitness(arguments: ["x", "-titheSeedFitness", "sleep"]))
    }

    func test_fitnessSeedDialIsNilOnAMalformedValue() {
        let s = OnboardingSeed.fitness(arguments: ["x", "-titheSeedFitness", "fitTarget", "-titheSeedFitnessDial", "not,a,dial"])
        XCTAssertNotNil(s)
        XCTAssertNil(s?.dial)
    }

    // MARK: - Task 4 (plan 2): charity catalogue seed

    func test_charityCatalogueSeedRecognizesSpec() {
        XCTAssertTrue(OnboardingSeed.charityCatalogue(arguments: ["x", "-titheSeedCharityCatalogue", "spec"]))
    }

    func test_charityCatalogueSeedDefaultsToFalseWhenTheFlagIsAbsent() {
        XCTAssertFalse(OnboardingSeed.charityCatalogue(arguments: ["x"]))
    }

    func test_charityCatalogueSeedIsFalseOnAnUnrecognizedValue() {
        XCTAssertFalse(OnboardingSeed.charityCatalogue(arguments: ["x", "-titheSeedCharityCatalogue", "live"]))
    }

    // MARK: - Task 5 (plan 2): link node seed

    func test_linkSeedParsesEachStep() {
        XCTAssertEqual(OnboardingSeed.link(arguments: ["x", "-titheSeedLink", "choose"])?.step, .choose)
        XCTAssertEqual(OnboardingSeed.link(arguments: ["x", "-titheSeedLink", "checking"])?.step, .checking)
        XCTAssertEqual(OnboardingSeed.link(arguments: ["x", "-titheSeedLink", "consent"])?.step, .consent)
        XCTAssertEqual(OnboardingSeed.link(arguments: ["x", "-titheSeedLink", "complete"])?.step, .complete)
    }

    /// `-titheSeedLinkOutcome` absent -> `linked` (true), matching the brief's own default.
    func test_linkSeedDefaultsOutcomeToLinked() {
        let s = OnboardingSeed.link(arguments: ["x", "-titheSeedLink", "checking"])
        XCTAssertEqual(s?.outcomeLinked, true)
    }

    func test_linkSeedParsesExitedOutcome() {
        let s = OnboardingSeed.link(arguments: ["x", "-titheSeedLink", "checking", "-titheSeedLinkOutcome", "exited"])
        XCTAssertEqual(s?.outcomeLinked, false)
    }

    func test_linkSeedIsNilWhenTheFlagIsAbsent() {
        XCTAssertNil(OnboardingSeed.link(arguments: ["x"]))
    }

    func test_linkSeedIsNilOnAnUnrecognizedStep() {
        XCTAssertNil(OnboardingSeed.link(arguments: ["x", "-titheSeedLink", "confirm"]))
    }
    // MARK: - Task 1 (plan 3): paywall node seed

    func test_paywallSeedParsesEachEntry() {
        XCTAssertEqual(OnboardingSeed.paywall(arguments: ["x", "-titheSeedPaywall", "ready"])?.entry, .ready(productsAvailable: true))
        XCTAssertEqual(OnboardingSeed.paywall(arguments: ["x", "-titheSeedPaywall", "entitled"])?.entry, .entitled)
        XCTAssertEqual(OnboardingSeed.paywall(arguments: ["x", "-titheSeedPaywall", "unavailable"])?.entry, .ready(productsAvailable: false))
    }

    /// `-titheSeedPaywallOutcome` absent -> `subscribed`, the plan's own default.
    func test_paywallSeedDefaultsOutcomeToSubscribed() {
        XCTAssertEqual(OnboardingSeed.paywall(arguments: ["x", "-titheSeedPaywall", "ready"])?.outcome, .subscribed)
    }

    func test_paywallSeedParsesEachOutcome() {
        XCTAssertEqual(OnboardingSeed.paywall(arguments: ["x", "-titheSeedPaywall", "ready", "-titheSeedPaywallOutcome", "pending"])?.outcome,
                       .pending(message: ScreenFixtures.paywallPendingMessage))
        XCTAssertEqual(OnboardingSeed.paywall(arguments: ["x", "-titheSeedPaywall", "ready", "-titheSeedPaywallOutcome", "cancelled"])?.outcome, .cancelled)
        XCTAssertEqual(OnboardingSeed.paywall(arguments: ["x", "-titheSeedPaywall", "ready", "-titheSeedPaywallOutcome", "failed"])?.outcome,
                       .failed(message: ScreenFixtures.paywallFailedMessage))
        XCTAssertEqual(OnboardingSeed.paywall(arguments: ["x", "-titheSeedPaywall", "ready", "-titheSeedPaywallOutcome", "refunded"])?.outcome, .subscribed,
                       "an unrecognized outcome falls back to the default rather than crashing the parse")
    }

    func test_paywallSeedIsNilWhenTheFlagIsAbsent() {
        XCTAssertNil(OnboardingSeed.paywall(arguments: ["x"]))
    }

    func test_paywallSeedIsNilOnAnUnrecognizedEntry() {
        XCTAssertNil(OnboardingSeed.paywall(arguments: ["x", "-titheSeedPaywall", "trialing"]))
    }
    // MARK: - Tasks 3 and 4 (plan 3): starting schedule and celebration seeds

    func test_scheduleSeedParsesEachStep() {
        XCTAssertEqual(OnboardingSeed.schedule(arguments: ["x", "-titheSeedSchedule", "intake"])?.step, .intake)
        XCTAssertEqual(OnboardingSeed.schedule(arguments: ["x", "-titheSeedSchedule", "reveal"])?.step, .reveal)
        XCTAssertNil(OnboardingSeed.schedule(arguments: ["x", "-titheSeedSchedule", "accept"]))
        XCTAssertNil(OnboardingSeed.schedule(arguments: ["x"]))
    }

    func test_scheduleSeedSpecRowsAndAnswers() {
        let spec = OnboardingSeed.schedule(arguments: ["x", "-titheSeedSchedule", "reveal", "-titheSeedScheduleRows", "spec"])
        XCTAssertEqual(spec?.specRows, true)
        XCTAssertNil(spec?.answers)
        let live = OnboardingSeed.schedule(arguments: ["x", "-titheSeedSchedule", "reveal", "-titheSeedScheduleAnswers", "morning,coupleBlocks,weekdays"])
        XCTAssertEqual(live?.specRows, false)
        XCTAssertEqual(live?.answers, IntakeAnswers(timing: .morning, amount: .coupleBlocks, days: .weekdays))
        let weekends = OnboardingSeed.schedule(arguments: ["x", "-titheSeedSchedule", "reveal", "-titheSeedScheduleAnswers", "evening,oneShortBlock,weekends"])
        XCTAssertEqual(weekends?.answers?.days, .custom([1, 7]))
        let malformed = OnboardingSeed.schedule(arguments: ["x", "-titheSeedSchedule", "reveal", "-titheSeedScheduleAnswers", "dawn,coupleBlocks,weekdays"])
        XCTAssertNil(malformed?.answers, "a malformed triple leaves answers nil rather than crashing the parse")
    }

    func test_celebrationHourSeedParsesAndRangeChecks() {
        XCTAssertEqual(OnboardingSeed.celebrationHour(arguments: ["x", "-titheSeedCelebrationHour", "7"]), 7)
        XCTAssertEqual(OnboardingSeed.celebrationHour(arguments: ["x", "-titheSeedCelebrationHour", "0"]), 0)
        XCTAssertNil(OnboardingSeed.celebrationHour(arguments: ["x", "-titheSeedCelebrationHour", "24"]))
        XCTAssertNil(OnboardingSeed.celebrationHour(arguments: ["x", "-titheSeedCelebrationHour", "seven"]))
        XCTAssertNil(OnboardingSeed.celebrationHour(arguments: ["x"]))
    }

    func test_celebrationSeedSetsTheEarliestHourOnTheState() {
        let state = OnboardingState()
        XCTAssertTrue(OnboardingSeed.apply(to: state, arguments: ["x", "-titheSeedOnboarding", "celebration", "-titheSeedCelebrationHour", "18"]))
        XCTAssertEqual(state.currentScreen, .celebration)
        XCTAssertEqual(state.startingScheduleEarliestHour, 18)
        let bare = OnboardingState()
        XCTAssertTrue(OnboardingSeed.apply(to: bare, arguments: ["x", "-titheSeedOnboarding", "celebration"]))
        XCTAssertNil(bare.startingScheduleEarliestHour, "no hour seed leaves the no-draft variant")
    }
}
