# Tithe — STATUS

> **The single source of truth for "where are we."** Read this first; everything else in
> `.planning/` is either detail (checklists, the counsel pack) or dated history (`archive/`).
> This file replaces the old sprawl of per-session overview docs and the stale GSD phase
> tracker. If another doc disagrees with this one about *current state*, this one wins — and
> fix the other doc.

**Last updated:** 2026-09-09 · **Launch target:** no date set (Aug 10 slipped 2026-08-06; **TestFlight embargoed 2026-08-31 until every screen carries the redesign**) · **Branches:** `ui-ux-audit-polish` (mainline, pushed, synced @ `b37ffa7`) and `redesign-2026-09` (the redesign lane, pushed, synced @ `a2cf92b`; `main` untouched since July). Everything local is now also on the private remote or in iCloud (migration backup 2026-09-09).

> **What changed since the 2026-08-29 stamp.** Witness Slice 5 merged (`bec7394`) and the core-loop rebuild merged (`d248fec`), both 2026-08-30. The redesign program began 2026-09-02: all 100 prototype nodes are built and reachable through the Debug router on the redesign lane; integration Part 1 ported the old lanes' non-visual work onto the mainline (habits engine with an inert Schema V5, community rules landed but not deployed, Day-10 engine half, onboarding models); integration Part 2 has wired the cold-start and onboarding sections (19 nodes) behind a Debug-only compile flag. Two money-path changes sit as unapplied proposals awaiting the founder.

---

## Now (the four facts)

| | |
|---|---|
| **Build** | **2.0 (27), archived 2026-08-07, never founder-walked.** No build has been cut since, and none will be until the design embargo lifts (founder, 2026-08-31). Nothing has run on hardware since build 14 (2026-07-12). Everything merged since then, the witness model, the core-loop rebuild, and the redesign, has only ever been exercised on simulators. |
| **Backend** | 🟢 **Deployed 2026-08-23** (Witness Slices 2+3+4), stamped in `backend/functions/DEPLOYED.md`. Since then: the community Firestore rules (`SharedMoment`, K.8/K.9) landed in source 2026-09-07 and are **not deployed**; hosting is deliberately un-deployed. **Still sandbox:** `PLAID_ENV=sandbox`; no production cutover; `witnessLaunchDate` not yet bumped. |
| **Tests** | Mainline: iOS floor **1377**, backend **104**, ship check green (2026-09-07). Redesign lane: iOS floor **1915**, backend 104, ship check green (2026-09-09). Every floor equals its measured total; counts from `xcresulttool` only. |
| **Feature state** | ✅ **The central mechanic exists.** Witness Slices 1–5 are merged: the member moves their own money, Tithe verifies read-only via Plaid Transactions, the obligation lifecycle renders on Home. Core loop rebuilt to the Aug 30 prototype. **What is not done: the redesign.** 100 nodes built, 81 of 99 inside the pixel gate (18 documented residuals); **19 of 100 wired to real state** (cold start 2, onboarding 17), the other 81 still render from fixtures. Sections left to wire, in the design's order: Future/Fitness/Philanthropy branches (9), Convergence (3), Home (11, founder hard stop), Session loop (17, founder hard stop), Obligation (4), Other tabs (9), Worthy Habits (22), Settings (6). Then C6 device QA and C7 flag removal, merge, TestFlight. |

---

## Gates between here and launch (owner-tagged, in critical-path order)

| # | Gate | Owner | State |
|---|---|---|---|
| 1 | **Redesign integration, Part 2** (81 nodes across 8 sections, then C6 and C7) | Eng, with founder hard stops at Home and Session loop | 🔴 **The launch-defining gate.** Spec `redesign/2026-09-07-integration-design.md` (approach C). Done: plan 1 (cold start + onboarding, 18 nodes), plan 1a (app selection as a two-state screen around the real picker), plan 1b (the permissions node completed: state-driven view, real-service bridge, Health only on the Fitness path, inline denial with re-request, derived Done rows; suite 1931), and plan 2 Branches (the nine nodes: amount both paths, fitness goal and target on the founder-ruled bands, the charity picker with the shipped writes, and the four link screens over a seeded bridge; the live link bridge is cut and reviewed on a staged proposal, pending founder conversion; suite 2068). Next: Convergence (3 nodes), then Home (founder hard stop). Reports and rulings live in `redesign/part2-plan1*`, `redesign/part2-plan1a*`, `redesign/part2-plan1b*` and `redesign/part2-plan2-report.md`. The pre-C7 list `redesign/must-fix-before-c7.md` has 3 open items (revoked-member gate variant, a designer draw; the on-device app pick, gate 3; the link flow's live bridge, pending founder conversion). |
| 2 | **Two money-path proposals** | **Founder** | 🟢 **Ruled 2026-09-10.** M2 Day-10 converted with the 2 / 7 / 14 lifecycle, delivery detection and window-from-instant (FD-22); M1 fitness single-unit adopted and cherry-picked (FD-23). Still yours in this gate: Schema V5 enable (`HabitsService.isBindingSchemaLive`), the community rules deploy, and the link bridge v2 conversion (FD-26 witness-model link step, FD-27 savings-only; staged, reviewed, applies to the lane head). Plan 2 Branches is unblocked. |
| 3 | **Device QA** | **Founder (hardware)** | 🔴 **Widest it has ever been.** Nothing on a phone since July 12. Unexercised on hardware: the witness lifecycle end to end, the core-loop rebuild, every redesign screen, the real app-selection pick (tokens cannot be minted on a simulator). Recommended now, not at C6: a walk of the 19 wired nodes with the flag on, on your device. Runbooks: `DEVICE_TEST_CHECKLIST.md`, `QA-RUNSHEET-BUILD27.md`. |
| 4 | **Final photography** | **Founder** | 🟡 Ruled 2026-09-07: "wait for final photography." The redesign renders the drop's stand-in images; the pre-ship checklist requires real photography before any build ships. Naming and delivery instructions were given (prototype source names, one zip). |
| 5 | **Backend production cutover** | Founder-run deploy | 🟡 Plaid sandbox → production; deploy the community rules; bump `witnessLaunchDate` in the stamp; commitment wording (draft pinned verbatim; counsel sees final). Nothing here is engineering-blocked. |
| 6 | **App Store package and legal pages** | Founder | 🟡 27 unchecked items in `PRE-SHIP-CHECKLIST.md`: privacy label, screenshots (needs gate 4), both subscriptions attached, review notes, `takeyourtithe.com/terms` and `/privacy` live with matching effective dates, account-deletion walk on a real account. Counsel follow-ups still open: file the written responses; confirm the policy and ToS text arrived. |
| 7 | **Open founder decisions** | Founder | 🟡 `FOUNDER-OPEN-DECISIONS.md` Open table (FD-1 through FD-13 where still open) plus register §P (does clearing the picker clear the saved selection). None blocks plan 2 except gate 2. |

---

## Do next (in order)

1. **Eng, now:** Convergence next (3 nodes), then Home (founder hard stop). Plan 2 Branches is done (nine nodes; the link flow's live bridge is a staged proposal, pending the founder's conversion, `redesign/must-fix-before-c7.md` item 7).
2. **Eng, then:** Session loop (hard stop), Obligation, Other tabs, Worthy Habits, Settings.
3. **Founder, when convenient:** convert the link-accounts live bridge proposal (`.planning/proposals/2026-09-10-link-accounts-live-bridge.md`); a device walk of the wired nodes with the flag on (gate 3; a real Screen Time denial on the permissions step is on that list, a simulator cannot produce one), and the photography delivery (gate 4). All three can run alongside eng work and neither has to wait for C6.
4. **At C7:** flag removal, merge `redesign-2026-09` into the mainline, backend cutover (gate 5), ASC package (gate 6), then the first TestFlight since build 27.

**Honest estimate, labelled as such:** plan 1 (18 nodes, 5 tasks) took one working day of lanes and plan 1a half a day. The remaining 81 nodes span 8 sections with two founder hard stops; at that cadence the wiring is roughly two to three weeks of lane time, before device QA and C7. The founder-owned gates (2, 3, 4, 6) are what decide whether those weeks are also the calendar.

**Not blocking launch, tracked:** the program-wide ~1pt glyph placement residual in the line box (measure against CoreText before nudging) · `linkConsent` 2.69% over its gate · designer items (WCAG 2.5.3 Calendar/Schedule label, FD-5 ceiling sub has no node, spec-vs-markup divergence list) · four shipped picker sites still construct selections with `includeEntireCategory` false (register §P).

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
