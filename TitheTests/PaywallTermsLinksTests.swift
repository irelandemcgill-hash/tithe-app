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

    // MARK: - 3 · Decision 1 (open) — the store-unreachable order

    /// *** NAMED MUTANT — swap `storeNotice`/`legalLinksRow` back so `legalLinksRow` sits above
    /// `storeNotice` in the body: dies here. *** The controller's recommended order for the
    /// store-unreachable state is headline, then the notice, then "Try again", then the legal
    /// links — the notice is what the member needs to read first.
    func test_storeNoticeSitsBeforeLegalLinksRowInTheBody() throws {
        let screen = RedesignSourceScan.codeOnly(try paywallSource())
        let lines = screen.components(separatedBy: "\n").map { $0.trimmingCharacters(in: .whitespaces) }
        guard let noticeIndex = lines.firstIndex(where: { $0 == "storeNotice" }) else {
            return XCTFail("storeNotice call site not found as a bare statement")
        }
        guard let linksIndex = lines.firstIndex(where: { $0 == "legalLinksRow" }) else {
            return XCTFail("legalLinksRow call site not found as a bare statement")
        }
        XCTAssertLessThan(noticeIndex, linksIndex,
                          "storeNotice must sit before legalLinksRow so the unreachable state reads notice-first")
    }

    /// *** NAMED MUTANT — gate `storeNotice`'s `@ViewBuilder` body so it draws something even
    /// when `productsAvailable` is `true`: dies here (would make the reorder visible in the
    /// normal state). *** Proven with `cmp` in the branch's own captures
    /// (`.planning/proposals/2026-09-20-paywall-open-decisions/captures/README.md`); this pin
    /// guards the source-level reason that holds — the notice view draws nothing at all when
    /// products are available.
    func test_storeNoticeDrawsNothingWhenProductsAreAvailable() throws {
        let screen = RedesignSourceScan.codeOnly(try paywallSource())
        XCTAssertTrue(screen.contains("if !productsAvailable {"),
                      "storeNotice's whole body must be gated on !productsAvailable so the reorder is invisible in the normal state")
    }

    // MARK: - 4 · Decision 2 (open) — the ineligible-member headline and CTA

    /// *** NAMED MUTANT — drop the `guard !isEligibleForTrial else { return Copy.headline }` (or
    /// its CTA counterpart) so an eligible member's copy changes too: dies here. *** Both FINAL
    /// strings are untouched for the member who is actually eligible for the trial.
    func test_eligibleMemberKeepsTheFinalHeadlineAndCTA() {
        XCTAssertEqual(PaywallScreen.headlineText(isEligibleForTrial: true, productsAvailable: true), "Fourteen days, then you decide.")
        XCTAssertEqual(PaywallScreen.ctaText(isEligibleForTrial: true, productsAvailable: true), "Start the trial")
        // Also true with the debug flag set — eligibility, not the flag, governs.
        XCTAssertEqual(PaywallScreen.headlineText(isEligibleForTrial: true, productsAvailable: true, debugCandidateB: true), "Fourteen days, then you decide.")
        XCTAssertEqual(PaywallScreen.ctaText(isEligibleForTrial: true, productsAvailable: true, debugCandidateB: true), "Start the trial")
    }

    /// *** NAMED MUTANT — for an ineligible member with the store reachable, fall back to
    /// `Copy.headline`/`Copy.cta` (the trial wording) instead of the P-58a/P-59a proposed pair:
    /// dies here. *** This is the branch's DEFAULT for a member the store has actually answered
    /// "no" to — reached with no debug flag at all.
    func test_ineligibleMemberDefaultsToTheProposedCandidateA() {
        let headline = PaywallScreen.headlineText(isEligibleForTrial: false, productsAvailable: true)
        let cta = PaywallScreen.ctaText(isEligibleForTrial: false, productsAvailable: true)
        XCTAssertEqual(headline, "Choose your plan.")
        XCTAssertEqual(cta, "Subscribe")
        XCTAssertFalse(headline.contains("trial"))
        XCTAssertFalse(cta.lowercased().contains("trial"))
    }

    /// Candidate (b) — reachable only when `debugCandidateB` is explicitly `true`.
    func test_ineligibleMemberReadsCandidateBOnlyWhenTheDebugFlagIsSet() {
        let headline = PaywallScreen.headlineText(isEligibleForTrial: false, productsAvailable: true, debugCandidateB: true)
        let cta = PaywallScreen.ctaText(isEligibleForTrial: false, productsAvailable: true, debugCandidateB: true)
        XCTAssertEqual(headline, "Tithe, by the month or the year.")
        XCTAssertEqual(cta, "Continue")
    }

    /// *** NAMED MUTANT (fix round 1, HIGH) — drop the `productsAvailable` condition from either
    /// `guard` (so `isEligibleForTrial == false` alone draws the proposed pair): dies here. ***
    /// `SubscriptionService.checkTrialEligibility()` (`SubscriptionService.swift:208-219`) can
    /// only ever set `isEligibleForTrial` TRUE by looping over loaded `products`; with the store
    /// unreachable that loop never runs and `isEligibleForTrial` sits at its `false` default
    /// (`SubscriptionService.swift:127`). `false` there means UNKNOWN, not "no" — a genuinely
    /// eligible member hitting a bad connection must still read the FINAL trial wording, exactly
    /// like `footnote`'s own `guard productsAvailable else { return nil }` already protects.
    func test_unreachableStoreKeepsTheFinalHeadlineAndCTAEvenWhenTheEligibilityFlagIsFalse() {
        let headline = PaywallScreen.headlineText(isEligibleForTrial: false, productsAvailable: false)
        let cta = PaywallScreen.ctaText(isEligibleForTrial: false, productsAvailable: false)
        XCTAssertEqual(headline, "Fourteen days, then you decide.")
        XCTAssertEqual(cta, "Start the trial")
        // Also true with the debug candidate flag set — an unknown eligibility state overrides it.
        XCTAssertEqual(PaywallScreen.headlineText(isEligibleForTrial: false, productsAvailable: false, debugCandidateB: true), "Fourteen days, then you decide.")
        XCTAssertEqual(PaywallScreen.ctaText(isEligibleForTrial: false, productsAvailable: false, debugCandidateB: true), "Start the trial")
    }

    /// *** NAMED MUTANT — add `debugHeadlineCandidateB` (or any candidate-B switch) to
    /// `PaywallScreen`'s `init(...)` parameter list: dies here. *** The (b) pair is reachable
    /// only through a direct property assignment from `DebugScreenRouter` (itself entirely
    /// `#if DEBUG`), never a production parameter.
    func test_candidateBHasNoProductionParameter() throws {
        let screen = RedesignSourceScan.codeOnly(try paywallSource())
        guard let initStart = screen.range(of: "init(") else {
            return XCTFail("PaywallScreen init not found")
        }
        guard let initEnd = screen.range(of: ") {", range: initStart.upperBound..<screen.endIndex) else {
            return XCTFail("PaywallScreen init's closing paren not found")
        }
        let initParams = screen[initStart.upperBound..<initEnd.lowerBound]
        XCTAssertFalse(initParams.contains("debugHeadlineCandidateB"),
                       "the candidate-B switch must never be an init parameter")
        XCTAssertFalse(initParams.contains("Candidate"),
                       "no candidate-selection parameter of any name belongs in the init")
    }

    /// *** NAMED MUTANT (fix round 2) — revert `Text(resolvedHeadline)` to `Text(Copy.headline)`,
    /// or `TithePillButton(resolvedCTA, ...)` to `TithePillButton(Copy.cta, ...)`: dies here. ***
    /// None of the behavioural pins above render `body`, so nothing else in this file would
    /// notice the drawn screen quietly reverting to the two FINAL constants for every member.
    func test_bodyAndCTADrawTheResolvedHeadlineAndCTANotTheRawConstants() throws {
        let screen = RedesignSourceScan.codeOnly(try paywallSource())
        XCTAssertTrue(screen.contains("Text(resolvedHeadline)"),
                      "the headline Text must read the resolved (eligibility-aware) value")
        XCTAssertTrue(screen.contains("TithePillButton(resolvedCTA, enabled: isPrimaryEnabled)"),
                      "the CTA pill must read the resolved (eligibility-aware) value")
        XCTAssertFalse(screen.contains("Text(Copy.headline)"),
                       "the raw FINAL constant must never be drawn directly")
        XCTAssertFalse(screen.contains("TithePillButton(Copy.cta"),
                       "the raw FINAL constant must never be drawn directly")
    }
}
