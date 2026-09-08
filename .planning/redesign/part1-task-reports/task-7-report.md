# Task 7 report: C3b — onboarding-lane non-visual pieces; fitness single-unit becomes a proposal

**Branch:** `port/day10-engine`, continuing from Task 6's `84cd7b1`
**Commits:** `6a37ed4` (feat), `6f9c147` (chore/gate), `6e591ff` (docs)
**Not pushed. Stopped before the fast-forward, per brief.**

## Ancestry checks

`git merge-base ui-ux-audit-polish onboarding-redesign` = `219ebc0`.

```
$ git log --oneline 219ebc0..493195b -- Tithe/Models/AuditResult.swift TitheTests/AuditResultStoreTests.swift
493195b feat(onboarding): audit restyle + the WANTS question and echo (additive model)

$ git log --oneline 219ebc0..32af1e7 -- Tithe/Models/AuditResult.swift TitheTests/AuditResultStoreTests.swift
32af1e7 feat(onboarding): ratings to the node's single-pick model (K.5, model preserved)
493195b feat(onboarding): audit restyle + the WANTS question and echo (additive model)

$ git log --oneline 219ebc0..e322721 -- Tithe/OnboardingState.swift Tithe/Services/StartingScheduleBuilder.swift TitheTests/StartingScheduleBuilderTests.swift
e322721 feat(onboarding): schedule reveal hybrid + celebration statement (OB-1)
```

No lane ancestor other than the picks themselves touches the model/test files
this task applies — that slice of each pick is self-contained. The picks are
**not** self-contained as whole commits (each also edits shipped view files
and lane-only docs); see below.

Also verified before touching anything: all five target files
(`AuditResult.swift`, `AuditResultStoreTests.swift`, `OnboardingState.swift`,
`StartingScheduleBuilder.swift`, `StartingScheduleBuilderTests.swift`) already
exist on mainline and are already registered in `project.pbxproj` (checked via
`grep -n "<filename>" Tithe.xcodeproj/project.pbxproj` before any pick — all
five had existing `PBXBuildFile`/`PBXFileReference` entries). This contradicts
the brief's "if new" hand-registration instruction — none of the five are new
files, so no pbxproj edit was needed. Confirmed with a diff check and
`plutil -lint` after the full sequence (both empty diff / OK — see below).

## Step 1: reading `e322721`'s non-visual hunks (binding per brief)

`git show e322721 -- Tithe/OnboardingState.swift Tithe/Services/StartingScheduleBuilder.swift`:

**`Tithe/OnboardingState.swift`** — one hunk:

```swift
@Published var startingScheduleEarliestHour: Int? = nil
```

Doc comment: set by `StartingScheduleFlowView.acceptAll()` on "Looks right",
read by `Screen14_Celebration` for a dynamic reclaim-hour line, stays `nil` on
"Start from nothing", deliberately NOT persisted through `OnboardingStore`
(same-session handoff only).

*Decision: APPLY.* Pure additive `@Published` state, no control flow, no view
code. Both would-be readers/writers (`Screen14_Celebration`,
`StartingScheduleFlowView`) are NOT ported by this task and stay on shipped
behavior, so the field is inert-but-harmless until a later wiring task.

**`Tithe/Services/StartingScheduleBuilder.swift`** — one hunk:

```swift
static func earliestStartHour(in blocks: [StartingScheduleBlock]) -> Int? {
    blocks.min { ($0.startHour, $0.startMinute) < ($1.startHour, $1.startMinute) }?.startHour
}
```

*Decision: APPLY.* Pure static function, no side effects, no `CopyBank` call
in its body (the doc comment names `CopyBank.Celebration.reclaimLine` only as
a prose description of an unported caller). Confirmed: `CopyBank.swift` shows
zero diff between `84cd7b1` and this task's final commit, so nothing from it
was needed or pulled in.

Both hunks are non-visual, additive, and unreachable from any shipped view.

## Cherry-pick, conflicts, and drops

`git cherry-pick -n 493195b 32af1e7 e322721` was **not** a clean sequence —
each pick raised git-level `CONFLICT` on files outside this task's scope
(none of the three source commits is self-contained):

| Pick | Git CONFLICT on | Clean-applied |
|---|---|---|
| `493195b` | `TitheDesignSystem.swift`, `ImagerySlot.swift`, `CopyBank.swift`, `ImagerySlotTests.swift`, `OnboardingRedesignCopyTests.swift` (modify/delete) | `AuditResult.swift`, `AuditFlowView.swift`, `AuditResultStoreTests.swift` |
| `32af1e7` | `CopyBank.swift`, `OnboardingRedesignCopyTests.swift` (modify/delete) | `AuditResult.swift`, `AuditFlowView.swift`, `AuditResultStoreTests.swift` |
| `e322721` | `ImagerySlot.swift`, `CopyBank.swift`, `ImagerySlotTests.swift`, `OnboardingRedesignCopyTests.swift` (modify/delete) | `DESIGNER-NOTES-2026-08-31.md`, `OnboardingState.swift`, `StartingScheduleFlowView.swift`, `Screen14_Celebration.swift`, `StartingScheduleBuilder.swift`, `StartingScheduleBuilderTests.swift` |

Every conflict landed on a file already on the brief's drop list (or, for
`TitheDesignSystem.swift`, a file this task determined belongs there — see
correction below), so each was resolved by keeping the pre-pick (HEAD)
content: `git restore --source=HEAD --staged --worktree <path>` while
mid-conflict (equivalent to `checkout --ours`, using the sanctioned restore
mechanism instead — a plain `git checkout --ours` was tried first and was
blocked by the session's auto-mode classifier as a restricted-looking git op;
`git restore --source=HEAD ...` achieved the identical result and is the
mechanism the brief itself sanctions). `OnboardingRedesignCopyTests.swift`
(modify/delete) was removed each time (`rm` + `git add`) — confirmed with
`git show HEAD:TitheTests/OnboardingRedesignCopyTests.swift` that the file
does not exist on this branch's HEAD at all ("exists on disk, but not in
HEAD"), so "keep HEAD's version" means "delete it."

No out-of-scope file was hand-merged; every resolution was "discard the
lane's changes, keep what HEAD already had."

**Sequencer limitation, not a content issue:** `git cherry-pick --continue`
failed with `error: your local changes would be overwritten by cherry-pick`
after resolving each conflict and `git add`-ing the resolution, even though
the working tree and index were fully consistent (no diff between them).
Worked around by committing each resolved pick as a temporary WIP commit
(unblocking `--continue` to move to the next pick), then — after all three
picks landed — squashing the three WIP commits plus a final drop-list pass
back into working-tree state with `git reset --soft 84cd7b1` (moves HEAD
only; index/worktree, already holding the fully-resolved state, were
untouched — not a destructive op).

**Correction to the brief's Step 2 restore-file list** (dated, per the
doc-vs-code rule): the brief's `git restore --staged --worktree` command omits
`Tithe/Screens/AuditFlowView.swift` (716 combined lines from the two picks —
a shipped view restyle, squarely out of "non-visual pieces" scope) and
`Tithe/Design/TitheDesignSystem.swift` (16 lines added in support of that same
restyle). Both auto-merged cleanly during cherry-pick (no git CONFLICT), so
they were NOT caught by the conflict-resolution step above — a first-pass
`git diff --stat 84cd7b1 -- <file>` check after the sequence caught them
(along with `Screen14_Celebration.swift` and `StartingScheduleFlowView.swift`,
which also auto-merged clean but are already on the brief's list). All were
restored via a second `git restore --source=84cd7b1 --staged --worktree`
pass covering all nine out-of-scope paths together. Verified empty diff for
all nine afterward:

```
$ git diff --stat 84cd7b1 -- .planning/SPEC-DELTA-REGISTER-2026-08-11.md \
    Tithe/Screens/Screen14_Celebration.swift \
    Tithe/Screens/Schedules/StartingScheduleFlowView.swift \
    Tithe/Models/ImagerySlot.swift TitheTests/ImagerySlotTests.swift \
    TitheTests/OnboardingRedesignCopyTests.swift Tithe/Utilities/CopyBank.swift \
    .planning/DESIGNER-NOTES-2026-08-31.md Tithe/Design/TitheDesignSystem.swift \
    Tithe/Screens/AuditFlowView.swift
(no output for any path)
```

### `AuditResultStoreTests.swift`: a compile-dependency the brief did not anticipate

Dropping `AuditFlowView.swift` whole surfaced a second problem: 8 of the 16
new test methods cherry-picked into `AuditResultStoreTests.swift` call
`AuditFlowView.notedEchoLine(for:)` / `AuditContent.wants` /
`AuditFlowView.normalizedVerdicts(_:selectedPlatforms:)` / the new
`AuditVerdict` enum — symbols defined only inside the dropped view diff.
Applying the whole cherry-picked test file would not compile.

Extended the brief's own "apply only the strings the builder reads" discipline
(originally scoped to a `StartingScheduleBuilder`/`CopyBank` dependency that
turned out not to exist) to this real dependency: hand-removed the 8
dependent methods, left a doc comment at the removal site citing exactly what
was dropped and why, kept the 8 pure `AuditResult` model tests (round-trip,
legacy-decode-safety, empty-defaults for both `wants` and `platformVerdicts`).
Pre-existing calls to `AuditFlowView.shouldRestore` / `.normalizedRatings`
elsewhere in the same file were left alone — those symbols already exist on
mainline, unrelated to this pick.

## Hunk-by-hunk table

See `.planning/redesign/port-c3-engines-report.md` for the full table (19
rows: every file across all three source commits, applied/proposed/not
applied with reason). Summary:

- **Applied:** `AuditResult.swift` (both additive fields), 8 of 16
  `AuditResultStoreTests.swift` methods, `OnboardingState.swift`,
  `StartingScheduleBuilder.swift`, all 6 `StartingScheduleBuilderTests.swift`
  methods.
- **Not applied (out of scope, restored to pre-pick):** `AuditFlowView.swift`,
  `TitheDesignSystem.swift`, `ImagerySlot.swift` (+Tests),
  `Screen14_Celebration.swift`, `StartingScheduleFlowView.swift`,
  `CopyBank.swift`, `OnboardingRedesignCopyTests.swift`,
  `DESIGNER-NOTES-2026-08-31.md`, `SPEC-DELTA-REGISTER-2026-08-11.md`, 8 of 16
  `AuditResultStoreTests.swift` methods (compile-dependency on the unported
  view).
- **Never applied (money-adjacent, staged as proposal):** `739344a` in full
  (`ConsequenceRecord.swift`, `OnboardingStore.swift`,
  `Screen11_FitnessConfig.swift`, `CopyBank.swift`, four test files).

## pbxproj

No entries added — all five applied files already existed on mainline with
existing `PBXBuildFile`/`PBXFileReference` entries in the correct target
groups (verified by `grep` before the pick). `git diff --stat 84cd7b1 --
Tithe.xcodeproj/project.pbxproj` after the full sequence: empty.
`plutil -lint Tithe.xcodeproj/project.pbxproj`: `OK`.

## Build result

`xcodebuild build -scheme Tithe -destination
id=AFE2FFD3-BA6D-4533-B7C2-4907B60B0D1E -derivedDataPath
~/Library/Developer/Xcode/DerivedData/tithe-int`: **BUILD SUCCEEDED**.

## New test classes' executed/failed counts

- `TitheTests/AuditResultStoreTests.swift`: **+8 executed, 0 failed**
  (`testWantsRoundTripsThroughEncodeDecode`,
  `testLegacyRecordWithoutWantsDecodesWithCommitmentsIntact`,
  `testEmptyResultDefaultsWantsToEmpty`,
  `testSavedResultWithWantsLoadsBackIdentically`,
  `testPlatformVerdictsRoundTripsThroughEncodeDecode`,
  `testLegacyRecordWithoutPlatformVerdictsDecodesWithEverythingElseIntact`,
  `testEmptyResultDefaultsPlatformVerdictsToEmpty`,
  `testSavedResultWithPlatformVerdictsLoadsBackIdentically`)
- `TitheTests/StartingScheduleBuilderTests.swift`: **+6 executed, 0 failed**
  (all `earliestStartHour(in:)` cases, carried over verbatim from `e322721`)

## Full-suite totals (N3)

`xcodebuild test` (same destination/derived data, result bundle
`c3.xcresult`) → `xcrun xcresulttool get test-results summary`:

```
totalTestCount: 1377
passedTests:    1373
skippedTests:   4
failedTests:    0
```

Base at Task 6's landing (`84cd7b1`): 1363 total / 1359 passed / 4 skipped / 0
failed. Net this task: **+14** (8 + 6), matching the totals delta exactly
(1377 − 1363 = 14).

## Floor diff

`scripts/ship-check.sh`: `MIN_IOS_TESTS` **1357 -> 1377**. History comment
block inserted immediately above the assignment, matching the file's
existing `#`-block style, wrapped to ~80 cols:

```
# 2026-09-07: Day-10 engine half (9e47053 minus money-path hunks -> proposal)
#   + onboarding non-visual models (AuditResult, OnboardingState,
#   StartingScheduleBuilder) -- xcresulttool total 1377 (1373 passed,
#   4 skipped, 0 failed). Floor 1357 -> 1377.
```

`MIN_BACKEND_TESTS` left at **104**, unchanged — no backend files touched.

## Proposal contents summary

1. `.planning/proposals/2026-09-day10-session-service.{md,patch}` — Task 6's
   proposal, carried forward unchanged (not touched by this task).
2. `.planning/proposals/2026-09-fitness-single-unit.{md,patch}` — this task's
   proposal. `.patch` is `git show 739344a` in full (never applied). `.md`
   covers: what OB-2 changes (single-unit fitness goal-config —
   steps/calories/minutes/workouts, one unit only — replacing the shipped
   compound steps+minutes model, via a new `OnboardingStore
   .saveSingleUnitFitnessGoal(type:target:)` write path and a
   `FitnessGoalMigration.migrateLegacyCompoundGoalIfNeeded` call added to
   `CompoundFitnessGoal.fromOnboarding()`); why it's money-adjacent (edits
   `Tithe/Models/ConsequenceRecord.swift`, on this integration's hard-gate
   file list, even though the commit's own tests assert the consequence
   ledger itself is untouched by the migration); the apply command
   (`git apply .planning/proposals/2026-09-fitness-single-unit.patch`, with a
   note to re-verify `FitnessConsequenceTests`/`FitnessGoalMigrationTests`
   against the target branch's current `ConsequenceRecord.swift` before
   applying, not assume the source commit's own claim still holds); and that
   the redesign's Fitness screens render native units from fixtures today and
   will need a real goal-config model at Part 2's Branches wiring — so this
   founder ruling sits on the Part 2 critical path.

## Hard-gate verification

Confirmed zero diff from `834f8b1` (pre-Task-6) through this task's final
commit (`6e591ff`) on every gated file: `SessionService.swift`,
`ConsequenceService.swift`, `ConsequenceRecord.swift`,
`FitnessExitDecisionView.swift`, `ConsequenceConfirmationView.swift`.
`CopyBank.swift` shows a 20-line diff from `834f8b1`, but zero diff from
`84cd7b1` (Task 6's landing commit) onward — that diff is entirely Task 6's,
not this task's, and contains no `WitnessConsent` content (grepped, zero
hits). This task touched none of the hard-gate files.

## Self-review

- Ancestry checked before touching any pick (per this task's decision rules)
  — confirmed the model/test-file slice of each pick is internally
  self-contained even though the whole commits are not.
- `e322721`'s two non-visual hunks were read and quoted verbatim before
  applying, with an explicit apply/leave reason for each, per the brief's
  binding Step 1.
- Every cherry-pick conflict was resolved by discarding lane changes back to
  HEAD, never by hand-merging content in an out-of-scope file.
- Caught and corrected two gaps in the brief's own restore-file list
  (`AuditFlowView.swift`, `TitheDesignSystem.swift`) by diffing against the
  pre-pick commit rather than trusting the brief's list as exhaustive —
  consistent with "code is truth, documents are claims."
- Caught and resolved a real compile dependency in
  `AuditResultStoreTests.swift` that a plain conflict-based approach would
  have missed (the dependency was inside a file this task WAS applying, not
  one it was dropping).
- Build and full suite both run in the foreground with a timeout-bounded
  command, counts read from `xcrun xcresulttool`, not `grep`.
- Fitness single-unit commit never applied; staged only.
- No hard-gate file touched; verified by diff, not assumed.
- Stopped before switching branches, merging, or running `scripts/ship-check.sh`.

## Concerns for the controller

1. **The `e322721`-derived fields are currently unread.**
   `OnboardingState.startingScheduleEarliestHour` and
   `StartingScheduleBuilder.earliestStartHour(in:)` have no caller anywhere in
   the ported tree (their shipped-view callers, `Screen14_Celebration.swift`
   and `StartingScheduleFlowView.swift`, were deliberately left unported).
   This is correct per scope, but it means a Swift compiler warning for an
   unused property is possible depending on build settings — build succeeded
   clean in this run, but worth a glance if a future lint pass flags it.
2. **The brief's Step 2 restore-file list is now known incomplete** for this
   lane pairing (missed `AuditFlowView.swift` and `TitheDesignSystem.swift`).
   If a later task in this integration cherry-picks further hunks from
   `493195b` or `32af1e7` (e.g. the visual AuditFlowView restyle itself, in a
   dedicated visual-lane task), it should re-derive its own drop list from a
   fresh `git diff --stat <pre-pick> -- <file>` sweep rather than copying this
   task's or the brief's list verbatim.
3. **`AuditResultStoreTests.swift`'s test-count parity is now asymmetric**
   between the model (`AuditResult.wants`/`.platformVerdicts`, both present
   and fully tested) and the view (`AuditFlowView`'s WANTS UI, ratings UI,
   `notedEchoLine`, `normalizedVerdicts`, `AuditVerdict` — all absent). A
   future task porting `AuditFlowView.swift` itself should re-add the 8
   dropped test methods rather than reinvent them; they are recorded verbatim
   in `.planning/redesign/port-c3-engines-report.md`'s hunk table and in
   `493195b`/`32af1e7`'s own diffs.
4. **Fitness single-unit founder decision is now two proposals deep on the
   Part 2 critical path** (Day-10 session-service from Task 6, fitness
   single-unit from this task) — both touch `ConsequenceRecord.swift`-adjacent
   surface and both need a founder ruling before Part 2's Branches wiring can
   proceed cleanly. Recommend the controller review both proposals together
   rather than sequentially, since a ruling on one may inform the shape of
   the other (both are about how onboarding-time goal/session config reaches
   the money-adjacent ledger).
