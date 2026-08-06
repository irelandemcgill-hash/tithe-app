# Tithe — STATUS

> **The single source of truth for "where are we."** Read this first; everything else in
> `.planning/` is either detail (checklists, the counsel pack) or dated history (`archive/`).
> This file replaces the old sprawl of per-session overview docs and the stale GSD phase
> tracker. If another doc disagrees with this one about *current state*, this one wins — and
> fix the other doc.

**Last updated:** 2026-08-06 · **Launch target:** ⚠️ **Aug 10 SLIPPED — no new date set** (founder ruling 2026-08-06 after the whole-product audit found 7 P0s; see [`AUDIT-2026-08-06.md`](AUDIT-2026-08-06.md)) · **Branch:** `ui-ux-audit-polish` (**pushed — synced with origin @ `dd7ac10`**; the five-area audit branch `audit-2026-07-31` merged in, fast-forward — deliverable: [`AUDIT_REPORT.md`](../AUDIT_REPORT.md) at repo root: 9 fixes incl. the fitness money-receipt leak and the hardcoded "Ireland" greeting, 22 flags, 5 founder decisions enumerated in its close-out)

---

## Now (the four facts)

| | |
|---|---|
| **Build** | **2.0 (26) — UPLOADED Aug 6 (ASC processing)** (`Tithe-2.0-build26-3faaa51`, archive in Organizer's library; uploaded via xcodebuild -exportArchive with the stored upload options — TestFlight internal only. Six dSYM warnings for binary-distributed frameworks [Firestore, LinkKit, gRPC family] are the usual non-blocking ones). All four build-25 walk findings fixed (`d5c2f41`): Keep-going resume (elapsed restore, expired-window completion, sessionIsActive + DeviceActivity monitoring restored on Continue), Begin Focus card reads the shared goal-aware consequence line, carried-debt "days left" capped at the 2-day policy, and "$0 given" root-caused to a display binding (given/redirected now read the new `ConsequenceStore.settledTotal(for:)` — the donation had settled correctly; no money logic touched). 564 tests / 0 fail (5 new). Walk: [`QA-RUNSHEET-BUILD26.md`](QA-RUNSHEET-BUILD26.md) (~20 min, changed surfaces only). Prior 25: build-24 walk's four findings (`ccc97ae`); walked Aug 3 → findings became this build. Prior 24 (`Tithe-2.0-build24-978a17a`): 23's rulings implemented. 23 was walked by the founder; every ruling from that walk is implemented in 24: fitness goal editor (metric choice + adjustable targets), surcharge-free carry-forward, two-option fitness exit, SlideToAct rebuilt, dismissible session cover, carried-debt dashboard line, "Carried." fix. 559 tests / 0 fail. Walk: [`QA-RUNSHEET-BUILD24.md`](QA-RUNSHEET-BUILD24.md) (~25 min, changed surfaces only). Prior 23: Carries build 21's full content **plus the walk's two findings fixed**: the charity P0 (picker at onboarding + Settings, nil-charity dispatch guard → visible `.owed`) and the Settings method switcher. 559 tests / 0 fail. **Builds 21/22 are dead:** 21's archive was invisible to Organizer and never uploaded; the TestFlight "22" is an OLD binary (pre-Jul-19 source) with an auto-bumped number — expire it in ASC, walk nothing on it. Walk: [`QA-RUNSHEET-BUILD23.md`](QA-RUNSHEET-BUILD23.md) (~62 min, new Leg 6 before the charity leg). Founder confirmations still open: DSA answered / app availability US-only / subscriptions matched. Prior: Prior: **2.0 (20)** UPLOADED Jul 24 (processing) — presence line + bare completion (Decisions #28/#29), cut for the YC external-TestFlight track. **2.0 (19)** UPLOADED Jul 21 — the Phase-2 board-alignment pass (`55cd681`, Decision #21): 5-tab IA, Schedule calendar suite outline, Clarity home, espresso statements, Profile completions, TestFlight timer toggle. **2.0 (18)** archived same day, not uploaded — skye/espresso ground ruling (#20), Screen Time gate fix (`39497cf`), brand package. **2.0 (17)** UPLOADED Jul 19 (processing) — brand typography end-to-end (Neue Haas + Futura, widgets fixed, registration test) + zero-raw-value sweep (131 value-identical swaps) for the Tue Jul 21 CMO/GTM demo. **2.0 (16)** uploaded Jul 16 — community editorial feed (Decisions #17/#19) + $10 floor (#16) + the 7-lens diligence sweep batch (`ed7bba7`: P0 CTA disable, both-way clamps, privacy-manifest 1C8F.1, subscription test seam, +13 findings). Prior: 15 (Jul 15, QA-findings), 14 founder-walked on hardware. |
| **Backend** | 🟡 **Live behavior verified SAFE 2026-08-02; deployed VERSION still unproven.** Production `getLaunchConfig` returns **`{savingsEnabled: false}`** (live read-only probe of the real callable, this session) — the savings rail is OFF for every client and all three Dwolla callables fail-precondition on the same check. The immediate exposure this row previously carried (rail + SSN collection live against the Privacy Policy) is **not the current state**. All 23 deployed functions share **one source hash** — a single deploy batch, no partial drift. **Still open (robustness, not exposure):** `false` is what BOTH worlds return — the fail-closed code (`8a43120`, Jul 24) with any config, or the older fail-open code with an explicit `config/launch.savingsEnabled=false` doc. If it is the latter, deleting/renaming that doc would silently flip the rail OPEN. `DEPLOYED.md`'s last functions stamp remains **2026-07-07** (+ surgical 2026-07-09); no Jul 24 stamp exists. **Resolution: the next founder-run `firebase deploy --only functions` of current HEAD moots the question** — it ships fail-closed for certain, brings the presence-rollup work with it, and gets stamped in the ledger. Do it before launch. Rules + `communityPosts` seed (8 pieces) confirmed live 2026-07-16, founder-run. Ledger: [`backend/functions/DEPLOYED.md`](../backend/functions/DEPLOYED.md). |
| **Tests** | **560 passed / 0 failed / 4 skipped** (iOS, 564 total — measured 2026-08-05; +5 build-26 regression tests: 3 Keep-going resume, 2 settledTotal) · **48 / 48** (backend: money rail + GCal disconnect). Backend coverage is thin outside those three specs — 11 callables incl. `createDwollaCustomer`, `plaidWebhook`, `dwollaWebhook`, `deleteAccount` have no Jest spec. |
| **Feature state** | **V1 feature-complete — now incl. Community light V1** (GO ruled + built Jul 15-16, `55b2d39`; rides build 16 with the $10 floor. Founder-run before/with build 16: rules deploy + community seed). Money rail, calendar, community V2, algorithm audit, ledger, watch, Live Activity all in the uploaded build. Remaining work is hardening + external gates, not features. |

---

## Gates between here and launch (owner-tagged — nothing else blocks)

| # | Gate | Owner | State |
|---|---|---|---|
| 1 | **Savings rail** (was "Dwolla prod approval") | You + rail vendor **+ eng** | 🟡 **De-risked, no longer the critical path — but it is also a CODE gap, not only a vendor one.** Verified 2026-07-31: `BankConnectionService.createDwollaCustomer` has **zero call sites** since the KYC screen was deleted, so `createDwollaFundingSource` returns `dwollaCustomerNotFound` for every user and linking fails on the first attempt. Flipping `config/launch.savingsEnabled` alone would **not** restore savings; whoever activates a rail must also rebuild the customer-creation call path. Detail: [`../docs/APP_OVERVIEW.md`](../docs/APP_OVERVIEW.md) §2. **Dwolla RESPONDED Jul 21 — enterprise-floor terms (~$5k/mo minimum, $100k×3mo statements, reserve) → PRICED OUT at launch stage; revisit at scale.** Launch stays savings-dark; savings flips on when a rail clears. **Activation path now: VERIFIED SELF-TRANSFER** (Decisions #23-#27) — member moves their own money, Tithe verifies via Plaid read-only; no vendor on the critical path. Flow ratified (Option C pure, clock arming, recall attestation); designer brief v2 with Daniel; counsel Q26 pending; Plaid Transactions ON for new links + KYC/POA stripped (#24). **Plaid Transactions APPROVED (founder-confirmed 2026-08-06)** — plus optional Refresh Transactions (on-demand pulls, which collapses verification latency from hours to seconds-to-minutes). Supersedes: submitted Aug 2 (dashboard "Add products" flow, $0.30/connected account/month; use case = Other, description matches the Jul 21 AM framing verbatim — see RAIL-BAKE-OFF.md for the exact text). Awaiting Plaid's review decision; billing starts once approved and rides the self-transfer build per #24, not this submission alone. **Dwolla integration DELETED from the codebase 2026-08-06** (`7c93a00`) — 6 callables, client, dep, env, 855 backend lines; the decision had lived only in planning docs since Jul 21 while the code and the live marketing site still carried it. Sila/Astra now insurance only (treat-as-pass Jul 29); Plaid AM asked for commitment start-date push Jul 21. See [`FUTURE-PATH-SELF-TRANSFER.md`](FUTURE-PATH-SELF-TRANSFER.md) + [`RAIL-BAKE-OFF.md`](RAIL-BAKE-OFF.md). |
| 2 | **Counsel review** | Counsel + you | 🔴 **OVERDUE — 8+ days.** SENT Jul 14 (25 questions incl. Q22 Plaid copy). Answers were expected **~Jul 21–23**; as of Jul 31 none have landed. **This is now the single critical path** — it gates the policy publish (#58/#103), hosted ToS (App Store metadata links to it), gate #4, and gate #5. Escalate today, and consider whether a launch posture exists that does not wait on all 25 answers. Separately: **Q15 is mis-framed** — it asks whether "3-strike subscription termination" is lawful under California auto-renewal law, but the code terminates nothing; it revokes app access until the member re-grants Screen Time permission, fully recoverable, no StoreKit call (task #110). Correct that before paying for analysis of it. Q1/Q2 gate launch posture + the retention-hold flip; answers unlock the policy publish (#58/#103), hosted ToS, and Q23 exit-copy slot. |
| 3 | **Device QA** | You (hardware) | 🟡 **RC pass outstanding, and the gap has widened.** Build 14 was founder-walked Jul 12–13 (paywall+purchase, GCal disconnect/reconnect, migration over real data) and closed gate #6 — but **five subsequent builds plus 18 uncut commits have never been on hardware.** Specifically unexercised on a device: the SwiftData recovery ladder, the shield-restore teardown, the demo-data gating, the fail-closed paywall gate, and the two-day fitness carry-forward. Full DEVICE_TEST_CHECKLIST Phase 8/9 on the RC, ~60 min (#93). Findings: [`QA-FINDINGS-BUILD14.md`](QA-FINDINGS-BUILD14.md). |
| 4 | **KYC-retry dead-loop** | Counsel-gated, then eng | 🟡 Corrected KYC re-submissions silently discarded; needs the drafted Dwolla/counsel answer, then a fix. |
| 5 | **ACH-return posture** | Counsel-gated | 🟡 Returns after "processed" don't reach the member; posture decision before code. |
| 6 | **StoreKit products live in ASC** | You (App Store Connect) + Apple | ✅ **CLOSED Jul 13 — paywall verified on-device.** Root cause was double: no Paid Apps agreement AND no products. Fixed in 48h: agreement accepted Jul 11 (W-9 Active, bank verified), Tithe Membership group + both products created Jul 13 ($79.99/yr + $9.99/mo, Free 2-week intro offers, 175 territories; the per-billing-option Availability setup was the hidden Missing-Metadata blocker). Founder purchased through the sandbox payment sheet on hardware. Still riding: app-side silent-failure fix `f4a2add` (build 15) · attach both subscriptions on the version page at RC (roadmap Week 3). |

---

## Do next (in order)

> Full dated plan through the Aug 1 RC line: [`ROADMAP-AUG-1.md`](ROADMAP-AUG-1.md) ·
> interactive version: the "Tithe — Road to Aug 1" artifact (checkable, shareable).

*Rewritten 2026-07-31. The Aug-1 RC line is TOMORROW; items 1–2 are the only things standing
between here and a submittable package, and neither is engineering.*

1. **ESCALATE COUNSEL — today.** 8+ days past the expected window and now the sole critical
   path (gate #2). Four deliverables sit behind it. Two sub-actions worth taking regardless of
   when they reply: (a) correct Q15's framing before it is billed (task #110); (b) decide
   whether a launch posture exists that ships on the answers you *have* rather than all 25.
2. **Cut RC 2.0 (21) → full device pass** (~60 min hardware, #93). 18 commits and five builds
   of change have never run on a phone; the list of specifically-unexercised paths is in
   gate #3. This is the last engineering-gated step before submission.
3. **ASC package** (You): App Privacy questionnaire · screenshot set · attach both
   subscriptions on the version page · review notes. None blocked by anything.
4. **Ratify (1 line, carried since Week 0):** investments destination descoped to rail
   activation — closes #69/#70 for launch.
5. **Savings rail — treat-as-pass date has passed (Jul 29).** Dwolla priced out (enterprise
   floor); Sila/Astra insurance only. Launch stays savings-dark, zero launch impact.
   **New this week:** the rail is also a code gap, not only a vendor one — see gate #1. When a
   rail is chosen, budget engineering for the customer-creation path, not just integration.
   Ledger: [`RAIL-BAKE-OFF.md`](RAIL-BAKE-OFF.md).

**Not blocking launch, tracked:** the "Exit N of 3" label misdescribes what it counts (#111) ·
Clarity's Patterns card never surfaces a pattern (engine built, no caller) · Community V2 is
built but unreachable · `communityOptIn` has no UI writer, so presence writes are inert.
Full inventory: [`../docs/APP_OVERVIEW.md`](../docs/APP_OVERVIEW.md).

---

## Where everything lives (so this stays the *only* status file)

**Living docs — safe to act on:**
- **This file** — current state + gates + do-next. The only place "where are we" is answered.
- [`COMPREHENSIVE-ROADMAP-CHECKLIST.md`](COMPREHENSIVE-ROADMAP-CHECKLIST.md) — the detailed feature/QA checklist (the "what's in V1" appendix to this file).
- [`DECISIONS-2026-07-07.md`](DECISIONS-2026-07-07.md) — rulings of record (SchemaV4 approval, paywall/rating, push policy).
- [`backend/functions/DEPLOYED.md`](../backend/functions/DEPLOYED.md) — every production deploy, stamped.
- [`ENGINEERING-METHOD.md`](ENGINEERING-METHOD.md) — how we work, incl. multi-session governance.
- `DEVICE_TEST_CHECKLIST.md` / `QA-RUNSHEET-BUILD14.md` — hardware QA.
- `risk/COUNSEL-PACK/` + `DWOLLA-PRODUCTION-CHECKLIST.md` — the legal + cutover gates.

**History — don't act on, kept for provenance:** `archive/` (dated session overviews, superseded handoffs, the retracted DO-NOT-DEPLOY alarm).

**Retired:** the GSD phase tracker (`phases/`, `ROADMAP.md`, `STATE.md`) is reconciled to 100% so `/gsd:progress` stops lying, but it is **no longer the working model** — this file is.

---

## Update discipline (the method)

At the **end of any session that changes launch state** (a build ships, a deploy runs, a gate clears, a decision lands):

1. **Update the four facts + the gates table + the stamp line** at the top of this file. Takes 2 minutes.
2. **Deploys** also get a line in `DEPLOYED.md`; **decisions** get a line in the current `DECISIONS-YYYY-MM-DD.md`; **archives** (dated session write-ups) go in `archive/`, never in `.planning/` root.
3. **One status file, one deploy ledger, one decisions log — never a competing second copy.** If you're tempted to write "FOUNDER-OVERVIEW-\<today\>.md", update *this* file's top instead.

That's the whole method: one dashboard you edit in place, three append-only ledgers beside it, everything else is history.
