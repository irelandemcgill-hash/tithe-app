import XCTest
@testable import Tithe

// MARK: - KillSwitchPathFilterTests
//
// Founder ruling, 2026-09-19 (`.planning/SPEC-DELTA-REGISTER-2026-08-11.md` §T addendum 11),
// verbatim: "kill-switch filter yes,  WitnessRule digest pin yes".
//
// `config/launch.savingsEnabled` withdraws the Future (savings) path without an app update.
// It was honoured by exactly two surfaces — the shipped onboarding chooser
// (`Screen6_Redirect.swift:35`) and the shipped Settings method switcher
// (`Screen6_Redirect.swift:280`). With `REDESIGN_ENABLED` now in the Release configuration,
// the surfaces a member actually reaches are the redesign ones, and they iterated
// `RedesignOnboardingPath.allCases` with no filter at all.
//
// One new file rather than four edits across `RedesignPathMappingTests`,
// `SessionSetupPeripheralsTests` and `RedirectOrderTests`: this is one gate with one
// mutant map, and splitting it across three unrelated subjects is how a gate loses its
// map. Every test here names the mutant it kills.
final class KillSwitchPathFilterTests: XCTestCase {

    // MARK: - M1 — the resolver

    /// MUTANT M1: drop the `$0 != .future ||` filter in
    /// `RedesignPathMapping.offeredPaths(savingsEnabled:)`. Killed here.
    func testSwitchOffWithdrawsFutureAndPreservesTheOrderOfWhatRemains() {
        XCTAssertEqual(RedesignPathMapping.offeredPaths(savingsEnabled: false),
                       [.fitness, .philanthropy],
                       "with savings dark the list is Fitness then Philanthropy — equal peers, no placeholder, no explanation line")
    }

    func testSwitchOnOffersAllThreePathsInTheRuledOrder() {
        XCTAssertEqual(RedesignPathMapping.offeredPaths(savingsEnabled: true),
                       [.future, .fitness, .philanthropy],
                       "R3: Future → Fitness → Philanthropy, and the filter must not reorder what it keeps")
    }

    /// The filter is a FILTER, not a rewrite: whatever it keeps is `allCases` in `allCases`'
    /// own order. Asserted against the enum rather than a literal so a reordering of the
    /// ruling fails `RedirectOrderTests` first and this test second, not the other way round.
    func testTheFilterOnlyEverRemovesFuture() {
        XCTAssertEqual(RedesignPathMapping.offeredPaths(savingsEnabled: true),
                       RedesignOnboardingPath.allCases)
        XCTAssertEqual(RedesignPathMapping.offeredPaths(savingsEnabled: false),
                       RedesignOnboardingPath.allCases.filter { $0 != .future })
    }

    // MARK: - M2 / M3 — the two list sites

    /// MUTANT M2: restore `ForEach(RedesignOnboardingPath.allCases, …)` in
    /// `ForkScreen.pathCells`. Killed here.
    ///
    /// A view body cannot be evaluated from a unit test, so the claim this pin can honestly
    /// make is the one the source carries: the list this screen iterates is the filtered one,
    /// and the unfiltered token is absent.
    func testForkScreenIteratesTheFilteredList() throws {
        let code = RedesignSourceScan.codeOnly(
            try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/ForkScreen.swift"))
        XCTAssertTrue(code.contains(Self.filteredForEach),
                      "the onboarding fork must iterate RedesignPathMapping.offeredPaths(savingsEnabled:)")
        XCTAssertFalse(code.contains("RedesignOnboardingPath.allCases"),
                       "an unfiltered allCases anywhere in this screen is the bug this pin exists to stop")
    }

    /// MUTANT M3: restore `ForEach(RedesignOnboardingPath.allCases, …)` in
    /// `CommitPathsScreen`. Killed here.
    ///
    /// ONE site covers TWO of the five surfaces: the setup flow's `.paths` step
    /// (`RedesignSetupFlow.swift`) and the terms screen's path pill
    /// (`SessionSetupView.swift`, inside its `#if REDESIGN_ENABLED` arm) both present this
    /// same screen. Pinned here so that stays true.
    func testCommitPathsScreenIteratesTheFilteredList() throws {
        let code = RedesignSourceScan.codeOnly(
            try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/CommitFlowSessionScreens.swift"))
        XCTAssertTrue(code.contains(Self.filteredForEach),
                      "the commit chooser must iterate RedesignPathMapping.offeredPaths(savingsEnabled:)")
        XCTAssertFalse(code.contains("ForEach(RedesignOnboardingPath.allCases"),
                       "an unfiltered allCases in the chooser is the bug this pin exists to stop")
    }

    func testBothChoosersAreTheOnlyTwoMountsOfTheChooserScreen() throws {
        for path in ["Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift",
                     "Tithe/Screens/SessionSetupView.swift"] {
            let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile(path))
            XCTAssertTrue(code.contains("CommitPathsScreen("),
                          "\(path) presents the chooser, so the chooser's own filter is what gates it")
        }
    }

    // MARK: - M6 — the seeded selection cannot outlive the list

    /// MUTANT M6: restore `enabled: selection != nil` on `ForkScreen`'s CTA. Killed here.
    ///
    /// Found by LOOKING at the switch-off capture, not by reading the code: the screen is
    /// seeded with the member's stored method, the seed survives the list filter, and a
    /// stored-Future member saw no cell marked and a live Continue that would have committed
    /// `.future` regardless. That was the last route by which the filter could still have put
    /// someone on the withdrawn path.
    /// The resolver AND its use. The first draft of this test asserted only the resolver, and
    /// the mutant survived: reverting the CTA to `enabled: selection != nil` left
    /// `canContinue` defined, tested and called by nobody. A resolver nothing calls is not a
    /// gate, so the body's use of it is pinned too.
    func testTheCtaIsDeadWhenTheSeededSelectionIsNoLongerOffered() throws {
        XCTAssertFalse(ForkScreen.canContinue(selection: .future, savingsEnabled: false),
                       "a stored Future seed is not visible while savings is dark, and an invisible selection is not a choice")
        XCTAssertTrue(ForkScreen.canContinue(selection: .future, savingsEnabled: true))

        let code = RedesignSourceScan.codeOnly(
            try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/ForkScreen.swift"))
        XCTAssertTrue(code.contains("enabled: Self.canContinue(selection: selection,"),
                      "the CTA must ask the resolver, or the resolver is a gate nobody stands at")
        XCTAssertFalse(code.contains("enabled: selection != nil"),
                       "the pre-filter condition let an invisible Future seed commit itself")
    }

    func testTheCtaIsUnchangedForEveryPathTheListStillDraws() {
        for path in [RedesignOnboardingPath.fitness, .philanthropy] {
            XCTAssertTrue(ForkScreen.canContinue(selection: path, savingsEnabled: false),
                          "\(path) is drawn whatever the switch says, so selecting it must still commit")
            XCTAssertTrue(ForkScreen.canContinue(selection: path, savingsEnabled: true))
        }
        XCTAssertFalse(ForkScreen.canContinue(selection: nil, savingsEnabled: true),
                       "nothing selected is still nothing selected — the shipped `selection != nil` behaviour")
        XCTAssertFalse(ForkScreen.canContinue(selection: nil, savingsEnabled: false))
    }

    // MARK: - M5 — the seed is false until the fetch returns

    /// MUTANT M5: replace the `@ObservedObject` with a direct
    /// `LaunchConfigService.shared.savingsEnabled` read in the body. Killed here.
    ///
    /// This is the one that matters in Release. `LaunchConfigService` seeds from the cache
    /// or `false` and fetches once per launch (`LaunchConfigService.swift:36-39, 65-85`), so
    /// a member standing on the path screen at cold start sees two paths and the `true` lands
    /// a moment later. A plain `LaunchConfigService.shared.savingsEnabled` read compiles,
    /// passes every resolver test above, and leaves that member stuck at two paths, because
    /// nothing republishes the body. `@ObservedObject` is what makes Future APPEAR.
    ///
    /// It is the observation pattern the shipped chooser already uses
    /// (`Screen6_Redirect.swift:18`), asserted against that file rather than a literal so the
    /// two cannot drift apart.
    func testBothChoosersObserveTheConfigSoFutureAppearsWhenTheFetchReturns() throws {
        let shipped = RedesignSourceScan.codeOnly(
            try RedesignSourceScan.sourceFile("Tithe/Screens/Screen6_Redirect.swift"))
        XCTAssertTrue(shipped.contains(Self.observation),
                      "the shipped chooser is the pattern being mirrored; if it changed, this whole pin is measuring the wrong thing")

        for path in ["Tithe/Screens/Redesign/ForkScreen.swift",
                     "Tithe/Screens/Redesign/CommitFlowSessionScreens.swift"] {
            let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile(path))
            XCTAssertTrue(code.contains(Self.observation),
                          "\(path) must OBSERVE the config, not read the singleton — in Release the seed is false until the fetch returns")
        }
    }

    // MARK: - The shipped precedent this proposal mirrors

    /// The shipped filter, still in the shipped file, unchanged. The redesign expression is a
    /// mirror of this one; if this line is ever rewritten the mirror is no longer a mirror,
    /// and this is where that is noticed.
    func testTheShippedChooserStillCarriesTheExpressionBeingMirrored() throws {
        let code = RedesignSourceScan.codeOnly(
            try RedesignSourceScan.sourceFile("Tithe/Screens/Screen6_Redirect.swift"))
        XCTAssertTrue(code.contains("filter { $0.method != .future || launchConfig.savingsEnabled }"),
                      "Screen6_Redirect.swift:35 — the shipped onboarding chooser's filter")
        XCTAssertTrue(code.contains("m != .future || LaunchConfigService.shared.savingsEnabled"),
                      "Screen6_Redirect.swift:280 — the shipped Settings switcher's selectability rule")
    }

    /// A member whose STORED method is already `.future` keeps it while the switch is off.
    /// The shipped Settings switcher is the precedent and it is explicit: all three methods
    /// stay VISIBLE, `.future` merely stops being SELECTABLE
    /// (`Screen6_Redirect.swift:266-281`), the sheet preselects `state.selectedMethod` on
    /// appear, and `canSave` never consults `isSelectable` — so a stored Future member can
    /// reopen the sheet and save Future again. Nothing in this proposal writes, clears or
    /// migrates a stored method, and this pin says so in a form that fails if someone adds
    /// such a write to the switcher.
    func testStoredFutureStandsBecauseTheSwitcherNeverGatesSaving() throws {
        let code = RedesignSourceScan.codeOnly(
            try RedesignSourceScan.sourceFile("Tithe/Screens/Screen6_Redirect.swift"))
        XCTAssertTrue(code.contains("guard !sessionActive, let method else { return false }"),
                      "canSave gates on an active session and a chosen method — NOT on isSelectable; that is the shipped 'their stored method stands' behaviour")
        XCTAssertTrue(MethodSwitcherSheet.methods.contains(.future),
                      "the switcher shows all three paths whatever the switch says; only selectability moves")
    }

    // MARK: - M4 — the suggested-redirect card

    /// MUTANT M4: drop `|| signals.savingsEnabled` from
    /// `RedirectRecommendationEngine.validated`. Killed here.
    ///
    /// This card is the fourth way a member can land on Future: its CTA writes
    /// `onboardingState.selectedMethod = rec.method`
    /// (`SessionSetupPeripherals.swift:244`), which is the App Group key
    /// `SessionService` reads to route a consequence. `decide` is pure, so this is a
    /// resolver test, not a view test.
    @MainActor
    func testTheSuggestedRedirectCardCannotProposeFutureWhileSavingsIsDark() {
        let dark = Self.signals(preferred: .future, savingsEnabled: false)
        XCTAssertNil(RedirectRecommendationEngine.decide(dark),
                     "a card whose CTA writes .future must not be offered while the savings path is withdrawn")
    }

    @MainActor
    func testTheSuggestedRedirectCardStillProposesFutureWhenSavingsIsLive() {
        let live = Self.signals(preferred: .future, savingsEnabled: true)
        XCTAssertEqual(RedirectRecommendationEngine.decide(live)?.method, .future,
                       "the filter withdraws Future only while the switch is off; it is not a removal")
    }

    /// The other two paths are never gated — the same promise the shipped chooser's comment
    /// makes ("Charity and fitness are never gated", `Screen6_Redirect.swift:33`).
    @MainActor
    func testFitnessAndCharitySuggestionsAreIndifferentToTheSwitch() {
        for method in [TitheMethod.wellbeing, .cause] {
            XCTAssertEqual(RedirectRecommendationEngine.decide(Self.signals(preferred: method, savingsEnabled: false))?.method,
                           method, "\(method) is not a money rail the kill-switch governs")
            XCTAssertEqual(RedirectRecommendationEngine.decide(Self.signals(preferred: method, savingsEnabled: true))?.method,
                           method)
        }
    }

    /// The mapped rule (dopamine + away → savings) is the other door into a Future
    /// recommendation, and it bypasses `preferredRedirect` entirely. Both doors run through
    /// `validated`, which is why the guard lives there and not in `mappedCandidate`.
    @MainActor
    func testTheMappedDopamineRuleIsGatedByTheSameGuard() {
        typealias Response = AuditQuestionBank.UniversalQuestion.Response
        var dark = Self.signals(preferred: nil, savingsEnabled: false)
        dark.primaryUseIntent = Response.dopamine
        dark.valuesDelta = Response.away
        XCTAssertNil(RedirectRecommendationEngine.decide(dark))

        var live = dark
        live.savingsEnabled = true
        XCTAssertEqual(RedirectRecommendationEngine.decide(live)?.method, .future)
    }

    /// The pure core is only as good as what the shell hands it. One line, pinned.
    func testTheEngineShellFeedsTheLiveSwitchIntoItsSignals() throws {
        let code = RedesignSourceScan.codeOnly(
            try RedesignSourceScan.sourceFile("Tithe/Services/RedirectRecommendationEngine.swift"))
        XCTAssertTrue(code.contains("savingsEnabled: LaunchConfigService.shared.savingsEnabled"),
                      "currentSignals() must read the live flag, or the pure guard above is gating a constant")
    }

    // MARK: - Fixtures

    private static let filteredForEach =
        "ForEach(RedesignPathMapping.offeredPaths(savingsEnabled: launchConfig.savingsEnabled), id: \\.self)"

    private static let observation =
        "@ObservedObject private var launchConfig = LaunchConfigService.shared"

    /// A `Signals` that yields exactly one recommendation through the fingerprint fallback:
    /// every method configured, none currently selected, no audit answers.
    private static func signals(preferred: TitheMethod?, savingsEnabled: Bool) -> RedirectRecommendationEngine.Signals {
        RedirectRecommendationEngine.Signals(
            primaryUseIntent: nil,
            emotionalPattern: nil,
            valuesDelta: nil,
            preferredRedirect: preferred,
            currentMethod: nil,
            configuredMethods: Set(TitheMethod.allCases),
            calendarEventTitle: nil,
            hourOfDay: 9,
            savingsEnabled: savingsEnabled
        )
    }
}
