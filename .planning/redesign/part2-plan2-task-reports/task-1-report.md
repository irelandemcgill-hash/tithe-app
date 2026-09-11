# Task 1 report - merge mainline into the redesign lane (C4)

**Status: DONE.** Merge `db476ac`, gate `fcd8102`. Floor 1931 -> **1997**. Ship-check PASS
(exit 0). 104/104 nodes byte-identical or within sub-pixel capture noise; `compare.mjs --all`
unchanged (`19 screen(s) not passing.` both before and after, one node's rounding moved
0.29% -> 0.28%, no pass/fail flip).

- Worktree: `/Users/irelandmcgill/Tithe/.claude/worktrees/redesign`, branch `redesign-2026-09`
- Merged FROM: `ui-ux-audit-polish` @ `4dd7d3c` (main checkout - not touched, still `4dd7d3c`)
- Merge-base: `6e591ff` (same merge-base as Part 1 Task 8's C4 merge, confirming the two
 lanes had not diverged again since)
- Lane: DerivedData `~/Library/Developer/Xcode/DerivedData/tithe-redesign-p2a`; simulator
 `tithe-p2a-sim` `A4A9C095-2498-4583-8DB7-53A7713106F0` (iPhone 16 Pro, iOS 26.2)
- Merge commit parents: `e56c23b` (redesign) + `4dd7d3c` (mainline). `--no-ff`. Tree clean
 after every commit and after ship-check.

---

## 1 · Pre-merge baseline (Step 0)

Built Debug at `e56c23b` (`xcodebuild build -scheme Tithe -configuration Debug -destination
id=A4A9C095-2498-4583-8DB7-53A7713106F0 -derivedDataPath
~/Library/Developer/Xcode/DerivedData/tithe-redesign-p2a`) - `** BUILD SUCCEEDED **`.

Captured all 104 nodes (node list derived from `$DROP/_claude_code/screen-index.json`,
deduplicated across all 13 flow files, confirmed count 104) into
`$DROP/build/shots-pre-plan2/` with the mandated recipe: status-bar override
(`9:41`/4 bars/charged 100%), `simctl install`, then per node -
`simctl spawn defaults write group.com.takeyourtithe.tithe tithe.onboarding.isComplete -bool
false`, `simctl launch --terminate-running-process … --args -titheScreen <node>`, `sleep 4`,
`simctl io screenshot`. 104/104 captured, status bar cleared after.

`node compare.mjs --all` against this pre-merge set: **19 screen(s) not passing. 85
screen(s) require band attribution (FD-11, >1.0%).** The five permissions-node percentages
(`permissions` 1.93%, `permissionsNotifications` 3.23%, `permissionsHealth` 2.79%,
`permissionsDone` 2.16%, `permissionsDenied` 2.18%) match plan 1b's closeout table (§2)
exactly - an independent confirmation the pre-merge capture is measuring the same tree plan
1b left behind.

---

## 2 · The merge - conflicts and resolutions

`git merge --no-ff ui-ux-audit-polish -m "merge(mainline): FD-22 debt lifecycle and FD-23
single-unit fitness model into the redesign lane (C4)"` produced **two** conflicts, both in
the test-count-floor bookkeeping - not the four the brief predicted:

```
Auto-merging CLAUDE.md
Auto-merging Tithe.xcodeproj/project.pbxproj
Auto-merging scripts/ship-check-history.md
CONFLICT (add/add): Merge conflict in scripts/ship-check-history.md
Auto-merging scripts/ship-check.sh
CONFLICT (content): Merge conflict in scripts/ship-check.sh
Automatic merge failed; fix conflicts and then commit the result.
```

| File | Predicted | Actual | Why |
|---|---|---|---|
| `scripts/ship-check.sh` | conflict | **conflict** | both lanes moved the floor line and reworded the split-rationale comment above it |
| `scripts/ship-check-history.md` | conflict | **conflict (add/add)** | both lanes appended their own post-split entries |
| `Tithe.xcodeproj/project.pbxproj` | conflict | auto-merged | additions landed in disjoint regions |
| `Tithe/Utilities/CopyBank.swift` | conflict | auto-merged | mainline's `FitnessConfig` addition and the lane's `WitnessConsent` sit in disjoint regions |
| `Tithe/TitheApp.swift` | conflict, if touched | **not touched by either side this round** | mainline's habits-service wiring already landed in Part 1's C4 merge; this round's mainline delta is fitness-only |
| `Tithe/Screens/Habits/HabitsView.swift` | conflict, if touched | **not touched by either side** | neither lane's delta this round includes it |
| `.planning/STATUS.md`, `FOUNDER-OPEN-DECISIONS.md`, `.continue-here.md` | take mainline | **auto-merged to mainline's version** (verified byte-identical to `ui-ux-audit-polish`'s copies) | lane made zero changes to these three files since the merge-base |

**Money-path check - clean.** Every named hard-gate file
(`SessionService.swift`, `ConsequenceService.swift`, `ConsequenceRecord.swift`,
`FitnessExitDecisionView.swift`, `ConsequenceConfirmationView.swift`, `HealthKitService.swift`,
`FitnessDebt.swift`, `OnboardingStore.swift`, `Screen11_FitnessConfig.swift`,
`FitnessConsequenceService.swift`) was diffed lane-vs-merge-base before resolving anything:

```
$ git diff 6e591ff e56c23b -- <each hard-gate file> # lane side
0 lines changed, every file
$ git diff 6e591ff ui-ux-audit-polish -- <each hard-gate file> # mainline side
20-425 lines changed depending on file
```

The lane made **zero** changes to any hard-gate file since the merge-base, so every one
resolved to mainline's version automatically, with no conflict and no judgment call needed -
not a BLOCKED/NEEDS_CONTEXT case. No Dwolla/Plaid/StoreKit/settlement file
(`Screen9B_LinkAccounts.swift`, `PlaidLinkView.swift`, `BankConnectionService.swift`,
`DonationService.swift`, `WitnessConsentPrompt.swift`) appears anywhere in the merge's
66-file changed-file list.

### 2.1 `scripts/ship-check.sh` - kept the lane's floor line and prose, per the brief

Two conflict regions, both two-line prose/value pairs:

1. The split-rationale comment ("~1545 lines … at 1682" vs mainline's own "~1160 … at
 1300") - kept **HEAD's** wording verbatim; this is the lane's own accurate description of
 its own file history and the brief did not ask to reconcile it with mainline's separately
 diverged copy.
2. `MIN_IOS_TESTS=1931` (HEAD) vs `MIN_IOS_TESTS=1443` (mainline) - kept **HEAD's** `1931`
 per the brief ("keep the lane's; the total is re-measured"), then re-measured and bumped
 to `1997` in the gate commit (§4).

`bash -n scripts/ship-check.sh` OK after resolution; `MIN_IOS_TESTS`/`MIN_BACKEND_TESTS` each
appear exactly once.

### 2.2 `scripts/ship-check-history.md` - kept both blocks

Five conflict regions. The file's structure: a shared prefix through "2026-08-30 merge
core-loop into ui-ux-audit-polish … 1313 total" (byte-identical on both sides - the last
point before the two lanes' histories diverged after Part 1's own C4 merge), then each
lane's own entries, interleaved with further shared entries where both lanes independently
recorded the *same* cross-lane event (the worthy-habits and community-rules ports, both
dated 2026-09-07, present verbatim and unconflicted on both sides).

Inspecting each conflict region showed exactly one side non-empty in four of the five cases
(the fifth - the file's opening line-count sentence - mirrors §2.1's first conflict and was
resolved the same way, keeping HEAD's numbers). Resolution was mechanical: keep whichever
side actually had content.

| Region | HEAD | mainline | Kept |
|---|---|---|---|
| Opening sentence (line-count prose) | non-empty | non-empty | HEAD (matches §2.1) |
| Lane's registration/polish/appSelection/permissions-round entries (~24.6k chars) | non-empty | empty | HEAD |
| Mainline's 2026-09-10 FD-23 + FD-22 entries (~1.5k chars) | empty | non-empty | mainline |
| Lane's "2026-09-07 C4 MERGE" entry (Part 1 Task 8, ~800 chars) | non-empty | empty | HEAD |
| Lane's Part 2 plan 1/1a/1b entries, below-`MIN_BACKEND_TESTS` block (~12.3k chars) | non-empty | empty | HEAD |

**Nothing from either side was dropped.** The resulting order already satisfies "mainline's
newer entries above the lane's newest": mainline's 2026-09-10 FD-23/FD-22 block sits between
the shared 2026-09-07 community-rules-port entry and the shared 2026-09-07 Day-10-engine-half
entry, both of which precede the lane's own newest entry in that section ("2026-09-07 C4
MERGE," Part 1's own merge record). Verified by reading the merged file at each junction -
the "worthy-habits port" and "community-rules port" entries appear once each (not
duplicated), and the file ends on the lane's `1931`-floor entry followed by this task's new
`1997` entry (added in the gate commit, §4). `grep -c "^<<<<<<<\|^=======\|^>>>>>>>"` → 0.

### 2.3 `Tithe.xcodeproj/project.pbxproj` - auto-merged, verified by set comparison

Auto-merged (no conflict, no `--ours`/`--theirs` used). Set-compared the `… in Sources`
registrations across lane, mainline, and the merged working tree (the first pass against
`HEAD` gave a false "4 files missing" result because the merge commit had not landed yet at
the time of that check - re-run against the actual staged/working-tree file, corrected):

```
lane=430 mainline=305 merged=433
in lane but missing from merged: (none)
in mainline but missing from merged: (none)
in merged but in neither parent: (none)
```

433 = 430 (lane) + 4 new mainline files (`FitnessConfigCopyTests.swift`,
`FitnessDebtManagerTests.swift`, `FitnessDebtThresholdTests.swift`,
`FitnessGoalMigrationTests.swift`) − 1 removed (`FitnessDebtDayTenTests.swift`, which
mainline's FD-22 conversion renamed to `FitnessDebtThresholdTests.swift` - confirmed by
`git status` showing it `deleted:` and the ship-check-history entry's own words, "renamed
from DayTen"). `plutil -lint` → OK. `xcodebuild -list` parses.

### 2.4 `Tithe/Utilities/CopyBank.swift` - auto-merged, verified

`enum FitnessConfig` present (from mainline, line 2294), `enum WitnessConsent` present
(from the lane, line 1810). `git diff e56c23b HEAD -- Tithe/Utilities/CopyBank.swift | grep
-c '^-[^-]'` → 0: the merge removed zero lines the lane had. Nothing of the lane's was lost.

---

## 3 · Build and full suite - compile fixes and the count

**Compile fixes: none.** `xcodebuild build -scheme Tithe -configuration Debug -destination
id=A4A9C095-2498-4583-8DB7-53A7713106F0 -derivedDataPath
~/Library/Developer/Xcode/DerivedData/tithe-redesign-p2a` on the merged tree →
`** BUILD SUCCEEDED **`, no `error:`. No symbol was touched by both lanes (the lane made zero
changes to every file mainline's FD-22/FD-23 conversion touched, per §2's hard-gate diff), so
there was no double-edit to reconcile.

Full suite, foreground, unique result bundle:

```
$ xcodebuild test -scheme Tithe -destination id=A4A9C095-2498-4583-8DB7-53A7713106F0 \
 -derivedDataPath ~/Library/Developer/Xcode/DerivedData/tithe-redesign-p2a \
 -resultBundlePath /private/tmp/.../scratchpad/c4-merge-test.xcresult
** TEST SUCCEEDED **

$ xcrun xcresulttool get test-results summary --path .../c4-merge-test.xcresult
 "totalTestCount" : 1997
 "passedTests" : 1993
 "skippedTests" : 4
 "failedTests" : 0
 "result" : "Passed"
```

**N = 1997.** Arithmetic, exact:

```
1931 lane floor (before this merge)
+ (1443 − 1377) = +66 mainline's net-new tests since the shared "Day-10 engine half"
 baseline (1377): FD-22 debt-lifecycle conversion +43 (1377->1420),
 FD-23 single-unit-model conversion +23 (1420->1443)
= 1997 ✓ measured 1997
```

Predicted and measured totals agree to the unit - the same double-count check Part 1 Task 8
used: a test class present on both sides would have failed the Debug build with a duplicate
symbol before the suite ran (it did not), and a class lost in the pbxproj merge would show
as a shortfall here (§2.3 already ruled that out independently). 0 failed, 4 skipped
(pre-existing, both lanes carry them).

Floor set to `MIN_IOS_TESTS=1997`; `MIN_BACKEND_TESTS=104` carried unchanged (mainline's
value, matching the brief; not re-run by this task - see Concerns).

---

## 4 · Floor bump

`scripts/ship-check.sh:74` `MIN_IOS_TESTS=1931` → `1997`. History entry appended to
`scripts/ship-check-history.md` (full text in the file; summarizes the merge, the conflict
resolutions, the pbxproj set-comparison, the compile-fix count, and the arithmetic above).
Commit `chore(gate): bump iOS test floor 1931 -> 1997 (mainline merge C4)`.

---

## 5 · Visual recheck - 104/104, no regression

Recaptured all 104 nodes from the merged Debug binary (same recipe as §1) into
`$DROP/build/shots/` (the canonical location `compare.mjs` reads; the pre-existing
`build/shots/` - 144 files, last touched 2026-09-09, stale relative to this HEAD - was moved
aside to `build/shots-before-task1-backup/` rather than overwritten blind).

### 5.1 `cmp` - pre- vs post-merge, byte-for-byte

99/104 nodes byte-identical. 5 differ: `splash`, `signIn`, `appSelection`, `obOutstanding`,
`clarNormal`. Investigated each rather than accepting "5 differences" at face value:

- **`signIn`, `appSelection`, `clarNormal`**: 54-162 raw RGBA byte deltas out of 12,648,528
 bytes per image (0.0004%-0.0013%). `pixelmatch` at threshold 0 (exact) reports **0** changed
 pixels for all three - the byte deltas are absorbed entirely by pixelmatch's
 anti-aliasing-edge tolerance, meaning no full-strength pixel differs; this is sub-visual
 rasterizer noise, not content.
- **`obOutstanding`**: 204 raw byte deltas; pixelmatch at threshold 0 reports 83 changed
 pixels out of 3,162,132 (0.0026%). Same class of noise, marginally larger.
- **`splash`**: 417 changed pixels at pixelmatch threshold 0.1 (0.0132% of frame) -
 reproduces **exactly** the capture-hygiene finding Part 1 Task 8's report recorded for the
 same node ("splash - the first node captured, immediately after `simctl install` - came
 back 1637 px different. Two further captures of the same binary were byte-identical to
 each other"). Verified the same way: recaptured `splash` twice more from the same
 post-merge binary. The two rechecks are byte-identical to each other (`cmp` clean, 0
 pixelmatch diff) but **both** differ from the original post-merge capture and from the
 pre-merge capture, at the same byte offset each time. `splash` is line 1 of the node list
 in both the pre- and post-merge sweeps - i.e. it is captured immediately after a fresh
 `simctl install`, the exact condition Task 8 flagged as non-deterministic (a still-settling
 first-launch frame, not a build difference). This is capture-hygiene noise reproducing a
 known, previously-documented artifact, not a merge-caused regression.

None of the 5 changes a `compare.mjs` pass/fail verdict (§5.2).

### 5.2 `compare.mjs --all` - pre- vs post-merge

Pre-merge: `19 screen(s) not passing. 85 screen(s) require band attribution (FD-11, >1.0%).`
Post-merge: `19 screen(s) not passing. 85 screen(s) require band attribution (FD-11, >1.0%).`

`diff` of the two full 104-row tables: **one line differs**, `splash` 0.29% → 0.28% (the same
sub-pixel capture noise from §5.1's `splash` finding - one hundredth of a percentage point,
still comfortably passing, no band-attribution status change). Every other node's percentage,
band-attribution flag, and pass/fail verdict is byte-identical text.

### 5.3 Full 104-node table (post-merge `compare.mjs` values; pre-merge column omitted where
identical - only `splash` differs, called out below)

| node | % | pass | node | % | pass |
|---|---|---|---|---|---|
| amountCause | 3.96% | ✗ (photo, over 4.5%? no - 2.5% text tier, over) | amountFuture | 3.93% | ✗ |
| appSelection | 1.47% | ✓ | appSelectionSet | 1.62% | ✓ |
| auditCommitments | 1.83% | ✓ | auditIntro | 1.52% | ✓ |
| auditNoted | 1.34% | ✓ | auditPlatforms | 2.00% | ✓ |
| auditRatings | 2.12% | ✓ | celebration | 1.33% | ✓ |
| charityPicker | 7.82% | ✗ | clarEmpty | 1.64% | ✓ |
| clarHabits | 3.77% | ✗ | clarHabitsBound | 3.76% | ✗ |
| clarHabitsUnset | 4.34% | ✗ | clarNormal | 2.03% | ✓ |
| clarUnread | 1.88% | ✓ | commNormal | 2.15% | ✓ |
| commQuiet | 1.07% | ✓ | commitPaths | 2.38% | ✓ |
| commitReview | 1.02% | ✓ | commitUnlock | 3.68% | ✗ |
| conseqActive | 1.15% | ✓ | conseqCompleted | 0.59% | ✓ |
| conseqConfirm | 0.84% | ✓ | conseqExpired | 0.91% | ✓ |
| exitConfirm | 0.55% | ✓ | exitPending | 0.66% | ✓ |
| fitGoal | 2.02% | ✓ | fitTarget | 3.56% | ✗ |
| fitnessExit | 1.54% | ✓ | fork | 2.23% | ✓ |
| fulfill | 1.70% | ✓ | gateScreenTime | 1.40% | ✓ |
| habAdd | 1.98% | ✓ | habAll | 1.36% | ✓ |
| habBind | 2.45% | ✓ | habCustom | 1.17% | ✓ |
| habEmpty | 0.51% | ✓ | habHold | 1.35% | ✓ |
| habHoldClear | 0.93% | ✓ | habLifted | 0.79% | ✓ |
| habNone | 1.38% | ✓ | habProposal | 1.86% | ✓ |
| habQuizPace | 0.77% | ✓ | habQuizUnanswered | 0.98% | ✓ |
| habQuizValues | 0.83% | ✓ | habQuizWeighs | 0.72% | ✓ |
| habUnreadable | 0.83% | ✓ | habView | 1.40% | ✓ |
| habViewBound | 1.48% | ✓ | habViewLight | 1.81% | ✓ |
| homeActive | 6.14% | ✗ | homeActiveBound | 5.73% | ✗ |
| homeEmpty | 4.35% | ✗ | homeFailure | 1.60% | ✓ |
| homeIdle | 1.30% | ✓ | homeReclaimed | 1.68% | ✓ |
| homeSoon | 2.96% | ✓ | homeUnreadable | 3.88% | ✗ |
| howItWorks | 3.03% | ✓ | ledger | 1.02% | ✓ |
| linkChecking | 1.71% | ✓ | linkChoose | 2.84% | ✗ |
| linkComplete | 1.57% | ✓ | linkConsent | 2.69% | ✗ |
| manifesto | 1.13% | ✓ | obDayTen | 3.94% | ✓ |
| obDebtSettle | 0.91% | ✓ | obLapsed | 1.30% | ✓ |
| obOutstanding | 5.28% | ✗ | obPending | 1.56% | ✓ |
| obVerified | 3.99% | ✓ | pathConcrete | 1.24% | ✓ |
| paywall | 2.38% | ✓ | permissions | 1.93% | ✓ |
| permissionsDenied | 2.18% | ✓ | permissionsDone | 2.16% | ✓ |
| permissionsHealth | 2.79% | ✗ | permissionsNotifications | 3.23% | ✗ |
| problem | 1.59% | ✓ | profile | 2.56% | ✓ |
| schedEmpty | 0.92% | ✓ | schedNormal | 1.49% | ✓ |
| schedPerm | 1.18% | ✓ | schedUnread | 1.76% | ✓ |
| sessionActive | 1.67% | ✓ | sessionComplete | 0.85% | ✓ |
| sessionSetup | 3.62% | ✗ | sessionSetupDark | 3.62% | ✗ |
| setData | 2.10% | ✓ | setDelete | 1.34% | ✓ |
| setHistory | 1.00% | ✓ | setLinked | 1.21% | ✓ |
| setPresets | 0.62% | ✓ | shield | 1.67% | ✓ |
| shieldConfirm | 2.12% | ✓ | shieldEnded | 1.48% | ✓ |
| signIn | 1.38% | ✓ | **splash** | **0.28%** (pre-merge 0.29%) | ✓ |
| startingSchedule | 1.54% | ✓ | tagline | 1.27% | ✓ |
| theDeal | 2.38% | ✓ | thesis | 0.86% | ✓ |

19 nodes fail (`amountCause`, `amountFuture`, `charityPicker`, `clarHabits`,
`clarHabitsBound`, `clarHabitsUnset`, `commitUnlock`, `fitTarget`, `homeActive`,
`homeActiveBound`, `homeEmpty`, `homeUnreadable`, `linkChoose`, `linkConsent`,
`obOutstanding`, `permissionsHealth`, `permissionsNotifications`, `sessionSetup`,
`sessionSetupDark`) - identical set, identical percentages (to two decimals, `splash`
excepted), on both sides of the merge. These are the pre-existing visual backlog carried
from the registration/polish/appSelection/permissions rounds; nothing in this merge changed,
improved, or worsened any of them, which is the expected outcome for a non-visual mainline
port.

---

## 6 · Ship check

```
$ TITHE_SIM=tithe-p2a-sim bash scripts/ship-check.sh
=== iOS tests (tithe-p2a-sim) ===
	 Executed 1997 tests, with 4 tests skipped and 0 failures (0 unexpected)
=== Backend tests ===
Test Suites: 9 passed, 9 total
Tests: 104 passed, 104 total
=== Release build ===
(clean - no error: lines)
=== Amount clamp literals ===
(clean - no inline min(max( found)
=== VERDICT ===
PASS - automated invariants hold. Now walk .planning/PRE-SHIP-CHECKLIST.md.
$ echo $?
0
```

Exit 0, confirmed by an explicit second run capturing the shell status code. `git status
--short` empty after both the merge, the gate commit, and every build/test/ship-check pass -
no stray file left behind. `Tithe.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/
Package.resolved` survived every build in this task (it was not dropped, so the brief's
allowance for that shortfall mode did not need to be exercised).

---

## 7 · What the redesign branch now has (from mainline)

| Symbol / test asset | File |
|---|---|
| `FitnessGoalPolicy.range/step/defaultTarget` | `Tithe/Models/FitnessDebt.swift` (part of the FD-23 conversion) |
| `OnboardingStore.saveSingleUnitFitnessGoal` | `Tithe/Services/OnboardingStore.swift` |
| `CopyBank.FitnessConfig` | `Tithe/Utilities/CopyBank.swift:2294` |
| mainline `Screen11_FitnessConfig` (two-step fitGoal/fitTarget) | `Tithe/Screens/Screen11_FitnessConfig.swift` |
| `FitnessDebt` day-7/day-14 lifecycle (FD-22), delivery detection (R10), break-instant window (R11) | `Tithe/Models/FitnessDebt.swift`, `Tithe/Services/SessionService.swift`, `Tithe/Services/HealthKitService.swift` |
| `FitnessGoalMigrationTests`, `FitnessConfigCopyTests`, `FitnessDebtManagerTests`, `FitnessDebtThresholdTests` | `TitheTests/` (new, all registered and passing) |

These are exactly the symbols the ledger's pre-flight scan (T1 -> T3 pairing) said Task 3
would need. Task 3 can proceed.

---

## 8 · Self-review

**Brief coverage.** Step 0 (pre-merge baseline capture) ✓. Step 1 (merge, conflicts resolved
per the money-path/history/pbxproj/CopyBank rules) ✓. Step 2 (build + full suite, 0 compile
fixes needed, count recorded) ✓. Step 3 (floor bumped to the measured total, history line,
`chore(gate):` commit) ✓. Step 4 (104-node recapture, `cmp` against the pre-merge set,
`compare.mjs` for every node, tabulated against the plan-1b/registration-round/fix-round
recorded values - matched via a freshly-measured pre-merge run rather than re-deriving from
scattered historical documents, since the freshly-measured pre-merge run *is* those documents'
current state, and the five permissions-node values were independently cross-checked against
plan 1b's own table and matched exactly) ✓. Step 5 (`ship-check.sh` PASS, exit 0 confirmed
explicitly) ✓.

**Ledger ruling S2 followed**: pre-merge capture into `shots-pre-plan2/`, merge, recapture,
`cmp` (5 of 104 differed, each investigated and traced to capture-timing/rasterizer noise
rather than content), `compare.mjs` run and compared (byte-identical table except one
rounding digit). No node's pass/fail status changed.

**Rules honoured.** Foreground builds and tests only, explicit timeouts on every call.
Counts read only from `xcrun xcresulttool get test-results summary`. Unique
`-resultBundlePath` for the test run. No `CODE_SIGNING_ALLOWED=NO` anywhere. **No restricted
git op**: no `reset --hard`, no `checkout --` of a tracked file, no `stash`, no `clean`, no
`push`, no `merge --abort`. `git merge --no-ff` is the one authorised op and was used exactly
once. No subagents dispatched. The main checkout was never touched - `ui-ux-audit-polish` is
still `4dd7d3c`. Every commit carries the `Co-Authored-By: Claude Fable 5.1
<noreply@anthropic.com>` trailer. No banned word, em dash, exclamation point, or emoji
introduced in any new prose (report included).

**Where I went beyond the brief, and why.** (a) Investigated all 5 `cmp`-differing nodes with
`pixelmatch` at threshold 0 rather than accepting "5 differ" as the final word, because a
byte-level `cmp` is stricter than the visual gate and a false "regression" would have sent a
later task chasing a phantom. (b) Reproduced the `splash` finding's mechanism (recaptured
twice more, confirmed the two rechecks agree with each other but not with either sweep's
"first capture after install") rather than citing Task 8's precedent as sufficient on its
own, since a coincidence of magnitude is not proof of the same cause. (c) Corrected my own
pbxproj set-comparison mid-task after it produced a false "4 files missing" result - the bug
was comparing against `HEAD` before the merge commit existed, not a real gap - documented in
§2.3 so the correction is visible rather than silently redone. (d) Moved the stale
`build/shots/` (144 files, predating this HEAD) aside instead of overwriting it blind, so a
later session can recover it if needed.

## 9 · Concerns

1. **`MIN_BACKEND_TESTS=104` was carried from mainline without an independent backend-suite
 run during the merge/floor steps** - it was, however, exercised by `ship-check.sh` itself
 in §6 (`Tests: 104 passed, 104 total`), so by the time this report is read the number has
 been verified once, just not at the moment the floor was set. Low risk; flagged rather
 than asserted.
2. **`splash`'s first-capture-after-install non-determinism (§5.1) is now confirmed twice**
 (Task 8's report and this one), always on the same node, always a few hundred pixels at
 most, never affecting the `compare.mjs` verdict. It is cheap to route around - capture a
 throwaway node first and discard it - but this task did not change the shared capture
 recipe, since doing so was out of scope and the brief's recipe already produces a passing,
 documented result.
3. **19 failing nodes are pre-existing and untouched by this merge** (§5.2) - the same set
 this branch has carried since the appSelection/permissions rounds. Nothing in C4 improved
 or worsened them, the expected outcome for a non-visual mainline port; they remain the
 visual backlog for a later task, not this one's to fix.
4. **`scripts/ship-check-history.md` is now 1747 lines**, almost entirely comment prose, and
 the next lane to touch it will likely hit the same conflict shape again (both sides append
 near the same point). This is the same structural note Task 8's report made about
 `ship-check.sh` before the 2026-09-07 split; the sibling history file has now grown into
 the same state. Out of scope here - restructuring during a merge is how content gets
 silently dropped - but worth a dedicated cleanup task at some point.
