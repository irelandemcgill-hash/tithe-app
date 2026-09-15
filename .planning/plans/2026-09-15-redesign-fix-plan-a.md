# Redesign Integration, Part 2, Fix Plan A: acknowledgement and truth

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

Written 2026-09-15 from ecosystem pass 1
(`.planning/research/2026-09-15-loved-products/ecosystem-pass-1/REPORT.md`, every finding
verified by an independent reader). Founder: "execute on all 3 using superpowers" (2026-09-15),
the first of the three being this plan. It carries only findings that need **no founder decision
and no new member-facing string**: the member-facing defects the pass ranked highest per unit of
cost. Everything that needs a draw or a string stays in the register (FD-68 to FD-77, P-23 to
P-27) and in plans 8 and 9.

# Gap Audit: the fixes, against the flows they sit in

The end-to-end audit for these flows was done by pass 1's ten scorecards
(`ecosystem-pass-1/S1-onboarding.md`, `S2-home.md`, `S3-session.md`, `S4-shield.md`,
`S5-consequence.md`, `S10-degraded-states.md`) and its verifiers (`VERIFY-A/B/C.md`). This
preface restates the checklist rows this plan closes, with the same citations, and the sequence
each fix restores. Rows this plan does not close are listed under "Carried, not settled".

## 1 · Gap Audit Checklist (the rows this plan closes)

| # | flow step | what exists (cite) | gap | severity | task |
|---|---|---|---|---|---|
| A1 | Onboarding step 1, Screen Time declined or restricted | shipped hatch `PermissionsSequence.escapeLabel(for:recordedFailure:)` (`PermissionsSequenceView.swift:132-140`) with the final string `CopyBank.Permissions.ScreenTime.deniedNotNow` (`CopyBank.swift:930`); redesign `skip()` guards step 1 unconditionally (`RedesignPermissionsFlowModel.swift:68`), `secondary: nil` (`PermissionsScreen.swift:749-752`), no back on step 1 (`:123`) | a member who declines is trapped: no Not now, no Settings, no back | blocks | T1 |
| A2 | Every onboarding selection | 0 `TitheHaptics` sites across 23 redesign onboarding screens; shipped `Screen6_Redirect.swift:87,196,330,351,481,514`, `Screen9_Amount.swift:92` | every act is silent (Q7; law 2 as ratified under FD-67) | degrades | T1 |
| A3 | Home after a witness result | `applyObligationResult` writes `obligationNotice` for withdrawn / needsRelink / failed (`HomeView.swift:1312-1333`); its only renderer sits in the `#else` arm (`:925` inside `:897-954`); `RedesignFulfillFlow` dismisses before the result returns (`:91-101`) | under the flag the member is never told their money did not move | blocks (money integrity) | T2 |
| A4 | Home with a carried Fitness obligation, days 0 to 6 | `standingCard` renders `EmptyView()` for `.carried` (`HomeScreen.swift:736-737`); `HomeIdleScreen` has no standing section; the shipped route draws the progress card (`HomeView.swift:575-627`, strings `CopyBank.Home.carriedProgressFormat` `:480`, `carriedWindowFormat`); `05-home.md:44-46` specifies it | Home is silent for the whole earn-back and the first seven days, then a Day-7 card appears | blocks (Q3) | T2 |
| A5 | Home with a scheduled session more than an hour out | `.upcomingRelevant` falls through to `idleBlock` (`HomeScreen.swift:385-386`); data on `HomeUpcomingSession` (`HomeView.swift:76`); shipped strings `upcomingWhenLine`/`upcomingTimeLine` (`:726`, `:738`); `05-home.md:56-58` draws the cell | the next session is invisible on Home (Q1) | blocks | T2 |
| A6 | Home, Release route, the Day-7 card | a live `Button` (`HomeView.swift:1099`) whose only destination is flag-gated (`:859-865`) | a dead tap on today's Release build | degrades (Release) | T2 |
| A7 | A refused session start | `lastStartRefusal` set (`SessionService.swift:257-266`), read nowhere; `CopyBank.Obligation.refusalNotice` (`:1873`) has no call site | the start is refused in silence, both routes | blocks | T2 |
| A8 | Home's two swallowed fetches; the ledger's overflow and empty case | `try?` sites in `HomeView` (S10 F6); `LedgerScreen` rows in a `TitheGroundScreen` with no scroll (`ObligationScreens.swift:492-543`, `TitheGroundScreen.swift:98-127`); `CopyBank.Ledger.empty` unused on the redesign | unreadable reads as empty; a long ledger clips; an empty ledger is a bare headline | degrades | T2 |
| A9 | Home's acts | 0 `TitheHaptics` in the five Home files (S2 F5); `05-home.md:30` names a 380ms rise on the state block | silent acts, no rise | degrades | T2 |
| A10 | A Philanthropy early exit that lands `.owed` (four paths, `ConsequenceService.swift:289/322/389/562`) | falls outside `consequenceNodeApplies` (`RedesignExitChain.swift:99-104`) to `ConsequenceConfirmationView`, whose `.task` auto-dismisses at 3.5 s (`:17-19`, `:81-92`) | the hardest exit's last screen vanishes mid-read (Q10) | blocks | T3 |
| A11 | Every session-loop act that does not leave | `TitheHoldButton` alone plays anything (`SessionLoopControls.swift:243, :365`, `TithePillButton.swift:10`); the founder-ruled Ceremony Parity cue on terminals (`SessionCompleteView.swift:375-392`, spec §4.6) is dropped by the redesign terminals | silence; a founder ruling lost | degrades | T3 |
| A12 | The shipped terms builder under the flag | `ThirdsOverlay`, `Color.red.opacity(0.7)`, applied unconditionally by `.showThirds()` on eight session views (`TitheDesignSystem.swift:2134-2150`), DEBUG-fenced, same configuration as the flag | every redesign build draws the one banned colour (walk finding W7) | polish | T3 |
| A13 | "Unlock options" during `.fitnessConsequenceActive` | the active screen offers the secondary CTA in a phase where it cannot apply (S3 F4) | a control that does nothing | degrades | T3 |
| A14 | The OS shield during a schedule window with no session, or with stale keys | title asserted unconditionally; the fitness variant keyed on a method string never cleared on session end (`ShieldConfigurationProvider.swift:69-72, 99-113`; `SessionService.swift:1812-1826`); `"0 / 0 steps"` composed when keys are absent (`:80-82`) | a false session state and a false figure on the most-repeated screen in the product (Q5) | blocks | T4 |
| A15 | `ShieldActionExtension` comments | describe a behaviour the code does not have (S4 N-3) | a document claim the code contradicts | polish | T4 |

## 2 · Interaction models

The one asynchronous seam this plan touches is the witness result (A3):

```mermaid
sequenceDiagram
    participant M as Member
    participant F as RedesignFulfillFlow
    participant S as SettlementService (money path, read-only here)
    participant H as HomeView (flag route)
    M->>F: I've made the transfer
    F->>S: settle(record:userId:)
    S-->>F: SettleResult
    F->>H: applyObligationResult(result)  (already wired)
    H->>H: obligationNotice = withdrawn | linkInstruction | checkFailed
    F-->>H: dismiss
    Note over H: TODAY: the notice is rendered only in the #else arm. AFTER T2: redesignSurface draws it as a quiet caption under the state block, cleared on the next refresh, never a modal (Slice 5's own rule).
```

```mermaid
stateDiagram-v2
    [*] --> noNotice
    noNotice --> notice: SettleResult withdrawn / needsRelink / failed, or lastStartRefusal set
    notice --> noNotice: next refresh()
```

Everything else is synchronous.

## 3 · Component and state specification

No new screen. Three states become visible that were drawn but never mounted:

| surface | state | what changes | tokens (existing) |
|---|---|---|---|
| Home, standard and idle | carried Fitness standing (days 0 to 6) | the outlined progress card `05-home.md:44-46`: value Bold 22 "1,100 of 1,500 steps", "delivered", 5pt track, "2 days remaining", `CARRIED` micro | `TitheColors.cream` ink at 0.18 hairline, `TitheTypography` 22 bold, `TitheMicroLabel`; strings from `CopyBank.Home.carriedProgressFormat` / `carriedWindowFormat` / `carriedDaysLabel` |
| Home, standard | upcoming session | the `#241A18` cell, radius 18, padding 15/17: title Medium 17 "Thursday 20:00 to 22:00", note 14pt "$25 to Future if it ends early", chevron (`05-home.md:56-58`) | `TitheDark.tile`, `TitheTypography` body 17 medium / 14; the note string is the prototype's own (the implementer reads it from `Tithe Tabs.dc.html`; if the markup carries no such string the cell draws the title alone and the note is a P-item, reported) |
| Home, both routes | obligation notice | one caption line under the state block, `TitheDark.ink62`, subtitleSmall | existing `CopyBank.Obligation.*` strings |
| Permissions step 1 | Screen Time denied or restricted | the secondary control appears with `deniedNotNow`; Not now advances to step 2; the Done sequence reflects the denial as it does on the shipped route | `TithePillButton` quiet style |

Interaction rules: acknowledgement is a haptic in the ratified register (selection for pills and
pickers, tap for quiet links, action for CTAs, `.acknowledgment` cue on terminals); the state block
rises 380ms through `TitheAnimation.motion(_:reduceMotion:)`; nothing cheers.

---

# Fix Plan A Implementation Plan

**Goal:** Close the fifteen verified, decision-free defects from ecosystem pass 1 on the
onboarding, Home, session-loop and shield surfaces: the trapped permission step, the unrendered
money-failure notices, the silent carried and upcoming states, the dead Release tap, the silent
refusal, the vanishing terminal, the missing acknowledgement, the debug grid, and the shield's
false states.

**Architecture:** Plan 6/7's shape. Screen-level changes carry a no-op default so every fixture
capture stays byte-identical; live values arrive through the existing content structs and mappings
(`RedesignHomeContent`, `RedesignHomeMapping.Sources`); the shield's subtitle becomes a pure
function in `ShieldCopy` (app target, testable) that the extension calls; haptics land in the
primitives so every act is covered once. No money-path file, no session engine edit, no new
member-facing string.

**Tech Stack:** SwiftUI, XCTest source pins and pure-function tests, the lane's capture tooling.

**Spec:** the pass report and the scorecards named above; `05-home.md`; the ratified laws
(`research/2026-09-15-loved-products/law-amendments.md`).

## Global Constraints

1. **Money-path hard gate.** The nine files are untouched; `MoneyPathDigestPinTests` proves it.
2. **Session engine untouched.** `SessionService.swift`, `ShieldEnforcementService.swift`,
   `DeviceActivityMonitorExtension` unedited. The shield's `isActive` gate is read in the
   extension; the stale method key is tolerated by the extension rather than cleared by the engine.
3. **No Release behaviour change** except the two Release-route bug fixes this plan names (A6, the
   dead tap; A7, the refusal notice on both routes, which is Slice 5's own contract) and the
   haptic in `TithePillButton` (which the shipped route does not use); every other change sits
   under `#if REDESIGN_ENABLED` with a bare `#else` or in redesign-only files. HomeView's count
   pin moves 18 → the new count; TitheApp's stays 8. Fixture captures byte-identical (`cmp`).
4. **Copy is FINAL via the register.** No new member-facing string. The strings this plan mounts
   already exist (`CopyBank.Permissions.ScreenTime.deniedNotNow`, `CopyBank.Obligation.*`,
   `CopyBank.Home.carried*`, `CopyBank.Ledger.empty`, the prototype's upcoming cell). If a
   needed string does not exist, the implementer stops that item and reports it as a P-item.
5. **Tests.** Every task that changes a Redesign screen file runs `HomeCopyPinTests`,
   `ObligationScreensPinTests`, `OtherTabsPinTests`, `RedesignHomeFlowPinTests`,
   `RedesignFlagPinTests`, `RedesignCorpusAccessibilityTests` with its focused classes; named
   mutants per pin; floor from 2254; ship check with defaults after the erases.
6. **Restricted git.** No push, reset, checkout of paths, stash or clean. Commits end with
   `Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>`.

## Rulings (controller; the founder can reverse)

- **A-1 The permission hatch mirrors the shipped predicate.** The secondary appears on step 1 only
  after a recorded denial or a `.restricted` status, with the shipped string; Not now advances.
- **A-2 The notice is a caption, not a modal.** Slice 5's rule; drawn once, cleared on refresh.
- **A-3 Haptics land in the primitives.** `TithePillButton` fires `TitheHaptics.action()` unless
  its caller passes `haptic: .none` (the exit chain's two sites already fire their own);
  `HabitsChip`, `TithePathCell`, `TitheChoiceList`, `TitheRateRows` fire `selection()`; quiet
  links fire `tap()`. Plan 8's habits rows keep PC-9's own `tap()`.
- **A-4 Terminals play the acknowledgment cue.** `RedesignTerminalFlow` reproduces
  `SessionCompleteView.arrivalCue` (`.acknowledgment`: `TitheHaptics.tap()` +
  `AudioService.shared.playConsequenceAcknowledged()`) on appear, the founder's Ceremony Parity
  ruling, spec §4.6.
- **A-5 The fallback cover does not auto-dismiss under the flag.** `ConsequenceConfirmationView`
  gains `autoDismisses: Bool = true`; the redesign's fallback passes `false`. The shipped route is
  unchanged. Which `(method, outcome)` pairs earn a redesign draw is FD-73.
- **A-6 The debug grid is opt-in.** `showThirds()` draws only when the launch carries
  `-titheShowThirds`.
- **A-7 The shield's fitness variant needs a live session.** The variant renders only when
  `tithe.session.isActive` is true, the method is wellbeing, and both fitness keys are present with
  a target above zero; otherwise `standardSubtitle`. The title stays "In session" until P-25 is
  ruled (no string exists for the schedule-window case).

## File structure

| file | change |
|---|---|
| `Tithe/Screens/Redesign/Integration/RedesignPermissionsFlowModel.swift`, `Tithe/Screens/Redesign/PermissionsScreen.swift` | the step-1 hatch |
| `Tithe/Components/Redesign/TithePillButton.swift`, the selection primitives (`TithePathCell`, `TitheChoiceList`, `TitheRateRows`, `HabitsChip` in `HabitsContentBlocks.swift`) | haptics |
| `Tithe/Screens/Redesign/HomeScreen.swift`, `HomeIdleScreen.swift`, `RedesignHomeContent.swift`, `Integration/RedesignHomeMapping.swift`, `RedesignHomeFlow.swift`, `Tithe/Screens/Home/HomeView.swift` | carried card, upcoming cell, the notice, the refusal, the dead tap, the fetches, Home haptics and rise |
| `Tithe/Screens/Redesign/ObligationScreens.swift` (`LedgerScreen`) | scroll container, empty branch |
| `Tithe/Views/ConsequenceConfirmationView.swift`, `Integration/RedesignExitChain.swift`, `RedesignTerminalFlow.swift`, `Tithe/Screens/Redesign/CommitFlowSessionScreens.swift` | the terminal timer, the cue, the unlock control |
| `Tithe/Design/TitheDesignSystem.swift` | `showThirds()` opt-in |
| `Tithe/ShieldCopy.swift`, `ShieldConfigExtension/ShieldConfigurationProvider.swift`, `ShieldActionExtension/ShieldActionExtension.swift` | the pure subtitle, the gates, the comments |
| `TitheTests/RedesignFixPlanAPinTests.swift` (NEW), `RedesignHomeFlowPinTests.swift`, `ShieldCopyTests.swift` (existing or new), `RedesignHomeMappingTests.swift` (existing) | pins |
| `.planning/redesign/part2-fixplanA-report.md`, `scripts/ship-check.sh`, STATUS | Task 5 |

pbxproj: `python3 scratchpad/lane-tools/pbxadd.py Tithe.xcodeproj/project.pbxproj RedesignTabsFlowPinTests.swift TitheTests/RedesignFixPlanAPinTests.swift`.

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

### Task 2: Home tells the truth and acknowledges (A3 to A9)

**Files:** Modify `HomeScreen.swift:380-390, 697-745`, `HomeIdleScreen.swift`, `RedesignHomeContent.swift`,
`RedesignHomeMapping.swift`, `RedesignHomeFlow.swift`, `HomeView.swift:895-960, 1096-1104, 1312-1333`
(+ the `try?` sites, + a `lastStartRefusal` observer), `ObligationScreens.swift:492-543`;
`RedesignHomeFlowPinTests.swift`, `RedesignHomeMappingTests.swift`, `RedesignFixPlanAPinTests.swift`.

- [ ] **Step 1: Failing tests.**

```swift
// RedesignHomeMappingTests
func testCarriedStandingMapsProgressAndDaysRemaining() {
    let c = RedesignHomeMapping.content(sources: .init(/* existing fields */, carriedProgress: (delivered: 1100, target: 1500, unit: "steps"), carriedDaysRemaining: 2))
    XCTAssertEqual(c.carriedProgressLabel, "1,100 of 1,500 steps")   // CopyBank.Home.carriedProgressFormat
    XCTAssertEqual(c.carriedProgressFraction, 1100.0/1500.0, accuracy: 0.001)
    XCTAssertEqual(c.carriedDaysRemainingLabel, /* CopyBank.Home.carriedWindowFormat with 2 */)
}
func testUpcomingCellMapsTheShippedLines() {
    let start = /* Thu 20:00 */, end = /* 22:00 */
    let c = RedesignHomeMapping.content(sources: .init(/*…*/, upcoming: .init(start: start, end: end)))
    XCTAssertEqual(c.upcomingTitle, HomeView.upcomingTimeLine(start: start, end: end))
}
// RedesignFixPlanAPinTests (source pins, codeOnly)
func test_theNoticeRendersOnTheRedesignSurface()      // `redesignSurface(` body contains `obligationNotice`
func test_theCarriedStandingIsNoLongerEmpty()          // HomeScreen `standingCard` `.carried` arm contains `carriedProgressLabel`, not `EmptyView()`
func test_upcomingRelevantHasItsOwnBlock()            // `.upcomingRelevant` no longer in the `idleBlock` fallthrough list
func test_theDayTenCardIsInertOnRelease()             // the Button at HomeView:1099 sits inside `#if REDESIGN_ENABLED` with a bare `#else` rendering `HomeStandingCard(standing: alertCard)`
func test_aRefusedStartIsSurfaced()                   // HomeView contains `.onChange(of: sessionService.lastStartRefusal)` assigning `CopyBank.Obligation.refusalNotice`
func test_homeViewSwallowsNoFetch()                   // no `try? modelContext.fetch` in HomeView
func test_theLedgerScrolls()                          // LedgerScreen body contains `ScrollView` and the `CopyBank.Ledger.empty` branch
```

  Update `RedesignHomeFlowPinTests.test_homeViewFlagSitesEachCarryAReleaseBranch` to the new count
  (18 + the sites this task adds; state the arithmetic in the comment). Mutants: revert each pin's
  target (e.g. put `EmptyView()` back; drop `#else`).
- [ ] **Step 2: Run, expect FAIL.**
- [ ] **Step 3: Implement.** Content: `carriedProgressLabel`, `carriedProgressFraction`,
  `carriedDaysRemainingLabel`, `upcomingTitle`, `upcomingNote` on `RedesignHomeContent` with
  fixture defaults (`""`/`0`); `Sources` gains the inputs; the mapping formats with the CopyBank
  formats (the shipped `HomeView.standingCards` shows the reads). `HomeScreen.standingCard`'s
  `.carried` arm draws the outlined card per `05-home.md:44-46` from those labels;
  `HomeIdleScreen` gains the same section under its record. `.upcomingRelevant` gets an
  `upcomingBlock` (the cell per `:56-58`; the note string read from the prototype's markup, else
  title-only and a P-item reported). `RedesignHomeFlow` receives `notice: String?` and the
  screens draw it as the caption; `HomeView.redesignSurface(state:now:)` passes `obligationNotice`
  and adds `.onChange(of: sessionService.lastStartRefusal) { _, r in if r != nil { obligationNotice = CopyBank.Obligation.refusalNotice } }`
  on both routes (the shipped route's `obligationNotice` renderer already exists). The Day-7
  Button wrapped: `#if REDESIGN_ENABLED Button{…} #else HomeStandingCard(standing: alertCard) #endif`.
  The `try?` fetches → do/catch routing to the existing unreadable path. `LedgerScreen`: rows inside
  `ScrollView(.vertical).scrollIndicators(.hidden)`; when `rows.isEmpty`, the headline plus
  `CopyBank.Ledger.empty` as the sub. Haptics: `tap()` on the quiet links and the alert card,
  `action()` on the pills (via the primitive), and the 380ms rise on the state block through
  `TitheAnimation.motion(_:reduceMotion:)`.
- [ ] **Step 4: Run, expect PASS** + the constraint-5 set + fixture byte-identity for
  `homeIdle`, `homeSoon`, `obOutstanding`, `obDayTen`, `ledger` (`cmp`). Seeded captures:
  `-titheSeedHomeCarried` (or the existing debt seed at day 2) and an upcoming seed
  (`-titheSeedHomeUpcoming 120`) on the live route; look at both and describe them.
- [ ] **Step 5: Mutants**, reverted.
- [ ] **Step 6: Commit** `fix(redesign): Home renders the money-failure notices, the carried standing, the upcoming cell and a refused start; the Day-7 card is inert on Release; the ledger scrolls (fix plan A Task 2)`.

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

### Task 5: Suite, floor, ship check, report, registers

- [ ] Full suite on `tithe-p3-sim` after an erase; floor 2254 → the total; ship check with
  defaults after `shutdown all` and an erase of `iPhone 17`.
- [ ] `.planning/redesign/part2-fixplanA-report.md` (plan 7's sections, shorter): the fifteen
  rows with their commits, the pins and mutants, the captures and the walk, the flag-site count
  arithmetic, what was left as a P-item (the upcoming note if the markup lacked it), the two
  Release-route fixes stated plainly.
- [ ] Registers: `must-fix-before-c7.md` gains a dated line that W7 is closed (the thirds grid);
  STATUS's "What changed" paragraph; `.continue-here.md`; the pass report's routing table marks
  the rows landed.
- [ ] Commit `docs(redesign): fix plan A report (acknowledgement and truth), floor, status`.

## Self-review

- Every checklist row A1 to A15 maps to a task; the sequence diagram's "after" state is T2.
- No placeholder: every step names its code, its pin and its mutant; the one string the plan
  cannot guarantee (the upcoming note) has a stated fallback and a P-item route.
- Types: `RedesignHomeContent.carriedProgressLabel/carriedProgressFraction/carriedDaysRemainingLabel/upcomingTitle/upcomingNote`,
  `ShieldCopy.subtitle(isActive:isFitness:progress:target:unit:secondary:)`,
  `ConsequenceConfirmationView.autoDismisses`, `TithePillButton.Haptic` are the names every task
  and pin uses.
- Money path and engine untouched; the digest pin runs every task.

## Carried, not settled

From Task 2's review (2026-09-15, rulings R-V and R-Z): the shipped Home never clears `obligationNotice` on `refresh()` although its comment at `HomeView.swift:976-978` says it does (the redesign route clears it inside its flag arm; the Release fix is a founder call, not this plan); a repeat identical start refusal is silent on both routes because `SessionService.swift:263` re-assigns the same value and `.onChange` does not fire (a `SessionService` change, off limits here).

From plan 8's final review (2026-09-15): clearing a cue once set (needs a control or a string; **FD-80**, proposed); the habits row's cue affordance as a long press with no sighted indicator (a draw, folded into FD-80); `HabitsFlexColumn.sizeThatFits`'s floor applying to all twelve call sites (no observed regression, noted); the disclosed `RedesignTabsFlowPinTests` weakening.

FD-68 (the lapsed state inside the shell), FD-69/FD-59 (the shield line and the schedule-window
state; P-25), FD-70 to FD-77, P-23 to P-27, the `.failed` link case (bridge-gated; a staged
proposal), S3's "Recurring" section and `commitUnlock` tiles (shipped view copy; FD), the
Community cadence and title (FD-72), the Live Activity terminal (FD-75), plan 8's own items, and
plan 9's notification defaults (FD-58) and legal rows (FD-70).
