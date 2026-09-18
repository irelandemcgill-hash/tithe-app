# Task 1 report — the three pure policies (shield way out, F-26)

Commit: `f77ae74`. Base: `8df2d27`. Branch `redesign-2026-09`. Lane: Xcode at `/Applications/Xcode.app`, sim
`21BBED78-8619-4DEC-863D-BC0822AC0764` (tithe-p3-sim), DerivedData `tithe-redesign-p3`.

Every claim below is labelled **verified-in-code** (I read the cited `file:line`),
**verified-by-run** (a command produced it and the log is named), or **not-yet-checked**.

---

## 1 · What was created and changed

| File | Change | Symbols |
|---|---|---|
| `Tithe/Models/ManagedSettingsStore+Tithe.swift` (modify) | added one static function to `ShieldIntervalArbitration` | `unregisterClears(ownerActivity:unregisteringActivity:) -> Bool` at `:64` |
| `Tithe/Models/ScheduleInterval.swift` (create) | the weekly interval | `struct ScheduleInterval: Equatable` `:12`, `contains(_:calendar:)` `:17`, `endDate(onOrAfter:calendar:)` `:24` |
| `Tithe/Models/ShieldOrphanPolicy.swift` (create) | the pure verdict | `enum ShieldOrphanPolicy` `:5`, `enum Verdict: Equatable { keep, clear(reason:) }` `:6`, `phaseHoldsShields(_:)` `:16`, `verdict(shieldsUp:phaseHoldsShields:sessionIsActiveFlag:ownerActivity:ownerScheduleInInterval:calendarEventInProgress:)` `:47` |
| `TitheTests/ShieldWayOutTests.swift` (create) | 8 tests | see §6 |
| `Tithe.xcodeproj/project.pbxproj` (modify) | registration of the three new files | see §5 |

No UI, no integration, no Family Controls at run time. No member-facing string. No
`#if REDESIGN_ENABLED` site (these are route-independent models). Nothing on the never-edited
list was touched — `SessionService.swift`, `SessionPhase.swift`, `ShieldEnforcementService.swift`,
`DeviceActivityMonitorExtension/`, `ShieldActionExtension/`, `Schema*.swift`,
`TitheMigrationPlan.swift` and the nine money-path files were READ only (**verified-by-run**:
`git status --porcelain` after the mutant run lists exactly the five paths in the table).

Two lane scripts were added under the gitignored `scratchpad/lane-tools/`
(`shieldway-task1-focused.sh`, `shieldway-task1-full.sh`, `shieldway-task1-mutants.sh`), modelled
on the setup-flow lane's.

### One deviation from the brief's literal text, stated

`ShieldOrphanPolicy.verdict` uses `CalendarService.startActivityPrefix` rather than the literal
`"tithe.calendar.session."`. See §4.

`unregisterClears` carries a doc comment the brief did not specify, recording why it is stricter
than its sibling `intervalEndClears` (a missing owner clears there, `:52-55`, and does NOT clear
here). Behaviour is exactly the brief's one-liner.

---

## 2 · The `SessionPhase` table

`enum SessionPhase` is declared at `Tithe/Models/SessionPhase.swift:9` (not
`Tithe/Services/SessionPhase.swift` — the brief's guess at the path; **verified-in-code** by
`grep -rn "enum SessionPhase"`, one hit). Twelve cases, two with associated values. The switch in
`ShieldOrphanPolicy.phaseHoldsShields` has one case per line, associated values bound with `_`,
and no `default:` — a thirteenth phase will not compile until someone decides.

All twelve decisions are **verified-in-code**.

| Phase | Holds shields? | Justification (`file:line`) |
|---|---|---|
| `.active(scheduledEnd:)` | **yes** | `SessionPhase.swift:17` "Session is running"; `SessionPhase.shieldsUp` `:142`; `SessionService.canStartSession` refuses a new start from it, `SessionService.swift:253-255` |
| `.earlyExitUnlock` | **yes** | `SessionPhase.swift:19-26` — "shields stay up the whole time … nothing about the session's protection changes just because the member is looking at the door"; `:142`; refused by `canStartSession` `:253-255` |
| `.earlyExitPending` | **yes** | `SessionPhase.swift:113-119` — "`confirmEarlyExit()` does not call `shieldService.clearShields()` on the `.earlyExitPending` entry"; `:142`; `canStartSession` `:253-255` |
| `.earlyExitConfirm` | **yes** | `SessionPhase.swift:32-36`, `:113-119` — "`confirmTitheAndExit()` only clears shields on the way OUT"; `:142`; `canStartSession` `:253-255` |
| `.fitnessConsequenceActive(scheduledEnd:)` | **yes** | the earn-back lock: `SessionPhase.swift:48-50` "shields remain until goal met or DeviceActivity intervalDidEnd"; `:143`; `canStartSession` `:253-255`; entered at `SessionService.swift:1455` |
| `.idle` | no | `SessionPhase.swift:11`, `:145`; `canStartSession` lets a new session start from it, `SessionService.swift:250-252` |
| `.setup` | no | `SessionPhase.swift:14` "Not yet started"; `:145`; `beginSetup()` `SessionService.swift:240-242`; `canStartSession` `:250-252` |
| `.earlyExit` | no | `SessionService.swift:601` `shieldService.clearShields()` precedes `phase = .earlyExit` at `:635`; `SessionPhase.swift:145`; `canStartSession` `:250-252` |
| `.fitnessExitDecision` | no | `SessionService.swift:524` `shieldService.clearShields()` in the wellbeing branch precedes `phase = .fitnessExitDecision` at `:544`; `SessionPhase.swift:121-127` states this explicitly ("by the time this case is ever read, shields are already down") and `:145` |
| `.completed` | no | `completeNaturally()` clears at `SessionService.swift:1534` before `phase = .completed` at `:1571`; `SessionPhase.swift:146` |
| `.fitnessConsequenceCompleted` | no | `SessionService.swift:1458-1463` — "Shields were already cleared by FitnessConsequenceService"; `SessionPhase.swift:52-53`, `:146` |
| `.fitnessConsequenceExpired` | no | `SessionService.swift:1466-1471` — "Shields cleared by DeviceActivityMonitorExtension.intervalDidEnd"; `SessionPhase.swift:55-56`, `:146` |

**The brief's case list was incomplete, and the gap is recorded rather than guessed.** It named
`.active`, "every early-exit-pending / confirm phase" and `.fitnessConsequenceActive` as holding,
and `.idle / .setup / .completed / .earlyExit / .fitnessConsequenceCompleted /
.fitnessConsequenceExpired` as not. That is ten of twelve: `.earlyExitUnlock` and
`.fitnessExitDecision` are absent from both lists. Read against the enum they fall on opposite
sides — `.earlyExitUnlock` holds, `.fitnessExitDecision` does not — and the code says so in
prose as well as in structure (`SessionPhase.swift:19-26` and `:121-127`). Both also match the
bias-to-keep rule: the only one of the two that is uncertain by analogy is
`.fitnessExitDecision`, and its `false` is not an inference but a statement of what
`confirmEarlyExit()` has already done by the time the phase exists.

**Note, deliberate duplication (verified-in-code).** `SessionPhase.shieldsUp`
(`SessionPhase.swift:140-149`) already reaches the same twelve answers, and is itself exhaustive
with no `default:`. `phaseHoldsShields` restates them rather than delegating. The reason is in
the source comment at `ShieldOrphanPolicy.swift:9-15`: `shieldsUp` is the session engine's own
property and also gates the Live Activity seam, so a future change there must not silently
change what the orphan sweep is willing to tear down. Both switches stop a new phase. The cost
is one table to keep in step; no test couples them, so a deliberate divergence stays possible.

---

## 3 · The overnight-block finding: **rejected — `ScheduleInterval` kept as written**

**verified-in-code.** `ScheduleEditorView.save()` (`Tithe/Screens/Schedules/ScheduleEditorView.swift:297-300`)
is `guard endMinutes > startMinutes else { showTimeError = true; return }` — an end at or before
the start never becomes a row.

Two further facts make this stronger than the editor alone, and both were read because the editor
is not the only writer of a `FocusSchedule`:

1. **The registration cannot express an overnight block at all.** `ScheduleService.makeWeeklySchedule`
   (`ScheduleService.swift:126-150`) builds `intervalStart` and `intervalEnd` with **the same**
   `weekday: schedule.dayOfWeek` (`:133-143`). Even a row that somehow carried a 23:00→01:00 pair
   would register as a same-weekday interval. This is the decisive fact, and it is the one pinned
   behaviourally.
2. **The other two writers cannot produce one either.** `StartingScheduleFlowView.acceptAll`
   (`:221-226`) and `RedesignOnboardingContainerView`'s `ScheduleWriter` (`:191-196`) both compute
   `end = start + durationMinutes`, and `StartingScheduleBuilder`'s anchors top out at 22:00
   (`StartingScheduleBuilder.swift:33-44`) with a maximum duration of 60 minutes (`:50-55`) — 23:00
   is the latest end reachable. `TabSeed.swift:172-173` is DEBUG seed data, both blocks intraday.

So `contains` keeps `wd == weekday && start <= now < end` with no wrap, and `endDate(onOrAfter:)`
keeps the same-day `bySettingHour`. Two pins were added (§6): a **behavioural** one on
`makeWeeklySchedule`'s same-weekday registration (the function is internal and takes an injected
center, so it is genuinely callable), and a **source** pin on the editor's rejection, because
`save()` is a `private func` on a `View` and cannot be called from the test target.

---

## 4 · The calendar-prefix finding: **a constant exists — the literal was not kept**

**verified-in-code.** `CalendarService.startActivityPrefix = "tithe.calendar.session."` at
`Tithe/Services/CalendarService.swift:99`, `static`, internal, in the app target, and it is the
ORIGIN of the name (`activityName(for:)` builds `"\(startActivityPrefix)\(start).\(eventId)"` at
`:227-229`). `ShieldOrphanPolicy` is app-target-only, so it is reachable. `verdict` uses it.
`AppGroup.Keys` has no calendar prefix (it has `calendarSyncEnabled`, `calendarPendingEvent`,
`calendarSelectedIDs` — `AppGroup.swift:361-369`); `AppGroup.Keys.schedulePrefix`
(`AppGroup.swift:356`) is used for the schedule side exactly as the brief wrote it.

There is a third copy of the same string: `ShieldIntervalArbitration.calendarPrefix`
(`ManagedSettingsStore+Tithe.swift:21`), which exists so the monitor extension can read it. It
was NOT used here — `ShieldOrphanPolicy` is app-only, so the origin constant is the shorter
dependency.

**The drift risk the brief's fallback pin was for is real and was pinned anyway.** The extension
that WRITES `tithe.shield.ownerActivity` uses its own private literals —
`DeviceActivityMonitorExtension.swift:28` `private let schedulePrefix = "tithe.schedule."` and
`:30` `private let calendarPrefix = "tithe.calendar.session."` — and that target is unreachable
from `TitheTests`. Nothing in the suite pinned those two literals before
(**verified-by-run**: `grep -rn "ShieldIntervalArbitration"` shows `CalendarServiceTests` pins
`calendarStartDefers` and `intervalEndClears` only, never the prefixes).
`testTheMonitorExtensionsOwnerPrefixesMatchTheAppsConstants` now source-scans that file for both
literals, spelled from `AppGroup.Keys.schedulePrefix` and `CalendarService.startActivityPrefix`.
If the extension's spelling drifts, every owner classification silently becomes "session-owned"
and the sweep starts clearing live schedule shields — the pin is the tripwire.

---

## 5 · pbxproj registration (ruling R-SH2)

Done with `scratchpad/lane-tools/pbxadd.py`, the house helper, which clones an anchor's four
lines (PBXBuildFile, PBXFileReference, group children, target Sources) with fresh 24-hex ids.

| File | Anchor | Target(s) joined | Sources phase |
|---|---|---|---|
| `TitheTests/ShieldWayOutTests.swift` | `RedesignTokenPinTests.swift` | `TitheTests` only | the phase at `project.pbxproj:2725` |
| `Tithe/Models/ScheduleInterval.swift` | `CommunityModels.swift` | app (`Tithe`) only | the phase at `:2376` |
| `Tithe/Models/ShieldOrphanPolicy.swift` | `CommunityModels.swift` | app (`Tithe`) only | the phase at `:2376` |

`SessionPhase.swift` was the first anchor tried for the two model files and was rejected by the
helper (its ids are the legacy 8-hex `AAA00070`/`BBB00070` form, which the helper's regex does not
match); `CommunityModels.swift` is the same kind of file — a plain model under `Tithe/Models/`,
app target only — with modern ids. **verified-by-run**: the helper failed loudly and wrote
nothing (`git diff --stat` unchanged at that point), then succeeded on the second anchor.

`ScheduleInterval.swift` did NOT join the `ShieldConfigExtension` target — that membership is
Task 4's, per R-SH2. `ShieldOrphanPolicy.swift` is app-only and references `SessionPhase`,
`AppGroup.Keys.schedulePrefix` and `CalendarService.startActivityPrefix`, all app-target symbols.

**Ruling R-SH1 discharged (verified-by-run).** `ManagedSettingsStore+Tithe.swift` is in three
Sources phases (`:2349` ShieldConfigExtension, `:2470` app, `:2717` DeviceActivityMonitorExtension).
The whole scheme built with the added function: `green-2.log` shows
`ValidateEmbeddedBinary … ShieldActionExtension.appex` and `… DeviceActivityMonitorExtension.appex`
succeeding, and the run reached `** TEST SUCCEEDED **`. Neither extension's source file was
touched.

---

## 6 · The tests and what each pins

`TitheTests/ShieldWayOutTests.swift`, 8 tests. The first four are the brief's, verbatim.

| Test | `:line` | Behaviour pinned |
|---|---|---|
| `testAScheduleIntervalContainsOnlyItsOwnWeekdayAndMinutes` | `:19` | a block matches its own weekday only, is half-open (`start` inside, `end` outside), and does not leak to the next day |
| `testAScheduleIntervalNamesItsEnd` | `:28` | `endDate(onOrAfter:)` returns the block's own end on the same day, from a moment inside it |
| `testUnregisteringLiftsOnlyAShieldThatScheduleOwns` | `:33` | unregister clears only when the owner IS the unregistering activity: never a session's shield, never another schedule's, never a shield with no owner |
| `testTheOrphanVerdictIsBiasedToKeep` | `:43` | the five keeps (no shields, live phase, engine flag, schedule in interval, calendar event in progress) and the four clears (schedule outside its interval, calendar with no event, no owner, session-owned with nothing live) |
| `testEveryPhaseDecidesWhetherShieldsAreLegitimatelyUp` | `:69` | the twelve-row table of §2, each row carrying its justifying `file:line` as the assertion message; `.active` and `.fitnessConsequenceActive` constructed with a real `scheduledEnd` |
| `testAWeeklyBlockIsRegisteredEntirelyWithinOneWeekday` | `:108` | behavioural: `makeWeeklySchedule` puts the same weekday on `intervalStart` and `intervalEnd` even for a 23:00→01:00 row — the fact `ScheduleInterval`'s no-wrap shape rests on |
| `testTheScheduleEditorRefusesAnEndThatIsNotAfterItsStart` | `:124` | source pin on `guard endMinutes > startMinutes else` in `ScheduleEditorView.swift` (`save()` is private on a `View`) |
| `testTheMonitorExtensionsOwnerPrefixesMatchTheAppsConstants` | `:134` | source pin: the monitor extension's two private owner prefixes equal `AppGroup.Keys.schedulePrefix` and `CalendarService.startActivityPrefix` |

Both source pins strip `//` comments before scanning (house convention, `ShieldWayOutTests.swift:145-156`),
so a doc comment cannot satisfy them. No test writes `AppGroup.defaults`, so R-SH3's tearDown
obligation does not arise.

**Test-first, and the red is recorded (verified-by-run).** The test file was written and
registered before any of the three sources existed. `task-1-logs/red-1.log` — 38 compiler errors,
first at `:1244`: `ShieldWayOutTests.swift:20:21: error: cannot find 'ScheduleInterval' in scope`,
plus `type 'ShieldIntervalArbitration' has no member 'unregisterClears'` (`:1250`) and
`cannot find type 'ShieldOrphanPolicy' in scope` (`:1265`); `** TEST FAILED **` at `:1410`. This
is the compile red the brief names as the honest first red; the assertion reds are the mutants.

---

## 7 · Mutants (verified-by-run)

House harness `scratchpad/lane-tools/mutant-harness.sh`, driven by
`scratchpad/lane-tools/shieldway-task1-mutants.sh`. Both substitution directions were dry-run in
memory before a byte was written (round trip proved to restore the original) for all four; one
file per mutant; the revert is the inverse substitution; `verify`/`clean` teed into each log.

| Mutant | File | Substitution | Killed by | Log |
|---|---|---|---|---|
| `s1-unregister-any` | `ManagedSettingsStore+Tithe.swift` | `ownerActivity == unregisteringActivity` → `true` | `testUnregisteringLiftsOnlyAShieldThatScheduleOwns`, **3** assertion failures | `task-1-logs/mutants/s1-unregister-any.log` |
| `s1-interval-weekday` | `ScheduleInterval.swift` | `let m = c.minute, wd == weekday else` → `let m = c.minute else` (the weekday check dropped) | `testAScheduleIntervalContainsOnlyItsOwnWeekdayAndMinutes`, **1** assertion failure (the Saturday row) | `task-1-logs/mutants/s1-interval-weekday.log` |
| `s1-verdict-flag` | `ShieldOrphanPolicy.swift` | `if phaseHoldsShields \|\| sessionIsActiveFlag { return .keep }` → `if phaseHoldsShields { return .keep }` | `testTheOrphanVerdictIsBiasedToKeep`, **1** assertion failure | `task-1-logs/mutants/s1-verdict-flag.log` |
| `s1-phase-active` | `ShieldOrphanPolicy.swift` | `case .active(_): return true` → `return false` | `testEveryPhaseDecidesWhetherShieldsAreLegitimatelyUp`, **1** assertion failure | `task-1-logs/mutants/s1-phase-active.log` |

All four: **KILLED by the named test**, zero build failures, zero runner failures, each log
carrying `restored (byte-identical to the pre-mutation copy)` and `tree clean (modified set ==
the run's own change set)`. `git status --porcelain` after the run equals the task's own change
set — the five paths of §1 and nothing else. No mutant needed substituting for a
non-type-checking one; each was written as the brief names it. (`s1-interval-weekday` leaves `wd`
bound and unused, which is a warning, not an error — the project sets no
`SWIFT_TREAT_WARNINGS_AS_ERRORS`, **verified-by-run** by `grep` over `project.pbxproj`, and the
harness's build-failure classifier reported none.)

---

## 8 · Suite results (verified-by-run)

**Gate set** — `ShieldWayOutTests`, `CalendarServiceTests`, `ScheduleServiceTests`,
`ShieldCopyTests` — `task-1-logs/green-2.log`:

| Suite | Executed | Failed | Line |
|---|---|---|---|
| `CalendarServiceTests` | 43 | 0 | `green-2.log:1176` |
| `ScheduleServiceTests` | 6 | 0 | `:1192` |
| `ShieldCopyTests` | 13 | 0 | `:1221` |
| `ShieldWayOutTests` | **8** | 0 | `:1240` |
| total | **70** | 0 | `:1242` — `** TEST SUCCEEDED **` at `:1252` |

**The first attempt at this run hung and was re-run, as the constraints require.**
`task-1-logs/green-1.log:2470`, verbatim:
`Testing failed: Tithe (76722) encountered an error (The test runner hung before establishing connection.)`
— a tooling result, not a test failure (the build itself had completed, including both
extensions). The simulator was shut down and booted (`simctl shutdown` reported
`Unable to shutdown device in current state: Shutdown` — the device had already gone down with
the hung runner — then `simctl boot` + `bootstatus`), and `green-2` is the clean re-run.

**Full iOS suite**, erased lane simulator — `task-1-logs/full-1.log`:

`full-1.log:8001` and `:8003`, verbatim:
`Executed 2424 tests, with 4 tests skipped and 0 failures (0 unexpected) in 31.109 seconds`;
`** TEST SUCCEEDED **` at `:8011`, `exit=0`.

| executed | passed | failed | skipped |
|---|---|---|---|
| **2424** | 2420 | **0** | 4 |

Floor arithmetic: the standing floor is **2416** (`scripts/ship-check.sh:84`, `MIN_IOS_TESTS=2416`,
set by `26fe9d8`), and this task adds **8** tests — 2416 + 8 = **2424**, which is exactly what ran.
No pre-existing test was deleted, renamed or skipped; the 4 skips are the same 4 the setup-flow
close-out recorded. `scripts/ship-check.sh` was NOT touched — the floor moves in Task 6
(**verified-by-run**: the file is absent from `git status --porcelain`).

---

## 9 · Self-review against the brief and the constraints

- **Interfaces produced**: all four, with the exact names and signatures the pre-flight scan says
  Task 2 will consume (`ShieldIntervalArbitration.unregisterClears(ownerActivity:unregisteringActivity:)`).
  ✔
- **Test-first**: tests written and registered first, compile red recorded (§6), then the
  implementation. ✔
- **`phaseHoldsShields` written against the enum as it stands**: twelve cases, one per line,
  associated values `_`-bound, no `default:`; one assertion per phase with its justifying
  `file:line`. ✔ The brief's case list was two cases short and the gap is reported, not papered
  over (§2).
- **Overnight blocks**: resolved by reading, and the answer is "rejected" — plus the stronger
  registration fact the brief did not ask about. Pinned twice. ✔
- **Calendar prefix**: constant used, not literal; and the extension-literal drift pinned anyway. ✔
- **Target membership (R-SH2)**: app-only for the two models, `TitheTests` for the test;
  `ScheduleInterval.swift` deliberately NOT in `ShieldConfigExtension` (Task 4's). ✔
- **R-SH1**: the shared file gained one pure, uncalled-by-either-extension static function; both
  extensions compiled and the scheme built. ✔
- **R-SH3**: no test writes `AppGroup.defaults`. ✔
- **Never-edited files**: untouched; the nine money-path files were not opened for edit and no
  money-path logic was changed, simulated or executed. ✔
- **No member-facing string, no flag site.** ✔
- **Mutants**: four, as named, one file each, both directions dry-run, killed by the named test
  with zero build failures, tree clean between, logs teed. ✔
- **Git**: one commit, by path, message as the brief specifies. No push, reset, stash, clean or
  `checkout --`. ✔
- **Subagents**: none dispatched. ✔

### Concerns carried forward (not blockers)

1. **`phaseHoldsShields` duplicates `SessionPhase.shieldsUp` exactly today** (§2). Deliberate and
   documented in the source, but it is a second table to keep in step. If a later reviewer would
   rather have one, the change is to delegate and delete the switch — at the cost of the
   sweep's independence from the Live Activity seam. Raised, not decided.
2. **`ScheduleInterval` is registered in the app target only.** Task 4 must add the
   `ShieldConfigExtension` membership before the provider can use it; nothing in this task
   proves that membership works.
3. **The no-wrap shape is only as true as `makeWeeklySchedule`.** If a later change gives
   `intervalEnd` a different weekday, `contains` becomes wrong — which is exactly why the
   same-weekday registration is pinned behaviourally rather than assumed.
