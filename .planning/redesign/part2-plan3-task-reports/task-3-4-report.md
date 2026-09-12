# Plan 3, Tasks 3 and 4 report: starting schedule hybrid, celebration

Lane `redesign-2026-09` at `f9e823f` before, commit `b832e68` after (one commit for both tasks: the container, seed, project and pin edits interleave the two nodes; recorded as a deviation from the plan's two commits).

## What landed

Task 3: `StartingScheduleFlowView.onDraft` (additive, default nil; `buildDraft` hands `(answers, draft)` out when set); `Integration/RedesignScheduleRowMapping.swift` (grouping by slot, coverage label, compact time range, label = declared timing); `Integration/RedesignStartingScheduleFlowModel.swift` (`receiveDraft`, `accept` = write, hour handoff, advance; `startFromNothing` = nil, advance; `back` = reveal to intake; completion once); `Integration/RedesignStartingScheduleFlow.swift` (shipped intake kept mounted under the reveal, `initialState(seed:makeSignal:)`); container `.startingSchedule` with the shipped `acceptAll` writes as a `ScheduleWriter` and the shipped `buildDraft` signal as `makeSignal`; seeds `-titheSeedSchedule`, `-titheSeedScheduleRows spec`, `-titheSeedScheduleAnswers`.

Task 4: `Integration/RedesignCelebrationMapping.displayHour(from24:)`; container `.celebration` (`CelebrationScreen` over the mapped hour, `completeOnboarding()`, success haptic once); seed `-titheSeedCelebrationHour` applied in `OnboardingSeed.apply`.

`RedesignOnboardingContainerPinTests.wiredCases` gains `startingSchedule` and `celebration`; sweep guard 8 -> 6 (dated correction in place).

## Tests

Focused run (`t34-focused-*.xcresult`): 123 executed, 0 failures across `RedesignScheduleRowMappingTests` (8), `RedesignStartingScheduleFlowModelTests` (10), `RedesignCelebrationMappingTests` (3), `OnboardingSeedTests` (+4), `ConvergencePinTests`, `RedesignOnboardingContainerPinTests`, `ReleaseFixtureBoundaryPinTests`, `RedesignDesignLinterTests`, `StartingScheduleBuilderTests`, `ResequenceRoutingTests`.

Named mutants, each against its pinned test, restored `shasum`-verified:

| mutant | edit | killed by |
|---|---|---|
| a | delete the `setEarliestHour` call in `accept()` | `test_acceptWritesBlocksSetsEarliestHourThenAdvances` |
| b | group by day (`$0.days.contains(block.dayOfWeek)`) instead of by slot | `test_groupsKeyOnSlotNotDay` |
| c | always print both meridiems (`if false`) | `test_timeRangeSharesMeridiemAndSplitsAcrossNoon` |
| d | `displayHour` returns 7 | `test_displayHourMapsMidnightNoonAndAfternoon` |

## Visual gate

| node | fixture args | seeded args | cmp | sha256 (16) | compare.mjs | recorded (G17) |
|---|---|---|---|---|---|---|
| startingSchedule | `-titheScreen startingSchedule` | `-titheSeedOnboarding startingSchedule -titheSeedMethod future -titheSeedSchedule reveal -titheSeedScheduleRows spec` | byte-identical | `e29b9629abf0fa2a` (both) | 1.54% ✓ | 1.54% |
| celebration | `-titheScreen celebration` | `-titheSeedOnboarding celebration -titheSeedMethod future -titheSeedCelebrationHour 7` | byte-identical | `9b2b770de8b48877` (both) | 1.33% ✓ (photo gate) | 1.33% |

Band attribution (FD-11): both residuals unchanged from the registration round and already attributed there; wiring changed no pixel (the `cmp`).

Live-route and variant captures, beside the fixtures in `$DROP/build/shots/`:

- `startingSchedule-live.png` (`e454482995299d48`): seeded answers `morning,coupleBlocks,weekdays`, a REAL draft through `StartingScheduleBuilder.build`. Two rows, both labelled "Mornings" (the declared timing), `MON–FRI`, notes `8:00–8:45 AM` and `1:00–1:45 PM` (the builder's morning anchors, 45-minute blocks). The difference from the fixture is the expected one ruling C3 describes: the frame's three illustrative named rows versus the builder's real slots. The duplicate label is FD-28's sub-item.
- `startingSchedule-intake.png` (`98d31189f411bab0`): the shipped intake in its shipped chrome, what a flagged build shows before the reveal. must-fix item 8 / FD-28.
- `celebration-nodraft.png` (`51f7b68cc6969205`): no `-titheSeedCelebrationHour`, the line dropped, what "Start from nothing" produces.

## Live walk

**Pending.** The interactive walk (intake taps, Build it, Looks right, then reading the written `FocusSchedule` rows and the `tithe.schedule.<id>.*` App Group keys back) needs the simulator integration, which on this machine is blocked until `sudo xcode-select -s /Applications/Xcode.app/Contents/Developer` is run (founder; the session cannot). What IS verified: the writer body in the container is the shipped `acceptAll` line for line (verified-in-code, `StartingScheduleFlowView.swift:207-226`); the model's write/handoff/advance order and the empty exit are pinned by recorder tests; the reveal renders a real builder draft on the seeded live route (capture above). Labelled not-yet-walked in `STATUS.md`.
