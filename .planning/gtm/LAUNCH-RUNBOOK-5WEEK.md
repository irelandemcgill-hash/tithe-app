# Launch Runbook — 5 Weeks to Arrival (Jul 7 → Aug 10, 2026)

*Written 2026-07-06 (Mon). Track D3 deliverable. Reads with:
`COMPREHENSIVE-ROADMAP-CHECKLIST.md` (source of truth, task #s cited below),
`LAUNCH-ROADMAP.md` (external-gates model), `DWOLLA-PRODUCTION-CHECKLIST.md`,
`NORTH-STAR-SYNTHESIS.md` §4, `DEVICE_TEST_CHECKLIST.md`, `COUNSEL-HANDOFF.md`.*

**Facts this runbook is built on (as of Jul 6):** build 9 is archived to TestFlight
(Live Activity + Dynamic Island + Ledger widget). Dwolla production approval (Gate 1,
#92) is stuck — it can land any day or slip past launch; every week below branches on
it. Counsel docs return ~Jul 13. Daniel (Bright Studios) is mid-redesign of
Clarity/Profile; handoff expected late July. Google OAuth verification (Gate 3, #60)
is blocked on privacy-policy publication. Ireland personally runs App Store Connect,
TestFlight uploads, and real-money smoke tests.

**Owner tags:** `[Ireland]` `[eng]` `[Daniel]` `[CMO-copy]` `[external-wait]`.
**GATE** marks an item that blocks something downstream. **DECISION** marks a call
only Ireland can make — the runbook surfaces these; it never makes them.

---

## 1. The math, worked backward from Aug 10

Aug 10 is a **Monday**. Manual release. Everything below is derived from that.

| Date | What must be true | Why |
|---|---|---|
| **Mon Aug 10** | Press "Release This Version" in ASC, AM | Arrival day |
| **Fri Aug 7 EOD** | Status = **Pending Developer Release** | Weekend = zero review slack |
| **Thu Aug 6** | Last realistic *re*-review start (2nd cycle) | Re-review 1–3 days |
| **Mon Aug 3** | **Hard deadline, first submission** — survives only a clean single pass | Review 1–5 days, no rejection buffer left |
| **Thu Jul 30** | **Target submission** | Leaves one full rejection cycle: verdict ~Aug 1–4, fix Aug 4–5, resubmit, verdict by Aug 7 |
| **Wed Jul 29** | Build archived + uploaded; **screenshots + metadata frozen** in ASC | Submission needs them attached |
| **Tue Jul 28 EOD** | **Code freeze** — submission-build content locked (scope-ladder rung final, §4) | One clean device pass before archive |
| **Fri Jul 24** | **Listing copy freeze** (#49) | Copy isn't build-dependent; freeze it first |

Review-time assumptions, stated: typical Apple review is 24–48h, but this app stacks
**financial + real-money + KYC + Family Controls** scrutiny (LAUNCH-ROADMAP risk 4;
counsel Q5 on Guideline 3.2.1(viii)) — budget **3–5 days** per verdict and expect at
least one reviewer question. One rejection cycle ≈ 4–5 days end to end.

**Load-bearing fact:** the Dwolla production cutover is **backend-only** (Plaid prod
secret + Dwolla prod keys + env→production + redeploy — the app binary is
rail-agnostic). **Gate 1 gates *real-money live*, not App Store submission.** The
freeze→submit→approve chain above proceeds regardless of Dwolla; the Jul 25 branch
(§2) is about what arrival *offers*, not whether the binary ships.

---

## 2. External-gate swimlanes

### Gate 1 — Dwolla production approval (#92) `[external-wait]`

**State:** applied ~Jun 3; pending; no ETA. Sandbox verified e2e (`e2e-money-path.js`).

**Weekly cadence:** Ireland checks dashboard.dwolla.com + nudges the Dwolla contact
**every Monday** (Jul 7*, 13, 20, 27, Aug 3). From Jul 20, escalate: name the Aug 10
date, ask for an explicit ETA. (*Jul 7 is Tuesday this week — runbook starts mid-week.)

**On approval (any day) — trigger-actions, in order:**
1. `[eng]` Production cutover checklist: Plaid prod secret + Dwolla prod keys +
   env→production + redeploy + re-run `e2e-money-path.js` against production at $1.
   Same-day. GATE→ 2.
2. `[Ireland]` Founder **$1 real-money smoke test** on his own device/account. GATE→ 3.
3. `[eng]` Verify `firebase functions:log` shows **zero `mock` fallbacks**
   (LAUNCH-ROADMAP "definition of arrived"). Then declare **real money live**.
4. Do **not** rush steps 1–3 (locked founder decision) — budget 2–3 calendar days
   from keys-issued to real-money-live.

**Slip branches:**
- **Not approved by Sat Jul 25 → DECISION point (Ireland only, do not decide for him):**
  (a) arrive Aug 10 with **charity + fitness only**, savings/`.future` dark behind the
  kill-switch (§ Week-1 Tue item 4); (b) **slip arrival**; (c) submit as planned and
  flip savings live whenever approval lands post-launch (only valid if the
  kill-switch shipped). Eng delivers a one-page options memo by Fri Jul 24 EOD.
  ⚠️ The memo must first **confirm the charity rail is fully Every.org with no Dwolla
  dependency** — the Jul 1 checklist (§2 money-paths row) says Every.org, but the
  Jun 3 Dwolla checklist and counsel packet describe charity as user→charity *on
  Dwolla rails*. If charity still rides Dwolla, branch (a) is actually
  **fitness-only** and the memo must say so in the first line.
- **Approved Jul 26–Aug 5:** run trigger-actions immediately; no build impact
  (backend-only); smoke test slots into Week 4/5 as shown below.
- **Approved Aug 6–9:** rushed — DECISION: flip real money live at arrival vs. days
  after. Surface, don't decide.
- **Not approved by Aug 10:** launch posture = whatever was picked Jul 25.

### Gate 2 — Apple Family Controls distribution (#46) `[external-wait → watch]`

**State:** **approved.** This lane is verification + review-defense, not waiting.

**Trigger-actions:**
- Before **each** TestFlight upload (builds 10, 11): re-verify the FC distribution
  entitlement still covers the app ID and nothing in the new targets (TitheWidgets
  landed in build 9) regressed signing. `[eng]` 5-minute check, not a project.
- At submission: attach reviewer notes covering FC purpose, Guideline 4.10 framing
  (subscription pays for the whole service, not Screen Time API access), and the
  3.2.1(viii) posture per counsel Q5. `[CMO-copy]` drafts, `[Ireland]` files.

**Slip branch:** App Review rejects on FC/financial-entity grounds (3.2.1(viii)) →
**DECISION + counsel call same day.** Fix/resubmit if addressable by notes/copy;
if it's an entity-level objection, arrival slips — scope does not change
(LAUNCH-ROADMAP decision gate). This is the nightmare card; the mitigation is having
counsel's Q5 answer in hand from Jul 13 week and the notes pre-filed.

### Gate 3 — Google OAuth verification (#60) `[external-wait]`

**State:** blocked on prerequisites, not on Google. Chain: counsel signs Calendar
privacy clause + Limited Use disclosure (#61, counsel Q9) → privacy policy
**published** on the live site (#58, L7) → Ireland submits verification in the Google
Cloud console → external review, days–weeks. Scope already reduced to **read-only**
Calendar (sensitive, not restricted tier) per roadmap §1.

**Trigger-actions:**
- On counsel sign-off (~Jul 14): publish privacy policy + homepage within 24h
  (Wed Jul 15 target). GATE→ submission.
- On publication: submit OAuth verification **next business day** (Thu Jul 16).
  Every day of delay here comes straight out of Google's review runway.
- On verification granted: `[eng]` confirm the consent screen shows verified state;
  close #61 evidence trail.

**Slip branches:**
- **Counsel slips past Fri Jul 17** → publication slips → the verification clock
  can't beat Jul 31; the testing-mode branch below becomes near-certain. Flag to
  Ireland the day it happens, not at the checkpoint.
- **Not verified by Fri Jul 31 → DECISION point (Ireland only):** the locked call is
  "Calendar is a launch must-have on the verified path — slip rather than cut, unless
  the founder reverses" (LAUNCH-ROADMAP decision gates). His options: (a) reverse and
  ship Calendar in Google **testing mode** for the ≤100 founding cohort (unverified
  cap = 100 users — matches cohort size), verify in parallel; (b) hide Calendar at
  launch, enable on verification; (c) slip arrival. Surface all three, do not decide.

### Feeder lane — Counsel (drives Gates 2 and 3 + L7)

Not a named gate, but two gates and four checklist items hang off it: #58 (privacy
L7), #61 (Calendar clause), #70 (investment copy), #99 (Plaid copy sign-off), plus
counsel Q1 (**state money-transmitter licensing — this one gates public launch by
itself**) and Q5 (3.2.1(viii)). Docs return ~Mon Jul 13; call Tue Jul 14. If Q1 comes
back with any registration requirement, everything above is subordinate to it —
escalate same-day.

---

## 3. Week-by-week, day-by-day

### Week 1 — Tue Jul 7 → Sun Jul 12 (partial week) · "Clear the decks"

**Tue Jul 7**
1. `[eng]` Commit + push everything to origin: the 6 local Track-B commits (P0
   backup item) + the North-Star staged batches (platform target / instrumentation /
   docs — synthesis §4 decision 3, pending Ireland's word). **GATE** — protects all
   downstream work; currently local-only.
2. `[Ireland]` Dwolla check + nudge #1 (dashboard + email; log ticket state, start
   the weekly log).
3. `[Ireland]` On-device pass of build 9: Live Activity, Dynamic Island, Lock-Screen
   Ledger widget — the visual sign-off North-Star §4 asked for; loop Daniel in async.
4. `[eng]` Assess: can `.future`/savings availability be gated **server-side with no
   binary change** (kill-switch)? Feasibility answer by Thu. **GATE** → makes the
   Jul 25 Dwolla branch a config decision instead of a build decision.

**Wed Jul 8**
1. `[eng]` Finish Starting Schedule Phase 1 remaining scope (#50) — it's launch
   scope and the last planned feature work.
2. `[CMO-copy]` Finalize Starting Schedule intake copy (#75) — feeds #50's screens;
   must precede freeze.
3. `[Ireland]` Send Daniel the two open §1 items: progress-indicator dot-vs-line
   final confirm, and deliver the **abstract Tithe symbol asset** (P2 — blocks his
   Shield redesign).

**Thu Jul 9**
1. `[eng]` Investments destination end-to-end verify + graceful-failure pass (#69).
   **GATE** → #70 copy-compliance close next week.
2. `[eng]` Build the savings kill-switch if Tuesday's assessment said feasible;
   otherwise escalate in writing: "Jul 25 branch will require a binary decision
   before the Jul 28 freeze."
3. `[CMO-copy]` Settlement-grammar audit of fired-consequence + ledger copy
   (North-Star NOW-item 2, event-attribution grammar) — rewrites ready to bundle
   into counsel week.

**Fri Jul 10**
1. `[Ireland]` Device QA session 1: `DEVICE_TEST_CHECKLIST.md` **Phase 8** — all 3
   consequence paths on real hardware (#93). **GATE** → RC build 10.
2. `[eng]` Same-day triage + fixes on Phase 8 findings.
3. `[Daniel]` Weekly async check-in #1: Clarity/Profile progress; pin "late July"
   handoff to a real date. **GATE** → scope-ladder calibration (§4).
4. `[Ireland]` Confirm counsel call booked for Tue Jul 14; send agenda: Q1 licensing,
   Q5 3.2.1(viii), Q6 privacy, Q9 Calendar/Limited-Use, Q10 investment written
   confirmation, #99 Plaid copy.

**Sat Jul 11**
1. `[eng]` Buffer: Phase-8 fix backlog only. No new surfaces.

**Sun Jul 12**
1. `[Ireland]` 30 min: verify counsel has the **COUNSEL-PACK** (`.planning/risk/COUNSEL-PACK/`
   — `00-INDEX`, `01-PRIVACY-POLICY-DRAFT`, `02-COMPLIANCE-MATRIX`, `04-COUNSEL-QUESTIONS`)
   plus `TOS-INVESTMENT-DRAFT-CLAUSES.md` and `INVESTMENT-COPY-REWRITES.md`, ahead of Monday.
   Do NOT send the older `COUNSEL-HANDOFF.md` / `PRIVACY-POLICY-DRAFT-CLAUSES.md` — both are
   superseded by the pack and carry a stale "plus charity sends" framing of Q1 (charity rides
   Every.org, not Dwolla — see `.planning/risk/CHARITY-RAIL-PRE-DECISION-MEMO.md`).

### Week 2 — Mon Jul 13 → Sun Jul 19 · "Counsel week — the unblock chain"

*This week is one dependency chain: counsel → publish → OAuth submission. Every day
of slip here is a day off Google's review runway.*

**Mon Jul 13**
1. `[external-wait]` Counsel documents due back (~today). **GATE** → #58, #61, #70,
   #99, and Gate 3's clock.
2. `[Ireland]` Dwolla nudge #2.
3. `[Ireland]` Device QA session 2: Phase 9 — Starting Schedule on hardware (#93).
4. `[eng]` Same-day fixes on Phase 9 findings.

**Tue Jul 14**
1. `[Ireland]` **Counsel call.** Walk Q1 (licensing — this alone can gate launch),
   Q5, Q6, Q9, Q10, #99. Get written sign-offs or a dated list of what's still open.
   **GATE.**
2. `[CMO-copy]` Fold counsel edits same-day into final privacy-policy + ToS text
   (#58 L7, #61 Calendar clause, TOS investment clauses, #70 rewrites).

**Wed Jul 15**
1. `[Ireland]` + `[Daniel]` Publish website homepage + privacy policy, **quiet**
   (no announcement) — including the Calendar + Limited Use clause. **GATE** →
   Gate 3 submission; also gives Dwolla the compliance URLs their file expects.
2. `[eng]` Deploy privacy/ToS updates to `backend/public`; verify live URLs resolve.

**Thu Jul 16**
1. `[Ireland]` **Submit Google OAuth verification** in the Cloud console (#60),
   read-only Calendar scope. Starts the Gate-3 external clock. **GATE.**
2. `[eng]` Land the counsel-confirmed investment copy rewrites in-app; close #70.

**Fri Jul 17**
1. `[Daniel]` Check-in #2 + mid-engagement Figma review (roadmap §6 gate). Handoff
   date pressure-test: **if handoff will land after Jul 22, ladder rungs 0–1 die
   today** (§4) — say so out loud, plan rung 2/3.
2. `[eng]` Full regression suite + device spot-check of the week's fixes.
3. `[Ireland]` *Conditional:* if counsel Q1 flagged any licensing/registration need —
   same-day follow-up call; this outranks everything else in the runbook.

**Sat Jul 18**
1. `[eng]` Buffer: QA backlog only.

**Sun Jul 19**
1. `[Ireland]` Confirm the OAuth submission shows "in review" in the console; log
   any Google follow-up questions for Monday.

### Week 3 — Mon Jul 20 → Sun Jul 26 · "Harden, freeze copy, Dwolla decision"

**Mon Jul 20**
1. `[Ireland]` Dwolla nudge #3 — **escalation version**: name Aug 10, request ETA.
2. `[eng]` Clean re-run of Phase 8 money-path QA post-fixes. **GATE** → RC build.
3. `[CMO-copy]` App Store listing copy final draft (#49) to Ireland.

**Tue Jul 21**
1. `[eng]` Assemble **RC build 10**: Starting Schedule P1 + all QA fixes +
   settlement-grammar copy. Re-verify FC entitlement (Gate-2 lane).
2. `[Ireland]` Upload build 10 to TestFlight (#94's successor); device smoke.
3. `[CMO-copy]` Draft App Review notes: FC purpose, money model (me-to-me ACH /
   Every.org / HealthKit — no funds held), KYC rationale, demo path, 4.10 framing.
   **GATE** → submission package.

**Wed Jul 22**
1. **DECISION (ladder checkpoint):** Daniel handoff in hand today? If not, rungs 0–1
   are off for the launch build — `[Ireland]` acknowledges, `[eng]` plans rung 2/3.
2. `[eng]` Prep integration scaffolding for whichever rung is alive (wiring list,
   QA plan; engines #85/#86/#96 are already staged and tested).

**Thu Jul 23**
1. `[eng]` Seed the App-Review demo account: sandbox user, linked sandbox bank,
   sample sessions, reviewer-safe state (financial apps get exercised).
2. `[Ireland]` Approve listing copy (#49) — freezes tomorrow.

**Fri Jul 24**
1. **FREEZE: listing copy** (#49). `[Ireland]` + `[CMO-copy]`
2. `[Daniel]` Check-in #3: handoff status. If delivering ≤ Jul 27, book him on-call
   for Mon–Tue integration days.
3. `[Ireland]` Dwolla status check — tees up tomorrow's branch decision.
4. `[eng]` Deliver the Dwolla-branch options memo (per §2 Gate 1 — including the
   Every.org-vs-Dwolla charity-rail confirmation).

**Sat Jul 25**
1. **DECISION — Gate 1 branch (`[Ireland]` only).** Dwolla not approved by today →
   pick: (a) arrive charity+fitness only, savings dark behind the kill-switch;
   (b) slip arrival; (c) submit as planned, flip savings on post-launch approval.
   Nothing proceeds on this axis without his call. If Dwolla *did* approve this
   week: skip — run the §2 trigger-actions instead.

**Sun Jul 26**
1. `[eng]` Quiet prep for Monday's integration sprint per rung + branch outcome.

### Week 4 — Mon Jul 27 → Sun Aug 2 · "Integrate, freeze, SUBMIT"

**Mon Jul 27**
1. `[eng]` Integration sprint day 1 (rung-dependent, §4): wire Daniel's screens to
   the staged engines (#85 Goals, #86 Patterns, #96 shield-attempt ledger; 5-tab
   root #89 flips only on rung ≤ 2; Profile is **reskin-never-rewrite** — the 950-line
   SettingsView money logic stays intact per #90's standing rule).
2. `[Daniel]` On-call: integration questions + design QA of wired screens.
3. `[Ireland]` Dwolla nudge #4.

**Tue Jul 28**
1. `[eng]` Integration day 2 → **CODE FREEZE EOD.** Submission-build content locked.
   **GATE** → everything downstream.
2. **DECISION (`[Ireland]`):** final rung sign-off — this is the "what ships Aug 10"
   call.
3. `[Daniel]` Produce screenshot source frames **from the shipping build's design**
   (design team owns visuals per LAUNCH-ROADMAP track C). **GATE** → ASC upload.

**Wed Jul 29**
1. `[eng]` Archive **submission build 11**; full regression + one clean device pass.
   FC entitlement re-check.
2. `[Ireland]` Upload build 11; enter screenshots, listing copy, review notes, demo
   credentials in ASC. **FREEZE: screenshots + metadata.**

**Thu Jul 30**
1. `[Ireland]` **SUBMIT for App Review.** Manual-release selected. **GATE** → Aug 10.
   Expected first verdict Aug 1–4.
2. `[eng]` Review-response readiness: one-page answers pre-written for the likely
   flags (FC purpose, 3.2.1(viii) entity question, 4.10 monetization, KYC data use).

**Fri Jul 31**
1. **DECISION — Gate 3 checkpoint (`[Ireland]`):** OAuth not verified by today →
   choose per §2: testing-mode ≤100 cohort / hide Calendar at launch / slip. The
   locked call is slip-not-cut unless he reverses — his reversal to make.
2. `[Daniel]` Check-in #4: if rung 2/3 shipped, plan the v1.1 redesign fast-follow
   runway (target ~2 weeks post-arrival).
3. `[external-wait]` App Review in progress — `[Ireland]` watches ASC notifications,
   responds same-day.

**Sat Aug 1**
1. `[Ireland]` ASC check AM/PM; same-day reply to any reviewer message.
2. `[eng]` On-call for review flags only.

**Sun Aug 2**
1. `[external-wait]` Review window. `[Ireland]` ASC check AM/PM.

### Week 5 — Mon Aug 3 → Sun Aug 9 · "Review, cutover, arrival prep"

**Mon Aug 3**
1. `[Ireland]` **HARD DEADLINE:** if any slip means we haven't submitted yet —
   submit **today**. Last date that reaches Aug 10 on a clean single pass.
2. `[eng]` If rejected over the weekend: same-day fix plan, resubmit within 48h.
   **GATE.**
3. `[Ireland]` Dwolla nudge #5 — final pre-launch escalation.

**Tue Aug 4**
1. `[external-wait]` First verdict on the Jul 30 submission expected by now — chase
   via ASC contact if silent.
2. `[CMO-copy]` Essay 1 final; founding-member outreach list staged (the arrival bar
   is app + website + essay 1).

**Wed Aug 5**
1. **Dwolla calm-cutover drop-dead:** if approved by today, `[eng]` runs the full §2
   cutover same-day. **GATE** → smoke test.
2. `[Ireland]` On cutover green: **$1 real-money smoke test.** **GATE** → real-money
   live.
3. `[eng]` Verify `firebase functions:log` — zero `mock` fallbacks.

**Thu Aug 6**
1. `[eng]` Resubmission cycle if needed — last realistic re-review start for Aug 10.
2. `[Ireland]` Stage the website arrival state: essay 1 scheduled, founding notes
   staged.

**Fri Aug 7**
1. **CHECKPOINT (`[Ireland]` surfaces go/no-go):** status must be **Pending Developer
   Release** by EOD, or Aug 10 slips — weekend adds nothing.
2. `[Ireland]` Arrival-day rehearsal: release button, website publish, essay 1
   trigger, founding-member outreach sequence, who-does-what if something breaks.

**Sat Aug 8**
1. `[eng]` Total freeze; on-call only.
2. `[Ireland]` Rest. Monday is long.

**Sun Aug 9**
1. `[Ireland]` Final pre-flight log: ASC = Pending Developer Release · Dwolla state ·
   smoke-test result (if run) · self-check against the "definition of arrived"
   (LAUNCH-ROADMAP: production payments per the chosen branch, website ready,
   essay 1 loaded, e2e green, no mock fallbacks).

### Mon Aug 10 — ARRIVAL

1. `[Ireland]` AM: press **Release** in ASC; verify listing propagates on a clean
   device.
2. `[Ireland]` Website live + essay 1 published (quiet arrival — no announcement,
   per the locked arrival bar).
3. `[eng]` Production watch all day: functions logs, crash reports, money-path
   telemetry; page Ireland on anything money-adjacent.
4. `[Ireland]` Confirm launch money posture: real-money live (if Dwolla landed +
   smoke passed) or the Jul 25 branch posture. Fast-follows (founding notes,
   first newsletter) start tomorrow — not today.

---

## 4. Designer-handoff integration window + scope-cut ladder

Daniel's handoff is "late July." The submission build freezes **Tue Jul 28 EOD** —
so the integration window is brutally small, and the ladder below is the pressure
valve. Engines are already staged and tested (#85, #86, #96, #89, #91); wiring is
the only variable. Standing rule from #90: **money-adjacent screens get reskinned,
never logic-rewritten** — the Profile port must not touch SettingsView's bank
re-link/ACH logic.

| Rung | Ships in the Aug 10 build | Requires handoff by | Integration + QA window |
|---|---|---|---|
| **0** | Full redesign incl. 10-screen onboarding (#81) | ~Jul 17 | Already effectively dead — #81 is HELD; treat as off the table |
| **1** | 5-tab root flip (#89) + Clarity wired (#85/#86/#96) + Profile reskin (#90) ; onboarding stays current 20-screen | **Wed Jul 22** | Jul 23–28 (incl. device QA) |
| **2** | 5-tab flip + **Clarity only**; Profile tab opens the current Settings as-is | **Mon Jul 27** | Jul 27–28 (two days, engines pre-wired) |
| **3** | **No redesign code.** Launch on the build-9/10 design; Community coming-soon card (#91) only if already QA'd | any later date | none needed |

**Ladder mechanics:**
- **Wed Jul 22** — rung 0/1 kill checkpoint (Week-3 item). **Tue Jul 28 EOD** —
  final rung sign-off (Ireland) = code freeze.
- Whatever rung ships, the remainder becomes the **v1.1 fast-follow** (~2 weeks
  post-arrival), planned with Daniel on Fri Jul 31.
- Screenshots always come from the **shipping** rung's UI — never from Figma of a
  rung that didn't make it (that's a 2.3.x metadata-accuracy rejection).
- Clarity is preferred over Profile at rung 2 because Profile is money-adjacent
  (higher QA cost per §2/#90) and Clarity's three engines are fully staged with
  green tests.

---

## 5. Founder-load view — Ireland's personal calendar, only his items

**Week 1 (Jul 7–12):** Dwolla nudge #1 · build-9 device pass (Live Activity/widget
sign-off) · send Daniel the symbol asset + dot-vs-line confirm · run device QA
Phase 8 (Fri) · book counsel call + send agenda · Sunday packet check. *~4–5 hrs.*

**Week 2 (Jul 13–19):** Dwolla nudge #2 · device QA Phase 9 (Mon) · **counsel call
(Tue)** · publish website + privacy policy (Wed) · **submit Google OAuth (Thu)** ·
Sunday console check. *~5–6 hrs; the Tue–Thu chain is the week.*

**Week 3 (Jul 20–26):** Dwolla nudge #3 (escalation) · upload build 10 to TestFlight
(Tue) · approve listing copy (Thu) · Daniel check-in (Fri) · **Sat Jul 25: Dwolla
branch DECISION.** *~4 hrs + one hard decision.*

**Week 4 (Jul 27–Aug 2):** Dwolla nudge #4 · **Tue Jul 28: final rung DECISION
(code freeze)** · Wed: upload build 11 + screenshots/metadata into ASC · **Thu Jul
30: SUBMIT** · **Fri Jul 31: Gate-3 Calendar DECISION** · weekend ASC checks
AM/PM. *~6–8 hrs; heaviest week.*

**Week 5 (Aug 3–9):** Dwolla nudge #5 · same-day App Review responses · **$1
real-money smoke test** (whenever cutover lands) · Fri Aug 7 go/no-go + arrival
rehearsal · Sun pre-flight log. *~4–6 hrs, unpredictable timing.*

**Aug 10:** Release button · website + essay 1 live · money-posture confirmation.

---

## 6. Do-not-do list (looks productive; is launch risk)

1. **No Apple Watch target** — not Path A, not even the "2-minute" Path B shell.
   North-Star §2's own recommendation: post-launch. New-platform pbxproj churn is
   the exact failure mode it warns about, five weeks out.
2. **No SettingsView/Profile logic rewrite.** Reskin only (#90 standing rule). The
   bank re-link / ACH revocation code is money-adjacent and works.
3. **No dark mode** (#98 — explicitly gated on Daniel's future dark palette).
4. **No Community V2 polish** — roadmap §5 verbatim: "resist the urge." The
   coming-soon card (#91) is the entire V1 surface.
5. **No onboarding 20→10 rebuild** inside the launch window (#81 is HELD; only a
   rung-0 world would touch it, and rung 0 is dead).
6. **No dependency bumps, no Xcode/toolchain updates, no SPM additions** — zero new
   third-party surface between now and submission.
7. **No frozen-enum or schema edits** (`.cause`/`.wellbeing` rawValues stay frozen;
   display copy changes go through CopyBank only).
8. **No copy-voice passes over locked strings after the Jul 24 freeze** — including
   "improvements" to the brief's locked quotes and paywall strings.
9. **No ASC metadata edits after Jul 29** — mid-review metadata changes can reset
   or re-flag the review.
10. **No production deploys outside the Dwolla cutover checklist** — the cutover is
    the only sanctioned prod config change; nothing else touches prod env.
11. **No North-Star NEXT-tier explorations** (destination naming, Annual Account,
    Private Client onboarding, intention journal) — all post-launch by design.
12. **No engagement mechanics** — no streaks in any form (#95 killed it outright),
    no celebration animations, no "just one small" gamification addition.
13. **No new Screen Time / Family Controls behavior changes** — Gate 2 is approved
    for what exists; novel FC usage invites fresh review scrutiny.
14. **No force-pushes, no history rewrites** on `ui-ux-audit-polish`/`main` during
    the freeze window.

---

## 7. Decision-date calendar (the dates Ireland must not miss)

| Date | Decision / checkpoint |
|---|---|
| **Tue Jul 14** | Counsel call — licensing (Q1) answer can gate everything |
| **Fri Jul 17** | Gate-3 feeder check: counsel signed? Publication on track? |
| **Wed Jul 22** | Ladder rung 0/1 kill checkpoint |
| **Sat Jul 25** | **Dwolla branch: charity+fitness-only vs. slip vs. flag-flip** |
| **Tue Jul 28** | **Final rung sign-off = code freeze** |
| **Thu Jul 30** | Submission day (hard fallback: Mon Aug 3) |
| **Fri Jul 31** | **Google Calendar branch: testing-mode vs. hide vs. slip** |
| **Fri Aug 7** | Go/no-go: Pending Developer Release or Aug 10 slips |
| **Mon Aug 10** | Arrival — release + money-posture confirmation |
