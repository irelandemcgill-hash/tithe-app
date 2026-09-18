# Task 4 report — the OS shield says until when, and where to end it (P-44, P-45)

Plan: `.planning/plans/2026-09-18-shield-way-out.md` · Ledger: `progress.md` (R-SH11, R-SH12)
Base: `5d5f18d` · Commits: **`7cddf02`** (fix) and **`bdcf75e`** (docs, copy register)
Branch `redesign-2026-09`. Never pushed, never reset; every `git add` by path; tree clean.

Every claim below is labelled **verified-in-code** (cited file:line, read after the commit),
**verified-by-run** (a log line quoted) or **not-yet-checked**.

---

## 1 · What changed

### `Tithe/ShieldCopy.swift` (app target + ShieldConfigExtension target) — verified-in-code

| Symbol | file:line | What it is |
|---|---|---|
| `ShieldCopy.foreignTitle` | `:42` | **P-44**, `"Reclaiming"` |
| `ShieldCopy.calendarOwnerPrefix` | `:55` | `"tithe.calendar.session."`, a literal (see §4) |
| `ShieldCopy.ownerIsForeign(_:)` | `:65` | owner string → may this surface speak for it |
| `ShieldCopy.showsForeignCopy(isActive:ownerIsForeign:)` | `:74` | the ONE decision: `!isActive && ownerIsForeign` |
| `ShieldCopy.title(isActive:ownerIsForeign:)` | `:78` | `foreignTitle` or the shipped `title` |
| `ShieldCopy.foreignSubtitle(endsAt:)` | `:92`–`:96` | **P-45**; `:93` is the timeless form, `:95` the timed one |
| `ShieldCopy.endsAtText(_:locale:timeZone:)` | `:101` | `Date.FormatStyle.dateTime.hour().minute()` in the member's locale and zone |
| `ShieldCopy.subtitle(isActive:ownerIsForeign:endsAt:isFitness:progress:target:unit:secondary:)` | `:174`–`:192` | the new entry point; delegates to the existing composition in every non-foreign case |

The existing `title`, `standardSubtitle`, `fitnessSubtitle`, the six-argument
`subtitle(isActive:isFitness:…)`, `progressLine`, `unitLabel` and `primaryButtonLabel` are
**byte-unchanged**; the new overload is an addition, so the five subtitle guards keep their own
pins untouched. No other member-facing string changed.

Strings, byte-for-byte as the founder approved them (2026-09-18, verbatim "strings approved as
proposed"): `Reclaiming` · `Until 2:00 PM. Open Tithe to end early.` · `Open Tithe to end early.`
No apostrophes, one space between the two sentences, a period on each, no em dash, no exclamation
mark — verified-in-code at `:42`, `:93`, `:95` and verified-by-run by the byte-equality
assertions in `testTheForeignSubtitleNamesTheEndAndTheWayOut`.

### `ShieldConfigExtension/ShieldConfigurationProvider.swift` — verified-in-code

- `:98` `shieldOwner` — reads `AppGroup.Keys.shieldOwnerActivity`.
- `:106` `ownerEndsAtText(now:)` — for a SCHEDULE owner only: reads `"\(owner).weekday"`,
  `".startMinutes"`, `".endMinutes"` as `object(forKey:) as? Int`, builds `ScheduleInterval`, takes
  `endDate(onOrAfter: now)`, formats through `ShieldCopy.endsAtText(_:locale:.current,timeZone:.current)`.
  Any missing key, or a `now` outside the interval (`endDate` returns nil), yields nil ⇒ the
  timeless line.
- `:157` `let ownerIsForeign = ShieldCopy.ownerIsForeign(shieldOwner)`; `:160`–`:161` the subtitle
  is composed through `ShieldCopy.subtitle(… ownerIsForeign: … endsAt: …)`; `:181` the title is
  `ShieldCopy.title(isActive:ownerIsForeign:)`.
- Unchanged: `backgroundBlurStyle`, `backgroundColor` (`#1A1211`), `icon`,
  `primaryButtonLabel`/`primaryButtonBackgroundColor`, `secondaryButtonLabel: nil`, the four
  `configuration(shielding:)` overrides and `recordAttempt`. No title or subtitle literal exists in
  the file (pinned).

### Carried R-SH11 — verified-in-code

- (a) `Tithe/Services/ForeignShieldService.swift:82` — `calendar: Calendar = .autoupdatingCurrent`
  (was `.current`), with the reason in the doc comment above the init. Pinned by source scan
  (`ShieldWayOutTests.swift:671`), mutant `s4-frozen-calendar`.
- (b) `Tithe/Services/ScheduleService.swift:120`–`:129` — a comment beside the R-SH7 note in
  `register`, recording the DECISION: after a zone/DST shift `reRegisterAll` rewrites the interval
  keys and `startMonitoring` replaces the running activity, so that interval's `intervalDidEnd`
  never arrives; the sweep then reads the block as outside its interval and clears it, which is
  intended — the alternative is a shield nothing will ever lift. **Comment only, no behaviour
  change** (the file's diff in this commit is comment lines alone).

### `Tithe.xcodeproj/project.pbxproj` — verified-in-code + verified-by-run

`Tithe/Models/ScheduleInterval.swift` joins the **ShieldConfigExtension** target: one new
`PBXBuildFile` (`AAA20098`, line 255) pointing at the EXISTING file reference
`17628176E1ADFF31049737CE`, added to the `FFF20002` Sources phase (line 2724) beside
`AppGroup.swift` and `ShieldCopy.swift`. No new file reference, no group change, no other target
touched. Verified-by-run: `…/Tithe.build/Debug-iphonesimulator/ShieldConfigExtension.build/Objects-normal/arm64/ScheduleInterval.o`
exists after the build. No whole service file was added to the extension.

---

## 2 · The decision table as implemented (ruling R-SH12)

`isForeign = ShieldCopy.showsForeignCopy(isActive:ownerIsForeign:)` = `!isActive && ownerIsForeign`,
where `ownerIsForeign` is true only for the schedule and calendar prefixes.

| `tithe.session.isActive` | `tithe.shield.ownerActivity` | Title | Subtitle |
|---|---|---|---|
| false | `tithe.schedule.{uuid}`, interval keys present and `now` inside | **Reclaiming** | **Until \<end\>. Open Tithe to end early.** |
| false | `tithe.schedule.{uuid}`, keys missing/partial, or `now` outside the interval | **Reclaiming** | **Open Tithe to end early.** |
| false | `tithe.calendar.session.*` | **Reclaiming** | **Open Tithe to end early.** (no end in the App Group) |
| false | absent | In session | today's `ShieldCopy.subtitle(…)` |
| false | `tithe.focus.session` | In session | today's `ShieldCopy.subtitle(…)` |
| true | any (schedule, calendar, session, absent) | In session | today's `ShieldCopy.subtitle(…)` |

The last three rows are the point of R-SH12: the Fitness earn-back lock runs with the flag FALSE
by design (`SessionService.swift:525`) and a session-owned or absent owner —
`ShieldEnforcementService.applyShields` never writes the owner key — and it cannot be ended early
at all, so "Open Tithe to end early." would be a false promise. This narrows the plan's own state
matrix, which gave P-44/P-45 to the absent-owner row; the ledger wins, and the plan's §3 table is
superseded on that row (flagged for Task 6's register pass).

---

## 3 · The formatter's real output — verified-by-run

`ShieldCopy.endsAtText(2026-09-18 14:00 America/New_York, locale: en_US, timeZone: America/New_York)`
returns **`2:00`+U+202F+`PM`** — a NARROW NO-BREAK SPACE (U+202F), not U+0020 and not U+00A0.
The assertion `XCTAssertEqual(us, "2:00\u{202F}PM")` passes in the green run
(`task-4-logs/green.log:1827`, `Executed 118 tests, with 0 failures`), and the same assertion was
among the red-run failures before the implementation existed.

So the shipped sentence for an en_US member is `Until 2:00`U+202F`PM. Open Tithe to end early.`
The founder's string is the template for the SENTENCE; the time inside it is the formatter's, per
the brief. `en_GB` returns `14:00` (24-hour), verified-by-run in the same test.

---

## 4 · The calendar-prefix finding — verified-in-code

The `ShieldConfigExtension` Sources phase (`FFF20002`, project.pbxproj:2716–2725) compiles exactly
three sources before this task: `ShieldConfigurationProvider.swift`, `AppGroup.swift`,
`ShieldCopy.swift`. It compiles **neither** `Tithe/Services/CalendarService.swift` (where
`startActivityPrefix` lives, `:99`) **nor** `Tithe/Models/ManagedSettingsStore+Tithe.swift` (where
`ShieldIntervalArbitration.calendarPrefix` lives, `:21` — that file belongs to the app,
DeviceActivityMonitorExtension and ShieldActionExtension targets).

So, per the brief's instruction 1, the prefix is a constant in `ShieldCopy` (`:55`) and is PINNED
equal to both other spellings in `testTheCalendarOwnerPrefixStillSpellsTheSharedString`
(`ShieldCopyTests.swift:286`). One deviation from the brief's wording, deliberate: the constant is
`static let` (internal), not `private`, because `@testable import Tithe` does not reach `private`
and the brief asks for a VALUE pin rather than a source scan. The schedule prefix needs no mirror —
`AppGroup.Keys.schedulePrefix` already compiles into the extension.

---

## 5 · Tests

Six added, one rewritten in place. All written BEFORE the implementation and run red by
assertion against stubs — **`task-4-logs/red.log:1347`: `Executed 118 tests, with 18 failures
(0 unexpected)`, 0 compile errors** (`grep -cE "\.swift:[0-9]+:[0-9]+: error:" red.log` → 0);
the seven named tests below were the only ones failing.

| Test (file:line) | What it pins |
|---|---|
| `ShieldCopyTests.testTheShieldTitlePinsBothStatesAndTheRuleThatChoosesThem` (`:204`) | **Rewrite of `testTheShieldTitleIsUnchanged`**, which pinned the defect (title unconditional). Now: both constants, all four rows of the title rule, the provider drawing `ShieldCopy.title(isActive:`, and NO title literal in the extension. |
| `ShieldCopyTests.testTheForeignSubtitleNamesTheEndAndTheWayOut` (`:228`) | P-45 both forms, byte-for-byte. The "Open Tithe to end early." tail is the only exit iOS permits. |
| `ShieldCopyTests.testOnlyAScheduleOrCalendarOwnerGetsTheNoSessionCopy` (`:240`) | R-SH12's gate: schedule ✓, calendar ✓, nil ✗, `tithe.focus.session` ✗ — plus the subtitle following the same gate in three rows, including a live session over a foreign owner. |
| `ShieldCopyTests.testTheEndTimeIsWrittenInTheMembersOwnClock` (`:266`) | `endsAtText` in `en_US` (12-hour, U+202F) and `en_GB` (24-hour), and the composed sentence. |
| `ShieldCopyTests.testTheCalendarOwnerPrefixStillSpellsTheSharedString` (`:286`) | the literal == `CalendarService.startActivityPrefix` == `ShieldIntervalArbitration.calendarPrefix`; and `AppGroup.Keys.schedulePrefix`'s spelling. |
| `ShieldCopyTests.testProviderReadsTheOwnerAndComposesBothLinesThroughShieldCopy` (`:298`) | source pins (comments stripped): the provider reads `AppGroup.Keys.shieldOwnerActivity`, calls `ShieldCopy.ownerIsForeign(`, passes `ownerIsForeign:`/`endsAt:` into `ShieldCopy.subtitle`, and formats through `ShieldCopy.endsAtText(`. |
| `ShieldWayOutTests.testTheSweepsOwnCalendarFollowsTheDeviceAcrossAZoneOrDSTChange` (`:671`) | R-SH11 (a): the DEFAULT argument is `.autoupdatingCurrent` — invisible to every behavioural test, which all inject a calendar. |

Untouched and still green: the five subtitle tests, the provider source pins
(`testProviderComposesTheSubtitleThroughShieldCopy…`, `…ReadsTheSessionActiveKey…`,
`…TheSessionActiveKeyStillSpells…`, `…ReadsTheFitnessFiguresAsOptionals…`), the action-extension
pins, `testTheProviderShipsNoSecondaryButton`, and the logo imageset pin.

---

## 6 · Mutants — verified-by-run

Run through `scratchpad/lane-tools/mutant-harness.sh` via
`scratchpad/lane-tools/shieldway-task4-mutants.sh`; both directions dry-run in memory first; one
file per mutant; revert is the inverse substitution; tree checked between each. Logs:
`task-4-logs/mutants/<name>.log`.

| Mutant | Change | Killed by | Log line |
|---|---|---|---|
| `s4-title-always-session` | `? foreignTitle : title` → `? title : title` | `testTheShieldTitlePinsBothStatesAndTheRuleThatChoosesThem` | `KILLED by … -> 1 assertion failure(s)` |
| `s4-no-way-out` | `let way = "Open Tithe to end early."` → `let way = ""` | `testTheForeignSubtitleNamesTheEndAndTheWayOut` | `KILLED by … -> 2 assertion failure(s)` |
| `s4-foreign-when-ownerless` | `guard let owner else { return false }` → `true` | `testOnlyAScheduleOrCalendarOwnerGetsTheNoSessionCopy` | `KILLED by … -> 2 assertion failure(s)` |
| `s4-foreign-during-session` | `!isActive && ownerIsForeign` → `ownerIsForeign` | `testTheShieldTitlePinsBothStatesAndTheRuleThatChoosesThem` | `KILLED by … -> 1 assertion failure(s)` |
| `s4-frozen-calendar` | `.autoupdatingCurrent` → `.current` | `testTheSweepsOwnCalendarFollowsTheDeviceAcrossAZoneOrDSTChange` | `KILLED by … -> 1 assertion failure(s)` |

Zero build failures, zero runner failures; every mutant reported `restored (byte-identical to the
pre-mutation copy)` and `tree clean (modified set == the run's own change set)`.

---

## 7 · Gates — verified-by-run

| Run | Result | Log |
|---|---|---|
| Gate set (`ShieldCopyTests`, `CoreLoopCopyTests`, `ShieldWayOutTests`, `ShieldBrandingTests`) | **118 executed / 0 failed** | `task-4-logs/green.log:1827` |
| Whole scheme | builds, including `ShieldConfigExtension` with its new source (`ScheduleInterval.o` in the extension's `Objects-normal/arm64`, and `ValidateEmbeddedBinary … ShieldConfigExtension.appex`) | `task-4-logs/full.log` |
| Full iOS suite, erased lane simulator `21BBED78-8619-4DEC-863D-BC0822AC0764` | **2452 executed / 2448 passed / 0 failed / 4 skipped** | `task-4-logs/full.log:8117` |

Baseline was 2446 executed at `5d5f18d`; +6 is exactly the six tests added (one existing test was
rewritten in place, not added). No new warnings from any file this task touched
(`grep warning: full.log | grep -E "ShieldCopy|ShieldConfigurationProvider|ForeignShieldService|ScheduleService|ScheduleInterval"` → empty).

**One runner hang**, on the first red attempt, before any test ran:
`Tithe (98306) encountered an error (The test runner hung before establishing connection.)`
(`task-4-logs/red.log`, tail — the harness's own classifier calls this a tooling result). The
simulator was shut down and booted, the run repeated, and the repeat is the red run quoted above.

**The shield's own render is verified-in-code only.** Family Controls does not enforce on a
simulator — no shield can be presented there — so no screenshot exists and none is claimed. The
pixels land on hardware in Task 6's Leg A2 (`.planning/QA-RUNSHEET-BUILD29.md`).

---

## 8 · Copy register

`.planning/audits/2026-09-14-copy-and-docs-audit/copy-register.csv`, commit `bdcf75e`, three rows,
the `redesign file:line` column only:

| Row | Before | After |
|---|---|---|
| 909 `Reclaiming` | `pending (shield plan Task 4)` | `Tithe/ShieldCopy.swift:42` |
| 910 `Until 2:00 PM. Open Tithe to end early.` | `pending (shield plan Task 4)` | `Tithe/ShieldCopy.swift:95` |
| 911 `Open Tithe to end early.` | `pending (shield plan Task 4)` | `Tithe/ShieldCopy.swift:93` |

**The brief says four rows; there are three.** `grep -n "pending (shield plan Task 4)"` returns
exactly 909–911; rows 912–914 (P-46, P-47) read "pending (shield plan **Task 5**)" and are not
mine. Reported, not guessed at. Nothing else in the file was changed.

---

## 9 · Self-review

1. **One deviation from the brief, stated:** `calendarOwnerPrefix` is internal rather than
   `private`, so the pin is a value equality rather than a source scan (§4). Stronger, not weaker.
2. **One addition beyond the brief's three functions:** `showsForeignCopy(isActive:ownerIsForeign:)`
   (`:74`). Title and subtitle both need the same decision; two copies of `!isActive && …` could
   drift into a shield whose title and line describe different states, and the single spelling is
   what `s4-foreign-during-session` mutates.
3. **Three register rows now carry a stale line number that this commit caused, and I left them
   alone** because the brief said to change nothing else: rows 348, 368 and 618 name
   `Tithe/ShieldCopy.swift:40` as the shipped counterpart for "Shielded"; `standardSubtitle` moved
   to `:110` when the P-44 block was inserted above it. Row 111's `Tithe/ShieldCopy.swift:74` for
   "Stay focused" was ALREADY stale before this task (`primaryButtonLabel` was at `:122`, now
   `:217`). For Task 6's register pass.
4. **The plan's §3 state matrix disagrees with what shipped** on the absent-owner row (it gave that
   row P-44/P-45; R-SH12 keeps today's copy). The ruling wins, per the dispatch. The plan document
   is not corrected by this commit — flagged for Task 6.
5. **What a member can still meet that this task does not fix:** an ownerless orphan (the founder's
   own phone, where `applyShields` wrote no owner) still reads "In session" until Task 3's sweep
   clears it at the next launch or foreground. That is R-SH12's stated cost, not an oversight.
6. **Not-yet-checked:** how the two lines LOOK in the OS shield's fixed layout — length, wrapping,
   truncation of "Until 2:00 PM. Open Tithe to end early." at the system's subtitle width. Nothing
   on a simulator can answer it; Leg A2.
7. Money-path files, `SessionService`, `SessionPhase`, `ShieldEnforcementService`, the monitor
   extension, `ShieldActionExtension/`, `Schema*`, `TitheMigrationPlan`, `CalendarService` and
   `scripts/ship-check.sh`: untouched (verified by the commit's own file list). No
   `#if REDESIGN_ENABLED` site was added — the OS shield is route-independent.
