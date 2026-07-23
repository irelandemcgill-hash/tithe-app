# App Store Reviewer Notes — Draft

**Status: draft, informational.** This is a staged draft of the "App Review" notes field for App
Store Connect, assembled from the reviewer-notes language already committed in `AppStoreMetadata.md`
(lines 187-311). It is reproduced here so counsel can review the money-movement framing in one
place alongside the rest of the pack, without needing to open the metadata file separately. **This
document does not require counsel sign-off to submit** in the same binding sense the privacy policy
and ToS clauses do, but the underlying legal questions it touches (3.2.1(viii), 4.10) are tracked
in `02-COMPLIANCE-MATRIX.md` §6 and `04-COUNSEL-QUESTIONS.md`, and this draft should not be treated
as final until those are resolved or counsel confirms the current framing is adequate as-is.

This document does not modify any app code or shipped copy — it consolidates existing drafted
review-notes text for counsel's convenience.

---

## What the app does with money (plain statement for the reviewer)

The consequence system is user-configured during onboarding. The user explicitly chooses their
tithe method (savings, charity, or fitness) before any session begins. No action is taken without
prior consent.

Tithe is not a loan product, a penalty system, or a product that charges users without their
knowledge. The user selects a consequence and acknowledges it. The consequence is triggered only
if the user breaks focus early, and only if they confirm the early exit through a separate
confirmation step.

The savings transfer flow uses two providers. **Plaid** links and verifies the user's bank account
(institution name, masked account number, account-ownership Identity Match, and a balance check).
**Dwolla** is the ACH transfer rail that moves money between the user's own accounts.

**No custody, no Tithe fee.** Money moved through the savings redirect is a **me-to-me ACH
transfer** between the user's own checking and savings (or, pending counsel confirmation, an
investment/brokerage cash account they own) — the same beneficial owner on both ends. Tithe never
holds, pools, or controls user funds, and does not take a fee or cut of any transfer. Charity sends
route to a nonprofit recipient selected by the user; Tithe does not process the charity payment
directly (charity donations route through Every.org, per `backend/public/terms/index.html` lines
177-179) — see the sandbox/production distinction below for exactly which rail is active in the
build under review.

*(Source: `AppStoreMetadata.md` lines 220-231, `TITHE-NORTH-STAR-VISION.md` §7 "This must be
stated plainly... Consequence money is not revenue, not float, and never Tithe's to touch.")*

---

## Environment posture — confirm before every submission

**This is the single most important operational check in this document**, and it is a factual
build-configuration question, not a legal one. `AppStoreMetadata.md` lines 191-218 contain an
explicit pre-submission checklist:

```
>>> PRE-SUBMISSION CHECKLIST (confirm DEPLOYED values, not just local .env): <<<
  [ ] DWOLLA_ENV = sandbox
  [ ] PLAID_ENV  = sandbox
      ^ If Plaid stays production, the reviewer cannot complete the savings
        demo (they will not link a real bank), and steps below break.
  Gen-2 functions bake .env at deploy time; verify deployed values via the
  Cloud Console (Functions > initiateDwollaTransfer > Variables) or gcloud,
  since `firebase functions:config:get` does NOT read Gen-2 env vars.
```

As of the last documented check (`AppStoreMetadata.md` line 208, dated "local .env @ May 14"),
`PLAID_ENV` was set to production while `DWOLLA_ENV` was sandbox — a **mismatch** that would break
the reviewer demo path. **Before any submission, re-verify the actually-deployed values in Cloud
Console — do not rely on this document or the local `.env` file, both of which can drift from what
is deployed.** This is an eng/founder action item, not something counsel can confirm.

A **production variant** of the financial-mechanism note is already staged in
`AppStoreMetadata.md` (lines 232-241, commented out) for the eventual public-launch flip when both
rails move to production. Do not activate it until `PRODUCTION-CUTOVER.md`'s steps are complete and
Dwolla production approval has issued.

---

## The demo / reviewer account and how to exercise each flow in sandbox

*(Verbatim from `AppStoreMetadata.md` lines 286-311, reproduced here for a single reference point.)*

1. Launch the app and complete onboarding. Any tithe method may be selected. **For the fastest
   review path, choose A Worthy Cause (charity) or Your Wellbeing (fitness) — neither requires
   linking a bank account.**
   - **A Worthy Cause** (charity): Browse and select a charity from the list. No bank link
     required.
   - **Your Wellbeing** (fitness): Fitness goal is configured automatically from HealthKit step
     data. No bank link required.
   - **Your Future** (savings): You will be prompted to connect a bank via Plaid Link. This build
     runs Plaid in **sandbox** — select any sandbox institution (e.g., "First Platypus Bank") and
     use username `user_good`, password `pass_good`. No real bank credentials are needed and no
     real money moves (the Dwolla transfer rail is also in sandbox).

2. From the Dashboard, use the scroll wheel to set a duration, then tap Start Focus to begin a
   session. Set any duration (minimum 1 minute for review purposes).

3. When prompted, approve the Screen Time authorization dialog ("Allow Tithe to manage Screen
   Time"). This is required for app blocking to work. Approve it to proceed.

4. During an active session, open a blocked app to see the branded shield with a rotating quote.
   Long press to reveal the "Take My Tithe" CTA. Tap to trigger the consequence flow. Confirm the
   early exit.

5. The consequence is triggered. For the savings method, a Dwolla sandbox transfer record is
   created (no real money moves). For charity, a donation entry is logged. For fitness, a HealthKit
   step goal is set.

6. Navigate to Settings > Session History to view past sessions grouped by date.

7. Tap the Community tab (person.2 icon) to view the Tithe-authored editorial feed:
   editorial cards published by Tithe (title + short excerpt, with card imagery where
   available) that open into a full-text reader, plus one rotating Tithe-authored
   quote card. An anonymous aggregate count of members practicing this week is
   displayed; no per-member data is visible. Content is read-only — there is no
   user-generated content in this app.
   *(Updated 2026-07-23 per the ratified Community spec: the anonymous aggregate
   count ships at launch — a single server-computed number, no names, no history.
   Prior update 2026-07-21 for build 19: the weekday-strip layout described
   previously was replaced by these editorial cards; content and read-only posture
   unchanged. Prior update 2026-07-16 removed the deferred social-layer
   description.)*

8. Tap the share icon on any piece to test the system share sheet (shares the piece
   text only).

The app will not charge any real money in this build — the Dwolla transfer rail runs in sandbox.
Plaid is used only to link and verify the bank account. Family Controls authorization is required
to enable app blocking. Please approve the Screen Time prompt when it appears.

**A pre-seeded reviewer account** ensures the Community tab displays live data during review
(`AppStoreMetadata.md` line 305).

Contact: support@takeyourtithe.com

---

## Family Controls justification

*(Drafted language, `AppStoreMetadata.md` lines 245-251.)*

Family Controls is used for the user's own device, by the user, for the user. There is no child
account involvement, no parental monitoring, and no MDM or enterprise profile dependency.

The user selects which of their own apps to block during focus sessions using the standard
`FamilyActivitySelection` picker. Blocking applies only to the user's active session on their own
device. The app is designed for adults who want self-imposed accountability.

Session monitoring begins when the user taps Start and ends when the session completes or the user
confirms an early exit. The app does not monitor activity outside of explicitly started focus
sessions.

**Cross-reference:** `02-COMPLIANCE-MATRIX.md` §7 tracks the open manual-verification item (does
the App Store *distribution* provisioning profile actually grant the
`com.apple.developer.family-controls` entitlement — declared in all four `.entitlements` files per
`LEGAL-READINESS.md` line 27, but not yet confirmed at the distribution-profile level).

---

## Guideline 4.10 — Screen Time API monetization framing

*(Drafted language, `AppStoreMetadata.md` lines 253-255.)*

Tithe's subscription does not monetize Apple's Screen Time / Family Controls API. The subscription
($9.99/month or $79.99/year) pays for the full Tithe service: the focus-session system, the
consequence engine (savings via ACH, charitable giving, and Apple HealthKit-verified fitness), the
Algorithm Audit, scheduling, and the invite-only community. App blocking via the Screen Time API is
one mechanism within that service — used on the user's own device for self-imposed accountability —
not a standalone paid feature. The API is free to use within the app; the subscription is for the
surrounding product and content.

**This framing is not counsel-confirmed.** See `02-COMPLIANCE-MATRIX.md` §6 and
`04-COUNSEL-QUESTIONS.md` for the open question.

---

## Guideline 3.2.1(viii) — financial-services submission entity

*(Drafted language, `AppStoreMetadata.md` lines 257-259.)*

Tithe is a technology platform, not the financial institution that performs money movement. ACH
transfers are executed by **Dwolla, Inc.**, a licensed money-transfer provider; bank linking and
verification are performed by **Plaid**. Tithe never holds, custodies, or moves user funds
directly. The savings consequence is a **me-to-me ACH transfer between the user's own two linked
accounts** (checking → savings) via Dwolla; charitable giving routes to the recipient via Dwolla.
Tithe provides no loans, investing, trading, or management of third-party funds. (If review
requires the submitting entity to be the licensed institution, we will engage Apple Developer
Relations; state money-transmitter licensing is under separate counsel review.)

**This framing is not counsel-confirmed**, and Apple Developer Relations has not yet been engaged
pre-submission, per the recommendation in `COUNSEL-HANDOFF.md` #5. See
`02-COMPLIANCE-MATRIX.md` §6 and `04-COUNSEL-QUESTIONS.md`.

**If the investment destination ships:** this note will need a corresponding update to address
whether naming an "investment account" as a possible destination changes the 3.2.1(viii) analysis.
That question is separately tracked (`INVESTMENT-COPY-COMPLIANCE-REVIEW.md` §4 item 7,
`02-COMPLIANCE-MATRIX.md` §4) and should not be folded into this note until counsel confirms.

---

## Bank linking & transfer architecture (technical context for the reviewer)

*(Drafted language, `AppStoreMetadata.md` lines 261-267.)*

- The Plaid Link flow runs client-side using the official Plaid Link iOS SDK.
- The public token returned by Plaid Link is sent to the app's Firebase Cloud Function backend for
  server-side exchange.
- The access token is never returned to the client. It is stored only in the secure backend
  environment.
- Plaid is used for account linking and verification: institution name, masked account number,
  account-ownership Identity Match, and a pre-transfer available-balance check. Plaid does not move
  money in this app.
- Dwolla is the ACH transfer rail that moves funds between the user's own accounts. In this build
  the Dwolla rail runs in **sandbox** (`DWOLLA_ENV=sandbox`) — no live transfers execute and no real
  money moves.

---

## Cross-references

- `02-COMPLIANCE-MATRIX.md` §6 — the compliance-matrix rows for 3.2.1(viii), 4.10, and 5.1.1(v),
  with the "current implementation / gap / owner" framing.
- `04-COUNSEL-QUESTIONS.md` — the numbered questions counsel must answer, including whether the
  3.2.1(viii) and 4.10 framings above are adequate, and whether a pre-submission inquiry to Apple
  Developer Relations is advisable.
- `AppStoreMetadata.md` (repo root) — the canonical, full metadata file this document draws from.
  Any change to the reviewer notes should be made there, not only in this pack.

---

## Needs licensed counsel

1. Whether the 3.2.1(viii) submission-entity framing above is defensible, or whether Tithe faces
   material rejection risk requiring a pre-submission inquiry to Apple Developer Relations.
2. Whether the 4.10 framing (subscription pays for "the whole service," not API access) is
   defensible.
3. Whether, if/when the investment destination ships, the 3.2.1(viii) note needs updated language
   addressing an "investment account" destination specifically.
4. Whether state money-transmitter licensing exposure (tracked separately, `02-COMPLIANCE-MATRIX.md`
   §3) should be resolved, or at least substantially assessed, before this reviewer-notes framing is
   relied upon at submission — since the note itself says "state money-transmitter licensing is
   under separate counsel review," implying the note's current framing may need revision depending
   on that answer.
