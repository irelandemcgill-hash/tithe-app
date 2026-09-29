import XCTest
@testable import Tithe

// MARK: - RedesignObligationFlowPinTests
//
// Obligation plan Task 0 (must-fix 18, walk W2). The in-shell nodes' bottom controls sat under
// the shipped tab bar on the live route (`obPending`'s Done pill hidden behind it, the Day-7
// alert card's last row cut) because each screen's outer `.ignoresSafeArea()` ignores the bottom
// too, which is right on the fixture route (full 874pt frame) and wrong inside the tab shell.
// This pin holds the fix: a `respectsBottomInset` flag on each in-shell node, defaulted `false`
// so the fixture route is byte-identical, and `RedesignHomeFlow` passing `!showsTabBar` at every
// construction site.
final class RedesignObligationFlowPinTests: XCTestCase {
    func test_everyInShellNodeConditionsItsSafeAreaOnTheShippedBar() throws {
        for path in ["Tithe/Screens/Redesign/ObPendingScreen.swift", "Tithe/Screens/Redesign/HomeScreen.swift",
                     "Tithe/Screens/Redesign/HomeCommitFlowScreens.swift", "Tithe/Screens/Redesign/HomeIdleScreen.swift",
                     "Tithe/Components/Redesign/TitheGroundScreen.swift"] {
            let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile(path))
            XCTAssertTrue(code.contains("var respectsBottomInset: Bool = false"), "\(path) declares the inset flag")
            XCTAssertTrue(code.contains("respectsBottomInset ? [.top, .horizontal] : .all"), "\(path) conditions its outer ignoresSafeArea")
        }
        // Fix round 1 (F2): `ObLapsedScreen` has no outer `.ignoresSafeArea()` of its own — it
        // passes its flag straight through to `TitheGroundScreen`'s, which is what the loop above
        // actually conditions.
        let obligationScreens = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/ObligationScreens.swift"))
        XCTAssertTrue(obligationScreens.contains("var respectsBottomInset: Bool = false"), "ObligationScreens.swift declares the inset flag on ObLapsedScreen")
        XCTAssertTrue(obligationScreens.contains("respectsBottomInset: respectsBottomInset"), "ObLapsedScreen passes the flag through to TitheGroundScreen")

        let flow = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/Integration/RedesignHomeFlow.swift"))
        // Task 2 (controller ruling R-c) adds the sixth site: the lapsed variant's `ObLapsedScreen`.
        XCTAssertEqual(flow.components(separatedBy: "respectsBottomInset: !showsTabBar").count - 1, 6,
                       "the flow passes the inset at its six construction sites (standard, idle, soon, reclaimed, pending, lapsed)")
    }

    // Fix round 1 (must-fix 18, controller ruling 2026-09-13): `RedesignHomeScreen`'s content
    // column is a fixed `VStack` with no scroll (`HomeScreen.swift:88-125`), clipped to
    // `Metrics.contentRegionHeight`. On the live route this makes the Day-7 `standingCard`'s
    // third row (`HomeScreen.swift`'s `standingCard`, the "Keep it open, or settle it another
    // way" chevron row) permanently unreachable once the bottom inset is respected. The column
    // must scroll on the live route so that row is reachable.
    //
    // Plan 6 final-review fix (2026-09-13): the check above only proved a `ScrollView` existed
    // ANYWHERE in the file — it never failed even when the fixed `Metrics.contentRegionHeight`
    // frame + `.clipped()` were applied UNCONDITIONALLY on both routes (the `if let conditionRange`
    // was skipped entirely whenever no `if respectsBottomInset` preceded the ScrollView literal,
    // which was exactly the bug this pin was meant to catch). Replaced with a real assertion that
    // the frame is actually conditioned: the live arm gets an unbounded top-aligned frame with NO
    // clip (the enclosing ZStack's own `.ignoresSafeArea(edges: respectsBottomInset ? [.top,
    // .horizontal] : .all)` already bounds it), the fixture arm keeps the fixed frame and the hard
    // clip unchanged.
    func test_theStandardHomeColumnScrollsOnTheLiveRoute() throws {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/HomeScreen.swift"))
        XCTAssertTrue(code.contains("ScrollView(.vertical, showsIndicators: false)"),
                      "HomeScreen.swift wraps its content column in a non-indicator vertical ScrollView")
        XCTAssertTrue(code.contains("private var scrollColumn: some View"),
                      "the column is a single shared property so the two branches below cannot diverge in content, only in frame")
        XCTAssertTrue(code.contains(".scrollBounceBehavior(.basedOnSize)"),
                      "the column carries the house no-bounce-when-it-fits idiom (TitheAccessibilitySizeFallback.swift's own call)")

        guard let ifRange = code.range(of: "if respectsBottomInset {") else {
            return XCTFail("body branches the content column's frame on respectsBottomInset")
        }
        guard let elseRange = code.range(of: "} else {", range: ifRange.upperBound..<code.endIndex) else {
            return XCTFail("the respectsBottomInset branch has an else arm")
        }
        guard let closeRange = code.range(of: "\n            }\n", range: elseRange.upperBound..<code.endIndex) else {
            return XCTFail("the else arm is closed")
        }
        let liveArm = code[ifRange.upperBound..<elseRange.lowerBound]
        let fixtureArm = code[elseRange.upperBound..<closeRange.lowerBound]

        XCTAssertTrue(liveArm.contains(".frame(maxHeight: .infinity, alignment: .top)"),
                      "the live route gets an unbounded top-aligned frame — the safe-area-respecting parent already bounds it, not a device-specific figure")
        XCTAssertFalse(liveArm.contains(".clipped()"),
                       "the live route must not hard-clip to the fixture's fixed 788pt figure (wrong on any other device height)")

        XCTAssertTrue(fixtureArm.contains(".frame(height: Metrics.contentRegionHeight, alignment: .top)"),
                      "the fixture route keeps its existing fixed frame")
        XCTAssertTrue(fixtureArm.contains(".clipped()"),
                      "the fixture route keeps its existing hard clip (the markup's own overflow:hidden region)")
    }

    // MARK: - Task 2: the seams, the seeds, the captures
    //
    // Controller ruling R-a: the diff-scope pin is a source SCAN, not a `git` subprocess (a
    // simulator test bundle cannot spawn one) — the money-path files are checked by the
    // controller with `git diff` at review instead of by a test here. This file keeps only the
    // pass-through pin, extended with plan 5's full banned list over all three new flow files.

    func test_theClaimAndTheAttestMakeExactlyTheShippedCalls() throws {
        let fulfillCode = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/Integration/RedesignFulfillFlow.swift"))
        XCTAssertEqual(fulfillCode.components(separatedBy: "settlementService.settle(record:").count - 1, 1)
        XCTAssertEqual(fulfillCode.components(separatedBy: "settlementService.attestWithLiveCapability(record:").count - 1, 1)

        let banned = ["Dwolla", "Plaid", "StoreKit", "DonationService", "consequenceService.trigger",
                      "triggerSavings", "triggerCharity", "ObligationPolicy.claim", "ObligationPolicy.attest", "consequenceStore"]
        for path in ["Tithe/Screens/Redesign/Integration/RedesignFulfillFlow.swift",
                     "Tithe/Screens/Redesign/Integration/RedesignLedgerFlow.swift",
                     "Tithe/Screens/Redesign/Integration/RedesignDebtSettleFlow.swift"] {
            let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile(path))
            for token in banned {
                XCTAssertFalse(code.contains(token), "\(path): the flow reaches the rail only through the two shipped entry points (\(token))")
            }
        }
    }

    // Plan 6 final-review fix, item 3 (G6/O5's working state). Before this fix VoiceOver read
    // "I've made the transfer" verbatim while `RedesignFulfillFlow` awaited the shipped `settle`/
    // `attestWithLiveCapability` call — a member using VoiceOver had no signal a transfer check
    // was in flight, where the shipped `FulfillSheet` already speaks
    // "Checking for your transfer" (`Tithe/Screens/LedgerView.swift:740`) for the identical wait.
    func test_theFulfillWorkingStateCarriesTheShippedVoiceOverLabel() throws {
        let screenCode = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/ObligationScreens.swift"))
        XCTAssertTrue(screenCode.contains("var workingLabel: String? = nil"),
                      "FulfillScreen declares the working-state VoiceOver override, defaulted nil so the fixture route is unchanged")
        // 2026-09-20 DATED CORRECTION (pre-release fixes Task 4, hunt #20): the asserted
        // expression gained the `ctaOverride` rung. The pin's rule is unchanged — the label falls
        // back to the SIGHTED CTA copy — but the sighted copy is now `ctaOverride ?? Copy.cta`,
        // because a `.cause` record draws "Give now" on that pill. Asserting the old two-rung
        // expression would have held VoiceOver to the transfer words on a gift screen.
        XCTAssertTrue(screenCode.contains(".accessibilityLabel(workingLabel ?? ctaOverride ?? Copy.cta)"),
                      "the primary pill's accessibility label falls back to the sighted CTA copy when not working")

        let flowCode = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/Integration/RedesignFulfillFlow.swift"))
        XCTAssertTrue(flowCode.contains("workingLabel: working ? \"Checking for your transfer\" : nil"),
                      "the flow passes the shipped FulfillSheet's own working string, not new copy")
    }

    func test_theDebtSettleFlowWritesNothingOnEitherChoice() throws {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/Integration/RedesignDebtSettleFlow.swift"))
        for banned in ["FitnessDebtManager.closeDebt", "FitnessDebtManager.clearDebt", "chooseFitnessCharity", "DonationService"] {
            XCTAssertFalse(code.contains(banned), "FD-6 is a staged proposal, not a lane change (\(banned))")
        }
    }

    func test_theLapsedVariantSelectsTheLapsedNodeAndNothingElseChanges() {
        XCTAssertTrue(RedesignHomeFlow.showsLapsedNode(state: .actionOutstanding, isLapsed: true))
        XCTAssertFalse(RedesignHomeFlow.showsLapsedNode(state: .actionOutstanding, isLapsed: false))
        XCTAssertFalse(RedesignHomeFlow.showsLapsedNode(state: .transferPending, isLapsed: true))
    }

    func test_theLedgerFlowKeepsTheShippedViewOnlyWhenUnreadable() {
        XCTAssertTrue(RedesignLedgerFlow.showsShippedView(isUnreadable: true, rowCount: 0))
        XCTAssertFalse(RedesignLedgerFlow.showsShippedView(isUnreadable: false, rowCount: 0))
        XCTAssertFalse(RedesignLedgerFlow.showsShippedView(isUnreadable: false, rowCount: 5))
    }

    // Plan 6 final-review fix, item 6 (ruling O6's case). Before this fix the store was read in
    // `.onAppear`, so the first frame was always an empty `LedgerScreen` — indistinguishable from
    // a genuinely empty ledger even when the blob was in fact unreadable (the Do-Not #9 merge).
    // Reading once in `init` removes that empty first frame; `destinationName`/`charityName` move
    // to explicit parameters since `onboardingState` is not reachable from `init`.
    func test_theLedgerFlowReadsItsStoreOnceInInitNotOnAppear() throws {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/Integration/RedesignLedgerFlow.swift"))
        XCTAssertTrue(code.contains("init(destinationName: String, charityName: String?)"),
                      "the store read moves into init, taking the onboardingState-derived values as parameters")
        XCTAssertFalse(code.contains(".onAppear"),
                       "the first frame must already know rows/unreadable — no more onAppear-driven empty flash")

        let homeCode = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Home/HomeView.swift"))
        XCTAssertEqual(homeCode.components(separatedBy: "RedesignLedgerFlow(").count - 1, 2,
                       "both ledger destinations pass the resolved destinationName/charityName")
        XCTAssertEqual(homeCode.components(separatedBy: "destinationName: OnboardingStore().loadDestinationName() ?? onboardingState.destinationType.label").count - 1, 2)
        XCTAssertEqual(homeCode.components(separatedBy: "charityName: onboardingState.selectedCharity?.name").count - 1, 2)
    }

    func test_everySeedNodeResolves() {
        for n in ["fulfillLinked", "fulfillNotLinked", "ledger", "obDebtSettle", "obLapsed"] {
            XCTAssertEqual(ObligationSeed.node(arguments: ["-titheSeedObligation", n]), n)
        }
        XCTAssertNil(ObligationSeed.node(arguments: ["-titheSeedObligation", "nope"]))
    }

    /// Fix round 1 (F4). *** NAMED MUTANT — inverting the predicate dies here. ***
    func test_forcesAttestVisibleIsTrueOnlyForTheTwoFulfillNodes() {
        for n in ["fulfillLinked", "fulfillNotLinked"] {
            XCTAssertTrue(ObligationSeed.forcesAttestVisible(arguments: ["-titheSeedObligation", n]))
        }
        for n in ["ledger", "obDebtSettle", "obLapsed"] {
            XCTAssertFalse(ObligationSeed.forcesAttestVisible(arguments: ["-titheSeedObligation", n]))
        }
        XCTAssertFalse(ObligationSeed.forcesAttestVisible(arguments: []))
    }

    /// Fix round 2, F5b. A source scan, not a behavioral test — `ObligationSeed.apply` has no
    /// pure entry point to call without an `OnboardingState` and a live `ConsequenceStore`, so
    /// this pins the TEXT ORDER instead: both roles are cleared before the first `save(`, so a
    /// seeded launch can never save an account on top of a leftover one from an earlier seeding.
    func test_theSeedClearsBothKeychainRolesBeforeSavingAnyAccount() throws {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Debug/ObligationSeed.swift"))
        guard let clearSource = code.range(of: "clear(role: .source)"),
              let clearDestination = code.range(of: "clear(role: .destination)"),
              let firstSave = code.range(of: "save(")
        else {
            XCTFail("expected clear(role: .source), clear(role: .destination) and a save( call in ObligationSeed.swift")
            return
        }
        XCTAssertLessThan(clearSource.lowerBound, firstSave.lowerBound, "clears .source before the first save(")
        XCTAssertLessThan(clearDestination.lowerBound, firstSave.lowerBound, "clears .destination before the first save(")
    }

    // MARK: - Plan 7 Task 0 (must-fix 23 sibling work): the shared push chrome, the in-shell tab surface

    /// The three plan 6 push flows each hand-rolled the same two `.toolbar(.hidden, …)` lines.
    /// `.titheRedesignPush()` (`RedesignPushChrome.swift`) is the one shared modifier; this pins
    /// that all three now call it, and that none still hand-rolls the tab-bar line it replaces.
    func test_theThreePushesShareOneChromeModifier() throws {
        for file in ["RedesignFulfillFlow", "RedesignLedgerFlow", "RedesignDebtSettleFlow"] {
            let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/Integration/\(file).swift"))
            XCTAssertTrue(code.contains(".titheRedesignPush()"), "\(file) uses the shared push chrome")
            XCTAssertFalse(code.contains(".toolbar(.hidden, for: .tabBar)"), "\(file) no longer hand-rolls the chrome")
        }
    }

    /// D1 (2026-09-29): the shell draws its own tab bar, so `titheRedesignPush()` must take THAT bar
    /// away for the life of the push (the native bar it used to hide is hidden by the shell anyway).
    /// Mutation-verified: dropping `.titheHidesShellTabBar()` from `titheRedesignPush()` dies here.
    func test_theSharedPushChromeHidesTheShellsDrawnTabBar() throws {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Components/Redesign/RedesignPushChrome.swift"))
        guard let start = code.range(of: "func titheRedesignPush() -> some View {") else {
            return XCTFail("could not locate titheRedesignPush()")
        }
        let body = code[start.upperBound...].prefix(200)
        XCTAssertTrue(body.contains(".titheHidesShellTabBar()"), "the push no longer hides the shell's drawn tab bar")
        XCTAssertTrue(body.contains(".toolbar(.hidden, for: .navigationBar)"), "the push no longer hides the system nav bar")
    }

    /// `TitheTabSurface` gains the same `showsTabBar`/`respectsBottomInset` shape plan 6 Task 0
    /// gave the Home screens, so the Phase-8 tab nodes can render inside the shipped tab shell.
    func test_theTabSurfaceConditionsItsBarAndItsSafeAreaForTheShell() throws {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Components/Redesign/TabSurfaceBlocks.swift"))
        XCTAssertTrue(code.contains("var showsTabBar: Bool = true"))
        XCTAssertTrue(code.contains("var respectsBottomInset: Bool = false"))
        XCTAssertTrue(code.contains("if showsTabBar {"))
        XCTAssertTrue(code.contains("respectsBottomInset ? [.top, .horizontal] : .all"))
    }

    // MARK: - Pre-release fixes Task 4 (hunt #18)

    /// Hunt #18 (2026-09-20). With no charity chosen, `SettlementService.settle` returns
    /// `.failed("Could not open donation flow")` (`:358-370`) and Home renders
    /// `CopyBank.Obligation.checkFailedNotice` — "Couldn't check just now.", where nothing was
    /// checked and there is no route to the picker. The guard moves BEFORE the rail, in the UI,
    /// so no money-path file changes: the picker that already exists
    /// (`SettingsView.swift:1005-1006`) is presented instead.
    /// *** NAMED MUTANT (gift-with-no-cause-reaches-the-rail) — remove the guard: dies here. ***
    func test_aGiftWithNoCauseChosenOpensThePickerInsteadOfTheRail() throws {
        XCTAssertTrue(RedesignFulfillFlow.needsCauseBeforeGiving(method: .cause, hasSelectedCharity: false))
        XCTAssertFalse(RedesignFulfillFlow.needsCauseBeforeGiving(method: .cause, hasSelectedCharity: true))
        XCTAssertFalse(RedesignFulfillFlow.needsCauseBeforeGiving(method: .future, hasSelectedCharity: false))
        XCTAssertFalse(RedesignFulfillFlow.needsCauseBeforeGiving(method: .wellbeing, hasSelectedCharity: false))
        let flow = try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/Integration/RedesignFulfillFlow.swift")
        XCTAssertTrue(flow.contains("Screen9C_CharityPicker(settingsMode: true)"),
                      "the route is the picker that already ships")
        // The guard runs BEFORE the rail call, or it is not a guard: `claim()`'s first statement
        // after its own working latch is the predicate, and `settlementService.settle` follows it.
        let code = RedesignSourceScan.codeOnly(flow)
        guard let guardIndex = code.range(of: "Self.needsCauseBeforeGiving(")?.lowerBound,
              let railIndex = code.range(of: "settlementService.settle(record:")?.lowerBound else {
            return XCTFail("claim() carries both the guard and the one shipped rail call")
        }
        XCTAssertLessThan(guardIndex, railIndex, "the picker is reached before the rail, never after it")
    }
}
