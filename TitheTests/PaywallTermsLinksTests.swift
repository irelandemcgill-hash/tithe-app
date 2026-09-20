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
        // D15 (UX audit 2026-09-20) added a trailing `hitInset*:` argument to each call site
        // (a hit-test-only fix, see `test_legalLinksHitAreasClearAnEightPointGap`) — checked
        // here as a prefix, since the exact inset value is that test's own concern.
        XCTAssertTrue(screen.contains("TitheQuietTextButton(title: Copy.terms, action: termsAction,"))
        XCTAssertTrue(screen.contains("TitheQuietTextButton(title: Copy.privacy, action: privacyAction,"))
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

    // MARK: - 5 · §T addendum 15 — notice first (FD-135(a))

    /// *** NAMED MUTANT — swap `storeNotice`/`legalLinksRow` back so `legalLinksRow` sits above
    /// `storeNotice` in the body: dies here. *** Founder ruling, verbatim: "notice first" — the
    /// unreachable state reads headline, then the notice a member actually needs to read, then
    /// "Try again", then the legal links.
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

    /// Guards the reason the reorder above is invisible in the normal state — `storeNotice`'s
    /// whole body must stay gated on `!productsAvailable`.
    func test_storeNoticeDrawsNothingWhenProductsAreAvailable() throws {
        let screen = RedesignSourceScan.codeOnly(try paywallSource())
        XCTAssertTrue(screen.contains("if !productsAvailable {"),
                      "storeNotice's whole body must be gated on !productsAvailable so the reorder is invisible in the normal state")
    }

    // MARK: - 6 · §T addendum 15 — P-58a / P-59a FINAL

    /// *** NAMED MUTANT — drop the `!isEligibleForTrial` guard (or return the no-trial pair
    /// unconditionally) so an eligible member reads "Subscribe": dies here. *** P-58a/P-59a are
    /// FINAL only for a member the store has actually answered "no" to.
    func test_eligibleMemberKeepsTheFinalHeadlineAndCTA() {
        XCTAssertEqual(PaywallScreen.headlineText(isEligibleForTrial: true, productsAvailable: true), "Fourteen days, then you decide.")
        XCTAssertEqual(PaywallScreen.ctaText(isEligibleForTrial: true, productsAvailable: true), "Start the trial")
    }

    /// The branch's only path to P-58a/P-59a: a member the store has answered, and answered "no".
    func test_ineligibleMemberWithProductsLoadedReadsP58aP59a() {
        let headline = PaywallScreen.headlineText(isEligibleForTrial: false, productsAvailable: true)
        let cta = PaywallScreen.ctaText(isEligibleForTrial: false, productsAvailable: true)
        XCTAssertEqual(headline, "Choose your plan.")
        XCTAssertEqual(cta, "Subscribe")
        XCTAssertFalse(headline.contains("trial"))
        XCTAssertFalse(cta.lowercased().contains("trial"))
    }

    /// *** NAMED MUTANT — drop the `productsAvailable` half of the guard (so
    /// `isEligibleForTrial == false` alone draws the no-trial pair): dies here. ***
    /// `SubscriptionService.checkTrialEligibility()` (`SubscriptionService.swift:208-219`) can
    /// only ever set `isEligibleForTrial` TRUE by looping over loaded `products`; with the store
    /// unreachable that loop never runs and `isEligibleForTrial` sits at its `false` default
    /// (`SubscriptionService.swift:127`) — UNKNOWN, not "no". A genuinely eligible member hitting
    /// a bad connection must still read the FINAL trial wording.
    func test_unreachableStoreKeepsTheFinalHeadlineAndCTAEvenWhenTheEligibilityFlagIsFalse() {
        XCTAssertEqual(PaywallScreen.headlineText(isEligibleForTrial: false, productsAvailable: false), "Fourteen days, then you decide.")
        XCTAssertEqual(PaywallScreen.ctaText(isEligibleForTrial: false, productsAvailable: false), "Start the trial")
    }

    /// *** NAMED MUTANT — revert `Text(resolvedHeadline)` to `Text(Copy.headline)`, or
    /// `TithePillButton(resolvedCTA, ...)` to `TithePillButton(Copy.cta, ...)`: dies here. ***
    /// None of the behavioural pins above render `body`, so nothing else in this file would
    /// notice the drawn screen quietly reverting to the two FINAL constants for every member.
    func test_bodyAndCTADrawTheResolvedHeadlineAndCTANotTheRawConstants() throws {
        let screen = RedesignSourceScan.codeOnly(try paywallSource())
        XCTAssertTrue(screen.contains("Text(resolvedHeadline)"),
                      "the headline Text must read the resolved (eligibility-aware) value")
        XCTAssertTrue(screen.contains("TithePillButton(resolvedCTA, enabled:"),
                      "the CTA pill must read the resolved (eligibility-aware) value")
        XCTAssertFalse(screen.contains("Text(Copy.headline)"),
                       "the raw FINAL constant must never be drawn directly")
        XCTAssertFalse(screen.contains("TithePillButton(Copy.cta"),
                       "the raw FINAL constant must never be drawn directly")
    }

    // MARK: - 7 · §T addendum 15 — combined truth table (one-product + notice-first + P-58a/P-59a)

    /// (a) both products loaded, eligible: final strings, two cards.
    @MainActor
    func test_truthTable_bothProductsEligible() {
        XCTAssertEqual(PaywallScreen.headlineText(isEligibleForTrial: true, productsAvailable: true), "Fourteen days, then you decide.")
        XCTAssertEqual(PaywallScreen.ctaText(isEligibleForTrial: true, productsAvailable: true), "Start the trial")
        XCTAssertEqual(RedesignPlan.visiblePlans(loadedProductIDs: [RedesignPlan.annual.productID, RedesignPlan.monthly.productID]),
                       [.annual, .monthly])
    }

    /// (b) both products loaded, not eligible: P-58a/P-59a, P-55 disclosure (compliance only, no
    /// "Fourteen days free").
    func test_truthTable_bothProductsIneligible() {
        XCTAssertEqual(PaywallScreen.headlineText(isEligibleForTrial: false, productsAvailable: true), "Choose your plan.")
        XCTAssertEqual(PaywallScreen.ctaText(isEligibleForTrial: false, productsAvailable: true), "Subscribe")
        let disclosure = PaywallScreen.footnoteText(price: "$79.99", period: "a year", isEligibleForTrial: false)
        XCTAssertEqual(disclosure, "$79.99 a year, renewing until you cancel. Cancel any time in Settings.")
    }

    /// (c) one product loaded, not eligible: P-58a/P-59a, one card, its own disclosure, pill
    /// enabled for the plan that IS visible.
    @MainActor
    func test_truthTable_oneProductIneligible() {
        XCTAssertEqual(PaywallScreen.headlineText(isEligibleForTrial: false, productsAvailable: true), "Choose your plan.")
        XCTAssertEqual(PaywallScreen.ctaText(isEligibleForTrial: false, productsAvailable: true), "Subscribe")
        XCTAssertEqual(RedesignPlan.visiblePlans(loadedProductIDs: [RedesignPlan.monthly.productID]), [.monthly])
        XCTAssertTrue(PaywallScreen.footnoteVisible(productsAvailable: true, selection: .monthly, visiblePlans: [.monthly]))
        XCTAssertTrue(PaywallScreen.primaryEnabled(isPrimaryEnabled: true, selection: .monthly, visiblePlans: [.monthly]))
    }

    /// (d) store unreachable: final strings, no cards, pill disabled — the caller's own
    /// "no product available" flag (`isPrimaryEnabled`'s own doc comment) governs the pill.
    @MainActor
    func test_truthTable_unreachable() {
        XCTAssertEqual(PaywallScreen.headlineText(isEligibleForTrial: false, productsAvailable: false), "Fourteen days, then you decide.")
        XCTAssertEqual(PaywallScreen.ctaText(isEligibleForTrial: false, productsAvailable: false), "Start the trial")
        XCTAssertEqual(RedesignPlan.visiblePlans(loadedProductIDs: []), [])
        XCTAssertFalse(PaywallScreen.primaryEnabled(isPrimaryEnabled: false, selection: .annual, visiblePlans: []))
    }

    // MARK: - 8 · D15 (UX audit 2026-09-20) — the two legal links touch at 0pt

    /// `legalLinksRow`'s `HStack(spacing: 0)` sat two `TitheQuietTextButton`s directly adjacent
    /// — their hit areas touched with no gap. Fixed with a net-zero hit-test INSET (the mirror
    /// of `AuditContentBlocks.ratingPill`'s enlargement idiom): each button pulls its own
    /// tappable region in by `Metrics.legalLinksHitInset` on the touching edge only, so the
    /// combined dead zone between the two hit boxes is `2 * legalLinksHitInset`, while the
    /// drawn text and its 18pt padding (`TitheQuietTextButton.Metrics.horizontalPadding`) never
    /// move — the inset modifiers cancel to net zero before layout.
    ///
    /// *** NAMED MUTANT (D15-legal-links-gap) — drop `hitInsetTrailing:`/`hitInsetLeading:`
    ///     from the two call sites in `legalLinksRow`: dies here. ***
    func test_legalLinksHitAreasClearAnEightPointGap() throws {
        let screen = RedesignSourceScan.codeOnly(try paywallSource())
        // `Metrics` is private to `PaywallScreen`, so the value is read off its own
        // declaration rather than referenced directly.
        guard let insetMatch = screen.range(of: #"static let legalLinksHitInset: CGFloat = (\d+(?:\.\d+)?)"#, options: .regularExpression) else {
            return XCTFail("legalLinksHitInset not declared")
        }
        let insetValue = try XCTUnwrap(Double(screen[insetMatch].split(separator: "=").last!.trimmingCharacters(in: .whitespaces)))
        XCTAssertGreaterThanOrEqual(2 * insetValue, 8,
                                    "the combined dead zone between the two hit boxes must reach at least 8pt")
        XCTAssertTrue(screen.contains(
            "TitheQuietTextButton(title: Copy.terms, action: termsAction, hitInsetTrailing: Metrics.legalLinksHitInset)"),
            "Terms of Service must inset its OWN trailing (touching) edge only")
        XCTAssertTrue(screen.contains(
            "TitheQuietTextButton(title: Copy.privacy, action: privacyAction, hitInsetLeading: Metrics.legalLinksHitInset)"),
            "Privacy Policy must inset its OWN leading (touching) edge only")
        // The row itself, and each button's own drawn padding, are untouched — nothing about
        // the VISUAL layout changes, only the invisible hit-test region.
        XCTAssertTrue(screen.contains("HStack(spacing: 0) {"), "the row's own zero spacing is unchanged (the fix is hit-test only)")

        let component = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Components/Redesign/AuditContentBlocks.swift"))
        XCTAssertTrue(component.contains("var hitInsetLeading: CGFloat = 0"), "must default to zero — every other call site is unaffected")
        XCTAssertTrue(component.contains("var hitInsetTrailing: CGFloat = 0"), "must default to zero — every other call site is unaffected")
        // The net-zero triple, in order: negative padding (both edges) before contentShape,
        // the matching positive padding after. Fix round 2 (found by the task's own `cmp`
        // check against the `paywall` fixture): this chain must be CONDITIONAL on a nonzero
        // inset, not unconditional-at-zero — an unconditional `.contentShape` still forces
        // SwiftUI's offscreen compositing path and measurably perturbed "Restore purchases"'s
        // anti-aliasing even though it sets neither `hitInset*` value.
        XCTAssertTrue(component.contains("if hitInsetLeading > 0 || hitInsetTrailing > 0 {"),
                      "the hit-inset chain must be skipped entirely when both insets are zero")
        guard let structRange = component.range(of: "private func hitInset(_ content: some View) -> some View {") else {
            return XCTFail("TitheQuietTextButton.hitInset(_:) not found")
        }
        let body = component[structRange.upperBound...].prefix(1400)
        XCTAssertTrue(body.contains(".padding(.leading, -hitInsetLeading)"))
        XCTAssertTrue(body.contains(".padding(.trailing, -hitInsetTrailing)"))
        XCTAssertTrue(body.contains(".contentShape(Rectangle())"))
        XCTAssertTrue(body.contains(".padding(.leading, hitInsetLeading)"))
        XCTAssertTrue(body.contains(".padding(.trailing, hitInsetTrailing)"))
        // The negative pair must appear BEFORE contentShape, and the positive pair AFTER —
        // reversed, this would ENLARGE the hit area instead of shrinking it.
        guard let negLeading = body.range(of: ".padding(.leading, -hitInsetLeading)"),
              let shapeRange = body.range(of: ".contentShape(Rectangle())"),
              let posLeading = body.range(of: ".padding(.leading, hitInsetLeading)") else {
            return XCTFail("triple not found in expected shape")
        }
        XCTAssertLessThan(negLeading.lowerBound, shapeRange.lowerBound, "the inset must apply BEFORE contentShape captures it")
        XCTAssertLessThan(shapeRange.lowerBound, posLeading.lowerBound, "the compensating padding must apply AFTER contentShape")
        // The drawn frame (text position) is untouched: horizontalPadding still sits before
        // the insets, unconditional, same token as always.
        XCTAssertTrue(component.contains(".padding(.horizontal, Metrics.horizontalPadding)"),
                      "the drawn text's own padding must be unchanged")
    }

    // MARK: - 9 · D12 (UX audit 2026-09-20) — disabled looks identical to enabled

    /// `TitheQuietTextButton` never read `\.isEnabled`, so `PaywallScreen`'s "Restore
    /// purchases" (`.disabled(!isRestoreEnabled)`) and "Try again" (`.disabled(isRetrying)`)
    /// drew the exact same ink whether tappable or not. Fixed by reading the environment and
    /// dropping to `TitheOpacity.faint` (0.58) — the existing rung one step below the enabled
    /// `TitheOpacity.soft` (0.66) this button already used — rather than inventing a new value.
    ///
    /// *** NAMED MUTANT (D12-quiet-button-disabled-ink) — read `TitheOpacity.soft`
    ///     unconditionally again (drop the `isEnabled` branch): dies here. ***
    func test_quietTextButtonDimsWhenDisabled() throws {
        let component = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Components/Redesign/AuditContentBlocks.swift"))
        guard let structRange = component.range(of: "struct TitheQuietTextButton") else {
            return XCTFail("TitheQuietTextButton not found")
        }
        let nextStructStart = component.range(of: "\nstruct ", range: structRange.upperBound..<component.endIndex)?.lowerBound ?? component.endIndex
        let body = component[structRange.upperBound..<nextStructStart]

        XCTAssertTrue(body.contains("@Environment(\\.isEnabled) private var isEnabled"),
                      "the button must read the environment's own enabled state")
        XCTAssertTrue(body.contains("isEnabled ? TitheOpacity.soft : TitheOpacity.faint"),
                      "disabled ink must drop to the existing faint rung, not a new value")
        // "Restore purchases" and "Try again" already carry `.disabled(...)` — this pin
        // confirms the primitive they use now actually reads it.
        let screen = RedesignSourceScan.codeOnly(try paywallSource())
        XCTAssertTrue(screen.contains("TitheQuietTextButton(title: Copy.restore, action: restoreAction)\n                .disabled(!isRestoreEnabled)"))
        XCTAssertTrue(screen.contains(".disabled(isRetrying)"))
    }
}
