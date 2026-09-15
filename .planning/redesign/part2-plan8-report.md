# Part 2, plan 8 — Worthy Habits

**Plan:** `.planning/plans/2026-09-14-redesign-worthy-habits.md` (Gap Audit G1–G23, rulings
H1–H15, two dated amendment notes).
**Lane:** `redesign-2026-09`, checkout `~/Tithe`. **Base** `2c30fab` → **head** at this report.
**Executed** 2026-09-15, subagent-driven (Tasks 0–3, each implemented then reviewed, each with
one fix round).

---

## 1. Outcome

The Worthy Habits section is wired. Fourteen of the twenty-two nodes now draw a member's own
habits instead of the prototype's fixtures, and `habBind` is drawn and reachable. Six nodes stay
fixture-only and the report says exactly why for each. Nothing in the session engine, the shield
service, or any money-path file was touched: the shield hold is staged as a proposal.

| | |
|---|---|
| Nodes wired this plan | **15** (fourteen wireable + `habBind` reachable and drawn) |
| Nodes fixture-only, with a named reason | **6** (`habViewLight`; the bound trio; the hold pair; `habLifted`) |
| Fixture-route captures unchanged | **22 of 22 byte-identical**, re-proved after every fix round |
| Full suite | **2323 executed, 0 failures**, 4 skipped |
| Floor | **2254 → 2323** |
| Mutants applied and killed | **40** (8 + 2 + 12 + 4 + 5 + 9) |
| Founder decisions landed | FD-54(c), FD-57, FD-61, FD-62, FD-63, FD-64, FD-74 |
| Founder decisions opened | FD-78, FD-79 (both PROPOSED, FD-79 applied under the flag) |
| Copy items filed | P-14, P-15 (lane-written, review outstanding); P-16, P-18 landed verbatim |
| Money-path files touched | **0** |

**What a member can now do that they could not before.** Take the values quiz from the Clarity
card; get a proposal computed from their own answers; swap a proposed habit; give any habit a
cue; reword a proposal; keep the set; mark and unmark habits day to day; add and remove from the
22-habit library; write a custom habit; declare a rest day; retake the quiz without losing habits
they added themselves.

**What they still cannot do.** Bind their habits to the shield (FD-17's migration gates it), and
therefore never reach the hold, the lift, or the three bound surfaces.

---

## 2. The 22-node table

**fixture** = `-titheScreen <node>` vs `_claude_code/reference/<node>.png` by `compare.mjs`
(FD-11's gate: 2.5% text / 4.5% photo). **seeded** = `-titheSeedHabits <node>` with
`SIMCTL_CHILD_TITHE_SESSION_PHASE=idle`, vs the fixture shot by `plan4-pairdiff.mjs`.
Method and captures: Task 2 report §4; fix-round captures §F1/F2.

| # | node | fixture vs reference | seeded vs fixture | what the seeded shot shows |
|---|---|---|---|---|
| 1 | `clarHabits` | 3.77% ✗ pre-existing | 17.137% — **card region 0.000%** | "Worthy Habits · 2 of 5 today", the member's five rows, two marked, footnote, "All habits →". Every differing pixel is BELOW the card: plan 7's insight-count seam, not this plan's. |
| 2 | `clarHabitsUnset` | 4.81% ✗ pre-existing | 32.958% — **card region 0.000%** | The unset card, no count, no footnote. Diff again entirely below the card. |
| 3 | `habQuizValues` | 0.83% ✓ | **byte-identical** | Step 1 of 3, two categories selected, Continue live. |
| 4 | `habQuizUnanswered` | 0.98% ✓ | **byte-identical** | Nothing chosen, CTA inert, "Choose at least one to continue." |
| 5 | `habQuizWeighs` | 0.72% ✓ | **byte-identical** | Step 2 of 3, Money and Time selected. |
| 6 | `habQuizPace` | 0.77% ✓ | **byte-identical** | Step 3 of 3, Moderate, "5 habits". |
| 7 | `habProposal` | 1.86% ✓ | 9.370% | The five proposals **plus the drawn "When?" beside every Swap** (FD-57) — that affordance is the whole diff (it shortens the label column, wrapping rows 3 and 4). |
| 8 | `habView` | 1.40% ✓ | 17.056% | **"26 days practised"** as the hero with "2 of 5 today" subordinate (P-18/FD-62), five rows with tenures, the first carrying its cue "After coffee". The hero is the diff: it pushes the column down ~48pt. |
| 9 | `habNone` | 1.38% ✓ | 16.686% | "0 of 5 today", nothing marked, every tenure intact — a day's count, not an empty practice. |
| 10 | `habAll` | 1.36% ✓ | 17.604% | "5 of 5 today", all marked. **No celebration, no colour change** — `habNone` and `habAll` are the same screen. |
| 11 | `habAdd` | 1.98% ✓ | 1.074% | The library sheet over the habits view; one row reads "Added", the rest "Add". |
| 12 | `habCustom` | 1.17% ✓ | 4.868% | "Write your own.", the placeholder, "60 left", seven chips, **plus the drawn "When?" row** (FD-57) — the whole diff. CTA inert. |
| 13 | `habEmpty` | 0.51% ✓ | **byte-identical** | "Nothing chosen yet." — the empty practice. |
| 14 | `habUnreadable` | 0.83% ✓ | **byte-identical** | "We can't read your habits right now." A **different screen** from `habEmpty` (Do NOT #9), which is what the forced input exists to prove. |
| 15 | `habBind` | 3.20% ✗ pre-existing | — drawn and reachable, not seeded | The opt-in, reached from the habits view. The switch is drawn; persisting it is FD-17's. |
| 16 | `habViewBound` | — | **fixture-only** | `isBound()` is hard-false behind `isBindingSchemaLive` (`HabitsService.swift:125`). Wired to the real call, dead by design until **FD-17**'s V4→V5 migration. |
| 17 | `clarHabitsBound` | 4.01% ✗ pre-existing | **fixture-only** | Same gate, same wiring. **FD-17**. |
| 18 | `homeActiveBound` | 6.98% ✗ pre-existing (placeholder photography) | **fixture-only** | Same gate. **FD-17**. Counted in Home's eleven, not in this plan's fifteen. |
| 19 | `habHold` | 1.35% ✓ (re-measured, Task 0) | **fixture-only** | No phase can mount it. **FD-56** (the proposal) then **FD-17**. |
| 20 | `habHoldClear` | ✓ | **fixture-only** | Same. **FD-56**, **FD-17**. |
| 21 | `habLifted` | ✓ | **fixture-only** | Same. **FD-56**, **FD-17**. |
| 22 | `habViewLight` | ✓ | **fixture-only** | Nothing in the app selects the paper ground. **FD-55**. |

Six of the fourteen seeded shots are byte-identical to their fixture. The other eight differ for
exactly three reasons, all intended: the tenure hero (P-18), the drawn cue affordances (P-16),
and — on the two Clarity nodes — plan 7's insight-count seam.

The five ✗ marks are **pre-existing reference residuals** (G23), all on the fixture route. The
22-of-22 `cmp` below proves nothing in this plan moved them.

### The scroll captures (FD-44's Habits extension)

Three captures the founder should see, because they are the difference between a screen a member
can use and one they cannot:

- **`hab-walk-f1-02-habView-scrolled.png`** — the habits column scrolled. Before Task 2's fix
  round this column did not scroll at all. Scrolled, it passes under the fixed Habits chrome with
  P-18's tenure hero **clipped mid-glyph**, no scrim and no fade. That is Home's and the tabs'
  ruled posture (FD-44), extended here; weaker evidence than the tabs', where a member-facing
  sentence clips rather than a figure.
- **`hab-walk-f1-06-eleven-rows-bottom.png`** — an eleven-row practice ("2 of 10 today") after a
  retake, scrolled to the bottom, with Add a habit, Retake and Rest day all present. Before the
  fix round this state had **no forward action at all**.
- **`hab-walk-f1-03-library-scrolled.png`** — the library sheet scrolled to Spiritual &
  Reflective, two rows reading "Added". Before the fix round **18 of the 22 habits, and the only
  control that removes one, could not be reached**.

### The two seeded-only captures — new drawn states the founder has not seen

Neither is one of the 22 nodes; neither has a reference PNG. Both were examined, not diffed.

- **`hab-walk-33-habCueChooser.png`** — the cue chooser (FD-57). A full-height screen: back
  control and mark, the headline **"When?"**, five full-width rows — "After coffee" / "After
  lunch" / "After the session ends" / "Before bed" / "In my own words" — and a Continue that is
  inert until a row is chosen. **It carries P-16's strings and nothing else**: no eyebrow, no
  sub-line, no placeholder on the own-words field. P-16 is founder-FINAL, so the copy is yours;
  the **layout** is the plan's one invented screen.
- **`hab-walk-17-habRestDay.png`** — the rest day (FD-63). The habits view with the tenure hero
  unchanged at "26 days practised" and, where the count line sat, **"Today is not counted."** The
  rows still toggle; a row marked on a rest day takes its mark and moves its own tenure while the
  count line stays absent and the hero stays put. P-18's strings, verbatim. **The control reads
  "Rest day" in both directions** — its sighted set-state is carried only by the line above it
  (VoiceOver gets a value and the selected trait). That gap is **FD-78**.

---

## 3. The walk

A 30-step simulator walk (Task 2 §8) plus a six-step fix-round walk (§F1/F2), on the erased lane
sim, fresh install per launch. What it proved, beyond the captures:

- **The engine's real proposal is not the markup's five.** For categories {Health & Movement,
  Creative Expression} with stress {Money, Time} at Moderate, the engine returns *Take a
  10-minute walk · Write something. Anything. · Stretch for five minutes · Take the stairs today ·
  Drink water before coffee* — five rows, headline "Five habits, proposed."
  (`hab-walk-38-habProposal-live.png`). `habProposal`'s seeded capture therefore overrides the
  list by name so the node matches its reference; the 9.370% pair number is about layout, not
  about which habits the engine chose. Stated rather than hidden.
- **Day zero has no hero.** With no completions there is no tenure hero and no per-row tenure, so
  the count row reverts to "0 of 5 · marked today" — P-18's floor (absent below 1, never "0")
  working as ruled, and the reason the whole bottom stack fits on day one.
- **`habEmpty` has no live route on this build**, and the walk says so rather than faking one. A
  fresh install draws Clarity's empty takeover, so the card is not drawn at all; once a record
  exists the unset card's only link opens the quiz (proved byte-identical to `habQuizUnanswered`);
  the remaining route is removing every habit, which needs the library sheet — now scrollable, so
  this route exists after the fix round but was not re-walked.
- **A retake leaves ten active habits** where it proposes six, because FD-79 stops a retake
  deactivating habits the member added or wrote. That is the ruled behaviour, applied under the
  flag, awaiting the founder's word.

---

## 4. Gap Audit disposition, G1 to G23

| # | disposition |
|---|---|
| G1 | **Closed** (T0 action closures, T1 the push). Both Clarity card links live. |
| G2 | **Closed** (T0 rows from content, T1 the toggle write, H5). |
| G3 | **Closed** — was already live; only its link was dead (G1). |
| G4 | **Closed**, and **FD-54 ruled (c)**: the node's ≥1 gate ships (copy outranks the shipped 2–4 model gate), and the proposal tops up from unchosen values in a pure step AFTER the engine. `QuizViewModel` untouched. |
| G5 | **Closed** — the node's labels, enum values by index (H3). |
| G6 | **Closed** (T0/T1). |
| G7 | **Closed** (T0 rows and swap callback, T1 engine + `saveResults`, H4 swap-from-library). **P-14** filed: the four- and six-habit headline variants are lane-written. |
| G8 | **Closed** (T0 rows, T1 fetch + toggle, H5/H6). **P-15** filed: the singular "1 day" and the absence at zero are lane-written. |
| G9 | **Fixture-only, recorded.** **FD-55** — nothing selects the paper ground. |
| G10 | **Closed** (T1 writes, H7), and **more than closed**: the sheet could not scroll, so 18 of 22 rows were unreachable until the fix round (§F2). |
| G11 | **Closed** (T0 binding + callbacks, T1 the cap and the write, H8). The 60-character cap is **verified on device** — see §8 carried item 4 for the one thing it exposed. |
| G12 | **Closed and pinned** — the flow's `TitheLog` calls never interpolate a habit name; `HabitsIsolationTests`' allowlist untouched. |
| G13 | **Closed** (T1 resolver + routes). No live route to it on this build (§3), stated. |
| G14 | **Closed** (T1: the container's fetches `do/catch`; a thrown fetch is unreadable, never empty — H9, Do NOT #9). Amendment (vi) replaced `HabitsService`'s two `try?` fetches with do/catch and surfaced `isReadable`. |
| G15 | **Drawn and reachable** (`habBind`). The switch's persistence is **FD-17**'s and is in the proposal. |
| G16 | **Wired to `isBound()`, dead by design.** Three nodes wait on **FD-17**. |
| G17 | **Staged, not built** — `.planning/proposals/2026-09-14-habits-shield-hold.md`, **FD-56**. Task 0 re-measured `habHold` (1.35%) and corrected the stale code comment (CONF-21); the reference does carry the FD-5 line (CONF-20). |
| G18 | **Staged** (the phase that mounts `habLifted` does not exist). **FD-56**. |
| G19 | **Staged.** The proposal establishes that `requestEarlyExit()` would REFUSE from a hold (`phase.isRunningFocusSession` is false there), so "End now instead" needs its own entry point — a correction to the plan's own text. |
| G20 | **Closed** (H14: the flow reloads after every write; the tab reloads on the push's `onDisappear`). `HabitsService` still publishes nothing — carried, §8. |
| G21 | **Carried to plan 9** (the Settings "Worthy habits" row). |
| G22 | **Recorded, not built** — the post-session handoff (`WORTHY_HABITS.md:310`). |
| G23 | **Recorded with before/after.** The five residuals stay attributed; the 22-of-22 `cmp` proves this plan moved none of them. `habHold`'s residual was re-attributed to set-width drift, not a missing line. |

**Twelve closed, three staged (G17–G19), three fixture-only or wired-but-dead (G9, G15, G16),
three carried or recorded (G21–G23), two closed with a filed copy item (G7, G8).**

---

## 5. Rulings and mutants

### The plan's rulings H1 to H15

All fifteen hold as written, with two amendments and one correction:

- **H1–H2** (screens stay router-only; one pushed container, the step is state), **H3** (the quiz
  runs on the shipped `QuizViewModel` with the node's gate), **H4** (swap cycles through the
  library), **H5** (a row tap TOGGLES — the shipped card only ever marks), **H6** (tenure from
  the model), **H7** (the library toggles membership), **H8** (the custom habit, capped at 60),
  **H9** (unreadable ≠ empty), **H10** (the bound family wired and dead by design), **H11** (the
  hold is a staged proposal), **H12** (`habViewLight` fixture-only), **H13** (seeds feed inputs,
  never strings), **H14** (refresh), **H15** (entry is the Clarity card only).
- **H5 diverges from the shipped model under the flag only.** The shipped card and `HabitsView`
  mark one-way; the redesign row toggles. Carried, §8.
- **H6 was amended** by the second amendment note: the hero is days practised across the practice
  (distinct completion days over active habits), absent below 1 — so an unmark of today can never
  decrement a past day, which `toggleTodayMark` enforces by deleting only today's completions.

### Session rulings R-1 to R-27

Recorded in the SDD ledger (archived — §7). The ones that changed what shipped:

| ruling | effect |
|---|---|
| R-2, corrected at Task 0's review | the tenure hero and caption take **P-18's exact strings**, not the controller's draft. Register copy outranks a controller ruling. |
| Task 0 pre-flight | `cue: String` added to the row content so Task 1 had it; `tenureLabel` added with the fixture empty, so the fixture captures stay byte-identical. |
| FD-54 (c) + amendment (i) | chosen categories sorted deterministically before the engine, so the same answers return the same proposal every launch. Pinned. |
| Task 1 review ruling → **FD-79** | a retake never deactivates library-added or written habits; the flow snapshots active curated ids before `saveResults` and reactivates any it pruned. Applied under the flag, awaiting the founder. |
| Task 2 controller ruling → the scroll fix | the habits column and the library sheet scroll, byte-identity of all 22 nodes as the gate. |
| Task 2 re-review → **FD-44 extension** | the scrolled column's posture under the fixed chrome is FD-44's class; registered as a dated line. |
| R-27 (Task 3) | three stale comments corrected, dated, before the suite ran. |

### Mutants — 40 applied, 40 killed

| task | count | examples |
|---|---|---|
| Task 0 | 8 + 2 (fix round) | the content struct's fixture defaults; the tenure floor at 1 |
| Task 1 | 12 + 4 (fix round) | the custom write attaching a cue to `records.last`; the retake reactivation (m, n) |
| Task 2 | 5 + 9 (fix round) | (v) `sizeThatFits` back to `proposal.height ?? total`; (w) the scrolled column loses `HabitsScrollFloor`; (x) the library list drops its `ScrollView`; (y) the seed writes `habitDescription` directly |

Every mutant was applied, observed to kill its named pin, and reverted; a residue grep after each
round returns exactly one hit per anchor.

**Three wrong fixes were measured and rejected** before C1's landed shape (Task 2 §F1): a bare
`minHeight` frame moved ten of twenty-two captures, then six, then two. The capture gate rejected
each one — nothing here was reasoned into place.

---

## 6. Suite, floor, ship check

**Full suite**, erased `tithe-p3-sim`, `COMPILATION_CACHE_ENABLE_CACHING=NO`, derived data
`tithe-redesign-p3`. Counts from `xcrun xcresulttool get test-results summary` only:

```
"result" : "Passed",  "totalTestCount" : 2323,
"passedTests" : 2319, "failedTests" : 0, "skippedTests" : 4, "expectedFailures" : 0
```

Bundle `.superpowers/sdd/2026-09-14-redesign-worthy-habits/task-3-logs/full-suite-2.xcresult`.

**Floor** `scripts/ship-check.sh:74` **2254 → 2323**. Arithmetic: 2254 + 24 (Task 0) + 38
(Task 1) + 7 (Task 2) = 2323, matching the measured total exactly. Full entry in
`scripts/ship-check-history.md`.

**Ship check** with defaults, after `xcrun simctl shutdown all` and an erase of the default
iPhone 17 (`EA1F7DA0-EAC3-40C8-B3C0-CEEEEFA70EEC`) — **PASS**:

```
=== iOS tests (iPhone 17) ===
	 Executed 2323 tests, with 4 tests skipped and 0 failures (0 unexpected)
=== Backend tests ===   Tests: 104 passed, 104 total
=== VERDICT ===  PASS — automated invariants hold.
```

Log `task-3-logs/ship-check.log`.

### 6.1 Corrections

**A pin was red for three tasks and nobody saw it.**
`WorthyHabitsSessionEndPinTests.testTheHoldListCarriesNoTenureColumn` failed from Task 0's
implementer commit `078dab0` until Task 3. Its subject never moved — the hold list still passes
`showsTenure: false` (`HabitsScreens.swift:876`) and that assertion passed throughout. What moved
was the anchor of its **second** assertion, a guard confirming some other arm still passes the
parameter `true`: it grepped for the habits view's old row construction,
`marked: done.contains(habit.id))`, which Task 0 replaced when the rows went behind
`RedesignHabitsContent`. Re-cited (controller ruling, commit `5f7ba9c`) to the live form
`showsTenure: !row.tenure.isEmpty` — the stronger citation, since it pins the column as
CONDITIONAL on real tenure and so blocks both a hard-coded `true` and a "0 days" placeholder.

**The process finding is worth more than the pin.** Tasks 0, 1 and 2 each verified with a FOCUSED
suite (155/0, 208/0, 182/0). A focused suite structurally **cannot** catch a pin that lives in
another file and greps the file you changed — so a red test rode through three tasks and two
review rounds, and the full suite was not run again until the plan's final task. Cheap mitigation
for the next plan: run the full suite once at each task's fix round, not only at the end.

**Three stale comments** were corrected before the suite ran (commit `0295eaf`, R-27): the
`TitheHabitsShell.scrolls` doc and named mutant (w) both described the `minHeight` shape that was
measured and rejected, and `HabitsSeed.swift`'s R-17 comment had been orphaned above the wrong
line by the fix round. Comments only; no executable line changed.

---

## 7. Commits on the lane

| commit | task | what |
|---|---|---|
| `078dab0` | 0 | content structs, mapping, the P-18 tenure hero, FD-54(c), FD-57/61/62 |
| `65a4df1` | 0 fix 1 | R-2 corrected to P-18's exact strings; the `habHold` residual re-attributed |
| `7274185` | 1 | the flow: quiz, engine, writes, library, custom, cue chooser, rest day |
| `1fadf44` | 1 fix 1 | a custom habit's cue lands only on the row the write added; a retake never deactivates a member's own habits (FD-79) |
| `57b41c0` | 2 | Worthy Habits seeds, fourteen seeded captures, the live walk |
| `fd2b3d8` | 2 fix 1 | the habits column and the library sheet scroll; a seeded cue goes through `setCue` |
| `0295eaf` | 3 | three stale comments corrected (R-27) |
| `4c7c923` | 3 | the shield-hold proposal (FD-56) and plan 8's register rows |
| `5f7ba9c` | 3 | the hold-list tenure pin re-cited to the habits row's live form |
| *(this report's commit)* | 3 | the report, registers, floor, STATUS |

Also on the lane before Task 0: `870d375` and `ac47c13` (FD-78 and FD-79 proposed).

---

## 8. Carried items, with owners

**Founder decisions**

1. **FD-17** — the V4→V5 migration that makes `isBound()` live. Six nodes wait on it
   (`habBind`'s persistence, `habViewBound`, `clarHabitsBound`, `homeActiveBound`, and the hold
   pair through FD-56). *Owner: founder, then an engine session.*
2. **FD-54** — RULED (c) and **landed**. No action.
3. **FD-55** — what selects the paper ground (`habViewLight`). *Owner: founder.*
4. **FD-56** — the shield hold. Proposal written and NOT applied
   (`.planning/proposals/2026-09-14-habits-shield-hold.md`): six apply sites, five pins, FD-5's
   ten minutes brought as one constant registered **twice** (the app's tick AND the bound
   session's DeviceActivity schedule, so a backgrounded app cannot strand a held shield). It
   corrects its brief on two points — `SessionPhase` has **six** exhaustive switches, not three,
   and `requestEarlyExit()` would REFUSE from a hold. **Two questions for the founder:** does
   "End now instead" from a hold carry the ordinary money consequence (the member reclaimed the
   whole session and only declined to mark), and does a held shield carry a Live Activity
   (recommended no). *Owner: founder, then a converting session with FD-17.*
5. **FD-74** — applied as proposed in this plan; ratify or edit. *Owner: founder.*
6. **FD-78** — a rest day has no string to end it; the control reads "Rest day" in both
   directions. *Owner: founder (a P-item, or a ruling that a rest day is final for the day).*
7. **FD-79** — a retake never deactivates library-added or written habits. **Applied under the
   flag pending the founder's word**; a retake that proposes six now leaves ten active. *Owner:
   founder.*
8. **P-14, P-15** — filed for the first time by Task 3. Both have shipped in code since
   2026-09-15 while existing only inside the plan. The four/six proposal-headline variants and
   the singular/absent tenure are **lane-written, not founder-reviewed**. *Owner: founder.*
   Worth a sweep for other plan-local P-items in the same state.

**Engineering**

9. **The custom field renders characters past the cap that the save discards.** Verified on
   device (Task 3, R-25). The stored value **is** capped at exactly 60 — a saved 70-character
   entry lands as 34+26 = 60 characters, and `customRemaining` has no `max(0, …)` floor, so its
   reading "0 left" is itself proof the bound state is 60. But with the field at cap, ten further
   characters (all `Z`, a letter absent from the stored 60) **all render in the field** while the
   counter stays frozen at "0 left" and the save contains no `Z`
   (`task-3-logs/habcustom-80.png`). The member sees their own words being typed and loses them
   silently. Cause: `TextField`'s `get` reads the capped value while its `set` truncates, and
   SwiftUI does not push the truncation back into the editing buffer
   (`HabitsScreens.swift:1208-1209`). **Routed to the whole-plan review's fix wave.** It needs a
   decision as much as a fix: hard-stop the field at 60, or let the counter go negative and gate
   the CTA.
10. **The reference debt** (G23) — five nodes over FD-11's gate, all pre-existing, all attributed.
11. **`02-TOKENS.md` gap: `romanCue135`** — the cue sub-line's type token is not in the token doc.
12. **`HabitsService` publishes nothing.** The card refreshes only because the flow reloads on
    write and the tab reloads on the push's `onDisappear`. A publisher would let the card refresh
    without a reload.
13. **The shipped card's one-way marking.** `DashboardHabitCard`/`HabitsView` mark and cannot
    unmark; the redesign row toggles (H5). The divergence exists under the flag only, and
    collapses when the shipped surfaces retire.
14. **Per-body content rebuild** on the habits screen, and **the triple fetch in the Clarity
    tab** — both noted in review, neither measured as a problem. *Fix wave, if cheap.*
15. **The Settings "Worthy habits" row** (G21) — *plan 9*.
16. **The post-session handoff** (G22, `WORTHY_HABITS.md:310`) — designed intent, no node.
17. **The Clarity insight is not deterministic** — three launches over the same three seeded
    sessions produced three different weekday lines. Plan 7's surface; recorded here because it
    is why `clarHabits`' pair diff cannot be driven to zero below the card.
18. **The persona signal's privacy posture** (`WORTHY_HABITS.md:311`).

---

*Written 2026-09-15 (plan 8, Task 3). Every number in this report came out of a tool; every
capture named was looked at. Task reports and the SDD ledger archived under
`.planning/redesign/part2-plan8-task-reports/`; logs stay in the SDD workspace at
`.superpowers/sdd/2026-09-14-redesign-worthy-habits/task-{0,1,2,3}-logs/`.*
