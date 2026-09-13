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
    func test_theStandardHomeColumnScrollsOnTheLiveRoute() throws {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/HomeScreen.swift"))
        XCTAssertTrue(code.contains("ScrollView(.vertical, showsIndicators: false)"),
                      "HomeScreen.swift wraps its content column in a non-indicator vertical ScrollView")
        if let scrollRange = code.range(of: "ScrollView(.vertical, showsIndicators: false)") {
            let beforeScroll = code[code.startIndex..<scrollRange.lowerBound]
            if let conditionRange = beforeScroll.range(of: "if respectsBottomInset", options: .backwards) {
                // Went conditional: the ScrollView must be the branch actually gated on the flag,
                // not merely preceded by an unrelated `if respectsBottomInset` elsewhere in the file
                // — no unmatched closing brace between the condition and the ScrollView.
                let between = beforeScroll[conditionRange.upperBound...]
                XCTAssertEqual(between.filter { $0 == "}" }.count, 0,
                               "the `if respectsBottomInset` branch immediately preceding the ScrollView is not closed before it opens")
            }
        }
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
}
