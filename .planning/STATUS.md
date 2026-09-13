# Tithe — STATUS

> **The single source of truth for "where are we."** Read this first; everything else in
> `.planning/` is either detail (checklists, the counsel pack) or dated history (`archive/`).
> This file replaces the old sprawl of per-session overview docs and the stale GSD phase
> tracker. If another doc disagrees with this one about *current state*, this one wins — and
> fix the other doc.

**Last updated:** 2026-09-13 (midday) · **Launch target:** no date set (Aug 10 slipped 2026-08-06; **TestFlight embargoed 2026-08-31 until every screen carries the redesign**) · **Branches:** `ui-ux-audit-polish` (mainline, pushed, synced @ `b37ffa7`) and `redesign-2026-09` (the redesign lane; Part 2 plans 3 and 4 landed 2026-09-12; plan 3 pushed, plan 4 not yet; `main` untouched since July). The lane now lives at `~/Tithe` on the new Mac (cloned from origin 2026-09-12; all three pre-migration branches carried across).

> **What changed since the 2026-09-13 morning stamp.** The developer directory is switched, so the deferred live walks ran (`redesign/part2-live-walks-2026-09-13.md`): the starting-schedule hybrid's accept and start-from-nothing paths are verified on a running app (rows in the store, keys in the app group, the hour on the celebration); the Home → terms → paths → review → active → unlock → pending → money gate → cover 5 loop walked with every CTA reaching its state; soon's View terms, settled's Done and outstanding's Complete transfer reach the shipped surfaces plan 4 named. Four defects found, all on the flagged build, none merged anywhere: **must-fix 17** (after the money gate Home shows idle over an owed record: the trigger is an unawaited Task, plan 5's "awaited" claim was wrong and is corrected, visibly dated, in the plan, report and packet item 10), **18** (in-shell nodes' bottom controls sit under the shipped tab bar, the pending Done unreachable), **19** (the record sliver draws a label over an empty figure), **20** (the Day-7 card says "carried 10 days" for any age). **Plan 6 Obligation is written with its Gap Audit** (`plans/2026-09-13-redesign-obligation.md`, four tasks, Task 0 closes 18, Task 2 closes 20, the FD-6 give routing staged as a proposal); not started. Suite and floor were 2181 at the morning stamp (no code had changed yet). Fix plan 17/19 landed (`3824374`, `d6118cb`): Home now refreshes when the consequence is confirmed (must-fix 17) and the reclaimed record module disappears with no record (must-fix 19); suite 2185, floor 2185, ship check PASS; the final whole-branch review's fixes landed (`65167b4`: the comparison line guarded, the pin hardened, must-fix 21 recorded) and the ship check was re-run green on the final tree (`054f815`); ledger and reports in `redesign/fix-17-19-task-reports/`.
>
> **What changed since the 2026-09-12 evening stamp.** Part 2 plan 5 (Session loop, the second founder hard stop) is wired and waiting on its review packet (`redesign/part2-plan5-review-packet.md`): every session node is a cover's content behind the flag inside the six shipped covers, the money gate a pinned pass-through, ten of twelve redesign screens byte-identical fixture vs seeded through the real cover, the shipped terms builder kept for `sessionSetup` (FD-34). Five more founder decisions registered (FD-34 to FD-38). Suite 2181, floor 2181, ship check PASS. **2026-09-13, later:** the founder ruled the Home packet, aligned with every recommendation (H1, H2 ratified; FD-31 to FD-33 resolved: the nodes stand as drawn, the covers are the surfaces, the in-shell gate is glyph-edge-tolerant, the "T" monogram is final). The Session-loop packet still waits; nothing merges past it.
>
> **What changed since the 2026-09-12 morning stamp.** Part 2 plan 4 (Home, the first founder hard stop) is wired and waiting on the founder's review packet (`redesign/part2-plan4-review-packet.md`): all eleven states behind the flag inside the shipped `HomeView`, nine captured through Gate 4, two masked by shipped covers (FD-33). Three more founder decisions registered (FD-31 to FD-33). Nothing merges past the packet.
>
> **What changed since the 2026-09-09 stamp.** Machine migration done (2026-09-12): the repo, the design drop and the diff tooling run on the new Mac; a 2073-test ship check was green before any new work. Part 2 plan 3 (Convergence) landed the same day: `startingSchedule` and `celebration` are wired live (22 of 100 nodes on real state), `paywall` is wired over a bridge with its live StoreKit conformer staged as a second money-path proposal beside the link bridge. Three founder decisions registered (FD-28 to FD-30).
>
> **What changed since the 2026-08-29 stamp.** Witness Slice 5 merged (`bec7394`) and the core-loop rebuild merged (`d248fec`), both 2026-08-30. The redesign program began 2026-09-02: all 100 prototype nodes are built and reachable through the Debug router on the redesign lane; integration Part 1 ported the old lanes' non-visual work onto the mainline (habits engine with an inert Schema V5, community rules landed but not deployed, Day-10 engine half, onboarding models); integration Part 2 has wired the cold-start and onboarding sections (19 nodes) behind a Debug-only compile flag. Two money-path changes sit as unapplied proposals awaiting the founder.

---

## Now (the four facts)

| | |
|---|---|
| **Build** | **2.0 (27), archived 2026-08-07, never founder-walked.** No build has been cut since, and none will be until the design embargo lifts (founder, 2026-08-31). Nothing has run on hardware since build 14 (2026-07-12). Everything merged since then, the witness model, the core-loop rebuild, and the redesign, has only ever been exercised on simulators. |
| **Backend** | 🟢 **Deployed 2026-08-23** (Witness Slices 2+3+4), stamped in `backend/functions/DEPLOYED.md`. Since then: the community Firestore rules (`SharedMoment`, K.8/K.9) landed in source 2026-09-07 and are **not deployed**; hosting is deliberately un-deployed. **Still sandbox:** `PLAID_ENV=sandbox`; no production cutover; `witnessLaunchDate` not yet bumped. |
| **Tests** | Mainline: iOS floor **1377**, backend **104**, ship check green (2026-09-07). Redesign lane: iOS floor **2185**, backend 104, ship check green (2026-09-13, the script's defaults on an erased `iPhone 17`; plan 4 ledger S8: erase the gate device first on this machine: `iPhone 17`, its own `tithe-shipcheck` DerivedData; pointing the gate at the lane's DerivedData hung its test runner three times, plan 3 ledger S7). Every floor equals its measured total; counts from `xcresulttool` only. |
| **Feature state** | ✅ **The central mechanic exists.** Witness Slices 1–5 are merged: the member moves their own money, Tithe verifies read-only via Plaid Transactions, the obligation lifecycle renders on Home. Core loop rebuilt to the Aug 30 prototype. **What is not done: the redesign.** 100 nodes built, 81 of 99 inside the pixel gate (18 documented residuals); **46 of 100 wired to real state** (cold start 2, onboarding 17, convergence 2 live plus the paywall on a seeded bridge, Home 11 inside the shipped orchestrator with two states masked by shipped covers, Session loop 13 on the six shipped covers with the shipped terms builder standing in for `sessionSetup` and three OS-shield phases as references; the nine branch nodes render live except the four link nodes, seeded until their bridge is converted), the rest still render from fixtures. Sections left to wire, in the design's order: Obligation (4), Other tabs (9), Worthy Habits (22), Settings (6). Then C6 device QA and C7 flag removal, merge, TestFlight. |

---

## Gates between here and launch (owner-tagged, in critical-path order)

| # | Gate | Owner | State |
|---|---|---|---|
| 1 | **Redesign integration, Part 2** (81 nodes across 8 sections, then C6 and C7) | Eng, with founder hard stops at Home and Session loop | 🔴 **The launch-defining gate.** Spec `redesign/2026-09-07-integration-design.md` (approach C). Done: plan 1 (cold start + onboarding, 18 nodes), plan 1a (app selection as a two-state screen around the real picker), plan 1b (the permissions node completed: state-driven view, real-service bridge, Health only on the Fitness path, inline denial with re-request, derived Done rows; suite 1931), plan 2 Branches (the nine nodes: amount both paths, fitness goal and target on the founder-ruled bands, the charity picker with the shipped writes, and the four link screens over a seeded bridge; the live link bridge is cut and reviewed on a staged proposal, pending founder conversion; suite 2068), and **plan 3 Convergence (2026-09-12)**: the starting schedule as OB-1's hybrid (shipped intake handing its draft to the node-grammar reveal, the shipped writes on "Looks right", the celebration hour handed off), the celebration over that hour, and the paywall over a `PaywallBridge` with only the seeded conformer on the lane (the live StoreKit conformer is a staged proposal, `proposals/2026-09-12-paywall-live-bridge`); suite 2124; report `redesign/part2-plan3-report.md`. **Plan 4 Home (2026-09-12, founder hard stop):** wired inside the shipped `HomeView` (ruling H1), eleven states, nine captured live, packet delivered; **ruled by the founder 2026-09-13** (H1, H2 ratified, FD-31 to FD-33 resolved). **Plan 5 Session loop (2026-09-13, the second hard stop):** wired inside the six shipped covers (ruling L1), the money gate a pass-through (L2), the shipped terms builder kept (L3, FD-34), no in-app money terminal (L9, FD-37); 17-node packet delivered, suite 2181; **waiting on the founder** (L2, L3, L7, L9, FD-33 to FD-38, P-1 to P-4). Next after the rulings: Obligation (4 nodes). Reports and rulings live in `redesign/part2-plan1*`, `redesign/part2-plan1a*`, `redesign/part2-plan1b*` and `redesign/part2-plan2-report.md`. The pre-C7 list `redesign/must-fix-before-c7.md` has 10 open items (revoked-member gate variant, a designer draw; the on-device app pick, gate 3; the link flow's live bridge and the paywall's live bridge, both pending founder conversion; the starting-schedule intake in shipped chrome, FD-28; the session terms builder, the shield's hide affordance, the fitness-exit variants, the money terminal and the confirmation node's coverage, FD-34 to FD-38). |
| 2 | **Two money-path proposals** | **Founder** | 🟢 **Ruled 2026-09-10.** M2 Day-10 converted with the 2 / 7 / 14 lifecycle, delivery detection and window-from-instant (FD-22); M1 fitness single-unit adopted and cherry-picked (FD-23). Still yours in this gate: Schema V5 enable (`HabitsService.isBindingSchemaLive`), the community rules deploy, the link bridge v2 conversion (FD-26 witness-model link step, FD-27 savings-only; staged, reviewed, applies to the lane head), and the **paywall live bridge conversion** (2026-09-12, `proposals/2026-09-12-paywall-live-bridge.{md,patch}`, applies clean to the lane head; can travel with the link bridge). Plan 2 Branches is unblocked. |
| 3 | **Device QA** | **Founder (hardware)** | 🔴 **Widest it has ever been.** Nothing on a phone since July 12. Unexercised on hardware: the witness lifecycle end to end, the core-loop rebuild, every redesign screen, the real app-selection pick (tokens cannot be minted on a simulator). Recommended now, not at C6: a walk of the 19 wired nodes with the flag on, on your device. Runbooks: `DEVICE_TEST_CHECKLIST.md`, `QA-RUNSHEET-BUILD27.md`. |
| 4 | **Final photography** | **Founder** | 🟡 Ruled 2026-09-07: "wait for final photography." The redesign renders the drop's stand-in images; the pre-ship checklist requires real photography before any build ships. Naming and delivery instructions were given (prototype source names, one zip). |
| 5 | **Backend production cutover** | Founder-run deploy | 🟡 Plaid sandbox → production; deploy the community rules; bump `witnessLaunchDate` in the stamp; commitment wording (draft pinned verbatim; counsel sees final). Nothing here is engineering-blocked. |
| 6 | **App Store package and legal pages** | Founder | 🟡 27 unchecked items in `PRE-SHIP-CHECKLIST.md`: privacy label, screenshots (needs gate 4), both subscriptions attached, review notes, `takeyourtithe.com/terms` and `/privacy` live with matching effective dates, account-deletion walk on a real account. Counsel follow-ups still open: file the written responses; confirm the policy and ToS text arrived. |
| 7 | **Open founder decisions** | Founder | 🟡 `FOUNDER-OPEN-DECISIONS.md` Open table (FD-1 through FD-13 where still open) plus register §P (does clearing the picker clear the saved selection). None blocks plan 2 except gate 2. |

---

## Do next (in order)

1. **Founder, now:** the Session-loop review packet (`redesign/part2-plan5-review-packet.md`: L2, L3, L7, L9, FD-34 to FD-38, P-1 to P-4, and the new item 10, the refresh race the walk found). The Home packet is ruled (2026-09-13). The live walks are done (`redesign/part2-live-walks-2026-09-13.md`). Also yours: **FD-43** (the record sheet with no record is a full-height panel with only its handle, `redesign/walks-2026-09-13/homeSoon-live-norecord.png`: collapse, hide, or keep).
2. **Eng, next:** the plan 5 fix wave for must-fix 17 (the L9 refresh race) and the plan 4 fix for 19 (the record sliver), each a short plan; then **plan 6 Obligation** (`plans/2026-09-13-redesign-obligation.md`, written, Task 0 fixes must-fix 18 first), then Other tabs, Worthy Habits, Settings. Execution choice for plan 6 (subagent-driven or inline) is the founder's.
3. ~~**Founder, on the new Mac, one command:** `sudo xcode-select -s /Applications/Xcode.app/Contents/Developer`~~ Done before 2026-09-13's session (`xcode-select -p` reads the Xcode path; the simulator tool works).
4. **Founder, when convenient:** rule FD-28 (starting-schedule intake: keep the shipped quiz under the flag, or derive from the audit), FD-29 (restore control on the paywall node), FD-30 (store-unreachable state); convert the paywall live bridge proposal (`.planning/proposals/2026-09-12-paywall-live-bridge.md`) and the link-accounts live bridge proposal (`.planning/proposals/2026-09-10-link-accounts-live-bridge.md`); a device walk of the wired nodes with the flag on (gate 3; a real Screen Time denial on the permissions step is on that list, a simulator cannot produce one), and the photography delivery (gate 4). All three can run alongside eng work and neither has to wait for C6.
5. **At C7:** flag removal, merge `redesign-2026-09` into the mainline, backend cutover (gate 5), ASC package (gate 6), then the first TestFlight since build 27.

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
