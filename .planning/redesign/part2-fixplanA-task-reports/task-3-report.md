# Fix Plan A · Task 3 report — the session loop's end and its acknowledgement (A10 to A13)

Branch `redesign-2026-09`, from BASE **`551c3a2`** (the tree also carried the controller's docs-only
`45ccb63`, which is this commit's parent); committed as **`c79da52`**. 2026-09-15.
Rulings applied: **A-4** (terminals play the acknowledgment cue), **A-5** (the fallback cover does
not auto-dismiss under the flag), **A-6** (the debug grid is opt-in), plus **R-H** to **R-M** and
the two grep-fact rulings **R-S** / **R-T**, re-verified in §2 before anything was built on them.

Every claim below is *verified-in-code* with a `file:line` against the committed file, or is
labelled **asserted** or **not-yet-checked**.

---

## 1 · What changed, per row

### A10 — the fallback consequence cover holds under the flag (ruling A-5 / R-H)

| file:line | change |
|---|---|
| `Tithe/Views/ConsequenceConfirmationView.swift:23` | `var autoDismisses: Bool = true` — the shipped route's own answer, so every Release mount keeps the 3.5 s / 8 s VoiceOver ceremony unchanged. |
| `Tithe/Views/ConsequenceConfirmationView.swift:104` | `guard autoDismisses else { return }` inside the existing `.task`, **before** `try? await Task.sleep` (`:105`). Guarding after the sleep would have left the same screen with a later clock and a live task. |
| `Tithe/TitheApp.swift:873` | the flag arm of the ONE consequence cover passes `ConsequenceConfirmationView(autoDismisses: false)`. The Release arm (`:880`) is the bare construction, untouched. |

*Verified-in-code.* Every call site of the new parameter, enumerated by grep across `Tithe/`:
`TitheApp.swift:873` is the only pass; the declaration and the guard are the only other mentions.

### A11 — the terminals play the acknowledgment cue (ruling A-4 / R-I)

| file:line | change |
|---|---|
| `Tithe/Screens/Redesign/Integration/RedesignTerminalFlow.swift:68-71` | `static func playArrivalCue()` — `TitheHaptics.tap()` + `AudioService.shared.playConsequenceAcknowledged()`, the shipped `SessionCompleteView.playArrivalCue()`'s `.acknowledgment` arm (`SessionCompleteView.swift:385-387`) reproduced call for call. |
| `…/RedesignTerminalFlow.swift:27` | `.completed` → `SessionCompleteScreen` plays it on appear. |
| `…/RedesignTerminalFlow.swift:31` | `.earlyExit` on Fitness → `carried(.open)` plays it. |
| `…/RedesignTerminalFlow.swift:43` | `.fitnessConsequenceCompleted` → `ConsequenceCompletedScreen` plays it. |
| `…/RedesignTerminalFlow.swift:46` | `.fitnessConsequenceExpired` → `carried(.expired)` plays it. |
| `Tithe/TitheApp.swift:876` | the fallback cover's flag mount adds `.onAppear { TitheHaptics.tap() }` — the **haptic half only**, because `ConsequenceConfirmationView.body`'s own `.onAppear` (`ConsequenceConfirmationView.swift:82`) already plays `playConsequenceAcknowledged()`. Firing the whole cue there would sound system 1033 twice on one appearance. |

The cue is attached **per arm**, not once on the flow: the flow's `body` is a switch and three of its
phases render `EmptyView()`, which a container-level `.onAppear` would also cue. The
`.earlyExit`-non-wellbeing arm (`:36`) keeps `ReceiptView()` with no added cue — it is the shipped
screen, unreachable under the flag by ruling L9, and brings whatever it already plays.

Two properties of the cue that the ruling asks for, both *verified-in-code*:
- **Reduce Motion does not silence it.** A haptic is not motion; nothing wraps it in
  `TitheAnimation.motion(_:reduceMotion:)`, deliberately.
- **The audio setting is respected.** `AudioService.playConsequenceAcknowledged()`
  (`Tithe/Services/AudioService.swift:63-66`) guards on `AudioPreferenceKeys.enabled` at every call
  rather than caching, so a member who turned session sounds off hears nothing and still feels the
  haptic.

### A12 — the debug thirds grid is opt-in (ruling A-6 / R-K)

| file:line | change |
|---|---|
| `Tithe/Design/TitheDesignSystem.swift:2166-2176` | `showThirds()` now reads `ProcessInfo.processInfo.arguments.contains("-titheShowThirds")` inside its existing `#if DEBUG`, with the bare `#else self #endif` intact. |

`ThirdsOverlay` itself (`:2133-2150`) is unchanged, and **all eight call sites stay** (ruling R-K):
`CommitUnlockView.swift:71`, `CommitReviewView.swift:52`, `SessionSetupView.swift:236`,
`SessionCompleteView.swift:74`, `CommitPathsView.swift:69`, `ActiveSessionView.swift:130`,
`EarlyExitDecisionView.swift:49`, `ExitConfirmView.swift:43`. *Verified-in-code* (grep + pin).

### A13 — "Unlock options" during `.fitnessConsequenceActive` (ruling R-J)

| file:line | change |
|---|---|
| `Tithe/Screens/Redesign/Integration/RedesignShieldFlow.swift:51-56` | `static func hidesUnlockOptions(phase:)` — true for `.fitnessConsequenceActive` alone, exhaustive over the twelve cases so a new phase is ruled on here rather than defaulted. |
| `…/RedesignShieldFlow.swift:23` | the call site: `ActiveSessionView(showsSecondary: !Self.hidesUnlockOptions(phase: sessionService.phase))`. |
| `Tithe/Screens/ActiveSessionView.swift:58` | `var showsSecondary: Bool = true`. |
| `Tithe/Screens/ActiveSessionView.swift:254-266` | the secondary `Button` is gated by `if showsSecondary`. The primary ("Stay focused") is never gated. |

**Hidden, not disabled** — a disabled control still asserts an escape exists, and no register string
names why it would be closed (global constraint 4: no new member-facing string this round).

---

## 2 · R-S and R-T, re-verified against the tree at BASE `551c3a2`

| ruling's fact | re-verification | verdict |
|---|---|---|
| R-S: no `ConsequenceConfirmationView(` call site sits under `Integration/` | `grep -rn "ConsequenceConfirmationView(" Tithe/ TitheTests/` returned exactly two hits, `TitheApp.swift:865` and `:871` | **CONFIRMED** |
| R-S: the shipped cover is mounted by the shipped terminal cover path, reached when `consequenceConfirm` returns nil at `RedesignExitChain.swift:99-104` | `RedesignExitChain.consequenceNodeApplies` at `:99-104` returns true only for `(.future, .owed)` and `(.cause, .completed)`; `consequenceConfirm` at `:108` returns nil otherwise; `TitheApp.swift:861-869` is the `if let node … else` that falls through to the shipped view | **CONFIRMED** |
| R-T: the shipped cover's two mounts are `TitheApp.swift:865` and `:871` | confirmed, and they ARE the two arms of one existing site: `#if REDESIGN_ENABLED` at `:858`, `#else` at `:870`, `#endif` at `:875`. R-T's **first branch** applies: `autoDismisses: false` on the flag arm only, TitheApp's flag-site count stays **8** (`RedesignTabsFlowPinTests.test_titheAppFlagSiteCountNamesTheThreeTabRoots`, green post-change) | **CONFIRMED** |
| R-S: `ShieldCopyTests.swift` does not exist; `ShieldBrandingTests.swift` does | `ls TitheTests/ \| grep -i shield` → `ShieldBrandingTests.swift` only | **CONFIRMED** (Task 4's to create) |
| R-S: "Unlock options" is a `TitheQuietLink` at `CommitFlowSessionScreens.swift:401` (`Copy.secondaryCTA` `:418`), **"so R-J hides that link"** | the two line cites are **CONFIRMED** at BASE. The conclusion drawn from them is **CORRECTED** — see §3. | **half corrected** |
| R-S: `RedesignShieldFlow.swift:41` already names `.fitnessConsequenceActive` | **CONFIRMED**, and what it says there is `case .fitnessConsequenceActive: return true` inside `keepsShippedView(phase:)` — i.e. that phase KEEPS THE SHIPPED VIEW | **CONFIRMED, and load-bearing** |

---

## 3 · The one correction to a ruling's location (A13)

R-J directed the hide at `SessionActiveScreen` "or its equivalent", and R-S located it at the
redesign `ShieldScreen`'s quiet link (`CommitFlowSessionScreens.swift:401`). **The redesign
`ShieldScreen` is never drawn in `.fitnessConsequenceActive`**: `RedesignShieldFlow.body`'s first
branch (`RedesignShieldFlow.swift:22`) hands that phase to the shipped `ActiveSessionView`, because
`keepsShippedView(phase:)` returns true for it and only for it (FD-36, "the earn-back lock has no
redesign draw"). A `showsSecondary` on `ShieldScreen` would therefore have been a parameter no
phase can reach — a dead pin, which R-3-F3 forbids.

The finding itself names the right screen: S3 F4
(`.planning/research/2026-09-15-loved-products/ecosystem-pass-1/S3-session.md:84-95`) cites
`SessionService.swift:762-765` + **`ActiveSessionView.swift:242-252`** and traces the reachability
through exactly this route. So the parameter went on `ActiveSessionView`, default `true`, and
`RedesignShieldFlow` — "the flow", per R-J's pin wording — passes `false` for that phase. The
redesign `ShieldScreen` is untouched, which is also why `sessionActive` and `shield` are byte-identical
in §4 rather than identical-by-default.

---

## 4 · Byte-identity (`cmp`) — 7 / 7 nodes identical

Captured through the fixture route (`-titheScreen <node>`), fresh install per launch, same
simulator, same status-bar override, **before any edit** (at BASE `551c3a2`) and after:
`scratchpad/lane-tools/capture-fixplanA-t3.sh {base,after}`, shots in
`$DROP/build/shots/<node>-t3{base,after}.png`. R-M's node set in full.

```
exitConfirm:     byte-identical      commitUnlock:    byte-identical
sessionComplete: byte-identical      exitPending:     byte-identical
conseqConfirm:   byte-identical      shield:          byte-identical
sessionActive:   byte-identical
```

Nothing in this task touches a redesign screen body: the four changed screens/views are the shipped
`ConsequenceConfirmationView` (no visual change — a parameter and a guard), the shipped
`ActiveSessionView` (a gate whose default is the shipped answer), the shipped `showThirds()` (which
*removes* an overlay the fixture route never asked for and which no fixture node draws), and two
Integration flows, which the fixture route does not run. Zero pixels moved.

---

## 5 · The walk and the captures

### 5.1 · A12, the picture the ruling asks for (R-K)

Route: the **seeded** setup flow — `SIMCTL_CHILD_TITHE_SESSION_PHASE=setup`, `-titheSeedSession
sessionSetup` — which under the flag renders the SHIPPED terms builder inside `RedesignSetupFlow`
(`RedesignSetupFlow.swift:39`), the screen `showThirds()` was defacing.

- **`sessionSetup-t3base-seeded.png` (BASE).** "Set the terms" — `FUTURE ⌄` / "Savings account",
  the `$25` hero, the slider, then `TIME TO RECLAIM` (Date/Starts/Ends/Length) and `SHIELDED`
  (Select apps, Shield during calendar events) and the "Start reclaiming" pill. Across it, **two
  1px `Color.red.opacity(0.7)` rules**: one immediately under the `$10 / $200` slider bounds, one
  immediately under the `Length 2h ›` row. Walk finding W7, reproduced.
- **`sessionSetup-t3after-plain.png` (after).** The identical screen with **no red rules**. (The
  only other difference is the `Ends` value, `10:37 PM` → `10:45 PM`: that row is "now + 2h" and the
  wall clock moved between captures.)
- **`sessionSetup-t3after-thirds.png` (after, `-titheShowThirds`).** The two red rules are back, in
  the same two places. The tool is preserved, not deleted (ruling R-K).

### 5.2 · A10, the walk — what could and could not be shown

**No seed reaches the fallback cover at all, let alone a Philanthropy `.owed` one.** R-M's escape
hatch applies, and the reason is sharper than R-M anticipated, so it is set out here in full
(*verified-in-code*):

1. The only route that forces the consequence cover without a real consequence is
   `TitheApp.seededConsequenceConfirm` (`TitheApp.swift:397-403`) →
   `SessionSeed.forcesConsequenceConfirm` (`SessionSeed.swift:30-32`), i.e. `-titheSeedSession
   conseqConfirm`.
2. That seed sets `selectedMethod = .cause` (`SessionSeed.swift:86`) and leaves
   `ConsequenceService.consequencePhase` untouched, so `TitheApp.confirmedOutcome`
   (`TitheApp.swift:392-395`) falls back to `.completed`. `(.cause, .completed)` is precisely one of
   the two pairs `consequenceNodeApplies` CLAIMS — so the seed reaches the redesign node, never the
   fallback.
3. `ConsequenceService.swift` carries no DEBUG seam at all (grep for `DEBUG|ProcessInfo|environment[`
   returns nothing), and it is one of the nine money-path files, so no seed may be added there.
   `TITHE_OBLIGATION_STATE` seeds `ConsequenceStore` RECORDS, not the service's phase, so it does not
   present this cover.

**What was walked instead, as a reverted diagnostic** (one line, `SessionSeed.method(for:)`'s
`conseqConfirm` case `.cause` → `.wellbeing`, so `consequenceNodeApplies` refuses and the FALLBACK
mounts; built, captured, reverted; `git status --porcelain` clean afterwards, logs
`walk-build-d1.log` / `walk-build-d2.log`):

- **`t3walk-fallback-5s.png` / `t3walk-fallback-15s.png`.** The flag route does mount the shipped
  cover when the node refuses: espresso ground, the cream check disc, **"Done"**, and the outlined
  **Continue** pill at the bottom. Identical at 5 s and at 15 s — i.e. more than four times the 3.5 s
  timer.
- **`t3walk-fallback-noguard-6s.png`.** The same seed with the `guard autoDismisses` line deleted
  (the mutant-(a) shape), rebuilt: **the cover is still there at 6 s.**

That last capture is the honest result, and it means **the seeded route cannot demonstrate A10
behaviourally in either direction.** Two reasons, both *verified-in-code*:

- the cover's `isPresented` binding is `isConsequenceConfirmed || seededConsequenceConfirm`
  (`TitheApp.swift:855`), and `seededConsequenceConfirm` is permanently true under the seed, so the
  cover cannot be dismissed by anything;
- `ConsequenceConfirmationView.acknowledge` (`:192`) opens at `:198` with `guard case .confirmed =
  consequenceService.consequencePhase else { return }`, and under the seed that phase is `.idle`, so
  both the timer's `dismiss()` and a real Continue tap early-return.

A Continue tap was in fact driven at the pill's centre (201, 771 pt) and, as the second bullet
predicts, changed nothing (`t3walk-fallback-after-continue.png`). **Nothing was learnt from it about
the shipped Continue**, which is untouched by this task: `dismiss()` (`:186-188`) and
`acknowledge(...)` (`:192-201`) are byte-unchanged and pinned by
`RedesignSessionLoopFlowPinTests.test_theExtractedShippedBodiesAreUnchanged` (green).

So **A10 rests on the pins**, per R-M's own instruction: `test_theFallbackCoverCanBeToldNotToAutoDismiss`
(the guard precedes the sleep) and `test_theFlagRouteMountsTheCoverWithoutTheTimer` (the flag arm
passes false, the Release arm passes nothing), each with its named mutant in §7. Verifying it on the
member's real path needs a live `(method, outcome)` the seeds cannot manufacture without editing a
money-path file — flagged in §8.

### 5.3 · A11 and A13 — not capturable, and why

- **A11's cue is a haptic and a system sound.** Neither appears in a framebuffer screenshot; the
  simulator has no haptics. The four arms and the shipped-parity shape are pinned instead, with a
  per-arm mutant each (c1 to c4).
- **A13's phase needs a REPEAT fitness break.** Reaching `.fitnessConsequenceActive` on the live
  route means a stored `FitnessDebt` with `weeklyBreakCount > 0` *and* a running session that then
  exits and takes the earn-back choice through `FitnessExitDecisionView` — `FitnessExitDecisionView`
  is one of the nine money-path files and no seed drives it. The behaviour is pinned as a pure
  predicate over all twelve phases plus a call-site pin at both ends of the hop (R-3-F3), with
  mutants f1, f2, g and h.

---

## 6 · Tests

All numbers from `xcrun xcresulttool get test-results summary`, device `tithe-p3-sim`
(iPhone 16 Pro, iOS 26.5), DerivedData `tithe-redesign-p3`.

**Red step (Step 2).** Two stages, both recorded:
- `step2-red.log` — 3 compile errors, `RedesignShieldFlow` has no member `hidesUnlockOptions`. An
  honest red for a symbol that does not exist, but a *tooling* red, so it is not left as the
  evidence.
- `step2-red2.log` — with only the predicate added so the target links: **29 executed, 10 failures**
  across 6 of the 7 new pins. `test_theRedesignCueIsTheShippedAcknowledgmentCue` passed at red, as
  it must: it pins the SHIPPED `.acknowledgment` arm, which was already correct — it is a parity
  tripwire, not a new requirement, and mutant (i) proves it can still die.

**Green (Step 4), focused set** — `focused.xcresult`,
`RedesignFixPlanAPinTests`, `HomeCopyPinTests`, `ObligationScreensPinTests`, `OtherTabsPinTests`,
`WorthyHabitsPinTests`, `MoneyPathDigestPinTests`, `RedesignFlagPinTests`, `RedesignTabsFlowPinTests`
(the TitheApp flag-site count pin), plus the classes covering the touched files:
`RedesignSessionLoopFlowPinTests`, `NodePairIdentityPinTests`, `CoreLoopDesignTokenTests`.

```
result Passed   passed 147   failed 0   skipped 0   expectedFailures 0
```

Of note inside that number: `MoneyPathDigestPinTests` green (the nine money-path files untouched —
this task edited none of them, and `SessionService.swift` / `SessionPhase.swift` /
`ShieldEnforcementService.swift` are likewise unedited); `RedesignFlagPinTests` green (every
`#if REDESIGN_ENABLED` still carries a bare `#else`, and none appears in a Release block);
`RedesignTabsFlowPinTests` green at **8** TitheApp flag sites — no count pin moved, because R-T's
first branch held and no new site was created.

**Full iOS suite** — lane sim erased first (`xcrun simctl erase` → boot → run), `full.xcresult`:

```
result Passed   passed 2370   failed 0   skipped 4   expectedFailures 0
```

Arithmetic: 2370 = **2362** + the 8 pins this task adds (`RedesignFixPlanAPinTests` goes 21 → 29,
confirmed in both the red and green logs). The 2362 is *asserted-by-others* — it is the number
`.superpowers/sdd/2026-09-15-redesign-fix-plan-a/progress.md` records for Task 2 fix round 1, which
is the last round that ran a full suite; rounds 2 and 3 ran focused sets only. The 4 skips are
unchanged in count; *not-yet-checked* that they are the same 4 by name.

Run in full, per the brief, because this task changes `ConsequenceConfirmationView`'s signature and
a debug modifier (`showThirds()`) other pins grep for.

## 7 · Mutants — 13 applied, 13 killed

`scratchpad/lane-tools/fixplanA-task3-mutants.sh`, logs at `…/task-3-logs/mutant-<letter>.log`.
Each mutant is an EXACT string substitution reverted by its inverse (no `git checkout --`, no
stash, no reset); **one mutant touches one file**; the tree was confirmed clean after the run and
is the seven task files only. **R-3-F1's strict definition applies:** a kill is the NAMED pin
failing by assertion, and `compile_errors=0` / `BUILD FAILED=0` was verified in every one of the
thirteen logs, so no row is a tooling result.

| # | file | what it breaks | killed by (named assertion) |
|---|---|---|---|
| a | `ConsequenceConfirmationView.swift` | the `guard autoDismisses` line deleted — the flag route's last screen auto-dismisses again | `test_theFallbackCoverCanBeToldNotToAutoDismiss` · "the .task reads the flag before it sleeps" |
| b | `TitheApp.swift` | the flag arm stops passing `autoDismisses: false` | `test_theFlagRouteMountsTheCoverWithoutTheTimer` · "the flag route's fallback cover holds until Continue (row A10)" |
| c1 | `RedesignTerminalFlow.swift` | the `.completed` arm loses its cue | `test_everyRedesignTerminalPlaysTheAcknowledgmentCue` · "…`.completed` arm must play the arrival cue" **+ the 4-site count** |
| c2 | `RedesignTerminalFlow.swift` | the carried (`.earlyExit` Fitness) arm loses its cue | same pin · "…`.earlyExit` (the carried terminal) arm…" + the count |
| c3 | `RedesignTerminalFlow.swift` | `.fitnessConsequenceCompleted` loses its cue | same pin · "…`.fitnessConsequenceCompleted` arm…" + the count |
| c4 | `RedesignTerminalFlow.swift` | `.fitnessConsequenceExpired` loses its cue | same pin · "…`.fitnessConsequenceExpired` arm…" + the count |
| d | `TitheApp.swift` | the fallback cover's mount loses the haptic half of the cue | `test_theFallbackCoverMountAddsTheHapticHalfOfTheCue` |
| e | `TitheDesignSystem.swift` | `showThirds()` back to unconditional — the two red rules on every DEBUG build | `test_theThirdsGridIsOptIn` |
| f1 | `RedesignShieldFlow.swift` | the flow passes `showsSecondary: true`, ignoring the phase | `test_theActiveScreenHidesUnlockOptionsDuringAFitnessConsequence` · the call-site half |
| f2 | `RedesignShieldFlow.swift` | the predicate itself answers false for `.fitnessConsequenceActive` | same pin · the behavioural half |
| g | `ActiveSessionView.swift` | `if showsSecondary` → `if true`: the gate compiles, takes the Bool, ignores it | `test_theActiveScreenHonoursTheFlagAndDefaultsToShowing` |
| h | `ActiveSessionView.swift` | the default flips to `false` — the SHIPPED route loses the control | same pin · the Release-default half |
| i | `SessionCompleteView.swift` | the SHIPPED `.acknowledgment` arm drifts (`tap()` → `action()`) | `test_theRedesignCueIsTheShippedAcknowledgmentCue` — the parity tripwire does its job |

Four separate arm mutants (c1 to c4) rather than R-I's one, because "pin per arm" is only a true
claim if each arm can die alone. Each does, naming its own arm.

## 8 · Concerns

1. **The redesign `conseqConfirm` node is now the only consequence terminal that arrives silent.**
   R-I enumerates the four arms `RedesignTerminalFlow` renders plus the fallback cover's mount.
   `RedesignExitChain.consequenceConfirm` (`RedesignExitChain.swift:106-117`) builds a FIFTH
   consequence terminal — `ConsequenceConfirmScreen`, the screen the fallback replaces — and it is
   not in the enumeration, so it was left alone. The result is an asymmetry inside one cover: the
   node is silent, its own fallback plays the cue. One line
   (`.onAppear(perform: RedesignTerminalFlow.playArrivalCue)` at `TitheApp.swift:863`) closes it.
   **Needs a ruling** — it is a cue, i.e. member-perceptible, so it is not mine to add outside the
   enumeration.

2. **A10 is proven by pins only, and no walk can currently do better.** §5.2 sets out why: the one
   seed that forces the cover reaches the redesign node rather than the fallback, and even a
   diagnostic that forces the fallback cannot show the timer either way, because the seeded binding
   is pinned true and `acknowledge` early-returns on a non-`.confirmed` phase. The first member to
   take a Philanthropy early exit that lands `.owed` is the first real exercise of this path. If the
   controller wants it walked before launch, the cheapest honest route is a DEBUG-only seam that
   publishes a `.confirmed(outcome:)` for capture — and `ConsequenceService.swift` is one of the
   nine money-path files, so that is a founder decision, not an implementer's.

3. **`test_theFallbackCoverMountAddsTheHapticHalfOfTheCue` asserts the shipped cover contains no
   `TitheHaptics.` at all.** That is deliberate — it is what makes "the mount supplies the haptic
   half" true rather than decorative — but it means a future, legitimate reason to give the SHIPPED
   cover a haptic will fail this pin. The pin's own comment says why, so the failure is a question,
   not a trap; naming it here so the next reader does not delete the assertion to get green.

4. **R-J's location was corrected, not followed literally** (§3). If the controller intended the
   redesign `ShieldScreen` to start drawing in `.fitnessConsequenceActive` — i.e. to reverse FD-36
   for that phase — then A13 as built is the wrong fix and the right one is a change to
   `RedesignShieldFlow.keepsShippedView`, which is a much larger member-visible change than this row
   describes. Read as written (S3 F4's own cites), the built fix is the one the finding asks for.

5. **The `-titheShowThirds` argument is undocumented outside its own doc comment.** Nothing in
   `_claude_code/` or `scratchpad/lane-tools/` mentions it yet, so the next person wanting the grid
   has to find `TitheDesignSystem.showThirds()`. *Not-yet-checked:* whether a lane doc should carry
   it; left for Task 5's close-out rather than edited here.

---

# Fix round 1 (2026-09-15) — commit `0a33479`, on `c79da52`

Scope: ruling **R-3-4**'s two items — **R-3-2** (the redesign `conseqConfirm` node plays the arrival
cue) and review **Minor 1** (the `.earlyExit` arm's `ReceiptView` claim). Rulings R-3-1 and R-3-3
were accepted as built / staged and needed no code.

## F1 · R-3-2 — the fifth consequence terminal

This is concern 1 of round 0, now ruled. R-I's "four arms" meant every terminal the flag route
renders, not four literals, so the node `RedesignExitChain.consequenceConfirm` builds gets the same
cue its own fallback plays two lines below it.

| file:line | change |
|---|---|
| `Tithe/TitheApp.swift:873` | `.onAppear(perform: RedesignTerminalFlow.playArrivalCue)` on the `if let node` arm of the consequence cover, inside the EXISTING `#if REDESIGN_ENABLED` (no new flag site — TitheApp stays at 8, `RedesignTabsFlowPinTests` green). |

*Verified-in-code.* Attached at the MOUNT rather than inside `RedesignExitChain.consequenceConfirm`
so the appearance is owned where the cover presents it, matching the fallback arm below (`:885`).
Once per appearance: `.onAppear` fires per presentation, and the pin asserts the site count is
exactly 1 so it cannot also be pasted onto the fallback arm (which needs only the haptic half).

**Pin.** `test_theRedesignConsequenceNodePlaysTheArrivalCue` — a call-site assertion per R-3-F3: it
slices the `if let node = RedesignExitChain.consequenceConfirm(` … `} else {` arm and asserts the
`.onAppear` inside it, not the symbol's presence in the file; plus the one-site count; plus that the
`#else` arm never names `playArrivalCue`.

## F2 · Minor 1 — the `.earlyExit` arm's comment

*Verified-in-code:* `ReceiptView.body`'s only `.onAppear` is `Tithe/Views/ReceiptView.swift:159-168`,
a row-stagger animation; the file contains no `TitheHaptics` and no `AudioService`. So round 0's
"brings whatever it already plays" was false — the arm owes no cue because it is **unreachable**,
`RedesignTerminalFlow.autoReturnsToIdle` answering true for a non-wellbeing `.earlyExit` and
`presentsCover` therefore false (ruling L9).

| file:line | change |
|---|---|
| `Tithe/Screens/Redesign/Integration/RedesignTerminalFlow.swift:33-43` | the comment, rewritten with a dated CORRECTED note citing the symbols (`autoReturnsToIdle`, `presentsCover`, `ReceiptView.body`) per R-3-F2. |
| `TitheTests/RedesignFixPlanAPinTests.swift:1060-1062` | the four-site count pin's message, same correction. |

Note the path: the ruling cited `ReceiptView.swift:159-168`; the file is at **`Tithe/Views/`**, not
`Tithe/Screens/`. Line range confirmed.

## F3 · Verification

**Byte-identity.** `conseqConfirm` re-captured through the fixture route
(`capture-fixplanA-t3.sh fix1`, `NODES=conseqConfirm`) and `cmp`'d against its round-0 BASE capture:

```
conseqConfirm: byte-identical vs BASE
```

As expected — an `.onAppear` cue draws nothing. (The fixture route renders
`DebugScreenRouter`'s `ConsequenceConfirmScreen` directly, so the cover mount is not on that path;
the pin is what proves the mount, and the `cmp` proves the node's pixels did not move.)

**Focused set** (same eleven classes as round 0), `focused-fix1.xcresult`:

```
result Passed   passed 148   failed 0   skipped 0
```

147 → 148: the one pin this round adds.

> **Tooling note, recorded rather than hidden.** The first attempt (`focused-fix1.log`) ended
> `TEST FAILED` with *"Tithe (13325) encountered an error (The test runner hung before establishing
> connection)"* — zero compile errors, zero assertion failures, i.e. a simulator flake, not a test
> result (R-3-F1's own distinction). The lane sim was shut down and rebooted and the run repeated
> clean (`focused-fix1b.log`). Both logs are kept.

**No full suite**, per the coordinator's scope: no literal another pin greps for moved. The two
edited literals are new (`.onAppear(perform: RedesignTerminalFlow.playArrivalCue)`) or comment text.

**Mutant.**

| # | file | what it breaks | killed by |
|---|---|---|---|
| j | `TitheApp.swift` | the node arm's `.onAppear` deleted — the redesign `conseqConfirm` node goes silent again while its own fallback keeps the cue | `test_theRedesignConsequenceNodePlaysTheArrivalCue`, 2 assertions (the call-site one and the one-site count); `compile_errors=0`, `BUILD FAILED=0` |

> **Recorded defect in the mutant runner, and its fix.** (j)'s first run KILLED correctly but its
> inverse substitution then failed — `EXPECTED EXACTLY ONE MATCH, found 2` — because the anchor
> `node.interactiveDismissDisabled()` + `} else {` also matches TitheApp's **fitnessExit** cover
> (`RedesignExitChain.fitnessExit`'s mount, `TitheApp.swift:794-795`), which has the identical
> two-line shape. The tree was left mutated. It was restored by hand with a unique anchor, the
> script's revert was given that same unique anchor (the comment line above the call), and **(j) was
> re-run from the restored tree** — killed again, and the tree check then showed only the three
> task files. The table row above is the re-run. R-3-F1 says a kill needs a clean tree between
> mutants; this one earned that only on the second pass, and the first pass is reported as such.

## F4 · Concerns after fix round 1

1. **Concerns 2 to 5 of round 0 stand as written** — R-3-3 accepted concern 2 as pin-proven, and
   concerns 3 (the `XCTAssertFalse(confirm.contains("TitheHaptics."))` tripwire) and 5 (the
   `-titheShowThirds` argument is undocumented outside its own doc comment) are unchanged. Concern 4
   is closed by R-3-1.
2. **New, small: the mutant runner's substitutions are not checked for uniqueness against
   *sibling* code.** (j) found this the expensive way. `fixplanA-task3-mutants.sh`'s `sub` already
   refuses a multi-match, which is what caught it — but it refuses at REVERT time, leaving the tree
   dirty. A runner that dry-ran both directions before applying the forward edit would have failed
   before mutating anything. Worth folding into Task 5's house-runner work alongside R-AG.
3. **`conseqConfirm`'s fixture node does not exercise the mount**, so the `cmp` above is a proof
   that nothing moved, not a proof that the cue fires. The cue's firing is pinned, and like A11's
   four arms it is not capturable (a haptic and a system sound leave no pixels).
