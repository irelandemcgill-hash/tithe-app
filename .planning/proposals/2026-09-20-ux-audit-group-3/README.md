# UX audit group 3 — U-13, U-12, U-10, FD-130(b) (staged, unlanded)

Branch `staged/ux-audit-group-3`, cut from `145f1fb7` (the branch tip of `redesign-2026-09` at
dispatch time), built in its own worktree
(`/Users/irelandmcgill/Tithe/.claude/worktrees/agent-a4bea245002f08d89`). Six commits — four
fixes, one docs/tests addendum for two of U-10's captures, one full-suite fallout fix — so any of
the four items still converts independently (the fallout fix, `da064cc6`, touches only files U-10
already touched, so it rides with U-10 if that item converts and is a no-op otherwise):

- `4b971fd3` — U-13 (the money gate's primary becomes the hold button)
- `76a83e64` — U-12 (the 7-day window disclosed before it lapses, Future path only)
- `ec4e9ab6` — U-10 (a pill can say it is working)
- `deb68e90` — FD-130(b) (a gift's return-link dead end gets its word back)
- `0e990e9a` — two small DEBUG capture aids for U-10 (paywall/linkChecking working-state
  screenshots), not itself a member-facing change
- `da064cc6` — two full-suite fallout pin fixes from U-10 (see "Suite" below)

All captures below: simulator **iPhone 17e** (`1DF38A08-1DC8-4730-B0A2-4711CF0D8044`), **Debug**
configuration, **text size 100%**, **fixture data**, status bar overridden (9:41, full signal,
full battery), 5 second settle after launch — the same recipe `scripts/capture-sweep.sh` uses,
run by hand per-node (a full 104-node sweep was not needed; every touched node is captured
individually below). The tracked script itself was not edited.

**Before** (`exitConfirm-before.png` only) = commit `145f1fb7`, built to a separate DerivedData
(`tithe-proposals-2-before`) by checking that commit out in this worktree, building, capturing,
and checking `staged/ux-audit-group-3` back out immediately (working tree was clean throughout;
no file was ever left uncommitted mid-swap). **After** = branch head (all five commits applied),
built to `tithe-proposals-2`.

---

## U-13 — the hold belongs on the step that cannot be undone

**Problem.** `exitPending` ("Hold to step away", `Tithe/Screens/Redesign/SessionExitScreens.swift`
~:75-81) held the member's finger for 900ms on a step that moves nothing
(`RedesignExitChain.pending`'s `stepAwayAction` is `confirmEarlyExit()`, which the service's own
comment says leaves shields up). `exitConfirm`'s primary — the tap that records the obligation
and drops the shields (`RedesignExitChain.confirm`'s `moveAction`, `RedesignExitChain.swift:57-60`
→ `SessionService.confirmTitheAndExit()`) — was a single-tap `TithePillButton`
(`SessionExitScreens.swift`, formerly ~:169). The app held the reversible step and let the
irreversible one through on one tap.

**What is drawn.** `exitConfirm`'s primary is now `TitheHoldButton`
(`Tithe/Screens/Redesign/SessionExitScreens.swift:178-185`), same final label
(`Copy.primaryCTA`, "Move it and step away", unchanged), same `moveAction`. `TitheHoldButton`
gained the same `haptic: .none` opt-out shape `TithePillButton` already carries
(`Tithe/Components/Redesign/TitheHoldButton.swift:121-122`, default `.consequence` so every
other call site — `exitPending`, `setDelete`, `TitheDecisionScreen`'s `.hold` secondary — keeps
its haptic exactly as before); `exitConfirm` passes `haptic: .none` so the money moment's own
`moneyConfirm()` still fires exactly once, not twice, per the comment at
`SessionExitScreens.swift:163-177`. The resting fill (`baseFill: TitheColors.skye, fillColor:
TitheColors.espressoDeep, labelInk: TitheColors.espressoDeep`) reproduces the previous solid
pill's look pixel-for-pixel at rest — confirmed by the two captures below, not merely argued.

`exitPending` is **not** changed by this item, on purpose. **Founder's second question:**
whether `exitPending` should ALSO become a hold-free tap (since it moves nothing, per the audit's
own framing — "a hold on a step that does nothing" is its own smaller oddity, just not the one
U-13 was scoped to) or keep its 900ms hold as a deliberate "are you sure" pause independent of
reversibility, is not answered here.

| before | after |
|---|---|
| `exitConfirm-before.png` | `exitConfirm-after.png` |

The two captures are visually identical at rest, which is the point: a static screenshot cannot
show the gesture (900ms hold vs. tap), only the pixel, and the pixel is unchanged.

**What only hardware can prove:** the 900ms hold's progress fill (`TitheColors.espressoDeep` at
0.22 opacity sweeping over the skye base) is legible enough to read as "hold," and that a member's
thumb actually completes it rather than releasing early — not exercised here, reasoned from the
same primitive `exitPending`'s hold already uses in production. VoiceOver's assistive activation
path (`TitheHoldButton`'s `confirmFromAssistiveAction()`) was not driven live.

**Grant:** "convert U-13" (or, if the founder also wants `exitPending`'s hold reconsidered,
say so separately — this item does not touch it).

---

## U-12 — the 7-day window is disclosed before it lapses (Future path only)

**Problem.** `ObligationPolicy.windowCloses(for:)` (`Tithe/Services/ObligationPolicy.swift:63-65`,
read-only, unedited) had no render call site — the member's first word of the 7-day window was
`obLapsed`'s "The 7 days passed." Fitness already counts down its own window
(`HomeCarriedStandingCard.daysRemainingLabel`, `HomeScreen.swift:1198,1229`).

**What is drawn.** One line under the amount, on two surfaces, FUTURE PATH ONLY (Philanthropy
draws nothing — a gift has no deadline in code, FD-129(c); Fitness is untouched and keeps its own
line):

- `FulfillScreen` (`fulfill`) gained `windowLabel: String? = nil`
  (`Tithe/Screens/Redesign/ObligationScreens.swift:389`), rendered directly under the hero figure
  at the screen's own footnote token/ink (`subtitleSmall` / `TitheOpacity.faint`,
  `ObligationScreens.swift:411-419`). `RedesignFulfillFlow` supplies it only when
  `record.method == .future`.
- Home's obligation card gained `RedesignHomeContent.outstandingWindowLabel`
  (`Tithe/Screens/Redesign/RedesignHomeContent.swift:39`, default `""`, absent), rendered between
  "to Future" and the card's existing fine-print note at that note's own token/ink
  (`bodyMedium` / `statementInk` at 0.66, `HomeScreen.swift`'s `actionOutstandingBlock`), with
  **no re-spacing of anything but the added line** — the pre-existing `Spacer(height: 14)` before
  `completeTransferNote` is untouched.

**Proposed strings (P-60a/b/c, not final, not in the copy register — queued only if this converts)**,
from `RedesignObligationMapping.daysLeftToMoveLabel(now:windowCloses:)`
(`Tithe/Screens/Redesign/Integration/RedesignObligationMapping.swift:246-253`):

- P-60a: "N days left to move it." (2 or more days)
- P-60b: "1 day left to move it." (the singular)
- P-60c: "Today is the last day to move it." (under 24 hours remaining, still before the close)
- Past the window: nothing (nil) — `obLapsed` owns that state; this is not a fourth sentence
  written for it.

| variant | Home (`obOutstanding`) | `fulfill` |
|---|---|---|
| 6 days left | `obOutstanding-sixDays.png` | `fulfill-sixDays.png` |
| 1 day left | `obOutstanding-oneDay.png` | `fulfill-oneDay.png` |
| last day | `obOutstanding-lastDay.png` | `fulfill-lastDay.png` |

DEBUG-only capture aid: `ScreenFixtures.windowLabelOverride()`
(`Tithe/Debug/ScreenFixtures.swift`), driven by `-titheWindowLabel <sixDays|oneDay|lastDay>`,
wired into the `obOutstanding` and `fulfill` fixture nodes in `DebugScreenRouter.swift`. Absent,
both nodes are byte-identical to before this item (no flag was passed for any OTHER capture in
this proposal, and no other node moved).

**What only hardware can prove:** nothing further for the wording itself — the function is pure
and boundary-tested (5 cases: 7 days, 2 days, 1 day, under 24h, past). What a device would add is
only that the live route's `now` (a per-second `TimelineView` tick on Home, `Date()` on
`RedesignFulfillFlow`) never visibly disagrees between the two surfaces for the same record — not
exercised here.

**Grant:** "convert U-12 with P-60"

---

## U-10 — a pill can say it is working, not just look dead

**Problem.** Every StoreKit and bank wait rendered as a disabled `TithePillButton` — the same
look a dead, gated CTA gets (`RedesignPaywallFlow.swift` purchase pill,
`RedesignLinkFlow.swift:94-119` the three link-flow requests, `LinkCheckingScreen.swift`) — so
slow read identical to broken. The only spinner anywhere in the redesign was `SignInScreen`'s
Apple button (`SignInScreen.swift:333-335`).

**What is drawn.** `TithePillButton` gained `isWorking: Bool = false`
(`Tithe/Components/Redesign/TithePillButton.swift:132`): while `true`, the fill/ink stay at FULL
strength (`Metrics.fill`/`Metrics.ink` read `enabled: true` regardless of the `enabled` parameter
— never the disabled dim), the label swaps for the same `CircularProgressViewStyle` treatment
`SignInScreen`'s Apple button already uses (tinted from the style's own full-strength ink, no new
token), taps are blocked (`.disabled(!enabled || isWorking)`), and the accessibility VALUE reads
the proposed **P-61 "Working"** (VoiceOver only — nothing new is drawn as text; the sighted label
is unchanged).

Wired at the four call sites the task named:

- The paywall purchase pill: `PaywallScreen` gained `isPurchasing`
  (`Tithe/Screens/Redesign/PaywallScreen.swift`); `RedesignPaywallFlowModel` gained
  `state.isPurchasing`, narrower than the shared `isRequesting` (also covers
  `prepare()`/`restore()`/`retryProducts()`), set only around `bridge.purchase(plan)`
  (`RedesignPaywallFlowModel.swift`). The paywall **restore** control is a
  `TitheQuietTextButton`, not a pill, and is untouched, per the task's own scope.
- The three link-flow requests — `LinkCheckingScreen`, `LinkConsentScreen`, `LinkCompleteScreen`
  each gained `isWorking`, wired in `RedesignLinkFlow.swift` to `model.state.isRequesting` for
  `.checking`/`.consent`/`.complete`.

| screen | capture |
|---|---|
| Paywall, purchasing | `paywall-working.png` |
| linkChecking, requesting | `linkChecking-working.png` |

DEBUG-only capture aids (not member-facing): `-titheSeedPaywallPurchasing`
(`ScreenFixtures.paywallPurchasing(from:)`) and the existing `-titheSeedLinkChecking requesting`
flag, extended to also drive `LinkCheckingScreen.isWorking`. Both default off.

**Reduce Motion.** `ProgressView`'s spin is system-animated (SwiftUI's own, not a
`TitheAnimation`/`withAnimation` call this file makes), so it is exempt from the redesign's
Reduce-Motion wrapping rule the same way `SignInScreen`'s existing spinner already is — nothing
new to honor here, and nothing was added that needs `TitheAnimation.motion(_:reduceMotion:)`.

**What only hardware can prove:** a real StoreKit purchase or Plaid request actually taking long
enough for a member to notice the spinner (perceived performance, named as unevaluable by the
audit itself) was not measured; the pill's resting/working transition was seen only via the
DEBUG-forced state above, never a live in-flight request.

**Grant:** "convert U-10 with P-61"

---

## FD-130(b) — a gift whose return link never fires stays open forever

**Note on the contradiction, up front, as instructed.** This item's fix DELIBERATELY
CONTRADICTS **FD-128(a)**'s UI half (`.planning/FOUNDER-OPEN-DECISIONS.md` row FD-128, item (a):
"restrict attest-after-window to Future"), which is exactly what Hunt #1's same-day fix
(`RedesignObligationMapping.attestVisible`, the `guard method == .future` line) implemented on
2026-09-20. See both rows: **FD-128(a)** (the closure this un-does, for the post-window case
only) and **FD-130(b)** (the row that names the cost of that closure and recommends this exact
reopening, option 1).

**Problem.** `ConsequenceService.handleDonationComplete` (a digest-pinned file, **untouched**) is
the only writer that settles a Philanthropy record, reached only by the
`tithe://donation-complete` deep link. If the member gives and that link never fires (Safari
closed, the redirect broken, the host down), the record stays outstanding forever, the next
session stays gated, and — since Hunt #1 — "Confirm on my word" is hidden for Philanthropy with
no route back except "Give now" again.

**What is drawn.** One condition in `RedesignObligationMapping.attestVisible`
(`Tithe/Screens/Redesign/Integration/RedesignObligationMapping.swift:192-196`):

```swift
static func attestVisible(method: TitheMethod, capability: WitnessCapability?, windowHasPassed: Bool) -> Bool {
    if windowHasPassed { return method == .future || method == .cause }
    guard method == .future, let capability else { return false }
    return capability != .available
}
```

Past the window, a Future OR a Philanthropy record now shows "Confirm on my word." **Before** the
window, a charity obligation still shows nothing — Hunt #1's closure stands there, unchanged; this
item narrows the contradiction to the one case FD-130(b) names, not a full revert of Hunt #1.

`ObligationPolicy.swift`, `ConsequenceService.swift` and `DonationService.swift` are untouched, as
gated. No new string — the control reuses the existing `final` label ("Confirm on my word").

| state | capture |
|---|---|
| Philanthropy `fulfill`, past the window | `fulfill-cause-after-window.png` |

Captured via the existing `-titheCauseVariant` fixture flag, which already composed
`windowHasPassed: true` for `ScreenFixtures.fulfillCaptureAttestVisible` before this item existed
— so no new DEBUG aid was needed for this one; the flag's pre-existing shape happened to be
exactly right.

**What only hardware can prove:** that a real Philanthropy member reaches this exact past-window,
no-capability state through the live app rather than the fixture route (the live wiring is
`RedesignFulfillFlow.attestVisible`, unchanged by this item beyond the mapping call it already
made) — not exercised here.

**Grant:** "FD-130b option 1"

---

## Every pin changed, and why

- `TitheTests/RedesignFixPlanAPinTests.swift`, `testTheFourPillSitesWithTheirOwnHapticOptOut`
  (U-13) — the `exitConfirm` assertion now checks for the hold button's shape
  (`TitheHoldButton(`, `haptic: .none,`, `onComplete: moveAction`) instead of the pill's exact
  literal, with a dated comment explaining the swap; a new `XCTAssertFalse` confirms the old pill
  literal is gone.
- Same file, `testNoIntegrationHapticReachesAPillWithoutOptingOut` (U-13) — the call-graph scan
  only ever resolves `TithePillButton(` constructions, so `"ExitConfirmScreen.moveAction"` no
  longer appears in its `detected` set (this is not a rule change: the control the scan used to
  find is no longer a pill). The set literal and the `optedOutCount == detected.count + 2`
  arithmetic comment are both updated with a dated note (5→4 consumers, 7→6 opted-out sites).
- `TitheTests/RedesignObligationMappingTests.swift`, `test_theWordIsNeverOfferedOnACharityObligation`
  (FD-130b) — renamed `test_theWordIsNotOfferedOnACharityObligationBeforeTheWindow`, narrowed to
  the still-true half (before the window), with a dated comment citing both FD-128(a) and
  FD-130(b) and pointing at the new test for the reopened half.

- `TitheTests/RedesignFixPlanAPinTests.swift`, `testPillButtonFiresTheActionHapticInItsActionWrapper`
  (U-10 fallout, `da064cc6`) — the `handleTap()` guard literal it asserted changed from
  `"guard enabled else { return }"` to `"guard enabled, !isWorking else { return }"`; updated with
  a dated comment.
- `TitheTests/PaywallTermsLinksTests.swift`, `test_bodyAndCTADrawTheResolvedHeadlineAndCTANotTheRawConstants`
  (U-10 fallout, `da064cc6`) — NOT edited; instead `PaywallScreen.bottomCTA`'s `TithePillButton(`
  call was reformatted back onto one line (no behavior change) so the pin's single-line source
  scan still matches, since the multi-line shape U-10 first landed was incidental, not load-bearing.

No other existing pin was touched. Every change above is dated and named in-file (U-13 / U-10 /
FD-130b respectively), per the house rule against silent pin edits.

## New pins (one per item, at minimum)

- `SessionLoopPinTests.testExitConfirmsPrimaryIsTheHoldButtonNotAPill` (U-13)
- `SessionLoopPinTests.testTitheHoldButtonCarriesTheSameHapticOptOutShapeAsThePill` (U-13, the primitive)
- `RedesignObligationMappingTests.test_daysLeftToMoveLabelAtEveryNamedBoundary` (U-12)
- `RedesignObligationMappingTests.test_daysLeftToMoveLabelAgreesWithTheRealObligationPolicyWindow` (U-12)
- `ObligationScreensPinTests.test_fulfillWindowLabelDefaultsToAbsent` (U-12)
- `ObligationScreensPinTests.test_fulfillWindowLabelUsesTheFootnoteRungAndIsAbsentWhenEmpty` (U-12)
- `HomeScreensPinTests.testActionOutstandingWindowLineIsGatedAndUsesTheCardsOwnFinePrintRung` (U-12)
- `HomeScreensPinTests.test_contentCarriesTheOutstandingWindowLabelThroughAndDefaultsToAbsent` (U-12)
- `TithePrimitivesPinTests.testPillButtonIsWorkingDefaultsToFalse` (U-10)
- `TithePrimitivesPinTests.testPillButtonWorkingStateKeepsFullStrengthFillAndSwapsTheLabelForAProgressView` (U-10)
- `TithePrimitivesPinTests.testPillButtonWorkingAccessibilityValueIsTheProposedString` (U-10)
- `TithePrimitivesPinTests.testFourCallSitesWireTheirInFlightFlagToIsWorking` (U-10)
- `TithePrimitivesPinTests.testPaywallAndLinkCheckingCaptureAidsDefaultToNotWorking` (U-10 capture aids)
- `RedesignObligationMappingTests.test_theWordReopensOnACharityObligationOnlyOnceTheWindowHasPassed` (FD-130b)

## Named mutants, each run once and killed then restored byte-identical

- U-13, `SessionExitScreens.swift`: reverted `ExitConfirmScreen`'s primary back to
  `TithePillButton(Copy.primaryCTA, haptic: .none, action: moveAction)` →
  `testExitConfirmsPrimaryIsTheHoldButtonNotAPill` failed on 3 assertions.
- U-13, `TitheHoldButton.swift`: dropped the `if haptic == .consequence` guard on both completion
  paths (reverted to an unconditional `TitheHaptics.play(.consequence)`) →
  `testTitheHoldButtonCarriesTheSameHapticOptOutShapeAsThePill` failed on 2 assertions.
- U-12, `RedesignObligationMapping.swift`: `daysLeft >= 2` → `daysLeft >= 1` (collapsing the
  2-day and 1-day wording) → `test_daysLeftToMoveLabelAtEveryNamedBoundary` failed on the
  two-day assertion (`"1 days left to move it."` where `"2 days left to move it."` was expected).
- U-12, `ObligationScreens.swift`: `if let windowLabel, !windowLabel.isEmpty` → `if true` — a
  compile-level kill (`windowLabel` is `String?`, cannot be handed to `Text` unwrapped), the same
  class of mutant-kill the group-2 proposal's U-8 pin used.
- U-12, `HomeScreen.swift`: same substitution on the Home card's guard →
  `testActionOutstandingWindowLineIsGatedAndUsesTheCardsOwnFinePrintRung` failed on the
  "absent, not blank" assertion (an XCTAssertTrue failure, not a compile error, since the Home
  card's `Text` reads a non-optional `String`).
- U-10, `TithePillButton.swift`: reverted both `enabled: isWorking ? true : enabled` occurrences
  to plain `enabled` → `testPillButtonWorkingStateKeepsFullStrengthFillAndSwapsTheLabelForAProgressView`
  failed on 2 assertions.
- U-10, `RedesignLinkFlow.swift`: the `.checking` case's `isWorking: model.state.isRequesting` →
  `isWorking: false` → `testFourCallSitesWireTheirInFlightFlagToIsWorking` failed (found 2 of the
  3 link-flow sites, not 3).
- U-10 capture aids, `DebugScreenRouter.swift`: `isPurchasing: ScreenFixtures.paywallPurchasing(from: paywallArgs)`
  → `isPurchasing: false` → `testPaywallAndLinkCheckingCaptureAidsDefaultToNotWorking` failed.
- FD-130(b), `RedesignObligationMapping.swift`: reverted `attestVisible` to Hunt #1's
  unconditional `guard method == .future else { return false }` (dropping the `windowHasPassed`
  reopening) → `test_theWordReopensOnACharityObligationOnlyOnceTheWindowHasPassed` failed on the
  first 2 assertions.

Every mutant was applied with a scoped `sed`/`perl` substitution or a manual edit, confirmed by
`grep`, run against the one named pin, then restored via `cp` from a pre-edit backup and the
restore was verified with `git diff --stat`/`grep` before the next step.

## Suite

Full suite once, base **2738**, **at final branch head (`da064cc6`)**: **2752 executed, 4
skipped, 0 failures** (+14 for the fourteen new pins across all four items; every renamed pin is
not a net addition). An intermediate full run right after the four items' own commits (`0e990e9a`)
surfaced **2 failures** — `PaywallTermsLinksTests.test_bodyAndCTADrawTheResolvedHeadlineAndCTANotTheRawConstants`
and `RedesignFixPlanAPinTests.testPillButtonFiresTheActionHapticInItsActionWrapper`, both U-10
fallout not anticipated when that item was scoped — fixed by `da064cc6` and reported there, not
silently absorbed.

## Invariants checked

- `REDESIGN_ENABLED` sites in `Tithe/`: **32** (unchanged) — checked after every commit.
- `#if` count in `PaywallScreen.swift`: **0** (untouched).
- `Tithe.xcodeproj` untouched — no file needed adding; every new symbol lives in an existing
  compiled file.
- None of the never-edit files (`SettlementService`, `ConsequenceService`, `ConsequenceStore`,
  `ObligationPolicy`, `ObligationSurface`, `DonationService`, `LinkedAccountStore`,
  `FitnessExitDecisionView`, `ConsequenceRecord`, `BankConnectionService`, `WitnessRule`,
  `SessionService`, `SessionPhase`, `ShieldEnforcementService`, `LaunchConfigService`,
  `Schema*.swift`, `TitheMigrationPlan`, `QuizViewModel`, `HabitRecommendationEngine`,
  `SubscriptionService`) appear in `git diff --stat 145f1fb7..HEAD`.
- No member-facing string outside the three PROPOSED sets (P-60a/b/c, P-61) was added, changed,
  or removed.

## Concerns for the founder

1. **U-13's second question, left open on purpose:** whether `exitPending`'s own 900ms hold
   (which, unlike `exitConfirm`'s, moves nothing) should become a plain tap now that the hold has
   moved to the step that matters, or whether it stays as a deliberate pause independent of
   reversibility. Not decided here.
2. **U-12's wording is generalized past the drawing's three literal examples** (P-60a is a
   format, not three fixed strings) — table-tested at every boundary the task named, but a
   member with, say, 5 days left has not been captured as a picture (only 6/1/last-day were, per
   the task's own list); the wording is the same function, just not separately screenshotted.
3. **FD-130(b)'s reopening is narrower than a full revert of Hunt #1** — it applies only past the
   window. If the founder's intent was closer to "undo Hunt #1 for Philanthropy entirely," that
   is a different, larger change (and would re-open the capability-based branch too, which this
   item leaves closed for `.cause`).
4. **No live device or sandbox was driven for any of the four items** — every capture above is
   the DEBUG fixture/seed route, per the task's own capture recipe.
