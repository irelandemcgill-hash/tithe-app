# Port C1 report — habits engine (inert SchemaV5)

Branch `port/habits-engine`, base `d518134` (mainline `ui-ux-audit-polish`), tip
`5a0e81e` (this task's floor-bump commit; report commit follows). Task 4 of
`2026-09-07-redesign-integration-part1`. Scope: land the worthy-habits lane's
**non-visual data/service layer** onto mainline — nothing rendered, nothing
wired live. Money-path files untouched (verified: no diff touches
`SessionService.swift`, `ConsequenceService.swift`, `ConsequenceRecord.swift`,
`FitnessExitDecisionView.swift`, `ConsequenceConfirmationView.swift`, or any
Dwolla/Plaid/StoreKit/settlement code, `CopyBank.WitnessConsent`, or the
pledge).

## The four commits

1. **`c5ad04d7aa0b175a1993538f2762c7820a15aa73`** — `feat(habits): HabitsService
   value-type register + SchemaV5 (habitsBound)`. Cherry-picked (with a
   hand-resolved pbxproj conflict, see Process notes). Adds `HabitsService`
   (a value-type read/write surface over `SchemaV3.WorthyHabit`/
   `HabitCompletion` — `HabitRecord`/`HabitCompletionRecord` structs, never a
   live `@Model` reference) and `SchemaV5` (adds `habitsBound` to
   `UserProfile`, default `false`). Not wired into `ModelContainerLoader`'s
   live container in this commit.

2. **`920316f47fef5f48494e3dd4804b2c657d5fc721`** — `fix(habits): binding
   accessors physically no-op until SchemaV5 migration (review HIGH)`.
   Cherry-picked clean. Adds `private let isBindingSchemaLive = false` gating
   both `isBound()`/`setBound(_:)` before any `modelContext` access, closing
   the CRITICAL container-crash hazard flagged in the Task 2 review (the real
   `ModelContainerLoader` container is still opened at `SchemaV4`; an
   unguarded `SchemaV5.UserProfile` fetch against it crashes).

3. **`97574d42eb804c9774ece9c2ffa368c2ecd5741d`** — `test(habits): isolation
   sweep (extension targets + accessor allowlist) — 6d97832 adapted to
   mainline`. **ADAPTED, not cherry-picked** (controller ruling R1). Taken as
   `HabitsIsolationTests.swift`'s **final file content** from worthy-habits
   `6d97832` rather than cherry-picked, because `6d97832`'s parent chain
   includes `d255275` (Task 8, `HabitCustomView.swift`, the custom-habit
   authoring screen), which is out of this port's scope. The upstream file's
   `sanctionedHabitsServiceAccessors` allowlist named three accessors
   (`activeHabits`, `makeCustomRecord`, `createCustomHabit`); narrowed to
   `{activeHabits}` because mainline's `HabitsService.swift` declares no
   `makeCustomRecord`/`createCustomHabit` today (verified by grep — see
   Inertness citations). **Re-enable condition**: restore the fuller
   allowlist (with its justifying comments, from `6d97832`) in the same
   commit that ports the Task 8 `HabitCustomView.swift` authoring screen
   (Part 2) — not before, and not speculatively.

4. **`7f3ee96dedb98595f681700df669ab121c05c9bf`** — `fix(habits):
   CuratedHabit.library copy matches the brand-locked node LIB (0f78232
   strings) + narrowed copy pins`. **ADAPTED, not cherry-picked** (controller
   ruling R2). Landed as the `HabitCategory.swift` hunk from worthy-habits
   `0f78232` plus 3 of that commit's paired test file's 11 test methods (not
   9 — see the commit's own "Correction to the controlling ruling," which
   fixes a round-1 miscount of 9 vs the actual 11). The 3 kept pins exercise
   library-copy fidelity in `HabitCategory.swift`/`CuratedHabit.library`,
   which is in scope. **8 tests deferred to Part 2**, named verbatim in
   `TitheTests/HabitsQuizCopyTests.swift`'s file header with each one's
   specific blocker:
   - `test_canProceedFromWhatMattersRequiresOnlyOne`,
     `test_canProceedFromStressSourcesNeverGates` — require quiz-gating
     behavior from unported Task 3 (`QuizViewModel.canProceedFromWhatMatters`
     / `canProceedFromStressSources` still gate on mainline's pre-existing
     Phase-15 bands).
   - `test_quizValuesHeadlineAndSub`, `test_proposalHeadlineFollowsPace`,
     `test_proposalCTAAndSwapLabelLocked` — reference `CopyBank.HabitsQuiz.*`,
     a namespace that does not exist in mainline's `CopyBank.swift`; would
     fail to compile.
   - `test_swapStaysWithinCategory`, `test_swapWrapsToFirstAfterLast` — call
     `QuizScreen4_Results.swap(current:)`, which does not exist in mainline's
     `QuizScreen4_Results.swift` (predates the lane's Task 4 rework); would
     fail to compile.
   - `test_paceRowsCarryHabitCount` — would actually pass on mainline today
     (`PacePreference.habitCount` already exists at
     `Tithe/Models/HabitCategory.swift:160`) but is deferred anyway as a
     numeric-regression pin outside this narrowed file's copy-only scope.
   **Re-enable condition**: port these 8 in the same commits that land the
   worthy-habits lane's Tasks 3-4 (quiz-gating rework, `CopyBank.HabitsQuiz`,
   `QuizScreen4_Results.swap`) in Part 2.

Plus this task's own two commits:
5. **`5a0e81e`** — `chore(gate): bump iOS test floor 1321 -> 1349`.
6. This report's commit (below).

## Test totals (xcresulttool, authoritative)

Full suite, foreground, simulator `AFE2FFD3-BA6D-4533-B7C2-4907B60B0D1E`,
`xcodebuild test -scheme Tithe`, result bundle `c1-final.xcresult`:

```
"totalTestCount" : 1349
"passedTests"    : 1345
"skippedTests"   : 4
"failedTests"    : 0
```

Matches the prior measured total on this branch exactly (1349/1345/4/0).
Floor bumped `MIN_IOS_TESTS=1321 -> 1349` in `scripts/ship-check.sh`, with a
dated history-block comment above the assignment in the file's existing
style. `MIN_BACKEND_TESTS=99` untouched.

## Inertness citations (verified by grep on this commit)

- `Tithe/Services/HabitsService.swift:93` —
  `private let isBindingSchemaLive = false`.
- `Tithe/Services/HabitsService.swift:100` — `isBound()`:
  `guard isBindingSchemaLive else { return false }` (before any
  `modelContext` touch).
- `Tithe/Services/HabitsService.swift:110` — `setBound(_:)`:
  `guard isBindingSchemaLive else { return }` (before any `modelContext`
  touch).
- `Tithe/Models/TitheMigrationPlan.swift:4` — `SchemaV5` is listed as a
  migration stage: `[SchemaV1.self, SchemaV2.self, SchemaV3.self,
  SchemaV4.self, SchemaV5.self]`; line 21:
  `MigrationStage.lightweight(fromVersion: SchemaV4.self, toVersion:
  SchemaV5.self)`. Declared and tested (`SchemaV5Tests`), but this is the
  migration-plan registration only — it does not by itself point the live
  container at SchemaV5.
- `Tithe/Services/ModelContainerLoader.swift` — still opens `SchemaV4` at
  four sites: lines 115, 178, 202 (`Schema(versionedSchema: SchemaV4.self)`)
  and 320 (`SchemaV4.versionIdentifier` in a Crashlytics breadcrumb). No
  `SchemaV5` reference anywhere in this file. The live container is
  unchanged by this port.

Net: SchemaV5 exists, is unit-tested, and is registered in the migration
plan, but the app's actual running container never opens it, and the one
production code path that would touch it (`HabitsService.isBound`/
`setBound`) is hard-gated off by `isBindingSchemaLive = false` before
`modelContext` is ever referenced. Migrating the live container (Task 12b,
per `HabitsService.swift`'s own header) is explicitly out of scope here.

## pbxproj checks

- `plutil -lint Tithe.xcodeproj/project.pbxproj` → `OK`.
- Four-entry registration pattern (PBXBuildFile + PBXFileReference +
  group-child + Sources-phase) confirmed by `grep -c` for each new file:
  `SchemaV5.swift` (4), `HabitsIsolationTests.swift` (4),
  `HabitsServiceTests.swift` (4), `SchemaV5Tests.swift` (4),
  `HabitsQuizCopyTests.swift` (4).

## Mutant (Step 2)

`HabitsIsolationTests` already carries a planted-offender detector test,
`test_theScanDetectsTheFieldItGuards` (synthetic strings, not the real repo
tree). To verify the sweep catches a real offender on this exact commit:

1. Commented out the two `XCTAssertFalse` calls in
   `test_customHabitFieldNeverLeavesAuthorSurface` (the assertions that
   report offenders from the directory-glob scan and the function-scoped
   scan). Ran the class (`-only-testing:TitheTests/HabitsIsolationTests`):
   all 8 tests passed, including `test_customHabitFieldNeverLeavesAuthorSurface`
   passing **vacuously** (0 assertions left to fail) — confirms the mutant
   (a disabled assertion) does not fail on its own; the check is genuinely
   load-bearing, not a tautology.
2. Restored `TitheTests/HabitsIsolationTests.swift` byte-identical
   (`md5` verified against a pre-mutation copy).
3. Planted a real offender. Deviation from the brief's literal instruction,
   noted here per "code is truth": the brief said to plant a bare
   `Tithe/ZZZPlanted.swift`, but `HabitsIsolationTests.discoverScanTargets`
   only sweeps files under `Tithe/Screens/Community/`, `Tithe/Services/`
   files named `Community*`, files anywhere under `Tithe/` named
   `*Telemetry*`/`*Analytics*`/`*Export*`, and the five other top-level
   targets — a bare top-level `Tithe/ZZZPlanted.swift` matches none of those
   patterns and would not have been discovered (verified by reading the
   filter predicates before planting). Planted instead at
   `Tithe/Screens/Community/ZZZPlanted.swift` (still literally under `Tithe/`,
   inside the actually-swept Community subtree):
   ```swift
   func zzzPlantedLeak(from record: HabitRecord) -> String {
       return record.name
   }
   ```
4. Ran the class again. **`test_customHabitFieldNeverLeavesAuthorSurface`
   FAILED** at `TitheTests/HabitsIsolationTests.swift:174`:
   ```
   XCTAssertFalse failed - Tithe/Screens/Community/ZZZPlanted.swift
   references `.name` — §3 forbids any custom-habit text from reaching
   Community/telemetry/export/extension surfaces
   ```
   All other 7 tests in the class still passed. Suite result: 8 tests, 1
   failure.
5. Deleted `Tithe/Screens/Community/ZZZPlanted.swift`.
6. Confirmed clean: `git status --short | grep -v '^??'` → only
   ` M scripts/ship-check.sh` (the floor bump from Step 1; the untracked
   `??` files are the ~25 pre-existing docs files noted in the task brief).

## NOT deployed / NOT pushed / schema NOT enabled

This branch has not been pushed to any remote. No deploy of any kind
occurred. `SchemaV5` is not enabled in the live `ModelContainerLoader`
container — see Inertness citations above. `isBindingSchemaLive` remains
`false`. This task did not merge into `ui-ux-audit-polish` — the controller
performs the review gate and fast-forward as a separate step.

## Process notes carried from Task 2

- **Hand-resolved pbxproj conflict.** Cherry-picking `2aa42d6`/`982b25f`
  produced a real `CONFLICT (content)` in `Tithe.xcodeproj/project.pbxproj`
  (4 hunks, not the "won't parse" scenario the original brief anticipated).
  Root cause: `2aa42d6` is a full-tree snapshot of a worthy-habits lineage
  that also (via earlier, un-cherry-picked commits) registered
  `HabitsDesignTokenTests.swift`, a file not present in this port's tree.
  Resolution kept the three genuinely-needed file registrations
  (`HabitsServiceTests`/`SchemaV5Tests`/`HabitsIsolationTests`, IDs
  `…HB002/003/004`) and dropped the `HabitsDesignTokenTests` entries
  (`…HB001`) from all four hunks — the same "four-entry pattern, three
  files" fallback the brief authorized, applied via conflict resolution
  rather than hand-written new UUIDs. Verified after resolution:
  `plutil -lint` → `OK`; `grep -c` for each of the three files → 4
  (full four-entry registration); no stray `HabitsDesignTokenTests`
  reference remained (a raw `HB001` grep hit only matched unrelated
  `HabitsService.swift` IDs `CCCHB001`/`DDDHB001` coincidentally).
- **`Package.resolved` restore.** Mid-conflict,
  `Tithe.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved`
  appeared as a plain unstaged deletion (not part of the pbxproj `UU`
  conflict). Content was byte-identical (same blob) across HEAD, `2aa42d6`,
  and `2aa42d6`'s parent — the file was simply missing from disk, not a real
  merge outcome. Restored with `git checkout --
  Tithe.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved`.
  This is a tracked file the session did not itself edit, restored to
  content byte-identical to HEAD/index — nothing was discarded — flagged
  explicitly in the Task 2 report rather than done silently.

## Self-review

- Verified every claim above against the shipping code or an executed
  command, not against a prior task's report alone (the 7f3ee96 commit
  message itself documents catching a round-1 report miscount of 9 vs the
  actual 11 quiz-copy test methods — corrected here again by citing the
  file header, not the round-1 number).
- Re-ran the full suite fresh (not reused from a prior task) before setting
  the floor, in the foreground, reading counts from `xcresulttool`, per the
  house standard.
- Confirmed the working tree is clean of everything except the two commits
  this task creates and the ~25 pre-existing untracked docs files named in
  the brief.
- Did not touch any money-path file, `CopyBank.WitnessConsent`, or the
  pledge (confirmed: `git diff d518134..HEAD --stat` touches only
  `scripts/ship-check.sh`, `.planning/redesign/port-c1-habits-report.md`,
  and the Habits-scoped files listed above).
- Did not merge, push, or run any restricted git operation.

## Concerns for the controller

- The mutant plant location deviates from the brief's literal `Tithe/`
  top-level instruction (see Mutant section) — flagged, not hidden, since
  the literal instruction would not have exercised the sweep at all.
- Part 2 must re-add `makeCustomRecord`/`createCustomHabit` to the
  isolation sweep's allowlist and the 8 deferred quiz-copy tests in the
  same commits that port their respective screens — both re-enable
  conditions are dated and named in-file, not just in this report, so they
  survive independently of this document.
