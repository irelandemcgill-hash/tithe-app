### Task 4: The shield's false states (A14, A15)

**Files:** Modify `Tithe/ShieldCopy.swift`, `ShieldConfigExtension/ShieldConfigurationProvider.swift:60-115`,
`ShieldActionExtension/ShieldActionExtension.swift:6-12, 61-62`; `TitheTests/ShieldCopyTests.swift`
(existing; else create and register with anchor `RedesignTabsFlowPinTests.swift`).

- [ ] **Step 1: Failing tests.**

```swift
func test_subtitleIsStandardWhenNoSessionIsActive() {
    XCTAssertEqual(ShieldCopy.subtitle(isActive: false, isFitness: true, progress: 120, target: 200, unit: "steps", secondary: nil), ShieldCopy.standardSubtitle)
}
func test_subtitleIsStandardWhenTheFitnessKeysAreAbsentOrZero() {
    XCTAssertEqual(ShieldCopy.subtitle(isActive: true, isFitness: true, progress: 0, target: 0, unit: "steps", secondary: nil), ShieldCopy.standardSubtitle)
    XCTAssertEqual(ShieldCopy.subtitle(isActive: true, isFitness: true, progress: nil, target: nil, unit: "steps", secondary: nil), ShieldCopy.standardSubtitle)
}
func test_subtitleShowsFitnessProgressOnlyForALiveWellbeingSession() {
    XCTAssertEqual(ShieldCopy.subtitle(isActive: true, isFitness: true, progress: 120, target: 200, unit: "steps", secondary: nil), "120 / 200 steps. \(ShieldCopy.standardSubtitle)")
}
```

  Mutants: drop the `isActive` guard; drop the `target > 0` guard. Source pin: the provider calls
  `ShieldCopy.subtitle(` and reads `"tithe.session.isActive"`.
- [ ] **Step 2: Run, expect FAIL.**
- [ ] **Step 3: Implement.** `ShieldCopy.subtitle(isActive:isFitness:progress:target:unit:secondary:)`
  pure; the provider reads `tithe.session.isActive` (bool) and passes optionals for the fitness
  keys (`object(forKey:) as? Double`). Correct the two comment blocks in the action extension,
  dated. Use `AppGroup.Keys` if the file is in the extension target; if not, keep the literals and
  add a comment naming the mirror (N-7).
- [ ] **Step 4: Run, expect PASS.** The extension has no fixture capture; the in-app shield
  references (`shield`, `shieldConfirm`) `cmp` byte-identical.
- [ ] **Step 5: Mutants**, reverted.
- [ ] **Step 6: Commit** `fix(shield): the fitness subtitle needs a live wellbeing session and real keys; comments corrected (fix plan A Task 4)`.

### Task 4b: Worthy Habits residuals carried from plan 8's final review (2026-09-15 amendment)

> Added 2026-09-15 after plan 8's whole-plan review parked seven minors for this plan. Only the
> decision-free ones are tasks here; the two that need a draw or a string are routed to the
> register (FD-78 for the rest-day control's sighted state; a new FD for clearing a cue).

**Files:** Modify `Tithe/Screens/Redesign/Integration/RedesignHabitsFlow.swift`,
`Tithe/Screens/Redesign/HabitsScreens.swift` (live-only arms), `TitheTests/RedesignHabitsFlowPinTests.swift`.

- [ ] **Step 1: Failing pins.** (a) the flow re-reads `isRestDay` when `scenePhase` becomes
  `.active` (an app left open across midnight stops suppressing the count line); (b) the `.cue`
  arm scrolls on live content like `.proposal`/`.custom` (`scrolls(for:isLive:)` returns true for
  `.cue` when live; mutant: drop it); (c) a proposal row whose cue has been chosen draws the cue as
  its sub-line before "Keep these" (the row content's `cue` is non-empty; the sub-line draw exists
  from plan 8 Task 0; mutant: pass "" for the proposal row's cue). Byte-identity: `habProposal`,
  `habCustom`, `habView` fixture `cmp` unchanged (the cue is live-only).
- [ ] **Step 2: Run, expect FAIL.**
- [ ] **Step 3: Implement.** `@Environment(\.scenePhase)` on the flow with
  `.onChange(of: scenePhase) { _, p in if p == .active { refreshRestDay() } }`; `.cue` added to the
  live-gated arms in `scrolls(for:isLive:)`; `content.proposals[i].cue = proposalCues[curatedID] ?? ""`
  (the row content gains `cue`, fixture `""`).
- [ ] **Step 4: Run, expect PASS** + the plan's constraint-5 set + `RedesignHabitsFlowPinTests`,
  `RedesignHabitsMappingTests`, `WorthyHabitsPinTests`; the 22 habits fixture nodes `cmp`.
- [ ] **Step 5: Mutants**, reverted.
- [ ] **Step 6: Commit** `fix(redesign): the rest day re-reads on foreground, the cue arm scrolls, a chosen proposal cue shows before Keep these (fix plan A Task 4b)`.

