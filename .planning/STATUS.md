# Tithe — STATUS

> **The single source of truth for "where are we."** Read this first; everything else in
> `.planning/` is either detail (checklists, the counsel pack) or dated history (`archive/`).
> This file replaces the old sprawl of per-session overview docs and the stale GSD phase
> tracker. If another doc disagrees with this one about *current state*, this one wins — and
> fix the other doc.

**Last updated:** 2026-08-29 (eve) · **Launch target:** ⚠️ **Aug 10 SLIPPED — no new date set** (founder ruling 2026-08-06 after the whole-product audit found 7 P0s; see [`AUDIT-2026-08-06.md`](AUDIT-2026-08-06.md)) · **Branch:** `ui-ux-audit-polish` (**pushed — synced with origin @ `d8d8b31`**; **`main` is 378 behind and untouched — nothing from this branch has ever landed there**). Latest merges (2026-08-29): the two telemetry rekeys — ConsequenceTelemetry (`4905fdf`) and CommunityFeedTelemetry (`d8d8b31`) — moving the last two unprefixed local keys under `tithe.` with one-time migrations, so `AppGroupPurge.everything()`'s prefix sweep (and the purge itself, which now migrates first) actually honors "nothing survives account deletion" (2026-08-13) for them.

> **Reconciliation note, 2026-08-16.** Two competing status docs had accumulated against this
> file's own "never a competing second copy" rule. `STATUS-2026-08-13-launch-gap.md` has been
> folded into the four facts + gates below and moved to `archive/`. `.planning/.continue-here.md`
> is **not** a competitor — it is the per-session agent handoff (task N of M, lane state) and
> remains the correct place for that. The division: **`.continue-here.md` = where the work is
> paused; this file = where the launch is.** When one changes, update the other.

---

## Now (the four facts)

| | |
|---|---|
| **Build** | **2.0 (27) — THE AUDIT BUILD — ARCHIVED Aug 7, awaiting founder walk** (`Tithe-2.0-build27-93fee1e`, in Organizer — RE-CUT after a first simulator pass found 3 defects incl. one regression from the P0-4 fix; the `b0631de` archive is superseded). Carries the whole-product audit remediation: **7 P0s** (watch sessions charging with no shields · charity settlement unreachable · reconcile destroying the fitness earn-back · HealthKit denial treated as a grant · backend deploy drift · Dwolla email-trust vulnerability · dark/light contrast failures) and **~20 P1s** across the session engine, money path, fitness lifecycle, and backend. Dwolla integration REMOVED entirely (founder ruling); backend deployed twice and stamped. 577 iOS / 18 backend tests, 0 failures. Walk: [`QA-RUNSHEET-BUILD27.md`](QA-RUNSHEET-BUILD27.md) (~28 min; Leg A first — it is the one that silently corrupted sessions). Audit: [`AUDIT-2026-08-06.md`](AUDIT-2026-08-06.md). Prior 26: uploaded Aug 6, superseded before it was walked. |
| **Backend** | 🟢 **DEPLOYED 2026-08-06 from HEAD, stamped.** The fail-closed `isSavingsEnabled` inversion (`8a43120`, Jul 24) had **never actually shipped** — the last functions deploy was 2026-07-07, so production ran the FAIL-OPEN version for six weeks. It is live now: an absent `config/launch` doc reads as DISABLED, so no console doc is needed and none can be deleted to silently re-open the rail. The five Dwolla callables were **deleted from production** (the first deploy aborted because they existed server-side but not in source); `functions:list` → 18 functions, zero matching `dwolla`. Second deploy same day shipped the P1 backend batch: the `users/{uid}` rules blocklist (was denying EVERY client profile write once `isInSession` existed), `inviteTokens` locked down (were listable by any authed user), `crypto.randomInt` for tokens, and `deleteAccount` completeness for App Store 5.1.1(v). Ledger: [`backend/functions/DEPLOYED.md`](../backend/functions/DEPLOYED.md). **Still sandbox:** `.env` carries `PLAID_ENV=sandbox` / no production cutover. |
| **Tests** | **1158 passed / 0 failed** (iOS — full suite executed 2026-08-29 eve on the CommunityFeedTelemetry-rekey tree; floor 1147 → 1153 → 1158 across the day's two telemetry rekeys, each bumped in-commit) · backend floor **99** per ship-check (not re-run this session — the rekeys touch no backend code). *Prior reading, 2026-08-17 pm:* **1049 passed / 0 failed** (iOS — gate PASS on the merged tree; floor 1043 → 1049 with the witness-slice-3 merge) · **86 / 86** (backend — 34 → 86, same merge: parity suite, webhook, sync engine, witnessCheck) · Release build green — **CI-VERIFIED: ship-check PASSED on the slice-3 merge (run 32275737270, ~14 min), the first green CI since Aug 13**; the billing wall is closed and the paths-ignore guard keeps docs pushes free. *Prior reading, 2026-08-07:* **577 passed / 0 failed / 4 skipped** (iOS, 581 total — +13 since build 26: watch-start guard ×3, charity settlement ×3, earn-back survival ×4, P1 session-engine ×4, ledger integrity ×2, fitness debt lifecycle ×3, minus 6 KYC-mapping tests deleted with the Dwolla code) · **18 / 18** (backend — down from 65 because 47 tested the Dwolla money rail and were deleted with it; a real reduction in absolute coverage of a now-absent surface, not a regression). Backend coverage remains thin: ~14 callables have no spec. |
| **Feature state** | ⚠️ **Feature-complete EXCEPT the central mechanic.** Calendar, community V2, algorithm audit, ledger, watch, Live Activity, Community light V1 (GO ruled + built Jul 15-16, `55b2d39`, $10 floor) are all built. **The transfer rail is not.** Dwolla was deleted entirely 2026-08-06 (`7c93a00`), leaving no way for money to move; **Ruling H (2026-08-13) replaced it with the witness model** — the member moves their own money between their own accounts, and Tithe verifies afterward read-only via Plaid Transactions. Tithe never initiates, transmits, holds, or instructs. **Slices 1–3 of 5 built and merged** (the rule `6b1f`, consent/enablement `11c9968`, the pipe `eeee177`). Slices 4–5 remain: settlement + attestation fallback (wiring a match to ConsequenceRecord — money-path, founder gates tighten), and surfaces. Spec: [`specs/2026-08-13-witness-design.md`](specs/2026-08-13-witness-design.md). *Corrects the 2026-08-07 reading of this cell, which said "V1 feature-complete… remaining work is hardening, not features" — that predated the Dwolla deletion and was the claim `STATUS-2026-08-13-launch-gap.md` was written to contradict.* |

---

## Gates between here and launch (owner-tagged — nothing else blocks)

| # | Gate | Owner | State |
|---|---|---|---|
| 1 | **Transfer rail — the witness model** (was "Savings rail", was "Dwolla prod approval") | **Eng + you + counsel** | 🔴 **RULED 2026-08-13 (Ruling H) — now a BUILD, not a vendor negotiation. This is the launch-defining gate.** No vendor sits on the critical path any more: the member moves their own money and Tithe witnesses it read-only via Plaid Transactions. **Slice 4 MERGED `9d7aefa` and backend DEPLOYED 2026-08-23 (Slices 2+3+4 live, stamped in `backend/functions/DEPLOYED.md`).** **Slice 5 BUILT on lane `witness-slice-5` (2026-08-24) — surfaces: Home's three parked hero comps wired to the lifecycle (TransferEngineGate deleted per its own comment), plus lapsed/charity/unlinked cards, capability-driven attestation (live check only, Ruling C structural), refusal-by-absence, the honest break-moment line, ledger lifecycle captions, and TITHE_OBLIGATION_STATE debug seeding. All seven cards verified on-simulator. Floors by execution: iOS 1115, backend 99. App-only — NO deploy rides this lane. Awaiting the founder's merge word.** Spec: `specs/2026-08-23-witness-slice-5-surfaces-design.md`. The consequence moment under Ruling H: `ObligationPolicy` (state derived from facts, one 7-day clock, the gate, Ruling C attestation, public-total rule), both session entry points refuse on an outstanding obligation, the break records `.owed` and never initiates, `SettlementService` runs the witness as the savings rail (claim → billed check → apply; free foreground maintenance; lapse/withdraw; no re-bill guard), backend `witnessCheck` gains `refresh` + `capability` + pending→posted reconcile, and `CopyBank.Commitment` replaces the ACH authorization (resolves the 2026-08-20 ACH-authorization-contradicts-Ruling-H finding; consent type now `commitment`). Floors by execution: iOS 1093, backend 99. **FOUNDER GATES before ship:** commitment wording (draft pinned verbatim; counsel sees final; note it says "my savings" for brokerage members), `witnessLaunchDate` bump to the deploy date in the deploy stamp, and `firebase deploy` (Slices 2+3+4 together). Spec: `specs/2026-08-22-witness-slice-4-settlement-design.md`. **Slices 1, 2 AND 3 of 5 merged** (slice-3: `eeee177`, 2026-08-17 pm — the pipe: webhook signal, cursor-driven sync engine, the Node rule under the two-language parity contract, and witnessCheck with 'match and discard' enforced by database enumeration; consent is Plaid's consented_products fact, written back per spec 3.2). Slice 2 (`11c9968`, 2026-08-17): the rule, and now consent — new-link token asks for Transactions at the 30-day floor; re-link consent variant; witnessConsentGranted recorded only from backend report; founder copy of record on Screen9B; privacy manifest declares Other Financial Info. **DEPLOYED 2026-08-23** (founder-authorized; `witnessCheck` live, token consent live, webhook handler live). **Slice 2 is UNBLOCKED as of 2026-08-16** — counsel cleared the full 25-question packet and the Plaid Transactions + Refresh Transactions scope ([`DECISION-2026-08-16-counsel-cleared.md`](DECISION-2026-08-16-counsel-cleared.md)); what remains is founder/eng only: the consent UX and the re-Link path for existing members. Slice 3 needs the webhook handler fixed (it currently ignores every type except ITEM and AUTH, so `SYNC_UPDATES_AVAILABLE` is dropped on the floor). Until Slices 2–5 land, **the product cannot perform the act it is named for.** Spec: [`specs/2026-08-13-witness-design.md`](specs/2026-08-13-witness-design.md) · Plan: [`plans/2026-08-13-witness-slice-1-matching-rule.md`](plans/2026-08-13-witness-slice-1-matching-rule.md). *Historical vendor detail retained below.* 🟡 Prior state: **De-risked, no longer the critical path — but it is also a CODE gap, not only a vendor one.** Verified 2026-07-31: `BankConnectionService.createDwollaCustomer` has **zero call sites** since the KYC screen was deleted, so `createDwollaFundingSource` returns `dwollaCustomerNotFound` for every user and linking fails on the first attempt. Flipping `config/launch.savingsEnabled` alone would **not** restore savings; whoever activates a rail must also rebuild the customer-creation call path. Detail: [`../docs/APP_OVERVIEW.md`](../docs/APP_OVERVIEW.md) §2. **Dwolla RESPONDED Jul 21 — enterprise-floor terms (~$5k/mo minimum, $100k×3mo statements, reserve) → PRICED OUT at launch stage; revisit at scale.** Launch stays savings-dark; savings flips on when a rail clears. **Activation path now: VERIFIED SELF-TRANSFER** (Decisions #23-#27) — member moves their own money, Tithe verifies via Plaid read-only; no vendor on the critical path. Flow ratified (Option C pure, clock arming, recall attestation); designer brief v2 with Daniel; counsel Q26 pending; Plaid Transactions ON for new links + KYC/POA stripped (#24). **Plaid Transactions APPROVED (founder-confirmed 2026-08-06)** — plus optional Refresh Transactions (on-demand pulls, which collapses verification latency from hours to seconds-to-minutes). Supersedes: submitted Aug 2 (dashboard "Add products" flow, $0.30/connected account/month; use case = Other, description matches the Jul 21 AM framing verbatim — see RAIL-BAKE-OFF.md for the exact text). Awaiting Plaid's review decision; billing starts once approved and rides the self-transfer build per #24, not this submission alone. **Dwolla integration DELETED from the codebase 2026-08-06** (`7c93a00`) — 6 callables, client, dep, env, 855 backend lines; the decision had lived only in planning docs since Jul 21 while the code and the live marketing site still carried it. Sila/Astra now insurance only (treat-as-pass Jul 29); Plaid AM asked for commitment start-date push Jul 21. See [`FUTURE-PATH-SELF-TRANSFER.md`](FUTURE-PATH-SELF-TRANSFER.md) + [`RAIL-BAKE-OFF.md`](RAIL-BAKE-OFF.md). |
| 2 | **Counsel review** | Counsel + you | ✅ **CLEARED — founder-reported 2026-08-16.** All 25 questions reviewed; Tithe is cleared for the agreed financial-movement scope using **Plaid Transactions + Refresh Transactions** (the witness model, Ruling H). Record: [`DECISION-2026-08-16-counsel-cleared.md`](DECISION-2026-08-16-counsel-cleared.md), superseding the provisional Aug 7 build-clearance. **Two follow-ups, neither blocking the build:** (a) file counsel's written responses into `risk/COUNSEL-PACK/`; (b) confirm whether the privacy-policy + ToS *text* (Q26c) was delivered — the policy publish (#58/#103) and hosted ToS need the document itself; if it did not arrive with the review, chase the document, not a re-review. *Prior state for provenance:* 🔴 overdue since ~Jul 21; sent Jul 14; was the single critical path. |
| 3 | **Device QA** | You (hardware) | 🟡 **RC pass outstanding, and the gap has widened.** Build 14 was founder-walked Jul 12–13 (paywall+purchase, GCal disconnect/reconnect, migration over real data) and closed gate #6 — but **five subsequent builds plus 18 uncut commits have never been on hardware.** Specifically unexercised on a device: the SwiftData recovery ladder, the shield-restore teardown, the demo-data gating, the fail-closed paywall gate, and the two-day fitness carry-forward. Full DEVICE_TEST_CHECKLIST Phase 8/9 on the RC, ~60 min (#93). Findings: [`QA-FINDINGS-BUILD14.md`](QA-FINDINGS-BUILD14.md). |
| 4 | **KYC-retry dead-loop** | — | ✅ **MOOT 2026-08-16.** The KYC screen and all Dwolla code were deleted 2026-08-06 (`7c93a00`); under Ruling H Tithe collects no KYC. Nothing to fix. |
| 5 | **ACH-return posture** | — | ✅ **MOOT 2026-08-16.** ACH returns only exist when Tithe originates transfers; under Ruling H it never does — the member moves their own money and Tithe witnesses read-only. A pending credit that later reverses is Witness Slice 4's reconciliation case (pending→posted), handled in-model. |
| 6 | **StoreKit products live in ASC** | You (App Store Connect) + Apple | ✅ **CLOSED Jul 13 — paywall verified on-device.** Root cause was double: no Paid Apps agreement AND no products. Fixed in 48h: agreement accepted Jul 11 (W-9 Active, bank verified), Tithe Membership group + both products created Jul 13 ($79.99/yr + $9.99/mo, Free 2-week intro offers, 175 territories; the per-billing-option Availability setup was the hidden Missing-Metadata blocker). Founder purchased through the sandbox payment sheet on hardware. Still riding: app-side silent-failure fix `f4a2add` (build 15) · attach both subscriptions on the version page at RC (roadmap Week 3). |

---

## Do next (in order)

> Full dated plan through the Aug 1 RC line: [`ROADMAP-AUG-1.md`](ROADMAP-AUG-1.md) ·
> interactive version: the "Tithe — Road to Aug 1" artifact (checkable, shareable).

*Re-ordered 2026-08-16. **The Jul-31 framing below no longer holds** — it said "items 1–2 are the
only things standing between here and a submittable package, and neither is engineering." That was
written before Dwolla was deleted (Aug 6) and before Ruling H (Aug 13). There is now a substantial
engineering gate between here and submission: Witness Slices 2–5. The items below remain correct
individually; the claim that engineering was done does not.*

**0. BUILD Witness Slice 2 — consent + Plaid Transactions enablement. LANE OPEN 2026-08-16.**
Spec + TDD plan landed ([`specs/2026-08-16-witness-slice-2-consent-enablement.md`](specs/2026-08-16-witness-slice-2-consent-enablement.md) ·
[`plans/2026-08-16-witness-slice-2-consent-enablement.md`](plans/2026-08-16-witness-slice-2-consent-enablement.md)),
branch `witness-slice-2`. Tasks 1–3 (token, re-link, consent record) startable now; Task 4
HARD-STOPS on two founder inputs (spec §6: existing-member prompt moment + consent-copy signoff).
Then Slice 3 (the sync pipe), then 4–5. This is the launch-defining critical path and nothing
external blocks it. Deploy stays founder-run.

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
- [`.continue-here.md`](.continue-here.md) — **the per-session agent handoff** (lane, task N of M, pause point). Hidden dotfile, so it does not show in a plain `ls`. Not a competitor to this file and not a second status doc: **`.continue-here.md` says where the *work* is paused; this file says where the *launch* is.** Whichever you update, update the other in the same session.
- [`specs/`](specs/) + [`plans/`](plans/) — since Aug 11 the working docs live here, **not** in `phases/`.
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
