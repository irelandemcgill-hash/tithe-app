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

    /// DATED CORRECTION 2026-10-01 (register section T addendum 55): Philanthropy is still DRAWN
    /// whatever the savings switch says, but it commits only while Philanthropy is on. The savings
    /// claim this test makes is unchanged; `testTheForkCannotCommitPhilanthropy` holds the new rule.
    func testTheCtaIsUnchangedForEveryPathTheListStillDraws() {
        XCTAssertTrue(ForkScreen.canContinue(selection: .fitness, savingsEnabled: false))
        XCTAssertTrue(ForkScreen.canContinue(selection: .fitness, savingsEnabled: true))
        XCTAssertTrue(ForkScreen.canContinue(selection: .philanthropy, savingsEnabled: false, philanthropyAvailable: true))
        XCTAssertTrue(ForkScreen.canContinue(selection: .philanthropy, savingsEnabled: true, philanthropyAvailable: true))
        XCTAssertFalse(ForkScreen.canContinue(selection: nil, savingsEnabled: true),
                       "nothing selected is still nothing selected — the shipped `selection != nil` behaviour")
        XCTAssertFalse(ForkScreen.canContinue(selection: nil, savingsEnabled: false))
    }

    /// *** NAMED MUTANT `fork-cause-continues` (`canContinue` reads `offeredPaths` again): dies. ***
    func testTheForkCannotCommitPhilanthropy() {
        XCTAssertFalse(ForkScreen.canContinue(selection: .philanthropy, savingsEnabled: true),
                       "a resumed .cause seed is not a choice")
        XCTAssertFalse(ForkScreen.canContinue(selection: .philanthropy, savingsEnabled: false))
        XCTAssertTrue(ForkScreen.canContinue(selection: .philanthropy, savingsEnabled: true, philanthropyAvailable: true))
        XCTAssertTrue(ForkScreen.canContinue(selection: .fitness, savingsEnabled: false))
        XCTAssertTrue(ForkScreen.canContinue(selection: .future, savingsEnabled: true))
    }

    /// *** NAMED MUTANTS `fork-cell-tappable` (drop `.disabled(!isAvailable)` from `TithePathCell`),
    /// `fork-name-undimmed` (drop the `TitheOpacity.heavy` on the name) and `fork-no-option-state`
    /// (the fork passes `path.line` and `selection == path` again): each dies.
    /// Controller ruling: the dim is `TitheOpacity.heavy` (0.6), not `.disabled` (0.4); nothing
    /// below 55%. ***
    func testTheForkDrawsPhilanthropyAsComingSoon() throws {
        let fork = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/ForkScreen.swift"))
        XCTAssertTrue(fork.contains("RedesignPathMapping.optionState(path, availableLine: path.line, selected: selection)"))
        XCTAssertTrue(fork.contains("isAvailable: option.isAvailable"))
        XCTAssertFalse(fork.contains("isSelected: selection == path"), "a coming-soon seed must not be marked")
        let blocks = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Components/Redesign/OnboardingContentBlocks.swift"))
        let cell = try XCTUnwrap(blocks.range(of: "struct TithePathCell").map {
            String(blocks[$0.lowerBound...].prefix(upTo: blocks.range(of: "enum Metrics", range: $0.upperBound..<blocks.endIndex)!.lowerBound))
        })
        XCTAssertFalse(cell.contains(".disabled(!isAvailable)"),
                       "FIX ROUND 1 (I1): `.disabled` makes the system dim the whole label; an unavailable cell is a non-button instead (`testUnavailableForkAndS2OptionsAreNotButtons`)")
        XCTAssertTrue(cell.contains("TitheOpacity.heavy"), "its name is dimmed")
        XCTAssertFalse(cell.contains("TitheOpacity.disabled"), "0.4 is below the 55% floor")
        XCTAssertTrue(cell.contains("TitheHaptics.selection(); action()"), "the live cell's haptic is unchanged (ruling A-3)")
    }

    /// One screen covers all three S2 mounts (`testBothChoosersAreTheOnlyTwoMountsOfTheChooserScreen`).
    ///
    /// *** NAMED MUTANTS `s2-panel-tappable` (drop `.disabled(!isAvailable)` from `TithePathPanel`),
    /// `s2-no-option-state` (the chooser passes `destination(for: path)` and `path == selected` again),
    /// `s2-pick-unguarded` (the action calls `pickAction(path)` unguarded) and `s2-photo-undimmed`
    /// (the photograph keeps full opacity): each dies. Controller ruling: the photograph dims to
    /// `TitheOpacity.heavy` (0.6), not `.disabled` (0.4); nothing below 55%. ***
    func testS2DrawsPhilanthropyAsComingSoonAndNeverPicksIt() throws {
        let screens = RedesignSourceScan.codeOnly(
            try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/CommitFlowSessionScreens.swift"))
        XCTAssertTrue(screens.contains(Self.filteredForEach), "the drawn list is unchanged")
        XCTAssertTrue(screens.contains("RedesignPathMapping.optionState(path, availableLine: destination(for: path), selected: selected)"))
        XCTAssertTrue(screens.contains("action: { if option.isAvailable { pickAction(path) } }"))
        XCTAssertFalse(screens.contains("isSelected: path == selected,"), "a coming-soon panel is never current")
        let blocks = RedesignSourceScan.codeOnly(
            try RedesignSourceScan.sourceFile("Tithe/Components/Redesign/SessionLoopContentBlocks.swift"))
        let panel = try XCTUnwrap(blocks.range(of: "struct TithePathPanel").map {
            String(blocks[$0.lowerBound...].prefix(upTo: blocks.range(of: "enum Metrics", range: $0.upperBound..<blocks.endIndex)!.lowerBound))
        })
        XCTAssertFalse(panel.contains(".disabled(!isAvailable)"),
                       "FIX ROUND 1 (I1): see `testUnavailableForkAndS2OptionsAreNotButtons`")
        XCTAssertTrue(panel.contains(".opacity(isAvailable ? 1 : TitheOpacity.heavy)"), "the photograph dims")
        XCTAssertFalse(panel.contains("TitheOpacity.disabled"), "0.4 is below the 55% floor")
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

    /// The sheet keeps all three visible (`MethodSwitcherSheet.methods`, R3) and makes Philanthropy
    /// unselectable, unpreselected and labelled P-183. `canSave` is unchanged, so with nothing
    /// preselected Save stays disabled until a live path is tapped, and closing writes nothing.
    ///
    /// *** NAMED MUTANTS `set-cause-selectable` (drop `&& !LaunchAvailability.isComingSoon(m)`),
    /// `set-cause-preselected` (`method = state.selectedMethod` again), `set-subtitle-kept`
    /// (the Philanthropy card keeps its sublabel) and `set-dim-literal` (the card dims to a
    /// literal 0.45 again): each dies. Controller ruling: the dim is `TitheOpacity.heavy` (0.6),
    /// never 0.4 or 0.45, and the unregistered hint "Not yet available" is not added to the
    /// Philanthropy card (its sublabel already reads P-183 to VoiceOver). ***
    func testTheSettingsSwitcherShowsPhilanthropyAsComingSoon() throws {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Screen6_Redirect.swift"))
        XCTAssertTrue(code.contains("(m != .future || LaunchConfigService.shared.savingsEnabled) && !LaunchAvailability.isComingSoon(m)"))
        XCTAssertTrue(code.contains("method = LaunchAvailability.preselection(state.selectedMethod)"))
        XCTAssertFalse(code.contains("method = state.selectedMethod\n"), "a stored .cause is not preselected")
        XCTAssertTrue(code.contains("subtitle: LaunchAvailability.isComingSoon(m)"))
        XCTAssertTrue(code.contains("? CopyBank.Redesign.Onboarding.pathComingSoon"))
        XCTAssertFalse(code.contains(".opacity(isSelectable(m) ? 1 : TitheOpacity.heavy)"),
                       "FIX ROUND 1 (I2): the sheet no longer dims the whole card (that took the subtitle to 4.0:1); SilverCard dims its fill and name (`testUnavailableSettingsCardsGiveTheSubtitleFullInk`)")
        XCTAssertFalse(code.contains("0.45"), "0.45 is below the 55% floor")
        XCTAssertFalse(code.contains("Not yet available"),
                       "FIX ROUND 1 (C1): the unregistered hint is gone from every card; the disabled trait carries the state")
        XCTAssertEqual(MethodSwitcherSheet.methods, TitheMethod.allCases, "Philanthropy stays visible, in R3 order")
    }

    /// FIX ROUND 1, C1 + M1 (accessibility review, 2026-10-01). An unavailable card (Philanthropy,
    /// and Future while savings is dark) is a disabled control, so VoiceOver hears it as dimmed,
    /// not as an actionable button; it shows no arrow glyph; it carries no hint (the trait says
    /// it); and the press style draws no pressed state on it.
    ///
    /// *** NAMED MUTANTS `c1-enabled` (drop `.disabled(!isAvailable)` from `SilverCard`),
    /// `m1-glyph` (the arrow glyph is drawn on an unavailable card again) and `c1-hint`
    /// (the sheet gives an unavailable card the "Not yet available" hint again): each dies. ***
    func testUnavailableSettingsCardsAreDisabledAndShowNoGlyph() throws {
        let controls = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Components/AppControls.swift"))
        let card = try XCTUnwrap(controls.range(of: "struct SilverCard").map {
            String(controls[$0.lowerBound...].prefix(upTo: controls.range(of: "\nstruct ", range: $0.upperBound..<controls.endIndex)?.lowerBound ?? controls.endIndex))
        })
        XCTAssertTrue(card.contains("var isAvailable: Bool = true"), "the default leaves every other SilverCard unchanged")
        XCTAssertTrue(card.contains(".disabled(!isAvailable)"), "an unavailable card is not enabled (c1-enabled)")
        XCTAssertTrue(card.contains("if isAvailable { affordance }"), "no arrow glyph on an unavailable card (m1-glyph)")
        XCTAssertFalse(card.contains("affordance\n"), "the glyph is only ever drawn through the guard")
        XCTAssertTrue(card.contains(".accessibilityHint(isAvailable ? \"Double tap to choose\" : \"\")"))
        let press = try XCTUnwrap(controls.range(of: "struct PressOpacityStyle").map {
            String(controls[$0.lowerBound...].prefix(600))
        })
        XCTAssertTrue(press.contains("@Environment(\\.isEnabled)"), "no pressed state on a disabled control")
        XCTAssertTrue(press.contains("configuration.isPressed && isEnabled"))
        let sheet = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Screen6_Redirect.swift"))
        XCTAssertTrue(sheet.contains("isAvailable: isSelectable(m)"), "the sheet tells the card what it can do")
        XCTAssertFalse(sheet.contains("Not yet available"), "the unregistered hint is gone (c1-hint)")
    }

    /// FIX ROUND 1, I1 (accessibility review, 2026-10-01). `.buttonStyle(.plain)` plus `.disabled`
    /// makes the system dim the whole label on top of our own opacity (the captures read about
    /// 2.5:1). An unavailable fork cell or S2 panel is therefore not a button at all: a combined
    /// element labelled "<name>, <line>" (P-183), no button trait, no system dim. On the fork only
    /// the name is dimmed (`TitheOpacity.heavy`) and "Coming soon" keeps its authored ink; on S2
    /// only the photograph is dimmed, the name, "Coming soon" and the scrim keep full strength.
    ///
    /// *** NAMED MUTANTS `i1-fork-button` (the unavailable cell is a Button with `.disabled` again),
    /// `i1-fork-label` (the unavailable cell loses its combined label), `i1-s2-button`,
    /// `i1-s2-label` and `i1-s2-dims-all` (the dim moves from the photograph to the whole panel):
    /// each dies. ***
    func testUnavailableForkAndS2OptionsAreNotButtons() throws {
        func squash(_ s: String) -> String { s.filter { !$0.isWhitespace } }
        let blocks = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Components/Redesign/OnboardingContentBlocks.swift"))
        let cell = squash(try XCTUnwrap(blocks.range(of: "struct TithePathCell").map {
            String(blocks[$0.lowerBound...].prefix(upTo: blocks.range(of: "enum Metrics", range: $0.upperBound..<blocks.endIndex)!.lowerBound))
        }))
        XCTAssertTrue(cell.contains(squash("if isAvailable { Button(action: { TitheHaptics.selection(); action() }) { content }")),
                      "the live cell is the same button, same haptic (ruling A-3)")
        XCTAssertTrue(cell.contains(squash("} else { content .accessibilityElement(children: .combine) .accessibilityLabel(\"\\(name), \\(line)\") .accessibilityRemoveTraits(.isButton) }")),
                      "an unavailable cell is a labelled non-button (i1-fork-button, i1-fork-label)")
        XCTAssertFalse(cell.contains("disabled("), "no system disabled style anywhere on the cell")
        XCTAssertTrue(cell.contains(squash(".opacity(isAvailable ? 1 : TitheOpacity.heavy)")), "only the name is dimmed")
        XCTAssertEqual(cell.components(separatedBy: "TitheOpacity.heavy").count - 1, 1, "and nothing else on the cell")

        let sl = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Components/Redesign/SessionLoopContentBlocks.swift"))
        let panel = squash(try XCTUnwrap(sl.range(of: "struct TithePathPanel").map {
            String(sl[$0.lowerBound...].prefix(upTo: sl.range(of: "enum Metrics", range: $0.upperBound..<sl.endIndex)!.lowerBound))
        }))
        XCTAssertTrue(panel.contains(squash("if isAvailable { Button(action: action) { content } .buttonStyle(.plain) .accessibilityLabel(\"\\(name), \\(destination)\")")),
                      "the live panel keeps its label and the selected trait (U-7)")
        XCTAssertTrue(panel.contains(squash("} else { content .accessibilityElement(children: .combine) .accessibilityLabel(\"\\(name), \\(destination)\") .accessibilityRemoveTraits(.isButton) }")),
                      "an unavailable panel is a labelled non-button (i1-s2-button, i1-s2-label)")
        XCTAssertFalse(panel.contains("disabled("))
        XCTAssertTrue(panel.contains(squash("TitheCoverPhoto(name: photo, anchor: photoAnchor) .opacity(isAvailable ? 1 : TitheOpacity.heavy)")),
                      "the dim sits on the photograph only (i1-s2-dims-all)")
        XCTAssertEqual(panel.components(separatedBy: "TitheOpacity.heavy").count - 1, 1, "and nothing else on the panel")
    }

    /// FIX ROUND 1, I2 (accessibility review, 2026-10-01). "Coming soon" on the dimmed light card
    /// read 2.4:1 (ink62 under a 0.6 dim). Full ink under the same whole-card dim still measured
    /// 4.0:1 in the capture, so the dim moves off the subtitle: an unavailable card dims its FILL
    /// and its NAME to `TitheOpacity.heavy` (>= 55%) and keeps the subtitle at full ink
    /// (`AppColor.ink`, about 11:1 on the dimmed fill); the available subtitle stays ink62.
    ///
    /// *** NAMED MUTANTS `i2-subtitle` (the unavailable subtitle is ink62 again), `i2-dim-whole`
    /// (the sheet dims the whole card again) and `i2-name-undimmed` (the name keeps full ink): each
    /// dies. ***
    func testUnavailableSettingsCardsGiveTheSubtitleFullInk() throws {
        let controls = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Components/AppControls.swift"))
        let card = try XCTUnwrap(controls.range(of: "struct SilverCard").map {
            String(controls[$0.lowerBound...].prefix(upTo: controls.range(of: "\nstruct ", range: $0.upperBound..<controls.endIndex)?.lowerBound ?? controls.endIndex))
        })
        XCTAssertTrue(card.contains(".foregroundColor(isAvailable ? AppColor.ink62 : AppColor.ink)"))
        XCTAssertTrue(card.contains(".foregroundColor(AppColor.ink.opacity(dim))"), "the name dims (i2-name-undimmed)")
        XCTAssertTrue(card.contains(".background(AppGradient.silverCard.opacity(dim))"), "the fill dims")
        XCTAssertTrue(card.contains("private var dim: Double { isAvailable ? 1 : TitheOpacity.heavy }"))
        XCTAssertEqual(card.components(separatedBy: "opacity(dim)").count - 1, 2, "the fill and the name, nothing else (not the subtitle)")
        let sheet = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Screen6_Redirect.swift"))
        XCTAssertFalse(sheet.contains("TitheOpacity.heavy"), "no whole-card dim in the sheet (i2-dim-whole)")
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

    /// Both doors (the fingerprint fallback and the mapped inspiration rule) run through `validated`.
    ///
    /// *** NAMED MUTANT `rec-cause-offered` (drop `candidate.method != .cause || signals.philanthropyAvailable`): dies. ***
    @MainActor
    func testTheSuggestedRedirectCardNeverProposesPhilanthropyWhileItIsComingSoon() {
        XCTAssertNil(RedirectRecommendationEngine.decide(Self.signals(preferred: .cause, savingsEnabled: true,
                                                                      philanthropyAvailable: false)))
        typealias Response = AuditQuestionBank.UniversalQuestion.Response
        var mapped = Self.signals(preferred: nil, savingsEnabled: true, philanthropyAvailable: false)
        mapped.primaryUseIntent = Response.inspiration
        mapped.emotionalPattern = Response.emptier
        XCTAssertNil(RedirectRecommendationEngine.decide(mapped), "the mapped inspiration rule is the other door")
        mapped.philanthropyAvailable = true
        XCTAssertEqual(RedirectRecommendationEngine.decide(mapped)?.method, .cause)
        XCTAssertEqual(RedirectRecommendationEngine.decide(Self.signals(preferred: .wellbeing, savingsEnabled: true,
                                                                        philanthropyAvailable: false))?.method, .wellbeing)
    }

    /// *** NAMED MUTANT `rec-shell-literal` (the shell passes a literal, or omits the argument and a
    /// literal default creeps in): dies. ***
    func testTheEngineShellFeedsTheLaunchConstant() throws {
        let code = RedesignSourceScan.codeOnly(
            try RedesignSourceScan.sourceFile("Tithe/Services/RedirectRecommendationEngine.swift"))
        XCTAssertTrue(code.contains("philanthropyAvailable: LaunchAvailability.philanthropy"))
    }

    // MARK: - Philanthropy coming soon (register section T addendum 55, 2026-10-01)
    //
    // Her words: "plan Philanthropy coming soon". Delegated (item 5): an in-app launch constant,
    // not a server switch. Philanthropy is DRAWN on every chooser and SELECTABLE on none, and a
    // device that already holds `.cause` fails safe without its stored value being rewritten.

    /// *** NAMED MUTANT `lp-true` (`static let philanthropy = true`): dies. ***
    func testPhilanthropyIsComingSoonAtLaunch() {
        XCTAssertFalse(LaunchAvailability.philanthropy, "addendum 55: Philanthropy is Coming soon at launch")
        XCTAssertTrue(LaunchAvailability.isComingSoon(.cause))
        XCTAssertFalse(LaunchAvailability.isComingSoon(.future))
        XCTAssertFalse(LaunchAvailability.isComingSoon(.wellbeing))
        XCTAssertFalse(LaunchAvailability.isComingSoon(nil), "no method is not a coming-soon method")
        XCTAssertFalse(LaunchAvailability.isComingSoon(.cause, philanthropyAvailable: true),
                       "turning Philanthropy on is this one constant")
    }

    /// One definition, no literal second source, and every consumer reads it.
    ///
    /// *** NAMED MUTANT `lp-second-source` (a second `static let philanthropy`, or a literal Bool
    /// default for `philanthropyAvailable`, anywhere in the app, every directory under `Tithe/`
    /// except `Debug`): dies. The per-consumer read is pinned at the real call sites (see
    /// `availabilityReaders` and `testTheResolverReadsTheLaunchConstantAtItsCallSite`). ***
    func testOneConstantAndTheWholeAppReadsIt() throws {
        let literalDefault = try NSRegularExpression(pattern: #"philanthropyAvailable:\s*Bool\s*=\s*(true|false)"#)
        var definitions = 0
        for directory in Self.appDirectories {
            for path in try RedesignSourceScan.swiftFiles(in: directory) {
                let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile(path))
                definitions += code.components(separatedBy: "static let philanthropy = ").count - 1
                XCTAssertEqual(literalDefault.numberOfMatches(in: code, range: NSRange(code.startIndex..., in: code)), 0,
                               "\(path): a literal default is a second source of truth; default to LaunchAvailability.philanthropy")
            }
        }
        XCTAssertEqual(definitions, 1, "exactly one launch constant")
        let home = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/OnboardingState.swift"))
        XCTAssertTrue(home.contains("static let philanthropy = false"), "it lives beside TitheMethod")
        for reader in Self.availabilityReaders {
            let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile(reader))
            XCTAssertTrue(code.contains("LaunchAvailability."), "\(reader) must read the launch constant")
        }
    }

    /// Fail safe for a device that already holds `.cause`: never preselected, never started on,
    /// never rewritten. A stored Future keeps the savings precedent (it stands).
    ///
    /// *** NAMED MUTANTS `lp-preselect-cause` (`preselection` returns the stored value) and
    /// `lp-guard-inverted` (`storedMethodMayStartAnHour` returns `isComingSoon`): each dies. ***
    func testAStoredCauseIsNeitherPreselectedNorStartable() throws {
        XCTAssertNil(LaunchAvailability.preselection(.cause))
        XCTAssertEqual(LaunchAvailability.preselection(.future), .future, "the savings precedent: a stored Future stands")
        XCTAssertEqual(LaunchAvailability.preselection(.wellbeing), .wellbeing)
        XCTAssertNil(LaunchAvailability.preselection(nil))
        XCTAssertEqual(LaunchAvailability.preselection(.cause, philanthropyAvailable: true), .cause)

        let suite = "KillSwitchPathFilterTests.LaunchAvailability"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        defer { defaults.removePersistentDomain(forName: suite) }
        XCTAssertTrue(LaunchAvailability.storedMethodMayStartAnHour(defaults: defaults), "nothing stored: the engine's own rules decide")
        defaults.set(TitheMethod.cause.rawValue, forKey: AppGroup.Keys.selectedMethod)
        XCTAssertFalse(LaunchAvailability.storedMethodMayStartAnHour(defaults: defaults))
        XCTAssertTrue(LaunchAvailability.storedMethodMayStartAnHour(defaults: defaults, philanthropyAvailable: true))
        defaults.set(TitheMethod.wellbeing.rawValue, forKey: AppGroup.Keys.selectedMethod)
        XCTAssertTrue(LaunchAvailability.storedMethodMayStartAnHour(defaults: defaults))
        defaults.set("not a method", forKey: AppGroup.Keys.selectedMethod)
        XCTAssertTrue(LaunchAvailability.storedMethodMayStartAnHour(defaults: defaults),
                      "an unreadable value is not a coming-soon path; the engine's nil handling applies, unchanged")
    }

    /// The three doors into an hour that have no chooser. Each asks the one guard BEFORE the engine.
    ///
    /// *** NAMED MUTANTS `start-guard-schedule`, `start-guard-watch` (drop either guard) and
    /// `watch-begin-lit` (drop the clause from `canStartRemotely`): each dies. ***
    func testHoursStartedOutsideTheAppCarryNoComingSoonPath() throws {
        let app = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/TitheApp.swift"))
        let guardCall = "guard LaunchAvailability.storedMethodMayStartAnHour() else"
        let schedule = try XCTUnwrap(app.range(of: "scheduleSvc.startScheduledSession = {").map { String(app[$0.upperBound...].prefix(1_200)) })
        let sGuard = try XCTUnwrap(schedule.range(of: guardCall)), sStart = try XCTUnwrap(schedule.range(of: "sessionSvc?.startSession("))
        XCTAssertLessThan(sGuard.lowerBound, sStart.lowerBound, "the schedule door asks before the engine")
        let watch = try XCTUnwrap(app.range(of: "WatchSessionBridge.shared.onStartRequest = {").map { String(app[$0.upperBound...].prefix(2_400)) })
        let wGuard = try XCTUnwrap(watch.range(of: guardCall)), wStart = try XCTUnwrap(watch.range(of: "sessionSvc.startSession(durationMinutes: minutes"))
        XCTAssertLessThan(wGuard.lowerBound, wStart.lowerBound, "the watch door asks before the engine")
        let bridge = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Services/WatchSessionBridge.swift"))
        XCTAssertTrue(bridge.contains("BlockedApps.persistedSelection != nil && LaunchAvailability.storedMethodMayStartAnHour()"),
                      "Begin is not lit for a start the phone will refuse (the audit P0-1 lesson)")
    }

    /// Defense in depth (register section T addendum 55, backstop). The behaviour pin lives in
    /// `CalendarServiceTests.testTheCommitBodyRefusesAStoredComingSoonPathAndStartsNothing` (it owns the
    /// onboarding fixture a real start needs); this is its source-order half.
    ///
    /// *** NAMED MUTANT `backstop-removed` (the guard deleted from `commitAndStartSession`): dies in
    /// both. ***
    func testTheCommitBodyBackstopIsItsFirstStatement() throws {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/SetupFlowView.swift"))
        let signature = "static func commitAndStartSession(sessionService: SessionService) -> Bool {"
        let body = try XCTUnwrap(code.range(of: signature).map { String(code[$0.upperBound...]) })
        let first = body.drop { $0.isWhitespace }
        XCTAssertTrue(first.hasPrefix("guard LaunchAvailability.storedMethodMayStartAnHour() else {"),
                      "the backstop is the first statement of the shared commit body")
        let guardEnd = try XCTUnwrap(body.range(of: "return false\n"))
        let rest = body[guardEnd.upperBound...]
        let read = try XCTUnwrap(rest.range(of: "SessionPreferencesStore()"), "the body's own reads follow the guard")
        XCTAssertLessThan(body.distance(from: body.startIndex, to: guardEnd.lowerBound),
                          body.distance(from: body.startIndex, to: read.lowerBound))
    }

    #if DEBUG
    /// Capture aids for T10. Parsed and scanned only: running `SessionSeed.applyOnboarding` here
    /// would write onboarding, charity and fitness keys into the shared App Group.
    ///
    /// *** NAMED MUTANTS `t9-seed-ignored` (the override line removed) and `t9-flag-unread`
    /// (`opensMethodSwitcher` returns false): each dies. `t9-seed-outside-debug` (the Settings
    /// block unwrapped from `#if DEBUG`) dies on the last row. ***
    func testTheCaptureAidsParseTheirArguments() throws {
        XCTAssertTrue(TabSeed.opensMethodSwitcher(arguments: ["-titheSeedMethodSwitcher"]))
        XCTAssertFalse(TabSeed.opensMethodSwitcher(arguments: []))
        XCTAssertEqual(TabSeed.profileTabIndex, 4)
        let seedSource = try RedesignSourceScan.sourceFile("Tithe/Debug/SessionSeed.swift")
        let seed = RedesignSourceScan.codeOnly(seedSource)
        let apply = try XCTUnwrap(seed.range(of: "state.selectedMethod = method(for: node)").map { String(seed[$0.upperBound...].prefix(400)) })
        XCTAssertTrue(apply.contains(#"arguments.value(after: "-titheSeedMethod").flatMap(OnboardingSeed.method(named:))"#),
                      "S2 can be captured for a member who still holds .cause")
        // Wholly inside `#if DEBUG`: the two seed files are DEBUG-only, and each reader is
        // wrapped. Nothing here has a Release behaviour.
        for path in ["Tithe/Debug/SessionSeed.swift", "Tithe/Debug/TabSeed.swift"] {
            XCTAssertTrue(try RedesignSourceScan.sourceFile(path).hasPrefix("#if DEBUG"), "\(path) is DEBUG-only")
        }
        for path in ["Tithe/TitheApp.swift", "Tithe/Screens/SettingsView.swift"] {
            let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile(path))
            let use = try XCTUnwrap(code.range(of: "TabSeed.opensMethodSwitcher"), "\(path) reads the flag")
            let before = code[..<use.lowerBound]
            let open = try XCTUnwrap(before.range(of: "#if DEBUG", options: .backwards), "\(path): the read sits after a #if DEBUG")
            XCTAssertNil(before[open.upperBound...].range(of: "#endif"), "\(path): the read is inside that #if DEBUG")
            XCTAssertEqual(code.components(separatedBy: "TabSeed.opensMethodSwitcher").count - 1, 1, "\(path): one reader")
        }
    }
    #endif

    /// Drawn is `offeredPaths` (unchanged, savings only); chosen is `selectablePaths`.
    ///
    /// *** NAMED MUTANTS `lp-offered-drops-cause` (`offeredPaths` also filters Philanthropy, so it
    /// is hidden instead of shown) and `lp-selectable-keeps-cause` (`selectablePaths` ignores
    /// `philanthropyAvailable`): each dies. ***
    func testPhilanthropyIsDrawnButNotSelectable() {
        XCTAssertEqual(RedesignPathMapping.offeredPaths(savingsEnabled: true), [.future, .fitness, .philanthropy],
                       "Philanthropy is drawn, in R3 order")
        XCTAssertEqual(RedesignPathMapping.selectablePaths(savingsEnabled: true), [.future, .fitness])
        XCTAssertEqual(RedesignPathMapping.selectablePaths(savingsEnabled: false), [.fitness],
                       "savings dark and Philanthropy coming soon: Fitness alone")
        XCTAssertEqual(RedesignPathMapping.selectablePaths(savingsEnabled: true, philanthropyAvailable: true),
                       [.future, .fitness, .philanthropy])
        XCTAssertTrue(RedesignPathMapping.isComingSoon(.philanthropy))
        XCTAssertFalse(RedesignPathMapping.isComingSoon(.fitness))
        XCTAssertFalse(RedesignPathMapping.isComingSoon(.future))
    }

    /// The one resolver every chooser draws an option through.
    ///
    /// *** NAMED MUTANTS `opt-line-kept` (the coming-soon option keeps its own line), `opt-marked`
    /// (a coming-soon option can be marked current) and `opt-live` (`isAvailable` true): each dies. ***
    func testTheOptionStateTable() {
        typealias O = RedesignPathMapping.OptionState
        XCTAssertEqual(CopyBank.Redesign.Onboarding.pathComingSoon, "Coming soon")   // P-183, FINAL by addendum 65
        XCTAssertEqual(RedesignPathMapping.optionState(.philanthropy, availableLine: "Feeding America", selected: .philanthropy),
                       O(line: "Coming soon", isSelected: false, isAvailable: false))
        XCTAssertEqual(RedesignPathMapping.optionState(.philanthropy, availableLine: "Feeding America", selected: nil),
                       O(line: "Coming soon", isSelected: false, isAvailable: false))
        XCTAssertEqual(RedesignPathMapping.optionState(.fitness, availableLine: "8,000 steps", selected: .fitness),
                       O(line: "8,000 steps", isSelected: true, isAvailable: true))
        XCTAssertEqual(RedesignPathMapping.optionState(.future, availableLine: "Chase Savings", selected: .fitness),
                       O(line: "Chase Savings", isSelected: false, isAvailable: true))
        XCTAssertEqual(RedesignPathMapping.optionState(.philanthropy, availableLine: "Feeding America", selected: .philanthropy,
                                                       philanthropyAvailable: true),
                       O(line: "Feeding America", isSelected: true, isAvailable: true))
    }

    /// The resolver's own call sites read the launch constant: the defaulted parameters carry
    /// `LaunchAvailability.philanthropy` (never a literal), and `isComingSoon` delegates to
    /// `LaunchAvailability.isComingSoon` rather than restating the rule.
    ///
    /// *** NAMED MUTANT `lp-restated` (`isComingSoon` becomes `path == .philanthropy &&
    /// !philanthropyAvailable`, so the rule lives in two places): dies. (`lp-unread` as first
    /// drafted, dropping the read, cannot die on a bare `contains`, because every defaulted
    /// parameter carries the token; this pins the delegation itself.) ***
    func testTheResolverReadsTheLaunchConstantAtItsCallSite() throws {
        let code = RedesignSourceScan.codeOnly(
            try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/Integration/RedesignPathMapping.swift"))
        XCTAssertEqual(code.components(separatedBy: "philanthropyAvailable: Bool = LaunchAvailability.philanthropy").count - 1, 3,
                       "selectablePaths, isComingSoon and optionState each default to the launch constant")
        XCTAssertTrue(code.contains("LaunchAvailability.isComingSoon(method(for: path), philanthropyAvailable: philanthropyAvailable)"),
                      "the coming-soon rule is LaunchAvailability's; the path mapping only translates")
    }

    // MARK: - Fixtures

    /// Every app Swift directory (`swiftFiles(in:)` is not recursive): all of `Tithe/` except
    /// `Tithe/Debug`, so a second source in `Components`, `Auth`, `Community`, `Habits`, `Paywall`
    /// or `Quiz` is caught too.
    private static let appDirectories = [
        "Tithe", "Tithe/Components", "Tithe/Components/Redesign", "Tithe/Design", "Tithe/Models",
        "Tithe/Screens", "Tithe/Screens/Auth", "Tithe/Screens/Community", "Tithe/Screens/Habits",
        "Tithe/Screens/Home", "Tithe/Screens/Paywall", "Tithe/Screens/Quiz", "Tithe/Screens/Redesign",
        "Tithe/Screens/Redesign/Integration", "Tithe/Screens/Schedules", "Tithe/Services",
        "Tithe/Utilities", "Tithe/Views",
    ]

    /// Every consumer of the launch constant. Each later task appends its file in its own commit;
    /// T10 checks the final list is exactly these nine.
    /// DATED 2026-10-02 (register section T addendum 55, backstop and final fix round): nine now.
    /// The shared commit body in `SetupFlowView` reads the same guard, and `ForkScreen` reads the
    /// constant for `canContinue` (a resumed `.cause` seed commits nothing).
    private static let availabilityReaders: [String] = [
        "Tithe/Screens/Redesign/Integration/RedesignPathMapping.swift",   // T2
        "Tithe/Screens/Screen6_Redirect.swift",   // T5
        "Tithe/Services/RedirectRecommendationEngine.swift",   // T6
        "Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift",   // T7
        "Tithe/TitheApp.swift",   // T8
        "Tithe/Services/CalendarService.swift",   // T8
        "Tithe/Services/WatchSessionBridge.swift",   // T8
        "Tithe/Screens/SetupFlowView.swift",   // backstop, 2026-10-02
        "Tithe/Screens/Redesign/ForkScreen.swift",   // canContinue, final fix round 2026-10-02
    ]

    private static let filteredForEach =
        "ForEach(RedesignPathMapping.offeredPaths(savingsEnabled: launchConfig.savingsEnabled), id: \\.self)"

    private static let observation =
        "@ObservedObject private var launchConfig = LaunchConfigService.shared"

    /// A `Signals` that yields exactly one recommendation through the fingerprint fallback:
    /// every method configured, none currently selected, no audit answers.
    ///
    /// DATED 2026-10-01 (register section T addendum 55): `philanthropyAvailable` defaults to true
    /// HERE (a test fixture, outside the app scan), so every existing test keeps reading "while
    /// Philanthropy is live"; the coming-soon tests pass false.
    private static func signals(preferred: TitheMethod?, savingsEnabled: Bool,
                                philanthropyAvailable: Bool = true) -> RedirectRecommendationEngine.Signals {
        RedirectRecommendationEngine.Signals(
            primaryUseIntent: nil,
            emotionalPattern: nil,
            valuesDelta: nil,
            preferredRedirect: preferred,
            currentMethod: nil,
            configuredMethods: Set(TitheMethod.allCases),
            calendarEventTitle: nil,
            hourOfDay: 9,
            savingsEnabled: savingsEnabled,
            philanthropyAvailable: philanthropyAvailable
        )
    }

    // MARK: P-185 (FINAL, addendum 65): the watch says why Begin is dimmed

    /// *** NAMED MUTANT `p185-order` (coming soon checked first): no selection + coming soon names
    /// the path. Dies. ***
    func testP185_thePhoneNamesWhyBeginIsDimmed() {
        XCTAssertEqual(WatchSessionBridge.beginBlockedReason(hasSelection: false, mayStart: false), "appsNotSetUp")
        XCTAssertEqual(WatchSessionBridge.beginBlockedReason(hasSelection: false, mayStart: true), "appsNotSetUp")
        XCTAssertEqual(WatchSessionBridge.beginBlockedReason(hasSelection: true, mayStart: false), "pathComingSoon")
        XCTAssertNil(WatchSessionBridge.beginBlockedReason(hasSelection: true, mayStart: true))
    }

    /// *** NAMED MUTANTS `p185-unpushed` (the key left out of the context) and `p185-caption-fixed`
    /// (the caption keeps `appsNotSetUpLine`): each dies. ***
    func testP185_theWatchDrawsTheReasonsLine() throws {
        let phone = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Services/WatchSessionBridge.swift"))
        XCTAssertTrue(phone.contains("if let reason = currentBeginBlockedReason { context[\"beginBlockedReason\"] = reason }"))
        let watch = try RedesignSourceScan.sourceFile("TitheWatch/TitheWatchApp.swift")
        XCTAssertTrue(watch.contains("\"Philanthropy opens soon. Choose another path on the phone.\""))
        XCTAssertTrue(watch.contains("context[\"beginBlockedReason\"] as? String"))
        XCTAssertTrue(watch.contains("Text(dimmedLine)"))
        XCTAssertTrue(watch.contains(".accessibilityHint(bridge.canStartRemotely ? \"\" : dimmedLine)"))
        XCTAssertFalse(watch.contains("Text(appsNotSetUpLine)"))
        // T4: the line wraps rather than being cut to one line. *** NAMED MUTANT `p185-truncated`
        // (the fixedSize line removed): dies. ***
        let caption = try XCTUnwrap(watch.range(of: "Text(dimmedLine)"))
        XCTAssertTrue(watch[caption.upperBound...].prefix(500).contains(".fixedSize(horizontal: false, vertical: true)"))
    }
}
