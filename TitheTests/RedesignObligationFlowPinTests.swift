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
        // Step 2, Task 8 (DATED CORRECTION, 2026-09-29): `ObLapsedScreen` (fix round 1, F2's
        // sixth site) is retired; H2b is the standard screen's card, which the loop above covers.
        let flow = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/Integration/RedesignHomeFlow.swift"))
        XCTAssertEqual(flow.components(separatedBy: "respectsBottomInset: !showsTabBar").count - 1, 5,
                       "the flow passes the inset at its five construction sites (standard, idle, soon, reclaimed, pending)")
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

    /// Step 3, Task 15 (Q20, Q22). A Future sheet with nothing linked opens the onboarding link flow
    /// (the same `RedesignLinkFlow` over the live bridge, closing instead of advancing) before any
    /// claim; the check in flight is drawn (P-144), not only spoken.
    ///
    /// *** NAMED MUTANT `b4-no-link`: `opensLink` answers false; dies. ***
    /// *** NAMED MUTANT `b4-silent-check`: the P-144 line not drawn while working; dies. ***
    func test_theNotLinkedSheetLinksFirstAndTheCheckIsDrawn() throws {
        XCTAssertTrue(RedesignFulfillFlow.opensLink(method: .future, linkState: .notLinked))
        XCTAssertFalse(RedesignFulfillFlow.opensLink(method: .future, linkState: .linked))
        XCTAssertFalse(RedesignFulfillFlow.opensLink(method: .cause, linkState: .notLinked))
        XCTAssertEqual(FulfillScreen.Copy.linkCTA, "Link the account")                              // P-141
        XCTAssertEqual(FulfillScreen.Copy.giftFootnote, "The gift opens on Every.org. Tithe never touches it.")  // P-142
        XCTAssertEqual(FulfillScreen.Copy.toKey, "To")                                               // P-143
        XCTAssertEqual(FulfillScreen.Copy.checkingLine, "Checking for your transfer")                // P-144
        let flow = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/Integration/RedesignFulfillFlow.swift"))
        let claim = try XCTUnwrap(flow.range(of: "private func claim() {"))
        let link = try XCTUnwrap(flow.range(of: "isPresentingLink = true", range: claim.upperBound..<flow.endIndex))
        let settle = try XCTUnwrap(flow.range(of: "settlementService.settle(record:", range: claim.upperBound..<flow.endIndex))
        XCTAssertLessThan(link.lowerBound, settle.lowerBound, "the link opens before any claim")
        XCTAssertTrue(flow.contains("B4LinkSheet(bankService: bankService, state: onboardingState) { isPresentingLink = false }"))
        XCTAssertTrue(flow.contains("liveBridge: bridge,"), "the live bridge onboarding uses, unchanged")
        XCTAssertTrue(flow.contains("onComplete: close,"))
        let screen = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/ObligationScreens.swift"))
        XCTAssertTrue(screen.contains("if working {\n                Text(Copy.checkingLine)"))
        XCTAssertTrue(screen.contains("Text(footnoteOverride ?? Copy.footnote)"))
    }

    /// B4 review (Important): after the link sheet closes, B4 reads the stored names again, so a
    /// just-linked destination is named in the headline and the From row.
    ///
    /// *** NAMED MUTANTS `b4-stale-names` (drop the `onDismiss` reload) and `b4-reload-noop`
    /// (`reload` keeps the old names); each dies. ***
    func test_theSheetReadsTheNamesAgainAfterTheLinkSheetCloses() throws {
        let before = RedesignFulfillFlow.StoredNames(linkedDestinationLabel: nil, memberDestinationName: nil, sourceLabel: nil)
        let after = RedesignFulfillFlow.StoredNames(linkedDestinationLabel: "Chase Savings", memberDestinationName: nil,
                                                    sourceLabel: "Chase Checking")
        let holder = RedesignFulfillFlow.StoredNamesHolder(names: before)
        holder.reload { after }
        XCTAssertEqual(holder.names, after)
        let flow = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/Integration/RedesignFulfillFlow.swift"))
        XCTAssertTrue(flow.contains(".sheet(isPresented: $isPresentingLink, onDismiss: { storedNames.reload() })"))
    }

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

    /// REWRITTEN 2026-09-30 (step 3, Task 16): the unreadable ledger draws B7's own unreadable
    /// arm (P-146, "Try again"), not the shipped `LedgerView`; the rule that it is the store's
    /// verdict, never "no rows", stands.
    func test_theLedgerFlowKeepsTheShippedViewOnlyWhenUnreadable() throws {
        XCTAssertTrue(RedesignLedgerFlow.drawsUnreadable(isUnreadable: true, rowCount: 0))
        XCTAssertFalse(RedesignLedgerFlow.drawsUnreadable(isUnreadable: false, rowCount: 0))
        XCTAssertFalse(RedesignLedgerFlow.drawsUnreadable(isUnreadable: false, rowCount: 5))
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/Integration/RedesignLedgerFlow.swift"))
        XCTAssertFalse(code.contains("LedgerView()"), "no fall-through to the shipped ledger")
        XCTAssertTrue(code.contains("tryAgainAction: { ledger.reload() }"), "Try again re-reads the store once")
        // B4 review (2026-09-30): the view USES the pinned predicate, so its mutant tests the view.
        XCTAssertTrue(code.contains("state: Self.drawsUnreadable(isUnreadable: ledger.isUnreadable, rowCount: rows.count) ? .unreadable : .rows"))
        XCTAssertEqual(LedgerScreen.Copy.unreadableLine, "We can't read your record right now. Nothing is lost. It just can't be shown yet.")  // P-146
        XCTAssertEqual(LedgerScreen.Copy.emptyLine, "Your Tithes will appear here.")   // P-145
    }

    // Plan 6 final-review fix, item 6 (ruling O6's case). Before this fix the store was read in
    // `.onAppear`, so the first frame was always an empty `LedgerScreen` — indistinguishable from
    // a genuinely empty ledger even when the blob was in fact unreadable (the Do-Not #9 merge).
    // Reading once in `init` removes that empty first frame; `destinationName`/`charityName` move
    // to explicit parameters since `onboardingState` is not reachable from `init`.
    /// DATED CORRECTION 2026-09-30 (step 3, Task 16): the read moved from `init` into a
    /// `@StateObject` model created with the flow (still before the first frame, still never in
    /// `.onAppear`), which also holds the stored names; destinations come from the resolver, so
    /// Home and Settings mount the flow bare. One ledger: Settings opens it too.
    func test_theLedgerFlowReadsItsStoreOnceInInitNotOnAppear() throws {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/Integration/RedesignLedgerFlow.swift"))
        XCTAssertTrue(code.contains("@StateObject private var ledger = LedgerModel()"))
        XCTAssertTrue(code.contains("init(names: RedesignFulfillFlow.StoredNames = .read()) {\n            self.names = names\n            reload()"),
                      "the store and the names are read once, when the model is created")
        XCTAssertFalse(code.contains(".onAppear"),
                       "the first frame must already know rows/unreadable — no more onAppear-driven empty flash")
        XCTAssertTrue(code.contains("DestinationNaming.destination(method: method"))
        let homeCode = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Home/HomeView.swift"))
        XCTAssertEqual(homeCode.components(separatedBy: "RedesignLedgerFlow()").count - 1, 2)
        let settings = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/SettingsView.swift"))
        XCTAssertTrue(settings.contains("NavigationLink(destination: RedesignLedgerFlow())"), "one ledger")
        XCTAssertFalse(settings.contains("LedgerView()"))
    }

    func test_everySeedNodeResolves() {
        for n in ["fulfillLinked", "fulfillNotLinked", "fulfillLapsed", "ledger", "obDebtSettle", "obLapsed"] {
            XCTAssertEqual(ObligationSeed.node(arguments: ["-titheSeedObligation", n]), n)
        }
        XCTAssertNil(ObligationSeed.node(arguments: ["-titheSeedObligation", "nope"]))
    }

    /// Fix round 1 (F4). *** NAMED MUTANT — inverting the predicate dies here. ***
    func test_forcesAttestVisibleIsTrueOnlyForTheTwoFulfillNodes() {
        for n in ["fulfillLinked", "fulfillNotLinked"] {
            XCTAssertTrue(ObligationSeed.forcesAttestVisible(arguments: ["-titheSeedObligation", n]))
        }
        // Step 2, Task 8b: `fulfillLapsed` draws "Confirm on my word" by the LIVE rule.
        for n in ["ledger", "obDebtSettle", "obLapsed", "fulfillLapsed"] {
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
    ///
    /// Step 2, Task 8b (DATED CORRECTION, 2026-09-29): `RedesignFulfillFlow` is B4's SHEET now, not
    /// a push, so it is the one of the three that must NOT apply the push chrome (a sheet covers
    /// the bar by itself; hiding the shell's bar under it would move Home behind the sheet).
    func test_theThreePushesShareOneChromeModifier() throws {
        for file in ["RedesignLedgerFlow", "RedesignDebtSettleFlow"] {
            let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/Integration/\(file).swift"))
            XCTAssertTrue(code.contains(".titheRedesignPush()"), "\(file) uses the shared push chrome")
            XCTAssertFalse(code.contains(".toolbar(.hidden, for: .tabBar)"), "\(file) no longer hand-rolls the chrome")
        }
        let fulfill = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/Integration/RedesignFulfillFlow.swift"))
        XCTAssertFalse(fulfill.contains(".titheRedesignPush()"), "B4 is a sheet: no push chrome")
        XCTAssertFalse(fulfill.contains(".toolbar(.hidden"), "B4 is a sheet: no hand-rolled chrome either")
    }

    // MARK: - Step 2, Task 8b: B4 opens as a sheet, only from the card (rulings 2026-09-29)

    private static func homeViewCode() throws -> String {
        RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Home/HomeView.swift"))
    }

    /// Her B4 ruling: "Large detent only. Espresso surface #2E1F13 with a 28pt top radius,
    /// matching G2e." Presented with `.sheet`, inside the same `#if REDESIGN_ENABLED` site the
    /// push used, and the push is gone.
    ///
    /// *** NAMED MUTANTS: `8b-medium` (`[.large]` -> `[.medium, .large]`) dies; `8b-ground`
    /// (`TitheDark.tile` -> `TitheDark.ground`) dies; `8b-radius` (`sheetTopRadius` 28 -> 22) dies;
    /// `8b-push-back` (the `.navigationDestination` restored) dies. ***
    func test_b4OpensAsALargeEspressoSheetWithTheG2eRadius() throws {
        let code = try Self.homeViewCode()
        XCTAssertFalse(code.contains(".navigationDestination(isPresented: $isPresentingFulfill)"), "B4 is no longer a push")
        guard let sheet = code.range(of: ".sheet(isPresented: $isPresentingFulfill) {") else {
            return XCTFail("B4 is not presented as a sheet")
        }
        let body = String(code[sheet.upperBound...].prefix(600))
        // Fix round 1 (ruling A): results go through `applySheetResult`, which forwards all but a
        // failed check to the unchanged `applyObligationResult`.
        XCTAssertTrue(body.contains("RedesignFulfillFlow(record: fulfillRecord, onResult: applySheetResult)"),
                      "the sheet holds the flow, and its results go through applySheetResult")
        XCTAssertTrue(body.contains(".presentationDetents([.large])"), "large detent only")
        XCTAssertTrue(body.contains(".presentationBackground(TitheDark.tile)"), "the espresso surface")
        XCTAssertTrue(body.contains(".presentationCornerRadius(TitheDark.sheetTopRadius)"))
        XCTAssertEqual(TitheDark.sheetTopRadius, 28, "matching G2e")
        // The flag site the push used is the sheet's: the `#if REDESIGN_ENABLED` directly before it.
        let before = String(code[..<sheet.lowerBound].suffix(400))
        XCTAssertTrue(before.contains("#if REDESIGN_ENABLED"), "the sheet sits in the push's own flag site")
    }

    /// Her words: "The pill opens B4 as a sheet. The sheet never opens by itself." Exactly two
    /// writers of `isPresentingFulfill`: the card's `completeTransfer` closure, and the DEBUG
    /// capture seed inside `#if DEBUG` (so in Release the card is the only one).
    ///
    /// *** NAMED MUTANTS: `8b-third-writer` (`isPresentingFulfill = true` added to `.onAppear`)
    /// dies on the count; `8b-seed-in-release` (the seed moved out of `#if DEBUG`) dies on the
    /// fence assertion. ***
    func test_theSheetHasExactlyTwoWritersTheCardAndTheDebugSeed() throws {
        let code = try Self.homeViewCode()
        let assignments = code.components(separatedBy: "isPresentingFulfill = ").count - 1
        let declarations = code.components(separatedBy: "var isPresentingFulfill = ").count - 1
        XCTAssertEqual(declarations, 1)
        XCTAssertEqual(assignments - declarations, 2,
                       "a third writer of isPresentingFulfill: the sheet must open only from the card (and the DEBUG seed)")
        XCTAssertFalse(code.contains("isPresentingFulfill.toggle"))
        // Writer 1: the card's pill, `redesignActions`' `completeTransfer`.
        guard let card = code.range(of: "completeTransfer: {"),
              let cardEnd = code.range(of: "viewTerms:", range: card.upperBound..<code.endIndex) else {
            return XCTFail("could not isolate completeTransfer")
        }
        XCTAssertTrue(code[card.upperBound..<cardEnd.lowerBound].contains("isPresentingFulfill = true"),
                      "the card's pill opens B4")
        // Writer 2: the capture seed, inside `#if DEBUG`.
        guard let seed = code.range(of: "case \"fulfillLinked\", \"fulfillNotLinked\", \"fulfillLapsed\":"),
              let seedEnd = code.range(of: "case \"obDebtSettle\":", range: seed.upperBound..<code.endIndex) else {
            return XCTFail("could not isolate the fulfill capture seed")
        }
        XCTAssertTrue(code[seed.upperBound..<seedEnd.lowerBound].contains("isPresentingFulfill = true"))
        guard let fence = code.range(of: "#if DEBUG", options: .backwards, range: code.startIndex..<seed.lowerBound) else {
            return XCTFail("the seed has no #if DEBUG above it")
        }
        XCTAssertFalse(code[fence.upperBound..<seed.lowerBound].contains("#endif"),
                       "the fulfill seed must sit inside #if DEBUG: in Release the sheet never opens by itself")
    }

    /// D8 (accepted): "the sheet draws no lines; rows separated by air". And the sheet's grabber
    /// dismisses it, so no back chevron is drawn. D7: not linked draws the Amount row alone and
    /// reads "Move it into your financial future." with no name on record.
    ///
    /// *** NAMED MUTANTS: `8b-rule` (a `Rectangle()` rule under each row) dies; `8b-chevron`
    /// (`TitheSessionChrome` restored) dies; `8b-into-row` (an Into row back on the linked sheet)
    /// dies on the row keys. ***
    func test_theSheetDrawsNoLinesAndNoBackChevron() throws {
        let screens = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/ObligationScreens.swift"))
        guard let start = screens.range(of: "struct FulfillScreen: View {"),
              let end = screens.range(of: "struct LedgerScreen: View {") else {
            return XCTFail("could not isolate FulfillScreen")
        }
        let sheet = String(screens[start.upperBound..<end.lowerBound])
        for drawn in ["Rectangle()", "Divider()", "hairline", "TitheMoveRows(", "strokeBorder", ".stroke(",
                      "TitheSessionChrome", "backAction", "chevron"] {
            XCTAssertFalse(sheet.contains(drawn), "B4 draws \(drawn): D8 no lines / the grabber is the way back")
        }
        XCTAssertTrue(sheet.contains("style: .glass"), "her sheet's pill is glass")
        XCTAssertEqual(FulfillScreen.Copy.rows(for: .linked, amount: "$40").map(\.key), ["Amount", "From"])
        XCTAssertEqual(FulfillScreen.Copy.rows(for: .notLinked, amount: "$40"), [.init("Amount", "$40")])
        XCTAssertEqual(RedesignObligationMapping.fulfillRows(linkState: .linked, amount: "$40", source: "Chase Checking"),
                       [.init("Amount", "$40"), .init("From", "Chase Checking")])
        XCTAssertEqual(RedesignObligationMapping.fulfillRows(linkState: .notLinked, amount: "$40", source: nil),
                       [.init("Amount", "$40")], "D7: no From to show, and an empty row is never drawn")
        XCTAssertEqual(FulfillScreen.Copy.headline(for: .notLinked, destination: DestinationNaming.noAccountFallback),
                       "Move it into your financial future.")
        XCTAssertEqual(FulfillScreen.Copy.sub(for: .notLinked), "Tithe cannot see it arrive until the account is linked.",
                       "D7: today's not-linked sub stays")
        XCTAssertEqual(FulfillScreen(amount: "$40").destination, DestinationNaming.noAccountFallback,
                       "the screen's default destination is the rulings' fallback, never a bank's name")
    }

    /// The sheet's check keeps today's behaviour except where ruling A moves it: `claim()` and
    /// `attest()` both `dismiss()` and then report for every result but `.failed`, which keeps the
    /// sheet open and raises the refused state. `attestVisible` still reads the one live rule.
    ///
    /// 2026-09-29 DATED CORRECTION (step 2 final review, item 1): this pin used to assert that
    /// `attest()` dismissed unconditionally ("as before the sheet"). That was the bug: a failed
    /// word (`attestWithLiveCapability` returns `.failed`, `SettlementService.swift:278-280`) closed
    /// the sheet, and Home's `applySheetResult` sends every `.failed` to `refresh()` alone, so the
    /// member was told nothing. Both functions now route through `keepsSheetOpen(after:)`.
    /// *** NAMED MUTANT `ff1-attest-dismisses` (the unconditional `dismiss(); onResult(result)`
    /// restored in `attest()`) dies on the attest assertion below. ***
    func test_theSheetKeepsTodaysCheckAndResultHandling() throws {
        let flow = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/Integration/RedesignFulfillFlow.swift"))
        let branch = """
                    if Self.keepsSheetOpen(after: result) {
                        onResult(result)
                        checkFailed = true
                    } else {
                        dismiss()
                        onResult(result)
                    }
        """
        guard let claimStart = flow.range(of: "private func claim() {"),
              let claimEnd = flow.range(of: "static func keepsSheetOpen(", range: claimStart.upperBound..<flow.endIndex),
              let attestStart = flow.range(of: "private func attest() {") else {
            return XCTFail("could not isolate claim() and attest()")
        }
        XCTAssertTrue(flow[claimStart.upperBound..<claimEnd.lowerBound].contains(branch),
                      "claim(): a failed check stays in the sheet; every other result closes it and reports")
        XCTAssertTrue(flow[attestStart.upperBound...].contains(branch),
                      "attest(): a failed word stays in the sheet as P-98; every other result closes it and reports")
        XCTAssertEqual(flow.components(separatedBy: "dismiss()").count - 1, 2,
                       "the only two dismissals are the two non-failed arms")
        XCTAssertTrue(flow.contains("return RedesignObligationMapping.attestVisible("))
        XCTAssertTrue(flow.contains("workingLabel: working ? \"Checking for your transfer\" : nil"),
                      "checking: the pill works under the shipped VoiceOver string, no new copy")
        XCTAssertTrue(flow.contains(".interactiveDismissDisabled(working)"), "no swipe-down during the check")
        XCTAssertFalse(flow.contains(".opacity(working"), "finding 8: the sheet itself never dims")
        // Fix round 2: no inherited `.disabled` (it could take the quiet link under 55%); the
        // sheet takes no taps during the check instead. *** NAMED MUTANT `fr2-disabled` (the
        // outer `.disabled(working)` restored) dies here. ***
        XCTAssertTrue(flow.contains(".allowsHitTesting(!working)"), "the sheet takes no taps while checking")
        XCTAssertFalse(flow.contains(".disabled(working)"), "no inherited disabled dimming on the sheet")
        let link = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/SessionExitScreens.swift"))
        XCTAssertTrue(link.contains(".foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.soft))"),
                      "the quiet link's own ink, which the checking state leaves untouched")
        XCTAssertGreaterThanOrEqual(TitheOpacity.soft, 0.55, "the 55% floor")
    }

    // MARK: - Step 2 fix round 1: the refused state (controller ruling A)

    /// Ruling A: "a failed check shows the P-98 notice inside the sheet", shown once, pill enabled,
    /// cleared only by a new attempt; and Home does not also state it.
    ///
    /// *** NAMED MUTANTS: `fr1-keeps-all` (`keepsSheetOpen` true for every result) dies on the
    /// `.pendingWitness` assertion; `fr1-home-dup` (`applySheetResult` forwards `.failed` to
    /// `applyObligationResult`) dies on the Home assertion; `fr1-sticky` (the `checkFailed = false`
    /// at the start of a new attempt removed) dies on the reset assertion. ***
    func test_aFailedCheckStaysInTheSheetAsP98AndNotOnHome() throws {
        XCTAssertTrue(RedesignFulfillFlow.keepsSheetOpen(after: .failed("witness unreachable")))
        XCTAssertFalse(RedesignFulfillFlow.keepsSheetOpen(after: .pendingWitness), "pending closes the sheet (H6)")
        XCTAssertFalse(RedesignFulfillFlow.keepsSheetOpen(after: .withdrawn), "a withdrawn transfer stays Home's notice")
        XCTAssertFalse(RedesignFulfillFlow.keepsSheetOpen(after: .needsRelink))
        let flow = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/Integration/RedesignFulfillFlow.swift"))
        XCTAssertTrue(flow.contains("notice: checkFailed ? CopyBank.Obligation.checkFailedNotice : nil"),
                      "the sheet states P-98, the existing constant")
        guard let claim = flow.range(of: "private func claim() {"),
              let attempt = flow.range(of: "working = true", range: claim.upperBound..<flow.endIndex) else {
            return XCTFail("could not isolate claim()")
        }
        XCTAssertTrue(flow[attempt.upperBound...].prefix(60).contains("checkFailed = false"),
                      "a new attempt, and only that, clears P-98")
        XCTAssertEqual(CopyBank.Obligation.checkFailedNotice, "Couldn\u{2019}t check just now.")
        // The sheet draws it above the pill, and the pill stays enabled but for the check itself.
        let screens = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/ObligationScreens.swift"))
        guard let notice = screens.range(of: "if let notice, !notice.isEmpty {"),
              let pill = screens.range(of: "TithePillButton(ctaOverride ?? Copy.cta") else {
            return XCTFail("the refused state is not drawn")
        }
        XCTAssertLessThan(notice.lowerBound, pill.lowerBound, "P-98 sits above the pill")
        // Fix round 2: the pill is never disabled (SwiftUI's disabled dimming breaks the floor);
        // checking dims it to the 55% rung alone, and the refused state leaves it at full.
        XCTAssertFalse(screens.contains("enabled: !working"), "the pill is enabled in the refused state")
        XCTAssertTrue(screens.contains(".opacity(working ? TitheDark.inkQuietAlpha : 1)"),
                      "checking: the pill alone, at the 55% floor")
        XCTAssertEqual(TitheDark.inkQuietAlpha, 0.55)
        // Home does not duplicate it: a failed sheet check never reaches applyObligationResult.
        let home = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Home/HomeView.swift"))
        guard let start = home.range(of: "func applySheetResult("),
              let end = home.range(of: "func applyObligationResult(") else {
            return XCTFail("could not isolate applySheetResult")
        }
        let body = String(home[start.upperBound..<end.lowerBound])
        XCTAssertTrue(body.contains("""
                if RedesignFulfillFlow.keepsSheetOpen(after: result) {
                    refresh()
                } else {
                    applyObligationResult(result)
                }
        """), "a failed sheet check refreshes Home and writes no notice there")
    }

    /// Ruling B (fix round 1) took the U-12 "N days left to move it." line off the H2 card; the
    /// founder reversed it on 2026-09-29 (T addendum 40, "on the transfer sheet, AND on the H2
    /// card"): the line is on the card again AND in B4. Inverted, dated.
    /// *** NAMED MUTANT `h2days-card`: the line removed from `transferCard`; dies. ***
    func test_theWindowLineIsOnTheCardAndInTheSheet() throws {
        let home = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/HomeScreen.swift"))
        guard let card = home.range(of: "private func transferCard(_ words: TransferCardCopy) -> some View {"),
              let cardEnd = home.range(of: "private var outstandingNoticeModule: some View {") else {
            return XCTFail("could not isolate transferCard")
        }
        XCTAssertTrue(home[card.upperBound..<cardEnd.lowerBound].contains("outstandingWindowLabel"),
                      "the card draws the window line (founder, T addendum 40)")
        let flow = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/Integration/RedesignFulfillFlow.swift"))
        XCTAssertTrue(flow.contains("RedesignObligationMapping.daysLeftToMoveLabel(now: Date(), windowCloses: ObligationPolicy.windowCloses(for: record))"),
                      "the sheet keeps its own window line, unchanged")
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
