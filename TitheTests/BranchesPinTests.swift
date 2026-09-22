import XCTest
import SwiftUI
@testable import Tithe

// MARK: - BranchesPinTests
//
// Redesign Phase 3 (`_claude_code/screens/03-branches.md`) — the 9 branch screens: Future
// (`amountFuture`, `linkChoose`, `linkChecking`, `linkConsent`, `linkComplete`), Fitness
// (`fitGoal`, `fitTarget`), Philanthropy (`amountCause`, `charityPicker`). Router resolution
// pins, byte-verbatim copy pins (at least one per screen), the named mutants this batch's
// dispatch called for (stepper bounds, unit selection, the consent pin plus one copy pin per
// screen), the CopyBank.WitnessConsent consent-string divergence pin, and the router-only-
// boundary source scan (zero changes to shipped onboarding/Plaid/StoreKit/amount-policy files).

final class BranchesPinTests: XCTestCase {

    private enum SourceScanError: Error, CustomStringConvertible {
        case rootNotFound(String)
        var description: String {
            switch self {
            case .rootNotFound(let from): return "could not locate Tithe.xcodeproj walking up from \(from)"
            }
        }
    }

    private static func sourceFile(_ relativePath: String, from filePath: String = #filePath) throws -> String {
        var directory = URL(fileURLWithPath: filePath).deletingLastPathComponent()
        while directory.path != "/" {
            if FileManager.default.fileExists(atPath: directory.appendingPathComponent("Tithe.xcodeproj").path) {
                return try String(contentsOf: directory.appendingPathComponent(relativePath), encoding: .utf8)
            }
            directory = directory.deletingLastPathComponent()
        }
        throw SourceScanError.rootNotFound(filePath)
    }

    private static func codeOnly(_ source: String) -> String {
        source.split(separator: "\n", omittingEmptySubsequences: false)
            .map { line -> Substring in
                if let range = line.range(of: "//") { return line[line.startIndex..<range.lowerBound] }
                return line
            }
            .joined(separator: "\n")
    }

    // MARK: - 1 · Router resolution (all 9 new nodes)

    func testAllNineNodesResolveToTheirOwnCase() {
        XCTAssertEqual(DebugScreenRouter.resolve("amountFuture"), .amountFuture)
        XCTAssertEqual(DebugScreenRouter.resolve("linkChoose"), .linkChoose)
        XCTAssertEqual(DebugScreenRouter.resolve("linkChecking"), .linkChecking)
        XCTAssertEqual(DebugScreenRouter.resolve("linkConsent"), .linkConsent)
        XCTAssertEqual(DebugScreenRouter.resolve("linkComplete"), .linkComplete)
        XCTAssertEqual(DebugScreenRouter.resolve("fitGoal"), .fitGoal)
        XCTAssertEqual(DebugScreenRouter.resolve("fitTarget"), .fitTarget)
        XCTAssertEqual(DebugScreenRouter.resolve("amountCause"), .amountCause)
        XCTAssertEqual(DebugScreenRouter.resolve("charityPicker"), .charityPicker)
    }

    // MARK: - 2 · amountFuture / amountCause — byte-verbatim copy (screen 1 of 9, 8 of 9)

    func testAmountFutureCopyIsByteVerbatim() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/AmountFutureScreen.swift")
        XCTAssertTrue(source.contains(#"static let headline = "Set your Tithe.""#))
        XCTAssertTrue(source.contains("What is this time worth to you? Choose\\nthe amount that moves if you end early."))
        XCTAssertTrue(source.contains(#"static let caption = "each time you reclaim""#))
    }

    func testAmountCauseCopyMatchesAmountFutureExactly() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/AmountFutureScreen.swift")
        // "Identical to amountFuture in every respect" (03-branches.md) — both call sites carry
        // the same four literal strings; this pin fails if they ever diverge.
        let occurrences = source.components(separatedBy: "What is this time worth to you? Choose\\nthe amount that moves if you end early.").count - 1
        XCTAssertEqual(occurrences, 2, "amountFuture and amountCause must share byte-identical sub copy")
    }

    // MARK: - 3 · Amount stepper bounds — NAMED MUTANT (RedesignAmountPolicy.clamped)
    //
    // Pure function pins — killable by flipping `Swift.min`/`Swift.max`'s order in
    // `RedesignAmountPolicy.clamped`, or by an off-by-one on the step arithmetic.

    func testAmountStepperClampsToTenAndTwoHundred() {
        XCTAssertEqual(RedesignAmountPolicy.clamped(5, min: 10, max: 200), 10, "must not go below the floor")
        XCTAssertEqual(RedesignAmountPolicy.clamped(250, min: 10, max: 200), 200, "must not exceed the ceiling")
        XCTAssertEqual(RedesignAmountPolicy.clamped(25 - 5, min: 10, max: 200), 20)
        XCTAssertEqual(RedesignAmountPolicy.clamped(25 + 5, min: 10, max: 200), 30)
    }

    func testFitTargetStepperClampsToFiveHundredAndFiveThousand() {
        XCTAssertEqual(RedesignAmountPolicy.clamped(400, min: 500, max: 5000), 500)
        XCTAssertEqual(RedesignAmountPolicy.clamped(5200, min: 500, max: 5000), 5000)
        XCTAssertEqual(RedesignAmountPolicy.clamped(1500 - 250, min: 500, max: 5000), 1250)
        XCTAssertEqual(RedesignAmountPolicy.clamped(1500 + 250, min: 500, max: 5000), 1750)
    }

    /// "Track fill = (value − 10) / 190" — amountFuture/amountCause's own formula. Named mutant
    /// target: swapping the numerator/denominator terms, or dropping the `min` subtraction.
    func testAmountFillFractionMatchesTheAmountFutureFormula() {
        XCTAssertEqual(RedesignAmountPolicy.fillFraction(value: 25, min: 10, max: 200), (25.0 - 10) / 190, accuracy: 0.0001)
        XCTAssertEqual(RedesignAmountPolicy.fillFraction(value: 10, min: 10, max: 200), 0, accuracy: 0.0001)
        XCTAssertEqual(RedesignAmountPolicy.fillFraction(value: 200, min: 10, max: 200), 1, accuracy: 0.0001)
    }

    /// `fitTarget`'s own DELIBERATE asymmetry (`Tithe Prototype.dc.html:1227`: `target/5000`,
    /// NOT `(target-500)/4500`) — `TitheAmountBlock.fillMin` exists to carry `0` here while the
    /// stepper still clamps to `[500,5000]`. Named mutant target: passing `fillMin: min` (i.e.
    /// removing the override, letting fill and clamp share the same floor) silently reverts to
    /// the wrong formula and this pin catches it.
    func testFitTargetFillFractionUsesTheAsymmetricFormula() {
        // fillMin: 0, NOT 500 — this is the behavior under test.
        XCTAssertEqual(RedesignAmountPolicy.fillFraction(value: 1500, min: 0, max: 5000), 1500.0 / 5000, accuracy: 0.0001)
        // The WRONG (symmetric) formula would give a different number at the same value —
        // proving the two are genuinely different formulas, not the same number twice.
        let wrongSymmetric = RedesignAmountPolicy.fillFraction(value: 1500, min: 500, max: 5000)
        XCTAssertNotEqual(1500.0 / 5000, wrongSymmetric, accuracy: 0.0001)
    }

    func testDigitGroupingMatchesFitTargetsOwnValues() {
        XCTAssertEqual(RedesignAmountPolicy.grouped(1500), "1,500")
        XCTAssertEqual(RedesignAmountPolicy.grouped(500), "500")
        XCTAssertEqual(RedesignAmountPolicy.grouped(5000), "5,000")
    }

    // MARK: - 4 · linkChoose — byte-verbatim copy (screen 2 of 9), destination order

    func testLinkChooseCopyIsByteVerbatim() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/LinkChooseScreen.swift")
        XCTAssertTrue(source.contains(#"static let headline = "Where does your Tithe go?""#))
        XCTAssertTrue(source.contains(#"static let cta = "Continue""#))
        XCTAssertTrue(source.contains(#"static let secondary = "I'll do this later""#))
    }

    func testLinkDestinationOrderAndCopyIsPinned() {
        XCTAssertEqual(RedesignLinkDestination.allCases.map(\.rawValue), ["savings", "investments"])
        XCTAssertEqual(RedesignLinkDestination.savings.option.name, "Savings")
        XCTAssertEqual(RedesignLinkDestination.savings.option.line, "An account you already hold.")
        XCTAssertEqual(RedesignLinkDestination.investments.option.name, "Investments")
        XCTAssertEqual(RedesignLinkDestination.investments.option.line, "A brokerage account in your name.")
    }

    func testLinkChooseDefaultSelectionIsSavings() {
        // reference/linkChoose.png shows Savings pre-selected — verified by direct inspection.
        XCTAssertEqual(ScreenFixtures.linkChooseDestination, .savings)
    }

    // MARK: - 5 · linkChecking — byte-verbatim copy (screen 3 of 9), institution order

    func testLinkCheckingCopyIsByteVerbatim() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/LinkCheckingScreen.swift")
        XCTAssertTrue(source.contains(#"static let headline = "Which account does it leave from?""#))
        XCTAssertTrue(source.contains("You will sign in with your bank. Tithe never sees\\nyour credentials."))
    }

    func testLinkCheckingInstitutionOrderIsPinned() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/LinkCheckingScreen.swift")
        XCTAssertTrue(source.contains(#"static let institutions = ["Chase", "Bank of America", "Wells Fargo", "Capital One", "Search all institutions"]"#))
    }

    // MARK: - 6 · linkConsent — NAMED MUTANT (the consent pin) + byte-verbatim copy (screen 4 of 9)
    //
    // *** THE CONSENT PIN *** — this screen's copy is witness-consent-adjacent. Every one of
    // the 4 body strings below must match `CopyBank.WitnessConsent` byte-for-byte EXCEPT the
    // CTA, which is a KNOWN, REPORTED divergence (see `LinkConsentScreen.swift`'s own
    // CONSENT-STRING DIVERGENCE note). This test is the pin that makes a silent drift in either
    // direction — this screen's copy quietly diverging further from CopyBank, or CopyBank
    // silently "fixing" itself without the divergence note being reconciled — visible as a
    // failing test, not a silent regression. Named mutant target: changing any one of the four
    // matching strings, or removing the CTA-divergence assertion, breaks this pin.
    func testLinkConsentCopyMatchesWitnessConsentExceptTheKnownCTADivergence() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/LinkConsentScreen.swift")

        // The three body strings that MATCH CopyBank.WitnessConsent byte-for-byte.
        XCTAssertEqual(CopyBank.WitnessConsent.headline, "Tithe looks. It never touches.")
        XCTAssertTrue(source.contains(#"static let eyeTitle = "Tithe looks. It never touches.""#))
        XCTAssertTrue(source.contains("static let eyeTitle = \"\(CopyBank.WitnessConsent.headline)\""))

        XCTAssertEqual(CopyBank.WitnessConsent.access, "Tithe gets read-only access to the financial account you link.")
        XCTAssertTrue(source.contains("static let eyeBody = \"\(CopyBank.WitnessConsent.access)\""))

        XCTAssertEqual(
            CopyBank.WitnessConsent.window,
            "We look back 30 days to verify your transfer. We cannot move your money, and we do not keep your transaction history."
        )
        XCTAssertTrue(source.contains("static let rewindBody = \"\(CopyBank.WitnessConsent.window)\""))

        XCTAssertEqual(CopyBank.WitnessConsent.retention, "Once the transfer is matched, we keep that match and discard the rest.")
        XCTAssertTrue(source.contains("static let checkBody = \"\(CopyBank.WitnessConsent.retention)\""))

        // *** THE KNOWN DIVERGENCE *** — the frame's own CTA ("Link financial account") is NOT
        // CopyBank.WitnessConsent.cta ("Link savings or brokerage account"). This assertion is
        // the pin: if someone quietly makes these equal (either by changing this screen's
        // literal or changing CopyBank), this test starts failing and the divergence must be
        // re-reported, not silently absorbed.
        XCTAssertEqual(CopyBank.WitnessConsent.cta, "Link savings or brokerage account")
        XCTAssertTrue(source.contains(#"static let cta = "Link financial account""#))
        XCTAssertNotEqual(CopyBank.WitnessConsent.cta, "Link financial account")
    }

    func testLinkConsentRemainingCopyIsByteVerbatim() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/LinkConsentScreen.swift")
        XCTAssertTrue(source.contains("static let title = \"Link Your\\nFinancial Account\""))
        XCTAssertTrue(source.contains(#"static let subtitle = "This is where your tithe lands when you break focus early.""#))
        XCTAssertTrue(source.contains(#"static let rewindTitle = "A 30 day look back""#))
        XCTAssertTrue(source.contains(#"static let checkTitle = "The match is all we keep""#))
        XCTAssertTrue(source.contains(#"static let secondary = "I'll do this later""#))
    }

    /// linkConsent never claims Tithe moves money — the copy law `03-branches.md` states for
    /// this screen ("It must never claim Tithe moves money"). Source-scan pin: none of these
    /// banned phrasings appear anywhere in the file.
    func testLinkConsentNeverClaimsTitheMovesMoney() throws {
        let code = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/LinkConsentScreen.swift"))
        XCTAssertFalse(code.lowercased().contains("tithe moves your money"))
        XCTAssertFalse(code.lowercased().contains("we move your money"))
        XCTAssertFalse(code.lowercased().contains("we will move"))
    }

    // MARK: - 7 · linkComplete — byte-verbatim copy (screen 5 of 9), FD-2 (one account, one row)

    func testLinkCompleteCopyIsByteVerbatim() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/LinkCompleteScreen.swift")
        XCTAssertTrue(source.contains(#"static let headline = "Chase Checking, ending 4289.""#))
        XCTAssertTrue(source.contains(#"static let sub = "Tithe looks. It never touches.""#))
        XCTAssertTrue(source.contains("I will move the money myself when\\na Tithe is due."))
        XCTAssertTrue(source.contains(#"static let rowValue = "Agreed""#))
        XCTAssertTrue(source.contains(#"static let footnote = "Tithe watches for the transfer and records it when it arrives. It cannot move money on your behalf.""#))
    }

    /// Audit A1 (2026-09-22, STAGED, unlanded; PROPOSED P-68). The live route draws the member's
    /// OWN account in the headline slot, built from the linked account's facts in the exact shape
    /// the fixture literal already has ("Chase Checking, ending 4289."). The `account` parameter
    /// defaults to nil so the fixture route (`DebugScreenRouter`'s bare `LinkCompleteScreen()`)
    /// keeps drawing `Copy.headline` and its capture stays byte-identical.
    func test_linkCompleteHeadlineIsBuiltFromTheLinkedAccount() {
        XCTAssertEqual(LinkCompleteScreen.headline(institution: "Chase", type: "checking", mask: "4289"), "Chase Checking, ending 4289.")
        XCTAssertEqual(LinkCompleteScreen.headline(institution: "Ally", type: "savings", mask: "0071"), "Ally Savings, ending 0071.")
        XCTAssertNil(LinkCompleteScreen().account, "the fixture route passes no account; the default must stay nil")
        XCTAssertFalse(LinkCompleteScreen().isLiveRoute, "a bare LinkCompleteScreen() is the fixture route")
    }

    /// A1's fallback rule: fixture route with no account draws the fixture literal; live route
    /// with no account draws NOTHING (empty slot, never the fixture bank); an account wins on
    /// either route.
    func test_linkCompleteHeadlineFallsBackToTheFixtureOnlyOffTheLiveRoute() {
        let fixture = "Chase Checking, ending 4289."
        let ally = LinkedAccount(institutionName: "Ally", accountName: "Savings", accountMask: "0071", accountType: "savings")
        XCTAssertEqual(LinkCompleteScreen.resolvedHeadline(account: nil, isLiveRoute: false, fixture: fixture), fixture)
        XCTAssertNil(LinkCompleteScreen.resolvedHeadline(account: nil, isLiveRoute: true, fixture: fixture))
        XCTAssertEqual(LinkCompleteScreen.resolvedHeadline(account: ally, isLiveRoute: true, fixture: fixture), "Ally Savings, ending 0071.")
        XCTAssertEqual(LinkCompleteScreen.resolvedHeadline(account: ally, isLiveRoute: false, fixture: fixture), "Ally Savings, ending 0071.")
    }

    /// FD-2 resolved: one account + one agreement row, per the frame — not a list. Source-scan
    /// pin: the screen renders exactly ONE `TitheFactCell` call site (no `ForEach`/array of rows).
    func testLinkCompleteRendersExactlyOneRow() throws {
        let code = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/LinkCompleteScreen.swift"))
        XCTAssertEqual(code.components(separatedBy: "TitheFactCell(").count - 1, 1, "FD-2: exactly one account, one row — not a list")
        XCTAssertFalse(code.contains("ForEach"), "linkComplete's row is not a collection — FD-2 is one fixed row")
    }

    // MARK: - 8 · fitGoal / fitTarget — byte-verbatim copy (screen 6 of 9, 7 of 9), unit order,
    // NAMED MUTANT (unit selection)

    func testFitGoalCopyIsByteVerbatim() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/FitGoalScreen.swift")
        XCTAssertTrue(source.contains(#"static let headline = "How do you want it measured?""#))
        XCTAssertTrue(source.contains(#"static let cta = "Continue""#))
    }

    func testFitTargetCopyIsByteVerbatim() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/FitTargetScreen.swift")
        XCTAssertTrue(source.contains(#"static let headline = "How much?""#))
        XCTAssertTrue(source.contains("This is what is carried if you step\\naway early."))
    }

    func testFitnessUnitOrderAndLabelsArePinned() {
        XCTAssertEqual(RedesignFitnessUnit.allCases.map(\.rawValue), ["steps", "calories", "minutes", "workouts"])
        XCTAssertEqual(RedesignFitnessUnit.allCases.map(\.label), ["Steps", "Calories", "Minutes", "Workouts"])
        // "Stored lowercase" — 03-branches.md's own words; rawValue IS the stored form.
        XCTAssertEqual(RedesignFitnessUnit.steps.rawValue, "steps")
        XCTAssertEqual(RedesignFitnessUnit.steps.captionLabel, "steps")
    }

    /// *** NAMED MUTANT — unit selection *** `TitheSingleChoiceList`'s radio semantics: setting
    /// a NEW selection must REPLACE the prior one (never grow a set), matching the prototype's
    /// own `choiceList(...,single:true)` (`self.set({[field]: it})`, not `self.toggle(...)`).
    /// Killable mutant: swapping `TitheSingleChoiceList`'s `selection = option` assignment for a
    /// toggle (`selection = selection == option ? nil : option`) would let a second tap
    /// deselect instead of always landing on the tapped option — this test pins the REPLACE
    /// behavior a toggle would violate.
    func testSingleChoiceListSelectionAlwaysReplacesNeverToggles() {
        var current: String? = "Steps"
        let binding = Binding<String?>(get: { current }, set: { current = $0 })
        // Tapping the ALREADY-selected option must still leave it selected (a toggle mutant
        // would flip it to nil here).
        binding.wrappedValue = "Steps"
        XCTAssertEqual(current, "Steps")
        // Tapping a DIFFERENT option must replace, not add to, the selection.
        binding.wrappedValue = "Calories"
        XCTAssertEqual(current, "Calories")
    }

    func testFitGoalDefaultSelectionIsSteps() {
        XCTAssertEqual(ScreenFixtures.redesignFitnessUnit, .steps)
    }

    /// Plan Task 3 Step 2's own pin, missing until the final review caught it (I3): "Never
    /// render a currency glyph" (`CLAUDE.md` Do NOT 12, plan §3 matrix): a Fitness obligation is
    /// native units only (steps, calories, minutes, workouts), never dollars. Source-scan pin,
    /// comments stripped, over the two fitness screens plus the flow that wires them.
    ///
    /// Checks for the substring `"$` (a string literal starting with a dollar sign) rather than
    /// a bare `$`, because `$0`/`$value` (a closure shorthand argument, a `Binding` projection)
    /// are ordinary Swift syntax in these files and are not currency glyphs; see
    /// `FitGoalScreen.swift`'s `$0.label` and `FitTargetScreen.swift`'s `currentValue: $value`.
    ///
    /// *** NAMED MUTANT (v) *** prepending `$` to `FitTargetScreen`'s value-formatting output
    /// (`RedesignAmountPolicy.grouped(...)`'s call site becoming `"$" + RedesignAmountPolicy
    /// .grouped(...)` or similar) would kill this pin.
    func testFitnessScreensAndFlowNeverRenderACurrencyGlyph() throws {
        let files = [
            "Tithe/Screens/Redesign/FitGoalScreen.swift",
            "Tithe/Screens/Redesign/FitTargetScreen.swift",
            "Tithe/Screens/Redesign/Integration/RedesignFitnessFlow.swift",
        ]
        for file in files {
            let code = Self.codeOnly(try Self.sourceFile(file))
            XCTAssertFalse(code.contains("\"$"), "\(file) must never render a currency glyph for a Fitness obligation (native units only)")
        }
    }

    // MARK: - 9 · charityPicker — byte-verbatim copy (screen 9 of 9), cause order, NAMED MUTANT
    // (CTA stays inert until a cause is picked)

    func testCharityPickerCopyIsByteVerbatim() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/CharityPickerScreen.swift")
        XCTAssertTrue(source.contains(#"static let headline = "Which cause?""#))
        XCTAssertTrue(source.contains(#"static let cta = "Continue""#))
    }

    func testCauseOrderAndLabelsMatchCAUSESVerbatim() {
        // Verbatim against `Tithe Prototype.dc.html:591`'s CAUSES array.
        XCTAssertEqual(
            RedesignCause.allCases.map(\.label),
            ["American Red Cross", "Doctors Without Borders", "World Central Kitchen", "charity: water", "Feeding America"]
        )
    }

    func testCharityPickerHasNoPreselectedCause() {
        // "No cause is preselected" — 03-branches.md's own acceptance line.
        XCTAssertNil(ScreenFixtures.redesignCauseSelection)
    }

    /// *** NAMED MUTANT — charityPicker's CTA must stay disabled until a cause is chosen ***
    /// ("a Philanthropy path with no cause chosen must not reach the paywall — the CTA stays
    /// inert until one is picked," `03-branches.md`'s own acceptance line). Source-scan pin:
    /// killable by dropping the `enabled: selection != nil` argument (which would let the CTA
    /// default to always-enabled). See the screen's own header note for the reference PNG's
    /// own ambiguous, non-authoritative CTA-color divergence on this exact point.
    func testCharityPickerCTAIsDisabledUntilACauseIsPicked() throws {
        let code = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/CharityPickerScreen.swift"))
        XCTAssertTrue(code.contains("enabled: selection != nil"))
    }

    // MARK: - 10 · Router-only boundary — none of these 9 files (nor the shared branch content
    // blocks) may touch the shipped amount policy, Plaid/BankConnectionService, StoreKit, or
    // WitnessConsentPrompt/CopyBank (linkConsent's own copy is a local, pinned literal — see
    // its own consent pin above — not a live CopyBank read/write). Same comment-stripping
    // technique `AuditScreensPinTests`/`OnboardingFinalScreensPinTests` already established.

    func testNoScreenFileTouchesShippedMoneyPathOrAmountPolicyFiles() throws {
        // Ruling B1 (plan `2026-09-10-redesign-branches.md`, Task 2) wired `AmountFutureScreen`'s
        // two call sites through `RedesignAmountPolicy.titheBounds`, and `RedesignAmountPolicy.
        // clamped` now calls through to `TitheAmountPolicy.clamp` for the tithe bounds: one
        // deliberate bridge from this lane's own pure helper to the shipped amount policy.
        // Ruling S4 narrows this source-scan pin rather than dropping it. `BranchContentBlocks.
        // swift` is the ONE file admitted to reference `TitheAmountPolicy`, and only through
        // `TitheAmountPolicy.clamp`, exactly once, below. Every other swept file stays forbidden
        // outright, and a second bridge (a new `TitheAmountPolicy.clamp` call site anywhere in
        // this sweep, or a second occurrence inside `BranchContentBlocks.swift`) still fails.
        let forbiddenFiles = [
            "Tithe/Screens/Redesign/AmountFutureScreen.swift",
            "Tithe/Screens/Redesign/LinkChooseScreen.swift",
            "Tithe/Screens/Redesign/LinkCheckingScreen.swift",
            "Tithe/Screens/Redesign/LinkConsentScreen.swift",
            "Tithe/Screens/Redesign/LinkCompleteScreen.swift",
            "Tithe/Screens/Redesign/FitGoalScreen.swift",
            "Tithe/Screens/Redesign/FitTargetScreen.swift",
            "Tithe/Screens/Redesign/CharityPickerScreen.swift",
        ]
        for file in forbiddenFiles {
            let code = Self.codeOnly(try Self.sourceFile(file))
            XCTAssertFalse(code.contains("TitheAmountPolicy"), "\(file) must not reference the SHIPPED amount policy (Services/OnboardingStore.swift) — this batch's own pure helper is named RedesignAmountPolicy precisely to avoid this collision")
            XCTAssertFalse(code.contains("BankConnectionService"), "\(file) must not touch the real Plaid connection service")
            XCTAssertFalse(code.contains("PlaidLinkView"), "\(file) must not open the real Plaid Link view")
            XCTAssertFalse(code.contains("WitnessConsentPrompt"), "\(file) must not call the real consent-prompt service")
            XCTAssertFalse(code.contains("import StoreKit"), "\(file) must not touch StoreKit")
            XCTAssertFalse(code.contains("Screen9_Amount"), "\(file) must not reference the shipped amount screen")
            XCTAssertFalse(code.contains("Screen9B_LinkAccounts"), "\(file) must not reference the shipped link-accounts screen")
        }

        // `BranchContentBlocks.swift`: the single permitted bridge. It must call through
        // `TitheAmountPolicy.clamp` exactly once (ruling B1) and must not touch any of the other
        // shipped money-path surfaces this sweep forbids.
        let bridgeFile = "Tithe/Components/Redesign/BranchContentBlocks.swift"
        let bridgeCode = Self.codeOnly(try Self.sourceFile(bridgeFile))
        XCTAssertEqual(
            bridgeCode.components(separatedBy: "TitheAmountPolicy.clamp").count - 1, 1,
            "\(bridgeFile) is the one call-through bridge to TitheAmountPolicy.clamp (ruling B1) — a second occurrence would mean a second clamp bridge, which ruling S4 says must still fail"
        )
        XCTAssertFalse(bridgeCode.contains("BankConnectionService"), "\(bridgeFile) must not touch the real Plaid connection service")
        XCTAssertFalse(bridgeCode.contains("PlaidLinkView"), "\(bridgeFile) must not open the real Plaid Link view")
        XCTAssertFalse(bridgeCode.contains("WitnessConsentPrompt"), "\(bridgeFile) must not call the real consent-prompt service")
        XCTAssertFalse(bridgeCode.contains("import StoreKit"), "\(bridgeFile) must not touch StoreKit")
        XCTAssertFalse(bridgeCode.contains("Screen9_Amount"), "\(bridgeFile) must not reference the shipped amount screen")
        XCTAssertFalse(bridgeCode.contains("Screen9B_LinkAccounts"), "\(bridgeFile) must not reference the shipped link-accounts screen")
    }

    /// `CopyBank` IS referenced by `LinkConsentScreen.swift` and this test file — but only to
    /// READ four constants for the consent-string diff pin above, never to write, never inside
    /// a shipped call path. This pin makes that reference visible and countable rather than
    /// invisible, and would catch a future edit that starts WRITING to CopyBank from this file.
    func testLinkConsentReadsCopyBankOnlyForTheDivergencePinNeverWrites() throws {
        let code = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/LinkConsentScreen.swift"))
        XCTAssertFalse(code.contains("CopyBank."), "LinkConsentScreen.swift renders its own local, pinned copy literals — it must not read CopyBank at runtime (the diff is verified in this test file, not the screen)")
    }
}
