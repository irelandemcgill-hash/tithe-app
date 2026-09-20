# UX audit group 2 — U-1, U-4, U-8, U-9 (staged, unlanded)

Branch `staged/ux-audit-group-2`, cut from `02e624dc` (the branch tip of `redesign-2026-09` at
dispatch time), built in its own worktree
(`/Users/irelandmcgill/Tithe/.claude/worktrees/agent-a344370b895c9da6d`). Seven commits — four
fixes, one docs/proposal commit, and a two-part same-day correction — so any of the four items
still converts independently:

- `ebf310dc` — U-1 (Schedule/Clarity unreadable retry pill)
- `c4a76098` — U-4 (sign-in threshold back chevron)
- `f1181361` — U-8 (habit-binding entry point hidden)
- `8d49a489` — U-9 first drawing (**WITHDRAWN**, see below)
- `65dc2bbd` — docs(proposal): the original README + captures (this file has since been
  rewritten; the commit itself is not rewritten, per house rule)
- `7c6c9ae5` — U-9 correction, main fix (supersedes `8d49a489`)
- `08e6a36a` — U-9 correction, full-suite fallout (two pins flipped, one stale doc corrected —
  found by running the full suite after `7c6c9ae5`, not anticipated when the correction was
  scoped)

**U-9 was drawn twice.** The first drawing (`8d49a489`, "dim the fill only, keep the ink")
computed to ~2.4-2.7:1 on the real tokens — the coordinator caught this from
`charityPicker-after.png` alone (dark `espressoDeep` ink read dark-on-dark against its own
medium-dark composited fill) and withdrew it the same day. `8d49a489` is left in branch history
rather than rewritten (never amend, per house rule); `7c6c9ae5` + `08e6a36a` together are the fix
that actually stands, and every capture/number below reflects them, not the withdrawn first
drawing.

All captures below: simulator **iPhone 17e** (`1DF38A08-1DC8-4730-B0A2-4711CF0D8044`), **Debug**
configuration, **text size 100%**, **fixture data**, status bar overridden (9:41, full signal,
full battery), 5 second settle after launch — the same recipe `scripts/capture-sweep.sh` uses. A
copy of that script, pointed at my own simulator and `DerivedData` paths, ran the sweep (the
tracked script itself was not edited, per the task's instruction).

**Before** = commit `02e624dc` (pre-fix), built to a separate `DerivedData`
(`tithe-proposals-2-before`). **After** = branch head (all four commits applied), built to
`tithe-proposals-2`. Both were full sweeps of all 104 `DebugScreenRouter` fixture nodes.

---

## U-1 — the unreadable Schedule/Clarity retry pill clears the tab bar

| before | after |
|---|---|
| `schedUnread-before.png` | `schedUnread-after.png` |
| `clarUnread-before.png` | `clarUnread-after.png` |

What changed, one sentence: the two unreadable states now anchor `.bottom` (the same anchor
permission/empty already use) instead of the deleted `.lowTop`, so "Try again" — the only recovery
control on an unreadable Schedule/Clarity tab — clears the tab bar instead of being cut under it
(on `schedUnread` the pill was entirely invisible before; on `clarUnread` only the top arc of the
capsule showed).

What only hardware/live can prove: the in-shell `ScrollView` arm
(`respectsBottomInset: true`, `TabSurfaceBlocks.swift:60-92`) is what the LIVE Schedule/Clarity
tabs render (the fixture route above renders the other arm, `column.clipped()`). Reasoned through,
not captured: both call sites now omit `anchor:` entirely (so they get the type's `.bottom`
default), and that in-shell arm's `GeometryReader`/`ScrollView` wrapping is unchanged by this fix —
it already anchors `TitheDegradedBlock` the same way empty/permission do, which never had this bug.
No live device was driven for this proposal.

**Grant:** "convert U-1"

---

## U-4 — sign-in's threshold state gets a way back

| before | after |
|---|---|
| `signIn-before.png` | `signIn-after.png` |

What changed, one sentence: a back chevron (top-left, 48pt tap target, "Back" accessibility label
— the same `TitheBackGlyph` recipe `TitheOnboardingSpineChrome` draws on every other onboarding
screen) now appears on the threshold state, and only there.

What only hardware/live can prove: VoiceOver actually reading the "Back" label at that position,
and the real `state.goBack()` hop landing on `.theDeal` (reasoned from
`OnboardingState.previousScreen(before:)`, D14 — not driven live here; the fixture route's
`backAction` closure defaults to `{}` per the house "router-only screen" convention, so the
fixture capture proves the pixels, not the navigation).

**Grant:** "convert U-4"

---

## U-8 — hide the habit-binding entry point while the switch is dead

| before | after |
|---|---|
| `habView-live-before.png` | `habView-live-after.png` |
| `habAll-live-before.png` | `habAll-live-after.png` |

These four are the **live-seeded** route (`-titheSeedHabits habView` / `habAll`, launched through
the real `RedesignHabitsFlow` + `HabitsService`, the same `-titheSeedHabits` mechanism
`part2-plan8-task-reports/task-2-report.md` used) — **not** the `-titheScreen` fixture route.

That distinction is the finding: the `-titheScreen habView` / `habAll` fixture nodes (in the
104-node sweep, `sweep-diff.txt`) are **byte-identical** before and after — `isBindingAvailable`
defaults `true` there, so every reference-matched capture is untouched, on purpose. The "Put them
in the terms" row only disappears on the route a member can actually reach. No other `hab*` node
in the 104-node sweep differs either (see `sweep-diff.txt`).

What changed, one sentence: the invitation row (leads to the `.bind` step, which does nothing —
`HabitsService.isBindingSchemaLive == false`) is hidden on the live route; the layout re-flows
cleanly under Do-NOT #8 (empty modules disappear, no re-spacing beyond the missing row) — "Marked
on your word." moves directly up under the last habit row, into "Add a habit" / "Retake the values
quiz".

What only hardware/live can prove: nothing further — this pair of captures already is the live
route; a real device run would only re-confirm the same pixels.

**Grant:** "convert U-8"

---

## U-9 — a disabled primary/cream pill takes the `.gated` look (corrected)

| before | after |
|---|---|
| `charityPicker-before.png` | `charityPicker-after.png` |
| `commitPaths-before.png` | `commitPaths-after.png` |
| `habCustom-before.png` | `habCustom-after.png` |

**The drawing shown here is the corrected one (`7c6c9ae5`).** The first drawing (`8d49a489`,
"dim the fill, keep the ink full") is withdrawn — its `charityPicker-after.png` computed to
~2.4-2.7:1, not the ~4.5:1+ it was aiming for: `espressoDeep` is a DARK ink, so keeping it at full
strength over a dimmed (still fairly dark) skye/cream fill left dark-on-dark. My mistake in that
first fix, caught by the coordinator from the picture alone, corrected the same day.

What changed, one sentence: a disabled `.primary`/`.cream` pill now takes `.gated`'s own recipe
exactly (`TitheDark.habitCellAlt` fill, `TitheDark.ink55` ink — both LIGHT-on-dark, unlike the
withdrawn drawing's dark-on-medium-dark) — one disabled look in the app, not two — so "Continue"
on `charityPicker` now reads clearly (see the cropped comparison below).

**Negative controls, both LOOKED AT and confirmed identical (not assumed):**
- `commitPaths` (`CommitPathsScreen`) draws no `TithePillButton` at all — it is
  `TithePathPanel` selection panels only, no disabled CTA — so its before/after are pixel-identical
  (`cmp` confirms `IDENTICAL`). Captured anyway per the task's explicit list; the identity is
  itself a useful check that nothing on that screen moved that shouldn't have.
- `habCustom`'s "Add to your habits" CTA is already drawn `.gated`, not disabled `.primary`
  (`HabitsContentBlocks.swift:925`: `style: gated ? .gated : .primary`) — the empty field renders
  its placeholder ("Take a 10-minute walk" in grey), which is what makes `gated == true`. Since
  the fix makes disabled `.primary` MATCH `.gated`, this node was already the target look and
  stays pixel-identical (`cmp` confirms `IDENTICAL`).

Computed contrast, from the real token values (WCAG 2.x relative luminance, sRGB alpha
composited, two-stage — fill over ground, then ink over that composited fill, matching how
`.gated` actually renders):

| | ratio |
|---|---|
| enabled (solid skye `A8C8E6` fill, full espressoDeep `1E1515` ink) | **10.29:1** — matches the evaluator's own citation exactly |
| disabled, WITHDRAWN first drawing (skye@0.4 fill over `TitheColors.ground` `1E1515`, then espressoDeep@0.4 ink on top) | **1.55:1** old / **2.69:1** with the withdrawn fix — matches the evaluator's cited range, confirming the method, but short of AA |
| disabled, CORRECTED (`.gated`'s own recipe: `TitheDark.habitCellAlt` fill @0.10, `TitheDark.ink55` ink @0.55, both over the real ground) on `TitheDark.ground`/`TitheColors.ground` family (`#1A1211`, the general Habits/Tabs ground `.gated` normally sits on) | **4.97:1** |
| … on `TitheColors.ground` (`#1E1515`, `charityPicker`/`linkChecking`'s own ground) | **4.83:1** |
| … on `TitheDark.radialBase` (`#0E0908`, the deepest ground in the corpus) | **5.28:1** |

**All three clear WCAG AA (4.5:1).** No disabled `.primary`/`.cream` pill has a call site on the
paper ground today (`theme.outlinePill` maps to `.outlineHabits`/`.outlineHabitsPaper`, never
`.primary`/`.cream`), so the paper ground was not computed — there is nothing there to clear.

**Every other fixture node whose capture changes because of U-9 (either drawing):** none. The full
104-node before/after sweep, re-run after the correction (`sweep-diff.txt`), found exactly **4**
differing nodes total across all four items combined: `charityPicker` (U-9), `clarUnread` +
`schedUnread` (U-1), `signIn` (U-4) — unchanged from the first drawing's sweep, confirming the
correction's blast radius in the STATIC fixture corpus is the same one node. `linkChecking`'s
fixture capture is in its idle/enabled state, not mid-request, so it does not show a disabled
pill either; U-9's real blast radius (every disabled primary/cream pill, live) is broader than
this static corpus can show.

**Grant:** "convert U-9" (converts `7c6c9ae5` + `08e6a36a` together; `8d49a489` is superseded and
should not be converted on its own)

---

## Every pin changed, and why

- `OtherTabsPinTests.testUnreadableGetsTheOutlinePillAndTheOthersTheFilledOne` (U-1) — dropped the
  `lowTopInset` assertion (the constant is deleted with `.lowTop`). New pin added alongside it,
  `testUnreadableStatesClearTheTabBar`, source-scans that "lowTop" is gone from all three touched
  files and that the `Anchor` type itself survives for a future case.
- `TithePrimitivesPinTests.testPillButtonDisabledStateDimsInkAndFillButStaysVisible` (U-9 first
  drawing, `8d49a489`) — renamed `testPillButtonDisabledStateDimsTheFillOnlyOnPrimaryAndCreamKeepsInkFull`.
- That pin (U-9 CORRECTION, `7c6c9ae5`) — renamed AGAIN, to
  `testPillButtonDisabledPrimaryAndCreamTakeTheGatedLook`, re-pointed to the `.gated`-look
  contract: disabled `.primary`/`.cream` fill/ink now equal `.gated`'s own `habitCellAlt`/`ink55`
  exactly, `.gated` itself is asserted unchanged, enabled `.primary`/`.cream` keep their own
  skye/cream+espressoDeep recipe, and `.outlineDark`'s ink still dims on disable (unchanged) — the
  two-tier rule (styles with a fill to dim vs. styles without one) still cannot silently collapse.
- `WorthyHabitsPinTests.testAcceptanceFourTheUnansweredQuizHasAnInertCtaAndCannotAdvance` (U-9
  CORRECTION) — used to assert `.gated`'s fill was NEVER a disabled `.primary`'s fill ("a
  different picture"); flipped `XCTAssertNotEqual` → `XCTAssertEqual`, since the correction makes
  them the same picture on purpose.
- `WorthyHabitsSessionEndPinTests.testTheLiftCtaIsInertUntilZeroAndUsesTheSameInertStyleAsTheBlockedQuiz`
  (U-9 CORRECTION) — same flip, same reason.

Every change above is dated and named in-file (U-1 / U-9 / "U-9 correction" respectively), per the
house rule against silent pin edits. The two `XCTAssertNotEqual` → `XCTAssertEqual` flips were
caught by running the FULL suite after the correction (not just the new pin) — they were not
anticipated when the correction was scoped, and are reported here rather than silently folded in.
No other existing pin was touched.

## New pins (one per item)

- `OtherTabsPinTests.testUnreadableStatesClearTheTabBar` (U-1)
- `OnboardingFinalScreensPinTests.test_theThresholdStateHasAWayBack` (U-4)
- `HabitsServiceTests.test_isBindingAvailableMirrorsTheSchemaGuard` (U-8)
- `WorthyHabitsPhase9bPinTests.testInviteRowEntryPointIsGatedOnBindingAvailability` (U-8)

## Named mutants, each run once and killed then restored byte-identical

- U-1: reverted `TabSurfaceBlocks.swift` / `ScheduleScreen.swift` / `ClarityScreen.swift` to
  `02e624dc` → `testUnreadableStatesClearTheTabBar` failed on all three assertions.
- U-4: reverted `SignInScreen.swift` / `RedesignOnboardingContainerView.swift` to `02e624dc` →
  `test_theThresholdStateHasAWayBack` failed on all three assertions.
- U-8: reverted `HabitsService.swift` (removes `isBindingAvailable`) → the test TARGET fails to
  BUILD (`HabitsServiceTests.swift:124: value of type 'HabitsService' has no member
  'isBindingAvailable'`), a compile-level kill. Separately, with `HabitsService.swift` restored but
  `HabitsScreens.swift`/`RedesignHabitsFlow.swift` reverted →
  `testInviteRowEntryPointIsGatedOnBindingAvailability` failed on all three assertions and
  `test_isBindingAvailableMirrorsTheSchemaGuard` still passed (the flag itself was never the
  broken half in that arrangement).
- U-9 first drawing (`8d49a489`, superseded): reverted `TithePillButton.swift` to `02e624dc` →
  `testPillButtonDisabledStateDimsTheFillOnlyOnPrimaryAndCreamKeepsInkFull` failed on both new
  assertions (`0.4` where `1.0` was expected).
- U-9 correction (`7c6c9ae5`): reverted `TithePillButton.swift` to `8d49a489` (the first drawing)
  → `testPillButtonDisabledPrimaryAndCreamTakeTheGatedLook` failed on all 9 assertions
  (`#A8C8E6`/`#1E1515`/full-alpha ink where `#F5F1EA`-family fill/ink at 0.10/0.55 was expected).

Every mutant was restored via `cp` from a pre-edit backup and the restore was verified with
`git diff --stat` before the next commit.

## Suite

Full suite once, base `2723` (per the prior floor), **at the final branch head (`08e6a36a`)**:
**2727 executed, 4 skipped, 0 failures** (four new pins account for the +4; every renamed/re-pointed
pin is not a net addition). An intermediate full run right after `7c6c9ae5` (before the two
`.gated`-vs-`.primary` pins were flipped) surfaced **2 failures** —
`testAcceptanceFourTheUnansweredQuizHasAnInertCtaAndCannotAdvance` and
`testTheLiftCtaIsInertUntilZeroAndUsesTheSameInertStyleAsTheBlockedQuiz` — both fixed by `08e6a36a`
and reported, not silently absorbed. (That same run also hit a hung test runner once, unrelated to
the code change — recovered per the house procedure: kill, shut down/boot the simulator, wait 20s,
retry; the retry is the clean run reported here.)

## Invariants checked

- `REDESIGN_ENABLED` sites in `Tithe/`: **32** (unchanged).
- `#if` count in `PaywallScreen.swift`: **0** (untouched).
- No member-facing string added, changed, or removed (`git diff 02e624dc..HEAD -- Tithe/` has no
  new `static let … = "…"` or `Text("…")` literal).
- `Tithe.xcodeproj` untouched (`git diff --stat 02e624dc..HEAD -- Tithe.xcodeproj` is empty).
- `RedesignHabitsFlow.swift`'s own `.animation(.easeOut(duration: 0.24), value: step)` line
  (~:139, the parallel session's fix target) is untouched — the U-8 diff in that file touches only
  the `RedesignHabitsScreen(...)` call's argument list, several lines above it.
- None of the never-edit files (`SettlementService`, `ConsequenceService`, `ConsequenceStore`,
  `ObligationPolicy`, `ObligationSurface`, `DonationService`, `LinkedAccountStore`,
  `FitnessExitDecisionView`, `ConsequenceRecord`, `BankConnectionService`, `WitnessRule`,
  `SessionService`, `SessionPhase`, `ShieldEnforcementService`, `LaunchConfigService`,
  `Schema*.swift`, `TitheMigrationPlan`, `QuizViewModel`, `HabitRecommendationEngine`,
  `SubscriptionService`) appear in `git diff --stat 02e624dc..HEAD`.

## Concerns for the founder

1. **U-9 was drawn twice; only the second drawing (`7c6c9ae5` + `08e6a36a`) is being asked to
   convert.** The first drawing (`8d49a489`, "dim the fill, keep the ink") computed to
   ~2.4-2.7:1 — visibly short of AA — and is withdrawn; do not convert it on its own. The
   corrected drawing clears AA on all three real dark grounds (4.83-5.28:1) by making a disabled
   `.primary`/`.cream` pill match `.gated`'s own existing look exactly, rather than inventing a
   new token.
2. **U-1's in-shell `ScrollView` arm** (the code path the LIVE Schedule/Clarity tabs actually
   render) was reasoned through against the source, not driven on a live device — no simulator or
   hardware pass exercised that arm for this proposal.
3. **A hung test runner during verification**, unrelated to any of the four fixes (recovered per
   house procedure — kill, shut down/boot the simulator, wait 20s, retry) — noted in case the
   pattern recurs for whoever converts this branch.
