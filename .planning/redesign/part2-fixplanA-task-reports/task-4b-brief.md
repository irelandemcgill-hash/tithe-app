### Task 4b: Worthy Habits residuals carried from plan 8's final review (2026-09-15 amendment)

> Added 2026-09-15 after plan 8's whole-plan review parked seven minors for this plan. Only the
> decision-free ones are tasks here; the two that need a draw or a string are routed to the
> register (FD-78 for the rest-day control's sighted state; a new FD for clearing a cue).

**Files:** Modify `Tithe/Screens/Redesign/Integration/RedesignHabitsFlow.swift`,
`Tithe/Screens/Redesign/HabitsScreens.swift` (live-only arms), `TitheTests/RedesignHabitsFlowPinTests.swift`.

- [ ] **Step 0: The over-cap display (plan 8 fix wave, Important 1, unclosed).** The custom field
  renders characters past `Copy.customCharacterLimit` that the save discards, because the bound
  value is constant past the cap wherever the cap sits and SwiftUI pushes nothing back into the
  editing buffer. Fix in `HabitsScreens.swift`'s custom `TextField` (live route only): keep a local
  `@State` mirror of the text and `.onChange(of: localText) { _, t in if t.count > Copy.customCharacterLimit { localText = String(t.prefix(Copy.customCharacterLimit)) }; customTextChanged(localText) }`,
  so the buffer itself is truncated; the same for the cue's own-words field. Also cap
  `c.cueChosen` (`RedesignHabitsFlow.swift:242`) and the proposal row's drawn cue with
  `customCapped` so no drawn cue exceeds 60 while `setCue` stores 60 (plan 8 fix-wave re-review,
  2026-09-15). Pin: a source pin on the
  `onChange` truncation (mutant: drop it); simulator check: 70 typed characters read back as 60 via
  `inspect` (`fix-wave-logs/habcustom-fixed.png` is the failing state to beat). Fixture unchanged
  (`habCustom` `cmp`).
- [ ] **Step 0b: Breathing room above and below the tenure hero (FD-81, founder feedback
  2026-09-15).** On the live route only (the hero is empty on every fixture), the habits view's
  hero row gains a gap above (between the sub-line and the hero) and below (between the hero and
  the count line) taken from the screen's existing rhythm (`Metrics.habitsCountGap` above,
  `HabitsMetrics.headGap` below, or the nearest existing rungs; state which and why); the count
  line stays in the caption rung. Pin: a source pin that the hero branch carries both spacers and
  that the fixture branch (`tenureLabel.isEmpty`) is untouched (mutant: drop one spacer).
  Byte-identity: `habView`, `habNone`, `habAll` fixture `cmp` unchanged. Capture the live
  `habView` seeded at rest for the founder (`hab-walk-a1-hero-spacing.png`) and describe it.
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

