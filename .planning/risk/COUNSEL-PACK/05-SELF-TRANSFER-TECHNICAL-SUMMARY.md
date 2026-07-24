# Technical Summary — Verified Self-Transfer Architecture
### For counsel review ahead of the Monday discussion · Prepared July 24, 2026

**Purpose.** Tithe has replaced its planned third-party ACH architecture (Dwolla) with a
member-executed transfer model. This document describes precisely what the product now
does and does not do with money and data, what changed from the architecture the current
policy and terms describe, and the specific questions we need your judgment on. It is
written to be self-contained; the prior counsel pack (00–04) remains the reference for
everything not touched here.

---

## 1. What changed, and the timeline

- **Old model (what the current ToS/privacy policy describe):** when a member broke a
  focus session on the savings path, Tithe originated a me-to-me ACH transfer (member's
  checking → member's own savings) through Dwolla as the transfer rail. This required:
  Dwolla customer creation with KYC (including SSN pass-through), a written ACH debit
  authorization captured in-app, Plaid processor tokens, and Dwolla ToS consent records.
- **Why it changed:** Dwolla (acquired by NMI, May 2026) returned commercial terms in
  July that are unviable at our stage (~$5,000/month platform minimum, ~$100k×3-month
  bank-statement requirement, reserve account). Rather than substitute another
  processor, we re-architected.
- **New model (ratified July 21–22, internal decisions #23–#27):** the member moves
  their own money themselves, between their own accounts, using their own bank's
  channels. Tithe only verifies afterward, read-only, through Plaid.
- **Launch timeline unchanged:** App Review submission Aug 1, public launch Aug 10, with
  the savings path **dark at launch** (feature-flagged off server-side), exactly the
  posture the existing pack describes. The self-transfer model activates **weeks after
  launch**. Consequence: no policy/terms change is launch-blocking beyond the
  corrections already flagged in the pack; the new language is needed for the
  activation date, not Aug 1.

## 2. The new mechanic, precisely

At the consequence moment (member chooses to end a session early on the savings path):

1. The app displays an instruction using the member's own previously-linked accounts:
   amount (member-set, $10–$100), source institution + masked account number,
   destination institution + masked account number.
2. The app offers a convenience button that opens the member's banking app (or the
   bank's website); it opens to the bank's home screen — the app cannot and does not
   pre-fill or initiate anything.
3. The member performs the transfer entirely within their own bank's channels.
4. Back in Tithe, the member attests the transfer (enters the amount, confirms). The
   app's blocking then ends. There is no path that ends the session without either the
   attestation or remaining in the session.
5. In a bounded background window (days), Tithe verifies the transfer occurred by
   reading the member's linked-account data via Plaid. Outcomes: **settled** (verified),
   **unsettled** (window lapsed, no matching transfer — recorded in the member's
   in-app ledger/standing; no fee, no charge, no collection activity, no punitive
   action in V1 beyond the standing display), **unverifiable** (bank connection broke —
   never held against the member), **mismatch** (different amount — surfaced for the
   member to reconcile, never auto-penalized).

**Invariants:** Tithe never initiates, transmits, holds, pools, or instructs any
movement of funds. No fee or revenue of any kind attaches to transfers. A transfer that
never happens produces a ledger/standing entry only — no debt, no collection, no charge.
The member's charity path (Every.org) and fitness path (HealthKit) are unchanged.

## 3. What was REMOVED from the member-facing product

- **KYC collection: eliminated.** No SSN, no date of birth, no identity submission of
  any kind for any consequence path. (Dwolla customer creation required it; nothing in
  the new model does.)
- **ACH debit authorization ("written POA"): eliminated.** Tithe debits nothing, so the
  in-app written authorization and its capture flow are removed. Members moving their
  own money at their own bank operate under their bank's own authorizations.
- **Dwolla entirely, from the member path:** no Dwolla customer, no Dwolla ToS
  presentment, no processor tokens, no funding sources. (Server-side Dwolla code
  remains dormant and unreachable by members, retained only as a possible future
  "automatic transfer" convenience that would come back to you before any revival.)

## 4. What Plaid does now (the data picture)

Both accounts (source checking, destination savings/brokerage) are already linked as
full Plaid connections with member consent — this is unchanged from the current build.

- **Today's scopes:** account linking (Auth), account-ownership check (Identity Match
  where supported), balance reads.
- **Planned addition — Plaid Transactions, for new links only:** to verify transfers
  with high confidence (matching the actual transaction record rather than inferring
  from balance movement), we will enable Plaid's Transactions product for newly linked
  accounts. **This widens what Tithe can read** (transaction history on the linked
  accounts) and is the principal privacy-posture change requiring policy language.
  Material facts: production Plaid was never activated, so there are **zero existing
  members to re-consent** — every real member will link under whatever consent
  language ships. Verification reads are used solely to confirm the member's own
  attested transfer within the bounded window; retention and any minimization
  commitments are open items for your guidance (§6c).

## 5. Documents we believe this touches (your list may be longer)

1. **Terms:** transfer/authorization/consequence sections — Dwolla-originated ACH
   language out; member-executed transfer + attestation + verification + standing
   language in. The $10–$100 range and no-fee posture are unchanged and already
   reflected in the hosted terms.
2. **Privacy policy:** Dwolla as processor/recipient out; SSN/KYC collection clauses
   out (data minimization win worth stating affirmatively); Plaid Transactions read
   scope and purpose in; the two previously-flagged false claims remain queued for the
   same revision.
3. **Consent architecture:** the existing Dwolla-ToS/ACH-authorization consent records
   — what retention obligation, if any, survives for a debit authority that will never
   be exercised; whether the new attestation should be captured as a formal consent
   artifact and with what language.
4. **App Store privacy declarations** (we handle mechanically once you settle the
   policy language; Transactions is not in the launch build, so launch declarations are
   unchanged).

## 6. The questions we need your judgment on

a. **Money-transmission / Nacha posture:** with Tithe never initiating, transmitting,
   custodying, or instructing — only verifying after the fact via consented read-only
   data — is the money-transmission analysis fully retired? Anything residual about
   *instructing the member* (the app tells them the amount and accounts) that concerns
   you?
b. **Unlock conditioned on attestation:** ending the app-blocking is conditioned on the
   member attesting they moved their own money. The app already conditions unlock on
   HealthKit-verified movement (the fitness path you've reviewed). Does the
   self-transfer version raise anything the fitness precedent doesn't cover? Any
   required disclosure at the consequence moment?
c. **Plaid Transactions scope:** required policy language, any retention/minimization
   commitments you'd want us to make (e.g., verification-window-bounded use), and
   whether the in-Link consent presentation needs supplementing in-app.
d. **The false-attestation case:** a member who attests but never transfers accrues an
   unsettled ledger entry (display only in V1; a later version may gate new sessions on
   standing). No fees, no collection. Anything here you'd flag?
e. **Legacy consents:** disposition/retention of already-captured Dwolla ToS + ACH
   authorization records from sandbox-era testing, given no debit will ever occur.

## 7. One scheduling note

The prior question pack (25 questions, sent July 14) remains open on our side — if
Monday allows, bundling those answers (particularly Q1/Q2 on launch posture) with this
discussion would clear our last external dependency before the Aug 1 submission.

*Prepared by the eng side from the ratified internal decision record. Happy to provide
code-level detail on any point — the verification design, the consent capture, or the
data flows — before or during Monday's call.*
