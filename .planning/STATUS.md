# Tithe — STATUS

> **The single source of truth for "where are we."** Read this first; everything else in
> `.planning/` is either detail (checklists, the counsel pack) or dated history (`archive/`).
> This file replaces the old sprawl of per-session overview docs and the stale GSD phase
> tracker. If another doc disagrees with this one about *current state*, this one wins — and
> fix the other doc.

**Last updated:** 2026-07-24 · **Launch target:** Aug 10, 2026 (**19 days**) · **Branch:** `ui-ux-audit-polish` (**pushed — synced with origin @ 57c8330**)

---

## Now (the four facts)

| | |
|---|---|
| **Build** | **2.0 (20)** UPLOADED Jul 24 (processing) — presence line + bare completion (Decisions #28/#29), cut for the YC external-TestFlight track. **2.0 (19)** UPLOADED Jul 21 — the Phase-2 board-alignment pass (`55cd681`, Decision #21): 5-tab IA, Schedule calendar suite outline, Clarity home, espresso statements, Profile completions, TestFlight timer toggle. **2.0 (18)** archived same day, not uploaded — skye/espresso ground ruling (#20), Screen Time gate fix (`39497cf`), brand package. **2.0 (17)** UPLOADED Jul 19 (processing) — brand typography end-to-end (Neue Haas + Futura, widgets fixed, registration test) + zero-raw-value sweep (131 value-identical swaps) for the Tue Jul 21 CMO/GTM demo. **2.0 (16)** uploaded Jul 16 — community editorial feed (Decisions #17/#19) + $10 floor (#16) + the 7-lens diligence sweep batch (`ed7bba7`: P0 CTA disable, both-way clamps, privacy-manifest 1C8F.1, subscription test seam, +13 findings). Prior: 15 (Jul 15, QA-findings), 14 founder-walked on hardware. |
| **Backend** | Production **matches HEAD** — functions deployed 2026-07-24 (presence rollup + lastSessionAt stamping live; prior full deploy 2026-07-07); **rules redeployed + `communityPosts` seeded 2026-07-16** (8 pieces live, founder-run). Money guards live; kill-switch fail-open. Ledger: [`backend/functions/DEPLOYED.md`](../backend/functions/DEPLOYED.md). |
| **Tests** | **511 passed / 0 failed / 4 skipped** (iOS, 515 total; incl. community editorial + fitness-policy + sim-grant suites) · **48 / 48** (backend: money rail + GCal disconnect). |
| **Feature state** | **V1 feature-complete — now incl. Community light V1** (GO ruled + built Jul 15-16, `55b2d39`; rides build 16 with the $10 floor. Founder-run before/with build 16: rules deploy + community seed). Money rail, calendar, community V2, algorithm audit, ledger, watch, Live Activity all in the uploaded build. Remaining work is hardening + external gates, not features. |

---

## Gates between here and launch (owner-tagged — nothing else blocks)

| # | Gate | Owner | State |
|---|---|---|---|
| 1 | **Savings rail** (was "Dwolla prod approval") | You + rail vendor | 🟡 **De-risked, no longer the critical path.** **Dwolla RESPONDED Jul 21 — enterprise-floor terms (~$5k/mo minimum, $100k×3mo statements, reserve) → PRICED OUT at launch stage; revisit at scale.** Launch stays savings-dark; savings flips on when a rail clears. **Activation path now: VERIFIED SELF-TRANSFER** (Decisions #23-#27) — member moves their own money, Tithe verifies via Plaid read-only; no vendor on the critical path. Flow ratified (Option C pure, clock arming, recall attestation); designer brief v2 with Daniel; counsel Q26 pending; Plaid Transactions ON for new links + KYC/POA stripped (#24). Sila/Astra now insurance only (treat-as-pass Jul 29); Plaid AM asked for commitment start-date push Jul 21. See [`FUTURE-PATH-SELF-TRANSFER.md`](FUTURE-PATH-SELF-TRANSFER.md) + [`RAIL-BAKE-OFF.md`](RAIL-BAKE-OFF.md). |
| 2 | **Counsel review** | Counsel + you | 🟡 **SENT Jul 14** (25 questions incl. Q22 Plaid copy; pack refreshed same-day to shipped/verified GCal state). Answers expected **~Jul 21–23** — the only external clock inside the Aug-1 plan; escalate politely Jul 21 if quiet. Q1/Q2 gate launch posture + the retention-hold flip; answers unlock the policy publish (#58/#103), hosted ToS, and Q23 exit-copy slot. |
| 3 | **Device QA** | You (hardware) | 🟢 **Substantially closed** — build 14 founder-walked Jul 12–13 (paywall+purchase, GCal disconnect/reconnect, migration over real data); it caught and closed gate #6. Remaining hardware passes ride the RC (full DEVICE_TEST_CHECKLIST Phase 8/9, Jul 29–30). Findings: [`QA-FINDINGS-BUILD14.md`](QA-FINDINGS-BUILD14.md). |
| 4 | **KYC-retry dead-loop** | Counsel-gated, then eng | 🟡 Corrected KYC re-submissions silently discarded; needs the drafted Dwolla/counsel answer, then a fix. |
| 5 | **ACH-return posture** | Counsel-gated | 🟡 Returns after "processed" don't reach the member; posture decision before code. |
| 6 | **StoreKit products live in ASC** | You (App Store Connect) + Apple | ✅ **CLOSED Jul 13 — paywall verified on-device.** Root cause was double: no Paid Apps agreement AND no products. Fixed in 48h: agreement accepted Jul 11 (W-9 Active, bank verified), Tithe Membership group + both products created Jul 13 ($79.99/yr + $9.99/mo, Free 2-week intro offers, 175 territories; the per-billing-option Availability setup was the hidden Missing-Metadata blocker). Founder purchased through the sandbox payment sheet on hardware. Still riding: app-side silent-failure fix `f4a2add` (build 15) · attach both subscriptions on the version page at RC (roadmap Week 3). |

---

## Do next (in order)

> Full dated plan through the Aug 1 RC line: [`ROADMAP-AUG-1.md`](ROADMAP-AUG-1.md) ·
> interactive version: the "Tithe — Road to Aug 1" artifact (checkable, shareable).

1. ~~Counsel pack~~ **SENT Jul 14** — answer clock running (~Jul 21–23); escalate politely Jul 21 if quiet.
2. **Finish any remaining build-14 QA legs** — [`QA-RUNSHEET-BUILD14.md`](QA-RUNSHEET-BUILD14.md) (paywall ✅, GCal disconnect/reconnect ✅, migration ✅); findings land in [`QA-FINDINGS-BUILD14.md`](QA-FINDINGS-BUILD14.md).
3. **Ratify (1 line, overdue from Week 0):** investments destination descoped to rail activation — closes #69/#70 for launch.
4. ~~Community go/no-go~~ **GO ruled + BUILT Jul 15-16** (`55b2d39`, Decisions #17/#18) — rides build 16. Founder-run with build 16: `firebase deploy --only firestore:rules` + `node ../scripts/seed-community.js`.
5. **Savings rail — funnel widened Jul 15, four clocks running:** ① Dwolla support ticket (filed Jul 14), ② NMI biweekly nudge (next Jul 27), ③ **Sila qualifying questions fired Jul 15** (me-to-me + GBank-not-Evolve + minimums, in writing; Evolve stays disqualifying), ④ **Astra qualifying question fired Jul 15** (un-deferred; their original product = self-transfers, our exact shape). Vendor nudges Jul 22, treat-as-pass Jul 29. Even a written YES ≠ savings by Aug 10 (no compressed money-path testing) — it means savings live *in August*. Savings-dark unchanged; zero launch impact. Ledger: [`RAIL-BAKE-OFF.md`](RAIL-BAKE-OFF.md). |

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
