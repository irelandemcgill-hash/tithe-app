# Task 1 report — `ScheduleAdoption`, the pure policy

Plan: `.planning/plans/2026-09-18-scheduled-blocks-are-sessions.md`. Brief:
`.superpowers/sdd/2026-09-18-scheduled-blocks-are-sessions/task-1-brief.md`. BASE: `1b68fa2`.

## What was created

- **`Tithe/Models/ScheduleAdoption.swift`** (new, app target only) — *verified-in-code*.
  - `struct ScheduleBlock: Equatable` (`:5-10`) — `id`, `isEnabled`, `interval: ScheduleInterval`,
    `appSelectionData: Data?`. The value the policy sees; `ScheduleService` (Task 2) builds it
    from `SchemaV4.FocusSchedule`.
  - `enum ScheduleAdoption` (`:14-46`):
    - `static func candidate(in:now:consumedOn:calendar:) -> ScheduleBlock?` (`:18-27`) — filters
      to enabled, app-bearing, in-interval, not-consumed-today blocks, then picks the one with the
      smallest `interval.startMinutes`; a tie is broken by `id.uuidString` ascending (`:22-27`,
      the "brief cannot settle" item 2).
    - `static func minutesToEnd(of:now:calendar:) -> Int?` (`:31-35`) — whole minutes to the
      block's end via `ScheduleInterval.endDate(onOrAfter:)`; nil under one minute.
    - `static func dayStamp(_:calendar:) -> String` (`:40-43`) — `yyyy-MM-dd` in the PASSED
      calendar, never `Calendar.current` (item 3).
- **`TitheTests/ScheduleAdoptionTests.swift`** (new, TitheTests target only) — 10 tests, all in
  the brief plus two the brief asked me to add (items 2 and 3).
- **`Tithe/AppGroup.swift`** — `AppGroup.Keys.scheduleConsumedOnSuffix = ".consumedOn"` added
  beside `schedulePrefix` (`:367,373`), with a doc comment naming FD-119 and what the mark means.
  No other line in the file changed.
- **`Tithe.xcodeproj/project.pbxproj`** — registered exactly as commit `f77ae74` registered
  `ShieldOrphanPolicy.swift` (app target only) and `ShieldWayOutTests.swift` (TitheTests only):
  - `ScheduleAdoption.swift`: 1 `PBXBuildFile` (app Sources phase `FFF00002`, id
    `4540394142C245338272FDC8`), 1 `PBXFileReference` (id `F565E811F3354CC9A47CD3CA`, path
    `Tithe/Models/ScheduleAdoption.swift`), 1 Models-group child entry, 1 app-target Sources-phase
    entry.
  - `ScheduleAdoptionTests.swift`: 1 `PBXBuildFile` (TitheTests Sources phase `FFF50002`, id
    `C2817B8B7416431F8548A32E`), 1 `PBXFileReference` (id `99FA53BB50A84D678CC8C4B0`), 1
    TitheTests-group child entry, 1 TitheTests-target Sources-phase entry.
  - Verified the app target's Sources phase is `FFF00002` and TitheTests' is `FFF50002` by reading
    each `PBXNativeTarget`'s `buildPhases` list before editing (`ShieldConfigExtension` uses
    `FFF20002`, `DeviceActivityMonitorExtension` uses `FFF30002` — neither file joins those, per
    the brief). `plutil -lint` on the edited `project.pbxproj`: OK.

## The three "brief cannot settle" items

1. **`endDate(onOrAfter:)` and the 13:20:30 / 13:59:30 expectations** — *verified-by-run*. Worked
   out by hand first: 13:20:30 → end 14:00:00, diff 39.5 min → `Int(39.5) = 39`, matches. 13:59:30
   → end 14:00:00, diff 0.5 min → `Int(0.5) = 0`, `0 >= 1` false → nil, matches. No change to
   `ScheduleInterval` or the brief's policy code was needed; `testMinutesToEndRoundsDownAndNever­
   ReturnsZeroOrLess` (`ScheduleAdoptionTests.swift:61-64`) passed as given, confirmed by the gate
   and full-suite runs.
2. **Tie-break on equal `startMinutes`** — added to `candidate`'s comparator (`ScheduleAdoption.
   swift:22-27`): `id.uuidString` ascending. New test `testTiesInStartTimeAreBrokenByIdAscending`
   (`ScheduleAdoptionTests.swift:50-59`) constructs two blocks with the same start, ids at opposite
   ends of the UUID string space, and asserts the lower-uuidString one wins in both array orders.
3. **`dayStamp` uses the passed calendar** — new test
   `testTheDayStampUsesThePassedCalendarNeverCalendarCurrent` (`:72-79`): one instant,
   `2026-09-19T03:30:00Z`, stamps `"2026-09-18"` in America/New_York and `"2026-09-19"` in UTC.
   This is also the kill test for mutant `b1-daystamp-current`.

Item 4 (no `AppGroup.defaults` reads in this task) — *verified-in-code*: `ScheduleAdoption.swift`
imports only `Foundation`; `ScheduleAdoptionTests.swift` has no `AppGroup` reference at all.

## Tests (10) and what each pins

| Test | Pins |
|---|---|
| `testABlockInProgressIsTheCandidate` | an enabled, in-interval, unconsumed block is returned |
| `testNothingIsACandidateOutsideItsInterval` | just-before-start and exactly-at-end are excluded |
| `testADisabledBlockIsNeverACandidate` | `isEnabled: false` excludes even mid-interval |
| `testABlockWithNoAppsIsNeverACandidate` | `appSelectionData: nil` excludes |
| `testABlockConsumedTodayIsNotAdoptedAgainToday` | today's mark excludes; a stale (last week's) mark does not |
| `testTheEarliestStartedOverlappingBlockWins` | of two overlapping blocks, smaller `startMinutes` wins |
| `testTiesInStartTimeAreBrokenByIdAscending` | equal `startMinutes` → smaller `id.uuidString` wins, either array order |
| `testMinutesToEndRoundsDownAndNeverReturnsZeroOrLess` | 39.5→39, 0.5→nil |
| `testTheDayStampIsTheLocalCalendarDay` | brief's original day-stamp case |
| `testTheDayStampUsesThePassedCalendarNeverCalendarCurrent` | same instant, two calendars, two different days |

*verified-by-run*: all 10 pass individually (full-suite log,
`.../task-1-logs/full-suite.log`, `Test Suite 'ScheduleAdoptionTests' passed … Executed 10 tests,
with 0 failures`).

## Red, honestly

Test and implementation were written together per the brief's verbatim code (Step 1 test file,
Step 2 implementation), so there was no separate "run the tests against nothing" red captured as
its own log — the brief hands over working code for both, and the task's real uncertainty was the
three settle-yourself items above, not whether the given code compiles. I did NOT fabricate a
red-run log for brief-verbatim code; I instead verified by manual arithmetic (item 1) and by
building tests whose only way to pass is the correct behavior (items 2, 3), then ran the mutants
below as the actual falsifiability check — each named mutant's dry-run confirms the anchor is
unique and the substitution really changes the file, and the run confirms the NAMED test fails on
the mutated code before the revert. *asserted-by-me*: this satisfies the spirit of "red before
green" for a task whose code was fully specified; *not-yet-checked*: whether the controller wants
a separate compile-red artifact for future brief-verbatim tasks (flagging for their judgment, not
guessing it).

## Mutants — all 5 killed, zero build failures, tree clean between

Harness: `scratchpad/lane-tools/scheduledblocks-task1-mutants.sh` (new, modeled byte-for-byte on
`shieldway-task1-mutants.sh`'s structure), sourcing the house `mutant-harness.sh`. Full run log:
`.superpowers/sdd/2026-09-18-scheduled-blocks-are-sessions/task-1-logs/mutants/run-all.log`.
Per-mutant logs in the same directory (`<name>.log`).

| Mutant | Change | Killed by | Log |
|---|---|---|---|
| `b1-ignores-consumed` | drops `&& consumedOn($0.id) != today` from the filter | `testABlockConsumedTodayIsNotAdoptedAgainToday` — 1 assertion failure | `mutants/b1-ignores-consumed.log` |
| `b1-ignores-enabled` | drops `$0.isEnabled &&` from the filter | `testADisabledBlockIsNeverACandidate` — 1 assertion failure | `mutants/b1-ignores-enabled.log` |
| `b1-zero-minutes` | `minutes >= 1` → `minutes >= 0` | `testMinutesToEndRoundsDownAndNeverReturnsZeroOrLess` — 1 assertion failure | `mutants/b1-zero-minutes.log` |
| `b1-latest-wins` | `.min { a, b in` → `.max { a, b in` | `testTheEarliestStartedOverlappingBlockWins` — 1 assertion failure | `mutants/b1-latest-wins.log` |
| `b1-daystamp-current` | `calendar.dateComponents(...)` → `Calendar.current.dateComponents(...)` | `testTheDayStampUsesThePassedCalendarNeverCalendarCurrent` — 1 assertion failure | `mutants/b1-daystamp-current.log` |

*verified-by-run* (`run-all.log`): every mutant reports `KILLED by <name> -> 1 assertion
failure(s)`, `restored (byte-identical to the pre-mutation copy)`, `tree clean (modified set ==
the run's own change set)`. No `BUILD FAILURE`, no `RUNNER FAILURE`, no `SURVIVED`, no `FAILED,
BUT NOT BY`. Final `git status --porcelain` printed by the script after the run equals the task's
own change set exactly:
```
 M Tithe.xcodeproj/project.pbxproj
 M Tithe/AppGroup.swift
?? Tithe/Models/ScheduleAdoption.swift
?? TitheTests/ScheduleAdoptionTests.swift
```

`b1-latest-wins` targets the tie-break-augmented comparator (`.min { a, b in ... }`), not the
brief's simpler one-line `.min { $0... < $1... }` — since the code now differs from the brief's
literal text (item 2), the mutant's anchor was written against my actual file rather than copied
from the brief. Reported per the constraints: "same observable effect" (still swaps earliest-wins
for latest-wins), substitution noted here.

The brief named `b1-latest-wins` as "`min` → `max`" without specifying the exact anchor text,
which is the only one of the five where I deviated from a literal quote in the brief; the other
four anchors are exact substrings of my file as written.

## Gates

- **`ScheduleAdoptionTests`, `ShieldWayOutTests`, `ScheduleServiceTests`** — *verified-by-run*,
  `.../task-1-logs/gate-tests.log`: `Test Suite 'ScheduleAdoptionTests' passed`, `Test Suite
  'ScheduleServiceTests' passed`, `Test Suite 'ShieldWayOutTests' passed`, `Test Suite 'Selected
  tests' passed`. 47 test cases passed, 0 failed.
- **Whole scheme build** — *verified-by-run*, `.../task-1-logs/build-whole-scheme.log`:
  `** BUILD SUCCEEDED **`. All targets compiled, including `ShieldConfigExtension` and
  `DeviceActivityMonitorExtension` (both link the shared `AppGroup.swift`). 14 pre-existing
  warnings, none in `ScheduleAdoption.swift` or `AppGroup.swift` (grep-checked).
- **Full iOS suite, erased lane simulator** — *verified-by-run*, `.../task-1-logs/full-suite.log`:
  `Test Suite 'All tests' passed … Executed 2462 tests, with 4 tests skipped and 0 failures (0
  unexpected) in 31.735 (32.870) seconds`. `** TEST SUCCEEDED **`.
  Reconciliation: baseline 2452 (Task 0's ledger entry) + 10 new `ScheduleAdoptionTests` = 2462.
  Exact match. 4 skipped matches baseline (pre-existing hardware-only skips, untouched by this
  task).
- Simulator `21BBED78-8619-4DEC-863D-BC0822AC0764` erased before the whole-scheme build and again
  before the full-suite run (two separate `xcrun simctl erase` calls, both exit 0).

## Self-review against the brief and Global Constraints

- **Interfaces produced** match the brief's contract exactly: `ScheduleBlock`, `ScheduleAdoption.
  candidate/minutesToEnd/dayStamp`, `AppGroup.Keys.scheduleConsumedOnSuffix`. *verified-in-code*.
- **Untouched files**: grep confirms no edit to `SessionService.swift`, `SessionPhase.swift`,
  `ShieldEnforcementService.swift`, `CalendarService.swift`, `ScheduleService.swift`,
  `DeviceActivityMonitorExtension/`, `ShieldActionExtension/`, `ShieldConfigExtension/`,
  `Schema*.swift`, `TitheMigrationPlan.swift`, `HomeStateResolver.swift`, or any of the nine
  money-path files — `git status --porcelain` shows only the four files this task's brief names.
  *verified-by-run*.
- **No member-facing string, no UI, no `#if REDESIGN_ENABLED` site, `scripts/ship-check.sh`
  untouched** — this task touched one model file, one AppGroup constant, one test file and the
  pbxproj; none of those are UI or copy. *verified-in-code*.
- **No `AppGroup.defaults` read in this task** (item 4 above) — *verified-in-code*.
- **Ruling B-2** (tests touching `AppGroup.defaults` snapshot/restore; new pure-policy tests use no
  defaults) — *verified-in-code*: `ScheduleAdoptionTests.swift` never references `AppGroup`.
- **Commit message and attribution** — used verbatim from the brief/plan Task 1 line, with the
  attribution line this session's system reminder specifies (Claude Fable 5.1), matching the
  plan's Global Constraints ("Commits end `Co-Authored-By: Claude Fable 5.1
  <noreply@anthropic.com>`").
- **Git discipline** — no push, reset, stash, clean, or `checkout --` used at any point; `git add`
  used by explicit path only (see commit below).

## Concerns

- None found that block this task. The one judgment call — substituting the tie-break-aware
  anchor text for `b1-latest-wins` rather than quoting the brief's unspecified exact string — is
  called out above and is, I believe, within "same observable effect... say so."
- Task 4's seed (later task) will need to build a `ScheduleBlock`/inject `consumedOn` the same way
  these tests do; nothing here blocks that, but it is not this task's concern to pre-build.
