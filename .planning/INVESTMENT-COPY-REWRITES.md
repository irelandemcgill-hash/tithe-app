# Tithe — Investment-Destination Copy Rewrites

**Prepared:** 2026-06-05
**Prepared by:** tithe-copywriter agent
**Status:** DRAFT — requires tithe-cmo and licensed counsel review before any string ships
**References:** INVESTMENT-COPY-COMPLIANCE-REVIEW.md · strategy/03_account_strategy.md §3 (voice v2) · strategy/04_execution_doc.md §III (voice in practice v2) · all source files read on 2026-06-05

---

**DISCLAIMER**

This document is copywriter's work product, not legal advice. No string in this document is cleared for production until a licensed attorney confirms it in writing. See §5 (Counsel Sign-Off Items) for the explicit hold list.

---

## 1. Flag-by-Flag Copy Rewrites

Each entry: file + line reference, current text, recommended replacement, register used, one-line rationale.

---

### FLAG 1
**File:** `Tithe/OnboardingState.swift` line 23
**Surface:** `DestinationType.investments.subtitle`
**Current text:** `"Grow your future."`
**Severity:** HIGH (attorney hard constraint — "grow" implies appreciation; performance language)

**Recommended replacement:**
```swift
case .investments: return "Your brokerage account, on your terms."
```

**Register:** Warm (onboarding, brand surface — destination subtitle shown during method selection)
**Rationale:** Removes the performance verb "Grow" entirely. "On your terms" keeps the sovereignty framing Tithe's voice is built on without implying returns, appreciation, or any action by Tithe. The phrase describes ownership and control, not growth.

**Alternative A (more minimal):**
```swift
case .investments: return "A transfer to your brokerage account."
```
Register: Clear. Maximum compliance confidence; less brand character. Appropriate if counsel prefers transfer-literal language on all investment-adjacent surfaces.

**Alternative B:**
```swift
case .investments: return "Redirected to your own brokerage account."
```
Register: Clear. Mirrors the approved safe-language palette verbatim ("redirected to your own account"). Unambiguous. Less warm but defensible under any reading of the constraint.

**Recommended pick:** Alternative A or B pending counsel confirmation on whether a warm-register subtitle is acceptable here. Flag for counsel.

---

### FLAG 2
**File:** `Tithe/OnboardingState.swift` line 47
**Surface:** `TitheMethod.future.subtitle`
**Current text:** `"A deposit into the life you're building."`
**Severity:** MEDIUM (compliance memo notes "building" as borderline accumulation language in a `.future` method that now covers brokerage accounts; no direct returns implication)

**Recommended replacement:**
```swift
case .future: return "A deposit into the account you're building toward."
```

**Register:** Warm (onboarding, method selection card — brand/aspirational surface)
**Rationale:** Retains the aspirational register and the "deposit" framing (transactional, accurate). Replaces "the life" (which is ambiguous but in a financial context could be read as lifestyle-wealth-building) with "the account" (specific, transfer-framed). The phrase now describes an act toward an account the user already owns — it does not imply Tithe grows anything.

**Note for counsel:** The compliance memo assessed the current text as borderline and suggested counsel confirmation. This rewrite is materially lower risk. If counsel confirms the current text is acceptable as-is, no change is required; this rewrite is available if they prefer the cleaner framing.

---

### FLAG 3
**File:** `Tithe/OnboardingState.swift` line 49
**Surface:** `TitheMethod.wellbeing.subtitle`
**Current text:** `"An investment in the body that carries you."`
**Severity:** LOW (compliance memo notes "investment" is plainly metaphorical — health/body — with no financial-performance implication; flagged only because the word appears in a financial app)

**Recommended replacement:**
No rewrite required. The metaphorical use of "investment" for health is well-established in plain English, names no securities, implies no return, and describes no financial action. Changing it would create affectation without reducing real risk.

**However**, flag for counsel awareness as a line item in the written confirmation requested in COUNSEL-HANDOFF.md item #10 — so counsel can confirm on record that "investment" in a non-financial metaphorical context on a financial app does not create exposure.

---

### FLAG 4
**File:** `Tithe/Utilities/CopyBank.swift` line 58
**Surface:** `blockScreenGreetings` pool — `"Silence has a return on investment."`
**Severity:** MEDIUM (compliance memo: "return on investment" is investment-performance vocabulary; plainly metaphorical in context but is idiomatic financial-return language inside a financial app)

**Recommended replacement (pick one; remove the current string from the pool):**

**Option A (recommended):**
```swift
"Silence has a cost. And a payoff."
```
Register: Warm. "Payoff" is colloquial and non-technical — it does not reference investment returns or financial performance. The parallel structure (cost / payoff) echoes Tithe's economics-of-attention register without invoking the banned phrase. The two-sentence rhythm fits the existing pool's style.

**Option B:**
```swift
"What you protect today matters tomorrow."
```
Register: Warm. Replaces the financial metaphor entirely. Softer, more observational. Loses the wit of the original but is unambiguous. Consistent with the approved string "What you protect today compounds tomorrow." — but note that "compounds tomorrow" in the existing approved pool should also be reviewed (see Flag 4A below).

**Flag 4A — adjacent string in the same pool (not in the compliance memo, flagging proactively):**
`"What you protect today compounds tomorrow."` — `"compounds"` is in the compliance memo's banned-phrasings list when linked to a dollar amount or account balance. On the block screen, no dollar amount is visible, so "compounds" here reads as a pure attention metaphor. The compliance memo says "permissible only as a pure attention metaphor with no adjacent dollar amount." Confirm with counsel that the block screen context (no financial figure visible) keeps this in the safe zone. If the block screen ever shows a running total or projected amount, this string must be pulled or rewritten.

**Recommended pick:** Option A for Flag 4. Preserve the two-sentence wit. Flag 4A for counsel awareness.

---

### FLAG 5
**File:** `Tithe/Screens/Paywall/UpsellModalView.swift` lines 54-56
**Surface:** `closingTagline` computed property — `.future` branch
**Current text:** `"That's $\(String(format: "%.0f", amount)) invested in your future."`
**Severity:** HIGH (attorney hard constraint — "invested" + specific dollar amount = highest-risk string in the codebase per compliance memo)

**Recommended replacement:**
```swift
case "future", "your future":
    let amount = Double(projected12.sessions) * titheAmount
    return "That's $\(String(format: "%.0f", amount)) redirected to your own account."
```

**Register:** Clear. This is a money moment with a specific dollar figure at conversion-critical placement (paywall). No wit, no aspirational framing. Trust over personality.

**Rationale:** Directly substitutes the banned verb "invested" with "redirected" from the approved safe-language palette. "To your own account" is the approved phrasing that makes the me-to-me nature explicit. The dollar figure remains (it is the persuasive payload of this sentence) but is no longer attached to investment-performance language.

**Alternative (if counsel wants even more literal transfer framing):**
```swift
return "That's $\(String(format: "%.0f", amount)) transferred to yourself."
```
"Transferred to yourself" is in the approved palette and makes the me-to-me transfer maximally explicit. Slightly less fluid as a closing tagline but zero ambiguity.

**Recommended pick:** Primary recommended replacement. Flag for counsel as COUNSEL-HANDOFF item #3.

**Note on the existing charity and wellbeing branches:** Both are currently compliant. `"That's $\(amount) given to causes you believe in."` and `"That's \(sessions) workouts logged."` contain no investment-performance language and do not require revision.

---

### FLAG 6
**File:** `Tithe/Screens/Screen6_Redirect.swift` lines 21-22
**Surface:** `.future` redirect card subtitle
**Current text:** `"The money you would have spent distracted, redirected to savings."`
**Severity:** MEDIUM (accuracy gap — "savings" will display for users who later select the investments/brokerage destination; not an advice or returns risk, but a material accuracy problem)

**Note on timing:** Screen 6 is where the user chooses their tithe method (future / cause / wellbeing). The specific destination sub-type (savings vs. brokerage) is chosen later on Screen 9B. At Screen 6, the copy must be accurate for both sub-paths.

**Recommended replacement:**
```swift
RedirectCard(
    method: .future,
    title: "To your future self.",
    subtitle: "The money you would have spent distracted, redirected to your own account."
)
```

**Register:** Warm (onboarding, brand surface — method selection card)
**Rationale:** "Your own account" is from the approved safe-language palette and is accurate for both savings and brokerage destinations without prejudging the sub-type selection. The aspirational title "To your future self." is not investment-performance language and does not require revision.

**Alternative (if the CMO prefers language that defers the specifics):**
```swift
subtitle: "The money you would have spent distracted, redirected to the account you choose."
```
"The account you choose" anticipates the upcoming sub-type selection on Screen 9B, which some users may find more transparent. Either version is compliant.

**Recommended pick:** Primary recommended replacement. CMO judgment call on which phrasing serves the onboarding narrative better.

---

### FLAG 7
**File:** `Tithe/Screens/Screen9A_KYCCollection.swift` line 65
**Surface:** KYC explanation text
**Current text:** `"Moving money into your own savings means your bank has to confirm it's really you."`
**Severity:** LOW/MEDIUM (accuracy gap — KYC screen appears in the `.future` flow for both savings and investments destination users; "savings" will display when the user selected brokerage)

**Recommended replacement:**
```swift
Text("Moving money into your own account means your bank has to confirm it's really you. These details go straight to our payments partner to set that up. We don't store them.")
```

**Register:** Clear (this is a money/identity/KYC screen — always clear register per the register rule)
**Rationale:** Replaces "your own savings" with "your own account" — equally accurate, equally clear, works for both savings and brokerage destination users who pass through this screen. No other change to the sentence is required. The rest of the Screen9A copy is compliant.

---

### FLAG 8
**File:** `Tithe/Screens/LedgerView.swift` line 201
**Surface:** `showFulfilledToast` — `.future` branch
**Current text:** `String(format: "$%.0f moved to savings.", record.amountOrGoal)`
**Severity:** LOW (not a returns/advice risk — accuracy gap; a user who chose the investments destination will see "moved to savings" in their ledger toast)

**Note:** This is a destination-aware surface. The fix requires the view to have access to `destinationType` (or the method-level destination label) at toast-generation time. This is an engineering dependency note as well as a copy note.

**Recommended replacement pattern:**
```swift
case .future:
    return String(format: "$%.0f moved to your %@ account.", record.amountOrGoal, destinationType.label)
```
Where `destinationType.label` resolves to `"savings"` or `"investments"` per the existing `DestinationType.label` property in `OnboardingState.swift`.

**Resulting strings at runtime:**
- Savings path: `"$30 moved to your savings account."`
- Investments path: `"$30 moved to your investments account."`

**Register:** Clear (money movement confirmation toast — always clear register)
**Rationale:** Accurate for both destination types. Uses the existing `.label` property rather than introducing new copy. The pattern `"moved to your [type] account"` is in the approved safe-language palette. No investment-performance language.

**Engineering note:** `showFulfilledToast` is a method on `LedgerView`. Confirm that `destinationType` is accessible from `OnboardingState` at the point this toast fires, or pass it as a parameter. Flag for the engineering lead.

---

### FLAG 9
**File:** `Tithe/Screens/LedgerView.swift` line 561
**Surface:** `destinationText` computed property — `.future` branch
**Current text:** `"to your savings"`
**Severity:** LOW (same accuracy gap as Flag 8 — hardcoded "savings" for a property that renders on ledger records for all `.future` method users, including those on the investments path)

**Recommended replacement:**
```swift
case .future:
    return "to your \(destinationType.label) account"
```

**Resulting strings at runtime:**
- Savings path: `"to your savings account"`
- Investments path: `"to your investments account"`

**Register:** Clear (ledger record detail text — money surface)
**Rationale:** Same reasoning as Flag 8. Accurate, destination-aware, uses the existing `.label` property. The word "account" is added for full clarity (the current "to your savings" without "account" is slightly compressed; the addition makes the pattern consistent with the toast).

**Engineering note:** The comment at line 553-557 (`/// Per-method destination subtitle. [...] "to your savings" — the user already knows which account they linked; surfacing the masked account number here would add noise without clarity.`) remains valid. The change does not add the account number — it only makes the account type accurate. Update the inline comment to reflect the dynamic pattern when implementing.

---

## 2. "Funding Your Future" — Tagline Assessment and Recommendation

### The proposed tagline
"Funding your future."

### Is it safe to use, and where?

The compliance memo's assessment stands and this copywriter concurs with its analysis. Summary for the record:

**Where it is relatively safe to use (pending written counsel confirmation):**
- In long-form brand copy (essays, newsletter) where it is embedded in a paragraph alongside explicit transfer framing ("a transfer between your own accounts," "your money goes to your account"). In that context, "Funding" reads as descriptive of an act the user performs — depositing money — not as a promise of returns.
- In the App Store description body text, if the same paragraph contains the transfer-framing language that already appears in the listing draft.
- In marketing/editorial copy that does not carry a specific dollar amount or projected value in the same view or sentence.

**Where it should NOT be used without explicit written counsel sign-off:**
- As a standalone tagline at headline prominence (App Store subtitle field, onboarding hero, paywall header) — at this scale and isolation, "your future" adjacent to brokerage-account framing reads in the register of investment-product advertising.
- On any screen or surface where a specific dollar amount, projected value, or account balance is also visible. The compliance memo's caution is precise: a specific dollar figure sharpens the returns-implication reading.
- In push notifications or email subject lines, where the phrase has no surrounding clarifying context.

**The attorney's hard constraint in plain terms:** "Funding" is a transactional verb — it describes depositing, not growing. The risk is contextual, not lexical. The combination of (a) "Funding" + "future" + (b) prominence + (c) adjacency to a dollar figure can collectively read as a growth/returns claim even if no individual word is banned. Manage context, not just vocabulary.

**Recommendation to founder and CMO:**
Do not use "Funding your future" at headline/tagline prominence until counsel confirms it in writing. Use it freely in long-form brand copy with surrounding transfer-framing context. This is a placement question, not a vocabulary ban.

### Three compliant alternative taglines (for counsel and CMO consideration)

These were drafted to preserve the ownership and sovereignty register Tithe's voice is built on, while being materially lower risk than "Funding your future" at headline prominence.

**Option 1 (recommended):**
"Your attention goes somewhere. You just decided where."

Register: Warm. This is the clearest distillation of what Tithe actually does and says nothing about investment returns or financial growth. It is entirely about choice and direction — Tithe's core proposition. The period is intentional. Does not name an account type. Consistent with the existing voice-in-practice examples in the execution doc.

**Option 2:**
"Your money. Your account. Your terms."

Register: Warm-leaning-clear. The three-phrase parallel structure works as a headline. "Your account" is accurate and literal (the user's own pre-existing account). "Your terms" is the sovereignty framing without any performance or returns implication. Lower brand character than Option 1, but maximum clarity on the me-to-me nature.

**Option 3:**
"The cost of distraction goes somewhere useful."

Register: Warm. Reframes the entire value proposition as consequence — what happens to the money is described as "going somewhere useful," not growing or returning. This is the most oblique of the three and will not read as investment language to any reasonable reviewer. Works well in long-form and editorial contexts. As a tagline headline it requires the surrounding app context to land fully.

**Recommended pick for CMO consideration:** Option 1. It is the most distinctly Tithe — it does not sound like a financial app, a wellness app, or an investment product. It sounds like Tithe.

---

## 3. Destination-Aware Wording — Design Rationale

Three surfaces require wording that reads correctly whether the destination is savings or investments: Screen 6 subtitle, the Ledger toast, and the Ledger `destinationText`. The pattern used across all three:

**General principle:** Use `destinationType.label` (the existing Swift property that resolves to `"savings"` or `"investments"`) combined with the word "account" and the verb "moved" or "redirected." This produces strings that are accurate, consistent with the approved safe-language palette, and require no new copy infrastructure.

**The three resulting patterns:**
1. Screen 6 subtitle: `"redirected to your own account"` (generic, covers both at the point before sub-type selection)
2. Ledger toast: `"$X moved to your [savings/investments] account."` (specific at post-transfer confirmation time)
3. Ledger destinationText: `"to your [savings/investments] account"` (specific in the ledger record detail line)

These are consistent. A user who chose investments will see "to your investments account" in their ledger, "redirected to your own account" during onboarding (before sub-type selection), and will never see the word "savings" applied to their brokerage transfer.

---

## 4. Ready-to-Implement String List

The following are the exact final strings ready to paste once counsel signs off. Grouped by file. All flagged HIGH are listed first.

**Flag any string marked [COUNSEL HOLD] to tithe-legal-compliance and counsel before implementing.**

---

### HIGH severity — counsel confirmation required before implementing

**`Tithe/Screens/Paywall/UpsellModalView.swift` — `closingTagline`, `.future` branch**
```swift
return "That's $\(String(format: "%.0f", amount)) redirected to your own account."
```
[COUNSEL HOLD — HANDOFF item #3]

**`Tithe/OnboardingState.swift` — `DestinationType.investments.subtitle`**
```swift
case .investments: return "A transfer to your brokerage account."
```
or
```swift
case .investments: return "Redirected to your own brokerage account."
```
[COUNSEL HOLD — confirm whether warm-register subtitle is acceptable on this surface, per HANDOFF item #2]

---

### MEDIUM severity — recommend implementing with CMO sign-off; counsel should be aware

**`Tithe/Utilities/CopyBank.swift` — `blockScreenGreetings` pool**

Remove:
```swift
"Silence has a return on investment.",
```

Replace with:
```swift
"Silence has a cost. And a payoff.",
```

[CMO SIGN-OFF — flag Flag 4A ("What you protect today compounds tomorrow.") to counsel for confirmation that block-screen context (no dollar amount visible) keeps "compounds" in the safe zone]

**`Tithe/Screens/Screen6_Redirect.swift` — `.future` card subtitle**
```swift
subtitle: "The money you would have spent distracted, redirected to your own account."
```
[CMO SIGN-OFF · Flag for counsel awareness]

**`Tithe/OnboardingState.swift` — `TitheMethod.future.subtitle`**
```swift
case .future: return "A deposit into the account you're building toward."
```
[CMO SIGN-OFF · Counsel note: if current text is confirmed acceptable, this rewrite is optional but available]

---

### LOW/MEDIUM severity — implement with engineering, CMO awareness

**`Tithe/Screens/Screen9A_KYCCollection.swift` line 65**
```swift
Text("Moving money into your own account means your bank has to confirm it's really you. These details go straight to our payments partner to set that up. We don't store them.")
```
[CMO SIGN-OFF · Clear register · Engineering note: single string replacement, no structural change]

**`Tithe/Screens/LedgerView.swift` — `showFulfilledToast`, `.future` branch (line 201)**
```swift
return String(format: "$%.0f moved to your %@ account.", record.amountOrGoal, destinationType.label)
```
[ENGINEERING DEPENDENCY — confirm `destinationType` accessible at call site · CMO SIGN-OFF · Clear register]

**`Tithe/Screens/LedgerView.swift` — `destinationText`, `.future` branch (line 561)**
```swift
return "to your \(destinationType.label) account"
```
[ENGINEERING DEPENDENCY — same as above · CMO SIGN-OFF · Clear register · Update inline comment at line 553-557 to reflect dynamic pattern]

---

### No change required

**`TitheMethod.wellbeing.subtitle` — `"An investment in the body that carries you."`**
No rewrite. Metaphorical use, no financial action implied. Flag to counsel for record-only confirmation in written sign-off.

**`Screen9B_LinkAccounts.swift` — destination card label `"Investments"`**
No change. Functional descriptor, not advice language. Counsel to confirm in writing per HANDOFF item #5.

**`Screen9B_LinkAccounts.swift` / `SettingsView.swift` — destination link error copy**
No change. Accurate, functional, no advice or returns language.

---

## 5. Counsel Sign-Off Items (this document's hold list)

These items cannot be resolved by copy alone and must reach a licensed attorney before the corresponding strings ship. This list consolidates and supplements the items in the compliance memo.

1. **Written confirmation of the 2026-06-05 verbal OK** (COUNSEL-HANDOFF item #10). All investment-destination copy is on hold pending this.

2. **`DestinationType.investments.subtitle` rewrite** — confirm that the recommended replacement (`"A transfer to your brokerage account."` or `"Redirected to your own brokerage account."`) and the continued existence of an investments destination type do not trigger investment-adviser, broker-dealer, or state securities registration analysis. (HANDOFF item #2)

3. **`closingTagline` rewrite** — confirm final replacement (`"That's $X redirected to your own account."`) is acceptable in a paywall/conversion context. (HANDOFF item #3)

4. **"Funding your future" tagline** — confirm in writing whether use at headline prominence (App Store subtitle, onboarding hero) is cleared, with specific conditions noted (no adjacent dollar amount or projected value). (HANDOFF item #4)

5. **`"Investments"` destination label** — confirm that naming the account type "Investments" without accompanying returns or advice language does not itself constitute investment-category recommendation. (HANDOFF item #5)

6. **`"compounds"` in `blockScreenGreetings`** — confirm that `"What you protect today compounds tomorrow."` is acceptable on a block screen with no adjacent dollar amount visible (attention metaphor reading). If any future screen design adds a running total or projected balance visible simultaneously, this string must be pulled.

7. **`TitheMethod.wellbeing.subtitle`** — confirm on record that `"An investment in the body that carries you."` (health/body metaphor) does not create exposure in the context of a financial app. (Record-only; no change expected.)

8. **State securities laws and App Store Guideline 3.2.1(viii)** — unresolved from the compliance memo. Carry forward to counsel. (HANDOFF items #7 and #8)

---

## 6. Flags for tithe-cmo

The following are not compliance flags — they are voice or positioning questions that require CMO judgment before strings are finalized.

- **Screen 6 `.future` subtitle:** Two compliant options provided (`"redirected to your own account"` vs. `"redirected to the account you choose"`). The second anticipates the Screen 9B sub-type selection and may serve the onboarding narrative better. CMO call.

- **`DestinationType.investments.subtitle` warmth level:** The HIGH-severity flag requires a rewrite, but the register is a choice. `"A transfer to your brokerage account."` (clear register) vs. `"Your brokerage account, on your terms."` (warm register) are both compliant; the choice depends on whether counsel confirms that a warm-register subtitle on this surface is acceptable. CMO and counsel should align.

- **Tagline selection:** The three alternative taglines (§2) are offered for CMO brand judgment. This copywriter recommends Option 1 (`"Your attention goes somewhere. You just decided where."`) as the most distinctly Tithe, but the decision belongs to the CMO and founder.

- **`TitheMethod.future.subtitle`:** Compliance memo assessed the current text as borderline and this rewrite is available but not mandatory. CMO should decide whether to take the lower-risk rewrite or hold the current text pending counsel confirmation.

---

*Source files read: `Tithe/OnboardingState.swift` · `Tithe/Utilities/CopyBank.swift` · `Tithe/Screens/Paywall/UpsellModalView.swift` · `Tithe/Screens/Screen6_Redirect.swift` · `Tithe/Screens/Screen9A_KYCCollection.swift` · `Tithe/Screens/LedgerView.swift` · `.planning/INVESTMENT-COPY-COMPLIANCE-REVIEW.md` · `strategy/03_account_strategy.md` §3 · `strategy/04_execution_doc.md` §III*
