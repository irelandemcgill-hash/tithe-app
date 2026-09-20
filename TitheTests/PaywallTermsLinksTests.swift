import XCTest
@testable import Tithe

// MARK: - PaywallTermsLinksTests
//
// FD-130(c), landed per register §T addendum 14 ("paywall option A, P-55 yes";
// `.planning/proposals/2026-09-20-paywall-terms-links/`). TDD pins for the Release paywall's
// Terms/Privacy links (Option A — one row under the disclosure, the screen's only layout) and
// the ineligible-member disclosure (P-55, FINAL). Source-scan technique, not ViewInspector —
// this project's own established pattern (`ConvergencePinTests`, `RedesignSourceScan`), so these
// pins compile and run without a rendered `PaywallScreen` or a live `SubscriptionService`.

final class PaywallTermsLinksTests: XCTestCase {

    private func paywallSource() throws -> String {
        try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/PaywallScreen.swift")
    }

    private func flowSource() throws -> String {
        try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/Integration/RedesignPaywallFlow.swift")
    }

    // MARK: - 1 · the two links exist, verbatim, reachable

    /// *** NAMED MUTANT — delete either `Copy.terms`/`Copy.privacy` declaration, or drop the
    /// `TitheQuietTextButton(title: Copy.terms` / `Copy.privacy` call site from `legalLinksRow`:
    /// dies here. *** App Review Guideline 3.1.2 needs both reachable from the purchase screen;
    /// `PaywallView.swift:309,323` is the verbatim source, not new writing.
    func test_bothLegalLinksExistVerbatim() throws {
        let screen = RedesignSourceScan.codeOnly(try paywallSource())
        XCTAssertTrue(screen.contains(#"static let terms = "Terms of Service""#),
                      "must reuse the shipped label verbatim, not a new string")
        XCTAssertTrue(screen.contains(#"static let privacy = "Privacy Policy""#),
                      "must reuse the shipped label verbatim, not a new string")
        // One call site each — Option A's row is the screen's only layout (Option B withdrawn
        // per register §T addendum 14).
        XCTAssertEqual(screen.components(separatedBy: "title: Copy.terms").count - 1, 1,
                       "Terms must appear exactly once, in legalLinksRow")
        XCTAssertEqual(screen.components(separatedBy: "title: Copy.privacy").count - 1, 1,
                       "Privacy must appear exactly once, in legalLinksRow")
        // Composed from the existing primitive — no hand-rolled button (`CLAUDE.md`).
        XCTAssertTrue(screen.contains("TitheQuietTextButton(title: Copy.terms, action: termsAction)"))
        XCTAssertTrue(screen.contains("TitheQuietTextButton(title: Copy.privacy, action: privacyAction)"))
        // No stray option parameter — "no config for a value that never changes".
        XCTAssertFalse(screen.contains("linksLayout"), "Option B and its layout switch are withdrawn, not merely unused")
        XCTAssertFalse(screen.contains("TermsLinksLayout"), "the layout enum must be deleted, not just unreferenced")
    }

    /// *** NAMED MUTANT — gate `legalLinksRow`'s call site behind `productsAvailable` or
    /// `footnote != nil`: dies here. *** Guideline 3.1.2 wants the links even when the store is
    /// unreachable; the disclosure and the plan cards are allowed to disappear, the links are not.
    func test_legalLinksRowIsNotGatedOnProductsAvailableOrTheFootnote() throws {
        let screen = RedesignSourceScan.codeOnly(try paywallSource())
        // The call site is unconditional (Option A is the screen's only layout now): it must
        // appear as a bare statement, never behind an `if` that also names `productsAvailable`
        // or the footnote.
        let lines = screen.components(separatedBy: "\n")
        guard let callIndex = lines.firstIndex(where: { $0.trimmingCharacters(in: .whitespaces) == "legalLinksRow" }) else {
            return XCTFail("legalLinksRow call site not found as a bare (unconditional) statement")
        }
        XCTAssertFalse(lines[callIndex].contains("if "), "legalLinksRow must be an unconditional statement")
        // Scan a small window above the call for any gating condition naming productsAvailable.
        let precedingWindow = lines[max(0, callIndex - 5)..<callIndex].joined()
        XCTAssertFalse(precedingWindow.contains("if productsAvailable"),
                       "must not sit inside the productsAvailable-gated block")
    }

    /// *** NAMED MUTANT — wire `termsAction`/`privacyAction` to anything other than the two
    /// existing sheets (or drop a sheet), or wrap them in a service call: dies here. *** Sheets
    /// are the flow layer's job, not the screen's (the file's own router-only header note);
    /// `PaywallView.swift:93-101` is the exact shape being reproduced.
    func test_theFlowOpensTheExistingTermsAndPrivacySheetsAndNothingElse() throws {
        let flow = RedesignSourceScan.codeOnly(try flowSource())
        XCTAssertTrue(flow.contains("termsAction: { showTerms = true }"))
        XCTAssertTrue(flow.contains("privacyAction: { showPrivacy = true }"))
        XCTAssertTrue(flow.contains(".sheet(isPresented: $showTerms)"))
        XCTAssertTrue(flow.contains(".sheet(isPresented: $showPrivacy)"))
        XCTAssertTrue(flow.contains("TermsOfServiceView()"))
        XCTAssertTrue(flow.contains("PrivacyPolicyView()"))
    }

    // MARK: - 2 · P-55 — the ineligible disclosure

    /// *** NAMED MUTANT — remove the `guard isEligibleForTrial else { return compliance }` and
    /// always prepend "Fourteen days free.": dies here. ***
    func test_ineligibleMemberNeverReadsFourteenDaysFree() {
        let text = PaywallScreen.footnoteText(price: "$79.99", period: "a year", isEligibleForTrial: false)
        XCTAssertEqual(text, "$79.99 a year, renewing until you cancel. Cancel any time in Settings.")
        XCTAssertFalse(text.contains("Fourteen days free"))
        XCTAssertFalse(text.contains("trial"))
    }

    /// *** NAMED MUTANT — always return `compliance` regardless of eligibility (dropping the
    /// eligible branch): dies here. *** The shipped `07-DECISIONS.md` §7 sentence stays exactly
    /// as `ConvergencePinTests.testPaywallFootnoteMatchesTheComplianceRulingNotTheFrame` pins it
    /// for an eligible member — this test pins the OTHER branch of the same function.
    func test_eligibleMemberKeepsTheShippedFourteenDaysFreeSentence() {
        let text = PaywallScreen.footnoteText(price: "$9.99", period: "a month", isEligibleForTrial: true)
        XCTAssertEqual(text, "Fourteen days free. Then $9.99 a month, renewing until you cancel. Cancel any time in Settings.")
    }

    /// *** NAMED MUTANT — read `isEligibleForTrial` from anywhere other than the environment's
    /// `subscriptionService` (a hardcoded `true`, a new service call inside `PaywallScreen`):
    /// dies here. *** Money-path hard gate: `SubscriptionService.swift` is read-only; the value
    /// must travel the same input/closure seam every other flag on this screen already uses.
    func test_theFlowReadsEligibilityFromThePublishedServiceProperty() throws {
        let flow = RedesignSourceScan.codeOnly(try flowSource())
        XCTAssertTrue(flow.contains("isEligibleForTrial: subscriptionService.isEligibleForTrial"))
        let screen = RedesignSourceScan.codeOnly(try paywallSource())
        XCTAssertFalse(screen.contains("subscriptionService.isEligibleForTrial"),
                       "PaywallScreen itself must not read the service directly for this value — it takes it as a parameter")
        XCTAssertFalse(screen.contains("checkTrialEligibility"), "PaywallScreen must never call the service")
    }
}
