# Plan 8 (Worthy Habits) — Task 2 report

**Branch** `redesign-2026-09` · **code baseline** `1fadf44` · **commit** `57b41c0`
**Date** 2026-09-15 · **Simulator** `21BBED78-8619-4DEC-863D-BC0822AC0764` ·
**DerivedData** `tithe-redesign-p3`
**Logs** `.superpowers/sdd/2026-09-14-redesign-worthy-habits/task-2-logs/`

Status: **DONE, with three live findings the founder should see before Task 3.**
178 focused tests green · fourteen seeded nodes captured and examined · two seeded-only states
captured · three `-live` captures · the walk driven on the simulator end to end · 22 of 22
fixture nodes byte-identical · five named mutants, each killed and reverted by inverse edit.

---

## 1 · The seed — file:line map

### `Tithe/Debug/HabitsSeed.swift` (new, wholly `#if DEBUG`)

| Symbol | file:line | What it does |
|---|---|---|
| header | `:1-34` | Why this exists, R-13's rule, the ONE raw write and why, R-17, the two boundaries |
| `nodes` | `:41-46` | The fourteen wireable names, in the brief's order |
| `node(arguments:)` | `:50-53` | `-titheSeedHabits <name>`; nil on absent or unrecognized (`TabSeed`'s own shape) |
| `opensFlow(node:)` | `:57-59` | The two `clar*` nodes ARE the card; every other node is the pushed flow |
| `clarityFocus(arguments:)` | `:64-67` | `.habits` for the two card nodes — the fixture route's own `focus:` (see §4.1) |
| `forcesUnreadable(arguments:)` | `:73-75` | True for `habUnreadable` and nothing else |
| `stepFor(node:)` | `:79-89` | Node → `RedesignHabitsFlow.Step` |
| `hasApplied` | `:96` | `@MainActor`, once per process — the tab and the flow both call `apply` |
| `apply(to:node:)` | `:103-137` | R-17's rest-day clear, the record for the card nodes, then the rows through `RedesignHabitsWrites` |
| `markedToday(for:)` | `:146-154` | The fixture's own done map per node; nil = writes no rows |
| `fixtureDays(_:)` | `:157-159` | "12 days" → 12, read off `HabitsFixture` rather than transcribed |
| `backdate(days:on:in:)` | `:165-178` | The history behind a tenure: one `SchemaV3.HabitCompletion()` per past day, at noon |
| `seedQuiz(viewModel:node:)` | `:191-215` | The three answers on the SHIPPED view model; `habProposal`'s override by name |

### Call sites

| Site | file:line | Note |
|---|---|---|
| `RedesignHabitsFlow.hasSeeded` | `RedesignHabitsFlow.swift:76` | `#if DEBUG` only |
| `applySeedIfNeeded()` called | `:125` | inside the existing `.onAppear`, after `reload()` |
| `applySeedIfNeeded()` | `:142-157` | apply → seed the view model → reload → force unreadable → step |
| `RedesignClarityTab.seedFocus` | `RedesignClarityTab.swift:303-309` | `.none` in Release, no new flag site |
| `focus: seedFocus` | `:110` | the one new argument on the shipped call |
| `isSeedMode`'s habits arm | `:293` | a habits seed is a seeded capture of this surface too (plan 4's H6 shape) |
| `seedIfNeeded()`'s habits arm | `:314-324` | writes the rows, then opens the push for every node but the two card nodes |
| `TitheApp` seed hook | `TitheApp.swift:641-643` | selects the Clarity tab; inside the existing `#if DEBUG`, no new `#if REDESIGN_ENABLED` |

`RedesignTabsFlowPinTests.test_theSeedHookIsCompiledOnlyInDebug` stays green: the new lines sit
BELOW `selectedTab = TabSeed.tabIndex(for: node)` inside the same closure and add no directive.

### Registration

```
python3 scratchpad/lane-tools/pbxadd.py Tithe.xcodeproj/project.pbxproj TabSeed.swift Tithe/Debug/HabitsSeed.swift
  → registered HabitsSeed.swift (anchor TabSeed.swift)
```
Proved by the test runs compiling it, not by the diff.

---

## 2 · TDD evidence

| Step | Log | Result |
|---|---|---|
| RED | `test-red.log` | 6 compile errors, every one `cannot find 'HabitsSeed' in scope`. `** TEST FAILED **` |
| GREEN 1 | `test-green-1.log` | `Executed 178 tests, with 1 failure` — my own pin was wrong (it demanded the literal `HabitsSeed.node(arguments: ProcessInfo.processInfo.arguments)`; the flow binds the arguments to a local first). Pin corrected to assert both facts separately. |
| GREEN 2 | `test-green-2.log` | `Executed 178 tests, with 0 failures` · `** TEST SUCCEEDED **` |
| GREEN final | `test-green-final.log` | `Executed 178 tests, with 0 failures` · `** TEST SUCCEEDED **` — on the tree that ships, after every mutant was reverted and after the `clarHabits` record fix (§4.1) |

Classes in every run: `RedesignHabitsFlowPinTests`, `RedesignHabitsWritesTests`,
`RedesignHabitsMappingTests`, `RedesignTabsFlowPinTests`, `WorthyHabitsPinTests`,
`HabitsIsolationTests`, `HabitsServiceTests`, `OtherTabsPinTests`, `HomeCopyPinTests`,
`ObligationScreensPinTests`, `RedesignCorpusAccessibilityTests`, `MoneyPathDigestPinTests`.

`MoneyPathDigestPinTests` green in every run: **the nine money-path files were not touched.**
`SessionService.swift`, every schema file and `QuizViewModel.swift` were not touched either —
`git status` in §9 is the evidence.

> ⚠️ **CORRECTED 2026-09-15 (fix round 1).** This line read "the diff is **187 insertions, 0
> deletions**". 187 was `git diff --stat` on the WORKING TREE, which does not count an untracked
> file — `HabitsSeed.swift`'s own 218 lines were missing from it. The commit is
> **405 insertions, 0 deletions** (`git diff --shortstat 1fadf44 57b41c0`). The "0 deletions"
> half was right; the total was not, and it was wrong in the direction that flatters.

---

## 3 · The pins and their mutants

New pins, all in `TitheTests/RedesignHabitsFlowPinTests.swift`:

- `test_habitsSeedsWriteRealRowsAndForceOnlyTheUnreadableInput` — the file is wholly `#if DEBUG`;
  `HabitsSeed.nodes` equals the fourteen names; `forcesUnreadable` is true for `habUnreadable`
  and false for the other thirteen and for no seed; a nonsense name is refused; `apply` goes
  through `RedesignHabitsWrites.addCurated(`; the file never contains `SchemaV3.WorthyHabit(from:`;
  the back-dated history is `SchemaV3.HabitCompletion()`; no `Copy.` string; R-17's rest-day clear.
- `test_everySeededNodeOpensOnItsOwnStep` — the whole step map and `opensFlow`, by value.
- `test_theSeedArmsAreDebugOnlyAndForceTheUnreadableInputAfterTheRead` — both seam files name no
  `#if REDESIGN_ENABLED`; the forced-unreadable arm runs AFTER the `reload()` it overrides.

Applied by exact string substitution, reverted by the INVERSE substitution. Script
`scratchpad/lane-tools/plan8-task2-mutants.sh` (its `sub` refuses to run unless the target
occurs exactly once); logs `mutant-q.log` … `mutant-u.log`.

| # | Mutant | Pin it kills | Result |
|---|---|---|---|
| (q) | `forcesUnreadable` becomes true for `habEmpty` | `test_habitsSeedsWriteRealRowsAndForceOnlyTheUnreadableInput` | **KILLED** |
| (r) | `apply` inserts `SchemaV3.WorthyHabit(from: curated)` itself instead of calling the writes (R-13) | same | **KILLED** |
| (s) | `stepFor` maps `habAdd` to `.habits` instead of `.library` | `test_everySeededNodeOpensOnItsOwnStep` | **KILLED** |
| (t) | the flow's seed arm drops `isUnreadable = true` | `test_theSeedArmsAreDebugOnlyAndForceTheUnreadableInputAfterTheRead` | **KILLED** |
| (u) | `apply` stops clearing the rest day (R-17) | `test_habitsSeedsWriteRealRowsAndForceOnlyTheUnreadableInput` | **KILLED** |

**Five applied, five killed, five reverted.** A residue grep afterwards finds `restDayKey` twice
(the header comment and the code), `case "habAdd": return .library` restored, no `== "habEmpty"`
anywhere, and `isUnreadable = true` at exactly its two sites. No `git checkout --`, no stash, no
reset.

### Divergence from the brief's pin text, stated

The brief's Step 1 asks the pin to assert `apply(to:node:)` **contains** `SchemaV3.WorthyHabit(from:`.
Ruling **R-13** (later, and the controller's) says the opposite: rows go through
`RedesignHabitsWrites`, "never raw `modelContext.insert` of ad-hoc objects". The two cannot both
hold, so the pin asserts R-13's rule and its inverse (`SchemaV3.WorthyHabit(from:` must NOT appear
in the file), with mutant (r) written for exactly that. `SchemaV3.HabitCompletion()` IS asserted,
because a back-dated completion has no entry point in the writes: `toggleTodayMark` writes today
and only today, which is what makes H5's unmark safe for past days.

---

## 4 · The capture table

Method: `scratchpad/lane-tools/capture-habits.sh` — fresh install per launch, status bar pinned
9:41, 6s settle. Log `capture-habits.log`.
· **fixture** = `-titheScreen <node>`, compared to `_claude_code/reference/<node>.png` by
`compare.mjs` (FD-11's gate: 2.5% text / 4.5% photo).
· **seeded** = `-titheSeedHabits <node>` with `SIMCTL_CHILD_TITHE_SESSION_PHASE=idle`, compared to
the fixture shot by `plan4-pairdiff.mjs`.

| node | fixture vs reference | seeded vs fixture | what the seeded shot shows |
|---|---|---|---|
| `clarHabits` | 3.77% ✗ (pre-existing residual) | 17.137% — **habits card region 0.000%** | The Clarity column scrolled to the card: "Worthy Habits · 2 of 5 today", the five fixture habits with walk and write marked, the footnote, "All habits →". Every differing pixel is BELOW the card (bbox pt 542-788): the live surface draws ONE real insight where the fixture draws three, and the real audit card follows. |
| `clarHabitsUnset` | 4.81% ✗ (pre-existing residual) | 32.958% — **card region 0.000%** | The unset card: title, "Three questions, and Tithe proposes a few. You keep what fits.", "Take the values quiz →". No count, no footnote (`showsHabitsCount`/`showsHabitsFootnote`). Diff again entirely below the card (bbox pt 318-788), same insight-count cause. |
| `habQuizValues` | 0.83% ✓ | **byte-identical** | Step 1 of 3, Health & Movement and Creative Expression selected (the fixture's categories 0 and 4), Continue live. |
| `habQuizUnanswered` | 0.98% ✓ | **byte-identical** | The same screen with nothing chosen, the CTA inert and "Choose at least one to continue." beneath it. |
| `habQuizWeighs` | 0.72% ✓ | **byte-identical** | Step 2 of 3, Money and Time selected (weighs 3 and 4). |
| `habQuizPace` | 0.77% ✓ | **byte-identical** | Step 3 of 3, Moderate selected, "5 habits". |
| `habProposal` | 1.86% ✓ | 9.370% (bbox pt 300-713) | The fixture's five proposals in the fixture's order and categories, **plus the drawn "When?" beside every Swap** (FD-57). That affordance is the whole diff: it shortens the label column, so rows 3 and 4 wrap to two lines. The list itself is the seeded override by name (see §4.2). |
| `habView` | 1.40% ✓ | 17.056% (bbox pt 180-874) | "26 days practised" as the hero with "2 of 5 today" subordinate (P-18 / FD-62), the five rows with tenures 12/26/3/5/8, walk and write marked. The hero is the diff: it pushes the whole column down ~48pt. **The "Rest day" control is clipped at the bottom edge — finding 1.** |
| `habNone` | 1.38% ✓ | 16.686% | Same screen, "0 of 5 today", nothing marked, every tenure intact — a day's count, not an empty practice. |
| `habAll` | 1.36% ✓ | 17.604% | Same screen, "5 of 5 today", all five marked. No celebration, no colour change. |
| `habAdd` | 1.98% ✓ | 1.074% (bbox pt 180-227) | The library sheet over the habits view; "Take a 10-minute walk" reads "Added", the rest "Add". The only diff is the dimmed backdrop line behind the sheet (the tenure hero). |
| `habCustom` | 1.17% ✓ | 4.868% (bbox pt 675-727) | "Write your own.", the placeholder, "60 left", the seven category chips with Health & Movement chosen, **plus the drawn "When?" row above the CTA** (FD-57) — which is the whole diff. CTA inert. |
| `habEmpty` | 0.51% ✓ | **byte-identical** | "Nothing chosen yet." / "The values quiz proposes a few. You keep what fits." / "Take the values quiz" / "Choose from the library instead". |
| `habUnreadable` | 0.83% ✓ | **byte-identical** | "We can't read your habits right now." / "Nothing is lost. It just can't be shown yet." / "Try again". A DIFFERENT screen from `habEmpty`, which is what the forced input exists to prove. |

Six of the fourteen seeded shots are **byte-identical** to their fixture. The other eight differ
for exactly three reasons, all intended and all named above: the tenure hero (P-18), the drawn
cue affordances (P-16), and — on the two Clarity nodes — plan 7's own insight-count seam, not
this task's.

The two ✗ marks are pre-existing reference residuals on the Clarity nodes (Task 1 measured
3.84% / this pass 3.77%). They are **fixture-route** numbers: nothing in this task can move them,
and the 22-node `cmp` in §7 proves it.

### 4.1 `clarHabits` / `clarHabitsUnset` needed the record seeded too — recorded

The fixture route draws these two with `focus: .habits` (`DebugScreenRouter.swift:702-705`), and
the Clarity surface resolves `.empty` for a member with no sessions. A seeded card node therefore
(a) passes the same `focus` through `HabitsSeed.clarityFocus` and (b) writes the record first via
`TabSeed.apply(to:node:"clarNormal")` — plan 7's own fixtures, the same sessions and audit result
that node was captured with. Without either, the pair diff would have measured a scroll position
or an empty takeover instead of the card. Both are `#if DEBUG`.

### 4.2 `habProposal` is the seeded override, and the report says so

The engine's real answer for categories 0 and 4 is **not** the markup's five rows — the `-live`
capture in §6 shows what it actually is. `habProposal` therefore seeds the answers, calls
`generateRecommendations()` (which is what clears `deselectedHabitIDs`), and then replaces the
list with the fixture's five **by name**. The 9.370% pair number is about LAYOUT, not about which
habits the engine chose.

---

## 5 · The two seeded-only states (R-14) — no reference, examined, not diffed

**`habCueChooser`** (`hab-walk-05-cue-after-add.png`, and `hab-walk-33-habCueChooser.png` from the
proposal row — the two are **byte-identical**, one screen with two routes). A full-height screen:
the shared back control and mark, the headline **"When?"**, five full-width rows — "After coffee",
"After lunch", "After the session ends", "Before bed", "In my own words" — and a "Continue" CTA
that is **inert until a row is chosen**. Choosing a row fills it in the accent
(`hab-walk-06-cue-selected.png`) and the CTA goes live. P-16's strings and nothing else: no
eyebrow, no sub-line, no placeholder on the own-words field. **The founder has not seen this
screen** and it is the plan's only invented layout (Task 1 §6.3 flagged the copy gap; this is the
picture that gap belongs to).

**`habRestDay`** (`hab-walk-17-habRestDay.png`). The habits view with the rest day set: the
tenure hero **"26 days practised" is unchanged**, and where "1 of 4 today" sat there is now
**"Today is not counted."** in the quiet subtitle rung. The rows are untouched and still toggle.
The "Rest day" control at the foot reads **"Rest day" in both directions** — its sighted state is
carried only by the count line above it (the accessibility value and the selected trait carry it
for VoiceOver). `hab-walk-18-restday-marked.png` shows a row marked ON the rest day: the row
takes its mark, its own tenure moves 3 days → 4 days, the count line stays absent and the hero
stays at 26.

---

## 6 · The `-live` captures

| Shot | Route | What it shows |
|---|---|---|
| `hab-walk-39-habView-live.png` | `-titheSeedHabits habQuizPace` → Continue → "Keep these" | **R-16.** The engine's own proposal for categories 0 and 4 with stress {Money, Time} at Moderate is: **Take a 10-minute walk · Write something. Anything. · Stretch for five minutes · Take the stairs today · Drink water before coffee** — four Health & Movement and one Creative Expression, **five rows confirmed** (`hab-walk-38-habProposal-live.png`, headline "Five habits, proposed."). Kept, the habits view lists exactly those five. On day zero there is **no tenure hero and no per-row tenure**, so the count row reverts to its original treatment, "0 of 5 · marked today" — amendment (iii) exactly. With no hero, the whole bottom stack fits: Add a habit, Retake, **Rest day all fully visible**. |
| `hab-walk-41/42-clarHabitsUnset-live.png` | `-titheSeedTab clarNormal`, then a second launch with `-titheTab clarNormal` (no seed at all) | The unset card inside the SHIPPED shell: title, the two-line sentence, "Take the values quiz →", no count, no footnote. **No bottom control sits under the shipped bar** — the column scrolls and the link clears the floating bar by ~40pt. |
| `hab-walk-20-card-scrolled-live.png` | `-titheTab clarNormal` after the walk's writes | The chosen card live: "2 of 4 today" and the member's real rows, two marked. **"All habits →" clears the shipped bar.** |
| **`habEmpty-live` — NOT CAPTURED, and why** | — | There is no live route to it on this build. On a fresh install the Clarity surface is the empty takeover, so the card is not drawn at all; once a record exists the unset card's only link is "Take the values quiz", which opens the quiz (proved: `hab-walk-43-unset-link-opens-quiz.png` is **byte-identical to `habQuizUnanswered`**). The only other route is a member removing every habit, and the library sheet cannot scroll to 18 of the 22 rows (finding 2). Reported rather than faked; the seeded `habEmpty` is byte-identical to its reference, so the state itself is proven. |

The brief expected `habEmpty` and `clarHabitsUnset` to be reachable from `-titheTab clarNormal` on
a fresh install. Measured, neither is: a fresh install has no sessions, so Clarity draws
`.empty`. The `clarHabitsUnset` route above is the closest true one and is stated as what it is.

---

## 7 · The 22 fixture nodes stay byte-identical

`capture-habits22.sh t2` and again `t2b`, both on the shipping tree, `cmp -s` against Task 0's
`-final.png` baselines (log `cmp-t2.log`).

| node | t2 | t2b |
|---|---|---|
| clarHabits · clarHabitsUnset · habQuizValues · habQuizWeighs · habQuizPace · habQuizUnanswered · habProposal · habView · habNone · habAdd · habCustom · habAll · habEmpty · habUnreadable · habBind · habViewBound · clarHabitsBound · homeActiveBound · habHold · habHoldClear · habLifted | IDENTICAL | IDENTICAL |
| habViewLight | bytes differ | IDENTICAL |

**22 of 22 byte-identical on the `t2b` pass; `differing: 0`.** The single `t2` outlier was
measured rather than waved away: `plan4-pairdiff.mjs` reports **0 px differ (0.000%)** between
`habViewLight-final.png` and `habViewLight-t2.png` — the two files differ by 34 bytes of PNG
container and not by one pixel. A targeted re-capture (`habViewLight-t2c.png`) was byte-identical,
as was the whole `t2b` pass. Noted as encoder variance, not a visual change.

---

## 8 · The walk, step by step

Driven with the iOS Simulator tool on the lane sim; every step captured to
`$DROP/build/shots/hab-walk-*.png`. Sign in with Apple was never touched; nothing on the money
path was touched.

| # | Step | Capture | What happened |
|---|---|---|---|
| 1 | fresh install, `-titheSeedHabits habView` | `01-start` | The seeded habits view (§4). |
| 2 | tap row 3 | `02-marked` | "2 of 5" → "3 of 5 today"; the row marks; **its own tenure moves 3 days → 4 days** (today joins the set); the hero stays 26. |
| 3 | tap row 3 again | `03-unmarked` | **Byte-identical to `01-start`.** H5 live: the unmark deletes today's completion and nothing older — the 3-day history is intact. |
| 4 | Add a habit | `04-library` | The library sheet. ⚠️ **CORRECTED 2026-09-15 (fix round 1):** this read "the five seeded habits read 'Added'". Only ONE of them did — "Take a 10-minute walk" — because the sheet could not scroll and the other four live in groups that were off-screen. What the claim should have said is now shown rather than asserted: `hab-walk-f1-03-library-scrolled.png`, the sheet scrolled to Spiritual & Reflective, with "Review one recurring expense" and "Sit in silence for 5 minutes" reading "Added" beside the rows that do not. |
| 5 | Add "Stretch for five minutes" | `05-cue-after-add` | **The cue chooser opens for that row** (R-10). This is `habCueChooser`. |
| 6 | choose "After lunch" → Continue | `06-cue-selected`, `07-back-in-library` | Returns to the LIBRARY, not to the list (R-10's `returningTo`), with the row now "Added". |
| 7 | Done | `08-six-with-cue` | Six rows. The new row carries its cue **"After lunch"** as a sub-line and **no tenure at all** (no days behind it — Do-NOT #8). "2 of 6 today". |
| 8 | Add a habit → Write your own | `09-custom-empty` | The custom screen, "60 left", CTA inert. |
| 9 | type 70 characters | `10-custom-70chars`, `10b-custom-60`, `10c-custom-capped` | The counter reaches **"0 left" at exactly 60**, the field scrolls horizontally rather than clipping or wrapping (Task 0's concern 5 answered), and the value written is the 60-character prefix (step 11). See finding 3 for the display drift past 60 and for the injection artefact in the first burst. |
| 10 | pick Finances → Add to your habits | `11-custom-finances`, `12-seven-rows` | Seven rows; the custom habit lands as **"Take the long way home tonight and notice one small thing th"** — H8's cap applied to the VALUE. "2 of 7 today". |
| 11 | (dead end) | `12-seven-rows` | At seven rows the CTA block is off-screen and the screen does not scroll: **there is no way forward from this screen but back.** Finding 1. |
| 12 | relaunch `-titheSeedHabits clarHabits`, tap "All habits" | `14-card-start`, `15-pushed-from-card` | The card's push is **byte-identical to the seeded `habView`** — the two routes are one screen. |
| 13 | Add a habit → remove "Take a 10-minute walk" → Done | `16-four-rows` | Four rows, "1 of 4 today". At four rows the whole bottom stack fits: Add a habit, Retake, **Rest day**. |
| 14 | tap "Rest day" | `17-habRestDay` | The count line is replaced by "Today is not counted."; the hero is unchanged (§5). |
| 15 | mark a row on the rest day | `18-restday-marked` | The row marks, its tenure moves 3 → 4 days, **the count line stays absent and the hero stays 26** (R-15). |
| 16 | terminate, relaunch `-titheTab clarNormal` (no seed) | `19-relaunch-card`, `20-card-scrolled-live` | The card is live: "2 of 4 today", the real rows, "All habits →" clear of the shipped bar. |
| 17 | All habits | `21-restday-after-relaunch` | **The rest day is still set for today** across a relaunch (R-15). |
| 18 | tap "Rest day" again (R-18) | `22-restday-ended` | **The control toggles OFF**: the count line returns as "2 of 4 today". It is two-way, but the LABEL is "Rest day" in both directions — the only sighted signal that anything changed is the count line reappearing. Recorded, not invented (no second string exists). |
| 19 | terminate; `defaults write … tithe.habits.restDay -date "2026-09-14 12:00:00 +0000"`; relaunch | `23-yesterday-restday-expired` | **Yesterday's rest day reads as not a rest day** — the count line is back. The stored DAY expires on its own; there is no flag to clear and no timer (R-15's substitute for changing the clock). |
| 20 | Retake the values quiz | `24-retake-values-empty` | **Byte-identical to `habQuizUnanswered`** — the retake opens on an empty selection with the gated footnote. |
| 21 | choose ONE category (Life Admin) | `25-one-category` | **FD-54 live**: one chip and Continue goes live, the gated footnote disappears. The shipped two-to-four gate is not what is drawn. |
| 22 | Continue → Continue → Ambitious → Continue | `26-weighs-empty`, `27-pace`, `28-ambitious`, `29-proposal-six` | **"Six habits, proposed."** (P-14's count-following headline) — three Life Admin habits from the chosen value, then **three Health & Movement habits from a value the member did NOT choose**: FD-54 (c)'s top-up, live. |
| 23 | Swap row 1, twice | `30-swap-once`, `31-swap-twice` | **Unchanged, both times, and correctly so**: Life Admin has exactly three library entries and all three are proposed, so H4 returns the row rather than borrowing from another category. |
| 24 | Swap row 4 | `32-swap-health` | "Take a 10-minute walk" → **"Drink water before coffee"** — the next entry in the SAME category, skipping the ones already proposed (H4). |
| 25 | "When?" on row 1 → "After coffee" → Continue | `33-habCueChooser`, `34-proposal-after-cue` | The chooser is byte-identical to the library-Add one. Back on the proposal, **nothing visible changed** — the proposal row has no slot for the chosen cue (finding 4, minor). |
| 26 | Keep these | `35-after-keep-these` | **"2 of 10 today"** — the six proposed habits PLUS the four that were active before the retake. **FD-79 live** (a retake never deactivates). The cue **"After coffee"** is on "Clear one surface": the proposal cue survived `saveResults` and was matched back by `curatedID`. |
| 27 | back | `36-card-with-cue` | The Clarity card lists all ten rows and carries the cue on its own row (C-1 / FD-57 on the card). |
| 28 | `-titheSeedHabits habQuizPace` → Continue → Keep these | `37`, `38-habProposal-live`, `39-habView-live` | §6, R-16. |
| 29 | `-titheTab clarNormal` over a seeded record | `41`, `42-clarHabitsUnset-live` | §6. |
| 30 | the unset card's link | `43-unset-link-opens-quiz` | Byte-identical to `habQuizUnanswered` — which is why `habEmpty` has no live route. |

**Divergence from the brief's Step 4, stated.** The brief says the walk ends with "the habits
view shows six". It shows **ten**, and that is correct: FD-79 landed in Task 1's fix round after
this brief was written, and it restores every habit that was active before the retake. A retake
now ADDS to the practice rather than replacing it. The founder should know that is the shipped
consequence of FD-79, because with the six-habit pace it means a member who retakes twice can
accumulate a list they have no reachable way to prune (finding 2).

---

## 9 · Findings — the three things a founder should see

**1 · The habits view does not scroll, and the tenure hero overflows it.**
`habView` at five rows already clips the "Rest day" control at the bottom edge
(`habView-seeded.png`). At six rows "Retake the values quiz" and "Rest day" are both gone
(`08-six-with-cue`). At seven rows the "Add a habit" pill is gone too and the screen has no
forward action at all (`12-seven-rows`) — swiping does nothing (verified twice). The cause is
additive: P-18's tenure hero costs ~48pt on a fixed flex column that had no slack, and FD-63's
control is the last item in the stack. `habView-live` on day zero — no hero — fits at five rows
with room, which isolates the hero as the trigger. **The Ambitious pace proposes six habits, so
this is not an edge case: the pace the product offers puts a member past the limit on day one.**

**2 · The library sheet does not scroll either: 18 of the 22 habits are unreachable.**
`habAdd` draws Health & Movement's four rows and the first header of Social & Connection, and
then stops (`04-library`, and two swipes with different lengths and durations, both inert). The
node is faithful to its reference — the markup shows the same four — but as a LIVE surface it
means a member can only ever add or remove Health & Movement habits. It is also why there is no
live route to `habEmpty`: removal is the library's own control, and the rows to remove are
off-screen.

**3 · The custom field's DISPLAY drifts past the 60-character cap; the VALUE does not.**
At 60 characters the counter reads "0 left"; four more characters still show in the field
(`10c-custom-capped`) while `customRemaining` stays "0 left" — the binding's `get` is the capped
value but SwiftUI does not snap the field back. The habit that lands is the correct 60-character
prefix (`12-seven-rows`), so nothing is lost; what the member sees for a moment is text that will
be silently truncated. Minor, but it is on the member's own words.
*Separately and NOT a defect:* the first 70-character burst landed only 25 characters. Typed in
8-character chunks the full 60 landed every time, so that was the injection harness, not the app.
Stated so nobody re-reads this as a data-loss bug.

**4 · Minor — a cue chosen on the proposal is invisible until the habit lands.** The proposal row
has no value slot (`habCustom`'s cue row has one). Nothing tells the member the cue took.

**5 · Minor, pre-existing, not this task's — the Clarity insight is not deterministic.** Three
launches over the SAME three seeded sessions produced "Sundays…", "Tuesdays…" and "Mondays are
your most focused day." `PatternsEngine.weekdayPatternCopy()` appears to break a tie
arbitrarily. Plan 7's surface; flagged here because it is the reason `clarHabits`' pair diff
cannot be driven to zero below the card.

**6 · Carried from Task 1, unchanged.** The cue chooser still mints no copy beyond P-16's five
rows and still has no reference PNG (§5 is the first picture of it). The rest day still cannot be
ended with words. `RedesignHabitsScreen` still carries 4 props and 14 closures.

---

## 10 · Self-review

- **Ran everything runnable.** Four test runs, five mutant runs, three 22-node capture passes,
  one fourteen-node fixture/seeded pass with `compare.mjs` and `plan4-pairdiff.mjs` on every
  node, and a 30-step simulator walk. Every number in this report came out of a tool.
- **Looked at every seeded capture.** All fourteen are described in §4 from the PNG, not from the
  code. The two seeded-only states and the three `-live` shots are described in §5 and §6.
- **The one claim I checked hardest.** "The card region is unchanged" on the two Clarity nodes is
  not an eyeball judgement: `scratchpad/lane-tools/regiondiff.mjs` reports **0 px differ** over
  rows 0-1620 (`clarHabits`) and 0-950 (`clarHabitsUnset`), which is the whole card in each case.
- **Boundary held.** `HabitsSeed.swift` is wholly `#if DEBUG`, names no money-path file, logs one
  constant sentence, and mints no member-facing string. No `#if REDESIGN_ENABLED` site was added.
  The diff is 187 insertions and 0 deletions.
- **Weakest points I know of:** finding 1 and finding 2 are screen-level gaps I found but did not
  fix — they are not in this task's scope and fixing them would move the fixture captures. They
  belong in Task 3 or in a founder ruling, and both need a picture in front of the founder before
  anyone chooses a fix.

### The commit

One commit, `feat(redesign): Worthy Habits seeds (real rows), fourteen seeded captures, the live
walk (plan 8 Task 2)`, six files: five modified, one new. The report, the logs, the capture
scripts and the mutant script are all under existing `.gitignore` rules, as Tasks 0 and 1 left
them. Never pushed, never reset, never stashed, and no path was restored with `git checkout --`.

---

# Fix round 1 (2026-09-15)

**Base** `57b41c0` · **commit** `fd2b3d8` (330 insertions, 18 deletions, five files) · **Logs** `fix1-test-green-1..6.log`,
`fix1-test-green-final.log`, `cmp-fix1.log`, `cmp-fix1b.log`, `cmp-fix1c.log`, `cmp-fix1d.log`,
`cmp-fix1e.log`, `mutant-q..y.log`

182 focused tests green · **22 of 22 fixture nodes byte-identical** · nine named mutants, all
killed and reverted by inverse edit. Five files. The two blocking findings are closed, and the
route to closing them took four measured attempts — all four are recorded below, because three
of them were wrong and the reason each was wrong is the load-bearing part.

## F1 · C1 — the habits column scrolls

| Site | file:line |
|---|---|
| `TitheHabitsShell.scrolls` + the `GeometryReader`/`ScrollView`/`HabitsScrollFloor` arm | `HabitsContentBlocks.swift:503-520`, `:539-548` |
| `HabitsScrollFloor` | `:963-991` |
| `HabitsFlexColumn.contentFloor` / `sizeThatFits` | `:1021-1029`, `:1031-1051` |
| `RedesignHabitsScreen.scrolls(for:isLive:)` | `HabitsScreens.swift:248-266` |
| `isLive` | `:299-312` |
| the shell call | `:152-153` |

**The four attempts, and why the first three were wrong.**

1. *`max(proposal.height ?? 0, total)` + `content().frame(minHeight:)`* (the brief's shape).
   **Ten of twenty-two captures moved.** The fixture column ALREADY overflows its region and the
   reference depends on its spacers shrinking to fit (`HabitsFlexColumn`'s own header: "five
   spacers 86pt -> ≈21.5"). Reporting `total` handed `placeSubviews` a container as tall as the
   unshrunk column, free space went to zero, and every spacer sprang back.
2. *`max(proposal.height ?? total, contentFloor)`.* The floor is the CONTENT — spacers and
   `auto` at 0 — so a column that can still absorb the overflow keeps claiming the region.
   Six captures still moved: `habBind`/`habHold`/`habHoldClear` came back, the seven scrolling
   arms did not.
3. *Adding `HabitsScrollFloor`.* A `ScrollView` proposes an UNBOUNDED height to its content, so
   the column was being asked "how tall do you want to be" and answering with its unshrunk
   total; `.frame(minHeight:)` cannot fix that, because a minimum floors a child, it does not
   propose to one. The host PROPOSES the region height and reports `max(natural, regionHeight)`.
   **Twenty of twenty-two.** The last two were `habProposal` 343 px (0.011%) and `habAdd`
   620 px (0.020%) — single-pixel glyph-edge differences spread across the rows, no layout
   shift: text rasterises marginally differently inside a scroll container.
4. *Gating the two arms a fixture cannot overflow on live content.* `.habits`/`.addLibrary` keep
   the host on both routes (their fixture column is the one the reference was captured from, and
   with the host it is byte-identical). `.proposal`/`.custom` take it only when a container
   supplies the content — their fixture fits, so only a member's own practice can overflow them.
   **22 of 22, `differing: 0`** (`cmp-fix1e.log`, repeated on the shipping tree as `fix1f`).

**What it fixes, shown.** `hab-walk-f1-01-habView-rest.png` / `-f1-02-habView-scrolled.png`:
five rows, the tenure hero and the seeded cue, and scrolling reaches **Add a habit, Retake the
values quiz and Rest day** — all three, where before the rest day was clipped by the screen edge.
`-f1-05-eleven-rows-top.png` / `-f1-06-eleven-rows-bottom.png`: the ten-row practice a retake
leaves behind ("2 of 10 today"), scrolled to the bottom, with every control present — where
before the CTA block was gone and the screen had no forward action at all.

## F2 · I1 — the library sheet scrolls

`HabitsScreens.swift:1000-1041` (`library`) and `:1091-1108` (`libraryList`, lifted out so the
two arms share one list). `.clipped()` stays on the region — it is the sheet's own overflow
boundary — and the live arm puts the list in a `ScrollView(.vertical).scrollIndicators(.hidden)`
inside it. "Done" is still pinned below.

`hab-walk-f1-03-library-scrolled.png`: the sheet scrolled to **Spiritual & Reflective**, with
"Review one recurring expense" and "Sit in silence for 5 minutes" reading **Added**. Before,
18 of the 22 habits — and the only control that REMOVES one — could not be reached at all.

`habAdd` is byte-identical (`cmp-fix1e.log`): the fixture arm draws exactly the view it drew
before, and the content at scroll offset 0 is the same pixels either way.

## F3 · R-13's cue clause, now met

Task 2 shipped without it and did not say so. A seeded cue is now written through
`RedesignHabitsWrites.setCue` — the same entry point the chooser writes through — on ONE row of
ONE node: `habView`'s first row (`HabitsSeed.swift:135-142`, `:161-169`). The string is P-16's
first option, reached by symbol through `RedesignHabitsMapping.cueOption(_:)`
(`RedesignHabitsMapping.swift:295-304`), so the seed still names no copy and the pin that forbids
`Copy.` in it still holds.

`hab-walk-f1-01-habView-rest.png` shows it: "Take a 10-minute walk / After coffee". It is on
`habView` alone — a cue is a drawn sub-line, and putting one on `clarHabits` would move the
Clarity card away from the reference §4 measures it against.

## F4 · Mutants

| # | Mutant | Pin it kills | Result |
|---|---|---|---|
| (q) | `forcesUnreadable` true for `habEmpty` | `test_habitsSeedsWriteRealRowsAndForceOnlyTheUnreadableInput` | **KILLED** |
| (r) | `apply` mints `SchemaV3.WorthyHabit(from:)` instead of calling the writes | same | **KILLED** |
| (s) | `stepFor` maps `habAdd` to `.habits` | `test_everySeededNodeOpensOnItsOwnStep` | **KILLED** |
| (t) | the flow's seed arm drops `isUnreadable = true` | `test_theSeedArmsAreDebugOnlyAndForceTheUnreadableInputAfterTheRead` | **KILLED** |
| (u) | `apply` stops clearing the rest day (R-17) | `test_habitsSeedsWriteRealRowsAndForceOnlyTheUnreadableInput` | **KILLED** |
| (v) | `sizeThatFits` goes back to `proposal.height ?? total` | `test_theFlexColumnGrowsPastTheProposalWhenItsContentOverflows` | **KILLED** |
| (w) | the scrolled column loses `HabitsScrollFloor` (back to a bare `minHeight`) | `test_theOverflowingHabitsArmsScrollAgainstTheRegionHeight` | **KILLED** |
| (x) | the library list drops its `ScrollView` | `test_theLibrarySheetsListScrollsRatherThanClipping` | **KILLED** |
| (y) | the seed writes `habit.habitDescription` directly | `test_aSeededCueIsWrittenThroughTheSameEntryPointTheChooserUses` | **KILLED** |

**Nine applied, nine killed, nine reverted.** A residue grep for each anchor afterwards returns
exactly one hit apiece, and `git status --porcelain` lists exactly this round's five files.

## F5 · Corrections to the Task 2 report, dated in place

1. **§2** — the diffstat was 187 insertions; the commit is **405** (`git diff --shortstat
   1fadf44 57b41c0`). 187 was the working-tree number, which does not count an untracked file.
2. **§8 step 4** — "the five seeded habits read Added" was true of ONE row until the sheet could
   scroll. Restated, with `hab-walk-f1-03-library-scrolled.png` as the evidence.
3. **§9 findings 1 and 2** stand as written as a record of what was measured; both are now
   CLOSED by F1 and F2 above. Finding 3 (the custom field's display drift past the cap while
   the stored value is capped) is **carried, untouched**, per the ruling. Findings 4, 5 and 6
   are unchanged.

## F6 · Self-review

- **Three wrong fixes, each caught by the same gate.** Nothing here was reasoned into place: the
  capture pass rejected attempts 1, 2 and 3, and the reason each failed is written down above so
  the next person does not re-derive it. The rule that caught them — re-capture all 22 and `cmp`
  — did exactly what it exists for.
- **The one thing I changed away from the prescribed shape, and why.** The ruling said
  `content().frame(minHeight: proxy.size.height)`; measured, that leaves the column unproposed
  inside the scroll view and every scrolling arm's spacers spring open. `HabitsScrollFloor`
  delivers the ruling's INTENT (the region height reaches the column; the column may grow past
  it) by proposing rather than flooring. Stated rather than quietly substituted.
- **Money path.** None of the nine files touched; `MoneyPathDigestPinTests` green in all seven
  runs. `HabitRecommendationEngine`, `QuizViewModel` and every schema file untouched.
- **Weakest point I know of:** `.proposal` and `.custom` scroll only on live content, so their
  fixture route still cannot overflow — correct today (five proposals, no cue row) and a latent
  trap if a future fixture ever grows. The pin states the rule by value, which is the only
  guard there is.
