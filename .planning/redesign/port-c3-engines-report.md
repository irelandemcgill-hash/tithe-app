# Port C3b report: onboarding-lane non-visual pieces (Task 7)

Branch `port/day10-engine`, continuing from Task 6's `84cd7b1`. Commits this
task added:

- `6a37ed4` — feat(onboarding): AuditResult additive model, OnboardingState +
  StartingScheduleBuilder (non-visual port; fitness single-unit staged as
  proposal)
- `6f9c147` — chore(gate): bump iOS test floor 1357 -> 1377 (Day-10 engine
  half + onboarding non-visual port, +20)

Not pushed. Fast-forward of `ui-ux-audit-polish` and `scripts/ship-check.sh`
end-to-end run are the controller's next step, per this task's brief (this
agent stops before the fast-forward).

## Source commits and ancestry checks

Task targets, from branch `onboarding-redesign`:

| Commit | Subject |
|---|---|
| `493195b` | audit restyle + the WANTS question and echo (additive model) |
| `32af1e7` | ratings to the node's single-pick model (K.5, model preserved) |
| `e322721` | schedule reveal hybrid + celebration statement (OB-1) |
| `739344a` | fitness rail single-unit model (OB-2) + engine migration — NEVER applied |

`merge-base ui-ux-audit-polish onboarding-redesign` = `219ebc0`.

Ancestry check (lane commits between merge-base and each pick that touch the
same files this task applies from it):

```
$ git log --oneline 219ebc0..493195b -- Tithe/Models/AuditResult.swift TitheTests/AuditResultStoreTests.swift
493195b feat(onboarding): audit restyle + the WANTS question and echo (additive model)

$ git log --oneline 219ebc0..32af1e7 -- Tithe/Models/AuditResult.swift TitheTests/AuditResultStoreTests.swift
32af1e7 feat(onboarding): ratings to the node's single-pick model (K.5, model preserved)
493195b feat(onboarding): audit restyle + the WANTS question and echo (additive model)

$ git log --oneline 219ebc0..e322721 -- Tithe/OnboardingState.swift Tithe/Services/StartingScheduleBuilder.swift TitheTests/StartingScheduleBuilderTests.swift
e322721 feat(onboarding): schedule reveal hybrid + celebration statement (OB-1)
```

No lane ancestor other than the picks themselves touches these specific files
— the model-file portion of each pick is internally self-contained. The
picks are NOT self-contained as whole commits, though: each also touches
shipped view files and lane-only docs, verified below.

## Step 1: reading `e322721`'s non-visual hunks (binding per brief)

`git show e322721 -- Tithe/OnboardingState.swift Tithe/Services/StartingScheduleBuilder.swift`:

**`Tithe/OnboardingState.swift`** — one hunk, adds:

```swift
@Published var startingScheduleEarliestHour: Int? = nil
```

with a doc comment stating it is set by `StartingScheduleFlowView.acceptAll()`
on "Looks right", read by `Screen14_Celebration` to build a dynamic
reclaim-hour line, stays `nil` on "Start from nothing", and is deliberately
NOT persisted through `OnboardingStore` (same-session handoff only).

*Decision: APPLY.* Pure additive `@Published` state on the model class — no
control-flow change, no view code. It is inert until read by
`Screen14_Celebration` and written by `StartingScheduleFlowView.acceptAll()`,
neither of which this task ports (both stay on their shipped behavior), so the
field sits unused-but-harmless until a later task wires those two view files.
Confirmed by build: adding this field alone does not change `OnboardingState`'s
public surface in any way that could alter a shipped view's rendering.

**`Tithe/Services/StartingScheduleBuilder.swift`** — one hunk, adds:

```swift
static func earliestStartHour(in blocks: [StartingScheduleBlock]) -> Int? {
    blocks.min { ($0.startHour, $0.startMinute) < ($1.startHour, $1.startMinute) }?.startHour
}
```

*Decision: APPLY.* A pure static function over `[StartingScheduleBlock]` with
no side effects and no reference to any view, `CopyBank`, or `OnboardingState`
in its body (the doc comment mentions `CopyBank.Celebration.reclaimLine`
only in prose, describing a caller this task does not port). Confirmed no
CopyBank dependency — the function itself calls nothing from `CopyBank.swift`.

Both hunks are non-visual, additive, and unreachable from any shipped view
(their only would-be callers — `Screen14_Celebration`,
`StartingScheduleFlowView`, `CopyBank.Celebration.reclaimLine` — are
deliberately not ported), so applying them changes zero shipped behavior.

## Step 2: apply and drop

`git cherry-pick -n 493195b 32af1e7 e322721` was NOT a clean multi-commit
sequence — each of the three picks conflicted (git-level CONFLICT, not just an
out-of-scope hunk) on the same handful of files, because none of the three
source commits is self-contained relative to this task's scope:

| Pick | Conflicted files (git CONFLICT) | Clean-applied files |
|---|---|---|
| `493195b` | `TitheDesignSystem.swift`, `ImagerySlot.swift`, `CopyBank.swift`, `ImagerySlotTests.swift`, `OnboardingRedesignCopyTests.swift` (modify/delete — file doesn't exist on this branch at all) | `AuditResult.swift`, `AuditFlowView.swift`, `AuditResultStoreTests.swift` |
| `32af1e7` | `CopyBank.swift`, `OnboardingRedesignCopyTests.swift` (modify/delete) | `AuditResult.swift`, `AuditFlowView.swift`, `AuditResultStoreTests.swift` |
| `e322721` | `ImagerySlot.swift`, `CopyBank.swift`, `ImagerySlotTests.swift`, `OnboardingRedesignCopyTests.swift` (modify/delete) | `.planning/DESIGNER-NOTES-2026-08-31.md`, `OnboardingState.swift`, `StartingScheduleFlowView.swift`, `Screen14_Celebration.swift`, `StartingScheduleBuilder.swift`, `StartingScheduleBuilderTests.swift` |

Per this task's decision rule, every one of these conflicts landed exactly on
files already named in the brief's own drop list (or, for `TitheDesignSystem
.swift`, a file this task independently determined belongs on that list — see
correction below) — so the conflicts were resolved by taking the pre-pick
(HEAD) content for each conflicted path (`git restore --source=HEAD --staged
--worktree <path>` while mid-conflict, equivalent to `checkout --ours` but
using the sanctioned restore mechanism), then `rm` + `git add` for the
modify/delete case on `OnboardingRedesignCopyTests.swift` (a lane-only test
file with no HEAD counterpart on this branch at all — verified with `git show
HEAD:TitheTests/OnboardingRedesignCopyTests.swift` -> "exists on disk, but not
in HEAD"). No conflict required hand-merging content in an out-of-scope file;
every resolution was "keep what HEAD already had."

Git's `-n` (no-commit) sequencer could not run `--continue` across all three
picks in one command once a conflict occurred (`error: your local changes
would be overwritten by cherry-pick` on the second and third picks, even
after a clean `git add` resolution) — a sequencer limitation with resolved-
but-uncommitted state, not a content issue. Worked around by committing each
resolved pick as a temporary WIP commit, letting `--continue` proceed, and
squashing all three (plus the final drop-list restore) back to one working
tree via `git reset --soft 84cd7b1` before the real commit — no destructive
op used (`--soft` only moves HEAD; index and worktree, which already held the
fully-resolved state, were untouched).

**Correction to the brief's Step 2 restore-file list** (code is truth; this is
the visible, dated correction the doc-vs-code rule requires): the brief's
`git restore --staged --worktree` command lists `.planning/SPEC-DELTA-
REGISTER-2026-08-11.md`, `Screen14_Celebration.swift`,
`StartingScheduleFlowView.swift`, `ImagerySlot.swift`, `ImagerySlotTests.swift`,
`OnboardingRedesignCopyTests.swift`, `CopyBank.swift`, and `DESIGNER-NOTES-
2026-08-31.md` — but omits `Tithe/Screens/AuditFlowView.swift` (492 lines
touched by `493195b`, 224 more by `32af1e7` — a shipped view, restyled onto
`TitheDark`/`TitheType` and given a new ratings UI, squarely out of this
task's "non-visual pieces" scope) and `Tithe/Design/TitheDesignSystem.swift`
(16 lines added by `493195b` in support of that same view restyle). Both were
added to the drop set and restored to their pre-pick (`84cd7b1`) content.
Verified after the full sequence:

```
$ git diff --stat 84cd7b1 -- <each dropped file>
```
returned empty for all nine dropped/never-touched paths:
`.planning/SPEC-DELTA-REGISTER-2026-08-11.md`, `Screen14_Celebration.swift`
and `StartingScheduleFlowView.swift` DID still show a diff on the first pass
(they auto-merged cleanly during cherry-pick, so no CONFLICT was raised, but
they were never in scope) — caught by re-running the diff check, then dropped
via a second `git restore --source=84cd7b1 --staged --worktree` pass covering
all nine paths together. `.planning/DESIGNER-NOTES-2026-08-31.md`,
`Tithe/Models/ImagerySlot.swift`, `TitheTests/ImagerySlotTests.swift`,
`Tithe/Utilities/CopyBank.swift`, `Tithe/Design/TitheDesignSystem.swift`, and
`Tithe/Screens/AuditFlowView.swift` all confirmed empty-diff after that pass.

### `AuditResultStoreTests.swift`: a second, file-internal dependency

Dropping `AuditFlowView.swift` whole (not just its conflicted files) surfaced
a compile dependency the brief did not anticipate: 8 of the 16 new test
methods cherry-picked into `TitheTests/AuditResultStoreTests.swift` call
`AuditFlowView.notedEchoLine(for:)`, reference `AuditContent.wants`, call
`AuditFlowView.normalizedVerdicts(_:selectedPlatforms:)`, or reference the new
`AuditVerdict` enum — all symbols defined only inside the (dropped)
`AuditFlowView.swift` diff. Applying the whole test file as cherry-picked
would not compile.

Applying the brief's own precedent for `StartingScheduleBuilder`/`CopyBank`
("apply ONLY the strings the builder reads and cite them"), the same
discipline was used here in reverse: the 8 dependent test methods were
removed by hand, with a doc comment at the removal site citing exactly which
symbols and why (see `TitheTests/AuditResultStoreTests.swift` around line
244). The 8 methods kept are pure `AuditResult` model tests with zero
`AuditFlowView`/`AuditVerdict` reference:

| Kept (model-only) | Dropped (needs `AuditFlowView.swift`) |
|---|---|
| `testWantsRoundTripsThroughEncodeDecode` | `testNotedEchoLineForASingleWant` |
| `testLegacyRecordWithoutWantsDecodesWithCommitmentsIntact` | `testNotedEchoLineForTwoWantsJoinsWithAnd` |
| `testEmptyResultDefaultsWantsToEmpty` | `testNotedEchoLineForThreeWantsUsesCommasAndAFinalAnd` |
| `testSavedResultWithWantsLoadsBackIdentically` | `testNotedEchoLineForAllFourWants` |
| `testPlatformVerdictsRoundTripsThroughEncodeDecode` | `testNotedEchoLineIsNeutralWhenWantsIsEmpty` |
| `testLegacyRecordWithoutPlatformVerdictsDecodesWithEverythingElseIntact` | `testNotedEchoLineOrderIsWhateverItIsHandedNotResorted` |
| `testEmptyResultDefaultsPlatformVerdictsToEmpty` | `testNormalizedVerdictsDropsEntriesForDeselectedPlatforms` |
| `testSavedResultWithPlatformVerdictsLoadsBackIdentically` | `testPlatformVerdictCodesArePinnedToTheirRawValues` |

Pre-existing references in the same file to `AuditFlowView.shouldRestore` and
`AuditFlowView.normalizedRatings` (lines 118-143) were left untouched — those
symbols already exist on mainline `AuditFlowView.swift` (pre-dating this
task), unrelated to the dropped diff.

## Hunk-by-hunk table (applied / proposed / not applied)

| File | Source | Status | Reason |
|---|---|---|---|
| `Tithe/Models/AuditResult.swift` | `493195b` | Applied | Additive `wants: [String]`, custom `Codable init(from:)`, decode-safe |
| `Tithe/Models/AuditResult.swift` | `32af1e7` | Applied | Additive `platformVerdicts: [String: String]`, same decode discipline |
| `TitheTests/AuditResultStoreTests.swift` | `493195b` (4 methods) | Applied | Pure model round-trip/decode/empty-default tests for `wants` |
| `TitheTests/AuditResultStoreTests.swift` | `493195b` (6 methods) | Not applied | `AuditFlowView.notedEchoLine`/`AuditContent.wants` — view-file dependency, out of scope |
| `TitheTests/AuditResultStoreTests.swift` | `32af1e7` (4 methods) | Applied | Pure model round-trip/decode/empty-default tests for `platformVerdicts` |
| `TitheTests/AuditResultStoreTests.swift` | `32af1e7` (2 methods) | Not applied | `AuditFlowView.normalizedVerdicts`/`AuditVerdict` — view-file dependency, out of scope |
| `Tithe/Screens/AuditFlowView.swift` | `493195b` + `32af1e7` | Not applied | Shipped view restyle (716 combined lines) — visual, out of this task's scope |
| `Tithe/Design/TitheDesignSystem.swift` | `493195b` | Not applied | Token additions supporting the (unported) view restyle |
| `Tithe/Models/ImagerySlot.swift` + `Tests` | `493195b`, `e322721` | Not applied | Unrelated lane change, on brief's drop list |
| `Tithe/Utilities/CopyBank.swift` | all three | Not applied | StartingScheduleBuilder's ported hunk needed no CopyBank string (verified — it calls nothing in CopyBank); everything else CopyBank-side is view-adjacent copy, on brief's drop list |
| `TitheTests/OnboardingRedesignCopyTests.swift` | all three | Not applied | Lane-only file with no HEAD counterpart on this branch; removed each time |
| `.planning/SPEC-DELTA-REGISTER-2026-08-11.md` | (no diff surfaced) | Not applied | Mainline's register is the live one, per brief |
| `.planning/DESIGNER-NOTES-2026-08-31.md` | `e322721` | Not applied | On brief's drop list (paywall design note, unrelated) |
| `Tithe/OnboardingState.swift` | `e322721` | Applied | Additive `@Published startingScheduleEarliestHour: Int?` — see Step 1 read above |
| `Tithe/Services/StartingScheduleBuilder.swift` | `e322721` | Applied | Pure `earliestStartHour(in:)` — see Step 1 read above |
| `Tithe/Screens/Schedules/StartingScheduleFlowView.swift` | `e322721` | Not applied | Shipped view (reveal-step re-skin) — out of scope |
| `Tithe/Screens/Screen14_Celebration.swift` | `e322721` | Not applied | Shipped view (celebration rebuild) — out of scope |
| `TitheTests/StartingScheduleBuilderTests.swift` | `e322721` | Applied | All 6 new tests are pure `earliestStartHour(in:)` cases, no view dependency |
| `Tithe.xcodeproj/project.pbxproj` | — | No change needed | All five applied files already existed on mainline and were already registered in the correct targets (verified by grep before touching the pick; confirmed no diff and `plutil -lint` OK after) |
| `Tithe/Models/ConsequenceRecord.swift` + rest of `739344a` | `739344a` | **Proposal only, never applied** | Money-adjacent (touches the fitness consequence ledger's goal-config read path) — see below |

## Build and test results

Foreground build (`xcodebuild build -scheme Tithe -destination
id=AFE2FFD3-BA6D-4533-B7C2-4907B60B0D1E -derivedDataPath ~/Library/Developer/
Xcode/DerivedData/tithe-int`): **BUILD SUCCEEDED**.

Foreground full-suite test run (`xcodebuild test`, same destination/derived
data, result bundle `c3.xcresult`): **TEST SUCCEEDED**, `xcrun xcresulttool
get test-results summary`:

```
totalTestCount: 1377
passedTests:    1373
skippedTests:   4
failedTests:    0
```

New-class breakdown (this task's own additions, all passed, 0 failed):

- `TitheTests/AuditResultStoreTests.swift`: +8 executed, 0 failed
  (`testWantsRoundTripsThroughEncodeDecode`,
  `testLegacyRecordWithoutWantsDecodesWithCommitmentsIntact`,
  `testEmptyResultDefaultsWantsToEmpty`,
  `testSavedResultWithWantsLoadsBackIdentically`,
  `testPlatformVerdictsRoundTripsThroughEncodeDecode`,
  `testLegacyRecordWithoutPlatformVerdictsDecodesWithEverythingElseIntact`,
  `testEmptyResultDefaultsPlatformVerdictsToEmpty`,
  `testSavedResultWithPlatformVerdictsLoadsBackIdentically`)
- `TitheTests/StartingScheduleBuilderTests.swift`: +6 executed, 0 failed
  (all `earliestStartHour(in:)` cases carried over verbatim from `e322721`)

Base at Task 6's landing (`84cd7b1`): 1363 total / 1359 passed / 4 skipped /
0 failed. Net this task: **+14** (8 + 6), matching the totals delta exactly
(1377 − 1363 = 14).

## Floor

`scripts/ship-check.sh`: `MIN_IOS_TESTS` 1357 -> 1377 (a history comment block
was inserted immediately above the assignment, matching the file's existing
`#`-block style, wrapped to ~80 cols). `MIN_BACKEND_TESTS` left at 104
unchanged (no backend files touched by this task).

## The two proposal paths

1. `.planning/proposals/2026-09-day10-session-service.{md,patch}` — Task 6's
   proposal (Day-10 money-path hunks from `9e47053`, never applied). Carried
   forward unchanged by this task; not touched here.
2. `.planning/proposals/2026-09-fitness-single-unit.{md,patch}` — this task's
   proposal. `739344a` (OB-2 fitness single-unit model + `ConsequenceRecord`
   migration) captured via `git show 739344a > .patch`, never applied. The
   `.md` documents what OB-2 changes (single-unit goal-config replacing the
   compound steps+minutes model, plus `FitnessGoalMigration
   .migrateLegacyCompoundGoalIfNeeded` called from `CompoundFitnessGoal
   .fromOnboarding()`), why it is money-adjacent (edits
   `Tithe/Models/ConsequenceRecord.swift`, on this integration's hard-gate
   list, even though the commit's own tests claim the consequence ledger
   itself is untouched), the apply command, and the note that the redesign's
   Fitness screens render native units from fixtures today and will need a
   real goal-config model wired at Part 2's Branches section — so this
   founder ruling sits on the Part 2 critical path.

## Day-10 reachability caveat (carried from Task 6)

Task 6's report noted the Day-10 fitness-debt engine half it landed
(`FitnessStandingKind.alert`, `HomeStateResolver` wiring) is reachable only
through `HomeView`'s existing resolver path — no redesign screen calls into it
yet, so its tests exercise the pure logic but not an end-to-end redesign UI
flow. That caveat is unchanged by this task: neither the `AuditResult`
additive fields nor the `OnboardingState`/`StartingScheduleBuilder` additions
this task lands are read by any redesign screen yet either (their only
would-be readers — `AuditFlowView`'s WANTS/ratings UI, `Screen14_Celebration`,
`StartingScheduleFlowView` — are all still on shipped behavior, per the table
above). Both halves of this port are inert-but-correct until a later wiring
task connects them.

## Not pushed

This branch (`port/day10-engine`) has not been pushed to any remote. The
review gate (`git diff ui-ux-audit-polish..port/day10-engine`) and the
fast-forward merge into `ui-ux-audit-polish` are the controller's next steps,
per this task's brief — this agent stops here.
