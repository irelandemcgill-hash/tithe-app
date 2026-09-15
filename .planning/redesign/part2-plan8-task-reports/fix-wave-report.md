# Plan 8 Worthy Habits — final-review fix wave

**Workspace:** `.superpowers/sdd/2026-09-14-redesign-worthy-habits/`
**Lane:** `redesign-2026-09`, checkout `~/Tithe`. **Base** `9a70cf3`.
**Run** 2026-09-15, one session, no subagents, one commit.

This is the working record. The founder-facing version is §9 of
`.planning/redesign/part2-plan8-report.md`, which carries the same numbers.

---

## Headline

Four of the whole-plan review's nine findings were fixed (Importants 1 and 2, Minors 1 and 5);
three documentation corrections landed (Important 2's count, Important 3's FD-79 constraint, and
seven carried findings with owners); **one finding did not close and is re-opened with a
corrected cause** — the custom field still renders past the cap, and the review's account of why
was incomplete.

| | |
|---|---|
| Focused set (12 classes) | 190 executed, 0 failures |
| Full suite (erased device) | **2331 executed, 0 failures**, 4 skipped, Passed |
| Floor | **2323 → 2331** |
| Ship check | **PASS** (`ship-check.log`) |
| New tests | 8 |
| Named mutants applied, killed, reverted | **5** (z1–z5) |
| 22-node `cmp` vs Task 0 `-final` | **22 identical, 0 differ** |
| Money-path files touched | 0 — `MoneyPathDigestPinTests` green |
| `HabitsScreens.swift` edited | no |
| Member-facing strings changed | none |

---

## What was done

One commit, on the lane, after the whole-plan review. Two Importants and two Minors fixed; the
other seven findings are §8 items 19–25. `HabitsScreens.swift` was **not** edited, so the
fixture route could not move. No member-facing string changed. None of the nine money-path
files, `SessionService.swift`, the schema files, `QuizViewModel.swift` or
`HabitRecommendationEngine.swift` was touched, and `MoneyPathDigestPinTests` is green.

### The four fixes

**F1 · Important 1 — the custom field showed characters the save discarded.** *Fix applied as
prescribed; the symptom is NOT closed, and §8 item 9 stays open with a corrected cause.*

`RedesignHabitsFlow.swift:97` capped inside the setter
(`customText = RedesignHabitsMapping.customCapped($0)`). The review's reading was that this
froze the bound value at the cap, leaving SwiftUI nothing to push back into the editing buffer.
The fix was applied exactly as named — the setter stores raw (`RedesignHabitsFlow.swift:118`,
and `:125` for the `cueOwnWords` twin) and `content` caps at presentation (`:234`
`c.customText = RedesignHabitsMapping.customCapped(customText)`, `:235`
`c.customRemaining = RedesignHabitsMapping.customRemaining(c.customText)`, `:237` the CTA gate,
`:241` for `cueOwnWords`) — and then the node was driven again.

**It behaves exactly as before: 71 characters rendered, 60 saved**
(`fix-wave-logs/habcustom-fixed.png`; `habcustom-fixed-saved.png` shows the row at 34 + 26 = 60
characters with no `Z` and no `Q`). So the stated cause was incomplete, and the corrected one is:
`TextField(text: Binding(get: { resolved.customText }, set: …))` (`HabitsScreens.swift
:1208-1209`) pushes a value into its editing buffer only when the BOUND value changes — and past
the cap that value is constant **wherever the cap is applied**. Which side of the binding holds
it changes nothing. Closing the display needs the screen (an `.onChange` on the resolved text, or
a `@State` buffer inside the field), and this wave was instructed not to edit
`HabitsScreens.swift`. Carried to fix plan A's wave, §8 item 9, with the decision it still needs.

What the change is worth keeping for: the cap is now applied in exactly ONE place, and the drawn
value, the counter and the CTA gate all derive from that one capped string — so the counter can
no longer read negative and the three can no longer disagree. `addCustom` and `setCue` still cap
on their own way in (`RedesignHabitsWrites.swift:140`, `:157`), which is the backstop, and the
saved value is unchanged.

The three pins written for it assert that shape and the pure values. **None of them claims the
field truncates**, and the pin's own doc comment records the measured 71-vs-60 result so a later
reader cannot mistake the shape for the cure.

**F2 · Minor 1 — a proposal cue was keyed by its row.**
`proposalCues` was `[Int: String]` and `applyProposalCues` resolved the index through
`viewModel.confirmedHabits`, which is `recommendedHabits` **filtered**
(`QuizViewModel.swift:32-34`). A habit leaving the proposal between the choice and the save
shifts every row behind it, and the member's cue lands on the next habit down. Not reachable
from the redesign's own proposal screen today (it offers swap, not deselect), which is why the
review filed it minor — but nothing stopped a later row-remove from making it reachable.

*Fixed by keying the map with the habit's own `curatedID`* (`RedesignHabitsFlow.swift:77`), with
one named row-to-habit lookup (`:418 proposalCuratedID(at:)`) used by the swap, the chooser's
preselect and the commit. The pairing itself moved out of the view into a pure rule,
`RedesignHabitsMapping.cueWrites(_:onFile:)` (`RedesignHabitsMapping.swift:280`), so it is
tested on values rather than driven through a SwiftUI body; `applyProposalCues` spends it at
`RedesignHabitsFlow.swift:583`. A cue whose habit is not on file is dropped, never handed to the
nearest row.

**F3 · Minor 5 — two writes the suite did not hold.**
(i) `RedesignHabitsWrites.save(_:)` rolls the context back before it rethrows
(`RedesignHabitsWrites.swift:194`); nothing pinned it, and without it a failed multi-object write
leaves changes in the context that the next successful save commits. (ii) `toggleTodayMark`
deletes **every** one of today's completions (`:63`); a day can hold more than one, because the
shipped `DashboardHabitCard` only ever inserts (`DashboardHabitCard.swift:87-89`), and deleting
only the first would leave the row marked after a tap that says it unmarked. Both were already
correct; both are now pinned, and both mutants die.

### The eight new tests and their five mutants

| # | pin | mutant | result |
|---|---|---|---|
| z1 | `RedesignHabitsFlowPinTests.swift:629` `test_theCustomFieldStoresRawTextAndTheContentIsWhatCapsIt` | cap in the setter again (`customText = RedesignHabitsMapping.customCapped($0)`) | **KILLED** (2 assertions) |
| — | `:648` `test_seventyCharactersTypedPresentSixtyAndNoneLeft` — the value half, pure: 70 typed → 60 presented, "0 left", cap idempotent | (covered by z1) | — |
| z2 | `:663` `test_proposalCuesAreKeyedByTheHabitNotByTheRow` | `applyProposalCues` resolves the cues positionally through `viewModel.confirmedHabits` again | **KILLED** (2 assertions) |
| z3 | `:684` `test_aThrownHabitSaveRollsTheContextBackAndRethrows` | delete `context.rollback()` from `save(_:)` | **KILLED** |
| z4 | `RedesignHabitsMappingTests.swift:299` `testCueWritesPairEachCueWithItsOwnHabitAndDropTheUnmatched` | pair positionally (zip the sorted cues against the sorted habits) instead of by `curatedID` | **KILLED** |
| — | `RedesignHabitsWritesTests.swift:306` `testAProposalCueSurvivesASwapOfAnotherRowAndLandsOnItsOwnHabit` — the review's literal case, end to end on a container through `swapped` + `cueWrites` | (covered by z4) | — |
| — | `:338` `testAProposalCueFollowsItsHabitWhenARowLeavesTheProposal` — the shift case, through the real `QuizViewModel.confirmedHabits` and `saveResults` | (covered by z4) | — |
| z5 | `:374` `testUnmarkingClearsEveryOneOfTodaysCompletionsAndNothingOlder` | `if let first = today.first { context.delete(first) }` instead of `today.forEach(context.delete)` | **KILLED** (3 assertions) |

Each mutant was applied by exact string replacement, run against the single test it was written
for, and reverted by the inverse edit with the revert proved byte-identical by `sha256`. Ledger:
`fix-wave-logs/mutants.log`; per-mutant xcodebuild logs `fix-wave-logs/mutant-z{1..5}.log`.
**One exception, disclosed:** z3's scripted revert failed (its inverse was an empty-string match,
which cannot be counted), so the rollback line was restored by hand and the file's `sha256`
checked back to its pre-mutant value `8f86ee6e3729`. The ledger records the mismatch rather than
hiding it.

The two C-2 pins the plan already had (`RedesignHabitsFlowPinTests.swift:367`, `:369` — the
container caps, the screen does not) stayed green throughout: `customCapped(` still appears in
the flow, and `HabitsScreens.swift` was never edited.

### The simulator check (Important 1's acceptance)

`21BBED78-8619-4DEC-863D-BC0822AC0764` (`tithe-p3-sim`, iPhone 16 Pro, iOS 26.5), fresh
uninstall/install of the app the full suite built, launched
`SIMCTL_CHILD_TITHE_SESSION_PHASE=idle xcrun simctl launch <sim> com.takeyourtithe.tithe --args
-titheSeedHabits habCustom`. As in Task 3, the simulator MCP's `inspect` and `screenshot` actions
were both unavailable (`'inspect' is not available right now`; `screenshot failed: captureFailed`),
so the reads are `xcrun simctl io … screenshot` and the writes are its `tap`/`text` actions —
**the field's value was read off the rendered pixels, not out of the accessibility tree**, which
is a weaker read and is recorded as such.

| step | capture | what it shows |
|---|---|---|
| empty | `habcustom-fixed-01.png` | placeholder, counter **"60 left"**, CTA inert |
| 70 typed (`abcdefghij` × 6 then ten `Z`) | **`habcustom-fixed.png`** | counter **"0 left"**, CTA live — and the field rendering **all ten `Z`s** |
| one more (`Q`) | probe, not kept | the `Q` is appended too: 71 rendered |
| saved | `habcustom-fixed-saved.png` | the row reads `Abcdefghijabcdefghijabcdefghijabcd` / `efghijabcdefghijabcdefghij` = **34 + 26 = 60 characters, no `Z`, no `Q`** |

So the **stored value is capped at exactly 60 and the counter is honest** — both re-verified — and
the **display still runs past the cap**, unchanged by this wave. That is the finding above, and it
is why §8 item 9 is still open rather than closed.

### The 22-node `cmp`

`scratchpad/lane-tools/capture-habits22.sh fixwave` on the shipping tree, then `cmp -s` of each
node against Task 0's `-final.png` baseline in
`scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app/build/shots/`:

**22 of 22 byte-identical, 0 differ** (`fix-wave-logs/cmp22.log`). Expected by construction —
`HabitsScreens.swift` was not edited and every changed value is a live-content one, absent on the
fixture route — and measured rather than assumed.

### Suite and gate

| | |
|---|---|
| Focused set (12 classes) | **190 executed, 0 failures** (`fix-wave-logs/focused-2.log`) |
| Full suite, after `simctl shutdown all` + `erase` | **2331 executed, 0 failures, 4 skipped, result Passed** (`fix-wave-logs/full-suite.xcresult`, counts from `xcrun xcresulttool get test-results summary`) |
| Floor | **2323 → 2331** (`scripts/ship-check.sh:74`; arithmetic 2323 + 4 + 1 + 3 = 2331 in `scripts/ship-check-history.md`) |
| Ship check | **PASS** on an erased `EA1F7DA0-EAC3-40C8-B3C0-CEEEEFA70EEC` (`iPhone 17`, its own
`tithe-shipcheck` DerivedData) — 2331 executed / 0 failures, backend and release build green,
amount-clamp literals intact (`fix-wave-logs/ship-check.log`) |
| Money-path files touched | **0** — `MoneyPathDigestPinTests` green in both runs |

---

## Docs changed in the same commit

| file | change |
|---|---|
| `.planning/redesign/part2-plan8-report.md` | §1 prose, §1 table row and §8 item 1 corrected from six to **seven** fixture-only nodes, with a dated note naming the cause (the hold trio called a pair, so `habLifted` was named but not counted); §8 item 9 **re-opened** with the corrected cause and the re-measurement; §8 items **19–25** added with owners; **§9** added (this record's founder-facing half); closing stamp extended |
| `.planning/STATUS.md` | the same six → seven correction, dated; the lane floor 2323 → 2331; the wave's outcome and the un-closed finding recorded in the 2026-09-15 block and in the Part 2 gate row |
| `.planning/FOUNDER-OPEN-DECISIONS.md` | **FD-79**'s row gains the dated constraint: the middle answer (a retake replaces the proposal but keeps what the member added) needs a provenance field on `SchemaV3.WorthyHabit` — `curatedID` is set for every library habit however it got there — which is a schema change and therefore **FD-17 territory**. The choice as it stands is binary: compound, or lose library additions silently |
| `scripts/ship-check.sh` | `MIN_IOS_TESTS` 2323 → 2331 |
| `scripts/ship-check-history.md` | the bump entry with the arithmetic (2323 + 4 + 1 + 3 = 2331) and the measured total |

---

## Concerns handed forward

1. **The custom-field display finding is open and the review's cause was wrong.** This is the one
   that matters: the fix was applied as prescribed and the behaviour did not move. Anyone
   reading the review's Important 1 will think it is closed. It is §8 item 9, owner fix plan A's
   wave, and it needs a decision (hard stop at 60, or a counter that goes negative and gates the
   CTA) as much as a fix.
2. **The simulator read was pixels, not the accessibility tree.** `inspect` and the MCP
   `screenshot` action were both unavailable again, so the field's value was read off a
   rendered screenshot. The saved row is the stronger evidence and it agrees.
3. **z3's scripted revert failed** (its inverse was an empty-string match) and the rollback line
   was restored by hand; the file's `sha256` was checked back to its pre-mutant value. Disclosed
   in the ledger rather than papered over.
4. **F2's pure rule is new API.** `RedesignHabitsMapping.cueWrites(_:onFile:)` was added so the
   pairing could be tested on values instead of through a SwiftUI body. It is used in one place.
5. **The floor rides in the fix-wave commit**, not a standalone `chore(gate):` commit, because
   the wave is one commit by instruction. Recorded in the history file.

---

## Logs

`fix-wave-logs/` — `focused.log`, `focused-2.log` (the 12-class set), `full-suite.log` and
`full-suite.xcresult`, `mutants.log` (the ledger) and `mutant-z{1..5}.log`, `capture22.log`,
`cmp22.log`, `ship-check.log`, and the four `habcustom-fixed*.png` captures.
