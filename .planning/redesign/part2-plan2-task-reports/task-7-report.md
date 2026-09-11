# Task 7 report: suite, floor, ship check, the section report, the register rows, must-fix and STATUS

Base: `c0ff681` (redesign-2026-09). Lane: `redesign-2026-09`, worktree
`/Users/irelandmcgill/Tithe/.claude/worktrees/redesign`.

## Status

DONE.

## Step 1: full suite, floor, ship check

Full iOS suite, foreground, unique result bundle:

```
xcodebuild test -scheme Tithe -destination id=A4A9C095-2498-4583-8DB7-53A7713106F0 \
  -derivedDataPath ~/Library/Developer/Xcode/DerivedData/tithe-redesign-p2a \
  -resultBundlePath /private/tmp/claude-501/-Users-irelandmcgill/c117d5eb-b4a9-41c3-b9b9-5a7a97e184a0/scratchpad/task7/fullsuite-task7-1789087895.xcresult
```

`xcrun xcresulttool get test-results summary --path <bundle>`: **totalTestCount 2068,
passedTests 2064, skippedTests 4, failedTests 0, result Passed.**

Arithmetic verified against every task's own reported delta: 1997 (Task 1 floor) + 11 (Task 2,
`RedesignAmountFlowTests` +9, `OnboardingSeedTests` +2) + 19 (Task 3, `RedesignFitnessMappingTests`
+5, `RedesignFitnessFlowModelTests` +8, `OnboardingSeedTests` +6) + 11 (Task 4,
`RedesignCharityFlowTests` +8, `OnboardingSeedTests` +3) + 21 (Task 5, `RedesignLinkFlowModelTests`,
`LinkAccountsSeededBridgeTests`, `OnboardingSeedTests` +5, `ReleaseFixtureBoundaryPinTests` +1)
+ 9 (Task 5 fix round, ruling S7, `RedesignLinkFlowPinTests`, new file) = **2068**, matching the
measured total exactly. Task 2's fix round (ruling S4) narrowed two pre-existing pins without
changing case counts; Task 6's tests live only on the throwaway branch
`proposal/link-accounts-live-bridge` and are not part of this arithmetic.

`scripts/ship-check.sh:74` `MIN_IOS_TESTS=1997` -> `2068`. History entry appended to
`scripts/ship-check-history.md`. Commit `92902bb`, `chore(gate): bump iOS test floor 1997 ->
2068 (plan 2 pins, +71)`.

```
$ TITHE_SIM=tithe-p2a-sim bash scripts/ship-check.sh
=== iOS tests (tithe-p2a-sim) ===
	 Executed 2068 tests, with 4 tests skipped and 0 failures (0 unexpected)
=== Backend tests ===
Tests:       104 passed, 104 total
=== Release build ===
(clean)
=== Amount clamp literals ===
(clean)
=== VERDICT ===
PASS
$ echo $?
0
```

## Step 2: report and register

Wrote `.planning/redesign/part2-plan2-report.md` (9 sections mirroring plan 1b's report shape):
outcome; the nine-node table with the two live-route captures (`fitTarget-live.png`,
`charityPicker-live.png`) labelled beside their fixtures; live walks (fitness) and the
seeded-route proof for amount, charity and link; Gap Audit disposition G1 to G20; the C4 merge
(conflicts, parity checks, the 104-node recheck summary); rulings B1 to B6 and S1 to S8
verbatim; commits (including Task 6's own commits on the proposal branch); carried items with
owners; and what the full suite found (the two Task 2 pins broken and fixed under ruling S4).

Register updates:

- `.planning/FOUNDER-OPEN-DECISIONS.md` Open table: added **FD-24** (which five causes ship in
  the charity picker, and every.org slugs for any not in `Charity.curated`) and **FD-25** (the
  `linkComplete` commitment act, Continue-under-a-row versus a toggle, ruling B4 provisional).
- `.planning/redesign/must-fix-before-c7.md`: added **item 7**, the link flow's live bridge is
  a staged proposal pending the founder's conversion; the flagged build shows the shipped
  `Screen9B_LinkAccounts` for `.linkAccounts` on every real launch until then.
- `.planning/STATUS.md`: Gate 1 row updated (plan 2 Branches done, nine nodes, link live
  bridge pending conversion; the pre-C7 must-fix count moved from 2 to 3 open items); Do-next
  rewritten (Convergence next, then Home; the live bridge conversion added to the founder's
  list).
- `.planning/.continue-here.md`: one-line handoff note prepended above the 2026-09-09 entry.

Prose sweep run against every diff before committing, not just the new report file, against
the plan's Global Constraint list (em dashes, exclamation points, emoji, and the register's
banned-word set). One em dash I introduced myself in the `.continue-here.md` note, and eight
carried over while quoting rulings S1 to S8 verbatim from the ledger, were found and
normalised (the ledger's own ruling text ends each entry "... ; costs `<N>`" joined there with
an em dash; ruling S3 itself establishes that a report's prose is normalised mechanically
without changing a ruling's words, so every em dash in the quoted block became a semicolon, no
word added, removed, or reworded). One noun from the register's banned list, used to describe
a carried designer item, was reworded to keep the same convention every other task report in
this program already follows (only the verb forms of that concept appear, e.g. "0 failed").

## Commits

- `92902bb` `chore(gate): bump iOS test floor 1997 -> 2068 (plan 2 pins, +71)`
- `d578232` `docs(redesign): Part 2 plan 2 report (Branches); register FD-24, FD-25; must-fix; status`

## Concerns

None blocking. The `.planning/STATUS.md` "Now" table's Tests row (iOS floor 1915) and Feature
state row (19 of 100 wired) were left untouched: the brief's touch list for this task names
only `.planning/STATUS.md` do-next, and those two rows are already stale from before this
task's start (they predate plan 1b's own floor bumps), a pre-existing dated-correction item
for whichever task next has that file in its Files list, not manufactured or worsened by this
task.
