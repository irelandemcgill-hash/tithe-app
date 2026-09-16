### Task 1: The permission hatch and the onboarding's acknowledgement (A1, A2)

**Files:** Modify `RedesignPermissionsFlowModel.swift:60-80`, `PermissionsScreen.swift:120-130, 740-760`,
`TithePillButton.swift`, the selection primitives; Create `TitheTests/RedesignFixPlanAPinTests.swift`.

- [ ] **Step 1: Failing tests.** In the existing `RedesignPermissionsFlowModel` test class (grep
  `TitheTests` for it; create `RedesignPermissionsFlowModelTests` if absent):

```swift
func test_screenTimeDenialUnlocksNotNowAndSkipAdvances() {
    let model = RedesignPermissionsFlowModel(/* the existing test seam: a bridge whose Screen Time request returns denied */)
    model.requestCurrent()            // the step-1 CTA; the seam records the denial
    XCTAssertEqual(model.screen.secondaryLabel, CopyBank.Permissions.ScreenTime.deniedNotNow)
    model.skip()
    XCTAssertEqual(model.screen.step, .notifications)
}
func test_screenTimeWithNoDenialHasNoSecondaryAndSkipIsANoOp() {
    let model = RedesignPermissionsFlowModel(/* seam: not yet asked */)
    XCTAssertNil(model.screen.secondaryLabel)
    model.skip()
    XCTAssertEqual(model.screen.step, .screenTime)
}
```

  (Read the model's existing tests for the seam's real shape; the assertions above are the
  contract. Mutant: restore the unconditional guard at `:68` → the first test fails.) In
  `RedesignFixPlanAPinTests`: a source pin that `TithePillButton.swift`'s action wrapper calls
  `TitheHaptics.action()` and that `RedesignExitChain.swift`'s two own-haptic sites pass
  `haptic: .none`; a pin that `HabitsChip`, `TithePathCell`, `TitheChoiceList`, `TitheRateRows`
  each contain `TitheHaptics.selection()`. Mutant: delete the call in one primitive.
- [ ] **Step 2: Run, expect FAIL.**
- [ ] **Step 3: Implement.** `skip()`: `guard screen.step != .done else { return }; if screen.step == .screenTime { guard screen.screenTimeDenied else { return } }` where `screenTimeDenied` is the model's recorded failure (the same fact `PermissionsSequence.escapeLabel(for:recordedFailure:)` reads; add the stored flag on the model if the bridge does not already surface it). `stepCopy` for `.screenTime`: `secondary: screenTimeDenied ? CopyBank.Permissions.ScreenTime.deniedNotNow : nil`. The step-1 back control: mirror the shipped route (a back on step 1 leaves the permissions node to the previous onboarding node; read `RedesignOnboardingContainerView` for the container's back). `TithePillButton`: `enum Haptic { case action, none }`, `var haptic: Haptic = .action`, fire in the action wrapper. The primitives: `TitheHaptics.selection()` in their tap handlers. De-duplicate: any redesign call site that already fires a haptic on the same tap passes `.none` (grep `TitheHaptics` under `Screens/Redesign`).
- [ ] **Step 4: Run, expect PASS**, plus the constraint-5 set. Byte-identity: `-titheScreen permissions`, `permissionsDenied` (if a node exists), `fork`, `amountFuture` before/after `cmp`.
- [ ] **Step 5: Mutants**, reverted by inverse edit.
- [ ] **Step 6: Commit** `fix(redesign): the Screen Time step keeps its Not now after a denial; every onboarding act is acknowledged (fix plan A Task 1)`.

