# Counsel Questions — Numbered List

**Not legal advice; this document does not answer any of its own questions.** Each item states the
context this team can supply, and exactly where the answer lands (which document, screen, or code
path gets updated once counsel responds). Ordered to match the launch-blocking priority in
`00-INDEX.md`; original numbering from `COUNSEL-HANDOFF.md` is cross-referenced in parentheses
where applicable so nothing gets lost in translation.

---

### Q1. State money-transmitter licensing *(COUNSEL-HANDOFF #1)*

**Question:** Does Take Your Tithe LLC / Tithe LLC need to hold a money-transmitter license in any
state, given that it *facilitates* **me-to-me ACH transfers only** (a member's own checking → the
member's own savings/investment account) while Dwolla is the licensed mover? Does Dwolla's
licensing shield Tithe, or does Tithe have independent licensing obligations?

**Context:** Dwolla's scope is me-to-me transfers only. **Charity is not on Dwolla rails**: the
member donates on Every.org's own checkout via a browser handoff
(`Tithe/Services/DonationService.swift` `donateURL`, line 80) — Tithe is never in the flow of
funds for charity and transmits no member PII to Every.org. Dwolla receives member data only when
the member selects the savings path (`Screen9A_KYCCollection.swift`; eager at-sign-up customer
creation was removed from `AuthService.swift` on 2026-07-06). Architecture is pass-through only —
Dwolla executes every ACH transfer (`backend/functions/index.js` `initiateDwollaTransfer`, lines
595-811); Tithe never holds funds (`TITHE-NORTH-STAR-VISION.md` §7). ToS already disclaims
money-transmitter status (`backend/public/terms/index.html` lines 155, 245).

> **Correction 2026-07-06:** an earlier draft of this question said Tithe facilitates "charity
> sends" on Dwolla. That described a superseded June architecture; in shipping code charity has
> been Every.org-only. Please analyze licensing posture against the me-to-me model only.

**Where the answer lands:** Gates public real-money launch entirely (`LEGAL-READINESS.md` "Overall:
NO-GO"). If licensing is required, this reshapes the entire go-live plan, not just a document.
`02-COMPLIANCE-MATRIX.md` §3.

---

### Q2. The `deleteAccount` retention conflict — ACH records AND Google Calendar token (NEW — surfaced by this review)

**Question:** Does Nacha require ACH authorization/transfer records to survive a user's
account-deletion request for the stated 2-year period, or does the user's deletion request take
priority? Separately: is there a Limited-Use or other legal reason the Google Calendar OAuth
refresh token must be provably deleted on account deletion (independent of the engineering fix
described below)?

**Context — this is a factual code finding, not a speculative concern.** `deleteAccount`
(`backend/functions/index.js` line 1334) purges Firestore subcollections
`["plaidItems", "transfers", "sessionEvents", "connections", "consequences", "consents"]`
unconditionally, with no compliance-hold logic. Two consequences:
1. The `consents` subcollection holds the `dwolla_tos` and `ach_authorization` acceptance records
   (`recordConsent`, lines 1202-1231) — these are deleted immediately on account deletion, with **no
   2-year retention**, contradicting `PRIVACY-POLICY-DRAFT-CLAUSES.md` Clause 3's stated policy.
2. The subcollection list **omits `integrations`** — the collection holding the Google Calendar
   OAuth refresh token (confirmed live at `backend/functions/index.js` lines 1380, 1459, 1511). As
   coded, account deletion does not delete this token, contradicting the drafted privacy clause's
   claim that it "is deleted immediately upon disconnection or account deletion"
   (`PRIVACY-POLICY-DRAFT-CLAUSES.md` Clause 5).

**Where the answer lands:** This is one question with two engineering consequences, both in
`backend/functions/index.js`'s `deleteAccount` function. Depending on counsel's answer to the Nacha
half: either (a) add a compliance-hold mechanism that exports/retains ACH records for the required
period before/instead of deleting them, or (b) rewrite the privacy policy's retention section to
disclose immediate deletion and separately confirm that's permissible. The `integrations` /
Google Calendar half has only one right answer regardless of the Nacha question — add
`"integrations"` to the purge list — but counsel should confirm no separate legal reason exists to
retain that token instead of deleting it. Full analysis: `01-PRIVACY-POLICY-DRAFT.md` "Data
Retention" section and the Google Calendar section's fact-check note; `02-COMPLIANCE-MATRIX.md`
§1 and §8.

---

### Q3. Investment/brokerage account as a tithe destination — written confirmation *(COUNSEL-HANDOFF #10)*

**Question:** Please confirm in writing the verbal OK given 2026-06-05: that Tithe may offer an
investment/brokerage cash account as a tithe destination via me-to-me ACH, conditioned on Tithe not
advising on stock picks or directly investing into specific funds.

**Context:** Full background in `COUNSEL-PACKET-investment-and-tos.md`. The feature uses the
identical Dwolla verified-customer + Plaid-linked rail as the existing savings destination — no new
money-movement mechanism, only a different destination account type. Tithe does not select,
recommend, buy, sell, hold, or manage any security or fund.

**Where the answer lands:** This is the gating confirmation for every item below (Q4-Q8). Until it
issues in writing, `INVESTMENT-COPY-REWRITES.md` explicitly holds all investment-destination copy
from shipping, and `TOS-INVESTMENT-DRAFT-CLAUSES.md`'s draft clauses remain unpublished.

---

### Q4. Investment-destination Terms of Service sufficiency *(from COUNSEL-PACKET, condition of Q3's verbal OK)*

**Question:** Counsel's verbal OK was explicitly conditioned on Tithe having clear Terms of Service
covering the investment destination. Please review `.planning/TOS-INVESTMENT-DRAFT-CLAUSES.md`
(current-vs.-proposed, section by section) and confirm it satisfies that condition, or mark up the
language.

**Context:** The **live** ToS (`backend/public/terms/index.html`, eff. 2026-05-13) currently
describes only the savings redirect — the investment destination is not named anywhere in any
operative section. The draft adds a new "Investment redirects" sub-section with an explicit
no-advice / no-securities-selection disclaimer.

**Where the answer lands:** Once approved, apply to `backend/public/terms/index.html`, bump the
effective date, `firebase deploy --only hosting` (founder action, per the draft's own sequencing
note). This publication is itself the condition Q3's confirmation is waiting on — sequence
matters: ToS must publish before "Fund Your Future" copy or the investment destination itself can
be considered cleared.

---

### Q5. Investment-destination copy — the two HIGH-severity strings *(COUNSEL-HANDOFF, INVESTMENT-COPY-COMPLIANCE-REVIEW §4 items 2-3)*

**Question:** Please confirm the proposed rewrites for the two highest-risk strings in the
codebase are acceptable:
- `"Grow your future."` (`Tithe/OnboardingState.swift` line 23, `DestinationType.investments.subtitle`)
  → proposed: `"A transfer to your brokerage account."` or `"Redirected to your own brokerage
  account."` (`INVESTMENT-COPY-REWRITES.md` Flag 1).
- `"That's $[amount] invested in your future."` (`Tithe/Screens/Paywall/UpsellModalView.swift` lines
  54-56) → proposed: `"That's $[amount] redirected to your own account."` (`INVESTMENT-COPY-REWRITES.md`
  Flag 5).

**Context:** Both strings are **currently live in the app** — this is not a hypothetical review,
these are shipped strings a real user would see today if the investments destination is selectable.
The compliance memo (`INVESTMENT-COPY-COMPLIANCE-REVIEW.md` row 1, row 5) rates both HIGH because
"Grow" implies appreciation/performance and "invested" + a specific dollar amount is the most
returns-implicated combination in the codebase.

**Where the answer lands:** `Tithe/OnboardingState.swift` line 23 and
`Tithe/Screens/Paywall/UpsellModalView.swift` lines 54-56 (engineering ships the confirmed string;
this pack does not modify code).

---

### Q6. "Fund(ing) Your Future" tagline — placement and conditions *(COUNSEL-HANDOFF #10 update, INVESTMENT-COPY-COMPLIANCE-REVIEW §3)*

**Question:** Confirm whether "Funding your future" (or "Fund Your Future") may be used at tagline/
headline prominence (App Store subtitle, onboarding hero, paywall header), and under what
conditions — specifically, whether the "no adjacent dollar amount or projected value" condition
proposed by the team's own compliance review is sufficient, or whether additional restrictions are
needed.

**Context:** The compliance memo's own assessment (`INVESTMENT-COPY-COMPLIANCE-REVIEW.md` §3)
concludes the phrase is "likely within the guardrail... but not without risk," turning on placement
and adjacency to dollar figures rather than the words themselves. Three lower-risk alternative
taglines are offered for consideration if counsel prefers not to clear the primary option
(`INVESTMENT-COPY-REWRITES.md` §2).

**Where the answer lands:** App Store listing subtitle field (if used), onboarding hero copy,
paywall headers — wherever marketing/product decides to place the confirmed tagline.

---

### Q7. SSN last-4 as CPRA "sensitive personal information" *(COUNSEL-HANDOFF #6, PRIVACY-POLICY-DRAFT-CLAUSES Clause 4)*

**Question:** Does SSN last-4, as collected and transmitted to Dwolla, qualify as "sensitive
personal information" under CPRA such that California residents have a right to limit its use, and
does the privacy policy need a "Limit the Use of My Sensitive Personal Information" mechanism/link?

**Context:** `01-PRIVACY-POLICY-DRAFT.md`'s California/CCPA section leaves a placeholder for this
exact bullet pending counsel's answer.

**Where the answer lands:** `01-PRIVACY-POLICY-DRAFT.md` "California and CCPA/CPRA rights" section
— the placeholder bullet gets replaced with confirmed language before publication.

---

### Q8. Dwolla / Plaid classification under CCPA/CPRA *(PRIVACY-POLICY-DRAFT-CLAUSES cross-clause flag #1-2)*

**Question:** How should Dwolla and Plaid each be classified under CCPA/CPRA (service provider,
contractor, or third party), and does that change the disclosure language required for either in
the privacy policy?

**Context:** Both are named and described in `01-PRIVACY-POLICY-DRAFT.md`'s Third-Party Services
section with the specific data categories each receives.

**Where the answer lands:** `01-PRIVACY-POLICY-DRAFT.md` Third-Party Services (Plaid, Dwolla
subsections) and the California/CCPA section's sharing-classification language.

---

### Q9. Nacha WEB authorization-template sufficiency + ODFI requirements *(COUNSEL-HANDOFF #7)*

**Question:** Does the current ACH debit authorization text (names the source account, amount,
trigger, and a revocation method) satisfy Nacha WEB entry-class requirements, including any
authorization-template requirements Dwolla's ODFI bank partner may separately impose?

**Context:** Exact authorization text and capture flow: `Tithe/Screens/Screen9B_LinkAccounts.swift`
lines 313-318 (`achAuthorizationText`) and lines 361-371 (the checkbox gating `Continue`).

**Where the answer lands:** If the template needs to change, the single source of truth is
`achAuthorizationText` in `Screen9B_LinkAccounts.swift` — a one-string change ships everywhere the
text is shown, recorded, and sent to Dwolla on every transfer.

---

### Q10. Dwolla Platform Agreement — consent language, auditable record, ToS version tracking, SSN-transit security *(COUNSEL-HANDOFF #4, coordinate with Dwolla's compliance team)*

**Question:** Confirm four things with Dwolla's compliance team: (a) the checkbox mechanism and
consent copy meet Dwolla's "express consent" standard; (b) the server-side `recordConsent` record
(IP + server timestamp, Admin-SDK-only write, `firestore.rules` lines 53-55 deny all client access)
meets the "auditable manner" / federal e-signature expectation; (c) whether there's an obligation to
detect and force re-acceptance when Dwolla's ToS version changes (current implementation hardcodes
`"dwolla-tos-v1"` with no version-check mechanism — `Screen9A_KYCCollection.swift` line 265); (d)
whether the SSN-transit architecture (device → Firebase Cloud Function over HTTPS → Dwolla API)
meets Dwolla's security requirements.

**Context:** Full architecture: `Screen9A_KYCCollection.swift` (capture) →
`backend/functions/index.js` `createDwollaCustomer` (transmission, lines 378-466) → Dwolla API.
`recordConsent` implementation: lines 1202-1231.

**Where the answer lands:** If ToS version-tracking is required, this is a new engineering feature
(currently does not exist). If the consent mechanism needs strengthening, changes land in
`Screen9A_KYCCollection.swift` / `recordConsent`.

---

### Q11. Reg E applicability + liability-waiver enforceability *(COUNSEL-HANDOFF #3)*

**Question:** Does the Electronic Fund Transfer Act / Regulation E apply to the ACH debits Tithe
facilitates? Is the ToS "Limitation of liability" clause (disclaiming liability for failed/delayed
ACH transfers, capping total liability at 12 months of subscription fees) enforceable, or does it
improperly waive consumer rights Reg E protects?

**Context:** `backend/public/terms/index.html` lines 251-260 (the live clause).

**Where the answer lands:** If the clause needs rewording, it's a direct edit to
`backend/public/terms/index.html`'s "Limitation of liability" section, republished via
`firebase deploy --only hosting`.

---

### Q12. GLBA Safeguards Rule applicability *(COUNSEL-HANDOFF #2)*

**Question:** Does Tithe qualify as a "financial institution" under GLBA? If so, is a formal,
documented written information-security program required beyond the narrative security
descriptions already in the ToS and privacy policy?

**Context:** `backend/public/terms/index.html` lines 233-241 ("Security" section) and
`backend/public/privacy/index.html` lines 249-265 ("Organizational security practices" section)
describe access control, zero-trust architecture, periodic reviews, EOL monitoring, and
vulnerability scanning in narrative form.

**Where the answer lands:** If a formal program is required, this is a new compliance artifact
(likely maintained outside the app/website entirely) rather than a copy change. If the narrative
sections are sufficient, no change needed, but that determination should be recorded.

---

### Q13. App Store Guideline 3.2.1(viii) — submission entity *(COUNSEL-HANDOFF #5)*

**Question:** Does Tithe's structure (technology platform; Dwolla performs the regulated money
movement) satisfy Guideline 3.2.1(viii), or is there material rejection risk requiring the app to
be submitted by the licensed financial institution? Should Apple Developer Relations be engaged
pre-submission?

**Context:** Drafted reviewer-notes response: `AppStoreMetadata.md` lines 257-259, reproduced in
`03-APP-REVIEW-NOTES.md`.

**Where the answer lands:** `AppStoreMetadata.md`'s "Guideline 3.2.1(viii)" section — update if
counsel's answer changes the framing, or confirm as-is.

---

### Q14. Guideline 4.10 — Screen Time API monetization framing *(carried from LEGAL-READINESS App Store domain verdict)*

**Question:** Is the framing that "the subscription pays for the whole service, not API access"
defensible under Guideline 4.10?

**Context:** Drafted response: `AppStoreMetadata.md` lines 253-255, reproduced in
`03-APP-REVIEW-NOTES.md`.

**Where the answer lands:** Same file, "Guideline 4.10" section.

---

### Q15. 3-strike access revocation — billing consequence and disclosure *(COUNSEL-HANDOFF #8)*

> **CORRECTION (2026-08-02, sent to counsel with the escalation note):** as transmitted
> Jul 14, this question was titled "3-strike subscription-termination legality" and described
> Tithe as "terminating membership." **That description was wrong — verified against the
> shipped code.** Three mid-session permission revocations **revoke app access until the
> member re-grants the Screen Time permission** (`FocusAuthorizationService`): fully
> recoverable, strikes reset every session start, **no StoreKit call is made, nothing is
> cancelled, nothing is refunded, billing is untouched.** The in-app disclosure matches the
> code ("your Tithe membership is revoked" — suspension language, not termination). Please
> analyze the corrected description below, not the original framing — in particular, the
> California auto-renewal-law angle may fall away entirely, since no auto-renewing
> subscription is ever cancelled by the mechanic.

**Question (corrected):** Is conditioning **app access** on maintaining an OS-level permission
(Family Controls / Screen Time) — access suspended after three mid-session revocations, restored
immediately when the member re-grants the permission — permissible under consumer-protection
principles, given the member's paid subscription continues unaffected throughout? What, if
anything, must the disclosure say about billing: app access is blocked while the subscription
keeps billing — is any disclosure of that gap required beyond the current in-app sheet?

**Context:** In-app disclosure already shipped: `Screen7_FamilyControlsPriming` "Why this matters"
sheet (per `LEGAL-READINESS.md` line 24). A parallel ToS clause is drafted but **not published**:
`PRIVACY-POLICY-DRAFT-CLAUSES.md`'s "Membership & the Screen Time permission" section (bottom of
that file).

**Where the answer lands:** The drafted ToS clause needs counsel's answer on the billing-consequence
question before it can be finalized and published to `backend/public/terms/index.html`.

---

### Q16. "Investments" as a destination-type label *(INVESTMENT-COPY-COMPLIANCE-REVIEW §4 item 5)*

**Question:** Does naming the destination category "Investments" — without accompanying returns or
advice language — itself constitute investment-category recommendation or imply investment-adviser
activity?

**Context:** `Tithe/Screens/Screen9B_LinkAccounts.swift` line 154 (the card label);
`OnboardingState.swift` (`DestinationType.investments` case).

**Where the answer lands:** Record-only if confirmed acceptable; if not, requires a product
decision (rename the destination category) with engineering follow-through.

---

### Q17. Adjacent metaphorical/idiomatic strings — record-only confirmations *(INVESTMENT-COPY-COMPLIANCE-REVIEW rows 3-4, INVESTMENT-COPY-REWRITES Flag 3, Flag 4A)*

**Question:** Confirm, for the written record, that these do not create exposure:
- `"An investment in the body that carries you."` (`OnboardingState.swift` line 49,
  `TitheMethod.wellbeing.subtitle`) — metaphorical, health/body context.
- `"What you protect today compounds tomorrow."` (`Tithe/Utilities/CopyBank.swift`
  `blockScreenGreetings` pool) — "compounds" used as a pure attention metaphor with no adjacent
  dollar amount visible on the block screen.

**Context:** Both flagged as low-risk by the compliance memo, but named explicitly for the written
confirmation record since they use financial-performance vocabulary in a financial app.

**Where the answer lands:** No code change expected if confirmed; record the confirmation. If the
block screen design ever adds a visible running total or projected balance, `"compounds"` must be
pulled or rewritten per the memo's own condition.

---

### Q18. State securities-law exposure for the investment destination *(COUNSEL-PACKET §5 item 6, INVESTMENT-COPY-COMPLIANCE-REVIEW §4 item 8)*

**Question:** Beyond the federal investment-adviser/broker-dealer analysis addressed by the verbal
OK, do state securities laws (which often have broader scope than federal law) impose registration
or disclosure obligations on the investment-destination feature or its marketing copy, given the
states where Tithe will be available?

**Context:** No document in this codebase resolves this; it is explicitly carried forward as
unresolved in both source documents.

**Where the answer lands:** May affect ToS language, marketing-copy approval, or the feature's
availability by state — founder decision once counsel answers.

---

### Q19. Correct legal entity name across documents *(NEW — surfaced by this review)*

**Question:** What is the correct legal name of the contracting entity, and should it be used
consistently across all consumer-facing legal documents?

**Context:** `backend/public/terms/index.html` line 151 and `backend/public/privacy/index.html`
line 154 both name the entity **"Tithe LLC, a New York limited liability company."**
`.planning/COUNSEL-HANDOFF.md` line 22 and `AppStoreMetadata.md` line 39 both name it **"Take Your
Tithe LLC."** This is likely a factual/corporate-records question more than a legal-judgment one,
but it should be resolved with counsel's knowledge of the actual formation documents before
publishing any updated legal text, since every draft in this pack needs to know which name to use.

**Where the answer lands:** `backend/public/terms/index.html`, `backend/public/privacy/index.html`,
and `01-PRIVACY-POLICY-DRAFT.md`'s "Who we are" section — all should use whichever name is
confirmed correct.

---

### Q20. Marketing-claims review scope *(broad item, requested explicitly by the task)*

**Question:** Beyond the investment-destination copy already flagged (Q5-Q6, Q16-Q17), does
counsel want to review the full App Store listing description, subtitle, and keyword set — both
the currently live version (`AppStoreMetadata.md`) and the CMO's proposed v2.0 rewrite
(`.planning/app-store-listing-draft.md`) — for any other claims that could draw regulatory or App
Store Review scrutiny (e.g., "Wealth while you build focus" in the live description,
`AppStoreMetadata.md` line 82)?

**Context:** The live description (`AppStoreMetadata.md` line 82) contains the phrase **"Wealth
while you build focus"** — this string was not caught by the investment-destination compliance
review (which focused on `OnboardingState.swift`, `UpsellModalView.swift`,
`Screen6_Redirect.swift`, `Screen9A_KYCCollection.swift`, and `LedgerView.swift`), yet "wealth" is
explicitly listed as a **banned phrasing** in `INVESTMENT-COPY-COMPLIANCE-REVIEW.md`'s safe-language
palette ("Avoid entirely in investment-destination copy"). This is a live App-Store-facing string
that appears not to have been swept by the same review that caught the in-app strings — flagging it
here as a concrete example of why a full-listing review may be warranted, without asserting it is
itself HIGH severity (App Store listing copy is arguably one level removed from the in-app
investment-destination surfaces the compliance memo scoped to).

**Where the answer lands:** `AppStoreMetadata.md`'s Description section, if counsel wants it revised;
otherwise, confirms the existing compliance review's scope (in-app investment-destination surfaces)
was the intended scope and the listing copy is a separate, lower-priority sweep.

---

### Q21. Dwolla ToS incorporation — is the app's own ToS internally consistent with Dwolla's incorporation? *(NEW — surfaced by this review)*

**Question:** The app's ToS (`backend/public/terms/index.html`) names Dwolla as a third-party
service (line 224) and separately has a "Financial disclaimer" section referencing Dwolla's
infrastructure (line 245), but does not explicitly incorporate or reference Dwolla's Terms of
Service or Privacy Policy by name the way it does for Plaid (line 223: "You agree to your personal
and financial information being transferred, stored, and processed by Plaid in accordance with the
Plaid End User Privacy Policy"). Should Tithe's own ToS explicitly incorporate Dwolla's ToS/Privacy
by reference, parallel to the Plaid treatment, given that end users separately accept Dwolla's ToS
directly in-app (`Screen9A_KYCCollection.swift` lines 155-176)?

**Context:** The in-app acceptance flow (Screen9A) captures Dwolla ToS/Privacy acceptance directly
and independently of Tithe's own ToS. Whether Tithe's own ToS document should also reference this
is an open drafting question, not addressed in any prior document reviewed for this pack.

**Where the answer lands:** `backend/public/terms/index.html` "Third-party services" section, if
counsel wants a Dwolla-specific incorporation clause added parallel to the existing Plaid clause.

---

### Q22. Plaid-copy claim — exact wording consistency *(NEW — surfaced by this review, tied to the task's framing)*

**Question:** The task framing for this pack specifies the claim must read "Tithe does not receive
your bank login credentials." The live privacy policy instead uses two related but differently
worded sentences: "We never see, store, or have access to your full account numbers, routing
numbers, or bank login credentials" (`backend/public/privacy/index.html` line 168) and "Plaid
receives your bank credentials directly through its secure Link interface; we never see or store
them" (line 232). Please confirm which exact phrasing is the one that must be used verbatim
wherever this claim appears (privacy policy, App Store listing, in-app copy, marketing), and
whether the two live sentences above are consistent with it or need reconciling.

**Context:** `01-PRIVACY-POLICY-DRAFT.md`'s assembly notes (item 2) flags this exact question and
preserves both live sentences verbatim pending this confirmation.

**Where the answer lands:** `01-PRIVACY-POLICY-DRAFT.md` §"Bank account information" and §"Plaid" —
whichever phrasing is confirmed canonical should be used consistently across every surface that
makes this claim.

---

## Needs licensed counsel

### Q23. Per-debit authorization language at the exit moment *(NEW 2026-07-06 evening review, pairs with Q9)*

**Question:** The ACH debit authorization is captured once, at account-linking
(`Screen9B_LinkAccounts.swift`, not-pre-checked consent + `recordConsent("ach_authorization")`).
The per-session stake is user-adjustable ($1–$100) session to session. At the exit moment the
member passes two gates: a slide gesture (`EarlyExitDecisionView.swift`) that carries **no
authorization or account language**, then a confirmation screen (`ExitConfirmView.swift`) that
**does** restate the exact amount and destination before the deliberate confirm. Does Nacha's WEB
entry-class standard (or Dwolla's ODFI) require the moment-of-debit surface to also restate the
*authorization itself* (linked account identification, reference to the standing authorization),
or is amount+destination restatement plus the one-time linking authorization sufficient for
variable-amount debits? Note: the ToS (line 167) describes the slide as the confirmation moment —
if the answer requires language there, the ToS description and the screen should be reconciled in
the same pass.

**Where the answer lands:** one small-print line under the confirm control on the `.future`
branch (copy: counsel + CMO), and possibly a ToS sentence. Strictly-safer posture is available
regardless of the answer; engineering holds it until wording is blessed.

---

### Q24. Age floor with no in-app attestation *(NEW 2026-07-06 evening review)*

**Question:** The ToS requires members be 18+ (line 158), but no onboarding step collects or
attests age unless the member chooses the savings path (where Dwolla adjudicates DOB). A
charity-only or wellbeing-only member never states an age. Is a self-attestation checkbox
(record-only) required at sign-up given the app moves real money for a subset and the ToS itself
asserts the floor — and does COPPA/state-minor exposure change if we knowingly have no mechanism?

---

### Q25. Every.org donor-data disclosure *(NEW 2026-07-06 evening review)*

**Question:** Tithe transmits no PII to Every.org (verified — browser handoff only,
`CHARITY-RAIL-PRE-DECISION-MEMO.md`), but Every.org's own checkout collects the donor directly
(email, receipts, possible marketing consent). Does Tithe's ToS/privacy policy need any
disclosure about what the *destination platform* does with a member we hand off, and does
programmatic use of `success_url`/`exit_url` deep-link parameters require an Every.org partner
agreement?

---

All 25 items above (Q23–Q25 added 2026-07-06 evening from the in-app compliance-surface sweep).
This document is, in its entirety, the "needs licensed counsel" list for the
pack — it does not contain any items this team can resolve on its own. Where an item also requires
Dwolla's compliance team (Q10) or Apple Developer Relations (Q13, and possibly Q14), that is noted
inline. Where an item is paired with a required engineering fix regardless of counsel's answer
(Q2's `integrations` deletion gap), that pairing is called out explicitly so engineering does not
wait on counsel to start the code fix, while counsel's answer still determines the retention-policy
wording and the Nacha-compliance-hold question.
