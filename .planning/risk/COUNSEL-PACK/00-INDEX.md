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
9. **3-strike subscription-termination disclosure legality** — disclosed in-app and drafted for
   the ToS; the billing-consequence definition and auto-renewal-law compliance are unconfirmed.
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
