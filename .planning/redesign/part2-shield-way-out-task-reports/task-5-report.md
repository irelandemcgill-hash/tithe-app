# Task 5 report — Home sees a shield it did not start, and can end it (F-26; P-46, P-47)

**Plan:** `.planning/plans/2026-09-18-shield-way-out.md` · **Ledger:** `progress.md` (R-SH13, R-SH14, D-S1)
**BASE:** `bdcf75e` · **Branch:** `redesign-2026-09`

> **Said plainly, up front: a REAL shield has never been on this screen.** Family Controls enforces
> nothing on a simulator, so `ManagedShieldStore.shieldsUp` cannot answer true there. Every live
> capture below stands on the DEBUG seed (`-titheSeedForeignShield`), which supplies both halves of
> the state — the App Group keys the monitor extension writes, and a store that reports shields up.
> The real rail is Task 6's Leg A2 (hardware). Everything below is labelled
> *verified-by-run* / *verified-in-code* / *not-yet-checked* accordingly.

---

## 1 · What changed (symbols, file:line)

| Symbol | Where | What |
|---|---|---|
| `ForeignShieldService.Standing.Kind` (`.schedule`/`.calendar`/`.unowned`) | `Tithe/Services/ForeignShieldService.swift:75` | R-SH13's owner classification, as data |
| `ForeignShieldService.Standing.kind` | `:77` | new stored member beside `endsAt` |
| `ForeignShieldService.ownerKind()` | `:129-134` | prefix → kind; `AppGroup.Keys.schedulePrefix`, `ShieldIntervalArbitration.calendarPrefix`, else `.unowned` |
| `ForeignShieldService.standing(phase:now:)` | `:138-145` | now returns the kind with the end |
| `RedesignHomeMapping.foreignShieldLine(kind:endsAt:locale:timeZone:)` | `Tithe/Screens/Redesign/Integration/RedesignHomeMapping.swift:311-324` | THE one decision: which shields Home names, and in which form |
| `RedesignHomeMapping.Copy.foreignShieldTimedFormat` / `.foreignShieldLine` | `:395`, `:396` | P-46's two forms |
| `HomeForeignShieldSection` | `Tithe/Screens/Redesign/HomeScreen.swift:1323-1375` | the one drawing: line + `TithePillButton(.outlineDark)`, one a11y container |
| `HomeForeignShieldSection.Copy.endNow` | `:1358` | P-47 |
| `RedesignHomeScreen.foreignShieldLine` / `.endForeignShield` | `:105`, `:110` | parameters, nil / no-op by default |
| `RedesignHomeScreen.showsForeignShield` | `:270-272` | the two excluded states |
| `RedesignHomeScreen.foreignShieldSection` | `:276-282`, mounted at `:305` | directly under `headerRow` |
| `HomeIdleScreen.foreignShieldLine` / `.endForeignShield` / `.foreignShieldSection` | `Tithe/Screens/Redesign/HomeIdleScreen.swift:67`, `:68`, `:176-182`; mounted `:125-134` | date row + section as one offset column |
| `HomeSoonScreen` / `HomeReclaimedScreen` / `HomeCommitFlowLayout` | `Tithe/Screens/Redesign/HomeCommitFlowScreens.swift:53-54`, `:115-116`, `:165-166`, `:252-258`; mounted `:218-231` | same shape, threaded through the shared layout |
| `ObPendingScreen.foreignShieldLine` / `.endForeignShield` | `Tithe/Screens/Redesign/ObPendingScreen.swift:54`, `:55`; drawn `:64-67` | top of the column (this node has no date row) |
| `ObLapsedScreen.foreignShieldLine` / `.endForeignShield` | `Tithe/Screens/Redesign/ObligationScreens.swift:71`, `:72`; drawn `:84-87` | top of the column (bottom-anchored statement screen) |
| `RedesignHomeActions.endForeignShield` | `Tithe/Screens/Redesign/Integration/RedesignHomeFlow.swift:33` | P-47's act |
| `RedesignHomeFlow.foreignShieldLine` | `:127` | passed to all six surfaces (`:153`, `:187`, `:210`, `:230`, `:242`, `:273`) |
| `HomeView.foreignShield` (`@State`) | `Tithe/Screens/Home/HomeView.swift:210` | Home's own reader |
| `HomeView.foreignShieldLifts` (`@State`) | `:214` | the tap's own re-render |
| `HomeView.homeReduceMotion` (`@Environment`) | `:215` | Reduce Motion for the fade |
| `HomeView.makeForeignShieldService()` | `:221-227` | real store, or the DEBUG seeded one |
| the standing read | `:372-374` | inside `redesignLiveSurface`, on the tick's `now` |
| the act | `:423-433` | haptic → `lift(reason:)` → animated state bump |
| `ForeignShieldSeed` (+ `SeededShieldStore`) | `Tithe/Debug/HomeSeed.swift:153-207` | R-SH14's capture seam, DEBUG-only |

Nothing in the never-edit list was touched: `git status` is the thirteen files in §11, and none of them is
`SessionService.swift`, `SessionPhase.swift`, `ShieldEnforcementService.swift`, a `Schema*`, the monitor or
shield extensions, `CalendarService.swift`, `HomeStateResolver.swift`, or any of the nine money-path files.
*(verified-by-run: `git status --porcelain`.)*

**The section is NOT a `HomeState`.** `HomeStateResolver`'s pinned precedence is untouched; the section is a
page module over whatever state the resolver answers, exactly as the carried-Fitness standing is.
*(verified-in-code.)*

---

## 2 · Which surfaces draw it, and which do not

`RedesignHomeFlow` can mount six screens. All citations `RedesignHomeFlow.swift`.

| Surface | States it serves | Section? | Where it sits |
|---|---|---|---|
| `RedesignHomeScreen` (`standard`, `:283-300`) | `.transferSettled`, `.upcomingRelevant`, `.empty`, `.unreadable`, `.actionOutstanding` (non-lapsed), `.idle`+`.alert` (`obDayTen`) | **yes** | under `headerRow`, above the hero (`HomeScreen.swift:305`) |
| `RedesignHomeScreen`, `.sessionActive` | a live session | **no** (`showsForeignShield`) | — |
| `RedesignHomeScreen`, `.shieldFailure` | Screen Time access off | **no** (`showsForeignShield`) | — |
| `ObLapsedScreen` (`:143-158`) | `.actionOutstanding` + lapsed | **yes** | top of the column, above the headline |
| `HomeIdleScreen` (`:170-187`) | `.idle` without an alert standing | **yes** | under the date, over Act I's photo |
| `HomeSoonScreen` (`:200-212`) | `.startingSoon` | **yes** | same |
| `HomeReclaimedScreen` (`:217-232`) | `.justReclaimed` | **yes** | same |
| `ObPendingScreen` (`:236-244`) | `.transferPending` | **yes** | top of the column |

**Why the two exclusions.** `.sessionActive` is a shield the session engine owns: the active card already
states its end and offers "End early", and a free "End now" over a running consequence would be the opposite
of this plan. It is a SECOND lock, not the first — `standing` already answers nil while the phase holds
shields (`ForeignShieldService.swift:138-141` → `ShieldOrphanPolicy.mayLift`). `.shieldFailure` is the
opposite condition: nothing is shielded, so a way out of it would be a lie. *(verified-in-code; the gate is
pinned and mutated, §7.)*

**No surface had to be skipped.** `ObPendingScreen` and `ObLapsedScreen` have no date row at all — they are
the Commit-Flow `isMoved` column and a bottom-anchored statement screen — so "directly under the date row"
resolves to the top of their own column, which is the position the date row occupies elsewhere. Recorded
rather than silently reinterpreted. Every fixture node for all six surfaces is byte-identical to BASE (§8).

**Not reached, deliberately:** the `-titheSeedHome <node>` branch of `redesignSurface`
(`HomeView.swift:249-255`) constructs `RedesignHomeFlow` from FIXTURE values and does not pass
`foreignShieldLine`. That branch exists to be byte-identical to the fixture-route capture; feeding it live
state would defeat its only purpose. Live captures therefore use the live route (no `-titheSeedHome`).
*(verified-in-code + verified-by-run: the captures in §9 are live-route.)*

---

## 3 · The immediate refresh

`standing` is computed inside `redesignLiveSurface`, which `redesignSurface(state:now:)` calls with the
`TimelineView(.everyMinute)` closure's own `now` (`HomeView.swift:1073-1074`). So the line re-reads the
shield and re-states its end once a minute.

After "End now" the store is already clear, so `standing` answers nil — but nothing would ASK until the next
tick. The act therefore bumps `@State var foreignShieldLifts` (`:431`) inside
`withAnimation(TitheAnimation.motion(.easeOut(duration: 0.28), reduceMotion: homeReduceMotion))`
(`:428-432`). Mutating a `@State` invalidates the view, the body re-runs, `standing` answers nil, and the
section leaves on the fade. The counter is also READ in the closure (`:372`, `_ = foreignShieldLifts`) with a
comment saying it is read for the dependency, not the value — belt and braces, and documentation.

0.28s sits inside the house 140–420ms band; `TitheAnimation.motion` returns nil under Reduce Motion, so the
section simply is not there on the next frame. *(verified-in-code; verified-by-run in capture 2, §9.)*

---

## 4 · The seed, and its absence from Release

`-titheSeedForeignShield <minutesToEnd | calendar>` (`Tithe/Debug/HomeSeed.swift:153-207`):

- writes `tithe.shield.ownerActivity` = `tithe.schedule.F26DEBUG-0000-0000-0000-00000000F26D` plus that
  schedule's `.weekday` / `.startMinutes` / `.endMinutes`, computed by
  `ForeignShieldSeed.scheduleInterval(minutes:now:calendar:)` so the interval CONTAINS now and ends
  `<minutes>` from now (clamped to 23:59 — `ScheduleInterval` carries no overnight form);
- the value `calendar` instead writes a `tithe.calendar.session.*` owner and no interval, which is the real
  shape of a calendar start (its end is not in the App Group at all);
- installs `SeededShieldStore`, whose `shieldsUp` is true until `clearAll()`, into `HomeView`'s service only
  (`HomeView.makeForeignShieldService()`, `:221-227`);
- writes ONCE per process (`hasSeeded`), because `HomeView` is re-initialised many times a second and a
  per-init write would walk the stated end forward under the member's own line.

**Compiled out of Release:** `HomeSeed.swift` is `#if DEBUG` from line 1 to its last line, and the only
reference to `ForeignShieldSeed` anywhere is inside a `#if DEBUG` block in `HomeView`
(`:222-226`). Pinned by `testTheForeignShieldSeedIsDebugOnlyAndSeedsABlockThatContainsNow`, which asserts the
file's `#if DEBUG` prefix. *(verified-in-code + verified-by-run.)*

**No seed-count pin moved.** `HomeSeed.nodes.count` is still 12 (`HomeSeedTests.swift:12`) — the new argument
is not a node. No other pin counts seed arguments for this family. *(verified-by-run: the full suite.)*

---

## 5 · Flag-site arithmetic

| File | `#if REDESIGN_ENABLED` sites BASE | HEAD | why |
|---|---|---|---|
| `Tithe/Screens/Home/HomeView.swift` | 21 | **21** | everything new sits INSIDE the existing plan-4 site at `:178`, which already wraps `redesignSurface` / `redesignLiveSurface` / `redesignActions` and the redesign-only stored properties. No new site, so `RedesignHomeFlowPinTests.test_homeViewFlagSitesEachCarryAReleaseBranch`'s 21 is unchanged and was NOT edited. |
| every other file | — | unchanged | the screens and the mapping are redesign files that compile in Release and are reached only by the flagged route, exactly as `notice` / `onNoticeShown` are. |

One new `#if DEBUG` site in `HomeView` (the seeded store), with no `#else` needed — that pin is on
`REDESIGN_ENABLED` only (`RedesignFlagPinTests.test_everyRedesignEnabledIfHasAnElse`, green).

**A wrinkle worth recording:** the site pin counts the RAW source, so a COMMENT containing the literal
`#if REDESIGN_ENABLED` counts as a site. My first draft had one and the pin went red at 22; the comment was
reworded (`HomeView.swift:366`, "the flag's own arm"). The pin did its job. *(verified-by-run.)*

**Release byte-identity:** nothing outside that flag site changed in `HomeView`; on Release the shipped
`#else` surface is untouched and the redesign screens' new parameters default to nil / no-op.
*(verified-in-code.)*

---

## 6 · Tests, and what each pins

All in `TitheTests/ShieldWayOutTests.swift` unless stated.

| Test | Pins |
|---|---|
| `testTheStandingNamesWhichOwnerRaisedTheShield` | `Standing.kind` for a schedule owner, a calendar owner, a nil owner and `tithe.focus.session` (both `.unowned`) |
| `testTheForeignShieldLineNamesTheEndOnlyForAScheduleThatHasOne` | P-46 both forms, byte-exact; the time from `ShieldCopy.endsAtText`'s REAL output (asserted `"2:00" + U+202F + "PM"`, never a typed space); calendar always timeless |
| `testHomeSaysNothingAboutAShieldItCannotName` | `.unowned` → nil, with and without an end |
| `testHomeReadsTheShieldOnTheMinuteTickAndItsActLiftsIt` | source pins: the read is in `redesignLiveSurface` on the tick's `now`; the kind decision goes through the mapping; the line reaches the flow; the timeline block calls `redesignSurface(state: state, now: now)`; the act plays the haptic, calls `lift(reason: "member ended it from Home")`, bumps the counter and animates through `TitheAnimation.motion` |
| `testHomeNeverOffersToEndAShieldALiveSessionOwns` | `showsForeignShield` excludes `.sessionActive` and `.shieldFailure`, and the section is gated on BOTH the line and the state |
| `testTheForeignShieldSeedIsDebugOnlyAndSeedsABlockThatContainsNow` | the seed file's `#if DEBUG` fence, the argument's existence, and that the seeded interval contains `now` and ends where it says (plus the midnight clamp) |
| `HomeCopyPinTests` (3 new rows) | P-46's two forms and P-47 live in the files that must carry them; floor 44 → **47** (44 + 2 + 1); the founder-final provenance set is exactly those three; the template set grows to four |
| existing Task 3 rows | three `Standing(endsAt:)` constructions gained `kind:`; their assertions are otherwise unchanged, except the one message that now records R-SH13's silence for an ownerless shield |
| `RedesignFixPlanAPinTests` | the haptic-opt-out arithmetic moved `detected.count + 2` → `+ 3`, naming the new three-hop site (see §7) |

**Red-before-green, stated honestly.** The new API (`Standing.kind`, `foreignShieldLine`, `ForeignShieldSeed`)
does not exist at BASE, so the first run of these tests is a BUILD failure rather than an assertion failure —
that is the shape of every signature-level addition in this lane. What proves the assertions actually
discriminate is §7: each mutant is the wrong implementation, and each dies by its NAMED test's assertion with
zero build failures.

---

## 7 · Mutants

Harness: `scratchpad/lane-tools/mutant-harness.sh` via `scratchpad/lane-tools/shieldway-task5-mutants.sh`.
Both directions dry-run in memory first (round trip included) — the standalone dry-run is in the session log,
and the harness repeats it before writing a byte. One file per mutant, tree checked clean between.

| Mutant | Change | Log | Killed by |
|---|---|---|---|
| `s5-section-when-unowned` | `.unowned` returns the timeless line | `task-5-logs/mutants/s5-section-when-unowned.log` | `testHomeSaysNothingAboutAShieldItCannotName` — 2 assertion failures |
| `s5-calendar-timed` | `.calendar` takes the timed form | `.../s5-calendar-timed.log` | `testTheForeignShieldLineNamesTheEndOnlyForAScheduleThatHasOne` — 2 |
| `s5-act-does-nothing` | the act no longer calls `lift` | `.../s5-act-does-nothing.log` | `testHomeReadsTheShieldOnTheMinuteTickAndItsActLiftsIt` — 1 |
| `s5-section-during-session` | `showsForeignShield` loses its `.sessionActive` arm | `.../s5-section-during-session.log` | `testHomeNeverOffersToEndAShieldALiveSessionOwns` — 1 |

Zero build failures, zero runner failures, all four "restored (byte-identical to the pre-mutation copy)" and
"tree clean". *(verified-by-run.)*

**`s5-section-during-session` is the SUBSTITUTED form the brief allows, and here is why.** The plan's first
form — feed the mapping a standing while the phase holds — is unreachable: `standing` returns nil in that
case (`mayLift`), so no standing exists to feed. Rather than the brief's fallback (a mutant on
`Standing.kind` for `tithe.focus.session`, which is what `s5-section-when-unowned` already exercises through
the same branch), I mutated the SCREEN-level exclusion, which is a real guard a reader can see and the one
that would have to hold if the service's guard were ever relaxed. `tithe.focus.session` → `.unowned` is
covered as a row of `testTheStandingNamesWhichOwnerRaisedTheShield`.

---

## 8 · Fixture byte-identity (cmp)

Every Home fixture node captured through `-titheScreen <node>` from a BASE `.app` (built from a detached
worktree at `bdcf75e`, its own DerivedData, worktree removed afterwards) and from HEAD, on the same
simulator, same status-bar override, same Dynamic Type size. `task-5-logs/cmp.log`:

```
cmp homeIdle: BASE == HEAD (byte-identical)
cmp homeFailure: BASE == HEAD (byte-identical)
cmp obOutstanding: BASE == HEAD (byte-identical)
cmp obDayTen: BASE == HEAD (byte-identical)
cmp homeActive: BASE == HEAD (byte-identical)
cmp homeSoon: BASE == HEAD (byte-identical)
cmp homeReclaimed: BASE == HEAD (byte-identical)
cmp obPending: BASE == HEAD (byte-identical)
cmp obVerified: BASE == HEAD (byte-identical)
cmp homeEmpty: BASE == HEAD (byte-identical)
cmp homeUnreadable: BASE == HEAD (byte-identical)
cmp homeActiveBound: BASE == HEAD (byte-identical)
cmp obLapsed: BASE == HEAD (byte-identical)
```

13 of 13, including the two screens whose date row was RESTRUCTURED (`homeIdle`, and `homeSoon` /
`homeReclaimed` through `HomeCommitFlowLayout`): the absolutely-offset `Text` became a `VStack` holding the
date and the (absent) section, re-anchored with the same `padding + containerRelativeFrame + offset` idiom
`heroBlock` already uses. Byte-identical is the evidence that the re-anchoring is pixel-neutral, not an
argument that it should be. *(verified-by-run.)*

**One honest note about the method.** An intermediate HEAD capture differed on all 13 nodes; the cause was
NOT the diff — the full-suite script runs `simctl erase`, which resets the device's Dynamic Type size, and
BASE had been captured at `medium`. The size is now pinned explicitly inside the capture script and both sets
compare at `medium`. No row moves for a reason of its own.

---

## 9 · Live captures (`task-5-logs/shots-live/`)

All on the live redesign route (no `-titheSeedHome`), seeded with `-titheSeedForeignShield`, status bar
9:41, fresh install per launch. I opened each PNG.

1. **`1-timed.png`** — Home, idle, Dynamic Type `large`. Under "Friday, Sep 18": **"Your schedule is on until
   2:18 PM."** in 19pt Roman cream, and below it a full-width capsule outline pill reading **"End now"**.
   Below that, unchanged: the hero "Decide / where your / attention goes.", "And what it's worth.", the
   "Start reclaiming" pill, the record sheet ("2h 30m / RECLAIMED THIS MONTH / +1h from August") and the tab
   bar. No card, no icon, no eyebrow, no rouge.
2. **`2-after-end-now.png`** — the same screen one second after tapping "End now" (tapped through the iOS
   Simulator control tool at the pill's centre). The line and the pill are GONE. Everything else is in the
   same place, pixel for pixel by eye: date, hero, sub, CTA, sheet figure, comparison line, tab bar. This is
   the one capture that shows the act working end to end on the seeded rail.
3. **`3-calendar-timeless.png`** — `-titheSeedForeignShield calendar`. The same section with the TIMELESS
   line, **"Your schedule is on."** — no invented end for an owner whose end the App Group does not hold.
4. **`4-timed-ax-largest.png`** — Dynamic Type `accessibility-extra-extra-extra-large`. The line WRAPS to two
   lines ("Your schedule is on until / 2:37 PM."), nothing truncates, no ellipsis, and the pill keeps its
   58pt height with its label intact. **Finding, not hidden:** at this size the pill's box and the hero
   headline OVERLAP on the Commit-Flow variant — "End now" sits across the top of "Decide". See §12.
5. **`5-timed-xl.png`** — Dynamic Type `extra-large`, one step up from `large`, which is
   `05-VISUAL-VERIFICATION.md §5`'s BINDING line. The line fits on one row, the pill is clear of the hero,
   nothing clips. The binding rule is met; AX5 is the house's best-effort tier.

*(all verified-by-run, on the seeded store — not on a real shield.)*

---

## 10 · Suite

- Gate set (`ShieldWayOutTests`, `HomeCopyPinTests`, `HomeScreensPinTests`, `HomeIdleScreenPinTests`,
  `RedesignHomeFlowPinTests`, `RedesignHomeMappingTests`, `RedesignFlagPinTests`, `RedesignDesignLinterTests`,
  `ObligationScreensPinTests`, `OtherTabsPinTests`, `WorthyHabitsPinTests`, `CoreLoopCopyTests`,
  `RedesignFixPlanAPinTests`): **265 executed, 0 failed** — `task-5-logs/focused2.log`.
- `RedesignShellMeasurePinTests` + the six classes most affected after the measure fix: **102 executed,
  0 failed** — `task-5-logs/focused4.log`.
- Full iOS suite on an erased lane simulator: **see §10a** — `task-5-logs/full.log`.
- Whole scheme build: exit 0, and the HEAD warning set is a strict SUBSET of BASE's (`diff` of the two
  builds' warning lists shows lines only on the BASE side). **Zero new warnings.**
- `scripts/ship-check.sh` untouched.

### 10a · Full-suite numbers

`task-5-logs/full.log:7962` — **2458 executed · 2454 passed · 0 failed · 4 skipped**, `** TEST SUCCEEDED **`
at `:7972`.

**+6 against Task 4's 2452.** Arithmetic: 2452 + 6 new tests in `ShieldWayOutTests`
(`testTheStandingNamesWhichOwnerRaisedTheShield`,
`testTheForeignShieldLineNamesTheEndOnlyForAScheduleThatHasOne`,
`testHomeSaysNothingAboutAShieldItCannotName`,
`testHomeReadsTheShieldOnTheMinuteTickAndItsActLiftsIt`,
`testHomeNeverOffersToEndAShieldALiveSessionOwns`,
`testTheForeignShieldSeedIsDebugOnlyAndSeedsABlockThatContainsNow`) = 2458. The `HomeCopyPinTests` and
`RedesignFixPlanAPinTests` changes grow existing tests' tables rather than adding test methods, so they move
no count. The 4 skips are the lane's standing four.

**One runner failure was hit and is recorded, not hidden.** `focused3` died with
`Tithe (10505) encountered an error (Early unexpected exit, operation never finished bootstrapping - no
restart will be attempted. (Underlying Error: Test crashed with signal term before establishing
connection.))` — a tooling result by the harness's own classifier. The simulator was shut down and booted and
the same set re-ran green as `focused4`.

**One real red found by the suite and fixed.** The first full run failed
`RedesignShellMeasurePinTests.testEveryRedesignShellSubCarriesTheShellsOwnMeasure`:
`HomeScreen.swift:1335 renders a shell sub with no Tithe Prototype.dc.html:869 measure`. That pin sweeps
every `.titheLineBox(.subLarge)` in `Screens/Redesign/` and requires a `TitheSubMeasure.*` width. The section's
line now takes the STANDARD branch (33ch) — it is neither a statement screen's sub nor a centered flow's.
On a 402pt frame inside a 26pt gutter the available 350pt is narrower than 33ch, so the cap never bites; it
is the rule being followed, not a width being chosen. The cmp set in §8 was re-captured AFTER this fix.

---

## 11 · Files changed

```
 M Tithe/Debug/HomeSeed.swift
 M Tithe/Screens/Home/HomeView.swift
 M Tithe/Screens/Redesign/HomeCommitFlowScreens.swift
 M Tithe/Screens/Redesign/HomeIdleScreen.swift
 M Tithe/Screens/Redesign/HomeScreen.swift
 M Tithe/Screens/Redesign/Integration/RedesignHomeFlow.swift
 M Tithe/Screens/Redesign/Integration/RedesignHomeMapping.swift
 M Tithe/Screens/Redesign/ObPendingScreen.swift
 M Tithe/Screens/Redesign/ObligationScreens.swift
 M Tithe/Services/ForeignShieldService.swift
 M TitheTests/HomeCopyPinTests.swift
 M TitheTests/RedesignFixPlanAPinTests.swift
 M TitheTests/ShieldWayOutTests.swift
```

No new source file, so no `project.pbxproj` edit: the section lives beside `HomeCarriedStandingCard` at the
bottom of `HomeScreen.swift` (that type's own precedent — one drawing, several hosts), and the seed lives in
the already-registered `HomeSeed.swift`.

## 11a · Copy register rows (separate `docs:` commit)

| row | before | after |
|---|---|---|
| 912 | `Your schedule is on until 2:00 PM.` · file:line `pending (shield plan Task 5)` · constant `RedesignHomeMapping.foreignShieldLine(endsAt:)` | file:line `Tithe/Screens/Redesign/Integration/RedesignHomeMapping.swift:395` · constant `RedesignHomeMapping.Copy.foreignShieldTimedFormat` |
| 913 | `Your schedule is on.` · `pending (shield plan Task 5)` · `RedesignHomeMapping.foreignShieldLine(endsAt: nil)` | `…/RedesignHomeMapping.swift:396` · `RedesignHomeMapping.Copy.foreignShieldLine` |
| 914 | `End now` · `pending (shield plan Task 5)` · `RedesignHomeScreen.Copy.endNow` | `Tithe/Screens/Redesign/HomeScreen.swift:1358` · `HomeForeignShieldSection.Copy.endNow` |

The constant column moved on all three because the plan's guess at where the constants would live was not
where they landed (the line is composed by the mapping from two `Copy` constants; the act's label belongs to
the shared section, not to `RedesignHomeScreen`). Nothing else in the file changed.

---

## 12 · Self-review, and what I would raise

Against the brief, the rulings and the design rules:

- **Strings byte-for-byte** — `"Your schedule is on until %@."` / `"Your schedule is on."` / `"End now"`,
  no other member-facing string minted, no hint. The a11y container's label IS the line
  (`.accessibilityElement(children: .contain)` + `.accessibilityLabel(line)`). ✅
- **The time comes from the ONE formatter** — `ShieldCopy.endsAtText`, asserted against its real output
  including U+202F. ✅
- **R-SH13** — one pure function on `RedesignHomeMapping`; the screens see `String?` + `() -> Void`, never
  the service, `SessionPhase` or a shipped Home type.
  `HomeScreensPinTests.testPhase5ScreensNeverReferenceTheShippedHomeStateMachine` green. ✅
- **R-SH14** — seam present, DEBUG-only, pinned. ✅
- **Design rules** — `TitheColors.*` / `TitheTypography.*` only, no `Color(hex:)`, no `.custom(`, no shadow,
  Capsule via `TithePillButton`, sentence-case CTA at `TitheLayout.ctaHeight`, fade inside 140–420ms and
  Reduce-Motion aware. `RedesignDesignLinterTests` green. ✅
- **Gutter** — the plan says "`TithePillButton(.outlineDark)` at `TitheLayout.ctaHeight` inside
  `TitheSpacing.gutter`". `TitheSpacing.gutter` is **34**; every Home surface's own gutter is **26**, which is
  what the date row above the section uses. I used each host's own gutter so the section aligns with the row
  it sits under. Recorded as a deliberate divergence from the plan's letter in favour of its drawing. ⚠️

**Concerns I am raising rather than deciding:**

1. **The outline pill is nearly invisible over the photograph** (capture 1). `.outlineDark` is
   `creamInk @ 0.15`; on `homeIdle` / `homeSoon` / `homeReclaimed` the section sits over Act I's image, and
   the capsule reads as floating text more than as a control. The label is legible; the affordance is not.
   The plan's own choice of `.outlineDark` is what produced it, so this is a design call
   (a higher `borderAlpha` — the primitive already takes one per node — or a different placement on the three
   photo variants), not something to change on my own.
2. **AX5 collision on the Commit-Flow variant** (capture 4). Act I on those three screens positions the date
   and the hero absolutely, so neither knows about the other; at AX5 the grown hero rises into the section.
   The house's binding rule (one step up, capture 5) is met and AX5 is explicitly best-effort
   (`TitheAccessibilitySizeFallback`'s own header records three screens handed on the same way). Raising it
   rather than inventing a treatment.
3. **"Your schedule is on." for a CALENDAR owner** is R-SH13's own flagged question — is a calendar event
   "your schedule"? Task 6's register pass carries it to the founder. Unchanged by me.
4. **The haptic-opt-out invariant lost one hop of reach.** `RedesignFixPlanAPinTests`'s call-graph scan
   resolves one hop (two through `…Actions(`); the section's pill is three hops from `HomeView`
   (`RedesignHomeActions` → screen parameter → section parameter) because the section is constructed by
   screen files rather than by an integration file. The opt-out is present and correct; the arithmetic
   constant moved from `+2` to `+3` and NAMES the site, the way `StartingScheduleScreen.primaryAction` is
   named. A reader should know the pin now carries two hand-named exceptions instead of one.
5. **Home builds its own `ForeignShieldService`** rather than taking `TitheApp`'s (which is not in the
   environment). The service holds no state — it reads the App Group and the ManagedSettings store — so two
   instances are two windows on the same facts, not two sources of truth. The DEBUG seeded store is the one
   thing that IS stateful, and `@State` keeps Home's instance alive across re-initialisation so a cleared
   seed stays cleared. If a later task puts the app's instance in the environment, Home should take it.
6. **Everything about the real rail is unverified.** `ManagedShieldStore.shieldsUp` is verified-in-code only
   (Task 2's standing concern), the extension's owner-key write is verified-in-code only, and no real shield
   has ever been raised on a device in this lane. The seeded captures show the app's half of the contract.
   Hardware is Task 6's Leg A2. **not-yet-checked.**
