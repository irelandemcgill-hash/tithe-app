# Part 1 fix wave — report

**Date:** 2026-09-07
**Work order:** `.planning/redesign/integration-part1-review.md` §8, as amended by the four
controller rulings at the tail of `.superpowers/sdd/2026-09-07-redesign-integration-part1/progress.md`.
**Branches written:** `redesign-2026-09` (worktree `.claude/worktrees/redesign`, 8 commits,
`01f6a0d` → `7373215`) and `port/ship-check-split` (main checkout `/Users/irelandmcgill/Tithe`,
2 commits from `ui-ux-audit-polish` @ `6e591ff` → `91b8775`, **stopped for the controller's
fast-forward — not switched, not merged, not pushed**).
**Status: COMPLETE.** All seven §8 items done. Both ship-checks exit 0. No restricted git op
was performed; no gated file was touched on either branch (`git diff --name-only` over each
range is reproduced in §9 below).

---

## Item 1 — HIGH-1: the Release-boundary pin exempted unfenced `#Preview` blocks

**What changed.** `TitheTests/ReleaseFixtureBoundaryPinTests.swift`. The `inPreview` branch
`continue`d before `debugDepth` was consulted, so a `ScreenFixtures.` reference inside ANY
`#Preview` was exempt whether or not the preview sat in a `#if DEBUG` fence.

The review's literal prescription — "move `if debugDepth > 0 { continue }` above the
`if inPreview { … }` block" — **does not by itself fix it**, and I did not implement it that
way. Two defects in the one-line form, both verified by reading the loop:

1. With the reorder alone, an unfenced preview still reaches `if inPreview { …; continue }`
   and is still exempt. The exemption the finding is about survives.
2. With the reorder, a preview *inside* a fence never runs its brace accounting (the
   `debugDepth` guard `continue`s first), so `inPreview` is left stale past the closing
   `#endif` and would swallow the next real code lines.

Implemented to the finding's stated intent instead: the preview machinery is removed
outright. The exemptions are now exactly the two things that cannot reach the Release
compiler — a `#if DEBUG` region (which may of course contain a `#Preview`) and a comment.
`offendingLines(in:)` is `TitheTests/ReleaseFixtureBoundaryPinTests.swift:49-65`; the
`#if DEBUG` check is first at `:60`. Doc comment updated at `:8-10` and `:24-31`
(the second block records why the exemption existed and what disproved it).

`test_sweepDetectsAPlantedOffender` (`:84-100`) EXTENDED in place — five planted shapes now,
not four: the plain default, the wrapped default, a comment (exempt), an **unfenced
`#Preview` naming `ScreenFixtures.`** (asserted reported), and a **fenced `#Preview`**
(asserted exempt). Expected offenders `[1, 2, 5]`.

**Covering test / counts.** `test_noScreenFixturesReferencesOutsideDebug` and
`test_sweepDetectsAPlantedOffender`. In the targeted run: `ReleaseFixtureBoundaryPinTests`
**2 executed, 0 failed**. The real sweep still reports `[]` — all 11 files with live
references were fenced by `67ab8d2`.

**Mutant (named: M1, "unfenced preview reads a fixture").** Appended
`#Preview("mutantM1") { Text(ScreenFixtures.dateLabel) }` to
`Tithe/Screens/Redesign/HabitsScreens.swift` — a file whose five existing previews are
all unfenced, i.e. exactly the 40-file class the review counted. Result: **killed**
`test_noScreenFixturesReferencesOutsideDebug` —
`XCTAssertEqual failed: ("["HabitsScreens.swift:1273"]") is not equal to ("[]")` —
2 executed, 1 failed. Restored and shasum-verified:
`e08624a052f70e99000792015dbef9630e960c093306d6dc2ac9957cc0bae891`, `git status` clean
for that path.

**Commit.** `6d3c8c5` on `redesign-2026-09`. No floor change (test extended, not added).

---

## Item 2 — HIGH-2: the isolation sweep did not walk the redesign's Community surface

**What changed.** `TitheTests/HabitsIsolationTests.swift`. Fifth predicate added at
`:467-480` (`redesignCommunitySurface`): every `.swift` under `Tithe/Screens/Redesign/` or
`Tithe/Components/Redesign/` whose FILENAME contains `Community`. Folded into the dedup at
`:488`. Name-scoped rather than directory-scoped, per the review's own reasoning —
`HabitsScreens.swift` renders habit names as the author surface and would fail a
whole-directory sweep while being entirely correct.

`test_discoveredTargetsIncludeTheKnownCommunityAndTelemetryFiles` now asserts
`Tithe/Screens/Redesign/CommunityScreen.swift` is discovered (`:234-236`). Header coverage
note extended at `:41-54` with the predicate, the merge that made it necessary, and why it
is name-scoped.

**Covering test / counts.** `test_customHabitFieldNeverLeavesAuthorSurface` (now opens the
file) and `test_discoveredTargetsIncludeTheKnownCommunityAndTelemetryFiles`. Targeted run:
`HabitsIsolationTests` **8 executed, 0 failed** — the widened sweep is clean on the tree as
it stands (zero `.name` in the redesign `CommunityScreen.swift`, re-grepped).

**Mutant (named: M2, "member name leaks through displayName").** Planted a `.name` read in
`CommunityScreen.Copy.displayName(_:)` (a local `struct LeakedHabit { let name: String }`
returned via `.name`; the first attempt using a real `HabitRecord` initialiser failed to
compile and was discarded rather than reported). Result: **killed**
`test_customHabitFieldNeverLeavesAuthorSurface` —
`Tithe/Screens/Redesign/CommunityScreen.swift references `.name`` — 8 executed, 1 failed,
and note the failure names the file **by path**, which is the proof the new predicate is
what opened it. Restored and shasum-verified:
`3b3b8ad952bd0f2646737c7dc09e2695e783b94ae80877b9029549d49aa06f33`, `git status` clean.

**Commit.** `32ae213` on `redesign-2026-09`. No floor change (no method added).

---

## Item 3 — MEDIUM-1: the fitness proposal's apply command does not apply

**Re-measured, not carried.** On `ui-ux-audit-polish` @ `6e591ff`,
`git apply --check .planning/proposals/2026-09-fitness-single-unit.patch`:

```
error: patch failed: Tithe.xcodeproj/project.pbxproj:10
error: patch failed: Tithe/Utilities/CopyBank.swift:2569
error: TitheTests/OnboardingRedesignCopyTests.swift: No such file or directory
```

and `git branch --contains 739344ac9699b844f8894dcb9094670945ef79c0` → `onboarding-redesign`
(so the cherry-pick path is live).

**What changed.** `.planning/proposals/2026-09-fitness-single-unit.md` §"Apply command":
`git cherry-pick 739344ac9699b844f8894dcb9094670945ef79c0` is promoted to the primary
instruction under a dated CORRECTION block quoting the three errors and naming the third as
structural (a missing test file, so no fuzz or 3-way rescues it). The old `git apply` line
is kept and marked SUPERSEDED rather than deleted, per CLAUDE.md's visible-correction rule,
with a note that the `.patch` remains useful as a readable capture.

**Covering test.** None — documentation. Verification is the two measurements above.

**Commits.** `91b8775` on `port/ship-check-split` (mainline's copy) and `4215203` on
`redesign-2026-09` (mirror). The two copies were byte-identical before the change (verified
by diffing both against their respective HEAD blobs) and the corrected files are
byte-identical after it (the mainline file was copied over).

---

## Item 4 — MEDIUM-2: the `habitsService` seam (implemented, per the controller ruling)

Not the review's "write-only" disposition — the controller ruled the seam OPEN.

**What changed.** `Tithe/TitheApp.swift`:
- `:747` — `.environmentObject(habitsService)` attached to `DebugScreenRouter(node: node)`
  inside the `#if DEBUG` branch, with a comment naming it as the Part 2 Home seam.
- `:594-600` — the withholding comment ("the `#if DEBUG` DebugScreenRouter branch above
  deliberately does NOT receive it") deleted and replaced by one that names the seam and
  the ruling. The tab shell's own injection at `:601` is unchanged.

Same `@StateObject`, one object. Additive: no boot-gate change, and the `#else` branch is
untouched — `testTitheAppRouterCallSiteIsFencedWithAMatchingReleaseFallback` still passes,
so a Release `Group` body is still exactly `gatedRootContent`.

`.planning/redesign/part2-entry-notes.md` (new) records the decision in one section for
Part 2's Home plan: it builds `RedesignHomeContent` from `HabitsService` through this seam
rather than constructing the content above the router, and it carries forward the two
related §9 obligations (`homeContent(for:)` must vary by state; the allowlist re-widen).

**Pin.** Extended the existing router pin file:
`TitheTests/DebugScreenRouterPinTests.swift:355`,
`testTitheAppRouterBranchCarriesTheHabitsServiceSeam` — a source scan asserting the modifier
chain between `DebugScreenRouter(node: node)` and the `#else` carries
`.environmentObject(habitsService)`. Source-scan deliberately: no router screen consumes the
object today, so **nothing at runtime would fail** if the modifier were dropped. This pin is
the only thing that would notice.

**Covering test / counts.** Targeted run: `DebugScreenRouterPinTests` **18 executed,
0 failed** (17 before this dispatch).

**Mutant (named: M3, "seam quietly dropped").** Deleted
`.environmentObject(habitsService)` from the router's modifier chain. Result: **killed**
`testTitheAppRouterBranchCarriesTheHabitsServiceSeam` and nothing else — 18 executed,
1 failed, the other 17 passing, which is the sharpness check. Restored and shasum-verified:
`38125002547dfe33ddc2d8e0849ccefdc499f9b7f56c56e0882975feceadc142`.

**0-px proof — per node, with the byte-identical count (T8 corrected standard).** The eight
Home nodes are the eight `RedesignHomeScreen` router call sites, i.e. the surface this seam
feeds: `homeFailure`, `obOutstanding`, `obDayTen`, `homeActive`, `obVerified`, `homeEmpty`,
`homeUnreadable`, `homeActiveBound` (`Tithe/Debug/DebugScreenRouter.swift:486, 493, 500,
508, 538, 545, 552, 711` — enumerated by grepping the call sites, not assumed from the node
list, which is why `homeIdle` is not among them: it routes to `HomeIdleScreen`, a different
view). Captured on `tithe-redesign-p10-sim` from a Debug build of the tree WITHOUT the
change (`git show HEAD:Tithe/TitheApp.swift` restored to the working tree, rebuilt,
installed, eight `simctl launch --args -titheScreen <node>` at a 4s settle) and again from
the same tree WITH it:

| Node | pre / post sha256 | verdict |
|---|---|---|
| homeFailure | `5a4bb85e…aa65` | byte-identical |
| obOutstanding | `3d8aabf1…bd1e` | byte-identical |
| obDayTen | `5d3b003e…fec6` | byte-identical |
| homeActive | `02a9e771…a228` | byte-identical |
| obVerified | `19c841b5…42f4` | byte-identical |
| homeEmpty | `bb5c4b0f…7783` | byte-identical |
| homeUnreadable | `e89bc018…e645` | byte-identical |
| homeActiveBound | `ea86a864…9839` | byte-identical |

**8 of 8 byte-identical** (`cmp` per node as well as matching sha256). 0 differing pixels.
As expected: the router's screens ignore the object today.

**Commit.** `cd66ae9` on `redesign-2026-09`. +1 test method → floor bumped separately
(item 8 below).

---

## Item 5 — MEDIUM-3: restate the `#Preview` fencing ruling

**What changed.** `.planning/redesign/progress.md` (the TRACKED ledger, per the controller
ruling) gains a dated `## CORRECTION 2026-09-07` section at the tail. It states the measured
fact (11 of 51 files fenced), quotes the rule exactly as review §8.5 words it —

> A `#Preview` that references `ScreenFixtures` — or any other `#if DEBUG`-only symbol —
> must itself be fenced in `#if DEBUG … #endif`. An unfenced `#Preview` over Release-safe
> symbols is fine.

— explains why the fence is a compile boundary and not a style preference (previews DO
compile in Release; Task 1 failed with ~20 errors until 11 files were wrapped), and records
that the SDD-ledger line it supersedes is **superseded, not deleted**. It also points at
`6d3c8c5` as the thing that now enforces exactly this rule.

**Covering test.** Indirectly, `test_noScreenFixturesReferencesOutsideDebug` — after item 1
the pin enforces precisely the restated rule, which is the point of pairing them.

**Commit.** `ca7c6fb` on `redesign-2026-09`.

---

## Item 6 — MEDIUM-5: split `scripts/ship-check.sh`, both branches, same shape

**What changed, on each branch.** The append-only floor-history comment ledger moves to a
new `scripts/ship-check-history.md`, verbatim, `#` prefixes stripped. The script keeps a
16-line pointer comment naming the new file and the bump procedure, then the two floor
assignments, then every executable line unchanged.

The history lived in **two** runs, not one — a large block above the floor assignments and a
second block of twelve lines BELOW them. Both are preserved, each under its own heading
("the block that stood above `MIN_IOS_TESTS`" / "…below `MIN_BACKEND_TESTS`"), so any line
can still be mapped back to where it lived. Missing the second block would have deleted
history silently.

| Branch | script before | script after | history file |
|---|---|---|---|
| `redesign-2026-09` | 1682 lines | **154** | 1572 lines |
| `port/ship-check-split` | 1300 lines | **154** | 1190 lines |

**Behaviour unchanged — verified, not asserted.** On each branch:
`diff <(git show HEAD:scripts/ship-check.sh | grep -v '^#') <(grep -v '^#' scripts/ship-check.sh)`
is **EMPTY** — every executable line byte-identical. `bash -n` clean on both. Same floors
(1865 at the time of the split on redesign, later 1866; 1377 on mainline), same
`MIN_BACKEND_TESTS=104`, same simulator/DerivedData defaults and overrides, same three
stages, same amount-clamp guard, same verdict text and exit codes.

**Same shape on both branches — verified.** `diff` of the two scripts with the floor number
and the two size figures normalised out is empty: the files differ only in `MIN_IOS_TESTS`
and the two line counts the pointer comment quotes. The next merge of this file is a
one-line conflict at worst.

**Covering test.** The gate runs themselves (§8).

**Commits.** `e9041c7` on `redesign-2026-09`; `40680b3` on `port/ship-check-split`.

---

## Item 7 — LOW-1: name the eight trimmed audit-store tests

**What changed.** `TitheTests/AuditResultStoreTests.swift:244` — the port note is extended
from a category description to all eight method names, each with the `AuditFlowView.swift`
symbol it needs, matching the standard `HabitsQuizCopyTests.swift:25-64` already holds. The
eight were enumerated by diffing this file's method list against the upstream
`32af1e7:TitheTests/AuditResultStoreTests.swift` (26 methods there, 18 here), not from the
commit message's claim:

`testNotedEchoLineForASingleWant`, `…ForTwoWantsJoinsWithAnd`,
`…ForThreeWantsUsesCommasAndAFinalAnd`, `…ForAllFourWants`, `…IsNeutralWhenWantsIsEmpty`,
`…OrderIsWhateverItIsHandedNotResorted` (all need `AuditFlowView.notedEchoLine(for:)`; #4
also needs `AuditContent.wants`); `testNormalizedVerdictsDropsEntriesForDeselectedPlatforms`
(needs `AuditFlowView.normalizedVerdicts(_:selectedPlatforms:)`);
`testPlatformVerdictCodesArePinnedToTheirRawValues` (needs the `AuditVerdict` enum).

Verified by grep rather than assumed: `Tithe/Screens/AuditFlowView.swift` declares
`enum AuditContent` at `:330` but no `wants`, no `notedEchoLine`, no `normalizedVerdicts`,
and no `AuditVerdict` type exists anywhere under `Tithe/` — so all eight would fail to
COMPILE, not merely fail. The note also names the one real coverage hole of the eight:
without #8 the verdict raw values are unfrozen while the field round-trips, so a rename
would re-label saved verdicts with no error and no migration.

**Covering test / counts.** `AuditResultStoreTests` **18 executed, 0 failed** in the
targeted run (doc comment only — the count is the control, not the proof).

**Commit.** `86c493f` on `redesign-2026-09`. No floor change.

---

## 8. Suite totals, floors, and the two gate runs

### Targeted run (all four touched test classes, before the mutants)

`xcodebuild test` with four `-only-testing:` selectors, DerivedData
`tithe-redesign-polish`, destination `id=23488B64-3DF9-4381-A8D9-678B29E32A29`.
`xcrun xcresulttool get test-results summary`: **46 total, 46 passed, 0 failed, 0 skipped**,
`result: Passed`. 46 = 18 `AuditResultStoreTests` + 18 `DebugScreenRouterPinTests` +
8 `HabitsIsolationTests` + 2 `ReleaseFixtureBoundaryPinTests` — a non-zero executed count
per class, so no `-only-testing:` selector silently matched nothing.

### Full suite — `redesign-2026-09`

Tree at `4215203` (all seven fix commits, before the floor bump). Same lane and destination.
`xcrun xcresulttool get test-results summary`:
**1866 total, 1862 passed, 4 skipped, 0 failed**, `result: Passed`.

Floor arithmetic: 1865 + 1 = **1866**, exact. The +1 is the single new test METHOD
(`testTitheAppRouterBranchCarriesTheHabitsServiceSeam`); items 1, 2 and 7 added none —
item 1 extended an existing method in place, item 2 added a predicate and an assertion
inside existing methods, item 7 was a comment.

`MIN_IOS_TESTS` 1865 → **1866** in its own `chore(gate):` commit `7373215`, with the history
entry appended to `scripts/ship-check-history.md` in that same commit — the procedure the
split wrote down, exercised once. `MIN_BACKEND_TESTS` unchanged at 104.

### Full suite — `port/ship-check-split`

No test file was touched on that branch. Floor stays **1377**, re-confirmed by the gate run
below (1377 executed). No `chore(gate):` commit there, correctly.

### `scripts/ship-check.sh` — one run per branch, foreground, after the split

**`redesign-2026-09` @ `7373215`** — `TITHE_SIM=tithe-redesign-p10-sim`,
`TITHE_DD=…/tithe-redesign-polish`. **Exit 0.**

```
=== iOS tests (tithe-redesign-p10-sim) ===
	 Executed 1866 tests, with 4 tests skipped and 0 failures (0 unexpected) in 26.940 (27.683) seconds
=== Backend tests ===
Tests:       104 passed, 104 total
=== Release build ===        (no error lines)
=== VERDICT ===
PASS — automated invariants hold. Now walk .planning/PRE-SHIP-CHECKLIST.md.
```

**`port/ship-check-split` @ `91b8775`** — `TITHE_SIM=tithe-int-sim` (UDID
`AFE2FFD3-BA6D-4533-B7C2-4907B60B0D1E`), `TITHE_DD=…/tithe-int`. **Exit 0.**

```
=== iOS tests (tithe-int-sim) ===
	 Executed 1377 tests, with 4 tests skipped and 0 failures (0 unexpected) in 22.676 (23.019) seconds
=== Backend tests ===
Tests:       104 passed, 104 total
=== Release build ===        (no error lines)
=== VERDICT ===
PASS — automated invariants hold. Now walk .planning/PRE-SHIP-CHECKLIST.md.
```

`TITHE_DD` is set per lane deliberately: the script's default is a single shared
`tithe-shipcheck` path, and running both branches through it back to back is exactly the
cross-checkout contamination the script's own header comment says that isolation exists to
prevent. `TITHE_DD` is the script's supported override and changes no check.

---

## 9. Hard gates and constraints

- **No gated file touched.** `git diff --name-only` over each range:
  - `redesign-2026-09` `01f6a0d..7373215` — 10 files:
    `.planning/proposals/2026-09-fitness-single-unit.md`,
    `.planning/redesign/part2-entry-notes.md`, `.planning/redesign/progress.md`,
    `Tithe/TitheApp.swift`, `TitheTests/AuditResultStoreTests.swift`,
    `TitheTests/DebugScreenRouterPinTests.swift`, `TitheTests/HabitsIsolationTests.swift`,
    `TitheTests/ReleaseFixtureBoundaryPinTests.swift`, `scripts/ship-check-history.md`,
    `scripts/ship-check.sh`.
  - `port/ship-check-split` `6e591ff..91b8775` — 3 files:
    `.planning/proposals/2026-09-fitness-single-unit.md`, `scripts/ship-check-history.md`,
    `scripts/ship-check.sh`.
  No `SessionService.swift`, `ConsequenceService.swift`, `ConsequenceRecord.swift`,
  `FitnessExitDecisionView.swift`, `ConsequenceConfirmationView.swift`, no Dwolla / Plaid /
  StoreKit / settlement file, no `CopyBank.swift`, no pledge, no shipped engine.
- **No restricted git op.** No `reset --hard`, no `checkout -- <tracked file>`, no
  `stash drop`, no `clean`, no `push`. Mutants and the 0-px pre-build were restored by
  copying a scratchpad snapshot back over the file and verifying the sha256, precisely so no
  `git checkout --` was needed.
- **No deploy.** Nothing Firestore-related was run or changed.
- **No push, no merge, no switch off `port/ship-check-split`.** The main checkout is left
  ON `port/ship-check-split` @ `91b8775` for the controller's fast-forward, as instructed.
  Its ~24 untracked docs files are untouched.
- **`CODE_SIGNING_ALLOWED=NO` never used.**
- **Commit trailers.** All ten commits end
  `Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>`.
- **No subagents.**

---

## 10. Concerns

1. **The review's one-line prescription for HIGH-1 was wrong and I did not follow it.**
   Detailed in item 1. Moving the `debugDepth` guard above the `inPreview` block leaves the
   exemption in place AND breaks brace accounting inside fences. I implemented the stated
   intent instead — the exemption is deleted. If the controller wanted the literal edit,
   this needs re-deciding; the literal edit does not close the finding.

2. **The redesign worktree had no `backend/functions/node_modules`.** The first ship-check
   attempt failed with `sh: jest: command not found` → `backend test run exited 127`. I ran
   `npm ci` in the worktree's `backend/functions` (gitignored at `.gitignore:19`, no tracked
   file changed) and re-ran the gate clean. Worth noting because it means **no prior gate
   run on this worktree ever exercised the backend stage** — the `MIN_BACKEND_TESTS=104`
   carried onto this branch had, until now, only ever been measured on mainline (which is
   what T8's own note said). It now measures 104/104 on the redesign branch too.

3. **The seam pin is a source scan and nothing more.** `habitsService` is in the router's
   environment with no consumer. Until Part 2 reads it, the pin is the entire guarantee, and
   a source scan cannot tell a live seam from a dead modifier. That is stated in the pin's
   own doc comment and in `part2-entry-notes.md`, but it is a real limit.

4. **HIGH-2's predicate is name-scoped, so it is add-proof only for files named
   `*Community*`.** A future redesign file that renders a Community feed under a different
   name (`FeedScreen.swift`, `MomentsScreen.swift`) would be outside the sweep again. The
   review chose this scoping deliberately and I kept it, but the blind spot is narrower, not
   gone. The durable fix is a whole-directory sweep with a per-file author-surface allowlist;
   that is a bigger change than this dispatch's remit.

5. **`ship-check-history.md` is not itself gated.** The split makes the bump procedure a
   two-file discipline (number in the script, entry in the doc). Nothing enforces that the
   entry gets written — a future `chore(gate):` could bump the number and skip the history.
   The pointer comment says to do both; that is all that holds it.

6. **Both proposals remain founder-gated and unapplied**, and item 3 only fixed how to apply
   the fitness one. Review §9's rulings 1 and 2 are untouched by this dispatch.

7. **Item 6 was done on mainline via `port/ship-check-split` and STOPS there**, per the
   ruling. Until the controller fast-forwards `ui-ux-audit-polish`, the two branches' copies
   of `ship-check.sh` are the split shape on `port/ship-check-split` and `redesign-2026-09`
   but the 1300-line shape on `ui-ux-audit-polish` itself.
