# Tithe Full Audit — 2026-07-31

**Branch:** `audit-2026-07-31` (off `ui-ux-audit-polish` @ `c02b9f6` — the current, pushed HEAD; auditing `main` would audit stale code). Nothing merges to main from this branch without founder sign-off.
**Checkpoint protocol:** each of the five areas completes, posts a summary, and stops for explicit go-ahead. This file accumulates as areas are approved.
**Relation to `TITHE_AUDIT_REPORT.md`:** that is a prior pass dated 2026-07-02 (baseline `09c1594`, 340 tests). This audit is against today's tree (554 tests). The old report is history; where they disagree, this one is current.

| Area | Status |
|---|---|
| 1 — Fund-transfer verification (proposal only) | ✅ Complete — below |
| 2 — Redirect path cross-contamination | ✅ Complete — below |
| 3 — UI/UX vs. brand standard | ✅ Complete — below |
| 4 — Dead code / crash-risk / Firebase rules | ✅ Complete — below |
| 5 — Release readiness | ✅ Complete — below |

---

## Area 1 — Fund-transfer verification (Plaid-based replacement for Dwolla)

> ⚖️ **This is a written design proposal only. Nothing in this section is implemented, and
> nothing in it is legal clearance. It requires fintech attorney review before any part of
> this ships.** Tithe's money-transmission licensing status is unresolved and remains a
> known legal blocker.

### 1.1 Ground truth — what exists today (all verified in-tree this session)

- **Dwolla is retired in practice, not in code.** `BankConnectionService.createDwollaCustomer`
  (`Tithe/Services/BankConnectionService.swift:393-444`) has **zero call sites** — its intended
  caller (Screen 9A KYC) was deleted. Even flipping the server kill-switch would leave every
  link attempt failing with `dwollaCustomerNotFound` (`backend/functions/index.js:576-578`).
  The Dwolla callables remain deployed-dark behind `isSavingsEnabled()` which **fails closed**
  in the repo (`index.js:48-67`) — ⚠ whether that fail-closed version is *deployed to
  production* is unverified (task #113, founder-gated; `DEPLOYED.md` has no stamp after
  2026-07-09 for functions).
- **The design direction is already ratified**, not open: `.planning/FUTURE-PATH-SELF-TRANSFER.md`
  (Decisions #23–#27, flow-of-record v2 authored by the founder 2026-07-22) and
  `.planning/SELF-TRANSFER-DESIGNER-BRIEF.md` v2. This proposal *synthesizes and
  live-verifies* that direction; it does not compete with it. Counsel question **Q26** is
  drafted in that doc and pending.
- **Plaid integration state:** production link tokens request `products: ["auth"]` +
  `required_if_supported_products: ["identity"]` (`backend/functions/index.js:139-140`).
  Transactions is not enabled. Because production Plaid was never activated, there are **no
  production Items** — enabling Transactions for new links has an empty re-consent
  population (verified claim from the ratified plan, consistent with the code).
- **Nothing of the verification engine is built.** No `expectedTransfers` collection, no
  `registerExpectedTransfer`/`getVerificationStatus` callables, no attestation code in the
  iOS target (greps clean, this session).
- **Reusable machinery already in production:** JWS-verified Plaid webhooks
  (`index.js:2235-2281`), the local consequence ledger with `.owed`/settle/revert semantics
  (`ConsequenceStore`, `SettlementService`), and `recordConsent` server-side consent records.

### 1.2 Proposed architecture (the ratified model, stated precisely)

**One sentence:** the member moves their own money between their own accounts using their
own bank; Tithe never initiates, holds, routes, or instructs — it *witnesses* the transfer
afterward through read-only data the member consented to share.

**Flow (v2, flow of record):**

1. **Obligation created.** Member on the Future path breaks a session →
   `ConsequenceRecord(outcome: .owed)` locally + `registerExpectedTransfer` (new callable)
   writes an expectation server-side: amount, source/destination account pair, window,
   baseline balance snapshot. Client-write-denied Firestore collection, same posture as
   `transfers`.
2. **The errand.** Consequence screen shows the amount and the member's own linked accounts,
   with best-effort "Open [Bank]" (universal link keyed off Plaid `institution_id`; written
   instructions with copy-button as source of truth beneath). Deliberately lands on the bank's
   home screen — a pre-filled transfer would rebuild the silent auto-ACH this design escapes.
3. **Arming = a backgrounding clock, not a tap.** Leaving Tithe starts a silent
   server-configurable threshold (~20s). Return past threshold → attestation is armed.
   Deep-link and copy-details paths run identical rules.
4. **Self-confirmation, concretely — two components:**
   - **(a) Recall-entry attestation:** the member enters the amount *from memory* (no amount
     displayed, no autofill); must match to unlock; one miss → reveal, never trap. Then the
     terminal slide gesture. This is a deliberate act with teeth ("if it doesn't arrive, it
     stays on your ledger"), recorded via the existing `recordConsent` machinery as a new
     consent type — timestamped, server-side, IP-stamped.
   - **(b) Read-only verification:** a scheduled matcher compares the expectation against
     Plaid data on the member's own linked accounts — Transactions-grade matching (amount ±$1,
     window, account pair, direction) where enabled; balance-delta fallback otherwise.
     Verified → the existing ledger settles the record. Not verified in window → the record
     sits **unsettled** in the existing ledger surfaces. V1 standing is display-only; session
     gating is V1.1 against real member data.
5. **Unlock is immediate on attestation** (attest-then-verify). A hard verification gate was
   explicitly rejected: bank posting lag (pending in hours, postings 1–2 days, same-bank
   internals sometimes ambiguous) would jail compliant members for their bank's speed.
6. **Reversals:** watched inside the verification window only, logged internally, nothing
   member-facing in V1. Structural defense: different-institution destination marked
   "recommended" at setup.
7. **Shield-during-errand** (Decision #26): optional one-time "point at your bank app" picker
   at setup mints the bank's opaque `ApplicationToken`; it is subtracted from the shield set
   only while an errand is open, with web fallback. (Bundle-ID-based exemption is impossible —
   shields are opaque tokens, `ShieldEnforcementService.swift:47`.)

**Build phasing** (from the ratified plan; unchanged): P1 backend deployed dark behind the
same kill-switch → P2 iOS in the first post-launch update → P3 sandbox e2e → production
cutover → kill-switch flip. Launch (Aug 10) ships savings-dark regardless.

### 1.3 Plaid product selection

| Product | Role | Status |
|---|---|---|
| **Auth + Identity** | Account linking, ownership match | Already live (`index.js:139-140`, `verifyAccountOwnership`) |
| **Transactions** | Primary verification signal (read-only) | To enable for new links — products-array change, empty re-consent population; consent recorded at link per Plaid's Data Transparency Messaging |
| **Balance** | Fallback matcher (balance-delta), pre-errand display | Available on existing Items |
| **Transfer** | ❌ **Excluded, deliberately.** Plaid's docs are explicit that the Plaid customer **is the originator** of transfers it requests — using it would make Tithe the ACH originator, re-creating the exact flow-of-funds posture (and the processor/underwriting/Nacha stack) this design exists to eliminate. | Never |

Plaid connections are read-only by default; Transactions writes nothing to member accounts.
[UNVERIFIED — pricing] Per-Item Transactions pricing was asserted "trivial vs any rail" in
the ratified plan; current pricing was not re-verified this session and should be confirmed
before the P1 build (the plan itself flags this).

### 1.4 How comparable products confirm transfers — and why Tithe's posture differs

- **Wise** holds state money-transmitter licenses in nearly every state, and operates
  through partner Community Federal Savings Bank where not directly licensed — because it
  *receives customer funds and pays them out*. Notably, Wise entered a **multi-state consent
  order in 2025** — evidence that even fully licensed players draw coordinated state
  scrutiny. Its mechanism is not available to Tithe without that licensing stack.
- **Acorns** moves money into custody through its own regulated stack (broker-dealer +
  partner bank custody) [UNVERIFIED — exact custody chain not confirmed from primary
  sources this session]. Same conclusion: its confirmation mechanism sits inside licenses
  Tithe does not hold.
- **Commitment-device incumbents (stickK, Beeminder)** solve it by *being the payee*: they
  charge the user's card as a merchant and forward stakes onward. That is merchant
  acquiring, not money transmission — but it means the company takes the money, which
  Tithe's product thesis categorically forbids ("the money never goes to Tithe").
- **The genuinely comparable posture is PFM apps** (read-only budgeting/tracking tools):
  they observe user-initiated transactions via aggregators and never touch funds. No
  money-transmitter licensing applies to pure observation. Tithe's model is PFM-posture
  observation **plus** an app-behavior consequence keyed to what is observed — the delta
  that only counsel can bless (Q26).

**No national license exists** — money transmission is licensed state-by-state (~50
applications, bonds, net-worth requirements), which is why "get licensed" is not a viable
alternative for a pre-launch company and why the no-custody design is the correct
architecture *if* counsel confirms the read below.

### 1.5 Where legal risk still sits (the honest list)

1. **Federal (FinCEN/BSA):** money transmission requires **both** "acceptance" of funds
   *and* "transmission" (31 CFR 1010.100(ff)(5)). Tithe accepts nothing and transmits
   nothing — a strong textual argument of non-applicability. **Argument, not clearance.**
2. **State layer:** definitions vary; some states reach "facilitating" or advertising
   transmission. A 50-state read is counsel's job. **This is the core of Q26(a).**
3. **Conditioning app functionality on a member's own financial transfer** is novel.
   Precedent in-product: the HealthKit-verified fitness unlock, already counsel-reviewed.
   Whether transfer-as-unlock-condition raises consumer-protection issues beyond that
   precedent is **Q26(b)**. Copy discipline is load-bearing: Tithe must never say "we
   transfer/move your money" — voice of record: *"your money never touches us; you move it;
   the app witnesses it."* (UDAP exposure lives in sloppy copy.)
4. **Plaid's own permission layer — NEW FLAG, not in the ratified plan:** Plaid's Developer
   Policy requires clients to access end-user data only for **"the use case reviewed and
   permitted by Plaid in writing."** Using Transactions data to verify consequence transfers
   and affect account standing is a specific use case that should be **confirmed with Plaid
   in writing** before P1 ships — alongside the express-consent requirements (clear and
   conspicuous, categories + purposes specified, revocation path). 🚩 Add to the P0
   checklist next to the pricing re-verification.
5. **Privacy surface expansion:** enabling Transactions expands collected data → privacy
   policy + App Store data declarations must update first (already counsel-routed as
   decision #5's condition; note the live privacy policy independently carries two known
   false claims — task #103 — fix together, not separately).
6. **Reg E posture [UNVERIFIED — attorney question, not researched to conclusion]:**
   since Tithe initiates no EFTs, error-resolution obligations should sit with the member's
   banks — but attestation UI must never mimic transfer-authorization language, or it
   invites the argument that Tithe "authorized" something.
7. **Residual Dwolla machinery:** consents, POA text, and KYC strings still in the tree are
   wrong-copy hazards for self-transfer members (a debit authorization for a debit Tithe
   never makes). The ratified plan already schedules their removal (P2, decision #8);
   Areas 2–4 of this audit will inventory the surfaces.

### 1.6 Area 1 log

**Fixed:** nothing — by design. This area is proposal-only; no code was written or changed.

**Flagged:**
- 🚩 **Requires fintech attorney review before any part of this ships** — the whole design;
  concretely Q26(a)/(b)/(c) as drafted in `FUTURE-PATH-SELF-TRANSFER.md:82-95`, still unsent
  pending the overdue counsel batch (STATUS.md gate #2, 🔴).
- 🚩 **Plaid written use-case permission** for verification-gating via Transactions data —
  new item, add to P0 (§1.5.4).
- 🚩 **Transactions pricing re-verification** before P1 (§1.3, flagged by the plan itself).
- 🚩 **Production deploy state of the fail-closed kill-switch unverified** (task #113) —
  prerequisite hygiene for *any* rail work.
- 🚩 **Q26 not yet sent** — it rides the counsel channel that is 8+ days overdue; escalation
  is already the top item in STATUS.md's do-next.

**Sources (live-verified this session):**
[Plaid Transfer docs — originator definition](https://plaid.com/docs/transfer/) ·
[Plaid Transfer glossary](https://plaid.com/docs/transfer/glossary/) ·
[31 CFR 1010.100 (eCFR)](https://www.ecfr.gov/current/title-31/subtitle-B/chapter-X/part-1010/subpart-A/section-1010.100) ·
[FinCEN CVC guidance FIN-2019-G001 (acceptance + transmission framework)](https://www.fincen.gov/system/files/2019-05/FinCEN%20Guidance%20CVC%20FINAL%20508.pdf) ·
[Wise US — how customer funds are protected / partner bank](https://wise.com/help/articles/5toCJQjm9MkTs8bEKSm30O/how-our-us-entity-wise-us-inc-protects-customer-funds) ·
[Wise multi-state consent order (CA DFPI, 2025)](https://dfpi.ca.gov/wp-content/uploads/2025/07/Consent-Order-Wise-US-Inc.-Multi-State.pdf) ·
[Plaid Developer Policy — written use-case permission](https://plaid.com/developer-policy/) ·
[Plaid Data Transparency Messaging — Transactions consent scope](https://plaid.com/docs/link/data-transparency-messaging-migration-guide/)

---

## Area 2 — Redirect path cross-contamination (Savings / Philanthropy / Fitness)

**Method:** inventoried every surface that branches on `TitheMethod` (34 files), then swept
all member-facing surfaces for path-specific language (`$`, charity, savings, steps) rendered
*without* a method branch. Leaks are the difference. Build + full suite green after fixes
(554 pass / 0 fail).

### 2.1 Verified clean (method-aware and exhaustive, checked this pass)

`EarlyExitDecisionView.warningBody` (all four cases incl. `.wellbeing` "you owe the work") ·
`ActiveSessionView.consequenceLine` · `SessionCompleteView.earlyExitMessage` ·
`Screen14_Celebration` stake lines · `SessionSetupView` consequence line ·
`ConsequenceConfirmationView` (charity/savings split; fitness never reaches it) ·
`ExitConfirmView` (exhaustive since `78916a8`) · `LedgerView` row copy (record-method-keyed,
fitness rows format steps not dollars, `LedgerView.swift:409`) · `LedgerNarrative` money math
(`.filter { $0.method != .wellbeing }`, `LedgerNarrative.swift:172` — step goals are never
summed as dollars) · `ConsequenceStore.outstandingTotal()` (`.owed`-only via `isOutstanding`,
`ConsequenceRecord.swift:231-233` — fitness `.pending` debts excluded) · Dashboard live
`moduleContent` (per-method variants, `DashboardView.swift:598-622`) · Live Activity
`currentConsequenceLine` · `ShieldConfigurationProvider` (fitness vs standard variant; quote
pool is brand-neutral) · `ScheduleRedirectSummary.methodRateLine` (**fitness carries no
dollar rate** — explicit guard, `ScheduleOverviewRow.swift:159`) · `SettingsView.titheSection`
main gating (fitness rows vs amount row vs `.future`-only bank rows) · `UpsellModalView`
closing tagline (wellbeing arm counts workouts, not dollars).

### 2.2 Fixed (2 clear leaks, both in the receipt surface)

1. ✅ **Fitness members received the money receipt.** `DashboardView.swift:338` routed *every*
   `.earlyExit` terminal to `ReceiptView` — but three fitness paths land that phase
   (`chooseFitnessDebt` :641, `chooseFitnessCharity` :586, earn-back guard-fail :672,
   all in `SessionService.swift`). A fitness carry-forward member saw: **"Amount $10.00"**
   (a tithe amount they may never have set), **"Pending · settles in 1–3 days"**,
   a **"Future to date"** label (savings language), and a to-date total summing `.wellbeing`
   records' `amountOrGoal` — which stores **step goals** — as dollars (**"$13,000.00"**).
   The cover's own comment always said fitness carried/cleared keep the acknowledgment
   screen; the condition now enforces it: `.earlyExit && selectedMethod != .wellbeing` →
   receipt, else `SessionCompleteView` (which handles `.wellbeing` correctly).
   *Fix: `DashboardView.swift` presentation guard + decision-record comment.*
2. ✅ **Charity receipt carried savings settlement copy.** `ReceiptView.swift:70` showed
   "Pending · settles in 1–3 days" on both money paths. On the **live** charity path nothing
   settles over days — Every.org resolves in-session (owed at 5 minutes,
   `ConsequenceService.swift:71`) and the next screen says "the donation is complete."
   Identical defect class the founder ruled out of `ExitConfirmView.settleCopy` on
   2026-07-31. Now method-aware: `.cause` → "Completing with Every.org" (hews to the ruled
   language; **flagged for CMO pass**); `.future` deliberately keeps the settles line (founder
   deferred savings copy until the self-transfer UI exists).
   *Fix: `ReceiptView.swift` — `statusText` computed property.*

### 2.3 Flagged (ambiguous or founder-gated — NOT fixed)

- 🚩 **The `nil`-method family defaults to savings, cross-path.** Three independent sites:
  `ConsequenceService.swift:135-148` records a nil-method consequence as `method: .future`
  — making it **settleable through the real Dwolla rail** via `SettlementService` routing;
  `SessionLiveActivityController.swift:96` renders nil as "savings";
  `ReceiptView.totalLabel` gives nil "Future to date". Fixing means choosing what a
  no-method member *should* see and how the record routes — money-path logic, founder-gated.
- 🚩 **False receipt on no-consequence exits.** `reapplyShields()` double-failure
  (`SessionService.swift:543`) ends any-method sessions at `.earlyExit` with **zero charge**
  — a savings/charity member then sees "What moved. Amount $X" when nothing moved.
  Distinguishing charged vs chargeless at `.earlyExit` needs a signal the phase doesn't
  carry (the `shieldRestoreFailed` App Group flag covers only one of the paths). Business
  logic → founder.
- 🚩 **Fitness→charity acknowledgment copy.** After the fix, a fitness member who donates at
  exit gets `SessionCompleteView`'s "Your fitness goal is logged." — technically wrong for
  the donation they just made. Mitigated: `ConsequenceConfirmationView` ("given.") presents
  over it when the donation confirms. A proper line is a CMO call.
- 🚩 **Method-switch residue in Settings.** `SettingsView.swift` (titheSection) renders the
  checking-account row whenever `linkedAccount` exists — including for a member who switched
  `.future` → `.wellbeing` and still has the Keychain record. What method-switching should
  do with linked accounts is a product decision (the method-change flow routes through the
  values quiz; account cleanup semantics are undefined).
- 🚩 **`ReceiptView.toDateText` sums all outcomes** (owed + pending + completed), overstating
  "money moved" vs the documented completed-only house rule (`LedgerNarrative.swift:16-23`).
  Not cross-path contamination — an accuracy defect; deferred to Area 4 (logic errors)
  rather than fixed out-of-scope here.

---

## Area 3 — UI/UX quality against the brand standard

**Method:** locked tokens audited *against*, never altered. Swept raw color/font values that
bypass tokens, brand-law mechanics in member-facing strings, palette conformance, and
component consistency. Build + full suite green after the one fix (554 pass / 0 fail).

### 3.1 Verified clean

- **Palette conforms to the locked brand set** (`AppDesignSystem.swift:39-51`): powder blue
  = `babyBlue #A8C8E6` (dominant ground) · espresso = `deepEspresso` · cream = `butterCream`
  · cherry accent = `vibrantRed #D32929`, with `oxblood` aliased to it as "THE single accent
  — money moment + key CTAs." No token altered; audit-only.
- **Raw-value discipline held.** Zero `Color(hex:)`/`Color(red:)` outside the token files
  (the build-17 "131 value-identical swaps" sweep has not regressed). One raw font size in
  the whole app — `DashboardView.swift:935`, a **dated founder ruling** (2026-07-27, greeting
  at 30pt to clear one line) with Dynamic Type preserved via `relativeTo:` — decision-
  recorded, not a bug. The `Color.white/.black.opacity(…)` literals in Dashboard/Ledger are
  scrim-over-dark-ground patterns, most already drawing their *alpha* from `TitheOpacity`
  tokens; not wrong-value bugs.
- **Brand law sweep — no violations on any live surface.** No likes, comments, leaderboards,
  or follower counts anywhere. Community is a **finite 8-piece editorial feed** — no infinite
  scroll. No discounts, no countdown mechanics. `TrialBannerCardView` is factual state
  ("Your trial ends in N days"), dismissible, links to plans — information, not manufactured
  urgency. The shield quote pool is brand-neutral. The tab bar carries icon + label
  (discoverability/a11y).
- **One exemplary case worth naming:** `SettingsView.swift:961` — the notification toggle
  backed by the legacy `tithe.notif.streaksEnabled` key renders as **"Absence
  Notifications"**, with a CMO decision-record explaining the key survives only to preserve
  members' existing opt-out state, and that it gates a multi-day-gap re-engagement prompt,
  not a streak. The member never sees the word. This is how a brand-law retirement should be
  executed.

### 3.2 Fixed (1 — documentation-only, zero runtime impact)

1. ✅ **`TitheTypography`'s header described a type system that no longer exists.**
   The block claimed a Figtree (display) + Inter (text/data) two-tier pairing and listed
   those files as the bundled faces — but **every token in the struct resolves to Neue Haas
   Display (Bold ×21 / Mediu ×10 / Roman ×18) or FuturaCyrillicBook (×3)**, and there are
   zero `Font.custom("Figtree…")`/`("Inter…")` references in the app (verified by grep;
   consistent with task #51 "Adopt Inter — SUPERSEDED by Neue Haas Display"). Corrected with
   a **dated, visible correction** that states current truth, points at
   `AppFont` as the face constants of record, and preserves the superseded text verbatim as
   the decision record it contains (Ireland's direction, 2026-06-02) — per the house rule:
   code is truth, documents are corrected visibly, never silently.
   *Fix: `Tithe/Design/TitheDesignSystem.swift` header block.*

### 3.3 Flagged (design/redesign calls or scheduled work — NOT fixed)

- 🚩 **Three coexisting token systems** — `TitheDesignSystem` (legacy, dark/light-adaptive),
  `AppDesignSystem` (current, light-only by founder decision), `FocusHome` (Dashboard hero
  layer). `DashboardView` — the most-viewed screen — mixes all three in one file. The
  migration is tracked work with its own sequencing; unifying it is not an audit fix.
- 🚩 **The Gate-2/Gate-3 visual seam.** `Screens/Auth/SignInView.swift` (12 legacy-token
  refs, **0** AppColor/AppFont) and `Screens/Paywall/PaywallView.swift` (33 legacy refs,
  **0** AppColor/AppFont) are entirely on the retiring token system — while the onboarding
  screens they shadow (`Screen3_SignIn`, `Screen13_Paywall`) are fully on the current one. A
  returning signed-out member or a hard-paywalled member crosses into a visibly different
  design language at exactly the two most trust-sensitive gates. Redesign call, not a bug —
  both screens are internally consistent.
- 🚩 **Dead font files bundled.** Figtree + Inter files remain in `Tithe/Fonts/` and
  `Info.plist` → `UIAppFonts` with zero code references — dead bundle weight. Not removed:
  unbundling touches `Info.plist`/`pbxproj` days before the RC for zero functional gain.
  Housekeeping pass, alongside the correction note now in `TitheTypography`.
- 🚩 **Schedules boards' self-flagged token candidates.** `DayBoardMetrics`/
  `MonthBoardMetrics` (`ScheduleDayView.swift:339`, `ScheduleMonthView.swift:329`) carry
  their own "migrate into TitheDesignSystem at the next token pass — design-system files
  are frozen for this task" notes. Honored as written.
- 🚩 **Dormant V2 carries a brand-law conflict** — noted per the do-not-touch rule, not
  because it's unused: `AggregateStatsView.swift:43` renders `stats.activeStreaksCount`
  ("streaks" stat) in the dormant friends/invites surface. Task #95 ruled "no streak
  counter, in any form." Not broken, fully unreachable today, **left untouched** — but it
  must be resolved before V2 ever activates.
- 🚩 **Duplicate-surface debt** (consistency, not correctness): two sign-in implementations
  and two paywall implementations exist by design (onboarding vs. gate fallback). Each pair
  drifts independently — the token-system split above is the visible symptom.

---

## Area 4 — Dead code, crash-risk, and Firebase security

**Protected features honored:** the aggregate-presence module and the friends/invites layer
(`CommunityView`, `AggregateStatsView`, `FriendsListView`, `InviteLinkView`, the
`CommunityService` listener half, `Pact`/`CommunityAggregate` models) were **not deleted,
cleaned up, or reactivated**. Nothing dormant was found actually broken. Staged engines
(`GoalStore`, `GoalAttributionEngine`, `PatternsEngine` narratives,
`DashboardAccumulationEngine`, `AnnualAccountEngine`, `TimeRestitutionEngine`,
`FitnessRingProgress`) are likewise untouched — staged is not dead.

### 4.1 Fixed

1. ✅ **Four orphaned view files deleted** (zero call sites, each verified twice — once by an
   independent research pass, once fresh this area; deletion cannot change runtime behavior):
   - `Screens/Habits/WorthyHabitPrompt.swift` — implemented a completion-moment habit prompt
     the founder reversed 2026-07-24 (`SessionCompleteView.swift:74-79` documents the ruling);
     the file outlived its feature.
   - `Screens/AuditOnboardingView.swift` — a complete second implementation of the onboarding
     audit, superseded in routing by `AuditFlowView`. Its child views
     (`AuditPlatformSelectionView`/`AuditQuestionView`/`AuditCommitmentView`) live in
     **separate files** and remain — they serve the live `AuditRetakeView`.
   - `Views/FitnessRingPrototypeView.swift` — self-declared "PROTOTYPE ONLY … placeholders";
     its `FitnessRingView` was also orphaned. The **engine** (`Services/FitnessRingProgress`)
     and its tests stay.
   - `Views/PresetPillsRow.swift` — pure orphan, no references anywhere.
   All four remain retrievable: `git show 87bd118:<path>`. pbxproj entries removed; build +
   full suite green after deletion (554 pass / 0 fail).
2. ✅ **`ReceiptView.toDateText` now obeys the documented counting rule.** It summed *every*
   record of the member's method — `.owed`, `.pending`, `.expired` included — so "Given to
   date" counted donations that never completed. The house rule is written twice
   (`LedgerNarrative.swift:16-23`; `DashboardAccumulationEngine` precedent): completed-only.
   One-line filter, precedent-cited in the comment. *(Deferred here from Area 2.)*
3. ✅ **Two lying comments corrected, visibly and dated:** `AuthService` deferred Dwolla
   customer creation to "Screen9A KYC submit" — a screen that was deleted; the correction
   records that `createDwollaCustomer` now has zero call sites and why that is intended.
   `CopyBank.blockScreenGreetings` claimed a 45s rotation in `ActiveSessionView` and
   consumption by the Dashboard quote card — neither exists; the pool has zero live
   consumers (retained per the bank's do-not-delete convention).

### 4.2 Crash-risk (severity-tagged)

- **Zero `try!` and zero `as!` in the entire app and all five extension targets.** Genuinely
  exceptional for a codebase this size.
- **Three `fatalError` sites, all deliberate infrastructure guards, none reachable by member
  action:** `AppGroup.swift:20,30` (App Group entitlement misconfiguration — a build-config
  error that *should* die loudly at launch) and `ModelContainerLoader.swift:163` (below even
  the in-memory fallback — documented as "the one legitimate crash left").
- **Six force-unwrapped `URL(string:)!`** — all compile-time string literals
  (`LegalConsentView.swift:8-11`, `TermsOfServiceView.swift:10`, `PrivacyPolicyView.swift:10`).
  Cannot fail at runtime with these inputs; accepted pattern, no change.
- 🚩 **Silent failures that mask real problems** (flagged, severity-tagged, not fixed —
  each needs product/founder input):
  - **HIGH:** `BankConnectionService.needsRelink` — a Plaid-webhook-set flag with **no UI
    consumer** (self-flagged at `:134-138`). A member's broken bank connection is invisible
    until a settle attempt independently fails. Promotion to a visible surface is already a
    P2 requirement of the self-transfer plan.
  - **HIGH:** `AuditFlowView` (the live onboarding Algorithm Audit) collects into local
    `@State` and **persists nothing** — the answers to a flagship onboarding moment are
    silently discarded on dismiss. The persistence path exists (`AuditService.completeAudit`,
    used by the retake flow); wiring it is feature work, not an audit fix.
  - **MEDIUM:** `AuditService.hasRedirectRateIncreased` (`:529-538`) reads two App Group
    counters nothing writes — always `false`, silently. `hasNewBlockedPlatformSinceLastAudit`
    (`:543-557`) compares encoded byte size, so same-count/different-apps swaps are missed.
  - **MEDIUM:** `SessionService.reapplyShields()` success-but-stale-deadline: restore
    succeeds past `scheduledEnd` → no phase change; the member is left on an exit screen
    with shields re-applied and no timer (`SessionService.swift:548-551`).
  - **MEDIUM:** six chained `fullScreenCover`s on the root TabView; the codebase itself
    documents that a seventh silently never presents (`TitheApp.swift:526-530`). Whether
    `ReAuthorizationModalView` reliably wins over a later-chained exit cover when both
    bindings are true is **not determinable from source** — needs one runtime check.
  - **LOW (documented-deliberate):** SwiftData session mirror is best-effort ("may lag,"
    `TitheApp.swift:721-724`); community writes and telemetry are fire-and-forget by design.

### 4.3 Dead code flagged, NOT fixed (founder-gated or deliberately retained)

- 🚩 `SessionService.checkEarlyExitFlag()` (`:497-501`) — its guard key
  (`earlyExitRequested`) is **never set `true` anywhere**; the only `= true` in the repo is
  inside `ShieldActionExtension.swift:9`'s stale doc comment describing a shield button that
  is never rendered (`secondaryButtonLabel: nil` in both variants). The function's
  "retained as a fallback" rationale is therefore void — but it lives in the money-adjacent
  session service, so removal is founder-gated. The stale extension doc comment should be
  corrected in the same pass.
- 🚩 `blockingConfirmed` App Group key — written by the DeviceActivity extension, read by
  nothing. Cross-process; removal touches two targets.
- 🚩 `AppGroup.Keys.shieldOwnerActivity` / `.scheduleDeferredID` typed constants — used by
  no code; the extensions hardcode raw strings (extensions cannot import `AppGroup`). The
  broader hazard is documented in-repo: **no compiler check exists on any cross-process key
  name**, including the load-bearing `titheMMethod` typo.
- 🚩 `Screen5_Intent.swift` + the `.intent` enum case — orphaned by routing; in-code note
  defers removal to the designated "ios-clean" pass (frozen rawValues). Honored.
- 🚩 `NotificationService.scheduleCalendarAlert` / `scheduleAuditCheckIn` — fully built,
  zero call sites. Whether to wire or delete is a product decision.
- 🚩 `onConsequenceRecord` (`backend/functions/index.js:1473`) — Firestore trigger on a path
  (`users/{uid}/consequences`) **no client code writes** (`ConsequenceStore` is App-Group
  UserDefaults only; repo-wide grep confirms). Community aggregate totals it feeds can never
  increment. Removal or activation both have deploy implications → founder.

### 4.4 Firebase security

- **No `allow read, write: if true` anywhere.** Posture is default-deny with an explicit
  server-managed-key blocklist on `users/{uid}` writes (`dwollaCustomerUrl`,
  `identityVerified`, `plaid*` flags…), owner-read-only on `users`, and **deny-all client
  access** on `plaidItems`, `counters` (velocity slots), `consents`, `integrations`,
  `transfers` (read-only), `transferLookup`, `aggregateProcessed`. Both webhooks verify
  signatures and fail closed (Plaid ES256 JWS `index.js:2235-2281`; Dwolla HMAC
  `timingSafeEqual` `:2469-2488`). This is a strong rules file.
- 🚩 **The one soft spot:** `consequences/{consequenceId}` allows **owner write**
  (`firestore.rules:51-53`) on a path nothing client-side writes, under a stale comment
  ("ConsequenceService writes these" — it does not). More permissive than needed by the
  brief's own standard. Not fixed here: a repo-only rules edit would create repo-vs-
  production rules drift, and rules deploys are founder-run. **Recommendation: tighten to
  write-deny at the next rules deploy**, alongside resolving the `onConsequenceRecord`
  trigger above (they are two halves of the same abandoned pipeline).
- **No Cloud Storage config exists** (`firebase.json` has no storage block, no
  `storage.rules`) — Storage is unused; nothing to audit.
- 🚩 **Cross-reference, already filed as task #113:** whether the fail-closed savings
  kill-switch (`8a43120`) is actually *deployed* is unverified — `DEPLOYED.md` has no stamp
  after 2026-07-09 for functions. Founder console check required; prerequisite hygiene for
  everything in this section.

---

## Area 5 — Release readiness

### 5.1 Verified clean

- **Info.plist permission strings: present and accurate.**
  `NSHealthShareUsageDescription` describes read-only fitness verification;
  `NSHealthUpdateUsageDescription` states "Tithe never adds or changes your health data" —
  and the code proves it (`HealthKitService.swift:61` requests `toShare: []`, read-only).
  `NSCalendarsFullAccessUsageDescription` matches the calendar-triggered session feature
  (EventKit, iOS 17 full-access key — the correct one). No camera/mic/location APIs are used
  anywhere and no such strings exist — nothing over-declared, nothing missing.
- **Zero raw `print(`/`NSLog`/`debugPrint` statements** in the app and all five companion
  targets. All logging routes through `TitheLog` (os.Logger).
- **Zero hardcoded credentials, API keys, or test accounts** in Swift sources. Plaid link
  tokens are minted server-side; the client holds no Plaid/Dwolla secrets.
  (`GoogleService-Info.plist` is standard Firebase client config, not a secret.)
- **Debug affordances are all `#if DEBUG` + env-var opt-in** — `TITHE_DEMO_DATA`,
  `TITHE_SESSION_PHASE`, `TITHE_START_SCREEN`, the simulator Screen-Time grant, the
  onboarding-paywall auto-advance. None compiles into Release. The one non-DEBUG gate is
  `BuildChannel.isTestFlight` (session-display toggle) — deliberate TestFlight-only UI,
  not a leftover. Crashlytics is deliberately disabled in DEBUG only.

### 5.2 Fixed

1. ✅ **The hardcoded founder-name greeting — the one genuine piece of test data in a
   production path.** `DashboardView.greetingLine` rendered "Good morning, **Ireland**," for
   every member — the founder's name, self-flagged in code as demo-build hardcoding to be
   wired "before shipping to a real multi-user cohort." Now reads the member's own first
   name from the auth profile (`authService.currentUser?.displayName`, captured at Apple
   sign-in), with a graceful nameless fallback — "Good afternoon," — that preserves the
   founder-set copy shape (single line, trailing comma reading into the subtitle). Long
   names are absorbed by the existing `lineLimit(1)` + `minimumScaleFactor(0.7)`.
   🚩 One CMO glance requested: confirm the nameless fallback form "Good afternoon," reads
   as intended (Apple shares the name only at first sign-in and members can withhold it, so
   the fallback WILL be seen by some members).
   *Fix: `DashboardView.swift` — `memberFirstName` + rewritten `greetingLine`.*

### 5.3 Notes (no action)

- Dead Figtree/Inter font files in `UIAppFonts` were flagged in Area 3 (housekeeping pass,
  not pre-RC churn) — the only Info.plist cleanup deferred rather than done.
- The demo-data architecture (opt-in via `SIMCTL_CHILD_TITHE_DEMO_DATA`, `#if DEBUG` only)
  is itself a 2026-07 fix for a prior class of this problem and is correct as designed.

---

# Close-out — all five areas complete

**Branch:** `audit-2026-07-31` · 5 commits (`fd7bf9c` → this one) · **nothing merged to
main** — merge is the founder's call after review.
**Verification:** build + full suite green after every fixing commit — **554 passed /
0 failed / 4 skipped**, five consecutive runs.

## Acceptance criteria

- [x] Fund-transfer verification: written design proposal delivered, not implemented,
      explicitly flagged for fintech-attorney review (Area 1)
- [x] All three redirect paths checked for cross-contamination; 2 clear leaks fixed,
      5 ambiguous cases flagged with file/line references (Area 2)
- [x] UI/UX audited against the brand system; 1 implementation bug fixed (doc), 6
      redesign-level items flagged separately; no locked token altered (Area 3)
- [x] Dead code/crash-risk/Firebase rules audited; 4 orphan files deleted + 3 fixes
      applied; business-logic and security-model items flagged, incl. the one rules
      soft spot (Area 4)
- [x] Release readiness cleaned up: Info.plist verified accurate, zero prints, zero test
      credentials, the hardcoded founder-name greeting wired to the real profile (Area 5)
- [x] Dormant features (aggregate-presence, friends/invites) left untouched; nothing
      dormant found broken
- [x] AUDIT_REPORT.md delivered at repo root with every fix and flag logged
- [x] Nothing merged to main

## The five decisions this audit leaves with the founder

1. **Q26 + the Plaid written use-case permission** (Area 1) — both ride the overdue counsel
   channel; nothing in the self-transfer build should start before them.
2. **The nil-method → savings default family** (Area 2) — three sites, one of which makes a
   method-less record settleable through the real money rail.
3. **The Gate-2/Gate-3 token-system seam** (Area 3) — redesign call at the two most
   trust-sensitive screens.
4. **`consequences/{id}` owner-write + `onConsequenceRecord`** (Area 4) — tighten and
   retire together at the next founder-run rules/functions deploy, after the #113 console
   verification.
5. **The chargeless-exit receipt** (Area 2/4) — whether `.earlyExit` should carry a
   charged/uncharged signal so no member ever sees "What moved." over nothing.
