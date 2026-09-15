# Task 3 report — plan 8 (Worthy Habits): the shield-hold proposal, suite, floor, ship check, report, registers

**Status: COMPLETE.** All ten steps done.

The task was BLOCKED for one round at step 3 by a single failing test, and that round is recorded
here in full rather than edited out, because the cause is a process finding worth keeping: a pin
had been **red since Task 0's implementer commit `078dab0`** and rode through three tasks and two
review rounds, because every task verified with a FOCUSED suite — which structurally cannot catch
a pin that lives in another file and greps the file you changed. The controller ruled it a
re-cite (not a test edited to pass); it landed alone as `5f7ba9c`; the suite then went
**2323 / 0 failures** and the ship check **PASS**.

---

## 1. The comment fix commit (R-27) — DONE

**`0295eaf` `chore(redesign): plan 8 comments corrected after Task 2's fix round`**

Committed FIRST so the suite ran on the tree that ships. Comments only — no executable line
changed, so the captures and the 22-node `cmp` are untouched by construction.

| # | file | what was wrong | what it says now |
|---|---|---|---|
| 1 | `Tithe/Components/Redesign/HabitsContentBlocks.swift` (`TitheHabitsShell.scrolls` doc) | described a `.frame(minHeight: proxy.size.height)` on the column — the shape Task 2's fix round MEASURED and REJECTED (a `minHeight` frame floors without PROPOSING, so the spacers resolved against the column's own natural height and seven arms sprang open) | names the landed `HabitsScrollFloor(regionHeight:)` Layout, why a `minHeight` frame is not the same thing, and points at `:1003` for the four measured attempts. Dated correction, R-27 cited. |
| 2 | `TitheTests/RedesignHabitsFlowPinTests.swift` (named mutant **w**) | the mutant was described as "dropping `minHeight: proxy.size.height`" — the rejected shape | names `HabitsScrollFloor(regionHeight:)` and calls out that replacing it with the rejected `minHeight` shape dies here too. Notes the assertions underneath always pinned the landed shape; only the prose was stale. |
| 3 | `Tithe/Debug/HabitsSeed.swift` | the R-17 rest-day comment sat above the `clarNormal` seed; the fix round had moved the rest-day clear below it, orphaning the comment | the comment sits directly above `UserDefaults.standard.removeObject(forKey: RedesignHabitsWrites.restDayKey)` again, with a dated note saying why it moved. |

---

## 2. The proposal (R-19) — DONE

**`.planning/proposals/2026-09-14-habits-shield-hold.md`**, committed in `4c7c923`. Written in
`2026-09-13-fitness-debt-give-instead.md`'s shape: what it would do; the exact shipped calls; the
apply sites with hunks; what is NOT proposed; to convert.

**It stages, and applies, nothing.** No edit to `SessionService.swift`, `SessionPhase.swift`,
`ShieldEnforcementService.swift`, either extension, or `RedesignTerminalFlow.swift`. Verified:
this task's whole diff is `git show --stat 0295eaf 4c7c923` = three comment hunks plus two
`.planning/` files. None of the nine money-path files is touched.

### What it stages

- **`SessionPhase.bindingHold(until: Date)`** (`Tithe/Models/SessionPhase.swift:9-56`).
- **The tick branch** in `tick(scheduledEnd:)` (`SessionService.swift:1509-1515`): at zero, if
  the member is bound with unmarked habits, the phase becomes `.bindingHold` and
  `completeNaturally()` is NOT called, so shields stay up; a later tick past `until` calls it.
- **`HabitsBindingReading`**, a two-member protocol injected into `SessionService`, so the engine
  never imports `HabitsService`, never holds a `ModelContext`, and never fetches inside a timer
  tick. `HabitsService` conforms with two forwarding properties and no new logic
  (`isBound()` `:131`, `unmarkedTodayCount()` `:80`).
- **The ceiling, registered twice.** FD-5 is ruled at **10 minutes**
  (`FOUNDER-OPEN-DECISIONS.md:119`). The app's tick reaches it off the phase's own `until`, AND
  a bound session registers its DeviceActivity schedule at `durationMinutes + 10`
  (`startSession` `:391` → `startMonitoring` → `makeSchedule` `:123-136`, itself unchanged), so
  the extension's `intervalDidEnd` is the outer bound when the app is backgrounded or killed.
  Without the second registration a held shield could strand indefinitely.
- **The arms** in `RedesignTerminalFlow` (`:21-45`): `.bindingHold` → the hold screen with LIVE
  rows from `RedesignHabitsWrites.activeHabits(in:)` (R-19's S4 correction — there is no session
  -name key and no schema label; the rows and the outstanding count both come from that one
  call); `.completed` forks to `habLifted` with
  `liftedFigure = RedesignSessionLoopMapping.durationLabel(seconds: lastSessionDurationSeconds)`.

### Three things the proposal establishes that the brief did not

1. **Six exhaustive switches, not three.** `SessionPhase` has `isActive` (`:73`),
   `isRunningFocusSession` (`:98`), `shieldsUp` (`:140`), `carriesLiveActivity` (`:174`),
   `isTerminal` (`:190`) and `isExitChainGate` (`:216`), every one written with no `default:`
   specifically so a new case fails to compile. The proposal carries a table with a proposed
   value and a reason for each.
2. **`requestEarlyExit()` will REFUSE from a hold.** It guards on `phase.isRunningFocusSession`
   (`:747`), which `.bindingHold` must classify `false` (the clock has expired). That guard is
   the audit P0-3 companion fix that stopped "Take My Tithe" being live during the fitness
   earn-back lock and must not be loosened. So "End now instead" needs its own entry point
   (`endBindingHold(liftingShield:)`), which sets `.earlyExitPending` directly and reuses the
   whole shipped exit chain from Gate 2 on. The brief's `requestEarlyExit()` route would have
   silently no-opped.
3. **Two questions are left for the founder, not decided:** (a) whether "End now instead" from a
   hold carries the ordinary money consequence — the screen's own comment says it "costs nothing
   beyond the terms the member already set", but a member who reclaimed the entire session and
   merely declined to mark a habit is not in the same position as one who quit at minute three;
   (b) whether a held shield carries a Live Activity (recommended `false`, by analogy with
   `.fitnessConsequenceActive`'s stated reasoning).

Also recorded in it: the five pins the conversion carries with their named mutants; the FD-17
dependency (`isBindingSchemaLive` is hard-false at `HabitsService.swift:125`, so every line is
dead code until the V5 migration lands — a reason to convert WITH that migration, not before);
and the `habHold`/`habHoldClear` re-measurement obligation on the LIVE route (CONF-20).

---

## 3. Full suite — **round 1 FAILED, round 2 PASSED**

```
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
xcrun simctl shutdown all; xcrun simctl erase 21BBED78-8619-4DEC-863D-BC0822AC0764
xcodebuild test -project Tithe.xcodeproj -scheme Tithe \
  -destination 'id=21BBED78-8619-4DEC-863D-BC0822AC0764' \
  -derivedDataPath "$HOME/Library/Developer/Xcode/DerivedData/tithe-redesign-p3" \
  COMPILATION_CACHE_ENABLE_CACHING=NO
```

Run at `0295eaf` (the comment-fix commit — i.e. the tree that ships). Erase done first, as R-23
requires. Bundle:
`/Users/irelandmcgill/Tithe/.superpowers/sdd/2026-09-14-redesign-worthy-habits/task-3-logs/full-suite.xcresult`
Log: `task-3-logs/full-suite.log`.

`xcrun xcresulttool get test-results summary --path <bundle>`:

```
"result" : "Failed",
"totalTestCount" : 2323,
"passedTests"    : 2318,
"failedTests"    : 1,
"skippedTests"   : 4,
"expectedFailures": 0
device: tithe-p3-sim (iPhone 16 Pro, iOS 26.5, 23F77), arm64
```

### The one failure

```
WorthyHabitsSessionEndPinTests/testTheHoldListCarriesNoTenureColumn()
TitheTests/WorthyHabitsPinTests.swift:1442: XCTAssertTrue failed
```

The test has two assertions:

```swift
func testTheHoldListCarriesNoTenureColumn() throws {
    let source = try Self.sources().first { $0.0.hasSuffix("HabitsScreens.swift") }?.1
    let text = try XCTUnwrap(source)
    XCTAssertTrue(text.contains("showsTenure: false"),                 // :1439 — PASSES
                  "the hold list must opt out of the tenure column")
    // And the habits view still HAS it, so the parameter is doing work.
    XCTAssertTrue(text.contains("marked: done.contains(habit.id))"))   // :1442 — FAILS
}
```

**Diagnosis (verified, not inferred).** The first assertion — the pin's actual subject, that the
hold list opts out of the tenure column — **passes**; `HabitsScreens.swift:876` still reads
`marked: row.marked, showsTenure: false`. The second assertion is a *guard* on the first ("so the
parameter is doing work"), and it greps for a source string that Task 0 legitimately refactored
away when the habits rows moved onto the `RedesignHabitsContent` struct. The habits view still
has the tenure column and it is still conditional — `HabitsScreens.swift:500`:

```swift
HabitsHabitRow(label: row.label, cue: row.cue, days: row.tenure,
               marked: row.marked,
               showsTenure: !row.tenure.isEmpty,   // ← what the guard is actually about
```

**When it broke**, by `git grep` of the pinned literal across every commit on the lane:

| commit | `marked: done.contains(habit.id))` present? |
|---|---|
| `2c30fab` (plan 8 base) | yes |
| `a8bac59` (Task 0 review base) | yes |
| **`078dab0` (Task 0 implementer)** | **no — broke here** |
| `65a4df1` … `fd2b3d8` | no |
| `0295eaf` (this task) | no |

So the pin has been red for three tasks and two review rounds. Nothing in this task caused it;
this task's code diff is three comments in two files plus one test file's comment.

**Why nobody saw it.** Tasks 0, 1 and 2 each reported a FOCUSED suite (155/0, 208/0, 182/0). The
full suite was not run again after Task 0. This is worth a process note independent of the fix:
a focused suite cannot catch a pin that lives in another file and reads the file you changed.

**What I did NOT do.** I did not touch the test. Correcting it means replacing a stale
source-string guard with the live one (`showsTenure: !row.tenure.isEmpty`), which preserves — and
arguably strengthens — the pin's stated intent, and the shipping behaviour is demonstrably
correct. But that is still editing a failing test, which the brief and R-23 forbid without a
controller ruling. **Recommended ruling:** replace line 1442's literal with
`XCTAssertTrue(text.contains("showsTenure: !row.tenure.isEmpty"))` and add a dated comment saying
Task 0 moved the row's marked state onto `RedesignHabitsContent`. One line, in a `chore(gate):`
or fix-round commit, then the suite re-runs.

### Round 2, after the re-cite — PASSED

Same command, erased `tithe-p3-sim` again, at `5f7ba9c`. Bundle `task-3-logs/full-suite-2.xcresult`,
log `full-suite-2.log`.

```
"result" : "Passed",  "totalTestCount" : 2323,
"passedTests" : 2319, "failedTests" : 0, "skippedTests" : 4, "expectedFailures" : 0
```

The four skips are unchanged from round 1, and the passed count moves 2318 → 2319 — exactly the
one re-cited test, which is the arithmetic proof that nothing else changed.

**The re-cite, as ruled** (commit `5f7ba9c`, alone, before the floor bump). Line 1442's literal
became `text.contains("showsTenure: !row.tenure.isEmpty")`; the purpose comment
("the habits view still HAS it, so the parameter is doing work") was kept and a dated line added
at the site recording that the anchor moved at `078dab0` while the subject did not. The new
citation is the stronger one: it pins the tenure column as CONDITIONAL on real tenure, so it now
blocks both a hard-coded `true` and a "0 days" placeholder (P-15, Do-NOT #8) — neither of which
the old literal caught.

---

## 4. Floor — **BUMPED 2254 → 2323**

`scripts/ship-check.sh:74` now reads `MIN_IOS_TESTS=2323`, matching the measured total exactly
(the floor counts the run-level `Executed N tests` line, `:88-96`, not the passed count — which is
why 2323 and not 2319).

Test-function counts by `git grep -h "func test" <commit> -- TitheTests | grep -c "func test"`:

| point | count | added |
|---|---|---|
| `a8bac59` (plan 8 review base) | 2260 | — |
| after Task 0 (`078dab0` + `65a4df1`) | 2284 | **+24** |
| after Task 1 (`7274185` + `1fadf44`) | 2322 | **+38** |
| after Task 2 (`57b41c0` + `fd2b3d8`) | 2329 | **+7** |

**2254 + 24 + 38 + 7 = 2323.** The static count (2329) runs six ahead of the executed total for
the usual reason — helper `func test…` occurrences the runner does not schedule — so the MEASURED
number is what the floor takes, per the script header's own rule. Full entry appended to
`scripts/ship-check-history.md`, including why a test went red-to-green in the same lane as the
bump (so nobody later reads the bump as having absorbed a failure).

---

## 5. Ship check — **PASS**

`xcrun simctl shutdown all; xcrun simctl erase EA1F7DA0-EAC3-40C8-B3C0-CEEEEFA70EEC;
bash scripts/ship-check.sh` — script defaults, gate device erased first (plan 4 ledger S8).
Log `task-3-logs/ship-check.log`.

```
=== iOS tests (iPhone 17) ===
	 Executed 2323 tests, with 4 tests skipped and 0 failures (0 unexpected) in 29.024 (29.987) seconds
=== Backend tests ===
Tests:       104 passed, 104 total
=== Release build ===
=== Amount clamp literals ===
=== VERDICT ===
PASS — automated invariants hold. Now walk .planning/PRE-SHIP-CHECKLIST.md.
```

---

## 6. R-25 — the `habCustom` 60-character field — **DONE, and it found something**

Driven on `tithe-p3-sim` against the app step 3 built
(`…/DerivedData/tithe-redesign-p3/Build/Products/Debug-iphonesimulator/Tithe.app`), fresh
install (`simctl uninstall` then `install`), launched
`SIMCTL_CHILD_TITHE_SESSION_PHASE=idle xcrun simctl launch <sim> com.takeyourtithe.tithe -titheSeedHabits habCustom`.

`mcp__Claude_Code_iOS_Simulator__control` `inspect` was **unavailable in this session** ("'inspect'
is not available right now. Use 'screenshot' instead"), and its `screenshot` action also failed
(`captureFailed`), so the reads are `xcrun simctl io … screenshot` plus its `tap`/`text` actions,
which worked. Captures in the session scratchpad:
`habcustom-01.png` (empty), `habcustom-70.png` (after 70), `habcustom-80.png` (after 80),
`habcustom-saved.png` (the saved row).

**The stored value is capped at 60 — the acceptance line is VERIFIED.** Task 0 had this as
not-yet-checked.

- Empty field: counter reads **"60 left"**.
- Typed 70 characters (`"abcdefghij"` × 7): counter reads **"0 left"**. This is decisive on its
  own, because `RedesignHabitsMapping.customRemaining(_:)` is
  `"\(60 - text.count) left"` with **no `max(0, …)` floor** — a stored 70 would print
  **"-10 left"**. It printed "0 left", so the bound state is exactly 60.
- Saved it. The habits row reads
  `Abcdefghijabcdefghijabcdefghijabcd` / `efghijabcdefghijabcdefghij` = **34 + 26 = 60
  characters**, no drift. (The leading capital is iOS autocapitalisation, not the app.)

**M4 is CONFIRMED and is worse than Task 2's report stated.** Task 2 carried it as "the custom
field's display drifts past 60 while the stored value is capped". The probe that settles it: with
the field already at the cap, I typed **ten more characters, all `Z`** — a letter that cannot
appear in the 60 stored characters. `habcustom-80.png` shows the field rendering
`…ijabcdefghijabcdefghijZZZZZZZZZZ` — **all ten Z's visible** — while the counter still reads
"0 left" and the saved row contains **not one Z**.

So the member can keep typing past the cap indefinitely, sees every character they type, gets no
signal that anything is being discarded (the counter is frozen at "0 left" rather than going
negative or flashing), and on save loses everything past character 60 silently. The cause is the
binding shape at `HabitsScreens.swift:1208-1209`: `TextField`'s `get` reads the capped
`resolved.customText` while its `set` truncates, and SwiftUI does not push the truncated value
back into the field's own editing buffer. Task 2's capture `hab-walk-10c-custom-capped.png` is
**confirmed as to the stored value and corrected as to the display**: the display does not merely
drift, it accepts and shows text that is silently dropped. Carried, not fixed — fixing it is a
screen change outside this task's scope.

---

## 7. The plan 8 report — **WRITTEN**

`.planning/redesign/part2-plan8-report.md`, plan 7's sections. It carries: the 22-node table
(fixture vs reference, seeded vs fixture, what each seeded shot shows, with the bound family and
the hold trio marked fixture-only and their FD named); the three scroll captures and the two
seeded-only captures, each described for the founder; the walk; the Gap Audit disposition G1–G23;
rulings H1–H15 and the session rulings that changed what shipped; the 40 mutants; suite, floor and
ship check with a **Corrections** subsection carrying the pin finding and the focused-suite
process finding; the commits; and eighteen carried items with owners.

**The founder-facing captures named in it**, as R-20 requires:

- **Seeded-only, new drawn states with no reference, copy the founder has not seen the picture of:**
  `hab-walk-33-habCueChooser.png` (the FD-57 cue chooser — "When?" over P-16's five rows, Continue
  inert until one is chosen; P-16's strings and nothing else, so the **copy** is founder-final and
  the **layout** is the plan's one invented screen) and `hab-walk-17-habRestDay.png` (the FD-63
  rest day — the tenure hero unchanged at "26 days practised" and "Today is not counted." where the
  count line sat; the control reads "Rest day" in both directions, which is FD-78).
- **Scroll captures:** `hab-walk-f1-02-habView-scrolled.png` (the column now scrolls; scrolled, the
  tenure hero clips mid-glyph under the fixed chrome — FD-44's posture, extended),
  `hab-walk-f1-06-eleven-rows-bottom.png` (an eleven-row practice with every control reachable,
  where before there was **no forward action at all**), `hab-walk-f1-03-library-scrolled.png` (the
  sheet scrolled to Spiritual & Reflective, where before **18 of 22 habits and the only removal
  control were unreachable**).

All in `$DROP/build/shots/`, `$DROP = ~/Tithe/scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app`.

---

## 8. Registers — **DONE**

`.planning/FOUNDER-OPEN-DECISIONS.md` (committed in `4c7c923`): FD-44 gained its dated Habits
line; FD-54(c), FD-57, FD-61, FD-62, FD-63, FD-64 marked **LANDED** with their commits; FD-74
marked **APPLIED as proposed**; FD-56 carries the written proposal and its two open questions
hoisted into the row; **P-14 and P-15 filed for the first time** (both had shipped in code while
existing only inside the plan; neither string is founder-reviewed); P-16 and P-18 confirmed landed
verbatim. FD-78 and FD-79 **not** re-added (R-21) — both already exist.

`.planning/STATUS.md` (R-22): last-updated 2026-09-15; the Tests row's lane floor 2254 → **2323**
with the ship-check date; **59 → 74 of 100 wired** with Worthy Habits' fifteen added to the
breakdown and the fixture-only six named with their FDs; "Sections left to wire" → **Settings
(6)**; the plan 8 sentence in the roadmap row (what landed, the fix rounds, the FDs and P-items,
the staged hold, the pin re-cite, suite/floor/ship check); the what-changed paragraph rewritten to
close plan 8 and list the founder queue; **"Eng, next" → fix plan A, then plan 9 Settings**, with
the custom-field defect named as carried into the fix wave.

`.planning/.continue-here.md`: stamped with the as-of hash `5f7ba9c`, front-matter moved to the
lane and to complete, the nine commits, the two things the next session should know (the pin/
focused-suite finding; the carried custom-field defect), the founder queue, and the next step.

`must-fix-before-c7.md`: **not touched.** No task report names a new c7 item; the custom-field
defect is a fix-wave item, not a launch gate.

---

## 9. Archive (R-24) — **DONE**

`.planning/redesign/part2-plan8-task-reports/` holds `sdd-ledger.md` (a copy of `progress.md`) and
the four task reports. Verified with `diff -q` — all five identical to their source. The logs stay
in the SDD workspace and are named by path in the plan 8 report.

---

## 10. Final commit — **MADE**

`docs(redesign): Part 2 plan 8 report (Worthy Habits), the shield-hold proposal, registers, floor, status`
with the `Co-Authored-By: Claude Fable 5.1` trailer.

All four commits from this task:

| commit | what |
|---|---|
| `0295eaf` | `chore(redesign): plan 8 comments corrected after Task 2's fix round` |
| `4c7c923` | `docs(redesign): the shield-hold proposal (FD-56) and plan 8's register rows` |
| `5f7ba9c` | `test(redesign): re-cite the hold-list tenure pin to the habits row's live form` |
| *(this one)* | the report, registers, floor, STATUS, the archive |

Never pushed, reset, stashed, cleaned, or `git checkout --`'d a path. The nine money-path files
were not touched — proved by `MoneyPathDigestPinTests`, which ran green in both suite rounds.

---

## Concerns

1. **The blocker is closed** (§3) — re-cited as ruled in `5f7ba9c`, suite green at 2323/0. Kept in
   this report rather than edited out, because §3's history is the evidence for concern 2.
2. **A process finding worth more than the pin.** A full-suite failure rode through three tasks
   and two review rounds because each task verified with a focused suite. A focused suite
   structurally cannot catch a pin that lives in another file and greps the file you changed.
   Worth a line in the method doc, or a cheap mitigation: run the full suite once at each task's
   fix round rather than only at the plan's end. Carried into the plan 8 report §6.1 so it reaches
   the next plan's author and not only this workspace.
3. **M4 is a real member-facing defect, not a cosmetic drift** (§6). A member typing past 60
   characters sees every character, gets no signal, and loses the excess silently on save. Now
   **routed to fix plan A's wave** (named in the plan 8 report §8 item 9, in STATUS's "Eng, next",
   and in `.continue-here.md`) rather than carried a third time. It needs a decision as much as a
   fix: hard-stop the field at 60, or let the counter go negative and gate the CTA.
4. **P-14 and P-15 shipped in code for a day while existing only inside a plan.** Both are
   member-facing strings the lane wrote. They are now filed (§8), but the gap between "in the
   shipping binary" and "in the register the founder reads" is the exact failure mode `CLAUDE.md`
   opens by warning about. Worth checking whether other plan-local P-items are in the same state.
5. **The proposal's two open questions are genuine product decisions** (§2), particularly whether
   "End now instead" from a hold charges the Tithe. I recorded both rather than picking, and
   hoisted them into FD-56's register row so they are visible without opening the proposal.
6. **The iOS simulator `inspect` action was unavailable** this session, so §6's reads are
   screenshots plus a differential probe rather than an accessibility-tree read. The probe is
   decisive (a letter that cannot appear in the stored value appeared on screen), but a future
   task wanting exact field values should check that `inspect` is up first.

---

## Logs and artifacts

- `task-3-logs/full-suite.log`, `task-3-logs/full-suite.xcresult` (the failing run at `0295eaf`).
- `task-3-logs/habcustom-01.png`, `habcustom-70.png`, `habcustom-80.png`, `habcustom-saved.png`
  — §6's evidence, copied out of the session scratchpad so it survives. `habcustom-80.png` is the
  one to show the founder if M4 goes to them: ten visible `Z`s the save discards, over a counter
  reading "0 left".
- `.planning/proposals/2026-09-14-habits-shield-hold.md` (the deliverable).
