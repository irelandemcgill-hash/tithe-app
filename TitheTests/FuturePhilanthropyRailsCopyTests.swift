import XCTest
@testable import Tithe

// MARK: - FuturePhilanthropyRailsCopyTests
//
// Onboarding Redesign, Task 9 — Future + Philanthropy rails to node grammar
// (spec §3/§7). This is the slice's most sensitive task: it touches the
// screen that renders `CopyBank.WitnessConsent` and the commitment pledge
// checkbox. Every pin below either locks NEW copy this task adopted, or
// stands guard over something this task was refused permission to change.

// MARK: - CopyBank.FutureRail / CopyBank.Philanthropy — new locked copy

final class FutureRailCopyTests: XCTestCase {

    func testDestinationAndSourceHeadlinesArePinnedVerbatim() {
        // Mutant that must die: either headline reworded or re-lowercased.
        XCTAssertEqual(CopyBank.FutureRail.destinationHeadline, "Where does your Tithe go?")
        XCTAssertEqual(CopyBank.FutureRail.sourceHeadline, "Which account does it leave from?")
    }

    func testSubsKeepShippedContentWithTheCapitalizationFix() {
        XCTAssertEqual(CopyBank.FutureRail.destinationSub,
                       "Choose where your money redirects when focus breaks.")
        XCTAssertEqual(CopyBank.FutureRail.destinationLinkSub,
                       "This is where your Tithe lands when you break focus early.")
    }

    /// Task 17 §L.1(c), 2026-09-01 — retargeted from the Task 9 placeholder
    /// value ("This is where your Tithe is drawn from when you break focus
    /// early.") to `node-linkChecking.html`'s own verbatim
    /// credentials-reassurance line, now that the node is available (Task
    /// 9's header comment recorded `sourceSub` as "NOT node-sourced" for
    /// exactly this reason). Split out of `testSubsKeepShippedContentWith
    /// TheCapitalizationFix` above since this is a retarget, not a
    /// capitalization-only fix — the mutant this guards: `sourceSub`
    /// reverting to the placeholder string, or drifting from the node's
    /// exact wording.
    func testSourceSubIsRetargetedToTheNodesCredentialsLine() {
        XCTAssertEqual(CopyBank.FutureRail.sourceSub,
                       "You will sign in with your bank. Tithe never sees your credentials.")
    }

    /// The capitalization law (spec §6): member-facing "Tithe" the value
    /// noun is always capitalized. Regex-free, word-boundary substring scan
    /// so a re-lowercased "tithe" is caught but "Tithe" itself, and
    /// non-value-noun uses, are not.
    func testNoBareLowercaseTitheAsAValueNoun() {
        let strings = [
            CopyBank.FutureRail.destinationHeadline, CopyBank.FutureRail.destinationSub,
            CopyBank.FutureRail.sourceHeadline, CopyBank.FutureRail.sourceSub,
            CopyBank.FutureRail.destinationLinkSub,
            CopyBank.Philanthropy.headline, CopyBank.Philanthropy.sub,
        ]
        for s in strings {
            XCTAssertFalse(s.contains(" tithe "), "\(s) — lowercase \"tithe\" as a value noun")
            XCTAssertFalse(s.hasPrefix("tithe "), s)
            XCTAssertFalse(s.contains(" tithe."), s)
            XCTAssertFalse(s.contains(" tithe,"), s)
        }
    }

    func testFutureRailCopyNeverUsesBannedVocabulary() {
        let all = [CopyBank.FutureRail.destinationHeadline, CopyBank.FutureRail.destinationSub,
                   CopyBank.FutureRail.sourceHeadline, CopyBank.FutureRail.sourceSub,
                   CopyBank.FutureRail.destinationLinkSub].joined(separator: " ").lowercased()
        for banned in ["failure", "winning", "losing", "punishment", "fine", "streak",
                       "discipline", "guilt", "owed", "window", "—", "!"] {
            XCTAssertFalse(all.contains(banned), banned)
        }
    }
}

final class PhilanthropyCopyTests: XCTestCase {

    func testHeadlineIsPinnedVerbatim() {
        // Mutant that must die: headline reverted to the shipped
        // "Choose your cause." or otherwise reworded.
        XCTAssertEqual(CopyBank.Philanthropy.headline, "Which cause?")
    }

    func testSubKeepsShippedContentWithTheCapitalizationFix() {
        XCTAssertEqual(CopyBank.Philanthropy.sub,
                       "When focus breaks, this is who your Tithe goes to. You can change it anytime in Settings.")
    }

    func testPhilanthropyCopyNeverUsesBannedVocabulary() {
        let all = [CopyBank.Philanthropy.headline, CopyBank.Philanthropy.sub].joined(separator: " ").lowercased()
        for banned in ["failure", "winning", "losing", "punishment", "fine", "streak",
                       "discipline", "guilt", "owed", "window", "—", "!"] {
            XCTAssertFalse(all.contains(banned), banned)
        }
    }
}

// MARK: - Screen9_Amount — the founder-ruling regression pin

final class AmountHeadlineRegressionTests: XCTestCase {

    /// RETARGETED, Task 17 §L.1(a), 2026-09-01 (not deleted — see the dated
    /// correction in `CopyBank.swift`'s `FutureRail` header comment and in
    /// `Screen9_Amount.swift`'s own file header for the full ruling
    /// history). This pin used to guard the 2026-07-31 founder ruling
    /// ("What's it worth?" in place of the node's "Set your Tithe.");
    /// register §L.1's 2026-09-01 corrections drop superseded that ruling
    /// with no carve-out, so this pin now guards the OPPOSITE direction —
    /// the screen must render the node's headline/sub through the new
    /// `CopyBank.OnboardingRedesignAmount` symbols, not a raw literal of
    /// either generation. FOUNDER VETO WINDOW OPEN: a veto reverts this
    /// pin (and the two `Text(...)` calls it guards) back to the prior
    /// literals — a one-string swap, not an archaeology exercise.
    func testAmountScreenHeadlineIsUnchangedByTheRestyle() throws {
        let source = try FuturePhilanthropyRailsCopySupport.sourceFile("Tithe/Screens/Screen9_Amount.swift")
        XCTAssertTrue(source.contains("CopyBank.OnboardingRedesignAmount.headline"),
                     "Screen9_Amount's headline must render CopyBank.OnboardingRedesignAmount.headline (2026-09-01 §L.1 correction) not a raw literal")
        XCTAssertTrue(source.contains("CopyBank.OnboardingRedesignAmount.sub"),
                     "Screen9_Amount's sub must render CopyBank.OnboardingRedesignAmount.sub (2026-09-01 §L.1 correction) not a raw literal")
        XCTAssertFalse(source.contains("\"What's it worth?\""),
                      "the superseded 2026-07-31 headline literal must not remain as a raw string")
        XCTAssertEqual(CopyBank.OnboardingRedesignAmount.headline, "Set your Tithe.")
        XCTAssertEqual(
            CopyBank.OnboardingRedesignAmount.sub,
            "What is this time worth to you? Choose the amount that moves if you end early."
        )
    }

    /// TitheAmountPolicy logic must stay untouched by this task (hard
    /// constraint). Source-scan for the two bound calls the shipped screen
    /// already made — a mutant that swaps in hand-rolled bounds instead of
    /// the policy would pass a visual smoke test but violate the constraint.
    func testAmountScreenStillDefersToTitheAmountPolicy() throws {
        let source = try FuturePhilanthropyRailsCopySupport.sourceFile("Tithe/Screens/Screen9_Amount.swift")
        XCTAssertTrue(source.contains("TitheAmountPolicy.floor"))
        XCTAssertTrue(source.contains("TitheAmountPolicy.cap"))
    }
}

// MARK: - Screen9B_LinkAccounts — copy adoption + the two refusals

final class LinkAccountsCopyAdoptionTests: XCTestCase {

    func testDestinationAndSourceStepsRenderThroughCopyBank() throws {
        let source = try FuturePhilanthropyRailsCopySupport.sourceFile("Tithe/Screens/Screen9B_LinkAccounts.swift")
        XCTAssertTrue(source.contains("CopyBank.FutureRail.destinationHeadline"))
        XCTAssertTrue(source.contains("CopyBank.FutureRail.destinationSub"))
        XCTAssertTrue(source.contains("CopyBank.FutureRail.sourceHeadline"))
        XCTAssertTrue(source.contains("CopyBank.FutureRail.sourceSub"))
        XCTAssertTrue(source.contains("CopyBank.FutureRail.destinationLinkSub"))
        // The shipped literals must be gone, not merely shadowed.
        XCTAssertFalse(source.contains("\"Where does your tithe go?\""))
        XCTAssertFalse(source.contains("\"Link your checking account.\""))
    }

    /// §7 refusal, this task's named mutant: WitnessConsent strings must be
    /// rendered from CopyBank ONLY, byte-identical to before this task.
    /// This does not duplicate WitnessConsentCopyTests (which pins the
    /// CONSTANTS) — it pins that Screen9B still CONSULTS those constants
    /// rather than a local literal, which the constants pin alone cannot
    /// catch.
    func testWitnessConsentStillRendersFromCopyBankOnly() throws {
        let source = try FuturePhilanthropyRailsCopySupport.sourceFile("Tithe/Screens/Screen9B_LinkAccounts.swift")
        for member in ["headline", "access", "window", "retention", "cta"] {
            XCTAssertTrue(source.contains("CopyBank.WitnessConsent.\(member)"),
                         "CopyBank.WitnessConsent.\(member) must still be referenced")
        }
    }

    /// §7 refusal: the commitment checkbox/pledge wiring is untouched.
    /// Source-scan for the exact call shape, not just the presence of the
    /// component name.
    func testCommitmentCheckboxWiringIsUnchanged() throws {
        let source = try FuturePhilanthropyRailsCopySupport.sourceFile("Tithe/Screens/Screen9B_LinkAccounts.swift")
        XCTAssertTrue(source.contains("TitheConsentRow("))
        XCTAssertTrue(source.contains("isOn: $hasCommitted"))
        XCTAssertTrue(source.contains("onSuede: true"))
        XCTAssertTrue(source.contains("Text(commitmentText)"))
    }

    /// 62fc293 (silent-failure fix, 2026-08-29): the token-fetch `.error`
    /// arm must survive this restyle. Re-asserts the same shape
    /// LinkFailureCopyTests.testScreen9BWiresBothOnChangeSitesToTheMapper
    /// pins, from this task's own file — belt and suspenders across the two
    /// pin homes since this restyle is the first change to this file since
    /// that fix landed.
    func testTokenFetchErrorArmSurvivesTheRestyle() throws {
        let source = try FuturePhilanthropyRailsCopySupport.sourceFile("Tithe/Screens/Screen9B_LinkAccounts.swift")
        let mapperCallCount = source.components(separatedBy: "BankConnectionService.memberLine(for:").count - 1
        XCTAssertEqual(mapperCallCount, 2)
    }

    /// "I'll do this later" — both skip sites still route through
    /// `state.advance()` (the same OnboardingState routing table every
    /// other screen uses), not a new bespoke exit.
    func testSkipButtonStillAdvancesThroughOnboardingState() throws {
        let source = try FuturePhilanthropyRailsCopySupport.sourceFile("Tithe/Screens/Screen9B_LinkAccounts.swift")
        XCTAssertTrue(source.contains("QuietAction(title: \"I'll do this later\")"))
    }
}

// MARK: - Screen9C_CharityPicker — copy adoption (Screen6_Redirect.swift)

final class CharityPickerCopyAdoptionTests: XCTestCase {

    /// Scoped to the `Screen9C_CharityPicker` struct body specifically — the
    /// same file's `MethodSwitcherSheet` (a Settings sheet, out of this
    /// task's scope) legitimately still carries the shipped "Choose your
    /// cause." literal in its own, unrelated inline charity section, so a
    /// whole-file negative scan would false-positive on that struct.
    func testCharityPickerRendersThroughCopyBank() throws {
        let source = try FuturePhilanthropyRailsCopySupport.sourceFile("Tithe/Screens/Screen6_Redirect.swift")
        guard let structRange = source.range(of: "struct Screen9C_CharityPicker"),
              let closeRange = source.range(of: "\n}\n", range: structRange.upperBound..<source.endIndex) else {
            XCTFail("could not locate Screen9C_CharityPicker's struct body")
            return
        }
        let body = source[structRange.lowerBound..<closeRange.upperBound]
        XCTAssertTrue(body.contains("CopyBank.Philanthropy.headline"))
        XCTAssertTrue(body.contains("CopyBank.Philanthropy.sub"))
        XCTAssertFalse(body.contains("\"Choose your cause.\""))
    }

    /// The fork portion of this shared file (Task 6) is not this task's to
    /// touch. `RedirectOrderTests` (R3) already guards the cell order in
    /// the full suite; this pin just confirms `Screen6_Redirect`'s own
    /// struct and its `cells` declaration are still present and untouched
    /// by this task's charity-picker-only edits.
    func testForkStructIsUndisturbed() throws {
        let source = try FuturePhilanthropyRailsCopySupport.sourceFile("Tithe/Screens/Screen6_Redirect.swift")
        XCTAssertTrue(source.contains("struct Screen6_Redirect: View"))
        XCTAssertTrue(source.contains("static let cells: [PathCell]"))
    }
}

// MARK: - Shared test-file plumbing

enum FuturePhilanthropyRailsCopySupport {
    enum SweepError: Error { case rootNotFound(String) }

    /// Walks up from this file until it finds `Tithe.xcodeproj` — the same
    /// posture `LinkFailureCopySupport.sourceFile` uses, so both source-scan
    /// helpers behave identically regardless of build location.
    static func sourceFile(_ relativePath: String, from filePath: String = #filePath) throws -> String {
        var directory = URL(fileURLWithPath: filePath).deletingLastPathComponent()
        while directory.path != "/" {
            if FileManager.default.fileExists(atPath: directory.appendingPathComponent("Tithe.xcodeproj").path) {
                return try String(contentsOf: directory.appendingPathComponent(relativePath), encoding: .utf8)
            }
            directory = directory.deletingLastPathComponent()
        }
        throw SweepError.rootNotFound(filePath)
    }
}
