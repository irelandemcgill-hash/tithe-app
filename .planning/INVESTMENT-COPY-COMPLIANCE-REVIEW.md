# Tithe — Investment-Destination Copy Compliance Review

**Prepared:** 2026-06-05  
**Prepared by:** tithe-legal-compliance agent  
**Scope:** Investment/savings destination framing across App Store listing and all in-app copy surfaces  
**Governing constraint:** Verbal attorney guidance (2026-06-05) — permissible so long as Tithe does not advise on stock picks or directly invest into specific funds. Copy must avoid: investment advice, securities/fund recommendations, returns/growth/performance implications, and any suggestion that Tithe places trades or manages investments.

**DISCLAIMER — READ BEFORE ACTING ON THIS DOCUMENT**

This document was produced by an AI agent. It is not legal advice. It is not the work of a licensed attorney, registered investment adviser, securities lawyer, or compliance officer. Every flagged item, every "compliant rewrite," and the tagline assessment are drafts intended to scope work for qualified counsel and your team's internal review. Do not treat any item here as cleared or "compliant" until a licensed attorney has reviewed and confirmed it in writing. This memo is especially not a substitute for the written confirmation from counsel identified in COUNSEL-HANDOFF.md item #10.

---

## 1. Line-by-Line Flag Table

The table below covers every surface where investment-, savings-, returns-, or growth-related copy appears. Severity ratings are:

- **HIGH** — directly implicates the attorney's guardrail; change before launch regardless of counsel outcome
- **MEDIUM** — plausibly within the guardrail but creates unnecessary exposure; change is low-cost and advisable
- **LOW** — technically fine but worth a flag for consistency

| # | Location (file + reference) | Current Text | Risk Type | Severity | Recommended Rewrite |
|---|---|---|---|---|---|
| 1 | `Tithe/OnboardingState.swift` line 23 — `DestinationType.investments.subtitle` | `"Grow your future."` | Returns/growth implication — "grow" implies appreciation of value, which is performance language even without a specific number | **HIGH** | `"A transfer to your brokerage account."` or `"Redirected to your own brokerage account."` |
| 2 | `Tithe/OnboardingState.swift` line 47 — `TitheMethod.future.subtitle` | `"A deposit into the life you're building."` | Borderline — "building" implies incremental accumulation/growth. In isolation this is closer to aspirational lifestyle language than investment-performance language, but it modifies the `.future` method which now encompasses brokerage accounts | **MEDIUM** | `"A transfer to the account you're building toward."` or keep as-is and let counsel confirm. The phrase does not name securities, returns, or appreciation; the risk is contextual rather than facial. |
| 3 | `Tithe/OnboardingState.swift` line 49 — `TitheMethod.wellbeing.subtitle` | `"An investment in the body that carries you."` | The word "investment" here is plainly metaphorical (health/body, not financial). No securities or financial-performance implication present. | Fine in isolation — flag only because "investment" appears in a financial app where a regulator or reviewer scanning for the word may note it. | No rewrite required. Flag for counsel awareness only. |
| 4 | `Tithe/Utilities/CopyBank.swift` line 58 — `blockScreenGreetings` pool | `"Silence has a return on investment."` | Returns implication — "return on investment" is investment-performance language. Appears on the active-session block screen where the user who chose the brokerage destination will see it. In context, the phrase is clearly metaphorical (attention, not money), but it is idiomatic financial-return language inside a financial app. | **MEDIUM** | `"Silence has a cost. And a payoff."` or `"Silence compounds."` or remove from pool. The metaphorical intent is clear to humans but the phrase is load-bearing financial vocabulary. |
| 5 | `Tithe/Screens/Paywall/UpsellModalView.swift` lines 54-56 — `closingTagline` computed property | `"That's $[amount] invested in your future."` | Returns/performance implication — "invested" implies the money placed a trade or is earning a return. This is the highest-risk string in the codebase because it (a) states a specific dollar amount, (b) uses "invested" (a financial-performance verb), and (c) appears in a conversion-critical paywall moment where the persuasive intent is explicit. | **HIGH** | `"That's $[amount] redirected to your own account."` or `"That's $[amount] moved to your future account."` or `"That's $[amount] transferred to yourself."` |
| 6 | `Tithe/Screens/Screen6_Redirect.swift` lines 21-22 — `.future` card copy | Title: `"To your future self."` / Subtitle: `"The money you would have spent distracted, redirected to savings."` | The title is aspirational but does not imply returns or advice. The subtitle says "redirected to savings" — accurate for the savings sub-path but incomplete for users who select the investments destination, since the destination choice has not been made yet at this screen. The word "savings" will display to users who ultimately choose brokerage. | **MEDIUM** (accuracy gap, not advice risk) | Subtitle: `"The money you would have spent distracted, redirected to your own account."` This is accurate for both sub-paths. Alternatively, after Screen 6 the destination choice is made on Screen 9B, so the Screen 6 subtitle could say "redirected to the account you choose" — flagging the gap for counsel and the CMO. |
| 7 | `Tithe/Screens/Screen9B_LinkAccounts.swift` line 143 — destination card label | `"Investments"` (the card label for the investments destination type) | Label only — no advice or returns language present. "Investments" names the account type the user is pointing to. This is a functional descriptor. | Fine — no change required from a compliance standpoint. Counsel should confirm that naming the account type "Investments" does not by itself constitute investment-category advice. |
| 8 | `Tithe/Screens/Screen9B_LinkAccounts.swift` lines 564 / `SettingsView.swift` line 538 — destination link error | `"We couldn't set up transfers to that account. For investments, connect your brokerage's cash or spending account (the one with a routing and account number), or choose savings instead."` | Functional error copy. Does not imply advice or returns. Correctly distinguishes ACH-capable cash accounts from non-routable holding accounts. | Fine — no compliance risk. Correct user guidance. |
| 9 | `Tithe/Screens/LedgerView.swift` lines 560-561 — `destinationText` | `"to your savings"` | This hardcodes "savings" for all `.future` method records, including users who chose the investments destination. The ledger record will read "$X moved to savings" for a brokerage transfer. | Not an advice/returns risk. An accuracy gap — the record misidentifies the destination account type for investments users. | `"to your \(destinationType.label) account"` or equivalent dynamic string. Flag for engineering alongside Screen 6 fix. |
| 10 | `Tithe/Screens/LedgerView.swift` line 201 — `showFulfilledToast` | `"$[amount] moved to savings."` | Same accuracy gap as row 9 — hardcoded "savings" for the toast regardless of whether the destination is brokerage. | Not advice/returns risk. Accuracy gap. | `"$[amount] moved to your [destinationType.label] account."` |
| 11 | `.planning/app-store-listing-draft.md` Description section — "Priced Attention" paragraph | `"Money redirects to your own savings or investment account — a transfer between your own accounts, not a purchase or charge."` | This is the strongest-framed language in the listing. "A transfer between your own accounts" is explicitly transfer-framed, not investment-advice-framed. "Not a purchase or charge" clarifies the mechanism. This is well-constructed. | **Low risk as drafted** — the listed open question (item 1 in the draft) is correct. Counsel should confirm in writing. |
| 12 | `.planning/app-store-listing-draft.md` Keywords field | `"savings"` appears in the keyword string | "Savings" as a keyword does not imply returns or advice. | Fine — no compliance issue with the keyword itself. |
| 13 | `.planning/COUNSEL-HANDOFF.md` item 10 — internal note | References existing tagline `"Grow your future."` as the copy that needs flagging | This is an internal document and is not user-facing. The flag is already correctly noted. | No action on the document itself; the in-app copy it references is item 1 in this table. |
| 14 | Screen9A_KYCCollection.swift line 65 — KYC explanation text | `"Moving money into your own savings means your bank has to confirm it's really you."` | Accurate for savings destination. For investments-destination users, this will also display and says "savings" when the user chose brokerage. Minor accuracy gap; no advice/returns risk. | **Low/Medium** | Consider: `"Moving money into your own account means your bank has to confirm it's really you."` This is both accurate for both paths and no less clear. |

---

## 2. Safe Language Palette and Banned Phrasings

### Safe Language Palette (approved phrasings for team use)

These phrasings describe the transfer accurately without implying advice, returns, performance, or trade execution.

- "redirect to your own account"
- "a transfer between your own accounts"
- "moved to your [savings / brokerage] account"
- "a me-to-me transfer"
- "redirected to the account you linked"
- "sent to your own account"
- "transferred to yourself"
- "your money goes to your [savings / brokerage] account"
- "the account you chose" (useful when the specific type is unknown at copy-authoring time)
- "[amount] moved" (neutral, transactional)
- "your tithe lands in your [savings / brokerage] account"
- "Funding your future" (see tagline assessment below — acceptable with the qualifications stated)
- "your own brokerage cash account" (acceptable when clarifying the ACH-routable account requirement)

### Banned Phrasings (do not use in any user-facing surface)

These phrasings either imply investment advice, returns, performance, or trade execution — or are close enough that a regulator, App Store reviewer, or opposing party in a dispute could characterize them that way.

| Banned Phrase | Reason |
|---|---|
| "invested in your future" | "Invested" implies a financial return or trade was placed |
| "Grow your future" | "Grow" implies appreciation; performance language |
| "return on investment" (in financial context) | Investment-performance vocabulary even if intended metaphorically |
| "compounds" (when linked to a dollar amount or account balance) | Implies compounding returns; permissible only as a pure attention metaphor with no adjacent dollar amount |
| "earn" or "earning" (in money context) | Implies return/yield |
| "build wealth" | Investment-outcome language |
| "wealth" | Avoid entirely in investment-destination copy |
| "grow your money" | Performance language |
| "your portfolio" | Implies Tithe manages a portfolio |
| "market" or "fund" (in destination copy) | Securities language |
| "your investment" (meaning the transferred money) | Implies Tithe directed or evaluated a trade |
| "Tithe invests" | Tithe does not invest; it moves money |
| any reference to expected or historical returns | Forward-looking or historical performance language |
| "appreciates" | Performance/returns language |

---

## 3. Assessment of "Funding your future" as a Tagline

### The proposed tagline
"Funding your future."

### The attorney's guardrail
Permissible so long as Tithe does not advise on stock picks or directly invest into specific funds. Copy must avoid: investment advice, securities/fund recommendations, returns/growth/performance implications, and implying Tithe places trades or manages investments.

### Assessment

"Funding your future" is likely within the guardrail as stated by counsel, but it is not without risk and requires counsel confirmation before use at the tagline/headline level.

**Arguments for clearance:**
- "Funding" is transactional, not performance-based. It describes the act of depositing money into an account, not the growth or appreciation of that money.
- "Your future" is personal and aspirational rather than financial-technical. The phrase has broad use in consumer non-investment contexts (saving for a car, an emergency fund, education) and is not a recognized term of art in securities or investment-adviser regulation.
- The phrase does not name securities, funds, returns, or performance.
- When read alongside the product description ("a transfer between your own accounts"), it does not imply Tithe makes investment decisions.

**Arguments for caution:**
- At tagline prominence — larger type, earlier in the user journey, isolated from the clarifying description — the phrase is more likely to be read as a standalone investment growth claim than when embedded in a paragraph.
- A regulator focused on the word "future" adjacent to brokerage-account messaging might ask whether it implies anticipated returns. The phrase is not uncommon in investment-product advertising.
- The combination of "Funding" (a financial verb) and "your future" (a common mutual-fund/retirement-account marketing phrase) lands in a register that investment-product advertisers use frequently, which creates contextual risk even if the individual words are defensible.

**Conclusion:** "Funding your future" is not facially problematic under the stated guardrail, but its use at tagline level — particularly in the App Store listing subtitle or in prominent in-app placement — should be confirmed in writing by counsel before deployment. It should not be used on the same screen or in close proximity to any dollar amount, account balance, or projected value, which would sharpen the returns-implication reading.

### Alternative Taglines (for counsel and CMO consideration)

These alternatives are all materially lower risk than "Funding your future" while preserving the transfer-framing intent. They are offered as options, not recommendations; the CMO and founder should apply brand judgment.

1. **"Transferred to yourself."**
   Maximally literal, zero ambiguity. No performance implication. The limitation is that it reads as functional copy rather than a brand statement — it is better suited to confirmation UI than a headline tagline.

2. **"Your money. Your account."**
   Emphasizes the me-to-me nature of the transfer without any forward-looking or performance connotation. Positions the feature as a control/ownership story rather than a growth story. Brand-compatible with Tithe's "you are the author" register.

3. **"Your tithe. Your account."**
   Same structure as above but uses the product's own vocabulary. Reinforces that the consequence lands in an account the user already owns and controls. No performance language.

---

## 4. Items Requiring Licensed Counsel Sign-Off

The following items cannot be resolved by this document and must be confirmed in writing by a licensed attorney before the corresponding copy or feature is deployed to production users.

1. **Written confirmation of the verbal OK — COUNSEL-HANDOFF item #10.** The 2026-06-05 verbal clearance from Ireland's attorney must be confirmed in writing, specifying exactly what copy and feature architecture is cleared. This document identifies risks in the existing copy but cannot substitute for that written confirmation.

2. **"Grow your future." (OnboardingState.swift, DestinationType.investments.subtitle, line 23)** This agent recommends rewriting this before launch regardless of counsel outcome, but counsel should confirm whether the rewrite — or the continued existence of an "investments" destination type — triggers any investment-adviser, broker-dealer, or state securities registration analysis.

3. **"That's $[amount] invested in your future." (UpsellModalView.swift, closingTagline)** This agent recommends rewriting immediately. Counsel should review the final rewrite and confirm it is acceptable in a paywall/conversion context for a financial app.

4. **"Funding your future" tagline.** As assessed above — the phrase is arguably within the guardrail but carries contextual risk. Counsel should confirm in writing before it appears at tagline prominence in the App Store listing, particularly if the listing also contains a specific dollar projection or the words "savings" and "investment" in the same view.

5. **Whether naming the destination "Investments" (as a category label) — without accompanying returns or advice language — itself constitutes investment-category recommendation or implies investment-adviser activity.** This is a factual product-architecture question that counsel should answer in the written confirmation referenced in item 1.

6. **Whether any copy changes to the savings/investments destination framing require updates to the Terms of Service, Privacy Policy, or ACH authorization text.** The current ACH authorization text in Screen9B_LinkAccounts.swift references "my linked [savings/investment] account" dynamically. Counsel should confirm that this language remains adequate when the destination is a brokerage account and that no separate disclosure or brokerage-specific language is required.

7. **App Store Guideline 3.2.1(viii) interaction.** The App Store listing draft's open question #1 (whether naming "investment account" in the description is acceptable under 3.2.1(viii)) should be confirmed by counsel and, if there is any doubt, by a pre-submission inquiry to Apple Developer Relations. This was already flagged in the listing draft and remains unresolved.

8. **State securities laws.** The verbal attorney guidance addressed investment-adviser and broker-dealer analysis at the federal level. Counsel should also confirm that the investment-destination feature and its marketing copy do not trigger registration or disclosure obligations under the securities laws of the states where Tithe will be available, given that state securities acts often have broader scopes than their federal counterparts.

---

*Internal references:*  
- `.planning/COUNSEL-HANDOFF.md` item #10  
- `.planning/app-store-listing-draft.md` open question #1 and #4  
- `Tithe/OnboardingState.swift`  
- `Tithe/Utilities/CopyBank.swift`  
- `Tithe/Screens/Paywall/UpsellModalView.swift`  
- `Tithe/Screens/Screen6_Redirect.swift`  
- `Tithe/Screens/Screen9B_LinkAccounts.swift`  
- `Tithe/Screens/SettingsView.swift`  
- `Tithe/Screens/LedgerView.swift`  
- `Tithe/Screens/SessionCompleteView.swift`
