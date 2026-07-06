# Charity-Rail Pre-Decision Memo — Which Rail Does `.cause` Actually Ride?

**Date:** 2026-07-06
**Author:** tithe-payments-eng (analysis-only agent; this memo is the single sanctioned write)
**Status:** FINAL for the question it answers; feeds the Jul 25 Gate-1 branch decision
**Gates on this:** `LAUNCH-RUNBOOK-5WEEK.md` §2 Gate-1 slip branch (⚠️ item, lines 76–80) requires
this confirmation before the Jul 25 DECISION; `DWOLLA-BRANCH-OPTIONS-MEMO.md` (DRAFT) asserts the
same conclusion and this memo independently re-verifies it from code.
**Method:** end-to-end code trace of the `.cause` consequence, then a sweep of every doc that
asserts a charity rail. Verified-in-code and inferred are separated throughout. No rail was
executed or simulated; no deploy state was touched.

---

## 1. Verdict (the runbook's required first line)

**The charity rail is fully Every.org, with no Dwolla dependency. Verified in code 2026-07-06.**

No charity money touches Dwolla, Tithe's Firebase functions, or any Tithe-controlled rail. The
`.cause` consequence is a member→Every.org web donation completed on Every.org's own hosted
checkout inside an in-app Safari view. Tithe constructs a URL, opens it, and observes the
outcome via deep links and a timeout. Tithe is never in the flow of funds, holds no credentials,
initiates no transfer, and takes no fee.

**Therefore: if Dwolla production approval has not landed by Jul 25, Tithe CAN launch Aug 10
with charity + fitness fully functional and savings dark.** Branch (a) is genuinely
charity+fitness — not fitness-only. The "charity rides Dwolla" language in several docs
describes a superseded June architecture that does not exist in shipping code.

---

## 2. Ground truth: the code trace (all VERIFIED-IN-CODE)

### 2.1 Dispatch — `ConsequenceService`

| Step | Evidence |
|---|---|
| `.cause` routes to `triggerCharity(amount:)` | `Tithe/Services/ConsequenceService.swift:150-151` |
| Phase → `.awaitingDonation`; delegates to `DonationService.startDonation` | `ConsequenceService.swift:326-332` |
| Live mode: persists `awaitingDonationSince`/`Amount` (App Group), schedules timeout | `ConsequenceService.swift:363-365` |
| 5-minute timeout constant (`donationTimeoutInterval = 300`) → `.owed` on expiry | `ConsequenceService.swift:71, 387-396` |
| Timeout/abandon writes a local `.owed` record — **member-favorable failure: no money moves, obligation stands** | `ConsequenceService.swift:407-428` |
| Foreground + cold-launch recovery reconcile stale awaiting state to `.owed` | `ConsequenceService.swift:456-495` |

### 2.2 The hand-off — `DonationService` + `TitheApp`

| Step | Evidence |
|---|---|
| URL is Every.org's own donate page: `https://www.every.org/{slug}` | `Tithe/Services/DonationService.swift:81` |
| Query: `amount`, `frequency=ONCE`, `success_url=tithe://donation-complete`, `exit_url=tithe://donation-exit`, `no_exit=false` — **no member PII, no token, no Tithe account identifier in the URL** | `DonationService.swift:85-91` |
| Live `startDonation` only sets `donationState = .donating` — **no network call of any kind** | `DonationService.swift:108-116` |
| `.donating` drives a `SafariView` `fullScreenCover` (restored by the 2026-07 audit; hosted on a background node so it actually presents) | `Tithe/TitheApp.swift:414-450` |
| Safari Close button = exit semantics → `handleDonationExit` | `TitheApp.swift:437-443` |
| Deep links routed: `donation-complete` / `donation-exit` → ConsequenceService (or DonationService fallback) | `TitheApp.swift:243-259` |
| Curated 501(c)(3) list with `everyOrgSlug` (5 charities) | `Tithe/Models/Charity.swift:5-19` |
| DonationService persistence is App Group `UserDefaults` only (`DonationStore`) | `DonationService.swift:169-227` |

### 2.3 Outcome recording and settlement

| Step | Evidence |
|---|---|
| Complete → local `.completed` record; Exit → `.owed`; phase guard prevents double-write | `ConsequenceService.swift:510-541, 550-575` |
| Ledger re-settle: `SettlementService.settle` routes `.cause` → `settleCharity` | `Tithe/Services/SettlementService.swift:147-151` |
| `settleCharity` persists `settlingRecordId` + awaiting keys, re-opens the same Every.org flow, returns `.awaitingDonation` — **no network, no backend, no Dwolla** | `SettlementService.swift:292-321` |
| Settlement completion marks the original record settled. Code comment is explicit: *"No new transferId/transferStatus — **charity has no Dwolla rail to reconcile against**. settledAt is the sole closure."* | `ConsequenceService.swift:511-523` (quote at 515-516) |
| Ledger is local: `ConsequenceStore` = JSON array in App Group `UserDefaults` — **no Firestore, no server round-trip for charity records** | `Tithe/Services/ConsequenceStore.swift:5-14` |

### 2.4 Negative-space evidence (why no hidden Dwolla-charity path exists)

- **Full backend export inventory (22 functions), zero charity/donation endpoints:**
  `backend/functions/index.js` exports at lines 58, 93, 146, 216, 339, 408, 515, 629, 955, 1032,
  1113, 1132, 1183, 1241, 1308, 1334, 1373, 1421, 1540, 1636, 1738, 1945. A grep of
  `index.js` for charity/cause/donation/every.org hits only two comment lines (367-368) and one
  "because" (1029). No charity transfer function exists or ever ran from this file's exports.
- **`initiateDwollaTransfer` is structurally me-to-me only.** The callable accepts
  `{ amount, sessionId, authorizationText }` (`index.js:626`); source and destination are read
  server-side from the caller's own user doc — `dwollaSourceFundingUrl` / `dwollaDestFundingUrl`
  (`index.js:764-765`). **A charity destination is not expressible through this endpoint.**
- **Full iOS callable inventory contains no donation call.** Every `httpsCallable` in the app:
  `initiateDwollaTransfer`/`getDwollaTransferStatus` (`SavingsConsequenceService.swift:98,145`),
  `createLinkToken`/`exchangePublicToken`/`verifyAccountOwnership`/`recordConsent`/
  `revokeBankAuthorization`/`createDwollaCustomer`/`createDwollaFundingSource`
  (`BankConnectionService.swift:232-456`), plus non-money calls (launch config, calendar, audit,
  invites, delete). All Dwolla calls belong to the savings/bank-link flow.
- **Onboarding never routes charity members near Dwolla.** The branch logic:
  `.amount → (selectedMethod == .future ? .kycCollection : .notifications)` —
  `Tithe/OnboardingState.swift:461-466`; KYC and link-accounts screens are `.future`-only
  (`OnboardingState.swift:78-79`).
- **Sign-up no longer creates any Dwolla customer.** *"Dwolla customer creation is deliberately
  deferred to the savings path (Screen9A KYC submit) — members on the charity or wellbeing paths
  share NO data with Dwolla. Do not reintroduce eager creation here (founder decision,
  2026-07-06)."* — `Tithe/Services/AuthService.swift:161-164`.
- **Both Dwolla mutation callables are savings-gated.** `createDwollaCustomer` and
  `initiateDwollaTransfer` refuse when `config/launch.savingsEnabled == false`
  (`index.js:415-417, 636-638`; kill-switch definition `index.js:33-50`). If charity rode
  Dwolla, throwing the savings kill switch would break charity — it does not, because charity
  never calls the backend.
- **The only backend consequence artifact has no live writer.** `onConsequenceRecord`
  (`index.js:1113-1126`) listens on `users/{uid}/consequences` for anonymized stats, but no iOS
  code writes that collection (the sole reference is deletion cleanup,
  `AuthService.swift:182`). Charity outcomes exist only in the local App Group ledger today.
- **The public terms page already states the true model:** *"Tithe does not process donations
  directly and does not transmit your personal information to Every.org."* —
  `backend/public/terms/index.html:177-179, 225`.

### 2.5 Rail characteristics worth naming (INFO — not launch blockers)

- **Completion is trust-based.** `tithe://donation-complete` is an unauthenticated deep link
  fired by Every.org's `success_url` redirect (`DonationService.swift:88`;
  `ConsequenceService.swift:510-541`). Tithe cannot cryptographically verify a donation
  occurred. This is member-favorable and consistent with the product's honesty model; there is
  no Tithe-held money at risk. Named here so nobody later mistakes the charity ledger for
  settlement-grade truth.
- **Known UI fragility:** Gate-4 TabView identity recreation can tear down presented covers,
  including the donation cover (tracked open item; presentation itself was restored by the
  2026-07 audit — `TitheApp.swift:419-421`). Post-launch refactor candidate; the 5-minute
  timeout → `.owed` bounds the harm to a member-favorable outcome.

---

## 3. The doc conflict: every assertion, classified

The runbook flagged it precisely (`LAUNCH-RUNBOOK-5WEEK.md:76-80`):

> ⚠️ The memo must first **confirm the charity rail is fully Every.org with no Dwolla
> dependency** — the Jul 1 checklist (§2 money-paths row) says Every.org, but the Jun 3 Dwolla
> checklist and counsel packet describe charity as user→charity *on Dwolla rails*. If charity
> still rides Dwolla, branch (a) is actually **fitness-only**...

A same-day (2026-07-06) correction sweep fixed several docs but missed others. Full inventory:

### 3.1 Docs that state the rail CORRECTLY (no action)

| Doc | Evidence |
|---|---|
| `.planning/COMPREHENSIVE-ROADMAP-CHECKLIST.md:160` | "Money paths … Plaid→Dwolla ACH, Every.org, HealthKit — **Aligned**" (the runbook's "Jul 1 checklist" reference) |
| `.planning/DWOLLA-PRODUCTION-CHECKLIST.md:31-34` | "*charity (.cause):* **not on Dwolla** — the member donates on Every.org's own checkout… *(Corrected 2026-07-06…)*" |
| `.planning/risk/COUNSEL-PACK/04-COUNSEL-QUESTIONS.md:18-30` | "**Charity is not on Dwolla rails**" + explicit correction note: "Please analyze licensing posture against the me-to-me model only." |
| `.planning/risk/COUNSEL-PACK/COVER-EMAIL.md:23, 35-36` | Correction disclosed to counsel |
| `.planning/risk/COUNSEL-PACK/00-INDEX.md:12-17` | Correction log (enumerates: 04 Q1, 01 Dwolla clause, 02 KYC row) |
| `.planning/risk/COUNSEL-PACK/03-APP-REVIEW-NOTES.md:35-37` | "Tithe does not process the charity payment directly" |
| `.planning/risk/COUNSEL-PACK/01-PRIVACY-POLICY-DRAFT.md:373-377` | Corrected 2026-07-06 with a correction note |
| `.planning/TITHE-NORTH-STAR-VISION.md:173` | "Charity routes to verified 501(c)(3)s via partners (Every.org)" |
| `.planning/gtm/DWOLLA-BRANCH-OPTIONS-MEMO.md:11-19` | DRAFT; asserts the same verdict — this memo independently confirms its three code citations (`DonationService.swift:80-81`, `OnboardingState.swift:78-79`, `AuthService.swift:161-164`) |
| `backend/public/terms/index.html:177-179, 225` | Member-facing terms already correct |

### 3.2 Docs that still assert a Dwolla-charity rail (STALE — fix list, §5)

| # | Severity | Doc + quote | Why it matters |
|---|---|---|---|
| S1 | **HIGH** | `.planning/risk/COUNSEL-PACK/02-COMPLIANCE-MATRIX.md:46` — "Charity: unverified customer, **Dwolla-executed send to a 501(c)(3) recipient** (`DWOLLA-PRODUCTION-CHECKLIST.md` line 31)" | Inside the pack going to counsel. **Internally contradicts row :34 of the same file** ("charity rides Every.org, not Dwolla") and cites a checklist line that now says the opposite. The 00-INDEX correction log (:12-14) enumerates "04 Q1, 01 Dwolla clause, 02 KYC row" — this row was missed. If counsel reads row 46, the Q1 money-transmitter analysis may include a phantom "charity send" rail. |
| S2 | **HIGH** | `.planning/COUNSEL-HANDOFF.md` (2026-06-03) — `:12` "Charity ('cause'): a transfer to a nonprofit (501c3) recipient"; `:18` "Tithe creates Dwolla 'verified personal Customers' (for savings) or '**unverified Customers**' (**charity-only**)"; `:20` "money moves between the user's own accounts (**or to a charity**) **on Dwolla's rails**"; `:31` Q1 includes "**plus charity sends**" | This is the runbook's "counsel packet." Worse: the runbook's Sunday Jul 12 item (`LAUNCH-RUNBOOK-5WEEK.md:192-195`) tells Ireland to verify counsel has **this** file plus `PRIVACY-POLICY-DRAFT-CLAUSES.md` — i.e., **two competing counsel packets now exist** (stale `.planning/` originals vs corrected `.planning/risk/COUNSEL-PACK/`), and the runbook points at the stale one. |
| S3 | **MEDIUM** | `.planning/risk/DWOLLA-CONTINGENCY.md:28-29` — "`.cause` sends from the user's Dwolla Customer to a charity's own Dwolla account (unverified customer can send…)"; `:39` "**a deliberate, already-built product decision**" | Prepared **2026-07-06 — the same day as the corrections** — and restates the dead June architecture as built fact. Any alternative-rail scoping done from it (e.g., the adjacent `MOOV-SCOPING-CALL-SHEET.md`) would scope a charity leg that does not exist, inflating switch cost and timeline. |
| S4 | **MEDIUM** | `backend/functions/index.js:361-368` (doc-comment on `createDwollaCustomer`) — "KYC absent → UNVERIFIED customer. **Sufficient for charity (.cause) sends.** Upgrade: a charity-first user who later chooses savings re-calls with KYC…" | In-code doc drift on the money path itself. A future engineer could rebuild the phantom rail from this comment. There is no "charity-first user" of this callable: charity members never reach it (`OnboardingState.swift:461-466`), and the function is savings-gated (`index.js:415-417`). |
| S5 | **MEDIUM** | `backend/functions/PRODUCTION-CUTOVER.md:35` — "Run a real **$1** savings transfer (checking → savings) **and a $1 charity send**." | Misattributes the rail inside the cutover checklist. A charity donation is not affected by Dwolla production keys in any way; framing it as cutover verification implies the cutover is incomplete without a leg it doesn't have. (A $1 Every.org donation is still fine as general launch QA — it just isn't Dwolla cutover evidence.) |
| S6 | **MEDIUM** | `~/.claude/agents/tithe-finance.md:29` — "Charity (.cause): **user → a charity's Dwolla account; unverified customer can send.**" | Finance-agent instruction drift: cost/unit-economics modeling could attribute Dwolla per-transfer cost to the charity path. True charity rail cost to Tithe = $0 (member pays on Every.org; Every.org's fee model is between member/charity and Every.org). |
| S7 | **LOW** | `.planning/PRIVACY-POLICY-DRAFT-CLAUSES.md:34` — "For users who use only the charity consequence… Tithe transmits to Dwolla only: legal name, email address, and IP address." | Superseded by the corrected `COUNSEL-PACK/01` (charity members share **no** data with Dwolla — `AuthService.swift:161-164`), but this stale file is also in the runbook's Jul 12 packet list (see S2). |
| S8 | **LOW** | `backend/functions/PAYMENTS-NOTES.md:47` — "scope KYC to savings-method users only (**charity send** + fitness don't need it)." | "Charity send" phrasing implies a Dwolla send that merely skips KYC. Known-lag doc (already flagged as predating the 2026-07 audit); fix the phrase when it's next touched. |
| S9 | **LOW** | `.planning/fork-prompts/03-cmo-strategy-chat.md:15` — "money moves to charity (**Dwolla → 501c3**)" | Narrative drift into marketing/strategy prompts. |
| S10 | **LOW** | `~/Desktop/Tithe/strategy/04_execution_doc.md:11` — "real financial and fitness consequences **via Dwolla** and HealthKit… money moves to charity (501c3)" | Strategy-doc framing attributes charity money movement to Dwolla. No Every.org mention anywhere in `~/Desktop/Tithe/strategy/` (verified by grep). |

**Provenance note (INFERRED, low stakes):** the stale claims all describe one coherent June
design (user's unverified Dwolla Customer → charity's Dwolla account) that was superseded by the
Every.org integration in shipping code. The correction wave started 2026-07-06 and is roughly
80% complete; S1–S3 are the dangerous stragglers because they face counsel and rail-switch
scoping. I did not excavate git history to date the architecture change — current code is
dispositive for the Jul 25 question.

---

## 4. Decision implications

### 4.1 What EXACTLY works if Dwolla approval never lands (branch (a) posture)

**VERIFIED-IN-CODE — functional with zero Dwolla dependency:**

- **Subscription revenue** — StoreKit IAP (`Tithe/Services/SubscriptionService.swift`); Apple's
  rail, untouched by Dwolla state.
- **Charity consequence, end-to-end** — onboarding (`signIn → amount → notifications`,
  `OnboardingState.swift:455-466`), trigger (`ConsequenceService.swift:150-151, 326-381`),
  Every.org hand-off (`TitheApp.swift:431-450`), exit/timeout → `.owed`
  (`ConsequenceService.swift:71, 387-428`), ledger settlement re-open
  (`SettlementService.swift:292-321`), completion marking (`ConsequenceService.swift:510-541`).
- **Fitness consequence** — HealthKit-verified, no money (`ConsequenceService.swift:153-170`).
- **The full session/blocking product** — sessions, Family Controls, Live Activity, widgets:
  none of it calls Dwolla.

**Savings-path degradation, member-facing (VERIFIED mechanics, deploy state NOT verified):**

- With `config/launch.savingsEnabled == false`: the savings card is **hidden** at the
  choose-your-path screen — `Screen6_Redirect.swift:26`
  (`allCards.filter { $0.method != .future || launchConfig.savingsEnabled }`). Members simply
  see two paths; nothing is visible-but-locked. KYC/bank screens are unreachable because only
  the `.future` branch routes to them (`OnboardingState.swift:461-466`).
- Backend is authoritative over stale/hostile clients: `createDwollaCustomer` and
  `initiateDwollaTransfer` throw `failed-precondition` when dark (`index.js:415-417, 636-638`).
  A savings trigger that somehow fires anyway records `.owed` (transfer `success=false` →
  `ConsequenceService.swift:260`) — money never moves, the obligation stands, member-favorable.
- **⚠️ Fail-open semantics — the one operational must-do:** an ABSENT flag, unreachable
  Firestore, or undeployed callable all mean **ENABLED** (`index.js:36-49`;
  `LaunchConfigService.swift:13-15, 31-36`). Branch (a) therefore requires someone to
  **deliberately write `savingsEnabled: false` to Firestore `config/launch` and verify the
  deployed gates enforce it, before arrival**. Doing nothing launches savings pointed at a
  non-production Dwolla. This memo cannot verify deployment state from the repo (and is
  prohibited from probing it) — see §6.

### 4.2 Compliance angle (FLAGGED, not ruled — route to tithe-legal-compliance + counsel)

- **The framing difference is real and cuts favorably.** Savings is an ACH debit Tithe's backend
  initiates on the member's account under a POA authorization (Nacha territory; counsel Q1).
  Charity is a member-initiated donation on a third-party platform's own checkout, opened in a
  Safari view, with no member PII transmitted and no Tithe involvement in funds
  (`DonationService.swift:85-91`; terms page `:178`). The corrected counsel question already
  instructs: "analyze licensing posture against the me-to-me model only"
  (`04-COUNSEL-QUESTIONS.md:30`). **Ensuring counsel reads the corrected pack (not S1/S2) is
  itself a compliance-input control.**
- **App Store 3.2.1(viii) / donation-guideline posture is counsel Q5's to answer** (runbook
  :37-39, :95-103). Note for that conversation, without ruling: the consequence that fires on
  early exit is either no-money (fitness), me-to-me (savings), or an external web donation the
  member completes themselves (charity). The App-Review notes already frame this
  (`03-APP-REVIEW-NOTES.md:35-37`); the 3.2.1 characterization is counsel's call, not this
  memo's.
- **Charity completion is trust-based** (§2.5). If counsel or App Review asks "how do you know
  the donation happened," the honest answer is: we don't, cryptographically — we observe
  Every.org's success redirect, and every failure mode resolves member-favorably to `.owed`.

### 4.3 The Jul 25 branch, restated crisply

The binary is rail-agnostic and the cutover is backend-only (runbook :42-46), so all three
branches ship the SAME app:

- **(a) Arrive Aug 10, charity + fitness live, savings dark.** Viable per this memo's code
  verdict. Prerequisites: kill-switch deployed + `config/launch.savingsEnabled=false` written +
  verified (§4.1 ⚠️); onboarding/listing/review-notes copy scrubbed of savings claims; CMO
  positioning call on launching without the me-to-me hook (`DWOLLA-BRANCH-OPTIONS-MEMO.md`
  covers the copy/marketing checklist).
- **(b) Slip arrival.** Trades a known date for Dwolla's unknown one. No build work.
- **(c) Submit as planned; flip savings live server-side when approval lands.** Same binary as
  (a); (a) and (c) differ only in the flag's value at arrival and the announcement beat.

**What this memo settles:** the choice is genuinely between these three. There is no hidden
fourth state where a Dwolla slip also degrades charity. Two of the three consequence types — and
100% of revenue (subscription) — are structurally independent of Dwolla.

---

## 5. Recommendation (every remediation FOUNDER-GATE; nothing here is applied)

**Launch-branch viability read:** branch (a) is real and safe from the payments-rail
perspective, conditional on the §4.1 ⚠️ config prerequisite being deployed, thrown, and
verified before arrival. The charity rail needs nothing from Dwolla, the backend, or App Review
posture changes to function on Aug 10. I see no payments-side reason the Jul 25 decision cannot
proceed exactly as the runbook frames it. (Whether to prefer (a) vs (c) vs (b) is positioning
and founder risk appetite — not mine to weigh.)

**Doc corrections, priority order — each FOUNDER-GATE:**

1. **FOUNDER-GATE (HIGH, before counsel packet sends ~Jul 12):** Fix
   `.planning/risk/COUNSEL-PACK/02-COMPLIANCE-MATRIX.md:46` — replace "Charity: unverified
   customer, Dwolla-executed send to a 501(c)(3) recipient (`DWOLLA-PRODUCTION-CHECKLIST.md`
   line 31)" with Every.org-only language matching row :34, and update the 00-INDEX correction
   log to include it.
2. **FOUNDER-GATE (HIGH, same deadline):** Resolve the two-packet problem — either add a
   correction banner to `.planning/COUNSEL-HANDOFF.md` (:12, :18, :20, :31) and
   `.planning/PRIVACY-POLICY-DRAFT-CLAUSES.md` (:34) marking them superseded by
   `.planning/risk/COUNSEL-PACK/`, or update `LAUNCH-RUNBOOK-5WEEK.md:192-195` (the Sunday
   Jul 12 packet-verification item) to name the COUNSEL-PACK files. Counsel must not receive
   the "plus charity sends" framing of Q1.
3. **FOUNDER-GATE (MEDIUM):** Correct `.planning/risk/DWOLLA-CONTINGENCY.md:28-29, 39` — the
   charity leg it describes as "deliberate, already-built" does not exist; any Moov/alternative
   scoping should price the me-to-me rail only.
4. **FOUNDER-GATE (MEDIUM, comment-only code change — still founder-gated per rail discipline):**
   Fix the `createDwollaCustomer` doc-comment, `backend/functions/index.js:361-368`. Draft
   (markdown diff, NOT applied):

   ```diff
   - *   - KYC absent → UNVERIFIED customer. Sufficient for charity (.cause) sends.
   - * Upgrade: a charity-first user who later chooses savings re-calls with KYC and
   - * the existing unverified customer is upgraded in place to verified.
   + *   - KYC absent → UNVERIFIED customer. Legacy fallback branch only — NOT a
   + *     charity mechanism. Charity (.cause) rides Every.org exclusively and never
   + *     touches Dwolla (see Tithe/Services/DonationService.swift); no non-savings
   + *     path calls this function (OnboardingState routes .cause past KYC entirely,
   + *     and AuthService no longer creates customers at sign-up, 2026-07-06).
   + * Upgrade: a user who later chooses savings re-calls with KYC and the existing
   + * unverified customer is upgraded in place to verified.
   ```
5. **FOUNDER-GATE (MEDIUM):** Fix `backend/functions/PRODUCTION-CUTOVER.md:35` — cutover
   verification is the $1 me-to-me savings transfer only; move the "$1 charity donation on
   Every.org" (if desired) to general launch QA, labeled as Dwolla-independent.
6. **FOUNDER-GATE (MEDIUM):** Fix `~/.claude/agents/tithe-finance.md:29` → "Charity (.cause):
   member donates directly on Every.org's hosted checkout; not on Dwolla; no Tithe payments
   cost." (Matches the already-correct tithe-payments-eng roster entry.)
7. **FOUNDER-GATE (LOW):** Sweep the narrative stragglers when next touched:
   `backend/functions/PAYMENTS-NOTES.md:47` ("charity send" phrasing),
   `.planning/fork-prompts/03-cmo-strategy-chat.md:15`,
   `~/Desktop/Tithe/strategy/04_execution_doc.md:11`.
8. **FOUNDER-GATE (LOW, process):** When `DWOLLA-BRANCH-OPTIONS-MEMO.md` is finalized Jul 24,
   have it cite this memo for the charity-rail confirmation and re-run its own
   "verify before finalizing" checklist — its three code citations were independently
   re-verified here and hold as of 2026-07-06.

**Items routed to legal (tithe-legal-compliance + real counsel — flag, don't rule):**
Q1 licensing premise (me-to-me only — confirm counsel analyzes against the corrected pack);
Q5 3.2.1(viii) posture including the donation-hand-off characterization; whether the trust-based
completion signal needs any ToS/disclosure language beyond the existing terms page.

---

## 6. What I did NOT verify, and why

1. **Production deployment state** of `getLaunchConfig`, the `isSavingsEnabled` gates, and the
   Dwolla webhook (known committed-not-deployed items). Not inspectable from the repo, and this
   agent does not run `firebase` commands by design. Branch (a) prerequisite ⚠️ in §4.1 needs
   eng/founder confirmation against the live project before Jul 25.
2. **Every.org's live redirect behavior** for `success_url`/`exit_url` on a real donation, and
   whether the parameterized hand-off requires any Every.org partner arrangement. DEBUG builds
   default to mock (`DonationService.swift:35-47`); device QA Phase 8 (runbook :180-182) is the
   live-flow verification vehicle. External-facing question; not answerable from this repo.
3. **Git history** of the June→July architecture change. Current shipping code answers the Jul 25
   question by itself; history would only refine the provenance note in §3.
4. **`.planning/COUNSEL-PACKET-investment-and-tos.md`** was only spot-checked via the compliance
   matrix's citation of its §2 (investment = same me-to-me rail); a full read was out of scope
   for the charity question.

— tithe-payments-eng, 2026-07-06
