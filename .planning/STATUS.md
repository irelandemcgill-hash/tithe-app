# Tithe — STATUS

> **The single source of truth for "where are we."** Read this first; everything else in
> `.planning/` is either detail (checklists, the counsel pack) or dated history (`archive/`).
> This file replaces the old sprawl of per-session overview docs and the stale GSD phase
> tracker. If another doc disagrees with this one about *current state*, this one wins — and
> fix the other doc.

**Last updated:** 2026-07-11 · **Launch target:** Aug 10, 2026 (**30 days**) · **Branch:** `ui-ux-audit-polish` @ `d1858b1` (pushed, origin even)

---

## Now (the four facts)

| | |
|---|---|
| **Build** | **2.0 (14)** uploaded Jul 11 (processing) — carries the a11y batch, privacy labels, telemetry, and the Google Calendar disconnect control. Live to testers: 2.0 (13). |
| **Backend** | Production **matches HEAD** — deployed 2026-07-07 (21 functions + firestore rules). Email-exposure hole closed; all money guards live; kill-switch verified fail-open. Ledger: [`backend/functions/DEPLOYED.md`](../backend/functions/DEPLOYED.md). |
| **Tests** | **475 / 0 / 4** (iOS) · **48 / 48** (backend: money rail + GCal disconnect). |
| **Feature state** | **V1 feature-complete.** Money rail, calendar, community V2, algorithm audit, ledger, watch, Live Activity all in the uploaded build. Remaining work is hardening + external gates, not features. |

---

## Gates between here and launch (owner-tagged — nothing else blocks)

| # | Gate | Owner | State |
|---|---|---|---|
| 1 | **Savings rail** (was "Dwolla prod approval") | You + rail vendor | 🟡 **De-risked, no longer the critical path.** Dwolla acquired by NMI (May 2026) → onboarding disrupted, sales unreachable. **Decision: launch savings-dark; savings flips on when a rail clears.** Dwolla stays long-term primary; live backup qualification active via Plaid-partner list. See [`RAIL-BAKE-OFF.md`](RAIL-BAKE-OFF.md) + Decision #9. |
| 2 | **Counsel review** | Counsel + you | 🟡 Pack audited clean, send **Jul 13**. Q1/Q2 answers gate launch posture + the retention-hold flip. |
| 3 | **Device QA on build 12** | You (hardware) | 🟡 The seven-session union has never run on a physical phone. Runsheet: [`QA-RUNSHEET-BUILD12.md`](QA-RUNSHEET-BUILD12.md). |
| 4 | **KYC-retry dead-loop** | Counsel-gated, then eng | 🟡 Corrected KYC re-submissions silently discarded; needs the drafted Dwolla/counsel answer, then a fix. |
| 5 | **ACH-return posture** | Counsel-gated | 🟡 Returns after "processed" don't reach the member; posture decision before code. |

---

## Do next (in order)

1. **When Apple's "ready to test" email lands** → update TestFlight over your existing install (that upgrade *is* the final real-data SchemaV4 migration test) → walk [`QA-RUNSHEET-BUILD12.md`](QA-RUNSHEET-BUILD12.md) (~30 min).
2. **Jul 13** — send the counsel pack (fill name/phone in `risk/COUNSEL-PACK/COVER-EMAIL.md`; consider committing the rendered PDF per `UNTRACKED-TRIAGE-2026-07-07.md`).
3. **Keep watching** the Dwolla escalation; take the Moov call if it lands (written me-to-me confirmation is the gate).
4. **Next build** carries the consequence telemetry that shipped after build 12 was cut — ship one more TestFlight build before launch so the cohort has day-one data.

---

## Where everything lives (so this stays the *only* status file)

**Living docs — safe to act on:**
- **This file** — current state + gates + do-next. The only place "where are we" is answered.
- [`COMPREHENSIVE-ROADMAP-CHECKLIST.md`](COMPREHENSIVE-ROADMAP-CHECKLIST.md) — the detailed feature/QA checklist (the "what's in V1" appendix to this file).
- [`DECISIONS-2026-07-07.md`](DECISIONS-2026-07-07.md) — rulings of record (SchemaV4 approval, paywall/rating, push policy).
- [`backend/functions/DEPLOYED.md`](../backend/functions/DEPLOYED.md) — every production deploy, stamped.
- [`ENGINEERING-METHOD.md`](ENGINEERING-METHOD.md) — how we work, incl. multi-session governance.
- `DEVICE_TEST_CHECKLIST.md` / `QA-RUNSHEET-BUILD12.md` — hardware QA.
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
