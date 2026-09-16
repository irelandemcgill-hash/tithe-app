### Task 3: The session loop's end and its acknowledgement (A10 to A13)

**Files:** Modify `ConsequenceConfirmationView.swift:10-22, 80-95`, `RedesignExitChain.swift:95-120`
(the fallback mount), `RedesignTerminalFlow.swift`, `CommitFlowSessionScreens.swift` (the active
screen's secondary CTA), `TitheDesignSystem.swift:2125-2150`; `RedesignFixPlanAPinTests.swift`.

- [ ] **Step 1: Failing tests** (source pins): `ConsequenceConfirmationView` declares
  `var autoDismisses: Bool = true` and its `.task` guards on it; the redesign's fallback mount
  passes `autoDismisses: false`; `RedesignTerminalFlow` contains `TitheHaptics.tap()` and
  `AudioService.shared.playConsequenceAcknowledged()` in an `onAppear`; `showThirds()` reads
  `-titheShowThirds`; the active screen hides `Copy.secondaryCTA` when the phase is
  `.fitnessConsequenceActive` (a behavioural test on the mapping/flow input if one exists, else a
  source pin). Mutants: revert each.
- [ ] **Step 2: Run, expect FAIL.**
- [ ] **Step 3: Implement** per rulings A-4 to A-6 and the A13 line. `showThirds()`:
  `if ProcessInfo.processInfo.arguments.contains("-titheShowThirds") { overlay } else { self }`
  inside the existing `#if DEBUG`.
- [ ] **Step 4: Run, expect PASS** + the set; byte-identity for `exitConfirm`, `sessionComplete`,
  `conseqConfirm`, `sessionActive` (`cmp`). Walk: seed a Philanthropy owed terminal
  (`TITHE_OBLIGATION_STATE` + method cause, or the plan 5 seeds) and confirm the cover holds until
  Continue; capture it.
- [ ] **Step 5: Mutants**, reverted.
- [ ] **Step 6: Commit** `fix(redesign): the fallback consequence cover holds under the flag; terminals play the acknowledgment cue; the debug thirds grid is opt-in; Unlock options hides during a fitness consequence (fix plan A Task 3)`.

