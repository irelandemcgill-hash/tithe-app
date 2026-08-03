# Counsel Pack — Index

**Not legal advice.** This pack is the founder's team's work product, assembled to stage every
document, cross-reference, and open question for licensed counsel's return. Nothing in this pack,
or in any document it references, may be treated as "compliant," "cleared," or "approved" until a
licensed attorney (and, where noted, Dwolla's compliance team or Apple Developer Relations)
confirms it in writing. PREP ONLY — this pack flags legal questions; it does not answer them.

Prepared: 2026-07-06. Source of truth verified against code and rules on this date — see
"Grounding" below.

**Addendum — 2026-07-06 evening:** three questions added from an in-app compliance-surface sweep
(Q23 per-debit authorization language at the exit moment; Q24 age floor with no attestation; Q25
Every.org donor-data disclosure) plus a matching compliance-matrix row. Same evening, the two
engineering halves of **Q2 landed in code**: `integrations` (Google Calendar OAuth token) joined
the `deleteAccount` purge list, and an ACH retention-hold seam now exists behind a single
constant — counsel's Nacha answer becomes a one-boolean flip, not a build.

**Correction log — 2026-07-06 (same-day, pre-handoff):** charity-rail language reconciled across
the pack. Charity rides **Every.org only** (the member donates on Every.org's own checkout; Tithe
is never in the flow of funds) — `04` Q1, `01` Dwolla clause, and `02` KYC row were corrected;
`03-APP-REVIEW-NOTES.md` already said this correctly. A same-day code change accompanies the
corrections: Dwolla customer creation is now deferred to the savings path (`AuthService.swift` —
members on the charity or wellbeing paths share no data with Dwolla).
**Second pass, same day:** the charity-framing cell in `02`'s money-transmitter section (row
"Charity-send and investment-destination framing") still carried the superseded "Dwolla-executed
send to a 501(c)(3)" language, contradicting the corrected KYC row — fixed. Full code-verified
trace of the charity rail: `.planning/risk/CHARITY-RAIL-PRE-DECISION-MEMO.md`.

**Correction log — 2026-07-14 (Google Calendar disconnect LIVE, pre-send refresh):** the 01
draft's disconnect COUNSEL FLAG and its Evidence block were updated from built-pending-deploy to
the shipped state: `disconnectGoogleCalendar` deployed to production 2026-07-09 (verified; ledger
row in `backend/functions/DEPLOYED.md`), the Settings control shipped in TestFlight build 2.0
(14) on 2026-07-11, and the disconnect → reconnect round trip was founder-verified on hardware
2026-07-13. The 2026-07-09 entry below is superseded on one point: the publication precondition
it kept open (deploy + build) is now satisfied — the paragraph describes shipped, verified
behavior and awaits only counsel's review. The stale in-code doc comment this pack previously
cited as evidence of no-disconnect (`GoogleCalendarService.swift` "connect-only… later phases")
was corrected the same day.

**Correction log — 2026-07-09 (Google Calendar disconnect shipped in code):** the 01 draft's
Google Calendar "Disconnection and deletion" paragraph was rewritten from deletion-only to the
Settings-disconnect description, because the control now exists in code (SettingsView row +
`disconnectGoogleCalendar` callable: revokes at Google's endpoint + deletes the stored token; 6
backend tests). Flag updated, NOT removed: publication still gated on the founder-run deploy +
the next TestFlight build carrying the Settings control. Resolves the 2026-07-08
promised-but-unbuilt flag and the Limited Use open question's factual premise.

**Correction log — 2026-07-08 (code-grounded privacy audit, pre-handoff):** five factual mismatches
between `01-PRIVACY-POLICY-DRAFT.md` and shipping code, found by re-reading the code this pack cites
against the draft two days after assembly. All five are corrected in place in `01`; this entry is
the required cross-reference.
1. **"What we don't collect: Usage analytics or behavioral tracking" (`01`, "What we don't collect"
   section) was false.** The app writes first-party, uid-keyed product events:
   `Tithe/Services/ActivationMilestones.swift` (onboarding/first-session funnel timestamps mirrored
   to `users/{uid}`), `Tithe/Services/ConsequenceTelemetry.swift` (armed/fired/rearmed counters by
   stake method, mirrored to `users/{uid}`), and `writeSessionEvent`
   (`Tithe/Services/CommunityService.swift:350-364`, unconditional for every signed-in user). This
   also matches the App Privacy label being submitted (Usage Data, Product Interaction, Linked,
   Analytics). `01`'s bullet is corrected to disclose first-party product-event collection while
   confirming no third-party analytics or advertising SDKs are used.
2. **Sign-in method overstated (`01`, "Account information" section, plus the same claim repeated in
   the "Firebase (Google)" third-party-services section).** The draft said accounts are created "via
   Sign in with Apple or email and password," and separately that Firebase "powers Sign in with
   Apple and email/password authentication flows." Tithe ships Sign in with Apple only —
   `Tithe/Screens/Screen3_SignIn.swift` and `Tithe/Services/AuthService.swift` have no email/password
   path, and `Tithe/Tithe.entitlements` declares `com.apple.developer.applesignin` with no
   corresponding provider. Both instances corrected.
3. **Google Calendar section (`01`, "Google Calendar data" section, plus the "Your rights"
   disconnect bullet and the "How we use your data" Calendar sync bullet) described unshipped
   Phase 2-3 behavior as shipped.** The shipped code
   (`backend/functions/index.js:1927-2077` — `connectGoogleCalendar` and `getGoogleCalendarStatus`)
   is connect-only: PKCE token exchange, refresh-token storage, and creation of one "Tithe"
   calendar. There is no event read/write, no sync in either direction, and no standalone disconnect
   control (`Tithe/Services/GoogleCalendarService.swift:19-20` says so directly;
   `Tithe/Screens/SettingsView.swift:172` disables the connect row once connected, with no disconnect
   action reachable). The only way to remove the stored token today is full account deletion, which
   does work (`integrations` was added to `deleteAccount`'s subcollection purge list
   `backend/functions/index.js:1835-1838`, as this same pack's 2026-07-06 addendum already noted).
   `01` is rewritten to describe only shipped behavior and carries a counsel flag: shipping with
   account deletion as the only removal path, and no dedicated disconnect control, is a Google API
   Services User Data Policy (Limited Use) verification question, not just a wording question. Item
   6 of `01`'s own "Needs licensed counsel" list is updated to match.
4. **IP-address retention under-disclosed (`01`, "Account information" section).** The draft said IP
   is collected "at the time of Dwolla account creation." True but incomplete:
   `recordConsent` (`backend/functions/index.js:1714-1725`) and `revokeBankAuthorization`
   (`backend/functions/index.js:1773-1781`) each write the caller's IP into `users/{uid}/consents` on
   every ACH authorization and revocation event. `01` is expanded to disclose this, framed as the
   Nacha/Dwolla auditable-record positive it is, not just a new collection point.
5. **SSN disclosure strengthened (`01`, "Identity information for verified (savings) customers"
   section).** The clause already correctly stated the SSN is collected only for the savings path,
   sent to Dwolla once, and not persisted by Tithe (`Tithe/Screens/Screen9A_KYCCollection.swift:139`
   truncates input to 4 digits; `Tithe/Services/BankConnectionService.swift:410`'s doc comment: "SSN
   is passed through to Dwolla, never persisted by us"; `backend/functions/index.js`'s `persist()`
   helper, lines 461-465, writes only `dwollaCustomerUrl`/`Status`/`Type`). Added "or to Tithe's own
   application logs," independently re-verified against the current `createDwollaCustomer`'s five
   log call sites (none log `ssn`, `address1`, or `dateOfBirth`). The existing `[COUNSEL]` flag about
   platform-level (Google Cloud infrastructure) logging outside Tithe's own code is unchanged and
   still open — this correction narrows what is claimed, it does not close that question.

Stale line-number citations inside the paragraphs touched by corrections 3 and 5 were also updated
to match the current `backend/functions/index.js` (the file has moved since this pack's 2026-07-06
assembly — e.g. `createDwollaCustomer` is now at line 428, not ~386). This pass did not audit every
citation in `01`; only the ones inside the five corrected paragraphs were re-verified. No other pack
file was changed.

---

## How to use this pack

Counsel's time should go to **judgment calls flagged [COUNSEL]**, not to re-discovering what the
app already does. Every requirement in `02-COMPLIANCE-MATRIX.md` cites the file/line where current
behavior lives. Every paragraph in `01-PRIVACY-POLICY-DRAFT.md` is tagged so counsel can skip
`[STANDARD]` boilerplate and go straight to `[COUNSEL]` and `[FACT-CHECK]` items.

**Read order recommended for counsel:** this index → `04-COUNSEL-QUESTIONS.md` (the numbered asks)
→ `02-COMPLIANCE-MATRIX.md` (requirement-by-requirement grounding) → `01-PRIVACY-POLICY-DRAFT.md`
(the document that needs sign-off to publish) → `03-APP-REVIEW-NOTES.md` (lower priority — a
drafting aid, not a legal question).

---

## Grounding — what this pack was built from

Read in full before assembly (all under `/Users/irelandmcgill/Tithe/`):

| Doc | Role |
|---|---|
| `.planning/COUNSEL-HANDOFF.md` | The original 10-item question list sent to counsel (2026-06-03, updated 2026-06-05) |
| `.planning/LEGAL-READINESS.md` | Engineering remediation tracker — what's fixed, what's still open |
| `.planning/PRIVACY-POLICY-DRAFT-CLAUSES.md` | Draft insert-clauses for SSN, Dwolla data, retention, CCPA, Google Calendar |
| `.planning/COUNSEL-PACKET-investment-and-tos.md` | The investment-destination sign-off request |
| `.planning/INVESTMENT-COPY-COMPLIANCE-REVIEW.md` | Line-by-line copy flag table for investment-destination language |
| `.planning/INVESTMENT-COPY-REWRITES.md` | Exact proposed replacement strings (on hold pending counsel) |
| `.planning/TOS-INVESTMENT-DRAFT-CLAUSES.md` | Draft ToS sections closing the investment-destination gap |
| `.planning/DWOLLA-PRODUCTION-CHECKLIST.md` | Dwolla production-application readiness (external gate, not a counsel item) |
| `.planning/TITHE-NORTH-STAR-VISION.md` §7 | Business-model framing: "Tithe never takes a cut," pass-through posture |
| `backend/firestore.rules` | Deployed security rules — confirms what's server-managed vs. client-writable |
| `backend/functions/index.js` | Deployed Cloud Functions — `createDwollaCustomer`, `initiateDwollaTransfer`, `recordConsent`, `revokeBankAuthorization`, `deleteAccount`, Google Calendar integration handlers |
| `backend/functions/PAYMENTS-NOTES.md`, `PRODUCTION-CUTOVER.md` | Rail configuration and cutover mechanics |
| `Tithe/Screens/Screen9A_KYCCollection.swift`, `Screen9B_LinkAccounts.swift` | Shipped end-user consent capture (Dwolla ToS acceptance; ACH debit authorization) |
| `Tithe/Views/LegalConsentView.swift` | The consent UI component + `LegalLinks` |
| `Tithe/Views/TermsOfServiceView.swift`, `PrivacyPolicyView.swift`, `LegalWebView.swift` | In-app legal-doc loaders (both point at `takeyourtithe.com`) |
| `backend/public/terms/index.html`, `backend/public/privacy/index.html` | **The live, published legal pages** — eff. May 13, 2026 |
| `AppStoreMetadata.md` | App Store listing + reviewer-notes draft (sandbox-active, production variant staged) |
| `.planning/app-store-listing-draft.md` | CMO's v2.0 listing rewrite with its own open legal question |

**A material finding surfaced during this read, not previously documented:** the live privacy
policy (`backend/public/privacy/index.html`, eff. 2026-05-13) contains **no SSN disclosure, no
CCPA/California section (only a "New York residents" section), and no Google Calendar / Limited
Use section.** The draft clauses in `PRIVACY-POLICY-DRAFT-CLAUSES.md` were written to close these
exact gaps but **have not been published.** `01-PRIVACY-POLICY-DRAFT.md` in this pack is the first
assembled, publish-ready draft that consolidates them. See `02-COMPLIANCE-MATRIX.md` row "Privacy
policy — SSN/CCPA/Calendar disclosure" for the gap detail, and `04-COUNSEL-QUESTIONS.md` Q1.

A second finding: `deleteAccount` (`backend/functions/index.js:1289-1359`) purges Firestore
subcollections `["plaidItems", "transfers", "sessionEvents", "connections", "consequences",
"consents"]` — **this list does not include `integrations`**, the collection holding the Google
Calendar OAuth refresh token (`backend/functions/index.js:1380, 1459, 1511`). The drafted privacy
clause states "The OAuth refresh token is deleted immediately upon disconnection or account
deletion" (`PRIVACY-POLICY-DRAFT-CLAUSES.md` Clause 5) — as currently coded, account deletion does
**not** delete it. See `04-COUNSEL-QUESTIONS.md` Q2 and `02-COMPLIANCE-MATRIX.md`.

---

## Pack contents

| # | Document | Status | Question(s) counsel must answer |
|---|---|---|---|
| 1 | `00-INDEX.md` (this doc) | Informational | None — navigation only |
| 2 | `01-PRIVACY-POLICY-DRAFT.md` | **Needs counsel** — complete draft, not yet published | Is this draft sufficient to publish as the operative `takeyourtithe.com/privacy`? Which `[COUNSEL]`-tagged paragraphs need rewording? Does the SSN/CCPA/Calendar content close the gaps identified above? |
| 3 | `02-COMPLIANCE-MATRIX.md` | **Needs counsel** — requirement/evidence/gap/owner matrix | Per-row: is current implementation sufficient for the cited rule? Where "owner: counsel," what is the answer? |
| 4 | `03-APP-REVIEW-NOTES.md` | Draft — informational for counsel, actionable for founder | Does the money-movement framing (no custody, no Tithe fee, Dwolla-executed) match counsel's read of Guideline 3.2.1(viii) risk? |
| 5 | `04-COUNSEL-QUESTIONS.md` | **Needs counsel** — the numbered ask list | See document — 22 numbered questions, each tied to a document/screen/flow |

### Status legend
- **draft** — team work product, not reviewed by counsel, not published/shipped.
- **needs-counsel** — cannot be relied upon, shipped, or published until a licensed attorney (or,
  where noted, Dwolla compliance / Apple Developer Relations) confirms it in writing.
- **informational** — background/context; not itself a document requiring sign-off, but may
  contain individual flagged items that do.

---

## Launch-blocking priority order

This is the sequence in which unresolved items block real-money go-live or public App Store
submission, highest first. (Full detail in `02-COMPLIANCE-MATRIX.md` and `04-COUNSEL-QUESTIONS.md`.)

1. **Dwolla production approval** — external gate, not a counsel deliverable, but nothing below
   matters until this is issued. Tracked in `.planning/DWOLLA-PRODUCTION-CHECKLIST.md`.
2. **State money-transmitter licensing analysis** — highest-priority open legal question
   (`COUNSEL-HANDOFF.md` #1). Gates public real-money launch.
3. **Privacy policy publication** — the live policy has a disclosure gap (SSN, CCPA, Calendar)
   that must close before or at the same time real money starts moving for any user, and before
   Google OAuth verification for Calendar scopes can pass.
4. **Investment-destination written sign-off** — verbal OK given 2026-06-05; written confirmation
   still outstanding. Blocks "Fund Your Future" copy, the ToS investment-destination clauses, and
   the "Investments" destination type's continued existence, per the hold instructions in
   `COUNSEL-PACKET-investment-and-tos.md` and `INVESTMENT-COPY-REWRITES.md` §5.
5. **Dwolla Platform Agreement confirmations** (consent language, auditable-record sufficiency,
   ToS version-tracking obligation, SSN-transit security) — needed before Dwolla will approve
   production, independent of the state-licensing question.
6. **Nacha ACH authorization sufficiency** — the authorization text is implemented and hard-fails
   without it; counsel/ODFI confirmation of the template itself is still open.
7. **App Store Guideline 3.2.1(viii) submission-entity risk** — drafted reviewer-notes language
   exists (`AppStoreMetadata.md`); counsel confirmation (and possibly a pre-submission Apple
   Developer Relations inquiry) is still open.
8. **Reg E / GLBA Safeguards Rule applicability** — unresolved; affects the ToS liability-waiver
   language and whether a written information-security program is separately required.
9. **3-strike access-revocation disclosure** *(CORRECTED 2026-08-02 — formerly
   "subscription-termination"; the code terminates nothing: access suspends until the member
   re-grants the permission, billing untouched, see Q15's correction note)* — disclosed
   in-app and drafted for the ToS; the billing-gap disclosure question is unconfirmed.
10. **Google Calendar Limited Use compliance** — needed before Google OAuth verification for
    sensitive Calendar scopes; the `deleteAccount` gap (finding above) must be fixed by engineering
    regardless of counsel's answer, since it is a factual code gap, not a legal judgment call.

---

## Needs licensed counsel (pack-level)

Every item in `04-COUNSEL-QUESTIONS.md` is, by definition, in this category. At the pack level,
flag explicitly: **no document in this pack — including this index — should be read as a
compliance verdict.** Every "current implementation" cell in `02-COMPLIANCE-MATRIX.md` describes
what the code does today, not whether that is legally sufficient. Only counsel, and where named
Dwolla's compliance team or Apple Developer Relations, can answer sufficiency.
