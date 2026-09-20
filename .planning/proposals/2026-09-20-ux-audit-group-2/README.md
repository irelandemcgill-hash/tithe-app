# UX audit group 2 — U-1, U-4, U-8, U-9 (staged, unlanded)

Branch `staged/ux-audit-group-2`, cut from `02e624dc` (the branch tip of `redesign-2026-09` at
dispatch time), built in its own worktree
(`/Users/irelandmcgill/Tithe/.claude/worktrees/agent-a344370b895c9da6d`). Four commits, one per
item, so any subset converts independently:

- `ebf310dc` — U-1 (Schedule/Clarity unreadable retry pill)
- `c4a76098` — U-4 (sign-in threshold back chevron)
- `f1181361` — U-8 (habit-binding entry point hidden)
- `8d49a489` — U-9 (disabled pill contrast)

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

## U-9 — a disabled primary/cream pill dims its fill, not its ink

| before | after |
|---|---|
| `charityPicker-before.png` | `charityPicker-after.png` |
| `commitPaths-before.png` | `commitPaths-after.png` |
| `habCustom-before.png` | `habCustom-after.png` |

What changed, one sentence: `TithePillButton.Metrics.ink(for:enabled:)` no longer dims the label
for `.primary`/`.cream` when disabled — only the fill dims — so "Continue" on `charityPicker`
reads darker and more distinct against the same dimmed fill (see the cropped before/after
comparison below; both are `cmp`-confirmed to differ).

**Negative controls, both LOOKED AT and confirmed identical (not assumed):**
- `commitPaths` (`CommitPathsScreen`) draws no `TithePillButton` at all — it is
  `TithePathPanel` selection panels only, no disabled CTA — so its before/after are pixel-identical
  (`cmp` confirms `IDENTICAL`). Captured anyway per the task's explicit list; the identity is
  itself a useful check that nothing on that screen moved that shouldn't have.
- `habCustom`'s "Add to your habits" CTA is drawn `.gated`, not disabled `.primary`
  (`HabitsContentBlocks.swift:925`: `style: gated ? .gated : .primary`) — the empty field renders
  its placeholder ("Take a 10-minute walk" in grey), which is what makes `gated == true`. `.gated`
  is explicitly untouched by this fix, so this node is also pixel-identical (`cmp` confirms
  `IDENTICAL`).

Computed contrast, from the real token values (WCAG 2.x relative luminance, sRGB alpha
composited), not the evaluator's approximate figure:

| | ratio |
|---|---|
| enabled (solid skye `A8C8E6` fill, full espressoDeep `1E1515` ink) | **10.29:1** — matches the evaluator's own citation exactly, confirming the method |
| disabled OLD (skye@0.4 fill over `TitheColors.ground` `1E1515`, the ground `charityPicker`/`linkChecking` use, then espressoDeep@0.4 ink on top) | **1.55:1** — matches the evaluator's cited 1.53–1.57:1 |
| disabled NEW (same dimmed fill, full-strength ink) | **2.69:1** on that ground; **2.37:1** on `TitheDark.radialBase` (`0E0908`, the deepest ground in the corpus) |

This is a real, visible improvement (confirmed by eye on the cropped comparison, not just by
number) but it is **not** the evaluator's approximate "≈4.6:1", and it does **not** clear full WCAG
AA (4.5:1) or even the 3:1 large-text floor on its own. Flagged for the founder rather than
silently claimed as compliant: the evaluator's other listed option — adopting `.gated`'s own
treatment (4.95:1, already used and pinned elsewhere) — is the fix that would clear AA; this
commit implements the specific fix the task named ("dim the fill only, keep the ink"), not that
alternative.

**Every other fixture node whose capture changes because of U-9:** none. The full 104-node
before/after sweep (`sweep-diff.txt`) found exactly **4** differing nodes total across all four
items combined: `charityPicker` (U-9), `clarUnread` + `schedUnread` (U-1), `signIn` (U-4). No
other disabled-pill node in the 104-node fixture corpus happens to be captured in its disabled
state (`linkChecking`'s fixture capture, for instance, is in its idle/enabled state, not
mid-request) — U-9's blast radius is broader than this sweep can show (it changes the ink
computation for every disabled primary/cream pill in the app, live), but the STATIC 104-node
corpus only happens to catch one of them in the act.

**Grant:** "convert U-9"

---

## Every pin changed, and why

- `OtherTabsPinTests.testUnreadableGetsTheOutlinePillAndTheOthersTheFilledOne` (U-1) — dropped the
  `lowTopInset` assertion (the constant is deleted with `.lowTop`). New pin added alongside it,
  `testUnreadableStatesClearTheTabBar`, source-scans that "lowTop" is gone from all three touched
  files and that the `Anchor` type itself survives for a future case.
- `TithePrimitivesPinTests.testPillButtonDisabledStateDimsInkAndFillButStaysVisible` (U-9) —
  renamed `testPillButtonDisabledStateDimsTheFillOnlyOnPrimaryAndCreamKeepsInkFull`, re-pointed to
  the new ink-stays-full contract for `.primary`/`.cream`, with a new assertion that
  `.outlineDark`'s ink still dims on disable (unchanged) — the two-tier rule cannot silently
  collapse to one.

Both changes are dated and named in-file (U-1 / U-9 respectively), per the house rule against
silent pin edits. No other existing pin was touched.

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
- U-9: reverted `TithePillButton.swift` to `02e624dc` →
  `testPillButtonDisabledStateDimsTheFillOnlyOnPrimaryAndCreamKeepsInkFull` failed on both new
  assertions (`0.4` where `1.0` was expected).

Every mutant was restored via `cp` from a pre-edit backup and the restore was verified with
`git diff --stat` before the next commit.

## Suite

Full suite once, base `2723` (per the prior floor): **2727 executed, 4 skipped, 0 failures** at
branch head (four new pins account for the +4; the renamed U-9 pin is not a net addition).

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

1. **U-9's fix is real but partial.** The computed disabled-pill contrast moves from ~1.55:1 to
   ~2.4–2.7:1 depending on ground — a genuine, visible improvement, confirmed by eye on the
   cropped comparison above — but it does not reach WCAG AA (4.5:1) on its own. If full AA on a
   disabled pill is required, the evaluator's alternate fix (adopt `.gated`'s treatment, 4.95:1,
   already used and pinned elsewhere in the app) is the one that clears it; converting U-9 as
   drawn here does not close that gap by itself.
2. **U-1's in-shell `ScrollView` arm** (the code path the LIVE Schedule/Clarity tabs actually
   render) was reasoned through against the source, not driven on a live device — no simulator or
   hardware pass exercised that arm for this proposal.
