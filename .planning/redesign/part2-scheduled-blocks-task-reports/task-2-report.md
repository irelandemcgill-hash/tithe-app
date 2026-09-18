# Task 2 report — `ScheduleService.ingest`, the adoption chokepoint

Plan: `.planning/plans/2026-09-18-scheduled-blocks-are-sessions.md`. Brief:
`.superpowers/sdd/2026-09-18-scheduled-blocks-are-sessions/task-2-brief.md`. Ledger rulings B-1 to
B-6: `progress.md`. BASE: `ed389d6`.

Every claim below is labelled *verified-in-code* (cite), *verified-by-run* (cite the log), or
*not-yet-checked*. **Nothing in this task ran against real Family Controls**: the simulator grants
no Family Controls authorization, `ManagedSettingsStore` shields nothing there, and the session
engine is a test double in every test here. The shield hand-off is therefore pinned by the App
Group key it writes and by a source scan — *not* by an observed shield. — *verified-by-run
(absence): no test in this task touches `ShieldEnforcementService` or a real store.*

## What changed

### `Tithe/Models/ScheduleAdoption.swift` — the policy gains ruling B-6

- `static func leftEarly(during:lastEarlyExit:now:calendar:) -> Bool` (`:22-25`, new) —
  *verified-in-code*. True only when the exit is on the same local day as `now` (by `dayStamp`, the
  passed calendar) **and** inside the block's interval. One rule, in one place, because `ingest`
  asks the same question when it decides which block to mark spent — a second spelling in the
  service is how two answers drift apart.
- `static func candidate(in:now:consumedOn:calendar:lastEarlyExit:)` (`:31-42`) —
  *verified-in-code*. Gains a **defaulted** `lastEarlyExit: Date? = nil` as the LAST parameter, so
  every Task 1 call site and every Task 1 test compiles and passes unchanged; the filter gains
  `&& !leftEarly(...)` (`:35`).

No other line of the file changed. `minutesToEnd` and `dayStamp` are untouched.

### `Tithe/Services/ScheduleService.swift`

- `var startScheduledSession: (_ durationMinutes: Int, _ selection: FamilyActivitySelection) -> Bool
  = { _, _ in false }` (`:60-70`) — *verified-in-code*. The engine's one chokepoint, injected. It
  takes a duration and a selection and **nothing else**. The default REFUSES: unwired must never be
  the permissive answer when money is attached (the mirror of `liveSessionHoldsShields` defaulting
  to "keep").
- `static let sessionActivityName = "tithe.focus.session"` (`:72-76`) — *verified-in-code*.
- `unregister` (`:225-227`) — *verified-in-code*. Removes
  `"\(prefix)\(uuid)\(AppGroup.Keys.scheduleConsumedOnSuffix)"` with the other per-schedule keys.
  The lift guard (`ShieldOrphanPolicy.mayLift` + `ShieldIntervalArbitration.unregisterClears`) and
  its ordering ahead of `stopMonitoring` are byte-identical to `ed389d6`.
- `static func block(from:calendar:) -> ScheduleBlock` (`:237-245`) — *verified-in-code*. Hour and
  minute read in the PASSED calendar.
- `@MainActor @discardableResult func ingest(schedules:now:calendar:lastEarlyExit:) -> UUID?`
  (`:247-290`) — *verified-in-code*. In order: mark any in-progress block the member paid to leave
  inside today as spent (`:264-271`); ask the policy for a candidate, minutes and a decodable
  selection (`:273-278`); call the closure, and on a refusal log one `TitheLog.schedule.notice` and
  return nil having written nothing (`:280-283`); on success write
  `AppGroup.Keys.shieldOwnerActivity = Self.sessionActivityName` and the consumed stamp, then
  return the block's id (`:284-289`).

### `TitheTests/ScheduleAdoptionTests.swift`

Four tests added to `ScheduleAdoptionTests` (ruling B-6, pure — no defaults, no services) and a new
`ScheduleIngestTests` class with twelve. The class is new, the FILE is not: the project has no
file-system-synchronized groups, so a new test file is four `project.pbxproj` edits and a new class
in a registered file is none. `project.pbxproj` is **unchanged by this task**.

## The session activity name, and how it is pinned

`ShieldEnforcementService.swift:37` reads
`private static let activityName = DeviceActivityName("tithe.focus.session")` — *verified-in-code*.
It is `private`, so `ScheduleService` cannot reference it, and the file is on this plan's
never-edit list. `ScheduleService.sessionActivityName` mirrors the literal, and
`testTheSessionActivityNameMirrorsShieldEnforcementServicesOwn` (`ScheduleAdoptionTests.swift:345`)
scans that file with `//` comments stripped for
`DeviceActivityName("\(ScheduleService.sessionActivityName)")` — the same technique
`ShieldWayOutTests.testTheMonitorExtensionsOwnerPrefixesMatchTheAppsConstants` uses on the monitor
extension. A drift in either file fails the pin. *verified-by-run* (gate log).

Why it matters (Gap Audit B6): without the hand-off the owner key still names the SCHEDULE, so the
block's own `intervalDidEnd` clears the shared store and sets `tithe.session.isActive = false` from
the extension at the block's end — racing, and beating, the live session's own completion. Mutant
`b2-no-owner-handoff` is that defect, and it dies.

## The `@MainActor` decision

`ingest` is annotated `@MainActor`; `ScheduleService` itself is left non-isolated, exactly as the
brief and ruling say. The smallest thing that compiled with **no new concurrency warning** was to
annotate the nine test methods that call `ingest` with `@MainActor` — no `MainActor.assumeIsolated`
anywhere, no `async`, no expectations. `testUnregisterAlsoRemovesTheConsumedMark` and the two
source pins call nothing main-actor-isolated and are left plain. — *verified-by-run*: the
whole-scheme build (`task-2-logs/build-1.log`) emits the same warnings as `ed389d6` and none in a
file this task touched (list below).

## Tests

### `ScheduleAdoptionTests` (+4, ruling B-6)

| Test (`:line`) | What it pins |
|---|---|
| `testAnEarlyExitInsideTheBlockTodayStopsItBeingAdopted` (`:74`) | an exit at 13:05 inside a 13:00–14:00 block, asked at 13:20, is not a candidate — they paid to leave |
| `testAnEarlyExitInsideTheSameBlockLastWeekDoesNotStopTodaysBlock` (`:81`) | last Friday's exit is inside the same weekly interval but a different occurrence; still a candidate |
| `testAnEarlyExitBeforeTheBlockBeganDoesNotStopIt` (`:88`) | 11:30 today says nothing about this afternoon's block; still a candidate |
| `testNoEarlyExitRecordLeavesTheBlockAdoptable` (`:97`) | a NATURAL end leaves no record, and the rest of the block is still the member's own schedule |

### `ScheduleIngestTests` (12)

| Test (`:line`) | What it pins |
|---|---|
| `testAnInProgressBlockIsAdoptedAsARealSessionForTheMinutesLeftToItsEnd` (`:201`) | (a) returns the id; the closure saw **39** minutes and one decoded selection; `.consumedOn == "2026-09-18"`; `tithe.shield.ownerActivity == ScheduleService.sessionActivityName` |
| `testASecondIngestAMinuteLaterAdoptsNothing` (`:223`) | the consumed stamp is written in the shape `dayStamp` reads back, with the same calendar (Task 1 review's minor): one block, one session, once a day |
| `testAnEngineRefusalAdoptsNothingConsumesNothingAndHandsOverNoOwnership` (`:236`) | (b) all four negatives of D-B3: nil returned, not consumed, no owner written, `MockShieldStore.clears == 0` — and the start WAS attempted |
| `testABlockAlreadyConsumedTodayNeverReachesTheEngine` (`:253`) | (c) the closure is never called |
| `testABlockThatIsNotRunningNeverReachesTheEngine` (`:264`) | (d) a minute before the start and the end minute itself both start nothing |
| `testAServiceNobodyWiredAdoptsNothing` (`:280`) | (e) the default closure refuses: nothing started, nothing consumed, no owner |
| `testASelectionThatWillNotDecodeStartsNothingAndConsumesNothing` (`:288`) | (g) undecodable `appSelectionData` starts nothing AND does not spend the block |
| `testAnEarlyExitInsideTheBlockTodayStartsNothingAndSpendsTheBlock` (`:302`) | ruling B-6 at the service: the closure is never called and `.consumedOn` IS written today |
| `testASessionThatEndedNaturallyMidBlockLeavesTheRestOfTheBlockAdoptable` (`:315`) | `lastEarlyExit == nil` with a block in progress still adopts |
| `testUnregisterAlsoRemovesTheConsumedMark` (`:328`) | (f) `unregister` removes `.consumedOn` with the other per-schedule keys |
| `testTheSessionActivityNameMirrorsShieldEnforcementServicesOwn` (`:345`) | the mirrored literal is the one `ShieldEnforcementService` monitors (source scan, comments stripped) |
| `testIngestReadsNoPerBlockTerms` (`:355`) | STANDING TERMS ONLY: the body of `ingest` names neither `redirectMethod` nor `redirectAmount` (source scan of the slice `func ingest(` → `func makeWeeklySchedule`) |

App Group hygiene (ruling B-2): `setUp` saves and removes `tithe.shield.ownerActivity`,
`tithe.session.isActive` and every `tithe.schedule.`-prefixed key; `tearDown` removes them again and
restores whatever was saved. Fixed `Calendar` (gregorian, America/New_York) and fixed ISO dates
throughout — no `Calendar.current`, no `Date()`. — *verified-in-code* (`ScheduleAdoptionTests.swift:145-172`).

## Mutants

Harness: `scratchpad/lane-tools/mutant-harness.sh`, driven by
`scratchpad/lane-tools/scheduledblocks-task2-mutants.sh` (new). Both directions dry-run in memory,
including the round trip, before a byte was written — `DRYONLY=1` pass, all six OK. Revert is the
inverse substitution; `$ORIG` copies are the independent equality check. Logs:
`task-2-logs/mutants/<name>.log`, console roll-up `task-2-logs/mutants/console.txt`. — *all
verified-by-run*.

| Mutant | The defect it is | Killed by | Log |
|---|---|---|---|
| `b2-consume-on-refusal` | consumes the block BEFORE the engine agrees — a refusal burns the member's block for the day | `testAnEngineRefusalAdoptsNothingConsumesNothingAndHandsOverNoOwnership` (1 assertion) | `b2-consume-on-refusal.log` |
| `b2-no-owner-handoff` | ownership never passes to the session — Gap Audit B6 race restored | `testAnInProgressBlockIsAdoptedAsARealSessionForTheMinutesLeftToItsEnd` (1) | `b2-no-owner-handoff.log` |
| `b2-no-consume` | the once-a-day mark is never written — the next foreground adopts the same block again | `testASecondIngestAMinuteLaterAdoptsNothing` (2) | `b2-no-consume.log` |
| `b2-default-adopts` | the unwired default returns true — a service nobody wired reports a session started | `testAServiceNobodyWiredAdoptsNothing` (3) | `b2-default-adopts.log` |
| `b2-ignores-early-exit` | the policy stops seeing the paid exit (ruling B-6) | `testAnEarlyExitInsideTheBlockTodayStopsItBeingAdopted` (1) | `b2-ignores-early-exit.log` |
| `b2-reads-block-terms` | `_ = schedules.first?.redirectAmount` inside `ingest` — per-block terms on a money path | `testIngestReadsNoPerBlockTerms` (1) | `b2-reads-block-terms.log` |

Six of six KILLED by the named pin, zero build failures, zero runner failures, every revert
byte-identical to its pre-mutation copy, tree clean (modified set == the run's own change set)
between every mutant. One file per mutant: five on `ScheduleService.swift`, one on
`ScheduleAdoption.swift` (`b2-ignores-early-exit`).

**Tooling result, reported honestly:** the first invocation of the mutant script was killed by me
about a minute in, because I misread an empty console as a hang. Nothing was banked from it; I
reverted the one written mutation by the inverse substitution and confirmed byte-identity against
`$ORIG` before re-running from scratch. The script now cycles the simulator once before any
mutation is written. All six results above come from the single clean re-run.

## Gates and the full suite

- **Whole scheme builds** — *verified-by-run*: `task-2-logs/build-1.log`, `exit=0`. Warnings are the
  same set `ed389d6` produces (`EditorialImageView.swift:57`, `TitheApp.swift:171`,
  `ShieldWayOutTests.swift:117` and `:390`, plus two Firebase build-phase warnings). **No warning in
  any file this task touched**, and no new concurrency warning — the `@MainActor` annotation on
  `ingest` and on the nine calling tests introduced none.
- **Gates** (`ScheduleAdoptionTests`, `ScheduleIngestTests`, `ScheduleServiceTests`,
  `ShieldWayOutTests`, `CalendarServiceTests`) — *verified-by-run*: `task-2-logs/gate-tests.log`,
  **106 executed / 106 passed / 0 failed / 0 skipped**, `exit=0`.
- **Full iOS suite, erased lane simulator** (`scheduledblocks-task2-full.sh`) — *verified-by-run*:
  `task-2-logs/full-suite.log:8118` —
  `Executed 2478 tests, with 4 tests skipped and 0 failures (0 unexpected)`; `** TEST SUCCEEDED **`
  at `:8128`. Exactly **2462 + 16**: `ScheduleAdoptionTests` 14 (`:6702-6703`, was 10),
  `ScheduleIngestTests` 12 (`:6735-6736`, new). Executed 2478 / passed 2474 / failed 0 / skipped 4.
- `scripts/ship-check.sh` untouched; `Tithe.xcodeproj/project.pbxproj` untouched; no file on the
  never-edit list was opened for writing. `git status` clean at the commit.

## Where I chose the conservative answer

1. **The consumed mark on the B-6 skip is written first, before anything reads the marks**
   (`ScheduleService.swift:264-271`). The ruling only requires the mark; writing it ahead of the
   candidate query means the mutant that blinds `candidate` to the early exit still cannot adopt
   through `ingest`. Two guards on the "never re-shield a member who paid to leave" rule, not one.
   (The pure-policy pin is what kills `b2-ignores-early-exit`; the belt is `ingest`'s own write.)
2. **The skip loop spends every enabled in-progress block containing the exit**, including one whose
   `appSelectionData` is nil and which could never be adopted anyway. A harmless extra write; the
   dangerous direction is failing to spend one that could be adopted.
3. **An undecodable selection does NOT spend the block**
   (`testASelectionThatWillNotDecodeStartsNothingAndConsumesNothing`). The brief's (g) only required
   "never called, nothing consumed"; I read that as deliberate. A store that will not decode is a
   fault to heal, not a block the member has spent — the same reasoning as the empty↔unreadable
   split elsewhere in this codebase.
4. **`lastEarlyExit` is the LAST parameter of `candidate`**, so every Task 1 call site and every
   Task 1 test compiles and passes byte-unchanged. No Task 1 test was edited.
5. **The `code`/`slice` source-scan helpers are a local copy** in `ScheduleIngestTests`
   (`:362-386`) rather than a widening of `ShieldWayOutTests`' `private static` ones. The
   constraint says every existing `ShieldWayOutTests` stays green **unchanged**; a one-word
   visibility edit to that file would have been a change to it. ~20 duplicated lines is the price.
6. **A new CLASS in an existing registered test file**, not a new file — no `project.pbxproj` edit,
   which is the change most likely to collide with the controller's parallel work.
7. **`@MainActor` on `ingest` only.** `ScheduleService` stays non-isolated so `register`,
   `unregister` and `reRegisterAll` keep their current call sites unchanged.
8. **No `MainActor.assumeIsolated` anywhere.** Task 3 is where the background-refresh handler has
   to hop to the main actor; `ingest` being `@MainActor` makes an off-main call a compile error
   there, which is the point.

## Self-review

**Against THE STAKES.**

- *Never start one the member did not schedule* — the only path to the closure is a block that is
  `isEnabled`, whose interval contains `now`, that names apps, and whose apps decode. Pinned by
  `testABlockThatIsNotRunningNeverReachesTheEngine`,
  `testASelectionThatWillNotDecodeStartsNothingAndConsumesNothing`, and Task 1's
  `testADisabledBlockIsNeverACandidate` / `testABlockWithNoAppsIsNeverACandidate` (unchanged, still
  green). — *verified-by-run*.
- *Never start one twice* — the consumed stamp is written with `ScheduleAdoption.dayStamp` and the
  same calendar it is read back with, on the successful path only.
  `testASecondIngestAMinuteLaterAdoptsNothing`; mutant `b2-no-consume`. Beyond that, the engine's
  own gate refuses while a session is live (Global Constraints) — not this function's guard, and
  *not-yet-checked here* because the closure is a double.
- *Never re-shield a member who just paid to leave* — ruling B-6, two guards (see conservative 1).
  `testAnEarlyExitInsideTheBlockTodayStartsNothingAndSpendsTheBlock` plus four pure-policy tests;
  mutant `b2-ignores-early-exit`.
- *Never pass terms of its own* — `ingest` takes no method and no amount, and
  `testIngestReadsNoPerBlockTerms` scans the body (comments stripped) for both names. Mutant
  `b2-reads-block-terms` dies on it. — *verified-by-run*.

**Against the brief.** (a)–(g) all present and named above; the brief's `ingest` body is
implemented as written apart from the two ruling-driven additions (`lastEarlyExit`, the skip-write)
and one substitution: the brief wrote `ScheduleAdoption.dayStamp(now, calendar: calendar)` inline at
the consume site, I hoisted it to `let today` (`:261`) so the stamp written and the stamp compared
are literally the same value — that IS the Task 1 review's minor.

**Against the rulings.** B-2 (every touched key snapshotted and restored) — done, including every
`tithe.schedule.`-prefixed key, not just the two named. B-3 (no member-facing string, no surface,
no `#if REDESIGN_ENABLED`) — the diff contains no string literal that reaches a screen; the two new
`TitheLog.schedule.notice` lines are console-only. B-6 — implemented as ruled, with the parameter
defaulted so Task 1's tests are untouched.

**Open / not settled by me.**

- D-B3 is still unruled. I built refusal as "adopt nothing, clear nothing, consume nothing, write no
  owner" per the brief, and pinned all four. If the founder rules otherwise, the change is one
  guard body and one test.
- `FamilyActivitySelection()` with no tokens encodes and decodes fine in the test host —
  *verified-by-run* (test (a) asserts a decoded selection reached the closure and passes). The
  ENGINE's refusal of an empty selection was not exercised and is *not-yet-checked*: Task 4's
  concern.
- Nothing here ran against real Family Controls. The shield hand-off is pinned by the App Group key
  and by a source scan against `ShieldEnforcementService.swift`, not by an observed shield on a
  device. Task 4's captures are where that becomes evidence.

**Commit:** `d7d6e78`, tree clean, nothing pushed.

