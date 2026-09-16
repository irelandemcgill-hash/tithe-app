# Fix Plan A · Task 5 report — suite, floor, ship check, report, registers

Branch `redesign-2026-09`, BASE **`eb3cd08`** (tree clean at start). 2026-09-15.
Rulings applied: **R-5-1** to **R-5-6**, plus **R-AG** / **R-3-F4** (the house runner) and the
brief's controller additions. No subagents dispatched.

Claims are labelled *verified* (measured or read here), *asserted* (a number from a task report,
quarantined as theirs), or *not-yet-checked*.

---

## 1 · The full suite

*Verified.* `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`; lane sim
`tithe-p3-sim` (`21BBED78-8619-4DEC-863D-BC0822AC0764`) shut down and **erased** first;
`xcodebuild test -project Tithe.xcodeproj -scheme Tithe -destination
'platform=iOS Simulator,id=21BBED78-…' -derivedDataPath
~/Library/Developer/Xcode/DerivedData/tithe-redesign-p3 COMPILATION_CACHE_ENABLE_CACHING=NO`,
backgrounded and polled. Logs `task-5-logs/full.log`, `full.out` (`exit=0`),
bundle `task-5-logs/full.xcresult`.

```
** TEST SUCCEEDED **
Test Suite 'All tests' passed at 2026-09-15 23:30:04.181.
	 Executed 2393 tests, with 4 tests skipped and 0 failures (0 unexpected) in 30.329 s

xcrun xcresulttool get test-results summary:
  result "Passed" · totalTestCount 2393 · passedTests 2389 · failedTests 0 · skippedTests 4
  expectedFailures 0 · device tithe-p3-sim (iPhone 16 Pro, iOS 26.5)
```

### The per-task arithmetic from 2331

*Verified* by counting test functions added and deleted per commit
(`git show <c> -- 'TitheTests/*' | grep -cE "^[+-][[:space:]]*func test"`):

| point | commit(s) | +/− | added | running total |
|---|---|---|---|---|
| plan 8's final-review fix wave (the inherited floor) | `9ad5f12` | — | — | **2331** |
| Task 1 | `14ce45d` +12 · `7b37f9e` +2 −1 | | **+13** | 2344 |
| Task 2 | `ceaaa5f` +18 · `6c631fc` +4 · `b7f23f7` 0 · `551c3a2` 0 | | **+22** | 2366 |
| Task 3 | `c79da52` +8 · `0a33479` +1 | | **+9** | 2375 |
| Task 4 | `7c9d2c0` +12 | | **+12** | 2387 |
| Task 4b | `cc3853c` +7 −1 · `eb3cd08` 0 | | **+6** | **2393** |

**2331 + 13 + 22 + 9 + 12 + 6 = 2393**, matching the measured total exactly.

**R-5-1's "round 1 added tests, so measure" — it did not.** `eb3cd08` (Task 4b fix round 1) adds
**zero** `func test`: R-4b-3, R-4b-6, R-4b-7 and R-4b-8 all landed as assertions inside existing
tests, plus one deleted metric. So the total is the same 2389 passed Task 4b round 0 measured
(*asserted* there, *verified* here at a different commit). The two commits that renamed a test
(`7b37f9e`, `cc3853c`) each added the replacement in the same commit, which is why the net is +1
and +6.

**No test failed, so R-5-6's BLOCKED branch did not apply.**

---

## 2 · The floor — changed, and a correction to R-5-1

*Verified-in-code.* `scripts/ship-check.sh:74`: `MIN_IOS_TESTS=2331` → **`MIN_IOS_TESTS=2393`**.
That one line is the only code change in this task (R-5-6).

**R-5-1 named 2389 (the passed count). I set 2393 (the measured `totalTestCount`), and said so
rather than applying it silently.** The reasons, each *verified-in-code*:

- The gate does not read a passed count. It parses `ios_count` out of the `Executed N tests` line
  (`scripts/ship-check.sh:93-95`) and compares that to `MIN_IOS_TESTS` (`:105`). xctest counts
  XCTSkips in that N — the script's own comment at `:54-57` says so.
- Every prior entry in `scripts/ship-check-history.md` used the total, not the passed count. Plan
  8's entry is explicit: "totalTestCount 2331, passedTests 2327, … skippedTests 4". The floor
  that this task inherited, 2331, is a total.
- Taking 2389 would have left the floor four tests below the measured suite — four tests that
  could be deleted without the gate noticing, which is the exact failure mode the floor exists
  to catch.

The ruling's intent (the floor rises to what Task 5 measures) is met; only the number's
definition is corrected. Recorded in three places, dated: the plan report §3, the
`ship-check-history.md` entry, and `.continue-here.md`'s "three things the next session should
know". If the controller prefers the literal 2389, it is a one-character edit and the history
entry says why it is not that.

**History.** `scripts/ship-check-history.md` gains the `2331 → 2393` entry: the per-task table
above with what each task's tests hold, the measured bundle path, the erased device, the
definition note, and the mutant tally. It also records — as the last three entries do — that the
bump rides in this documentation commit rather than a standalone `chore(gate):` commit.

---

## 3 · The ship check

*Verified.* `xcrun simctl shutdown all`, then `xcrun simctl erase
EA1F7DA0-EAC3-40C8-B3C0-CEEEEFA70EEC` (iPhone 17, "ERASED iPhone17 OK"), then
`bash scripts/ship-check.sh` with the script's own defaults — its own `tithe-shipcheck`
DerivedData, `COMPILATION_CACHE_ENABLE_CACHING=NO` — backgrounded and polled. Log
`task-5-logs/ship-check.log`, `ship-check.out` = `exit=0`. Verbatim:

```
=== iOS tests (iPhone 17) ===
	 Executed 2393 tests, with 4 tests skipped and 0 failures (0 unexpected) in 30.126 (31.060) seconds
	 Executed 2393 tests, with 4 tests skipped and 0 failures (0 unexpected) in 30.126 (31.062) seconds

=== Backend tests ===
Test Suites: 9 passed, 9 total
Tests:       104 passed, 104 total

=== Release build ===

=== Amount clamp literals ===

=== VERDICT ===
PASS — automated invariants hold. Now walk .planning/PRE-SHIP-CHECKLIST.md.
```

The Release build and the amount-clamp guard printed nothing, which is what a clean stage looks
like here (each stage prints only its matches). A `CoreData: error: Failed to stat path …
default.store` block sits between the iOS stage and the backend stage: it is the freshly erased
device having no App Group store yet, it is in the informational `grep -E "error: "` passthrough,
and it does not touch the verdict — the run exited 0 and the iOS stage reported 0 failures.

---

## 4 · Documents

| file | what changed |
|---|---|
| **`.planning/redesign/part2-fixplanA-report.md`** (new, 11 sections) | the outcome table; the fifteen rows A1–A15 each with what closed it, its task and its commits; §3 the suite / floor / ship-check numbers with the per-task arithmetic and the floor correction; §4 the facts stated plainly — the two Release-route changes, the **two shipped defects recorded for the founder** (shipped Home never clears `obligationNotice` on refresh though its comment says it does; a repeat identical refusal is silent on both routes because `SessionService` re-assigns the same value), the notice's six-vs-one reach (R-AH), the upcoming note existing in the markup so no P-item was needed, A13's corrected location, **A10 as pin-proven with the DEBUG seam staged**, and the flag-site arithmetic (HomeView 18 → 20, TitheApp 8 unchanged, both re-verified in code at HEAD); §5 per-round mutants and captures, **Task 2 round 1 restated as 11 proven + 2 re-proven**; §6 the rulings and the six forward rules; §7 the carried list with the six parked items; §8 the house runner; §9 the DEBUG-seam table; §10 the commit table; §11 closed pending the review |
| **`.planning/FOUNDER-OPEN-DECISIONS.md`** | **FD-81 → APPLIED** with the founder's words quoted verbatim, the three capture filenames, the before/after ink measurements, and a dated correction of the row's own description of the draw (it described the hero's two gaps taken from the count-row rhythm; round 0 shipped that, the review found it stacked rather than replaced and missed the third line). **FD-83 PROPOSED** (the live column's flex gaps all resolve to zero; which become fixed rungs; whether the fixture follows; the day-zero member's collapsed rhythm). **P-28 PROPOSED** (a line naming why the escape is closed during the earn-back lock). **An FD-73 addendum row** carrying the DEBUG-seam proposal, marked a money-path file and therefore the founder's |
| **`.planning/redesign/must-fix-before-c7.md`** | **item 24, DONE and dated**: W7 closed by `c79da52`, with the cause the 2026-09-13 walk left unchecked (the thirds overlay was unconditional on every DEBUG build, not an FD-34 matter), the eight views, the three captures, the pin and the mutant |
| **`.planning/STATUS.md`** | the stamp; a new **What changed** paragraph (the fifteen rows in a member's terms, the two Release changes, the zero counts, the byte-identity, the suite/floor/ship-check, the three founder items); the **Tests** row `2331 → 2393` with the totalTestCount note; gate 1 gains fix plan A's close; Do-next item 2 is now plan 9 Settings with the review pending |
| **`.planning/.continue-here.md`** | new top entry, **stamped as-of `eb3cd08`** plus this docs commit: the ten commits by task with what each fix round was really about, the numbers, **three things the next session must know** (the whole-plan review has not run and its wave is itemised; the floor is the total not the passed count; the house runner changed), and the founder queue. Front-matter task 5 of 5 |
| **`scripts/ship-check-history.md`** | the `2331 → 2393` entry (§2) |
| **`.planning/research/…/ecosystem-pass-1/REPORT.md`** | §5 Routing: the fix-plan-A bullet marked **WRITTEN AND LANDED** with each routed finding mapped to its row, and its own **"method-key clear" claim corrected** — the key is tolerated by the extension, not cleared by the engine, because Global Constraint 2 forbids that edit. The `.failed` link case is named as still routed elsewhere |
| **`.superpowers/…/progress.md`** | four Task 5 ledger lines (measurement, documents, runner, complete) |
| `scratchpad/lane-tools/DEBUG-SEAMS.md` (new, **untracked** — `scratchpad/` is gitignored) | the router arguments with where they are documented, then the five seams this plan added or widened: `-titheShowThirds`, `-titheSeedHomeNotice`, `-titheSeedLedgerEmpty`, `habViewShort`, and `-titheSeedHomeUpcoming`'s widened ceiling; plus two rules (a seeded state is a drawn state, not a recorded fact; a seed never fakes a money outcome). **The same table is in the plan report §9**, so the record is committed even though the note is not |

Every edit is visible and dated; the two in-place corrections (FD-81's draw description, the pass
report's method-key claim) quote or state the prior text rather than overwriting it. No existing
row of the copy register CSV was touched. FD-83 and P-28 are **PROPOSED**, not final. No
"founder-approved" language appears anywhere: FD-81's row quotes the founder's own words as
feedback and says the picture judgement is still wanted.

---

## 5 · The house runner (R-5-5)

`scratchpad/lane-tools/mutants.sh` — gitignored scratch, edited **in place**, no repo change.
Plan 5's eight mutants are unchanged as the payload; the harness is now the house definition:

1. **A kill is the NAMED pin failing by assertion.** `run` classifies `BUILD FAILED` / compile
   errors as **BUILD FAILURE — tooling result**, a hung runner (`runner hung before establishing
   connection`, `Lost connection to the test manager`, `Failed to background test runner`) as
   **RUNNER FAILURE — tooling result**, and a `TEST FAILED` that does not carry
   `error: -[TitheTests.<Class> <thatTestName>]` as **FAILED, BUT NOT BY <name>**. Only the named
   assertion counts. The old body printed the raw summary line and left the reading to the caller,
   which is how two build failures (Task 2 fix 1, mutants y and z) and one hung runner (Task 4b's
   (a)) were first banked as kills.
2. **Both directions are dry-run in memory before the tree is touched** — forward edit, then the
   NAMED REVERT ANCHOR, then byte equality with the original. Task 3's mutant (j) applied cleanly
   and could not be reverted because its anchor also matched a sibling cover, leaving the tree
   mutated; a round-trip dry run fails before mutating anything.
3. **The revert is the inverse substitution, not a `cp`.** The pre-mutation copies remain, but only
   as an independent post-run equality check (`verify`), never as the restore mechanism — a
   cp-restore is `git checkout --` in disguise and would hide a failed revert.
4. **The tree is checked clean between mutants**, not only at the end.

*Verified here:* all eight anchors pass the new dry run — exactly one forward match, exactly one
revert match in the mutated text, and a byte-identical round trip — checked in memory with
**nothing written to the tree** (`git status --porcelain` showed only `scripts/ship-check.sh`
throughout). `bash -n` clean. **Not re-run:** the eight builds. They are plan 5's payload, were
killed in plan 5, and re-running them is ~40 minutes of simulator time this task was not asked
for. *Not-yet-checked:* that each of the eight still dies under the stricter classifier (they
died by assertion in plan 5, so they should, but I did not prove it today).

---

## 6 · Constraints

| constraint | state |
|---|---|
| No code change beyond `scripts/ship-check.sh:74` (R-5-6) | **held.** `git diff --name-only` for this commit is that script, `ship-check-history.md`, six `.planning/` documents and the SDD ledger. No `Tithe/`, `TitheTests/`, backend or extension file |
| Money path / session engine | **untouched.** `MoneyPathDigestPinTests` green in the full suite and in the ship check |
| Register CSV rows' status | **untouched.** No edit to `copy-register.csv` at all |
| FD-83 and P-28 proposed, not final | **held** |
| No "founder-approved" language without a quotable grant | **held.** FD-81 quotes the founder's feedback verbatim and is marked applied-awaiting-judgement |
| Restricted git | **held.** One commit; no push, reset, stash, clean or `checkout --` at any point |

---

## 7 · Concerns

1. **The floor number deviates from R-5-1's literal text** (§2). I believe the correction is right
   — the gate's own comparator and the three prior history entries both say total, and 2389 would
   bank four tests of slack — but it is a ruling deviation and the controller should confirm it
   rather than discover it. One character either way.
2. **The lane-tools DEBUG-seam note is untracked**, because `scratchpad/` is gitignored and the
   ruling names a file there. Anyone who clones the repo gets the plan report's §9 table and
   nothing else. If the seams should survive a fresh clone, they belong in a tracked doc
   (`_claude_code/05-VISUAL-VERIFICATION.md` is itself inside the ignored drop, so the tracked
   home would have to be a new `.planning/redesign/` page).
3. **The house runner's eight mutants were not re-run under the new classifier** (§5). The harness
   is verified by dry run and by syntax; the end-to-end behaviour of the new `run` is
   *not-yet-checked* against a real kill. The next task that uses `mutants.sh` proves it for free.
4. **`part2-fixplanA-report.md` carries numbers from five task reports that I did not re-measure.**
   Everything in §3 (suite, arithmetic, floor, ship check) and the flag-site counts in §4 are
   verified here; the per-round mutant counts, the `cmp` tables and the ink measurements in §5 are
   **asserted by their task reports** and labelled as such in the report's own preamble.
5. **The plan is closed on its gates, not on its review.** Six items are parked for the whole-plan
   review's fix wave (report §7), four of which are tripwire strength rather than behaviour — the
   most substantive being R-3-5, where a pin's third assertion slices the wrong `#else` and so
   proves nothing about the shipped route. The code fact it claims was verified by hand in Task 3;
   the tripwire is what is weak.
6. **A14 still cannot be seen by anyone in this lane.** The OS shield needs one line of device QA
   (in the report §7). Nothing in this plan claims a screenshot of it.

---

## 8 · Logs

`.superpowers/sdd/2026-09-15-redesign-fix-plan-a/task-5-logs/`: `full.log`, `full.out`,
`full.xcresult`, `ship-check.log`, `ship-check.out`.
