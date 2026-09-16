# Fix Plan A · Task 1 report — the permission hatch and the onboarding's acknowledgement (A1, A2)

Branch `redesign-2026-09`, from `f76d595`; committed as **`14ce45d`**. 2026-09-15.
Rulings applied: **A-1** (the hatch mirrors the shipped predicate), **A-3** (haptics land in the
primitives). Global constraints 1–6 honoured; evidence below.

---

## 1 · What changed (file:line, post-change)

### A1 — the step-1 hatch

| file:line | change |
|---|---|
| `Tithe/Screens/Redesign/PermissionsScreen.swift:41` | `PermissionsScreenState.screenTimeDenied: Bool = false` — the RECORDED FAILURE, the same fact the shipped route keeps in `PermissionsSequenceView.screenTimeFailure` (`:402`). |
| `Tithe/Screens/Redesign/PermissionsScreen.swift:55-62` | `PermissionsScreenState.secondaryLabel` — the shipped predicate as one computed property: steps 2/3 always carry their Not now, Done none, step 1 only once a denial is recorded. Mirrors `PermissionsSequence.escapeLabel(for:recordedFailure:)` (`PermissionsSequenceView.swift:132-140`). |
| `Tithe/Screens/Redesign/PermissionsScreen.swift:776-798` | `stepCopy` now reads `secondary: state.secondaryLabel` on all four steps (one predicate instead of four literals; steps 2/3/Done resolve exactly as before). |
| `Tithe/Screens/Redesign/Integration/RedesignPermissionsFlowModel.swift:52-70` | `tapPrimary()`: a `.denied` outcome on `.screenTime` sets `screenTimeDenied`; a `.granted` clears it (mirrors the shipped `advanceStep -> clearDenials`, `:826-851`). |
| `Tithe/Screens/Redesign/Integration/RedesignPermissionsFlowModel.swift:76-95` | `skip()`: `guard screen.step != .done else { return }; if screen.step == .screenTime { guard screen.screenTimeDenied else { return } }`, then clears both facts and moves. The prior unconditional step-1 guard (the trap, old `:68`) is replaced with a dated correction in the doc comment. |
| `…FlowModel.swift:97-99` | `back()` clears `screenTimeDenied` with `deniedLine`, as the shipped `goBack -> clearDenials` does. |

No new member-facing string: the escape reads `CopyBank.Permissions.ScreenTime.deniedNotNow`
(`CopyBank.swift:930`, "Not now"), the same constant the shipped hatch reads.

**Step-1 back — mirrored, not added, and said out loud.** The shipped route draws no back on
step 1 either: `PermissionsSequence.showsBack(atIndex:)` is `index > 0`
(`PermissionsSequenceView.swift:87-89`), and the chrome honours it at `:486`. The redesign's
`PermissionsScreen.showsBack` is `step != .screenTime` (`:123`) — identical. Ruling A-1 says
mirror the container, so **it is left as it is**. The way out of step 1 is the conditional Not
now, which is what C1 put back on the shipped route for exactly this member. The container
(`RedesignOnboardingContainerView.swift:63-72`) hands the node no back of its own, consistent
with the shipped sequence managing Back internally (`PermissionsSequenceView.swift:155-161`).

**The `.restricted` case.** Ruling A-1 names "a recorded denial **or** a `.restricted` status".
These are one fact here, not two: `RedesignPermissionsBridge.screenTimeOutcome(isAuthorized:
lastFailure:)` maps every not-authorized result — `.restricted` and `.accountOrNetwork`
included — to `.denied(line:)` (`RedesignPermissionsBridge.swift:35-37`), which is the same
collapse the shipped route makes at `PermissionsSequenceView.swift:801`
(`screenTimeFailure = focusAuthService.lastFailure ?? .cancelled`). Neither route shows the
escape *before* a request. Mirrored exactly.

**The DEBUG seed deliberately does NOT set it.** `RedesignPermissionsFlow.initialDeniedLine`'s
own invariant is that the seeded denied shot equals the fixture shot byte for byte
(`RedesignPermissionsFlow.swift:92-95`). A seeded line is a *drawn* state; a recorded failure is
something the member's own request produced. Only the second earns an escape — which is also
what keeps `permissionsDenied` byte-identical (§4).

### A2 — the acknowledgement (ruling A-3)

| file:line | change |
|---|---|
| `Tithe/Components/Redesign/TithePillButton.swift:82-100` | `enum Haptic { case action, none }`, `var haptic: Haptic = .action`, plus the `init` parameter (`:113`, `:121`). |
| `Tithe/Components/Redesign/TithePillButton.swift:175-182` | `handleTap()` fires `TitheHaptics.action()` — **after** the `guard enabled`, so a disabled or `.gated` pill stays visible, dead and silent. One site covers all 66 redesign pill call sites. |
| `Tithe/Components/Redesign/OnboardingContentBlocks.swift:208` | `TithePathCell` fires `TitheHaptics.selection()`. |
| `Tithe/Components/Redesign/AuditContentBlocks.swift:75-83` | `TitheChoiceList.toggle` fires `selection()` (both directions). |
| `Tithe/Components/Redesign/AuditContentBlocks.swift:117` | `TitheSingleChoiceList` fires `selection()` — see "beyond the four", below. |
| `Tithe/Components/Redesign/AuditContentBlocks.swift:354` | `TitheRateRows` fires `selection()`. |
| `Tithe/Components/Redesign/HabitsContentBlocks.swift:621` | `HabitsChip` fires `selection()`. |
| `Tithe/Components/Redesign/BranchContentBlocks.swift:93-113` | `TitheAmountBlock`'s two steppers route through `adjust(by:)`, which fires `TitheHaptics.tap()` **only on a value change** — the shipped `StakeDial` rule (`Screen9_Amount.swift:90-95`). Covers `amountFuture`, `amountCause` and `fitTarget`. |
| `Tithe/Screens/Redesign/SessionExitScreens.swift:169` | `haptic: .none` (defers to `moneyConfirm()`). |
| `Tithe/Screens/Redesign/ObligationScreens.swift:409` | `haptic: .none` (defers to `RedesignFulfillFlow.claim`'s `action()`). |
| `Tithe/Screens/Redesign/StartingScheduleScreen.swift:80` | `haptic: .none` (defers to the container's `ScheduleWriter` `commit()`). |
| `Tithe/Screens/Redesign/Integration/RedesignHabitsFlow.swift:374-379` | the duplicate `TitheHaptics.play(.selection)` in `toggleChip` removed — `HabitsChip` fires it now, and covers `habCustom`'s categories too, which `toggleChip` never reached. |

**Beyond the ruling's four, reported not silent.** `TitheSingleChoiceList`
(`AuditContentBlocks.swift:102`) is `TitheChoiceList`'s single-select sibling over the *same*
`TitheChoiceRow`, and it is what `fitGoal` and `charityPicker` draw. Ruling A-3 names four
primitives; leaving this one out would have left two of the 23 onboarding screens F2 counted
silent, which is the finding the ruling exists to close. Added, flagged here, reversible in one
line if the controller disagrees.

**Quiet links were NOT given a haptic.** Ruling A-3's prose also says "quiet links fire
`tap()`". The controller's Task 1 enumeration is pill + the four selection primitives + the
dials, and adding it to `TitheQuietLink` would double three existing sites that ride quiet links
(`RedesignExitChain.swift:32` `gateCross()`, `RedesignShieldFlow.swift:31` `tap()`,
`RedesignFulfillFlow.swift:108` `action()`) — each of which would then need its own opt-out
parameter. Carried, not settled: see §7.

---

## 2 · Haptic call-site audit (every `TitheHaptics` site under `Screens/Redesign` and `Components/Redesign`, post-change)

| # | site | control it rides | verdict |
|---|---|---|---|
| 1 | `TithePillButton.swift:180` `action()` | the pill itself | **NEW** — ruling A-3's home |
| 2 | `OnboardingContentBlocks.swift:208` `selection()` | `TithePathCell` (fork) | **NEW** |
| 3 | `AuditContentBlocks.swift:81` `selection()` | `TitheChoiceList` (auditPlatforms, auditCommitments) | **NEW** |
| 4 | `AuditContentBlocks.swift:117` `selection()` | `TitheSingleChoiceList` (fitGoal, charityPicker) | **NEW** (beyond the four) |
| 5 | `AuditContentBlocks.swift:354` `selection()` | `TitheRateRows` (auditRatings) | **NEW** |
| 6 | `HabitsContentBlocks.swift:621` `selection()` | `HabitsChip` (habQuizValues/Weighs, habCustom) | **NEW**; replaces the flow's duplicate |
| 7 | `BranchContentBlocks.swift:111` `tap()` | `TitheAmountBlock` steppers | **NEW**, value-change only |
| 8 | `RedesignExitChain.swift:58` `moneyConfirm()` | `ExitConfirmScreen` **pill** | kept; pill opts out (`SessionExitScreens.swift:169`) |
| 9 | `RedesignFulfillFlow.swift:94` `action()` | `FulfillScreen` **pill** | kept; pill opts out (`ObligationScreens.swift:409`) |
| 10 | `RedesignOnboardingContainerView.swift:201` `commit()` | `StartingScheduleScreen` **pill** (via `ScheduleWriter`) | kept; pill opts out (`StartingScheduleScreen.swift:80`) |
| 11 | `RedesignExitChain.swift:32` `gateCross()` | `TitheQuietLink` (`CommitFlowSessionScreens.swift:508`) | kept; **no pill involved, nothing to suppress** |
| 12 | `RedesignShieldFlow.swift:31` `tap()` | `TitheQuietLink` (`ShieldPhaseScreens.swift:108`) | kept, no double |
| 13 | `RedesignFulfillFlow.swift:108` `action()` | `TitheQuietLink` (`ObligationScreens.swift:412`) | kept, no double |
| 14 | `RedesignOnboardingContainerView.swift:226` `success()` | `.onAppear` (celebration) | kept, not a control |
| 15 | `RedesignSetupFlow.swift:48` `selection()` | `TithePathPanel` (`CommitFlowSessionScreens.swift:88`) | kept, not a pill, not one of the four |
| 16 | `RedesignClarityTab.swift:240` `tap()` | Clarity card mark row | kept (PC-9) |
| 17 | `RedesignHabitsFlow.swift:384` `selection()` | plain `Button` (`HabitsScreens.swift:355`, pace) | kept, no double |
| 18 | `RedesignHabitsFlow.swift:417` `selection()` | plain `Button` (`HabitsScreens.swift:450`, Swap) | kept, no double |
| 19 | `RedesignHabitsFlow.swift:436` `tap()` | `HabitsMarkCircle` row | kept (PC-9, not doubled) |
| 20 | `RedesignHabitsFlow.swift:459` `selection()` | plain `Button` (`HabitsScreens.swift:1128`, library row) | kept, no double |
| 21 | `RedesignHabitsFlow.swift:612` `selection()` | plain `Button` (`HabitsScreens.swift:542`, rest day) | kept, no double |
| 22-23 | `TitheHoldButton.swift:209, :241` `consequence()` | the hold gesture | kept, not a pill |
| — | `RedesignHabitsFlow.toggleChip` (old `:374`, now a comment at `:374-379`) | `HabitsChip` | **REMOVED** — the primitive fires it now |

Every one of the 66 `TithePillButton` call sites was enumerated (`grep -rn "TithePillButton("`);
exactly three ride a closure that already plays its own haptic, and exactly those three opt out.
`ObLapsedScreen`'s pill (`ObligationScreens.swift:95`) draws the same call shape as
`FulfillScreen`'s but its `transferAction` is `RedesignHomeFlow`'s `completeTransfer`, which
plays nothing — it keeps the default, and a pin holds that distinction.

---

## 3 · TDD evidence

**Step 1–2 (red).** Tests written first; `step2-red.log:1289-1354` — sixteen compile errors, all
of the shape *"value of type `PermissionsScreenState` has no member `secondaryLabel` /
`screenTimeDenied`"*, `** TEST FAILED **` at `:1381`.

**Step 4 (green).** Focused set (the plan's constraint-5 classes + this task's):
`step4-green.log` — **120 tests, 0 failures**, `** TEST SUCCEEDED **`.
Wide guard set (26 classes: every test class that names `PermissionsScreen`, `TithePathCell`,
`TitheChoiceList`, `TitheRateRows`, `HabitsChip`, `TitheAmountBlock`, `StartingScheduleScreen`,
`FulfillScreen` or `ExitConfirmScreen`, plus the constraint-5 set and the linter):
`step4b-green-wide.log` — **366 tests, 0 failures**, `** TEST SUCCEEDED **`.
Classes: `RedesignPermissionsFlowModelTests`, `RedesignFixPlanAPinTests`, `RedesignFlagPinTests`,
`RedesignHomeFlowPinTests`, `RedesignTabsFlowPinTests`, `WorthyHabitsPinTests`,
`RedesignCorpusAccessibilityTests`, `HomeCopyPinTests`, `ObligationScreensPinTests`,
`OtherTabsPinTests`, `MoneyPathDigestPinTests`, `PermissionsScreenPinTests`,
`RedesignPermissionsBridgeTests`, `OnboardingFinalScreensPinTests`, `BranchesPinTests`,
`ConvergencePinTests`, `OnboardingStatementBeatsPinTests`, `AppSelectionScreenPinTests`,
`BackGlyphPinTests`, `RedesignObligationFlowPinTests`, `SessionLoopPinTests`,
`RedesignDesignLinterTests`, `TithePrimitivesPinTests`, `RedesignHabitsFlowPinTests`,
`SettingsPinTests`, `OutlinePillBorderAlphaPinTests`.

### New tests

`TitheTests/RedesignPermissionsFlowModelTests.swift` (existing class, four added):
- `test_screenTimeDenialUnlocksNotNowAndSkipAdvances` — the contract from the brief.
- `test_screenTimeWithNoDenialHasNoSecondaryAndSkipIsANoOp` — the contract from the brief.
- `test_theHatchReachesDoneAndTheChecklistReportsTheDenial` — the Done sequence reflects the
  denial (`["Off", "Shield only"]`, `granted == [false, true]`).
- `test_aGrantClearsTheRecordedDenial` — the shipped `clearDenials` lifecycle, including back.
- `test_skipIsANoOpOnScreenTimeAndOnDone` kept, with a **dated visible correction** to its doc
  comment: its step-1 rule is now "no-op until a denial is recorded", and its own model has
  never been asked, so the assertion stands unchanged.

`TitheTests/RedesignFixPlanAPinTests.swift` (NEW, registered via
`pbxadd.py … RedesignTabsFlowPinTests.swift TitheTests/RedesignFixPlanAPinTests.swift`),
8 source pins, all comment-stripped before scanning:
`testPillButtonFiresTheActionHapticInItsActionWrapper`,
`testTheThreePillSitesWithTheirOwnHapticOptOut`,
`testTheExitChainKeepsItsTwoOwnHaptics`,
`testTheFourSelectionPrimitivesFireTheSelectionHaptic`,
`testTheHabitsFlowDoesNotDoubleTheChipHaptic`,
`testTheAmountAndFitnessDialsTickOnAValueChange`,
`testTheHatchUsesTheShippedString`,
`testTheSecondaryMatchesTheShippedPredicateOnEveryStep`.

---

## 4 · Mutants — 6 applied, 6 KILLED, each reverted by its inverse edit

`scratchpad/lane-tools/fixplanA-task1-mutants.sh`; logs `task-1-logs/mutant-{a..f}.log`.

| # | mutant | killed by |
|---|---|---|
| a | the trap restored — `skip()` guards step 1 unconditionally again (the pass-1 state) | `RedesignPermissionsFlowModelTests` |
| b | the escape drawn unconditionally on step 1 (a skip on the one requirement before any denial — the thing B10 reserves to the founder) | `RedesignPermissionsFlowModelTests` + `RedesignFixPlanAPinTests` |
| c | `TitheHaptics.action()` deleted from `TithePillButton.handleTap` | `RedesignFixPlanAPinTests` |
| d | `HabitsChip`'s `selection()` deleted | `RedesignFixPlanAPinTests` |
| e | the money gate's `haptic: .none` dropped (double buzz under `moneyConfirm()`) | `RedesignFixPlanAPinTests` |
| f | the dial's `guard next != currentValue` dropped (a dead press at floor/ceiling answered as an act) | `RedesignFixPlanAPinTests` |

`git status --porcelain` after the run showed only the intended change set — no `git checkout --`,
no stash, no reset was used at any point.

---

## 5 · Byte-identity (`cmp`) — 11 / 11 identical

Captured through the fixture route (`-titheScreen <node>`) before and after, same simulator,
same status-bar override, fresh install per run:
`scratchpad/lane-tools/capture-fixplanA-t1.sh {before,after}`, shots in
`$DROP/build/shots/<node>-t1{before,after}.png`.

```
permissions: byte-identical              fork: byte-identical
permissionsNotifications: byte-identical amountFuture: byte-identical
permissionsHealth: byte-identical        fitGoal: byte-identical
permissionsDone: byte-identical          auditPlatforms: byte-identical
permissionsDenied: byte-identical        auditRatings: byte-identical
                                         habQuizValues: byte-identical
```

Zero moved pixels, so every one of these nodes' reference diffs is unchanged from the number it
last recorded — the render did not move, which is the whole claim: a stored `Bool` defaulting to
`false` and a haptic are both invisible.

> **Note on `permissionsDenied` (a P-item, §7).** The fixture seeds `deniedLine` only, not
> `screenTimeDenied`, so this node still draws the trapped screen — which is what byte-identity
> requires and what the seeded route's own invariant demands. The hatch therefore has **no
> fixture node and no reference PNG**; it is evidenced by the live walk below.

---

## 6 · The walk — a real denial through the real route

`-titheSeedOnboarding familyControls -titheSeedPermissions screenTime` (grants default to
`(false, false, false)`, so `RedesignPermissionsFlow.seededBridge` denies — the seam that exists
because `FocusAuthorizationService.requestAuthorization()` treats a thrown error as a GRANT on a
simulator, `FocusAuthorizationService.swift:302-307`, which is how the simulator hid this from
the gate in the first place). Shots in `$DROP/build/shots/`:

1. `t1walk-1-step1.png` — step 1 through the container, footnote, **no escape** (nothing
   recorded yet). Correct.
2. `t1walk-2-denied.png` — after "Connect Screen Time": the denied alert, and **"Not now" below
   the CTA**. The member is no longer trapped.
3. `t1walk-3-step2.png` — after "Not now": **step 2, Notifications**, with its own back and
   Later chrome. Not now advanced.
4. `t1walk-4-done.png` — after "Later": the Done checklist, **Screen Time · OFF**, unchecked
   circle, "Set The Terms" live. The Done sequence reflects the denial exactly as the shipped
   route does, from the service-side fact rather than the tap (I1).

---

## 7 · Constraints and concerns

**Constraints met.** (1) money path untouched — `MoneyPathDigestPinTests` green. (2) session
engine untouched — no edit to `SessionService`, `ShieldEnforcementService`,
`DeviceActivityMonitorExtension`. (3) no `#if REDESIGN_ENABLED` site added (`RedesignFlagPinTests`
green); every fixture capture byte-identical; the only Release-visible change is the haptic in
`TithePillButton`, which constraint 3 names explicitly and which no shipped-route screen draws
(all 66 call sites are under `Screens/Redesign` / `Components/Redesign`). (4) no new
member-facing string. (5) focused classes + named mutants, above. (6) one commit, no push, no
reset, no stash, no `git checkout --`.
`WorthyHabitsPinTests`' banned-symbol scan over `HabitsContentBlocks.swift` stays green:
`TitheHaptics` is neither a service nor an `@EnvironmentObject`/`@StateObject`.

**Concerns / carried:**

1. **P — `permissionsDenied` has no hatch variant.** The fixture node and its reference PNG
   still show the trapped screen. A `permissionsDeniedHatch` router node (or a
   `-titheSeedPermissionsRecorded` flag) would give the hatch a reference to diff against;
   adding a router case touches `DebugScreenRouter`'s node enumeration and its counts, which is
   out of this task's file list. Recommend it as a small item in Task 5 or a follow-up.
2. **P — quiet links are still silent.** Ruling A-3's prose names them; this task did not do it
   (see §1). Doing it needs the same opt-out parameter on `TitheQuietLink` for the three sites
   that already fire (`gateCross`, the shield's `tap`, `attest`'s `action`). One small, separate
   change.
3. **Reported, not resolved — the secondary is `disabled(state.isRequesting)` only.** The
   redesign's secondary is drawn in the bottom block (`PermissionsScreen.swift:673-691`), which
   differs from the shipped route's placement (`PermissionsSequenceView.swift:716-731`) only in
   layout; the predicate is now identical. No copy or geometry was changed.
4. **`TitheSingleChoiceList` is an extension of ruling A-3's named four** (§1). Flagged for the
   controller; one line to revert.
5. **Environment note, for the next lane worker.** A `xcodebuild test` run that fails to compile
   leaves the app target **unsigned** in `tithe-redesign-p3`, and every `simctl launch` then dies
   with `FBSOpenApplicationServiceErrorDomain code=1 … denied by service delegate
   (SBMainWorkspace)` — which looks like a simulator fault and is not one. `xcodebuild build`
   (or a successful `test`) restores it. Cost ~15 minutes here; worth a line in the QA agent's
   memory.

## 8 · Logs

`.superpowers/sdd/2026-09-15-redesign-fix-plan-a/task-1-logs/`: `step2-red.log`,
`build-before.log`, `capture-before.log`, `step4-green.log`, `step4b-green-wide.log`,
`mutants.out`, `mutant-{a..f}.log`, `capture-after.log`.
Tools added (untracked, `scratchpad/`): `capture-fixplanA-t1.sh`, `fixplanA-task1-mutants.sh`,
`fixplanA-task1-wide.sh`.

---

# Fix round 1 (2026-09-15) — review returned *Needs fixes*

From `14ce45d`. Two items, both closed. **`back()`'s behaviour is unchanged** (shipped parity)
and **no hatch fixture was added** — both carried, §F4.

## F1 · Important — `ShieldScreen`'s "Stay focused" pill double-fired

**Confirmed, and it was my error, not a judgement call.** `RedesignShieldFlow.swift:31` passes
`stayAction: { TitheHaptics.tap() }` into `ShieldScreen` (`CommitFlowSessionScreens.swift:337`),
whose `stayAction` is consumed by `TithePillButton` at `:393` — which now fires `action()` too.
My §2 audit resolved `stayAction` **by name** and landed on `ShieldConfirmScreen`'s
identically-named parameter (`ShieldPhaseScreens.swift:60`), a **different struct** whose
`stayAction` rides a `TitheQuietLink` (`:108`). Two structs, one parameter name, and a
by-name audit cannot tell them apart. The "exactly three" claim in §2 was therefore **wrong**;
the number is **four**.

**Fix:** `Tithe/Screens/Redesign/CommitFlowSessionScreens.swift:399` —
`TithePillButton(Copy.primaryCTA, haptic: .none, action: stayAction)`. The shield's whole answer
to "Stay focused" *is* the haptic (Do-NOT #6: the active-session screen is deliberately calm and
does not move), so `tap()` stands alone and the pill defers.

### Re-enumeration by the call graph, not by name

Redone mechanically over comment-stripped source: all **71** `TithePillButton(` sites under
`Screens/Redesign` and `Components/Redesign` were parsed into `(struct, action-parameter)`
consumer pairs (multi-line calls joined); every `Integration/*.swift` construction of those
structs was then searched for that parameter, with the argument expression resolved one hop
through a local `func` where it is a bare identifier. Script output kept at
`task-1-logs/pillgraph.txt`.

**Corrected supplier table — every supplier that fires `TitheHaptics` into a pill-consumed
parameter (dated correction to §2's "exactly three"):**

| supplier | parameter | consumer | opt-out |
|---|---|---|---|
| `RedesignShieldFlow.swift:31` `tap()` | `ShieldScreen.stayAction` | `TithePillButton` `CommitFlowSessionScreens.swift:399` | **`.none` (NEW this round)** |
| `RedesignExitChain.swift:58` `moneyConfirm()` | `ExitConfirmScreen.moveAction` | `TithePillButton` `SessionExitScreens.swift:169` | `.none` |
| `RedesignFulfillFlow.swift:94` `action()` (via `func claim`) | `FulfillScreen.transferAction` | `TithePillButton` `ObligationScreens.swift:409` | `.none` |
| `RedesignOnboardingContainerView.swift:201` `commit()` (**two hops**, via `ScheduleWriter.write` ← `RedesignStartingScheduleFlowModel.accept()`) | `StartingScheduleScreen.primaryAction` | `TithePillButton` `StartingScheduleScreen.swift:80` | `.none` |

**Every other `TitheHaptics` supplier, re-resolved by the graph and confirmed NOT pill-consumed**
(the consuming control was read out of the consuming struct's body, not inferred):

| supplier | parameter | consuming control |
|---|---|---|
| `RedesignExitChain.swift:32` `gateCross()` | `CommitUnlockScreen.endNowAction` | `TitheQuietLink` `CommitFlowSessionScreens.swift:514` |
| `RedesignFulfillFlow.swift:108` `action()` (`func attest`) | `FulfillScreen.attestAction` | `TitheQuietLink` `ObligationScreens.swift:412` |
| `RedesignSetupFlow.swift:48` `selection()` | `CommitPathsScreen.pickAction` | `TithePathPanel` `CommitFlowSessionScreens.swift:94` |
| `RedesignClarityTab.swift:240` `tap()` (`func toggleMark`) | `RedesignClarityScreen.markHabitAction` | plain `Button` `ClarityScreen.swift:256` |
| `RedesignHabitsFlow.swift:384` `selectPace` | `RedesignHabitsScreen.selectPace` | plain `Button` `HabitsScreens.swift:355` |
| `RedesignHabitsFlow.swift:417` `swapProposal` | `RedesignHabitsScreen.swap` | plain `Button` `HabitsScreens.swift:450` |
| `RedesignHabitsFlow.swift:436` `markHabit` | `RedesignHabitsScreen.markHabit` | `HabitsHabitRow` `HabitsScreens.swift:501`, `:877` |
| `RedesignHabitsFlow.swift:459` `toggleLibrary` | `RedesignHabitsScreen.toggleLibrary` | plain `Button` `HabitsScreens.swift:1128` |
| `RedesignHabitsFlow.swift:612` `toggleRestDay` | `RedesignHabitsScreen.toggleRestDay` | plain `Button` `HabitsScreens.swift:542` |
| `RedesignOnboardingContainerView.swift:226` `success()` | — | `.onAppear`, not a control |
| `TitheHoldButton.swift:209, :241` `consequence()` | — | the hold gesture itself |

§2's audit table is corrected by this section; row 12 of §2 ("`RedesignShieldFlow.swift:31` →
`TitheQuietLink` (`ShieldPhaseScreens.swift:108`), kept, no double") is **withdrawn as wrong**,
and its "exactly three … and exactly those three opt out" sentence now reads **four**.

### The pin is now an invariant, not three literals

`testTheThreePillSitesWithTheirOwnHapticOptOut` → `testTheFourPillSitesWithTheirOwnHapticOptOut`
(four named sites, plus two negative pins: `CommitUnlockScreen.keepAction` and
`ObLapsedScreen.transferAction` must keep the default).

New: `testNoIntegrationHapticReachesAPillWithoutOptingOut`
(`RedesignFixPlanAPinTests.swift:117-286`). **Mechanism, stated in the test's own header so its
reach is not overclaimed:**

1. Every `Screens/Redesign/*.swift` and `Components/Redesign/*.swift` file is split into
   top-level `struct` blocks; inside each, every `TithePillButton(` call (joined across up to 8
   lines) whose `action:` is a bare identifier yields a consumer pair `(struct, param)` together
   with whether that call carries `haptic: .none`.
2. Every `Integration/*.swift` file is searched for constructions of those structs; the argument
   labelled `param` is taken out of the balanced parens up to its next top-level comma, and
   **fires** if it names `TitheHaptics` or is a bare identifier resolving to a `func` in the same
   file whose body names `TitheHaptics`.
3. Every firing pair must be an opted-out pill site — asserted with the offending
   `Struct.param` in the failure message.

**Reach is one hop**, stated rather than hidden: the schedule's `commit()` is two hops away and
the scan cannot see it. So the count assertion is explicit —
`optedOutCount == detected.count + 1`, the `+ 1` being the named two-hop
`StartingScheduleScreen.primaryAction` — and the detected set is pinned exactly
(`ShieldScreen.stayAction`, `ExitConfirmScreen.moveAction`, `FulfillScreen.transferAction`).
A fifth opt-out, a new one-hop supplier, or a removed one all fail. A parser guard
(`consumers.count > 30`, actual 40) stops the pin passing vacuously if the scan ever breaks.

**Mutant (g)** — revert the `.none` at `CommitFlowSessionScreens.swift:399` — **KILLED**, by the
invariant pin naming the site
(`mutant-g.log`: *"RedesignShieldFlow.swift plays a haptic into ShieldScreen.stayAction, which a
TithePillButton consumes — that pill must pass haptic: .none"*) and by the named-four pin.
Reverted by inverse edit; `git status` clean of anything unintended.

## F2 · Minor 2 — the mirror is now load-bearing

`testTheSecondaryMatchesTheShippedPredicateOnEveryStep`
(`RedesignFixPlanAPinTests.swift:380-421`) asserted the redesign's own constants, so both routes
could drift together. Every assertion now reads the shipped
`PermissionsSequence.escapeLabel(for:recordedFailure:)`:

- step 1, `recordedFailure: nil` — both sides `nil` (and the shipped side is asserted `nil`
  independently, so the equality cannot pass by both being empty);
- step 1, recorded — asserted across **all four** `FocusAuthorizationFailure` buckets
  (`.restricted`, `.cancelled`, `.accountOrNetwork`, `.generic`), since the shipped predicate
  does not distinguish them and neither may the redesign;
- steps 2 and 3 — equality against `escapeLabel`, plus an `XCTAssertNotNil` so a both-nil drift
  cannot satisfy it;
- Done — asserted directly, both ways, because `PermissionsSequence.Step` carries no `.done`
  (stated in the test).

## F3 · Verification

- **Tests:** `step4b-green-wide.log` — **367 tests, 0 failures**, `** TEST SUCCEEDED **`, same
  26 classes. The new invariant pin is non-vacuous: its detected-set equality would fail on an
  empty scan, and it passed with exactly the three one-hop sites.
- **Mutants:** (g) added, **KILLED**; (a)–(f) unchanged from round 0.
- **`cmp`, 12 nodes** (the 11 plus `shield`, which this round's file touches), captured
  before/after the `.none` at `:399` on the same simulator with a fresh install each launch
  (`capture-fixplanA-t1.sh before2 / after2`):

```
permissions: byte-identical              fork: byte-identical
permissionsNotifications: byte-identical amountFuture: byte-identical
permissionsHealth: byte-identical        fitGoal: byte-identical
permissionsDone: byte-identical          auditPlatforms: byte-identical
permissionsDenied: byte-identical        auditRatings: byte-identical
                                         habQuizValues: byte-identical
                                         shield: byte-identical
```

The cumulative check also holds: all 11 round-0 `-t1before` shots (pre-Task-1) are still
byte-identical to the final `-t1after2` shots.

## F4 · Carried (untouched this round, as instructed)

1. **`back()` keeps shipped parity — the founder note.** Back from step 2 to step 1 clears the
   recorded failure (`RedesignPermissionsFlowModel.swift:99`), exactly as the shipped
   `goBack -> clearDenials` does (`PermissionsSequenceView.swift:845-851`). The consequence on
   both routes: a member who is denied, takes Not now, then presses Back is **re-trapped on step
   1 until they ask again** — the escape is gone because the failure was cleared. That is
   shipped behaviour, not a redesign defect, so it is not changed here; it is a real product
   question for the founder (is the recorded failure a fact about the device, which should
   survive Back, or about this visit?). Raising it, not fixing it.
2. **No hatch fixture.** `permissionsDenied` still draws the trapped screen; the hatch has no
   reference PNG and is evidenced by the §6 walk. Unchanged.
3. §7's other items (quiet links, `TitheSingleChoiceList`, the unsigned-app environment note)
   stand as written.
