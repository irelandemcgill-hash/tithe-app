# Compliance Matrix — Requirement / Evidence / Gap / Owner

**Not legal advice.** This matrix states, for each requirement, what the deployed code and
published documents currently do (with file/line citations), where a gap exists, and who must
close it. "Current implementation" describes fact, not sufficiency — a populated "current
implementation" cell is not a claim of compliance. Every row with `owner: counsel` is, by
definition, a judgment call this team cannot make.

Columns: **Requirement** · **Current implementation (file/behavior)** · **Gap** · **Owner** ·
**Status**

Status legend: **OPEN** (unaddressed) · **DRAFTED** (a fix/answer exists in draft form, not yet
confirmed/shipped) · **IMPLEMENTED** (shipped, but sufficiency still needs counsel confirmation
where owner includes counsel) · **BLOCKED** (external dependency, e.g. Dwolla production approval).

---

## 1. Nacha / ACH authorization

| Requirement | Current implementation | Gap | Owner | Status |
|---|---|---|---|---|
| ACH debit authorization must name the source account, the amount, the trigger event, and a revocation method (Nacha WEB entry-class general expectation) | `Screen9B_LinkAccounts.swift` lines 313-318 (`achAuthorizationText`): *"I authorize Tithe to debit [source] $[amount] each time I end a focus session early, and to transfer that amount to [destination]. This authorization stays in effect until I revoke it by removing my linked account in Settings or emailing support@takeyourtithe.com."* Captured via a checkbox (`TitheConsentRow`, not pre-checked) before `Continue` is enabled (line 453, `isEnabled: hasAuthorizedDebit`). | Nacha WEB authorization-template sufficiency has not been confirmed by counsel or by Dwolla's ODFI bank partner. `LEGAL-READINESS.md` line 39 lists this as still open. | counsel (+ Dwolla ODFI) | OPEN |
| No debit may proceed without a valid stored authorization | `LEGAL-READINESS.md` line 16: hard-fail removed the generic fallback string in `SettlementService`/`ConsequenceService`; missing authorization routes to `.needsRelink` / records the obligation as `.owed` instead of debiting. | None identified — engineering-verified behavior. | eng (done) | IMPLEMENTED |
| Authorization must be retained in an auditable manner, not just a client-local copy | `recordConsent` (`backend/functions/index.js` lines 1202-1231) writes to `users/{uid}/consents` via the Admin SDK with server timestamp + request IP; `firestore.rules` lines 53-55 deny **all** client read/write on `consents`, so the record cannot be altered or back-dated from a client. `Screen9B_LinkAccounts.swift` line 460 calls `recordConsent(type: "ach_authorization", text: authText)`; a device-local `UserDefaults` copy is kept as a fallback (line 458-459). | Whether this architecture meets Dwolla's Platform Agreement "auditable manner" standard and any federal e-signature (ESIGN) expectation is unconfirmed — `COUNSEL-HANDOFF.md` item #4(b). | counsel (+ Dwolla compliance) | DRAFTED — implemented, sufficiency unconfirmed |
| Two-year minimum retention for ACH authorization records | `PRIVACY-POLICY-DRAFT-CLAUSES.md` Clause 3 states a 2-year retention policy. | **Conflicts with shipped code.** `deleteAccount` (`backend/functions/index.js` line 1334) unconditionally purges the `consents` and `transfers` subcollections on account deletion — there is no compliance-hold logic that would make a 2-year retention promise true if a user deletes their account before that period elapses. See `01-PRIVACY-POLICY-DRAFT.md` Data Retention section for the full analysis. | counsel (does Nacha require retention to survive user-initiated deletion?) + eng (implement the hold if so) | OPEN — direct code/policy conflict |
| User must be able to revoke ACH authorization | `revokeBankAuthorization` (`backend/functions/index.js` lines 1241-1287): removes both Dwolla funding sources (`POST {removed: true}`), clears `dwollaSourceFundingUrl`/`dwollaDestFundingUrl`, writes an `ach_revocation` consent record. Exposed as a destructive "Remove linked accounts" action in Settings per `LEGAL-READINESS.md` line 23. Explicitly documented as **prospective-only**: "Does NOT touch already-owed obligations — revocation stops FUTURE debits only" (index.js line 1239). | None identified in the revocation mechanism itself. Confirm the "prospective-only" scope is adequately disclosed to users (it appears in the code comment and the authorization text's revocation clause, but confirm the in-app Settings copy states this too). | eng (confirm Settings copy) + counsel (confirm scope is legally adequate) | IMPLEMENTED — scope-disclosure needs confirming |

---

## 2. KYC / BSA (Dwolla-adjudicated)

| Requirement | Current implementation | Gap | Owner | Status |
|---|---|---|---|---|
| Verified-customer KYC (name, address, DOB, SSN last-4) required for me-to-me ACH | `createDwollaCustomer` (`backend/functions/index.js` lines 378-466): builds a `verifiedBody` with `type: "personal"` when `address1, city, state, postalCode, dateOfBirth, ssn` are all present (`hasKyc` check, line 395); otherwise creates an `unverifiedBody` (`type: "unverified"`) — a backend fallback branch only, **not** a charity mechanism: charity rides Every.org, not Dwolla, and since 2026-07-06 no path other than the savings flow creates Dwolla customers (eager at-sign-up creation removed from `AuthService.swift`). Collected via `Screen9A_KYCCollection.swift`, which always submits the full KYC payload. | None in the collection/transmission mechanism. Note that Dwolla, not Tithe, adjudicates verification — Tithe surfaces the result. | eng (done) | IMPLEMENTED |
| App must handle all Dwolla KYC adjudication states, not just success | `Screen9A_KYCCollection.swift` lines 273-284 switches on `.verified / .retry / .unverified / .needsDocument / .suspended / .failed`, each with distinct user-facing copy (e.g., `.needsDocument` → "Email support@takeyourtithe.com and we'll help you finish"). `LEGAL-READINESS.md` line 25 confirms this (L4). | None identified. | eng (done) | IMPLEMENTED |
| SSN is not stored by Tithe | `Screen9A_KYCCollection.swift` doc comment (lines 12-14) + local-only `@State` (lines 25-33); `createDwollaCustomer`'s `persist()` helper (index.js lines 407-411) writes only `dwollaCustomerUrl/Status/Type`, never KYC fields; log audit confirmed in `LEGAL-READINESS.md` line 28 ("SSN is never written to console.log/console.error"). | Whether this holds against **platform-level** logging outside the team's direct `console.log` calls (Cloud Functions request logs, Google Cloud infrastructure logs, any error-tracking SDK that could capture request bodies) is unconfirmed — this is the same gap as `COUNSEL-HANDOFF.md` item #4(d). | counsel (+ possibly a security/infra review) | DRAFTED — code-level claim verified; platform-level claim open |
| Exit-moment authorization surface — does the moment of debit need to restate the standing ACH authorization? | Two gates precede any debit: `EarlyExitDecisionView.swift` (slide gesture — **no** authorization/account language) then `ExitConfirmView.swift` (**restates exact amount + destination** before a deliberate confirm). One-time authorization captured at `Screen9B` linking. ToS line 167 describes the slide as "confirm the transfer" — a [FACT-CHECK]: the slide exists but carries no authorization text; the *following* screen carries amount/destination. | Whether Nacha WEB / Dwolla ODFI requires the authorization itself (not just amount) restated per-debit is **Q23** (added 2026-07-06 evening). A strictly-safer small-print line is staged pending counsel + CMO wording. | counsel (+ CMO copy) | OPEN — Q23 |
| Dwolla verified-customer creation requires end-user acceptance of Dwolla's Customer ToS | `Screen9A_KYCCollection.swift` lines 37-41, 155-176: a not-pre-checked `TitheConsentRow` gates `Continue` (line 228, `canSubmit`); links to `LegalLinks.dwollaTerms` / `LegalLinks.dwollaPrivacy` (Dwolla's own hosted pages) open in a sheet. Acceptance recorded via `recordConsent(type: "dwolla_tos", version: "dwolla-tos-v1")` (line 266) only when the result is `.verified` (line 261-267). | Whether the checkbox mechanism and the version string (`"dwolla-tos-v1"`) meet Dwolla's "express consent" standard, and whether there's an obligation to detect and force re-acceptance if Dwolla's ToS version changes, is unconfirmed — `COUNSEL-HANDOFF.md` item #4(a)/(c). | counsel (+ Dwolla compliance) | DRAFTED — implemented, sufficiency + version-tracking obligation unconfirmed |

---

## 3. State money-transmitter question (pass-through / no-custody posture)

| Requirement | Current implementation | Gap | Owner | Status |
|---|---|---|---|---|
| Tithe must not itself require money-transmitter licensing if it "facilitates" ACH transfers while Dwolla is the licensed mover | Architecture: Dwolla, Inc. executes every ACH transfer (`initiateDwollaTransfer`, index.js lines 595-811); Tithe never holds funds — `TITHE-NORTH-STAR-VISION.md` §7 states explicitly: *"Consequence money is not revenue, not float, and never Tithe's to touch... a pass-through with no Tithe fee."* ToS "Financial disclaimer" section (`backend/public/terms/index.html` lines 244-246): *"Tithe is not a bank, money transmitter, broker-dealer, or financial advisor... Tithe does not participate in the movement of funds beyond initiating authorized transfer requests."* | This is the single highest-priority unresolved legal question in the entire pack. `COUNSEL-HANDOFF.md` #1 calls it "highest priority," and `LEGAL-READINESS.md` states it gates public launch. No document in this codebase can answer whether Dwolla's licensing shields Tithe or whether Tithe has independent licensing obligations. | **counsel** | OPEN — gates public real-money launch |
| Charity-send and investment-destination framing must not itself change the money-transmitter analysis | Charity: the member donates directly on **Every.org's hosted checkout** — Tithe builds the URL (`Tithe/Services/DonationService.swift`) and presents it in a SafariView (`TitheApp.swift`); **no Dwolla involvement, Tithe is never in the flow of funds, and no Tithe-controlled money-movement mechanism exists on this path** (matches the KYC row above; full trace in `.planning/risk/CHARITY-RAIL-PRE-DECISION-MEMO.md`). Investment: same me-to-me ACH rail, same Dwolla verified-customer/Plaid architecture as savings — no new money-movement mechanism, only a different destination account type (`COUNSEL-PACKET-investment-and-tos.md` §2). | Whether adding an investment destination changes the money-transmitter or broker-dealer analysis is explicitly called out as unresolved in `INVESTMENT-COPY-COMPLIANCE-REVIEW.md` §4 item 8 ("State securities laws"). | counsel | OPEN |

---

## 4. Investment-destination framing (from the packet)

| Requirement | Current implementation | Gap | Owner | Status |
|---|---|---|---|---|
| Written confirmation of the 2026-06-05 verbal OK to offer an investment/brokerage destination | `COUNSEL-PACKET-investment-and-tos.md` records the verbal OK and requests written confirmation "conditioned on Tithe having clear Terms of Service covering the investment destination." | **Written confirmation has not issued.** Every downstream artifact (ToS clauses, copy rewrites, the "Investments" destination type's continued existence) is held pending this. | **counsel** (founder to obtain in writing) | OPEN — blocks all downstream investment-destination work |
| ToS must cover the investment destination (the condition counsel attached to the verbal OK) | Draft closing sections exist in `.planning/TOS-INVESTMENT-DRAFT-CLAUSES.md` (a new "Investment redirects" sub-section, generalized "savings"→"savings or investment" language, a disclaimer that Tithe does not select/recommend/manage securities). **Not yet applied** to the live ToS (`backend/public/terms/index.html`, which as of this read still says only "a transfer to your savings" (line 154) and "the savings redirect" (line 158) — the investment destination is not named anywhere in the operative ToS text). | The live ToS does not yet reflect the investment destination at all. Publishing requires: (1) counsel approval of the draft clauses, (2) applying them to `index.html`, (3) `firebase deploy --only hosting`. | counsel (approve) → founder (publish) | DRAFTED — not published |
| Copy must avoid investment-advice / returns / performance implications (attorney's stated guardrail) | Full line-by-line flag table in `INVESTMENT-COPY-COMPLIANCE-REVIEW.md` (14 rows); exact rewrites staged in `INVESTMENT-COPY-REWRITES.md` (ready-to-paste strings for `OnboardingState.swift`, `UpsellModalView.swift`, `CopyBank.swift`, `Screen6_Redirect.swift`, `Screen9A_KYCCollection.swift`, `LedgerView.swift`). **None of these rewrites have shipped** — both documents explicitly hold them pending counsel sign-off. | Two HIGH-severity strings remain live in the app today: `"Grow your future."` (`OnboardingState.swift` line 23, `DestinationType.investments.subtitle`) and `"That's $[amount] invested in your future."` (`UpsellModalView.swift` lines 54-56). Per `LEGAL-READINESS.md`'s framing, these should be fixed "before launch regardless of counsel outcome" per the compliance memo's own recommendation, but the **replacement string** still needs counsel confirmation. | counsel (confirm rewrite) + eng (ship it) | OPEN — HIGH-severity strings still live |
| "Investments" as a destination-type label must not itself constitute investment-category advice | `Screen9B_LinkAccounts.swift` line 154 — `"Investments"` is the card label; compliance memo (`INVESTMENT-COPY-COMPLIANCE-REVIEW.md` row 7) assesses this as "fine — functional descriptor," but flags that counsel should confirm in writing. | Not counsel-confirmed. | counsel | OPEN |
| Whether naming an "investment account" in App-Store-facing copy triggers Guideline 3.2.1(viii) exposure | `.planning/app-store-listing-draft.md` §8 open question #1 (CMO's own draft flags this); `AppStoreMetadata.md`'s current live description does not use the phrase "investment account" at all (it says only "personal savings" — see `AppStoreMetadata.md` line 74). | The CMO's *proposed* v2.0 listing (not yet the live one) includes "your own savings or investment account" (`app-store-listing-draft.md` line 67) — this is a draft, not shipped. Confirm before any listing update ships. | counsel | OPEN |

---

## 5. Reg E considerations

| Requirement | Current implementation | Gap | Owner | Status |
|---|---|---|---|---|
| Determine whether Regulation E (EFTA) applies to Tithe-facilitated ACH debits, and whether the ToS liability waiver is enforceable | ToS "Limitation of liability" section (`backend/public/terms/index.html` lines 251-260): disclaims liability for "Failed or delayed ACH transfers due to bank or payment processor issues" and caps total liability at 12 months of subscription fees paid. | Whether Reg E applies at all to this transaction type, and whether this liability-waiver language impermissibly waives consumer rights Reg E protects, is entirely unresolved — `COUNSEL-HANDOFF.md` #3. | **counsel** | OPEN |

---

## 6. App Store Guideline 3.2.1(viii), 4.10, 5.1.1(v)

| Requirement | Current implementation | Gap | Owner | Status |
|---|---|---|---|---|
| 3.2.1(viii) — money-management apps "should be submitted by the financial institution performing such services" | `AppStoreMetadata.md` lines 257-259 contains a drafted reviewer-notes response: *"Tithe is a technology platform, not the financial institution that performs money movement. ACH transfers are executed by Dwolla, Inc... (If review requires the submitting entity to be the licensed institution, we will engage Apple Developer Relations; state money-transmitter licensing is under separate counsel review.)"* | Counsel has not confirmed this framing is defensible, and Apple Developer Relations has not been engaged pre-submission per `COUNSEL-HANDOFF.md` #5's recommendation. | counsel (+ optionally Apple Developer Relations) | DRAFTED — response staged, not confirmed |
| 4.10 — monetizing Screen Time / Family Controls APIs | `AppStoreMetadata.md` lines 253-255: drafted response frames the subscription as paying for "the full Tithe service," with the Screen Time API as "one mechanism within that service... not a standalone paid feature." | Counsel/Apple confirmation not obtained; this is the same open item as `LEGAL-READINESS.md`'s App Store domain verdict (NO-GO, "4.10 Screen Time monetization"). | counsel | DRAFTED — response staged, not confirmed |
| 5.1.1(v) — account deletion required | `deleteAccount` (`backend/functions/index.js` lines 1289-1359) implements full deletion: Plaid `itemRemove`, Dwolla customer deactivation, Firestore subcollection purge, user-doc delete, Firebase Auth user delete. Referenced directly in the function's own doc comment: "Required by Apple App Store Review Guidelines (5.1.1) and Plaid production requirements." | **The subcollection purge list is incomplete** — see the `integrations` gap below (row in §8). This is a functional gap in the deletion flow itself, not a 5.1.1 compliance question per se, but it undermines the "full account deletion" claim the function's own comment makes. | eng | OPEN — code gap, not a legal judgment call |
| Listing accuracy — description must match actual money-movement mechanism | `LEGAL-READINESS.md` line 18 confirms a prior fix: *"App Store description corrected — no longer claims transfers happen 'via Plaid' (Dwolla moves money; Plaid verifies)"* in `AppStoreMetadata.md`. Current live description (`AppStoreMetadata.md` line 76) reads: "A transfer to your own savings account" — accurate, does not name a provider. | None identified against the currently *live* description. The CMO's v2.0 draft (`app-store-listing-draft.md`) is not live and carries its own open legal question (investment-account naming, row above). | eng (done for the live copy) | IMPLEMENTED (live copy) |

---

## 7. Family Controls entitlement and disclosure

| Requirement | Current implementation | Gap | Owner | Status |
|---|---|---|---|---|
| Entitlement declared correctly for production distribution | `LEGAL-READINESS.md` line 27: entitlement `com.apple.developer.family-controls` is declared in all four `.entitlements` files (confirmed), but "manual check still needed: confirm the App Store distribution provisioning profile grants it." | Manual verification in the Apple Developer portal / Xcode signing has not been confirmed as complete. | eng/founder | OPEN — manual check, not a legal question |
| 3-strike access revocation (revoking Family Controls permission 3x during active sessions suspends app access until the permission is re-granted — CORRECTED 2026-08-02: the code terminates nothing; no StoreKit call, billing untouched, fully recoverable) must be disclosed | `LEGAL-READINESS.md` line 24 confirms disclosure shipped: `Screen7_FamilyControlsPriming` "Why this matters" sheet now states that revoking the permission during an active session is a strike, and three strikes revokes membership. A parallel ToS clause is drafted in `PRIVACY-POLICY-DRAFT-CLAUSES.md`'s "Membership & the Screen Time permission" section (bottom of that file). | The ToS clause is **drafted, not published** to `backend/public/terms/index.html` — the live ToS does not currently mention the 3-strike mechanic at all. Separately, whether conditioning a paid subscription on maintaining an OS-level permission — and terminating it on revocation — is permissible under California's auto-renewal law and general consumer-protection principles is entirely unresolved (`COUNSEL-HANDOFF.md` #8). What "membership is revoked" means for billing (immediate access loss? auto-renewal cancellation? refund?) is also undefined. | counsel | OPEN — both the legal question and the ToS-publication step are open |
| Family Controls data-scope disclosure accuracy | `LEGAL-READINESS.md` line 26: Screen7 disclosure tightened to scope "no data leaves your device" specifically to app-selection data. | Confirm this in-app disclosure and the privacy policy's Family Controls sentence (see `01-PRIVACY-POLICY-DRAFT.md` §"Apple (App Store, HealthKit, Family Controls)") say the same thing — cross-consistency check, not a legal judgment call. | eng | OPEN — consistency check |

---

## 8. Google Calendar Limited Use (cross-referenced with privacy draft)

| Requirement | Current implementation | Gap | Owner | Status |
|---|---|---|---|---|
| Published privacy policy must disclose Google Calendar data access before Google OAuth verification for sensitive scopes | Full draft clause exists (`PRIVACY-POLICY-DRAFT-CLAUSES.md` Clauses 5-6; consolidated into `01-PRIVACY-POLICY-DRAFT.md` in this pack). **Not published** — the live privacy policy has no Google Calendar section at all. | Cannot pass Google OAuth verification for the `calendar.app.created` scope until this is published and counsel-confirmed. | counsel (confirm) → founder (publish) | OPEN |
| OAuth refresh token deleted on disconnect and on account deletion | Explicit disconnect flow: confirm the specific handler (not fully traced in this review — verify against the Google Calendar disconnect Cloud Function). **Account deletion: confirmed NOT implemented.** `deleteAccount`'s subcollection purge list (`backend/functions/index.js` line 1334) is `["plaidItems", "transfers", "sessionEvents", "connections", "consequences", "consents"]` — **`integrations` is absent**, and the Google Calendar refresh token lives at `integrations/googleCalendar` (confirmed at lines 1380, 1459, 1511). | **This is a confirmed code gap, not a legal judgment call.** Deleting a Tithe account today does not delete the stored Google Calendar OAuth refresh token. This directly contradicts the drafted privacy-policy claim that the token "is deleted immediately upon disconnection or account deletion." | **eng** (add `"integrations"` to the `deleteAccount` subcollection list) | **OPEN — engineering fix, sequence before publishing the Calendar privacy section's account-deletion claim** |
| Limited Use disclosure (no sale, no ads, no generalized-model training, deletion on disconnect) | `PRIVACY-POLICY-DRAFT-CLAUSES.md` Clause 6 — five-part disclosure drafted, not yet published. | Counsel confirmation that all five subsections satisfy the current Google API Services User Data Policy version, and treatment of Firebase/Google Cloud as processors under that policy. | counsel | OPEN |

---

## 9. GLBA Safeguards Rule applicability

| Requirement | Current implementation | Gap | Owner | Status |
|---|---|---|---|---|
| Determine whether Tithe qualifies as a "financial institution" under GLBA, and if so what Safeguards Rule obligations apply (e.g., written information-security program) | ToS "Security" section (`backend/public/terms/index.html` lines 233-241) and privacy policy "Organizational security practices" section (`backend/public/privacy/index.html` lines 249-265) describe access control, zero-trust architecture, periodic reviews, EOL software monitoring, and vulnerability scanning — these read as informal descriptions of security practices, not an explicit GLBA Safeguards Rule program. | Whether GLBA applies at all, and if so whether a *formal, documented* written information-security program (distinct from the narrative security section in the ToS/privacy policy) is required, is entirely unresolved — `COUNSEL-HANDOFF.md` #2. | **counsel** | OPEN |

---

## Needs licensed counsel

Every row above marked `owner: counsel` (alone or paired with eng/Dwolla/Apple) is, by definition,
outside this team's authority to resolve. Consolidated list, in the priority order of
`00-INDEX.md`:

1. State money-transmitter licensing (§3) — the single highest-priority item.
2. GLBA Safeguards Rule applicability (§9).
3. Reg E applicability + liability-waiver enforceability (§5).
4. Dwolla Platform Agreement: consent-language sufficiency, "auditable manner" record sufficiency,
   ToS version-tracking obligation, SSN-transit security (§1, §2).
5. App Store Guideline 3.2.1(viii) submission-entity risk + whether to pre-engage Apple Developer
   Relations (§6).
6. Guideline 4.10 Screen Time monetization framing (§6).
7. CCPA/CPRA sufficiency of the privacy policy, other-state privacy law applicability, Dwolla/Plaid
   classification under CCPA (§ cross-referenced to `01-PRIVACY-POLICY-DRAFT.md`).
8. Nacha WEB authorization-template sufficiency + the ACH-retention-vs.-deletion conflict (§1).
9. 3-strike access-revocation disclosure and billing-gap question (§7) — CORRECTED 2026-08-02:
   formerly framed as "subscription-termination legality"; the code terminates nothing (see
   Q15's correction note in 04-COUNSEL-QUESTIONS.md).
10. The full investment-destination question set: written confirmation of the verbal OK, ToS
    sufficiency, copy rewrites, "Investments" label, state securities exposure (§4).
11. Google Calendar Limited Use disclosure sufficiency, once the `deleteAccount`/`integrations`
    code gap is fixed (§8).
12. Correct legal entity name across all documents (Tithe LLC vs. Take Your Tithe LLC) — likely
    fact, but should be confirmed with counsel's knowledge of the actual formation documents.
