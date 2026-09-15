# Plan 8 (Worthy Habits) — Task 1 report

**Branch** `redesign-2026-09` · **code baseline** `65a4df1` · **commit** `7274185`
**Date** 2026-09-15 · **Simulator** `21BBED78-8619-4DEC-863D-BC0822AC0764` ·
**DerivedData** `tithe-redesign-p3`
**Logs** `.superpowers/sdd/2026-09-14-redesign-worthy-habits/task-1-logs/`

Status: **DONE**. 201 focused tests green, all 22 node captures byte-identical (twice), twelve
named mutants each killed and reverted by inverse edit.

---

## 1 · What was built

### 1.1 `Tithe/Screens/Redesign/Integration/RedesignHabitsWrites.swift` (new)

The one place this plan writes a habit. Every rule that decides what lands on file lives here,
where it is tested on a real in-memory container rather than driven through a screen.

| Symbol | file:line | Rule |
|---|---|---|
| `activeHabits(in:)` | `:36-43` | H9/R-12 — `isActive`, `createdAt` ASCENDING, and it **throws**. A `try?` here collapses unreadable into empty. |
| `toggleTodayMark(habitID:in:)` | `:53-66` | H5 — a marked row toggles OFF. Deletes **only today's** completions, so R-8's tally never decrements a past day. |
| `addCurated(_:in:)` | `:78-89` | H7 — reactivates if present, inserts if not. Never rewrites `habitDescription` on the reactivation arm (R-10). |
| `deactivate(curatedID:in:)` | `:93-100` | Removal is deactivation; the completions behind it are history. |
| `addCustom(name:category:in:)` | `:109-118` | H8 — trimmed, capped, filed under the chosen category; an empty name writes nothing. |
| `setCue(habitID:cue:in:)` | `:129-135` | R-10/FD-57 — the cue is `habitDescription`; a blank cue CLEARS the field rather than storing whitespace. |
| `restDayKey` / `isRestDay(defaults:now:)` / `setRestDay(_:defaults:now:)` | `:142-156` | R-9/FD-63 — the DAY it was set for, not a bare flag, so yesterday's rest day expires at midnight with nothing to clear and no timer. |
| `save(_:)` | `:163-173` | One place. Rollback on failure, rethrow, and a CONSTANT log message (constraint 6 — `error.localizedDescription` on a SwiftData failure can carry the row it choked on). |

### 1.2 `Tithe/Screens/Redesign/Integration/RedesignHabitsFlow.swift` (new)

| Site | file:line |
|---|---|
| `Entry` / `CueTarget` / `Step` | `:28-45` |
| the screen call, all 20 arguments | `:77-100` |
| `currentScreen` | `:120-134` |
| `content` (the whole assembly) | `:138-175` |
| the tenure hero, over EVERY active habit's completion days | `:148-152` |
| `reload()` — do/catch, unreadable never empty | `:184-197` |
| `primary()` per step | `:199-237` |
| `back()` per step | `:241-262` |
| `startQuiz()` / `toggleChip` / `selectPace` | `:266-303` |
| `generateProposal()` — ordered → engine → topped up | `:312-326` |
| `swapProposal` | `:328-336` |
| `markHabit` (PC-9's haptic) | `:341-352` |
| `toggleLibrary` (H7, and the cue chooser after Add) | `:354-373` |
| `addCustomHabit` | `:375-395` |
| `openCue` / `preselect` / `chosenCue` / `commitCue` / `applyProposalCues` / `writeCue` | `:401-479` |
| `toggleRestDay` | `:486-490` |

### 1.3 `RedesignClarityTab.swift` (modified)

| Site | file:line |
|---|---|
| `@State private var habitsEntry` | `:51` |
| `.navigationDestination(item: $habitsEntry)` | `:60` |
| `habitsDestination(_:)` — `.titheRedesignPush()` + `.onDisappear { reload() }` | `:90-94` |
| `markHabitAction` / `allHabitsAction` / `takeQuizAction` | `:105-107` |
| the habits read and its own unreadable fact | `:142-154` |
| the hoisted `HabitsService` reads, and `isLedgerUnreadable:`'s four facts | `:156-170` |
| `habitRows:` live, with the cue map | `:217-227` |
| `toggleMark(_:)` | `:235-243` |

### 1.4 `HabitsService.swift` (modified, R-11)

`isReadable` at `:48` (with the reason it is not `@Published` at `:34-47`); the two register
fetches are do/catch at `:57-72` and `:84-96`. The two BINDING fetches (`isBound`/`setBound`)
keep their `try?` — they read `SchemaV5.UserProfile` behind `isBindingSchemaLive` and are
physically unreachable today (`:125`), and widening the
change to them would be a change to the binding guard, not to the register.

### 1.5 `RedesignHabitsMapping.swift` (modified)

| Symbol | file:line | Note |
|---|---|---|
| `tenureLabel` doc | `:68-78` | **C-5** — corrected to P-18's own strings, dated in place. |
| `offersCue` / `cueSelected` / `cueOwnWords` / `cueChosen` / `isRestDay` / `showsRestDayControl` | `:95-109` | Every one ABSENT on the fixture, which is why no capture can move. |
| `RedesignHabitsResolver.countLine(isRestDay:marked:total:)` | `:181-184` | R-9 — the rest day's actual decision. See §6.1 for the recorded divergence. |
| `daysPractised(completionDates:)` | `:259-261` | R-8 — distinct calendar days across the practice. Not a streak: a gap does not reset it. |
| `recommended(categories:stress:pace:)` | `:316-320` | The ONE place the redesign names `HabitRecommendationEngine`, called with an ORDERED list. |

### 1.6 `HabitsScreens.swift` / `HabitsContentBlocks.swift` / `ClarityScreen.swift` (modified)

| Site | file:line |
|---|---|
| `Screen.cue` | `HabitsScreens.swift:69` |
| the six new argument closures | `:134-142` |
| the proposal row's "When?" (gated) | `:390-400` |
| the habits row's cue gesture (nil on the fixture) | `:454` |
| the rest-day control (gated) | `:491-503` |
| `countRow`'s rest-day arm | `:531-553` |
| `habCustom`'s cue row (gated) | `:1178-1205` |
| `cueColumn` / `cueRow` / `cueGated` | `:1226-1295` |
| P-16 and P-18's strings | `:1343-1353` |
| `HabitsHabitRow.announcement(label:cue:)` (C-1) | `HabitsContentBlocks.swift:664-666` |
| `.modifier(HabitsCueGesture(...))` and the C-1 label | `:712`, `:722` |
| `HabitsCueGesture` | `:731-745` |
| the Clarity card row's C-1 label | `ClarityScreen.swift:266` |

---

## 2 · TDD evidence

| Step | Log | Result |
|---|---|---|
| RED | `test-red-1.log` | 35 compile errors, every one on the unimplemented half (`RedesignHabitsWrites` not in scope). `** TEST FAILED **` |
| GREEN 1 | `test-green-1.log` | Build failure: `.id(step)` needs `Step: Hashable`. Fixed. |
| GREEN 2 | `test-green-2.log` | Build failure: argument order on a `WorthyHabit` init in the new test. Fixed. |
| GREEN 3 | `test-green-3.log` | `Executed 200 tests, with 2 failures` — see §5. Both were PINS, and both were right to fire. |
| GREEN 4 | `test-green-4.log` | `Executed 200 tests, with 0 failures` · `** TEST SUCCEEDED **` |
| GREEN final | `test-green-final.log` | `Executed 201 tests, with 0 failures` · `** TEST SUCCEEDED **` (after the chip-index pin and the `@Published` fix) |

Classes run in every pass: `RedesignHabitsWritesTests`, `RedesignHabitsFlowPinTests`,
`RedesignHabitsMappingTests`, `RedesignTabsFlowPinTests`, `RedesignTabsMappingTests`,
`RedesignCorpusAccessibilityTests`, `WorthyHabitsPinTests`, `HabitsIsolationTests`,
`HabitsServiceTests`, `OtherTabsPinTests`, `HomeCopyPinTests`, `ObligationScreensPinTests`,
`AccessibilitySizeFallbackPinTests`, `MoneyPathDigestPinTests`.

`MoneyPathDigestPinTests` green in every pass: **the nine money-path files were not touched.**
`SessionService.swift` and the schema files were not touched (`git status` in §7 is the
evidence). `HabitsIsolationTests`' allowlist was NOT widened — R-11 adds a stored property, not
a non-private accessor, so the allowlist's own scope does not reach it.

---

## 3 · The pins and their mutants

Applied by exact string substitution and reverted by the INVERSE substitution. Script:
`scratchpad/lane-tools/plan8-task1-mutants.sh`; logs `mutants.log`, `mutant-a..l.log`. No
`git checkout --`, no stash, no reset. The script's `sub` refuses to run unless the string it
is replacing occurs **exactly once**, so a silent partial edit cannot happen.

| # | Mutant | Pin it kills | Result |
|---|---|---|---|
| (a) | `toggleTodayMark`'s unmark arm becomes `_ = today` (a no-op on an already-marked row) | `testToggleMarksThenUnmarksToday`, `testUnmarkingTodayLeavesEveryPastDayOnFile` | **KILLED** |
| (b) | `addCurated`'s reactivation arm inserts a second row instead | `testAddCuratedReactivatesInsteadOfDuplicating` | **KILLED** |
| (c) | `reload()`'s do/catch becomes `(try? …) ?? []` with `isUnreadable = false` | `test_theFlowResolvesAThrownFetchAsUnreadableNeverEmpty` | **KILLED** |
| (d) | the values gate becomes the shipped `viewModel.canProceedFromWhatMatters` (2-to-4) | `test_theQuizGateIsTheNodesAndNotTheShippedTwoToFour` | **KILLED** |
| (e) | `addCurated` rewrites `habitDescription` on the reactivation arm (throws the member's cue away) | `testAddCuratedOnADeactivatedHabitNeverRewritesTheCue` | **KILLED** |
| (f) | `isRestDay` returns `true` for any stored date (the rest day never expires) | `testYesterdaysRestDayDoesNotSuppressTodaysCount` | **KILLED** |
| (g) | the container calls `HabitRecommendationEngine.recommend` directly | `test_theProposalIsOrderedBeforeTheEngineAndToppedUpAfterIt` | **KILLED** |
| (h) | `HabitsService.activeHabits()` goes back to `(try? …) ?? []` | `test_theHabitsServiceSurfacesUnreadableRatherThanCollapsingItToEmpty` | **KILLED** |
| (i) | `countLine` returns `"0 of N"` on a rest day instead of nil | `testARestDayOmitsTheCountLineRatherThanZeroingIt` | **KILLED** |
| (j) | `HabitsHabitRow` goes back to `.accessibilityLabel(label)` (the cue goes silent) | `test_bothHabitSurfacesAnnounceTheCueWithTheHabit` | **KILLED** |
| (k) | the tenure hero is fed `records.first?.completions` (one habit, not the practice) | `test_theTenureHeroIsATallyOverEveryActiveHabitsCompletionDays` | **KILLED** |
| (l) | `HabitsFixture.categories`' first two entries are swapped (the chip index stops matching the enum) | `testTheChipIndexesAreTheEnumsOwnOrderOnEveryQuizStep` | **KILLED** |

**Twelve applied, twelve killed, twelve reverted.** `git status --porcelain` after the run
lists exactly the eight modified and four new files of this task and nothing else
(`mutants.log`'s own tail). A residue grep for each mutant's inserted string over the five
mutated files returns one hit, and it is the words `canProceedFromWhatMatters` inside the doc
comment that explains why the shipped gate is NOT used (`RedesignHabitsFlow.swift:208`).

**One process note, stated rather than hidden:** mutant (l) was added to the script while bash
was still reading that script, and bash reads a script incrementally — the shifted byte offsets
made the shell mis-parse the new block. It emitted parse errors and applied NO edit (the
categories list was verified untouched immediately afterwards), and (l) was then run on its own
against the repaired script. Nothing silently half-mutated: the `sub` helper refuses any
substitution whose target does not occur exactly once.

---

## 4 · Byte-identity — all 22 nodes

Method: `scratchpad/lane-tools/capture-habits22.sh t1` — fresh install, status bar pinned 9:41,
`-titheScreen <node>`, 4s settle, `xcrun simctl io screenshot`. The "before" is Task 0's own
`-final.png` set in `$DROP/build/shots/`, as dispatched.

`cmp -s` on all 22 pairs, twice — once on the tree that passed GREEN 4 (`-t1`) and again on
the tree that ships, after every mutant was reverted and after the two self-review fixes
(`-t1final`), because the tree that ships must be the tree that was measured:

| node | final↔t1 | final↔t1final |
|---|---|---|
| clarHabits | IDENTICAL | IDENTICAL |
| clarHabitsUnset | IDENTICAL | IDENTICAL |
| habQuizValues | IDENTICAL | IDENTICAL |
| habQuizWeighs | IDENTICAL | IDENTICAL |
| habQuizPace | IDENTICAL | IDENTICAL |
| habQuizUnanswered | IDENTICAL | IDENTICAL |
| habProposal | IDENTICAL | IDENTICAL |
| habView | IDENTICAL | IDENTICAL |
| habNone | IDENTICAL | IDENTICAL |
| habAdd | IDENTICAL | IDENTICAL |
| habCustom | IDENTICAL | IDENTICAL |
| habAll | IDENTICAL | IDENTICAL |
| habEmpty | IDENTICAL | IDENTICAL |
| habUnreadable | IDENTICAL | IDENTICAL |
| habViewLight | IDENTICAL | IDENTICAL |
| habBind | IDENTICAL | IDENTICAL |
| habViewBound | IDENTICAL | IDENTICAL |
| clarHabitsBound | IDENTICAL | IDENTICAL |
| homeActiveBound | IDENTICAL | IDENTICAL |
| habHold | IDENTICAL | IDENTICAL |
| habHoldClear | IDENTICAL | IDENTICAL |
| habLifted | IDENTICAL | IDENTICAL |

**22 of 22 byte-identical, both passes. `differing: 0`.** Logs: `capture-t1.log`, `cmp-t1.log`,
`capture-t1final.log`, `cmp-t1final.log`.

**How byte-identity was kept while adding three drawn affordances.** Every new control is
gated on a content field that is `false`/`""`/`nil` on `RedesignHabitsContent.fixture` — the
same lever Task 0 used for `tenureLabel`. The habits row's cue affordance is a LONG PRESS, not
a control, so it costs no pixels even when live. The new `Screen.cue` case is reachable only
from the container. `countRow`'s non-rest arm is the arm it already was, character for
character, with the count now produced by `RedesignHabitsResolver.countLine` (which returns
exactly `countLabel`'s string when the day is not a rest day).

`clarHabits` / `clarHabitsUnset` / `clarHabitsBound` were checked for a second hazard and are
clear: those three nodes render through `DebugScreenRouter` (`-titheScreen`), which builds
`RedesignClarityScreen` directly with the default fixture content. `TabSeed`'s node list is
`clarNormal` / `clarEmpty` / `clarUnread` only (`TabSeed.swift:26-31`, `:59-66`), so the tab's
new live `habitRows` cannot reach a capture.

---

## 5 · The two pins that fired in GREEN 3, and why each was right

**1. `RedesignTabsFlowPinTests.test_clarityTabResolvesAThrownFetchAsUnreadableNeverEmpty`.**
Plan 7's pin asserted the whole literal
`isLedgerUnreadable: !sessionsAreReadable || ConsequenceStore().isUnreadable`. R-11 adds two
more unreadable facts to that same argument, so the literal could not survive. **Corrected in
place, dated, with the reason** (`RedesignTabsFlowPinTests.swift:265-276`): the two facts the
literal existed to hold are now asserted individually, and the mutant it was written for
(dropping the sessions arm, or restoring `try?`) still dies on the first of them. Plan 8's own
pin holds the third fact (`!habitsService.isReadable`).

**2. `RedesignHabitsFlowPinTests`' own habCustom assertion.** My pin looked for `cueCustom(`;
the call site is `Button(action: cueCustom)`, a function reference with no parentheses. The pin
was wrong, not the code — tightened to the exact call site.

---

## 6 · Divergences from the brief and the rulings — each stated, none silent

### 6.1 R-9's `isRestDay` parameter is NOT on `resolve`

The ruling says "`RedesignHabitsResolver` gains `isRestDay: Bool`". Implemented as
`RedesignHabitsResolver.countLine(isRestDay:marked:total:)` on the same type
(`RedesignHabitsMapping.swift:181-184`) rather than as a parameter on `resolve`, because a rest
day **cannot change which screen resolves**: an unreadable store is still unreadable on a rest
day, an empty practice is still empty, and a member who rests still sees the habits view. A
parameter on `resolve` would have been dead on arrival, and a dead parameter is a defect I would
have had to report anyway. `countLine` is the rest day's actual decision — the count line is
omitted rather than zero-filled — and it is pinned with its own mutant (i).

### 6.2 The rest-day control has no drawn slot, so it took the ruling's fallback

`Tithe Habits.dc.html` has no rest-day affordance: FD-63 was approved 2026-09-15, after the
drop. R-9's own fallback applies and it sits as a quiet control in the same rung as "Retake the
values quiz" (`HabitsScreens.swift:491-503`). **Recorded, per the ruling.**

### 6.3 The cue chooser is a NEW screen with no reference PNG, and it mints no copy

FD-57 was approved after the drop too, so there is no node, no markup and no reference for the
chooser. `Screen.cue` (`HabitsScreens.swift:69`, `:1226-1295`) is built from this file's own
primitives — `paceRow`'s chooser treatment and the custom field's own underline — and carries
**P-16's strings and nothing else**: the headline is the affordance ("When?"), the rows are the
five options, the CTA is the existing "Continue". No eyebrow, no sub-line and no placeholder
were invented, because a member-facing string is a founder decision. **This is a copy gap and is
reported as one:** the chooser would read better with an eyebrow and the "In my own words" field
would read better with a placeholder, and both need the founder, not me.

Same reason, same shape: the rest-day control's label is P-18's "Rest day" in both directions.
There is no founder string for "end the rest day", so the state is carried by the line in the
count row ("Today is not counted.") and by `.accessibilityValue` + `.isSelected`, not by a
second label. **Reported.**

### 6.4 The proposal is re-derived after `viewModel.generateRecommendations()`

C-3 asks that the answers go through `orderedCategories` BEFORE the engine. The shipped
`QuizViewModel.generateRecommendations()` hands the engine `Array(selectedCategories)`
(`QuizViewModel.swift:39-43`) and `HabitRecommendationEngine.recommend` walks its input in order
— its diversity guarantee appends `habits.first` per category in the given order
(`HabitRecommendationEngine.swift:32-37`) and its step-3 `sorted(by:)` is not a stable sort
(`:47-52`) — so ordering can only be fixed on the way IN. Neither the engine nor the shipped
view model may be edited by a redesign task.

So `generateProposal()` (`RedesignHabitsFlow.swift:312-326`) calls
`viewModel.generateRecommendations()` — which is also what clears `deselectedHabitIDs`, the
field `confirmedHabits` and `saveResults` both read — and then **replaces the list** with the
deterministic, topped-up one derived from the same answers through
`RedesignHabitsMapping.recommended` + `toppedUp`. The discarded first list costs one pure pass
over a 22-entry library. Stated plainly because it reads odd: the alternative was to edit the
shipped view model, which this task may not do.

### 6.5 The Clarity card's rows are read through `RedesignHabitsWrites`, not `HabitsService`

The brief's Step 5 builds the rows from `habitsService.activeHabits()`. That record type
(`HabitRecord`) carries **no cue**, and FD-57 requires the cue on the Clarity card. `HabitRecord`
was deliberately NOT widened to carry one: it is `Codable`/`Sendable` and crosses the
binding-hook boundary, and the cue is member-authored text that constraint 6 keeps on the
device — widening it would put a second free-text field on the record `HabitsIsolationTests`
exists to police. The rows and their cues therefore come from
`RedesignHabitsWrites.activeHabits(in: modelContext)` (`RedesignClarityTab.swift:142-154`,
`:217-227`), and the count / state / bound facts still come from `HabitsService` exactly as
before (which is also what keeps `isReadable` current).

### 6.6 FD-61 is treated as already resolved

Amendment 2 (iii) resolves FD-61's "day one ends with a mark" onto the count line, which R-8's
tenure hero delivers. No controller ruling asked Task 1 for the accent-outline first row, and
adding an unrequested visual would move `habView`/`habNone`. **Not implemented; flagged.**

### 6.7 FD-64 (reword a proposed habit) is not in this task

Amendment 1 files it as "Task 0/1 or the next plan". It appears in no brief step and no
controller ruling, and it needs a copy decision (a proposal row's label is brand copy).
**Flagged, not invented.**

---

## 7 · pbxproj registration

```
python3 scratchpad/lane-tools/pbxadd.py Tithe.xcodeproj/project.pbxproj \
  RedesignClarityTab.swift Tithe/Screens/Redesign/Integration/RedesignHabitsWrites.swift
  → registered RedesignHabitsWrites.swift (anchor RedesignClarityTab.swift)
python3 scratchpad/lane-tools/pbxadd.py Tithe.xcodeproj/project.pbxproj \
  RedesignClarityTab.swift Tithe/Screens/Redesign/Integration/RedesignHabitsFlow.swift
  → registered RedesignHabitsFlow.swift (anchor RedesignClarityTab.swift)
python3 scratchpad/lane-tools/pbxadd.py Tithe.xcodeproj/project.pbxproj \
  RedesignTabsFlowPinTests.swift TitheTests/RedesignHabitsWritesTests.swift
  → registered RedesignHabitsWritesTests.swift (anchor RedesignTabsFlowPinTests.swift)
python3 scratchpad/lane-tools/pbxadd.py Tithe.xcodeproj/project.pbxproj \
  RedesignTabsFlowPinTests.swift TitheTests/RedesignHabitsFlowPinTests.swift
  → registered RedesignHabitsFlowPinTests.swift (anchor RedesignTabsFlowPinTests.swift)
```

All four compile into their targets — proved by the test runs, not by the diff.
`git diff --stat Tithe.xcodeproj/project.pbxproj` → `16 ++++++++++++++++` (four lines per file,
the anchors' own form).

**The commit.** `7274185`, twelve files: eight modified, four new. Nothing else is in it — the
report, the logs and the mutant script are all under existing `.gitignore` rules
(`.superpowers/sdd/.gitignore:1`, `.gitignore:45`), which is how Task 0 left them. Never
pushed, never reset, never stashed, and no path was restored with `git checkout --`.

---

## 8 · Self-review

- **Traced across layers before writing.** The chip → enum index coupling
  (`toggleChip` → `HabitCategory.allCases[index]`) is a silent-corruption hazard nothing in the
  type system holds: reordering `HabitsFixture.categories` would file a member's answers under
  the wrong value and the proposal would still look plausible. Checked by hand
  (`HabitsContentBlocks.swift:26-39` against `HabitCategory.allCases` / `StressSource.allCases` /
  `PacePreference.allCases`) and then PINNED with mutant (l).
- **A `@Published` that would have fired inside a view update, caught and removed.**
  `isReadable` was first written as `@Published private(set)`. `HomeView.redesignLiveSurface`
  calls `habitsService.unmarkedTodayCount()` → `activeHabits()` **from inside `body`**
  (`HomeView.swift:262`), so publishing there is SwiftUI's "Publishing changes from within view
  updates" defect. It is unreachable today only because the call is gated on `isBound()`, which
  is hard-false behind `isBindingSchemaLive` — i.e. the only thing preventing it was a flag in a
  different file. `isReadable` is now a plain `private(set)` stored property
  (`HabitsService.swift:34-48`), read immediately after the fetch that sets it — and the two
  `HabitsService` reads in `RedesignClarityTab.reload()` are HOISTED above the resolve that
  consumes the flag (`RedesignClarityTab.swift:156-170`), because the first draft read
  `isReadable` before the fetch that sets it and so reported the previous pass.
- **Ran everything runnable.** Six test runs, one 22-node capture pass with `cmp` on every
  pair, eleven mutant runs. No claim in this report rests on reading alone.
- **Boundary held.** `HabitsScreens.swift`, `HabitsContentBlocks.swift` and `ClarityScreen.swift`
  still name no service, no `@EnvironmentObject`, no `@StateObject` and no `modelContext`
  (`test_theScreenFilesStayRouterOnly`, plus `WorthyHabitsPinTests`' own scan). The flow names no
  engine, no session service and no shield.
- **Copy law.** No member-facing string was rewritten, shortened or regenerated. The four new
  constants are founder-FINAL register copy quoted verbatim: P-16's "When?" and its five
  options, P-18's "Rest day" and "Today is not counted." Pinned as literals
  (`testTheCueCopyIsPSixteenVerbatim`) and swept for the banned list, em dashes, exclamation
  points and middle dots (`testEveryStringThisTaskAddsObeysTheCopyLaw`).
- **Money path.** None of the nine files touched; `MoneyPathDigestPinTests` green in every run.
- **Weakest points I know of:** §9.

---

## 9 · Concerns, for the controller

1. **The cue chooser has no founder copy beyond its five rows, and no reference PNG.** §6.3. It
   is honest as built — it says nothing that is not founder-final — but it is a screen with a
   headline and five rows and no explanatory line, and the founder has not seen a picture of it.
   Worth a drawn node before this ships to a member.
2. **A rest day cannot be ended with words.** §6.3. "Rest day" is the label in both directions.
   If the founder wants a second string ("End the rest day", or similar), it is one constant and
   one `Text`.
3. **The proposal's cues are keyed by ROW INDEX until `saveResults` runs.** A swap drops that
   row's cue on purpose (`swapProposal`, `RedesignHabitsFlow.swift:328-336`), and `applyProposalCues`
   matches by `curatedID` afterwards. It is correct as written, but it is the most fragile join
   in the task: it depends on `confirmedHabits` preserving `recommendedHabits`' order, which it
   does today (`QuizViewModel.swift:32-34` is a `filter`). If `deselectedHabitIDs` ever becomes
   reachable from the redesign's proposal screen, the index would shift and the pin that would
   catch it does not exist yet.
4. **Task 0's concern 2 is still open.** `RedesignHabitsMapping.toppedUp`'s relevance table is a
   transcription of `HabitRecommendationEngine`'s private one and the two can still drift. This
   task did not close it: `recommended(categories:stress:pace:)` calls the engine, so a drift
   pin now has a real seam to sit on (compare `toppedUp`'s ordering against `recommend`'s over a
   fixed input set) — but the engine's own table is still `private` and the pin would still be
   indirect. Recommended for Task 2 or 3.
5. **Task 0's concern 5 is untested here.** The `habCustom` `TextField` is an overlay on the
   placeholder `Text`, so a 60-character entry at 22pt may clip rather than wrap. The pushed
   flow now makes that field reachable by a member for the first time. I did not drive the
   simulator through a 60-character entry — the capture pass is a screenshot harness, not an
   input harness — so this remains **not-yet-checked**, exactly as Task 0 left it.
6. **`RedesignHabitsScreen` now carries 4 props and 14 closures.** Task 0 predicted this and
   recommended an `Actions` struct if it started to read badly. It does now. The refactor is
   mechanical and touches every `#Preview` and the debug router, so it belongs in its own step,
   not in this one.

---

# Fix round 1 (2026-09-15)

**Base** `870d375` (one docs commit past `7274185`) · **commit** `1fadf44`
**Logs** `fix1-test-red.log`, `fix1-test-green-1.log`, `fix1-test-green-final.log`,
`fix1-mutants.log`, `mutant-m..p.log`, `capture-fix1.log`, `cmp-fix1.log`

208 focused tests green · 22 of 22 captures byte-identical · four new named mutants, all killed
and reverted by inverse edit. Five files: three source, two test.

## F1 · Important 1 — a failed custom write overwrote an existing habit's cue

**The defect, as it was.** `addCustomHabit()` did `if !cue.isEmpty, let newest = records.last`.
`records.last` is the newest ACTIVE row, not the row this write added — so when `addCustom`
threw (or refused an empty name), nothing was added, `reload()` returned the same list, and the
member's cue was written over the cue of a habit they already had. Silent, and on the member's
own words.

**The fix.**
- `RedesignHabitsMapping.newlyAdded(before:after:)` (`RedesignHabitsMapping.swift:260-262`) — the
  id present after and absent before, and **nil** when nothing was added. Pure, so the rule is
  tested on values rather than inferred from a container.
- `addCustomHabit()` (`RedesignHabitsFlow.swift:397-421`) snapshots `before` ahead of the write,
  reloads, and writes the cue only to `newlyAdded(...)`'s answer. Nothing added, nothing written.
- Minor folded in: `guard HabitCategory.allCases.indices.contains(customCategory)`
  (`:401`), the same bounds check `toggleChip` already makes (`:277`).

**Pins.** `testNewlyAddedIsTheIdThatWasNotThereBeforeAndNilWhenNothingWasAdded` (four cases,
including the two that `after.last` gets wrong) and `testAFailedCustomWriteLeavesTheExistingRowsCueAlone`
— a behavioural test on a real in-memory container that drives the write that ADDS NOTHING
(`addCustom` with a blank name, H8's own refusal) and asserts the existing row's cue is
untouched. Plus the source pin
`test_aCustomHabitsCueIsAttachedOnlyToTheRowThatWriteActuallyAdded`.

## F2 · Important 2 (FD-79) — a retake never deactivates

**The defect.** `QuizViewModel.saveResults` deactivates every curated habit not in the new
proposal (`QuizViewModel.swift:57-60`). Under the flag that meant a member who added three
habits from the library and then retook the values quiz lost all three, with no screen saying so.

**The fix, without editing the shipped model.**
- `RedesignHabitsWrites.reactivate(curatedIDs:in:)` (`RedesignHabitsWrites.swift:105-115`) — put
  back every curated habit in the snapshot that is no longer active.
- `primary()`'s `.proposal` arm (`RedesignHabitsFlow.swift:230-232`) snapshots
  `Set(records.compactMap(\.curatedID))` BEFORE `saveResults` and spends it in
  `reactivateAfterRetake(curatedIDs:)` (`:483-490`) after it. `records` is the container's own
  view of the active practice, loaded before the quiz began and untouched by it.
- Removal stays the library's Added control: only ids that were active AT THE SNAPSHOT are
  restored, so a habit the member had already removed stays removed.

**Pins.** `testARetakeNeverDeactivatesTheMembersOwnLibraryHabits` seeds three library habits,
runs the real `saveResults` with a proposal that omits all three — asserting first that the
shipped save does deactivate them, so the test fails loudly if the shipped behaviour ever changes
— and then asserts all three survive. `testReactivationOnlyRestoresWhatWasActiveWhenTheSnapshotWasTaken`
holds the other half. Source pin `test_aRetakePutsBackEveryHabitTheShippedSaveWouldHaveDeactivated`
asserts the three steps AND their ORDER (a snapshot taken after the save records the damage).

## F3 · The second minor

`onAppear` now reads `let isFirstAppearance = step == .loading` before `reload()` and gates
`startQuiz()` on it (`RedesignHabitsFlow.swift:111-120`). A re-entered push or a returning scene
cannot throw away a quiz in progress. Pinned by
`test_theQuizEntryStartsTheQuizOnceAndNotOnEveryAppearance`.

## F4 · Mutants

| # | Mutant | Pin it kills | Result |
|---|---|---|---|
| (m) | `newlyAdded` returns `after.last` | `testNewlyAddedIsTheIdThatWasNotThereBeforeAndNilWhenNothingWasAdded` | **KILLED** |
| (n) | `addCustomHabit` goes back to `records.last` | `test_aCustomHabitsCueIsAttachedOnlyToTheRowThatWriteActuallyAdded` | **KILLED** |
| (o) | `reactivate` drops `habit.isActive = true` | `testARetakeNeverDeactivatesTheMembersOwnLibraryHabits` | **KILLED** |
| (p) | the `.proposal` arm drops `reactivateAfterRetake(...)` | `test_aRetakePutsBackEveryHabitTheShippedSaveWouldHaveDeactivated` | **KILLED** |

All four reverted by inverse substitution; `git status --porcelain` after the run listed exactly
this round's five files (`fix1-mutants.log`'s tail), and a grep for each inserted string returns
only the two doc-comment mentions of `records.last` that explain why it is wrong.

## F5 · TDD evidence

| Step | Log | Result |
|---|---|---|
| RED | `fix1-test-red.log` | `** TEST FAILED **` — `type 'RedesignHabitsWrites' has no member 'reactivate'`, twice. **Stated honestly:** this RED run raced my own first implementation edit, so it names only F2's missing symbol; `newlyAdded` had landed in the mapping file by the time the compiler reached it. F1's failing-first evidence is therefore mutants (m) and (n) rather than this log. |
| GREEN | `fix1-test-green-1.log` | `Executed 208 tests, with 0 failures` · `** TEST SUCCEEDED **` |
| GREEN final | `fix1-test-green-final.log` | `Executed 208 tests, with 0 failures` · `** TEST SUCCEEDED **` (after every mutant was reverted) |

`MoneyPathDigestPinTests` green in both: the nine money-path files were not touched this round
either, and neither was `SessionService.swift`, any schema file, or `QuizViewModel.swift`.

## F6 · Byte-identity

`capture-habits22.sh fix1` on the tree that ships, `cmp -s` against Task 0's `-final` baselines:
**22 of 22 IDENTICAL, `differing: 0`** (`cmp-fix1.log`). Expected by construction — this round
changed container logic and one pure function, and drew nothing.

## F7 · Carried, untouched as instructed

Minors 4 (the per-body content rebuild), 6 (the rest-day control's sighted state) and 7 (the
triple fetch in the Clarity tab) are unchanged and still carried. The earlier concerns in §9
stand as written; §9.3's fragile index join is now slightly better guarded in spirit — F1 taught
the same lesson about identifying a row by difference rather than by position — but the proposal
cues still key by index and that pin still does not exist.
