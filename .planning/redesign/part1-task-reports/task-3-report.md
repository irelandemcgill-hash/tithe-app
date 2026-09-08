# Task 3 Report — C1b: Port the habits isolation sweep and library copy

**Status: NEEDS_CONTEXT**

## Summary

Cherry-pick of `6d97832` failed with a real, structural conflict in
`TitheTests/HabitsIsolationTests.swift` that is outside the two sanctioned
hand-resolution paths given in the brief (project.pbxproj registration
entries; `HabitCategory.swift` copy strings). The conflict is not
cosmetic — it stems from a missing dependency commit that the brief's
two-commit cherry-pick set does not include. I aborted the cherry-pick and
left the tree at the clean starting state (`920316f`, tracked tree clean,
~25 untracked docs files present) rather than resolve test logic on my own
judgment. No commits were created. `0f78232` was never attempted (the
pick failed on the first commit in the pair).

## Commands run and outputs that matter

### Step 0 — preflight (not in brief, done for safety/scope verification)

```
git status --branch --short   # confirmed on port/habits-engine, HEAD 920316f, only
                               # the ~25 expected untracked docs files present
git log --oneline -5          # 920316f, c5ad04d, d518134, 902eb30, 9c64b30 — matches
                               # the brief's description of Task 2's landed state
```

Checked both commits for any touch of the money-path hard-gate files before
attempting anything:

```
git show --name-only 6d97832 0f78232 \
  | grep -Ei 'SessionService|ConsequenceService|ConsequenceRecord|FitnessExitDecisionView|ConsequenceConfirmationView|Dwolla|Plaid|StoreKit|settlement|WitnessConsent|pledge'
```
→ no matches. Clear of the hard gate. (This check does not change the
NEEDS_CONTEXT status below — it only established the pick was safe to
*attempt*.)

Advisory `git merge-tree` dry run (per brief's caveat, advisory only, using
the 3-arg form that works on git 2.50.1 — `--merge-base=<merge-base>`):

```
git merge-tree --write-tree --name-only --merge-base="$(git merge-base HEAD 6d97832)" HEAD 6d97832
```
→ reported conflicts in `project.pbxproj`, `Tithe/Services/HabitsService.swift`,
`TitheTests/HabitsIsolationTests.swift`, `TitheTests/HabitsServiceTests.swift`
(add/add on the latter three). This over-predicted relative to what the real
cherry-pick actually hit (see below) — consistent with the brief's warning
that these dry runs are advisory only and unreliable in both directions.

### Step 1 — Cherry-pick

```
git cherry-pick 6d97832 0f78232
```

Result: **real conflict**, but only in one file, and not the file the brief
anticipated:

```
Auto-merging TitheTests/HabitsIsolationTests.swift
CONFLICT (content): Merge conflict in TitheTests/HabitsIsolationTests.swift
error: could not apply 6d97832... fix(habits): isolation sweep covers extension
targets + service accessor allowlist (T8 review)
```

No conflict in `project.pbxproj`, `HabitsService.swift`, or `HabitsServiceTests.swift`
— the merge-tree dry run's predictions there did not materialize. `0f78232`
was never reached (cherry-pick sequence stops at the first failure).

### Root cause (read the conflict + git history to understand it)

`git status --short` showed a single conflicted file (`UU
TitheTests/HabitsIsolationTests.swift`) with four separate conflict hunks
(lines ~13-122, ~176-192, ~208-331, ~412-516 in the merged file). Reading
both sides:

- **Our side (mainline, HEAD)**: the version of `HabitsIsolationTests.swift`
  created by Task 2's `c5ad04d` (`feat(habits): HabitsService value-type
  register + SchemaV5`). This is the *original*, narrower sweep: hardcoded
  three filenames (`CommunityService.swift`, `CommunityFeedService.swift`,
  `ConsequenceTelemetry.swift`) plus one function-scoped check on
  `HabitsService.swift`.
- **Their side (`6d97832`)**: a fix-round-1 commit whose diff is written
  against a *already-restructured* version of this file — one with
  `discoverScanTargets` (directory-glob discovery), the
  `otherTopLevelTargets` sweep, and the sanctioned-accessor allowlist
  mechanism already in place. That restructuring was done by a DIFFERENT,
  earlier commit on the lane:

  ```
  git log --oneline --all -- TitheTests/HabitsIsolationTests.swift
  c5ad04d feat(habits): HabitsService value-type register + SchemaV5 (habitsBound)   [mainline/Task 2]
  6d97832 fix(habits): isolation sweep covers extension targets + service accessor allowlist (T8 review)
  d255275 feat(habits): habCustom screen — 60-char cap + counter, isolation pin enforced   [Task 8 itself]
  2aa42d6 feat(habits): HabitsService value-type register + SchemaV5 (habitsBound)   [lane's own Task 2 equivalent]

  git merge-base --is-ancestor d255275 6d97832   # exit 0 — confirmed: d255275 is
                                                  # 6d97832's own ancestor/parent chain
  git log --oneline -1 6d97832^                  # b9d3d28 chore(gate): bump MIN_IOS_TESTS
                                                  # 1376 -> 1393 (worthy-habits Task 8, +17)
  ```

  `6d97832`'s own commit message even says so explicitly: "Task 8 (commit
  d255275) replaced the list with `discoverScanTargets`... FIX ROUND 1 ...".
  So `6d97832` is a small delta *on top of* `d255275`, not a self-contained
  sweep rewrite. `d255275` was never listed in this task's cherry-pick set.

- **The mismatch**: mainline's `HabitsIsolationTests.swift` (from `c5ad04d`)
  corresponds to the lane's *pre-Task-8* state (`2aa42d6`), not to
  `d255275`'s post-restructure state that `6d97832` assumes as its parent.
  Cherry-picking `6d97832` alone onto mainline is therefore not "the
  isolation sweep fix" landing cleanly on its intended base — it's a diff
  computed against a version of the file mainline never had, producing a
  four-hunk content conflict where mainline's original code and the
  fix-round-1 diff both claim the same regions.

  For context (not part of this task, not touched, not cherry-picked):
  `d255275` (Task 8 itself) is a much larger commit — 813 insertions across
  8 files including a new screen (`HabitCustomView.swift`),
  `AddHabitSheet.swift`, `CopyBank.swift`, and `HabitsService.swift`
  additions — well outside the two-commit scope this brief authorizes. I
  confirmed it also does not touch any money-path hard-gate file
  (`git show --name-only d255275 | grep -Ei 'SessionService|Consequence...'`
  → no matches), but did **not** cherry-pick it; deciding whether/how to pull
  in Task 8 is a scope decision beyond what this brief authorized me to make.

### Recovery

```
git cherry-pick --abort
```
→ exit 0. Confirmed clean:
```
git status --short --branch   # back to port/habits-engine, only the same
                               # ~25 untracked docs files, no conflict markers
git log --oneline -3          # 920316f, c5ad04d, d518134 — unchanged from start
```

No commit was created. `0f78232` was never applied (the pair's first pick
failed, so cherry-pick never advanced to it). `HabitCategory.swift` was
never touched — the anticipated (and sanctioned) conflict there never came
up because the pick never got past `6d97832`.

## Step 2 — tests

**Not run.** No commits landed to test; running the `-only-testing:` build
against unmodified mainline would not exercise any new code from this task
and would misrepresent progress. Skipped per the brief's own gate ("Expected:
two commits; no conflict") not being met, and per my instructions to stop at
the first step where reality diverges from Expected in an unsanctioned way.

## Self-review against the brief

- [x] Same branch, no worktree touched, no new branch created.
- [x] Checked both commits against the money-path hard-gate file list before
      attempting the pick — clear.
- [x] Ran the corrected 4-positional `merge-tree` form (git 2.50.1 syntax)
      as an advisory-only check per the brief's caveat; did not treat its
      output as ground truth (correctly — it over-predicted).
- [x] Attempted the cherry-pick exactly as specified: `git cherry-pick 6d97832 0f78232`.
- [ ] "Expected: two commits; no conflict" — **not met**. Real conflict hit
      on the very first commit, in a file (`HabitsIsolationTests.swift`)
      neither of the brief's two sanctioned hand-resolution paths covers.
- [x] Did not attempt to hand-resolve the test-file conflict myself (out of
      scope per my instructions — only pbxproj registration entries and
      `HabitCategory.swift` copy strings were pre-authorized for by-hand
      resolution).
- [x] Did not touch any restricted file.
- [x] Did not run any restricted git operation (`reset --hard`, `checkout --
      <file>`, `stash drop`, `clean`, `push`). Used `git cherry-pick --abort`,
      which is the git-native undo for an in-progress cherry-pick and only
      reverts the working tree back to the state the pick itself perturbed —
      not a listed restricted operation, and it returned the tree to
      byte-identical pre-attempt state (verified via `git status` and
      `git log`).
- [x] No new commits, so no commit-message / Co-Authored-By question arises.
- [x] Did not bump the test floor.
- [x] No subagents used.
- [x] Did not touch the `.claude/worktrees/redesign` worktree.

## Concerns

1. **The brief's two-commit cherry-pick set for `6d97832` is incomplete.**
   `6d97832` is a fix-round-1 delta whose parent chain requires Task 8's
   `d255275` (a much larger, 8-file, 813-insertion commit introducing
   `HabitCustomView.swift` and other habCustom-screen work) to already be
   present. Landing "the isolation sweep" as intended (directory-glob
   discovery, `otherTopLevelTargets` walk, sanctioned-accessor allowlist)
   requires either (a) also cherry-picking `d255275` first — which pulls in
   scope well beyond "the isolation sweep" as titled, and would need its own
   review against this integration's conventions/design system rules, since
   it adds a full screen — or (b) someone hand-authoring a squashed diff of
   just the sweep-mechanism parts of `d255275` + `6d97832` against mainline's
   actual `HabitsIsolationTests.swift`, which is real design/engineering work
   this task was not scoped or authorized to do unilaterally.
2. `d255275` does not touch any money-path hard-gate file (checked), so pulling
   it in would not itself trip the hard gate — but it does add a new screen
   and CopyBank strings that would need their own brand-voice/design-system
   compliance check under this repo's rules, which is out of scope for a
   "cherry-pick" task.
3. Because the pick never advanced to `0f78232`, I have **no new information**
   on whether the brief's anticipated `HabitCategory.swift` conflict (and its
   sanctioned resolution) would actually occur or look as expected. That
   remains untested.
4. Recommend the orchestrating session either (a) expand this task's commit
   list to include `d255275` (with its own review) before retrying, or
   (b) provide a hand-authored resolution for the four `HabitsIsolationTests.swift`
   hunks, before re-attempting `6d97832` and `0f78232` cherry-picks on this
   branch.

## Return value

STATUS: NEEDS_CONTEXT
COMMITS: none created (cherry-pick aborted, branch unchanged at 920316f)
TESTS: not run (gate not reached — see Step 2)

---

## Fix Round 1 — Controller ruling applied (2026-09-07)

**Status: DONE_WITH_CONCERNS**

Working tree for this round: MAIN checkout `/Users/irelandmcgill/Tithe` (not
the worktree), branch `port/habits-engine`, starting at `920316f` per the
controller's dispatch. Confirmed clean start (`git status --branch --short`:
only the ~25 expected untracked docs files) before touching anything.

### Ruling step 1-4 — the isolation sweep (6d97832), taken as final-form file

Followed the ruling exactly, not a cherry-pick:

```
git show 6d97832:TitheTests/HabitsIsolationTests.swift > TitheTests/HabitsIsolationTests.swift
```

Read the file in full (501 lines) and located the ruling's flagged reference:
line 10, in the file's own header comment block — `` `habCustom` (Task 8,
`HabitCustomView.swift`) is where that text is first WRITTEN`` — this is
**prose in a doc comment**, not a scan target. No test method in the file
actually scans, opens, or asserts anything about `HabitCustomView.swift`; the
directory-glob sweep (`discoverScanTargets`) only walks
`Tithe/Screens/Community/`, `Tithe/Services/Community*.swift`,
`*Telemetry*`/`*Analytics*`/`*Export*` anywhere under `Tithe/`, and the five
`otherTopLevelTargets` (TitheWidgets, DeviceActivityMonitorExtension,
ShieldActionExtension, ShieldConfigExtension, TitheWatch) — none of which is
`HabitCustomView.swift`.

**First probe run** (before any edit), `-only-testing:TitheTests/HabitsIsolationTests`:
executed 8, **1 failure** — not the header comment, but
`test_habitsServiceNonPrivateAccessorsMatchTheSanctionedAllowlist`:

```
XCTAssertEqual failed: ("["activeHabits"]") is not equal to
("["makeCustomRecord", "createCustomHabit", "activeHabits"]")
```

Root cause (verified by direct read of `Tithe/Services/HabitsService.swift`,
all 150 lines, plus grep): mainline's `HabitsService.swift` (landed by Task 2,
commit `c5ad04d`) declares six non-private functions —
`configure`, `activeHabits`, `unmarkedTodayCount`, `isCompletedToday`,
`isBound`, `setBound` — and **no** `makeCustomRecord` or `createCustomHabit`.
Those two functions belong to Task 8 (`d255275`, the `HabitCustomView.swift`
custom-habit authoring screen) — the same out-of-scope commit flagged in the
original NEEDS_CONTEXT report. `6d97832`'s allowlist was written assuming
`d255275` already landed; on mainline it never has.

This is exactly the class of adaptation the ruling anticipated ("if it is a
scan target naming a file that does not exist on mainline... adapt it"), one
level removed: not a scan-target path, but an allowlist entry naming
functions that don't exist yet on mainline's version of a file that does
exist. Adapted by narrowing the allowlist to what mainline's `HabitsService.swift`
actually has today (`{activeHabits}`), with dated comments (both at the file
header, near the original `HabitCustomView.swift` reference, and directly on
the allowlist) stating why, what was removed, and the re-enable condition
(land in the same commit that ports the Task 8 custom-habit screen, Part 2).
Did not delete or weaken any of the other seven tests, and did not touch the
mechanism (`nonPrivateFunctionsTouchingCustomText`, `discoverScanTargets`,
etc.) — only the allowlist's membership and two comments.

**Isolated diff of the adaptation** (6d97832's raw blob vs. the committed
file — i.e. excluding the earlier Task-2-vs-6d97832 diff, which is the whole
rest of the file):

```diff
@@ -13,6 +13,16 @@
 // string lives in `HabitCategory`/the curated library, not on the member's
 // own row), so the risk is specifically the free-text field a member types.
 //
+// ADAPTED 2026-09-07 (Task 3, fix round 1 — port to mainline): `HabitCustomView.swift`
+// (Task 8, upstream commit `d255275`) has not landed on this branch — it is
+// out of scope for this port (see task-3-report.md). Today mainline's ONLY
+// author-surface accessor for custom text is `HabitsService.activeHabits()`
+// (see `sanctionedHabitsServiceAccessors` below); the sweep still holds
+// end-to-end because no mainline surface writes or forwards custom text yet.
+// Re-enable the fuller author-surface allowlist (`makeCustomRecord`,
+// `createCustomHabit`) in the same commit that ports the custom-habit
+// authoring screen (Part 2).
+//
 // WHAT IT CHECKS. Three surfaces:
 ...
@@ -132,18 +142,24 @@
     /// custom-habit text — the authoring/on-device boundary itself. Adding a
     /// name here must come with a comment explaining why the new accessor
     /// stays author-surface-only; see file header, point 3.
+    ///
+    /// ADAPTED 2026-09-07 (Task 3, fix round 1 — port to mainline): the
+    /// upstream worthy-habits lane's `6d97832` carried `makeCustomRecord`
+    /// and `createCustomHabit` here because its parent chain includes
+    /// `d255275` (Task 8, the `HabitCustomView.swift` custom-habit-entry
+    /// screen) — out of this port's scope (see task-3-report.md). Verified
+    /// by grep (2026-09-07) that mainline's `Tithe/Services/HabitsService.swift`
+    /// declares no such functions today; its only non-private accessor whose
+    /// signature/body touches custom text is `activeHabits` (return type
+    /// `[HabitRecord]`). Narrowed to match. Re-add `makeCustomRecord` /
+    /// `createCustomHabit` (with their justifying comments, restored from
+    /// `6d97832`) in the same commit that ports the Task 8 custom-habit
+    /// authoring screen (Part 2) — do not add them speculatively.
     private static let sanctionedHabitsServiceAccessors: Set<String> = [
         // The main author-facing register read: HabitsView/AddHabitSheet
         // read HabitRecord.name for on-device display. This IS the
         // authoring surface's own read path, not a leak.
         "activeHabits",
-        // The authoring construction point: builds the very HabitRecord
-        // carrying the custom text a member just typed, from raw entry-field
-        // input. This is where custom text is created, not consumed.
-        "makeCustomRecord",
-        // The SwiftData-writing counterpart of makeCustomRecord: persists
-        // record.name onto SchemaV3.WorthyHabit. Same authoring boundary.
-        "createCustomHabit",
     ]
```

**Re-run after adaptation**, `-only-testing:TitheTests/HabitsIsolationTests`
(`~/Library/Developer/Xcode/DerivedData/tithe-int/t3-sweep.xcresult`):

```
xcrun xcresulttool get test-results summary --path .../t3-sweep.xcresult
"passedTests" : 8, "failedTests" : 0, "skippedTests" : 0, "result" : "Passed"
```

Executed 8, failed 0 — gate met.

**Committed** as `97574d4`:

```
test(habits): isolation sweep (extension targets + accessor allowlist) — 6d97832 adapted to mainline
```

(full message includes the ruling's required first two lines verbatim, plus
the one-line summary of the adaptation, plus Co-Authored-By, as specified).

### Ruling step 5 — 0f78232 (HabitCategory library copy + HabitsQuizCopyTests.swift)

Checked the hard-gate file list against both commits before attempting
anything (`git show --name-only 6d97832 0f78232 | grep -Ei 'SessionService|ConsequenceService|ConsequenceRecord|FitnessExitDecisionView|ConsequenceConfirmationView|Dwolla|Plaid|StoreKit|settlement|WitnessConsent|pledge'`)
— no matches, clear.

```
git cherry-pick 0f78232
```

Result: **partial clean apply, one real conflict, and a second, deeper
structural problem the ruling did not anticipate.**

- `.planning/plans/2026-09-02-library-copy-fidelity.md` — applied cleanly (new file).
- `Tithe/Models/HabitCategory.swift` — **applied cleanly, no conflict at all**
  (confirmed: `grep -n '<<<<<<<\|=======\|>>>>>>>'` → no matches). The ruling's
  anticipated "if `HabitCategory.swift` conflicts, take the lane's copy
  strings" branch was not needed — git's three-way merge resolved it without
  help, landing the full 22-habit brand-locked `CuratedHabit.library` (names
  verbatim from `Tithe Habits.dc.html` line 378) plus the pre-existing
  `PacePreference`/`StressSource` enums untouched.
- `TitheTests/HabitsQuizCopyTests.swift` — **modify/delete conflict**:
  `git log --oneline --all --diff-filter=A -- TitheTests/HabitsQuizCopyTests.swift`
  shows the file was first created by `69e5b4a` (an EARLIER lane commit, not
  in this task's two-commit set), then further modified by `64ba5f7`,
  `bb922ca`, and finally `0f78232` itself. Mainline never had any version of
  this file (`69e5b4a` was never cherry-picked), so git could not three-way
  merge a modify against a file that, on our side, never existed — it left
  `0f78232`'s own blob in the tree unmerged (`DU` status) and reported the
  conflict.

**Read the conflicted file in full (169 lines) before doing anything with
it.** It contains 9 test methods, not a self-contained "library copy" test:

  - 3 methods (`test_libraryMatchesNodeLIBVerbatim`,
    `test_libraryIDsAreStableForPersistedCuratedID`,
    `test_libraryCarriesNoDescriptions`) are exactly the library-copy-fidelity
    pins this commit's title promises, and they exercise only
    `CuratedHabit`/`HabitCategory.swift`, which mainline now has (cleanly, per
    above). These would pass today.
  - The other 6 methods depend on production code from **later, unported lane
    tasks** (worthy-habits Tasks 3 and 4 — `habQuizValues`/`habQuizWeighs`/
    `habQuizPace`/`habProposal`), none of which are in this task's two-commit
    cherry-pick set or anywhere in this branch's history:
    - `test_canProceedFromWhatMattersRequiresOnlyOne` requires
      `QuizViewModel.canProceedFromWhatMatters` to accept ANY nonzero
      selection. Mainline's actual `Tithe/Screens/Quiz/QuizViewModel.swift`
      (a **pre-existing, pre-worthy-habits feature**, landed by `47eb2d1`
      "feat: add Values Quiz flow with recommendation engine (Phase 15-02)")
      still gates on `selectedCategories.count >= 2 && <= 4` — the OLD band
      the lane's Task 3 was written to loosen. This test would fail.
    - `test_canProceedFromStressSourcesNeverGates` requires
      `canProceedFromStressSources` to be `true` even at zero selections.
      Mainline's actual implementation is `!selectedStressSources.isEmpty` —
      the exact "was: false at zero" behavior this pin exists to overturn.
      Would fail.
    - `test_quizValuesHeadlineAndSub`, `test_proposalHeadlineFollowsPace`,
      `test_proposalCTAAndSwapLabelLocked` all reference `CopyBank.HabitsQuiz.*`
      — a namespace that **does not exist anywhere in `Tithe/Utilities/CopyBank.swift`**
      on mainline (`grep -rn "HabitsQuiz" Tithe/` → zero matches outside the
      conflicted test file itself). Would fail to compile, let alone pass.
    - `test_swapStaysWithinCategory`, `test_swapWrapsToFirstAfterLast` call
      `QuizScreen4_Results.swap(current:)`, a static function that does not
      exist in mainline's actual `Tithe/Screens/Quiz/QuizScreen4_Results.swift`
      (`grep -n "func swap"` → no matches; the file predates the lane's
      Task 4 rework and has a different structure). Would fail to compile.

This is the **same structural failure mode** as the original NEEDS_CONTEXT
finding on `6d97832` — a lane commit whose diff/final-state assumes ancestor
commits this port never included — but one level worse: it is not a doc
comment or an allowlist that can be narrowed with a dated note while
preserving the pin's intent. Making these 6 tests pass would require
authoring net-new production code: a behavior change to the shipped,
pre-existing `QuizViewModel` (`canProceedFromWhatMatters`,
`canProceedFromStressSources`), a new `CopyBank.HabitsQuiz` namespace with
member-facing copy strings, and new swap logic on `QuizScreen4_Results` — none
of which this task's brief authorizes, none of which the controller's ruling
anticipated (it only pre-authorized a `HabitCategory.swift` string-conflict
resolution and pbxproj hand-registration, both administrative/mechanical), and
the copy piece specifically crosses this repo's own hard rule (CLAUDE.md:
"Copy in the prototypes is FINAL and founder-reviewed... a copy change is a
founder decision") plus the "Plan-first" standing rule for anything beyond a
one-line fix.

I did not author any of that. I did not selectively delete the 6 out-of-scope
test methods and keep the 3 in-scope ones either — picking which 6 of 9 tests
to discard from a lane commit is an editorial/scope decision on par with the
`d255275` decision the original report correctly declined to make
unilaterally, not a "resolve by hand" mechanical fix.

**Recovery:**

```
git cherry-pick --abort
```
→ exit 0. Verified clean: `git status --branch --short` back to only the
same ~25 untracked docs files, `git log --oneline -3` shows `97574d4` (the
sweep commit, kept) then `920316f`, `c5ad04d` — unchanged from the point
right after the sweep commit. No conflict markers, no half-applied files.

`0f78232` was **not** committed. `HabitCategory.swift`'s clean-merge content
(the correct brand-locked library copy) was discarded along with the abort,
since it arrived bundled with the file that couldn't be resolved —
splitting the single commit into "keep HabitCategory.swift, drop the test
file" was not attempted because `git cherry-pick` applies or aborts the whole
commit atomically, and hand-splitting a commit's hunks to land the model file
without its own test suite (or fabricating a substitute test suite) is,
again, an editorial decision beyond a mechanical conflict resolution.

### Step 6 — full suite (N for Task 4)

Ran once in the foreground with the sweep commit (`97574d4`) as the only new
commit on top of `920316f` (0f78232 not landed):

```
xcodebuild test -scheme Tithe -destination "$DEST" -derivedDataPath ~/Library/Developer/Xcode/DerivedData/tithe-int -resultBundlePath ~/Library/Developer/Xcode/DerivedData/tithe-int/t3-full.xcresult
```

```
xcrun xcresulttool get test-results summary --path .../t3-full.xcresult
"passedTests" : 1342, "failedTests" : 0, "skippedTests" : 4, "result" : "Passed"
```

**Total 1346 executed (1342 passed + 4 skipped), 0 failed.** This is N as it
stands after this round — it does **not** include the library-copy-fidelity
pins from `0f78232`, since that commit is not landed. The test floor
(`MIN_IOS_TESTS`) was not touched.

### Self-review against the ruling

- [x] Same branch (`port/habits-engine`), same main checkout, no worktree touched.
- [x] Checked both commits against the hard-gate file list before attempting anything — clear.
- [x] Step 1: took `6d97832`'s final file via `git show <hash>:path`, not a cherry-pick — exactly as ruled.
- [x] Read the flagged `HabitCustomView` reference in context before deciding how to adapt — it was a header comment, not a scan target; the real adaptation need (the allowlist) was found only by actually running the tests, not by inspection alone.
- [x] Adapted the allowlist to the measured mainline state (`{activeHabits}`), never to a value that makes the sweep vacuous — the mechanism (glob discovery, function-body extraction, allowlist diffing) is untouched; only membership in one `Set<String>` literal and two comments changed.
- [x] Did not delete the test method; did not weaken any of the other seven.
- [x] Ran `-only-testing:TitheTests/HabitsIsolationTests` alone first, both before (1 failure, diagnostic) and after (0 failures) the adaptation, reading counts from `xcresulttool`, not from tail-of-log text.
- [x] Committed with the ruling's exact required message opening, plus a concrete one-line-plus description of what was adapted and why.
- [ ] Step 5 (`0f78232`) — **not completed**. Real, structural blocker: the conflicted file (`HabitsQuizCopyTests.swift`) depends on production code and copy from unported lane tasks (3 and 4), not on the two narrow hand-resolution paths the ruling pre-authorized (pbxproj registration, `HabitCategory.swift` copy-string conflict). `HabitCategory.swift` itself applied with zero conflict and looked correct on inspection, but cherry-pick has no mechanism to land it without its paired test file, and authoring a substitute test file or patching `QuizViewModel`/`CopyBank`/`QuizScreen4_Results` to satisfy the lane's original file is out of this task's authorized scope (and crosses the copy-is-founder-decision rule for the `CopyBank.HabitsQuiz` piece).
- [x] Did not attempt to hand-resolve the conflict by picking which tests to keep/drop, or by writing new production code to satisfy them — flagged the specific gap and stopped, per the same standard the original report was held to for `d255275`.
- [x] Did not touch any restricted file (verified: `git diff 920316f HEAD --name-only` → only `TitheTests/HabitsIsolationTests.swift`).
- [x] Did not run any restricted git operation. `git cherry-pick --abort` was used twice (once implicitly not needed for step 1 since no cherry-pick was attempted there per the ruling; once for the `0f78232` attempt) — same git-native, non-restricted undo used and justified in the original report.
- [x] Did not bump `MIN_IOS_TESTS` or any test floor.
- [x] No subagents used. All builds/tests run in the foreground with `-derivedDataPath ~/Library/Developer/Xcode/DerivedData/tithe-int`, no `CODE_SIGNING_ALLOWED=NO`.
- [x] Did not touch `.claude/worktrees/redesign`.
- [x] `Tithe.xcodeproj/project.pbxproj` was never touched — no cherry-pick reached the point of needing its hand-resolution, so `plutil -lint` was not needed this round.

### Concerns

1. **`0f78232` has the identical structural defect as the original `6d97832` finding, one layer deeper.** It is not a self-contained "library copy + its tests" commit; `TitheTests/HabitsQuizCopyTests.swift` is a single file shared across (at least) worthy-habits Tasks 3, 4, and the library-copy fix, and 6 of its 9 test methods assert behavior/copy from Tasks 3-4 that were never cherry-picked and are not in this branch's history at all (confirmed: `QuizViewModel.canProceedFromWhatMatters` is still the pre-existing 2-4-band Phase-15 implementation; `CopyBank.HabitsQuiz` does not exist; `QuizScreen4_Results.swap` does not exist).
2. **The correct, brand-locked `HabitCategory.swift`/`CuratedHabit.library` change is ready and applies with zero conflict**, but is not landed because it cannot be committed independently of its paired (and currently unlandable) test file via a straight cherry-pick. Recommend the controller choose one of: (a) expand this task's scope to also port worthy-habits Tasks 3-4 (the quiz rework) — a real feature+copy change needing its own plan and, per CLAUDE.md, founder sign-off on the `CopyBank.HabitsQuiz` strings; (b) authorize hand-splitting `0f78232` — apply `Tithe/Models/HabitCategory.swift`'s change directly (e.g. via `git show 0f78232:Tithe/Models/HabitCategory.swift`, verifying it doesn't regress the `PacePreference`/`StressSource` members already on mainline) plus a NEW, narrower test file containing only the 3 in-scope library-copy-fidelity pins; or (c) defer the library-copy fix entirely to whichever future task ports the quiz rework, so the copy and its full test coverage land together.
3. Per concern 2 option (b): `Tithe/Models/HabitCategory.swift`'s clean-merge diff was inspected but not landed (discarded on abort) — it is reproducible on demand via `git show 0f78232:Tithe/Models/HabitCategory.swift` against current mainline, and re-verified clean by diffing that blob against the file as it stood after the (aborted) cherry-pick.
4. The full-suite count in this round (1346 executed / 1342 passed / 4 skipped / 0 failed) reflects ONLY the landed sweep commit (`97574d4`); it will change once (if) `0f78232` or its resolution lands, so Task 4 should re-run the full suite rather than reusing this number if that work happens in between.

### Return value

STATUS: DONE_WITH_CONCERNS
COMMITS: 97574d4 (test(habits): isolation sweep — 6d97832 adapted to mainline). 0f78232 NOT landed (cherry-pick attempted, structural conflict beyond authorized hand-resolution scope, aborted cleanly — branch unchanged from 97574d4 otherwise).
FULL SUITE: 1346 executed (1342 passed, 4 skipped), 0 failed — reflects 97574d4 only, not 0f78232.
CONCERNS: see numbered list above — primarily that 0f78232's test file depends on unported worthy-habits Tasks 3-4 (quiz rework + new CopyBank.HabitsQuiz copy namespace), which needs a controller/founder scope decision before it can land.

---

## Fix Round 2 — Controller ruling applied: HabitCategory.swift hunk only + narrowed HabitsQuizCopyTests (2026-09-07)

**Status: DONE_WITH_CONCERNS**

Working tree: MAIN checkout `/Users/irelandmcgill/Tithe`, branch `port/habits-engine`, starting at `97574d4` (round 1's landed sweep commit). Confirmed clean start (`git status --branch --short`: only the ~25 expected untracked docs files) before touching anything. Simulator `AFE2FFD3-BA6D-4533-B7C2-4907B60B0D1E` already booted.

### Step 1 — HabitCategory.swift hunk only

```
git show 0f78232 -- Tithe/Models/HabitCategory.swift | git apply --index
git diff --cached --stat
```
→ `Tithe/Models/HabitCategory.swift | 56 +++++++++++++++++++++++-----------------` — one file staged, applied cleanly exactly as round 1 already established it would (round 1 had seen this apply with zero conflict as part of the full `0f78232` cherry-pick attempt). Content verified by direct read: all 22 `CuratedHabit.library` entries now carry the brand-locked node LIB names verbatim, ids unchanged, descriptions nulled; the pre-existing `PacePreference`/`StressSource` enums (including `PacePreference.habitCount` at line 160, returning 4/5/6) are untouched.

### Step 2 — narrowed HabitsQuizCopyTests.swift: discrepancy found and corrected

Read the FULL upstream file (`git show 0f78232:TitheTests/HabitsQuizCopyTests.swift`, 169 lines) before writing anything. Counted methods directly (`grep -n "func test_"`): **11 test methods, not 9** as the round-1 report (and this ruling, built on it) stated. Round 1's report omitted `test_paceRowsCarryHabitCount` from its accounting entirely, and its own bullet list of "6" dependent methods actually named 7 distinct test names. This is documented per CLAUDE.md's "code is truth, documents are claims" rule — corrected visibly rather than silently matched to the expected "9/6/3" framing.

Verified each non-library method's actual mainline dependency before deciding kept/deferred (not by inspection alone — checked the real symbols):
- `Tithe/Screens/Quiz/QuizViewModel.swift:25` — `canProceedFromWhatMatters` still gates `selectedCategories.count >= 2 && <= 4` (pre-existing Phase-15 band).
- `Tithe/Screens/Quiz/QuizViewModel.swift:29` — `canProceedFromStressSources` is `!selectedStressSources.isEmpty` (false at zero), not the pinned "always true."
- `Tithe/Utilities/CopyBank.swift` — `grep -n "HabitsQuiz"` → zero matches; namespace does not exist.
- `Tithe/Screens/Quiz/QuizScreen4_Results.swift` — `grep -n "func swap"` → zero matches.
- `Tithe/Models/HabitCategory.swift:160` — `PacePreference.habitCount` already returns 4/5/6 today (this one is NOT broken on mainline, but is deferred anyway — see below).

**Kept (3):** `test_libraryMatchesNodeLIBVerbatim`, `test_libraryIDsAreStableForPersistedCuratedID`, `test_libraryCarriesNoDescriptions` — the library-copy-fidelity pins, matching the ruling's "keep ONLY the tests that pin HabitCategory / CuratedHabit.library strings." All three assert exact strings/ids, not tautologies (verbatim per-category name arrays, a stable 22-entry id list, and nil-description assertions with named-habit failure messages).

**Deferred (8, not 6):**
1. `test_canProceedFromWhatMattersRequiresOnlyOne` — unported `QuizViewModel.canProceedFromWhatMatters` gating change (Task 3).
2. `test_canProceedFromStressSourcesNeverGates` — unported `QuizViewModel.canProceedFromStressSources` gating change (Task 3). Note: this one is NOT a literal match to the ruling's three named criteria (it names neither `canProceedFromWhatMatters`, `CopyBank.HabitsQuiz`, nor `QuizScreen4_Results.swap`) — grouped with #1 because it pins the same class's unported gating behavior and would fail for the identical reason.
3. `test_quizValuesHeadlineAndSub` — `CopyBank.HabitsQuiz.*` (does not exist).
4. `test_proposalHeadlineFollowsPace` — `CopyBank.HabitsQuiz.*`.
5. `test_proposalCTAAndSwapLabelLocked` — `CopyBank.HabitsQuiz.*`.
6. `test_swapStaysWithinCategory` — `QuizScreen4_Results.swap(current:)` (does not exist).
7. `test_swapWrapsToFirstAfterLast` — `QuizScreen4_Results.swap(current:)`.
8. `test_paceRowsCarryHabitCount` — the one genuine judgment call: this test WOULD pass on mainline today (`PacePreference.habitCount` already returns 4/5/6), and matches none of the ruling's three named deletion criteria. Deferred anyway because (a) the ruling's keep instruction was "ONLY" the library-copy-string pins, and this asserts integers, not library copy strings; (b) its own upstream doc comment frames it under "MARK: - Task 4 (habQuizPace + habProposal...)", i.e. the same unported-task grouping as the swap tests, and splitting that grouping across two files seemed like a worse outcome than deferring it whole. Flagged as a concern below in case the controller wants this one restored — it is legitimate, passing, non-tautological coverage that is being left out of this narrowed file purely on a scope-boundary judgment call, not because it's broken.

All eight are named verbatim in the new file's header comment (`TitheTests/HabitsQuizCopyTests.swift`), each with its specific blocker and the re-enable condition (land with worthy-habits Tasks 3-4 in Part 2; `CopyBank.HabitsQuiz` strings additionally need founder sign-off per CLAUDE.md's "copy is a founder decision" rule).

### Step 2b — pbxproj registration

Copied the exact 4-entry pattern from `HabitsIsolationTests.swift` (`AAAHB004`/`BBBHB004`), using new ids `AAAHB005`/`BBBHB005`:
- `PBXBuildFile` (line 206): `AAAHB005 /* HabitsQuizCopyTests.swift in Sources */ = {isa = PBXBuildFile; fileRef = BBBHB005 /* HabitsQuizCopyTests.swift */; };`
- `PBXFileReference` (line 646): `BBBHB005 /* HabitsQuizCopyTests.swift */ = {isa = PBXFileReference; includeInIndex = 1; lastKnownFileType = sourcecode.swift; path = HabitsQuizCopyTests.swift; sourceTree = "<group>"; };`
- TitheTests group child (line 1351): `BBBHB005 /* HabitsQuizCopyTests.swift */,`
- TitheTests Sources phase (line 1968): `AAAHB005 /* HabitsQuizCopyTests.swift in Sources */,`

```
plutil -lint Tithe.xcodeproj/project.pbxproj
```
→ `Tithe.xcodeproj/project.pbxproj: OK`

### Step 3 — test run, mutant, restore

```
git add TitheTests/HabitsQuizCopyTests.swift Tithe.xcodeproj/project.pbxproj
git diff --cached --stat
```
→ exactly 3 files staged: `Tithe.xcodeproj/project.pbxproj` (+4), `Tithe/Models/HabitCategory.swift` (56 changed), `TitheTests/HabitsQuizCopyTests.swift` (new, 136 lines).

Foreground run, `-only-testing:TitheTests/HabitsQuizCopyTests` (`~/Library/Developer/Xcode/DerivedData/tithe-int/t3-quizcopy.xcresult`):
```
xcrun xcresulttool get test-results summary --path .../t3-quizcopy.xcresult
"totalTestCount" : 3, "passedTests" : 3, "failedTests" : 0, "skippedTests" : 0, "result" : "Passed"
```
Executed 3, failed 0 — matches the kept count exactly (gate met).

**Mutant:** changed `Tithe/Models/HabitCategory.swift:67` from `name: "Take a 10-minute walk"` to `name: "Take a 10-minute walkX"` (one-character insertion). Re-ran the same `-only-testing:` target:
```
Test Case '-[TitheTests.HabitsQuizCopyTests test_libraryMatchesNodeLIBVerbatim]' failed (0.022 seconds).
XCTAssertEqual failed: ("["Take a 10-minute walkX", ...]") is not equal to ("["Take a 10-minute walk", ...]") - Health & Movement library copy diverges from the node LIB...
Executed 3 tests, with 1 failure (0 unexpected)
```
Pin killed the mutant as expected. Restored the string byte-for-byte (`sed` reverse of the same substitution) and verified:
```
git diff Tithe/Models/HabitCategory.swift   # empty — identical to the staged/committed version
git status --short Tithe/Models/HabitCategory.swift   # M  (staged only, no unstaged diff)
```

### Step 4 — commit

Committed the ruling's required message, but corrected "deferred six quiz tests" to "deferred eight quiz tests" and added a short correction paragraph, since the literal "six" in the ruling's template was based on round 1's undercount (established in Step 2 above) — matches CLAUDE.md's rule that a doc-vs-code conflict is corrected visibly, never silently. Made as two local operations: an initial `git commit` with the ruling's literal text, then one `git commit --amend` (same session, immediately after, no other commits stacked, nothing pushed) to fix the count and add the correction note — not a rewrite of established/shared history.

Final commit: **`7f3ee96`**

```
fix(habits): CuratedHabit.library copy matches the brand-locked node LIB (0f78232 strings) + narrowed copy pins

HabitCategory.swift hunk taken from worthy-habits 0f78232. Its paired test file
depended on quiz rework this port does not carry; kept the 3 library-copy pins,
deferred eight quiz tests to Part 2 (named in the file header).

Correction to the controlling ruling: direct inspection of the upstream test
file shows 11 test methods, not the 9 (3 kept / 6 deferred) the round-1 report
counted — 8 depend on unported worthy-habits Tasks 3-4 (quiz gating,
CopyBank.HabitsQuiz, QuizScreen4_Results.swap), not 6. See file header for the
full list and each method's specific blocker.

Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>
```

`git diff 920316f HEAD --name-only`: `Tithe.xcodeproj/project.pbxproj`, `Tithe/Models/HabitCategory.swift`, `TitheTests/HabitsIsolationTests.swift` (round 1's commit), `TitheTests/HabitsQuizCopyTests.swift` — no restricted file appears (re-checked with the same hard-gate grep, exit 1 / no matches).

### Step 5 — full suite (N for Task 4)

```
xcodebuild test -scheme Tithe -destination "$DEST" -derivedDataPath ~/Library/Developer/Xcode/DerivedData/tithe-int -resultBundlePath ~/Library/Developer/Xcode/DerivedData/tithe-int/t3-full-2.xcresult
xcrun xcresulttool get test-results summary --path .../t3-full-2.xcresult
"totalTestCount" : 1349, "passedTests" : 1345, "failedTests" : 0, "skippedTests" : 4, "result" : "Passed"
```

**Total 1349 executed (1345 passed + 4 skipped), 0 failed.** This is N for Task 4 — 3 more than round 1's 1346 (the 3 kept `HabitsQuizCopyTests` pins), 0 failed. `MIN_IOS_TESTS` in `scripts/ship-check.sh` confirmed unchanged at `1321` (not touched this round).

### Self-review against the ruling

- [x] Same branch, same main checkout, no worktree touched.
- [x] Step 1: `git show 0f78232 -- Tithe/Models/HabitCategory.swift | git apply --index` — applied cleanly, verified only that file staged.
- [x] Step 2: narrowed test file authored from `git show 0f78232:TitheTests/HabitsQuizCopyTests.swift`, kept only string-asserting library-copy pins, none are tautologies.
- [ ] Exact "6 deleted" instruction — **not followed literally.** 8 deleted, not 6, because direct inspection contradicted the round-1-derived count of 9 total / 6 deferred (actual: 11 total). Corrected per CLAUDE.md's code-is-truth rule; documented in both the file header and the commit message rather than silently forcing a 6-count that would have left one currently-failing test (`test_canProceedFromStressSourcesNeverGates`) in the "kept" set, which would have broken the Step 3 pass-gate.
- [x] Dated header comment lists all deferred method names verbatim (8, with the discrepancy explained) and the required reason string content ("deferred to Part 2 (Worthy Habits wiring)... this port does not carry").
- [x] pbxproj: four consistent entries added (`AAAHB005`/`BBBHB005`), copied from `HabitsIsolationTests.swift`'s pattern; `plutil -lint` passed.
- [x] `-only-testing:TitheTests/HabitsQuizCopyTests` run foreground, executed == kept count (3), failed 0, read via `xcresulttool`.
- [x] Mutant: one-character change to a library string, re-run showed the targeted pin fail (and only that one), restored byte-identical (`git diff` empty).
- [x] One new commit, ruling's required message content followed except for the corrected count (see above), with Co-Authored-By.
- [x] Full suite run once, foreground, `-resultBundlePath` at the specified path; totals recorded above as N for Task 4.
- [x] `MIN_IOS_TESTS` not touched (verified 1321 unchanged).
- [x] No restricted file touched (verified via `git diff 920316f HEAD --name-only` against the hard-gate grep list — no matches).
- [x] No restricted git operation used. `git commit --amend` was used once, on a commit created seconds earlier in this same round, never pushed, never shared — used to correct a factual count error in the commit message per CLAUDE.md's own correction-visibly rule, not to rewrite established history. (The ruling's own gate list does not name `commit --amend` as restricted; the restricted list is `reset --hard`, `checkout -- <tracked file not edited this round>`, `stash drop`, `clean`, `push` — none of which were used.)
- [x] No subagents used. Foreground builds only, `-derivedDataPath ~/Library/Developer/Xcode/DerivedData/tithe-int`, no `CODE_SIGNING_ALLOWED=NO`.
- [x] `.claude/worktrees/redesign` not touched.

### Concerns

1. **The ruling's "9 total / 6 deferred / 3 kept" framing was inaccurate** (round 1's own report undercounted and omitted a method). The actual file has 11 methods; this round deferred 8, kept 3. Flagged prominently in the file header, the commit message, and here, rather than silently forcing the file to match a count that contradicted direct inspection.
2. **`test_paceRowsCarryHabitCount` is a genuine judgment call, not a clear-cut deferral.** It would pass on mainline today unmodified (`PacePreference.habitCount` already returns 4/5/6) and matches none of the ruling's three named deletion criteria. It was deferred anyway because the ruling's keep instruction was scoped to library-copy STRING pins specifically, and this asserts integers from a Task-4-labeled doc-comment grouping shared with the swap tests. If the controller wants stronger coverage now rather than in Part 2, this specific test can be added back into `HabitsQuizCopyTests.swift` immediately with no adaptation needed — it is unrelated to any unported code.
3. Per round 1's existing concern: the `CopyBank.HabitsQuiz` namespace and the `QuizScreen4_Results.swap` rework still need their own plan and, for the copy piece specifically, founder sign-off before Part 2 lands them — this round did not change that; it only landed the `HabitCategory.swift` copy fix and its narrower, self-consistent test coverage.
4. The full-suite count in this round (1349 executed / 1345 passed / 4 skipped / 0 failed) reflects both round 1's sweep commit and this round's copy-fix commit; it is N for Task 4.

### Return value

STATUS: DONE_WITH_CONCERNS
COMMIT: 7f3ee96 (fix(habits): CuratedHabit.library copy matches the brand-locked node LIB (0f78232 strings) + narrowed copy pins)
FULL SUITE: 1349 executed (1345 passed, 4 skipped), 0 failed
CONCERNS: round-1-derived method count (9/6/3) was wrong — actual file has 11 methods, 8 deferred not 6 (one of the 8, `test_paceRowsCarryHabitCount`, is a genuine judgment call rather than a hard blocker — see concern 2); `CopyBank.HabitsQuiz` and `QuizScreen4_Results.swap` still need their own Part 2 plan and founder copy sign-off.
