# Core Loop Rebuild — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development
> (recommended) or superpowers:executing-plans to implement this plan task-by-task.
> Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Rebuild the session loop — set terms → paths → commit → shield → three-gate exit
chain → completion — pixel-faithful to the Aug 28 prototype, dark-first, plus the OS shield
approximation, for the Oct 1 submission build.

**Architecture:** Extend `TitheDesignSystem` in place (dark tokens, Helvetica Neue scale,
thirds-as-fractions); insert `.earlyExitUnlock` into `SessionPhase` with exhaustive switches;
consolidate the exit chain into ONE phase-switching `fullScreenCover` on TitheApp; present
sessionSetup/commitPaths/commitReview as one three-step flow from HomeView's existing setup
cover; all photography through six new `ImagerySlot` cases.

**Tech Stack:** SwiftUI, XCTest, ManagedSettingsUI (shield extension), ActivityKit (existing
Live Activity), TimelineView.

**Spec:** `.planning/specs/2026-08-29-core-loop-rebuild-design.md` (founder-approved,
commit `4ed9699`). The spec is the binding authority — §4 copy/geometry is verbatim-locked,
§2 founder rulings CL-1..10 and §3 controller rulings resolve all conflicts, §8 refusals
are absolute. Executors read the spec alongside every task. The prototype bundle
(`scratchpad/design-drop-2026-08-28/design_handoff_tithe_app/`) is the visual reference:
match nodes in `Tithe Commit Flow.dc.html` (CF) and `SetTermsADark.dc.html` (STD).

## Global Constraints

- Vocabulary law: member-facing strings never contain failure/fail/winning/losing/
  punishment/fine(s)/streak(s)/discipline/guilt/owed/window (case-insensitive); "window"
  is fully retired member-facing this slice (spec §5 vocabulary completion).
- Dark tokens exact: ground `#1A1211`, tile `#241A18`, ink `#F5F1EA` (opacities
  1.0/0.80/0.70/0.62), hairline ink@0.15, blue `#A8C8E6` (on-blue ink `#1E1515`),
  gold `#E3C87E`, slate `#1F2A31`. ONE sanctioned shadow: `Elevation.floatingControl`.
- Type: Helvetica Neue only (CL-2). Scale: display 68 tabular / title 32–34 /
  statement 38 / body 17 / caption / eyebrow 11 medium, 0.18em tracked caps.
- Thirds y=291/583 on the 402×874 reference expressed as safe-area FRACTIONS
  (291/874 = 0.3330, 583/874 = 0.6670), never hardcoded pixels (§8).
- Numbers: slider $10–$200 exp 2.2 (CL-9) · slide-commit threshold 72% · hold-to-confirm
  900ms (§3) · dial 60 ticks at 6°, elapsed 0.66 / remaining 0.16 · rouge fill
  `rgba(211,41,41,0.5)` appears ONLY on HoldToConfirm.
- `.earlyExitUnlock.isActive == true`; Live Activity ends only on shields-down (§3);
  witness engine untouched (§8); no dollar figure anywhere on commitUnlock (§8).
- TDD: RED for the right reason before implementation; named mutants killed and reverted;
  floors by execution — `MIN_IOS_TESTS` (currently 1147) bumped as a `chore(gate)` commit
  at slice end. pbxproj: full 4-entry pattern per new file. Never `git checkout --` /
  `reset --hard` / `clean`.
- Test command: `xcodebuild test -project Tithe.xcodeproj -scheme Tithe -destination
  'platform=iOS Simulator,name=iPhone 17' -only-testing:TitheTests/<Class> -quiet`.
- FOUNDER GATE: every screen walked on-simulator with `showThirds`, screenshots delivered
  against matching prototype nodes BEFORE merge (spec §7). No merge without founder word.

## File Structure

- Modify: `Tithe/Models/SessionPhase.swift` (new case + exhaustive switches),
  `Tithe/Models/ImagerySlot.swift` (+6 slots), `Tithe/Design/TitheDesignSystem.swift`
  (tokens/type/thirds), `Tithe/Components/AppControls.swift` (SlideToCommit port),
  `Tithe/Screens/SessionSetupView.swift`, `Tithe/Screens/ActiveSessionView.swift`,
  `Tithe/Screens/SessionCompleteView.swift`, `Tithe/Views/EarlyExitDecisionView.swift`,
  `Tithe/Views/ExitConfirmView.swift`, `Tithe/Screens/Home/HomeView.swift` (setup cover →
  three-step flow), `Tithe/TitheApp.swift` (exit-chain cover consolidation),
  `Tithe/Services/SessionService.swift` (+ Live Activity seam), the Screen Time permission
  copy site, ShieldConfigExtension sources, `Tithe/Utilities/CopyBank.swift`.
- Create: `Tithe/Components/CoreLoopControls.swift` (HoldToConfirm, CountdownDial,
  FactCell, ProtoPill, SwipeDeck), `Tithe/Screens/CommitPathsView.swift`,
  `Tithe/Screens/CommitReviewView.swift`, `Tithe/Screens/CommitUnlockView.swift`,
  `Tithe/Screens/SetupFlowView.swift` (three-step container).
- Test: `TitheTests/CoreLoopPhaseTests.swift`, `TitheTests/CoreLoopControlsTests.swift`,
  `TitheTests/CoreLoopCopyTests.swift`, `TitheTests/CoreLoopDesignTokenTests.swift`,
  plus retargeted existing SessionSetup/ActiveSession/ExitConfirm test pins.

## What already exists (reuse, never rebuild)

| Existing | Where | Reuse |
|---|---|---|
| `SlideToAct` w/ VoiceOver custom-action + velocity | Components/AppControls.swift:660 | Port → SlideToCommit |
| Cover hosts: setup/active/terminal | HomeView.swift:568-571 | setup cover becomes SetupFlowView host |
| Exit covers | TitheApp.swift (~:529-560) | Consolidate to ONE phase-switching cover |
| Phase reconcile + DEBUG seeds (`TITHE_SESSION_PHASE`) | SessionService.swift | Extend with `earlyExitUnlock` |
| ImagerySlot truth-order machinery + order pin | Models/ImagerySlot.swift | +6 cases, defaults |
| ConsequenceService `.owed` recording path | (witness engine) | Called untouched from exitConfirm |
| TitheAnimation.motion / TitheHaptics | Design system | Extend with 4 named events |
| Banned-vocab test pattern | CommitmentCopyTests / LinkFailureCopyTests | Copy for all §4 strings |

## NOT in scope (considered, deferred)

- Onboarding redesign (own pre-Oct-1 slice) · Home hero restyle beyond the CTA (R5 upheld)
- SwipeDeck consumers (component ships now, unused until future slices)
- Imagery FINALS (pipeline candidates + founder selection tracked as dashboard gate,
  ~Sept 12–18; dev defaults ship in this slice)
- Neue Haas Display license swap (file swap later, CL-2)
- Witness/obligation surfaces (Slices 4–5, shipped)

---

### Task 1: SessionPhase gains `.earlyExitUnlock` (exhaustive switches)

**Files:** Modify `Tithe/Models/SessionPhase.swift`, `Tithe/Services/SessionService.swift`
(transitions + DEBUG seed); Test: create `TitheTests/CoreLoopPhaseTests.swift` (pbxproj 4-entry).
**Interfaces:** Produces `SessionPhase.earlyExitUnlock` (isActive==true, isTerminal==false,
isRunningFocusSession==false); SessionService transitions: `.active → .earlyExitUnlock`
(requestUnlockOptions()), `.earlyExitUnlock → .active` (keepReclaiming()),
`.earlyExitUnlock → .earlyExitPending` (endNow()); `TITHE_SESSION_PHASE=earlyExitUnlock`
seeds the phase in DEBUG.

- [ ] **Step 1 — failing tests.** Table test over ALL phases asserting the
      (isActive, isTerminal, isRunningFocusSession) triple, including the new case
      `(.earlyExitUnlock, true, false, false)`; transition tests for the three new edges;
      kill-during-unlock: seed `.earlyExitUnlock`, run the reconcile path, assert phase
      resumes `.active` (existing reconcile behavior — §3); fitness routing and gate
      refusals unchanged (re-assert the existing pins still describe reality).

```swift
func testEarlyExitUnlockClassification() {
    let p = SessionPhase.earlyExitUnlock
    XCTAssertTrue(p.isActive, "shields are up during the unlock look (§3)")
    XCTAssertFalse(p.isTerminal)
    XCTAssertFalse(p.isRunningFocusSession)
}
func testUnlockChainEdges() { /* .active→unlock→(.active | .earlyExitPending) via service API */ }
```

- [ ] **Step 2 — RED** (case doesn't exist: compile failure is the right reason).
- [ ] **Step 3 — implement.** Insert the case between `.active` and `.earlyExitPending`
      with a doc comment; rewrite `isActive`/`isTerminal`/`isRunningFocusSession` as
      exhaustive switches (NO `default:` — spec §5); add the three service transitions
      and the DEBUG seed value. Sweep every `switch` over SessionPhase in the codebase
      (`grep -rn "case .earlyExitPending" Tithe/`) — the compiler will surface
      non-exhaustive sites; classify each deliberately (most treat unlock like `.active`).
- [ ] **Step 4 — GREEN** (CoreLoopPhaseTests + existing session-phase test classes).
- [ ] **Step 5 — mutant:** `.earlyExitUnlock.isActive` → false: classification test dies
      (this is the shields-drop-during-unlock hazard). Revert.
- [ ] **Step 6 — commit** `feat(core-loop): SessionPhase.earlyExitUnlock + exhaustive switches`.

### Task 2: Design-system extension (tokens, type, thirds, haptics)

**Files:** Modify `Tithe/Design/TitheDesignSystem.swift`; Test: create
`TitheTests/CoreLoopDesignTokenTests.swift` (pbxproj 4-entry).
**Interfaces:** Produces `TitheDark` token namespace (ground/tile/ink/hairline/blue/
inkOnBlue/gold/slate as exact hex above; ink opacity ladder 1.0/0.80/0.70/0.62),
`TitheType` scale (display68 tabular / title32 / title34 / statement38 / body17 /
caption / eyebrow11 — Helvetica Neue, eyebrow tracked 0.18em caps), `Thirds.upper = 291.0/874.0`,
`Thirds.lower = 583.0/874.0` + `.showThirds()` DEBUG-only overlay modifier, and four
`TitheHaptics` events: `.commit`, `.gateCross`, `.holdComplete`, `.moneyConfirm`.

- [ ] **Step 1 — failing tests.** Hex pins for every token (compare resolved
      components, e.g. `XCTAssertEqual(TitheDark.ground.hexString, "#1A1211")` via a
      test-side hex helper); thirds fraction pins (`291.0/874.0` exact); eyebrow tracking
      pin; font-family pin ("Helvetica Neue" — assert the resolved UIFont family name so
      a Futura regression dies here, CL-2).
- [ ] **Step 2 — RED.** **Step 3 — implement**, extending in place (never a second
      system — §8; extend the existing TitheColors/typography structure per its own
      conventions). Every `TitheType` role scales via `Font.custom(_:size:relativeTo:)`
      per the spec's Dynamic Type contract (§5): display figures relativeTo `.largeTitle`
      with a layout-fitting cap at AX sizes, eyebrows floored at the 11pt equivalent —
      the per-screen AX5 verification happens at T13. `showThirds` draws two 1px lines
      at the fraction heights inside `#if DEBUG`. **Step 4 — GREEN.**
- [ ] **Step 5 — mutant:** ground → `#1E1515`: hex pin dies. Revert.
- [ ] **Step 6 — commit** `feat(core-loop): dark token + Helvetica Neue type extension, thirds, haptic events`.

### Task 3: SlideToCommit + HoldToConfirm

**Files:** Modify `Tithe/Components/AppControls.swift` (SlideToCommit ports SlideToAct's
gesture/VoiceOver machinery); Create `Tithe/Components/CoreLoopControls.swift`
(HoldToConfirm) (pbxproj 4-entry); Test: create `TitheTests/CoreLoopControlsTests.swift`
(pbxproj 4-entry).
**Interfaces:** Produces `SlideToCommit(label:releaseLabel:onCommit:)` — 58px pill,
track ink@0.12, fill blue@0.32, 50px blue knob (the ONE `Elevation.floatingControl`
shadow), label swaps "Slide to commit"→"Release to commit" past 72%, commits at ≥72%,
snaps back below, `TitheHaptics.commit` on fire, VoiceOver custom action preserved;
`HoldToConfirm(label:onConfirm:)` — 52px transparent pill, rouge `rgba(211,41,41,0.5)`
progress fill, fires at 900ms held, release before 900ms resets to zero,
`TitheHaptics.holdComplete` on fire. Progress/threshold logic lives in small pure/
observable models (`SlideCommitModel`, `HoldConfirmModel`) so XCTest drives them directly.

- [ ] **Step 1 — failing tests** against the models:

```swift
func testSlideCommitThreshold() {
    var m = SlideCommitModel()
    m.update(fraction: 0.719); XCTAssertFalse(m.pastThreshold)
    m.update(fraction: 0.72);  XCTAssertTrue(m.pastThreshold)
    m.release();               XCTAssertTrue(m.committed)
    var s = SlideCommitModel(); s.update(fraction: 0.71); s.release()
    XCTAssertFalse(s.committed); XCTAssertEqual(s.fraction, 0, "snap-back")
}
func testHoldConfirmTiming() {
    var h = HoldConfirmModel(duration: 0.9)
    h.tick(elapsed: 0.899); XCTAssertFalse(h.fired)
    h.tick(elapsed: 0.9);   XCTAssertTrue(h.fired)
    var r = HoldConfirmModel(duration: 0.9); r.tick(elapsed: 0.5); r.releaseEarly()
    XCTAssertEqual(r.progress, 0, "release resets")
}
```

- [ ] **Step 2 — RED. Step 3 — implement** (port SlideToAct rather than reinvent — reuse
      its drag/velocity/VoiceOver pattern; keep SlideToAct itself untouched for its
      existing consumers). **Step 4 — GREEN.**
- [ ] **Step 5 — mutants:** threshold 0.72→0.5 (threshold test dies); hold fires on
      release-early (reset test dies). Revert both.
- [ ] **Step 6 — commit** `feat(core-loop): SlideToCommit (72%) + HoldToConfirm (900ms)`.

### Task 4: CountdownDial, FactCell, ProtoPill, SwipeDeck

**Files:** Modify `Tithe/Components/CoreLoopControls.swift`; Test: extend
`TitheTests/CoreLoopControlsTests.swift`.
**Interfaces:** Produces `CountdownDial(total:remaining:)` 296×296 — 60 ticks at 6°,
every 5th tick 13px else 8px, elapsed ticks ink@0.66 / remaining ink@0.16, center
"H:MM" 58px tabular + caption "left to reclaim"; tick math in pure
`DialModel(total:remaining:)` exposing `elapsedTickCount` (floor of fraction×60) and
per-tick length/opacity; `FactCell(eyebrow:value:)` (wraps to two lines under AX);
`ProtoPill(text:)`; `SwipeDeck` (vertical-scroll-reserving card deck — built now, no
consumer this slice).

- [ ] **Step 1 — failing tests:** `DialModel` table — (total 120m, remaining 60m) →
      30 elapsed ticks; remaining 0 → 60; remaining==total → 0; tick 0/5/59 lengths
      13/13/8; opacity split 0.66/0.16; center string format pin "1:12" for 72m
      (minute precision, no seconds).
- [ ] **Step 2 — RED. Step 3 — implement. Step 4 — GREEN.**
- [ ] **Step 5 — mutant:** every-5th length rule dropped (all 8px): length test dies. Revert.
- [ ] **Step 6 — commit** `feat(core-loop): CountdownDial + FactCell + ProtoPill + SwipeDeck`.

### Task 5: Six ImagerySlot cases + dev defaults

**Files:** Modify `Tithe/Models/ImagerySlot.swift`; bundle the six prototype images as
dev defaults (asset catalog, per the existing bundled-default convention in the file's
truth-order doc); Test: update the existing `ImagerySlotTests` order pin.
**Interfaces:** Produces cases `commitPathFuture`, `commitPathFitness`,
`commitPathPhilanthropy`, `commitReviewGround`, `sessionCompleteGround`,
`shieldPhotoGround` — appended in exactly this order (order pin mirrors declaration);
each with its scrim contract per spec §4 (horizontal 90° 0.84→0.16 for the path bands;
mask-fade solid→44%→0 for commitReviewGround; bottom-up 0.95→0.66@44%→0.34 for
sessionCompleteGround; 5-stop scrim for shieldPhotoGround).

- [ ] **Step 1 —** update the order pin FIRST (RED: enum lacks the cases — compile
      failure). Add scrim-contract pins if the file's existing tests pin ramps per case
      (follow the `textSafeDip`/ramp pattern already there).
- [ ] **Step 2 — implement** cases + contracts + bundled defaults (extract the six
      images from the prototype bundle; name assets after the slot cases).
- [ ] **Step 3 — GREEN** (ImagerySlotTests). **Step 4 — commit**
      `feat(core-loop): six imagery slots + prototype dev defaults`.

### Task 6: sessionSetup rebuild (SetTermsADark)

**Files:** Modify `Tithe/Screens/SessionSetupView.swift` (body replaced, file reused,
existing logic/service calls kept); `Tithe/Utilities/CopyBank.swift` (new SetTerms
strings); Test: create `TitheTests/CoreLoopCopyTests.swift` (pbxproj 4-entry) + a
`StakeSliderModel` section in CoreLoopControlsTests.
**Interfaces:** Produces `StakeSliderModel(min: 10, max: 200, exponent: 2.2)` with
`value(forFraction:)` and `fraction(forValue:)`; consumes live destination
(linked account / charity / fitness target) for the path pill and consequence line —
NEVER the prototype's mock strings (§3, §8).

- [ ] **Step 1 — failing tests.** Slider: floor `value(0)==10`, cap `value(1)==200`,
      strict monotonicity over 100 samples, exp-2.2 midpoint pin
      (`value(0.5) == 10 + 190*pow(0.5,2.2)` within 0.01). Copy pins (verbatim, spec
      §4.1): "What's your attention worth?", "Time to reclaim", "From your calendar",
      "Use this time", "Shielded", "Shield during calendar events", "Recurring",
      "End early and $X redirects to your {path}." (template pin),
      "End early and the remaining {unit} carry forward.", CTA "Start reclaiming".
      Banned-vocab sweep over the whole new SetTerms block.
- [ ] **Step 2 — RED. Step 3 — implement** per §4.1 (flat token ground, 24px gutters,
      62px stake figure at −0.035em, fitness 4-up unit row, calendar block wired to the
      live calendar integration, 56px CTA over bottom fade). Retarget existing
      SessionSetupView tests to the new structure — fix pins that describe the old
      layout, never loosen behavior tests.
- [ ] **Step 4 — GREEN** (new + retargeted classes). **Step 5 — mutants:** exponent
      2.2→1.0 (midpoint pin dies); cap 200→500 (cap pin dies — CL-9 gate). Revert.
- [ ] **Step 6 — commit** `feat(core-loop): Set the terms rebuilt to SetTermsADark`.

### Task 7: commitPaths + commitReview + SetupFlowView container

**Files:** Create `Tithe/Screens/CommitPathsView.swift`, `Tithe/Screens/CommitReviewView.swift`,
`Tithe/Screens/SetupFlowView.swift` (all pbxproj 4-entry); Modify
`Tithe/Screens/Home/HomeView.swift:1173` region (setup cover hosts `SetupFlowView()`
instead of `SessionSetupView()`); CopyBank additions; Test: extend CoreLoopCopyTests.
**Interfaces:** `SetupFlowView` = three-step container (setup → paths → review) with its
own internal step state; consumes Task 6's screen + this task's two; step 3's
SlideToCommit `onCommit` calls the existing session-start service path (whatever the old
setup CTA called — preserve the call contract exactly, .setup → .active). Symbol
top-center on both new screens (§3).

- [ ] **Step 1 — failing tests.** Copy pins: "Where it redirects", band labels
      FUTURE/FITNESS/PHILANTHROPY (order pin: Future → Fitness → Philanthropy — design
      law), "Your Tithe", the FactCell triplet verbatim (`YOU SET THE VALUE`/`$` template,
      `YOU MOVE IT`/`only if you end early`, `TITHE VERIFIES`/`and never touches your
      money`), honesty line "Nothing moves unless you end early.", slide labels
      "Slide to commit"/"Release to commit". Banned-vocab sweep. Flow-state test:
      SetupFlowView's step model advances setup→paths→review and back.
- [ ] **Step 2 — RED. Step 3 — implement** per §4.2/§4.3 (bands ~253px full-bleed via
      the three commitPath slots, 90° scrim, 27px caps bottom-left, 9px selected dot,
      live destination second line; review's radial + 340px masked photo via
      `commitReviewGround`). **Step 4 — GREEN.**
- [ ] **Step 5 — mutant:** path band order swapped (order pin dies — design law). Revert.
- [ ] **Step 6 — commit** `feat(core-loop): commitPaths + commitReview + three-step setup flow`.

### Task 8: shield rebuild (the dial) + Live Activity seam + timerStyle retirement

**Files:** Modify `Tithe/Screens/ActiveSessionView.swift` (body replaced),
`Tithe/Services/SessionService.swift` (Live Activity end-seam gates on shields-down),
`Tithe/Screens/SettingsView.swift` (+ wherever `tithe.session.timerStyle` is read/written
— retire the toggle and key), CopyBank; Test: extend CoreLoopCopyTests + a Live Activity
seam test in CoreLoopPhaseTests.
**Interfaces:** Consumes CountdownDial (Task 4), `sessionGround` setting (espresso radial
default / photo via `shieldPhotoGround` — CL-8); produces the shield column per §4.4;
Live Activity contract: activity ends ONLY when `phase.isActive` flips false — it
survives `.earlyExitUnlock` and `.earlyExitPending` (§3).

- [ ] **Step 1 — failing tests.** Copy pins: "Redirecting to {path}" template,
      "left to reclaim", "Stay focused", "Unlock options". Seam test: walk
      `.active → .earlyExitUnlock → .earlyExitPending → .active` asserting the
      activity-end hook never fires; assert it fires on `.completed` and `.earlyExit`.
      Retirement test: the timerStyle defaults key is no longer read (source-scan or
      seam assertion per what exists today).
- [ ] **Step 2 — RED. Step 3 — implement** per §4.4: symbol 42×26 offset from safe-area
      top (never hardcoded under the island), member-named session caps, dial driven by
      `TimelineView(.periodic(from:by: 60))` (minute precision, no per-second redraws),
      filled "Stay focused" (no-op affirm + soft haptic), quiet "Unlock options" →
      `requestUnlockOptions()`. **Step 4 — GREEN + retarget old ActiveSessionView pins.**
- [ ] **Step 5 — mutant:** activity-end hook keyed to `isRunningFocusSession` (dies on
      the unlock-survival test — the §8 refusal). Revert.
- [ ] **Step 6 — commit** `feat(core-loop): shield dial + Live Activity exit-chain survival; timerStyle retired`.

### Task 9: commitUnlock + ONE exit-chain cover on TitheApp

**Files:** Create `Tithe/Screens/CommitUnlockView.swift` (pbxproj 4-entry); Modify
`Tithe/TitheApp.swift` — replace the separate EarlyExitDecisionView/ExitConfirmView
covers (~:529-560) with ONE `fullScreenCover` presented while
`[.earlyExitUnlock, .earlyExitPending, .earlyExitConfirm].contains(phase)`, switching
its content on phase (frees two cover slots — update the five-covers comments);
CopyBank; Test: extend CoreLoopCopyTests + cover-predicate unit test.
**Interfaces:** Consumes Task 1's transitions; produces the unlock screen per §4.5 —
hero elapsed ("38m" style, 68px tabular, `fmtDur`), eyebrow "Reclaimed so far",
headline "This is what keeping it up looks like.", tiles "A month of this" (dur×4wk) /
"A year of this" (dur×52wk), the year line verbatim, filled "Keep reclaiming" →
`keepReclaiming()`, quiet "End now" → `endNow()`.

- [ ] **Step 1 — failing tests.** Copy pins for every §4.5 string; `fmtDur` tile math
      (45m session → month "3h" / year "39h" — pin exact fmtDur output once implemented
      against a table); the NO-DOLLAR refusal as a tripwire: source-scan or
      string-inventory test asserting no "$" renders on CommitUnlockView's copy set (§8);
      cover-predicate test: presented for exactly the three chain phases, not `.active`,
      not `.fitnessExitDecision`.
- [ ] **Step 2 — RED. Step 3 — implement** (radial ground per §4.5, figure-at-top
      layout). Fitness routing unchanged: `.fitnessExitDecision` keeps its own cover.
      **Step 4 — GREEN.**
- [ ] **Step 5 — mutant:** add "$X" to the unlock headline area (no-dollar tripwire
      dies). Revert.
- [ ] **Step 6 — commit** `feat(core-loop): commitUnlock + unified exit-chain cover`.

### Task 10: exitPending + exitConfirm rebuilds (gates 2 and 3)

**Files:** Modify `Tithe/Views/EarlyExitDecisionView.swift` and
`Tithe/Views/ExitConfirmView.swift` (bodies replaced, files reused, service calls kept);
CopyBank; Test: extend CoreLoopCopyTests; retarget the two views' existing pins.
**Interfaces:** Consumes HoldToConfirm (Task 3), Thirds (Task 2 — figures at contentTop
`Thirds.upper` so the 68px hero midpoint sits on the upper-third line, §3); exitConfirm's
confirm calls the EXISTING ConsequenceService `.owed` recording path unchanged (§8) and
fires `TitheHaptics.moneyConfirm`.

- [ ] **Step 1 — failing tests.** Copy pins: "still yours" eyebrow, "What will you spend
      it on?", "Keep going", "Hold to step away" (sentence case), "Your Tithe is due"
      eyebrow, headlines "Into your savings, moved by you." / "To {cause}, given by
      you." (template), "Move it and step away", "Go back". Banned-vocab sweep. Routing:
      wellbeing never reaches exitConfirm (existing pin — re-assert).
- [ ] **Step 2 — RED. Step 3 — implement** per §4.6/§4.7 (flat `#1E1515`, grain 0.055;
      figure `fmtDur` time-left on pending, the amount's FIRST chain appearance on
      confirm). **Step 4 — GREEN.**
- [ ] **Step 5 — mutant:** hold duration 900→300ms in the view's model wiring
      (HoldToConfirm timing test from Task 3 config pin dies — add a view-config pin if
      needed to make this killable). Revert.
- [ ] **Step 6 — commit** `feat(core-loop): exit gates rebuilt — hold gate + money gate on the thirds`.

### Task 11: sessionComplete rebuild + vocabulary completion

**Files:** Modify `Tithe/Screens/SessionCompleteView.swift`, CopyBank (incl. the Screen
Time permission line site and the expired detail); Test: extend CoreLoopCopyTests;
retarget existing SessionComplete pins.
**Interfaces:** Consumes `sessionCompleteGround` slot (Task 5); statement layout per
§4.8 — headline starts on the LOWER third line (`Thirds.lower`).

- [ ] **Step 1 — failing tests.** Pins: "{duration} reclaimed." template, "Finished on
      its own. Nothing is due.", CTA "Done"; vocabulary completion pins — Screen Time
      permission line == "Tithe needs Screen Time access to protect your time.",
      expired detail == "The time closed. The gap carries forward." (¹controller draft;
      founder may reword at the pre-merge gate — pins updated then); repo-wide
      member-facing "window" tripwire extended to these surfaces.
- [ ] **Step 2 — RED. Step 3 — implement** (never celebrated — stated; §4.8 scrim).
      **Step 4 — GREEN. Step 5 — mutant:** headline moved to upper third (thirds pin
      dies if pinned; otherwise the showThirds walk catches it — pin the fraction used).
      Revert. **Step 6 — commit** `feat(core-loop): completion stated + window purge complete`.

### Task 12: OS shield overlay approximation

**Files:** Modify the ShieldConfigExtension source (locate via
`grep -rn "ShieldConfiguration" --include="*.swift" .` outside Tithe/ — it's its own
extension target; its strings may live locally, not in CopyBank, per extension
sandboxing — follow what exists); Test: pins wherever the extension's strings are
testable from TitheTests (if the extension target isn't test-hosted, add a shared
constants file both targets compile, and pin that).
**Interfaces:** Espresso-dark material, Tithe icon, title/subtitle in the Shield comp's
register (window-free, e.g. "…shielded until it is back on."), primary/secondary labels
per comp — documented in-file as an APPROXIMATION with the deltas listed (spec §4.9).

- [ ] **Step 1 — failing pins** (via the shared-constants route if needed).
- [ ] **Step 2 — RED. Step 3 — implement within ManagedSettingsUI's knobs.
      Step 4 — GREEN.** Manual: trigger a shield on-simulator, screenshot for the gate.
- [ ] **Step 5 — commit** `feat(core-loop): OS shield approximation (espresso, window-free register)`.

### Task 13: Full gate — suite, floors, thirds walk, founder screenshots

**Files:** Modify `scripts/ship-check.sh` (MIN_IOS_TESTS → new count, `chore(gate)` commit).

- [ ] Full iOS suite: 0 failures. Backend suite untouched (floor 99 — witness engine
      untouched, verify by running it once).
- [ ] `./scripts/ship-check.sh` PASS.
- [ ] Simulator walk of ALL §4 screens with `showThirds` at default size AND AX5
      (Dynamic Type contract, spec §5): screenshots of every screen + the shield overlay,
      each beside its prototype node reference, delivered to the founder.
- [ ] **STOP — founder gate.** No merge, no further action until the founder rules on
      the screenshots (spec §7). Copy rewordings from the gate (e.g. the ¹ draft) land
      as pin-updates before merge.

## Failure modes (per new codepath)

| Codepath | Realistic failure | Test | Handling | Member sees |
|---|---|---|---|---|
| `.earlyExitUnlock` | App killed mid-unlock | T1 kill test | reconcile resumes `.active` | shields still up (correct) |
| Unified exit cover | Phase flips while presented | T9 predicate test | content switches in place | seamless gate change |
| Live Activity seam | Activity dies during gates | T8 survival test | gated on shields-down | activity persists (correct) |
| SlideToCommit | Release at 71.9% | T3 snap-back | resets to 0 | no accidental commit |
| HoldToConfirm | Release at 899ms | T3 reset | progress zeroes | no accidental exit |
| Dial | Remaining > total (clock skew) | T4 clamp case | clamp to 0 elapsed | sane dial |
| Slider | Fraction <0 / >1 | T6 clamp cases | clamp to $10/$200 | bounded stake |
| Imagery slots | Manifest missing | existing truth-order | bundled default | dev image |
| Setup flow | Back from review step | T7 flow test | returns to paths | normal back |

No silent failures: every gate control has an explicit reset behavior and a test.

## Worktree parallelization

| Step | Modules touched | Depends on |
|---|---|---|
| T1 phase | Models/, Services/ | — |
| T2 design | Design/ | — |
| T3–T4 components | Components/ | T2 (tokens) |
| T5 imagery | Models/ImagerySlot | — |
| T6 setup | Screens/SessionSetupView | T2, T3 (slider model in T6) |
| T7 paths/review/flow | Screens/ (new), HomeView | T3, T5, T6 |
| T8 shield | Screens/ActiveSession, Services/ | T1, T2, T4, T5 |
| T9 unlock+cover | Screens/ (new), TitheApp | T1, T2 |
| T10 gates | Views/ | T1, T2, T3 |
| T11 complete | Screens/SessionComplete | T2, T5 |
| T12 OS shield | extension target | — |
| T13 gate | scripts/ | all |

Lane A: T1 → T8/T9/T10 chain. Lane B: T2 → T3 → T4. Lane C: T5, T12 (independent).
T6/T7/T11 join after their deps. In practice the file-sharing (CopyBank in nearly every
task, TitheApp/HomeView cross-cuts) makes SEQUENTIAL execution in one worktree the safe
default — parallelize only T5 and T12 if at all. Recommended order:
T1 → T2 → T3 → T4 → T5 → T6 → T7 → T8 → T9 → T10 → T11 → T12 → T13.

## Execution notes

- One worktree via superpowers:using-git-worktrees off `ui-ux-audit-polish` (do not build
  on main; do not run concurrently with the two founder-started background task sessions —
  the purge-rekey session also edits ConsequenceTelemetry/ship-check; coordinate floors
  at T13 by re-reading the file, not assuming 1147).
- CopyBank is touched by T6/T7/T8/T9/T10/T11 — sequential tasks, each adds its own block;
  no shared-line edits expected.
- Every implementer verifies its screen on-simulator with `showThirds` before its commit;
  T13's walk is the founder-facing pass, not the first look.
