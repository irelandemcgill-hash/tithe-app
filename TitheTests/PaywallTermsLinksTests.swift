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

    // MARK: - 3 · FD-129(a) — the App Store returns only one of the two subscriptions
    //
    // Realistic while one is still "Waiting for Review"/"Missing Metadata": the product list is
    // non-empty (not the store-unreachable state), but the missing plan's card quoted
    // `plan.fallbackPrice` (a constant, not a price the App Store gave us) and, if selected, its
    // CTA silently returned `.cancelled` (`PaywallLiveBridge.purchase`'s `guard let product =
    // service.products.first(...) else { return .cancelled }`). Fix: a card is drawn — and can
    // be selected — only for a plan whose product has actually loaded.

    /// *** NAMED MUTANT (card-drawn-for-missing-product) — drop the `loadedProductIDs.contains`
    ///     filter (return `allCases` unconditionally): dies here. ***
    @MainActor
    func test_visiblePlansOnlyIncludesLoadedProducts() {
        XCTAssertEqual(
            RedesignPlan.visiblePlans(loadedProductIDs: [RedesignPlan.annual.productID, RedesignPlan.monthly.productID]),
            [.annual, .monthly], "both load: both cards, pinned order")
        XCTAssertEqual(RedesignPlan.visiblePlans(loadedProductIDs: [RedesignPlan.annual.productID]),
                       [.annual], "only Annual's product loaded: only the Annual card")
        XCTAssertEqual(RedesignPlan.visiblePlans(loadedProductIDs: [RedesignPlan.monthly.productID]),
                       [.monthly], "only Monthly's product loaded: only the Monthly card")
        XCTAssertEqual(RedesignPlan.visiblePlans(loadedProductIDs: []), [],
                       "neither loaded: no cards (the store-unreachable/pre-load state)")
    }

    /// *** NAMED MUTANT (selection-left-on-missing-plan) — return `current` unconditionally
    ///     (drop the `visible.contains` check): dies here. *** A member must never be left with
    ///     the missing plan selected — its card is not drawn and its CTA would silently cancel.
    func test_resolvedSelectionMovesOffAMissingPlan() {
        XCTAssertEqual(RedesignPlan.resolvedSelection(current: .annual, visible: [.annual, .monthly]), .annual,
                       "present: selection is untouched")
        XCTAssertEqual(RedesignPlan.resolvedSelection(current: .annual, visible: [.monthly]), .monthly,
                       "Annual is preselected by default but only Monthly loaded: selection moves to Monthly")
        XCTAssertEqual(RedesignPlan.resolvedSelection(current: .monthly, visible: [.annual]), .annual,
                       "same the other way")
        XCTAssertEqual(RedesignPlan.resolvedSelection(current: .annual, visible: []), .annual,
                       "nothing visible: nothing to move to; the screen draws no cards either way")
    }

    /// *** NAMED MUTANT (fallback-reaches-disclosure) — guard on `productsAvailable` alone
    ///     (drop the `visiblePlans.contains(selection)` half): dies here. *** `productsAvailable`
    ///     stays `true` for the instant before the first fetch resolves AND for the
    ///     one-of-two-products case — neither means the SELECTED plan's product has loaded, and
    ///     `priceLabel(for:)` falls back to `plan.fallbackPrice` when it hasn't.
    func test_footnoteNeverDrawsWhenTheSelectedPlansProductHasNotLoaded() {
        XCTAssertTrue(PaywallScreen.footnoteVisible(productsAvailable: true, selection: .annual, visiblePlans: [.annual, .monthly]))
        XCTAssertTrue(PaywallScreen.footnoteVisible(productsAvailable: true, selection: .monthly, visiblePlans: [.monthly]),
                      "one-product case: the footnote may still quote the ONE loaded product")
        XCTAssertFalse(PaywallScreen.footnoteVisible(productsAvailable: true, selection: .annual, visiblePlans: [.monthly]),
                       "selection points at the missing plan: no footnote, no fallback price")
        XCTAssertFalse(PaywallScreen.footnoteVisible(productsAvailable: true, selection: .annual, visiblePlans: []),
                       "the pre-load instant: nothing loaded yet, no footnote")
        XCTAssertFalse(PaywallScreen.footnoteVisible(productsAvailable: false, selection: .annual, visiblePlans: [.annual, .monthly]),
                       "store-unreachable stays store-unreachable")
    }

    /// The card block reads `visiblePlans`, never `RedesignPlan.allCases` unconditionally — the
    /// source-level tripwire for `card-drawn-for-missing-product` at the actual call site (the
    /// behavioural pin above tests the pure filter; this pins that the screen actually calls it).
    func test_thePlansBlockDrawsOnlyVisiblePlans() throws {
        let screen = RedesignSourceScan.codeOnly(try paywallSource())
        XCTAssertTrue(screen.contains("TithePlansBlock(plans: visiblePlans, selection: $selection, priceLabel: priceLabel)"),
                      "the plans block must draw only the plans a live product backs")
        XCTAssertFalse(screen.contains("TithePlansBlock(plans: RedesignPlan.allCases"),
                       "must not fall back to drawing every case regardless of what loaded")
    }

    // MARK: - 4 · review fix round 1 (2026-09-20) — the pill enforced, not timing-dependent

    /// *** NAMED MUTANT (pill-enabled-for-missing-plan) — drop the `visiblePlans.contains`
    ///     term (return `isPrimaryEnabled` unconditionally): dies here. *** `isPrimaryEnabled`
    ///     alone is the caller's own "a product loaded, nothing in flight" flag — it says nothing
    ///     about whether the SELECTED plan is one of the loaded ones. Correctness must not rely
    ///     on `.onChange(of: visiblePlans)` having already run and moved `selection` off a plan
    ///     that just stopped being visible; the pill enforces it directly.
    func test_primaryEnabledRequiresTheSelectedPlanToBeVisible() {
        XCTAssertTrue(PaywallScreen.primaryEnabled(isPrimaryEnabled: true, selection: .annual, visiblePlans: [.annual, .monthly]),
                      "selected and visible: live")
        XCTAssertFalse(PaywallScreen.primaryEnabled(isPrimaryEnabled: true, selection: .annual, visiblePlans: [.monthly]),
                       "selected but not (yet) visible: disabled, never a silent cancel")
        XCTAssertFalse(PaywallScreen.primaryEnabled(isPrimaryEnabled: true, selection: .annual, visiblePlans: []),
                       "nothing visible: disabled")
        XCTAssertFalse(PaywallScreen.primaryEnabled(isPrimaryEnabled: false, selection: .annual, visiblePlans: [.annual, .monthly]),
                       "the caller's own flag still governs when the selected plan IS visible")
    }

    /// The pill reads this static, not `isPrimaryEnabled` bare — the source-level tripwire
    /// pairing the behavioural pin above with the actual call site.
    func test_thePillCallsPrimaryEnabled() throws {
        let screen = RedesignSourceScan.codeOnly(try paywallSource())
        XCTAssertTrue(screen.contains("enabled: Self.primaryEnabled(isPrimaryEnabled: isPrimaryEnabled, selection: selection, visiblePlans: visiblePlans)"),
                      "the pill must be enabled through the enforced static, not the bare flag")
    }

    /// *** NAMED MUTANT (onchange-deleted) — delete the `.onChange(of: visiblePlans)` modifier
    ///     (or stop passing `current: selection`/the new list to `resolvedSelection`): dies here.
    ///     *** A late-arriving product list (the second subscription clearing review after this
    ///     screen has already rendered) must still move `selection` off a plan that just
    ///     disappeared — this is the ONLY place that re-runs the resolution after the view's
    ///     first appearance (`@State`'s own `initialValue` is honoured once, at `init`).
    func test_theOnChangeModifierKeepsSelectionResolvedAgainstTheLatestVisiblePlans() throws {
        let screen = RedesignSourceScan.codeOnly(try paywallSource())
        guard let onChangeRange = screen.range(of: ".onChange(of: visiblePlans)") else {
            return XCTFail("the visiblePlans onChange modifier is missing")
        }
        let after = String(screen[onChangeRange.upperBound...].prefix(200))
        XCTAssertTrue(after.contains("RedesignPlan.resolvedSelection(current: selection, visible: newVisible)"),
                      "must re-resolve off the CURRENT selection against the NEW visible list, not recompute from initialSelection")
    }

    /// Companion to `test_resolvedSelectionMovesOffAMissingPlan`'s own "present: selection is
    /// untouched" case, made explicit as its own assertion per the review: a current selection
    /// that IS visible must never move, so a late-arriving second product cannot yank a member's
    /// own choice out from under them.
    func test_resolvedSelectionNeverMovesAChoiceThatIsStillVisible() {
        XCTAssertEqual(RedesignPlan.resolvedSelection(current: .monthly, visible: [.annual, .monthly]), .monthly,
                       "the member chose Monthly; Annual's product arriving late must not move them back")
        XCTAssertEqual(RedesignPlan.resolvedSelection(current: .annual, visible: [.annual]), .annual,
                       "already the only visible plan: untouched")
    }
}
