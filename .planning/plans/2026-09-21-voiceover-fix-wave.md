# VoiceOver fix wave (2026-09-21) — Gap Audit, then the plan

Lane `redesign-2026-09`, worktree `~/Tithe-lane`, commit read `2a3cfc92`. Source review:
`.planning/audits/2026-09-21-launch-bar/accessibility-audit.md` (agent, *asserted-by-others*); every
claim below that carries a `file:line` was re-opened by the controller on 2026-09-21 unless it says
otherwise. Nothing here changes a pixel, a member-facing string, or a money-path gated file.
**A VoiceOver label is a spoken member-facing string, so this plan writes none: every spoken word
below is a string that is already `final` and already on the same screen.**

## Gap Audit

### 1. Checklist

| # | Flow step | What exists (cite) | Gap | Severity | Owner |
|---|---|---|---|---|---|
| G1 | Fitness early exit, "How do you want to settle it?" (`SessionExitScreens.swift:274-317`) and the carried-goal settle, "Choose how to settle it." (`ObligationScreens.swift:199-257`) | `TitheSwipeDeck` takes a `DragGesture` only (`SessionLoopContentBlocks.swift:200-211`); no accessibility modifier in the type (`:167-233`); `index` starts at 0 (`:178`) | A VoiceOver or Switch Control member cannot reach the second card. "Continue" commits card 0, "Carry it forward", whatever they wanted | blocks launch (a consequence decision made for the member) | this plan, Task 1 |
| G2 | The running-session cover (`CommitFlowSessionScreens.swift:413`) | `TitheShieldDial` draws 60 bare `Rectangle` ticks (`SessionLoopControls.swift:183-193`), none hidden | Up to 60 silent VoiceOver stops before the clock. Same defect FD-86 fixed for `GrainLayer` (`TitheGroundScreen.swift:226-227`). *not-yet-checked on a device* | degrades | Task 2 |
| G3 | The carried-goal screen | `TitheCarriedBlock`'s track, two bare rectangles (`SessionLoopContentBlocks.swift:47-56`), not hidden | Two silent stops; the lines above and below already say the same thing | polish | Task 2 |
| G4 | Every exit-chain confirm screen | `TitheFactCell`'s row is an ungrouped `HStack` (`TitheFactCell.swift:128-133`) | "Amount" and "$25" are two separate stops on the screens where a member confirms a figure | degrades | Task 3 |
| G5 | Profile tab, Settings | `Toggle("", …).labelsHidden()` beside a separate `Text(label)` (`SettingsView.swift:193-200`, `:1190-1202`; the helper is called at `:1129,1141,1146,1154,1173`) | Six switches announce as "Switch button, on" with no name | degrades (App Review tests Settings for deletion) | Task 4 |
| G6 | Onboarding, all ~26 nodes | One `switch state.currentScreen` in a `Group` (`RedesignOnboardingContainerView.swift:53-54`); zero `AccessibilityFocusState` / `UIAccessibility.post` under `Tithe/Screens/Redesign` or `Tithe/Components/Redesign` (controller's grep: 0 hits) | VoiceOver is told nothing when the screen changes | blocks launch for a VoiceOver member (first-run funnel) | Task 5 |
| G7 | The exit chain, three gates in one cover (`TitheApp.swift:523-557`, mounted `:886-892`) | Same in-place swap on `sessionService.phase`, no announcement | A member can move from a reversible gate to the money confirmation unannounced | blocks launch | Task 6, **needs the founder's word first** (`TitheApp.swift` reads the session phase; view-only, additive) |
| G8 | The other step-driven flows (`RedesignSetupFlow.swift:54`, `RedesignShieldFlow.swift:52,61`, paywall, link, habits, fitness, audit, permissions) | Same pattern (agent's list, *not re-opened by the controller*) | Same silence | degrades | carried, second wave |
| G9 | Hold controls | VoiceOver activates at once, no 900ms dwell (`TitheHoldButton.swift:172-211`) | Already a named open founder decision in the file's own header | — | founder, unchanged |

### 2. Interaction models

**G1, the deck.** Decision: the deck becomes ONE adjustable accessibility element. Its label is the
selected card's `name`; its value is that card's `value` and `line`. Swipe up or down moves the
selection exactly as a settled drag does and calls the same `onSettle`. iOS supplies the "swipe up
or down to adjust" hint for the adjustable trait, so no hint string is written. Switch Control and
Full Keyboard Access reach the same action. Sighted behaviour is untouched.

```mermaid
sequenceDiagram
    participant M as Member (VoiceOver)
    participant D as TitheSwipeDeck
    participant S as Screen (FitnessExitScreen / ObDebtSettleScreen)
    participant E as SessionService (unchanged)
    M->>D: focus
    D-->>M: "Carry it forward, <value>, <line>, adjustable"
    M->>D: swipe up (increment)
    D->>D: index = adjustedIndex(from: 0, by: +1, count: 2) = 1
    D->>S: onSettle(1)
    D-->>M: "Keep reclaiming, <value>, <line>"
    M->>S: double tap "Continue"
    S->>E: continueAction(Choice(cardIndex: 1)) — the existing closure
```

```mermaid
stateDiagram-v2
    [*] --> Card0: screen appears (index 0, as today)
    Card0 --> Card1: drag past 60pt left OR accessibility increment
    Card1 --> Card0: drag past 60pt right OR accessibility decrement
    Card0 --> Card0: decrement at the first card (clamped, no callback)
    Card1 --> Card1: increment at the last card (clamped, no callback)
    Card0 --> Committed0: Continue
    Card1 --> Committed1: Continue
    state "System state" as Sys {
        [*] --> Undecided
        Undecided --> Undecided: selection changes (no engine call)
        Undecided --> Decided: Continue -> existing closure only
    }
```

**G6 / G7, the screen change.** Decision: when the value that drives the `switch` changes, post
`UIAccessibility.Notification.screenChanged` with a nil argument after the new screen is in the
tree. VoiceOver then moves to the first element of the new screen, which on every redesign node is
the headline or the back chevron. No string is spoken that is not already drawn.

```mermaid
sequenceDiagram
    participant M as Member (VoiceOver)
    participant C as Container (onboarding / exit cover)
    participant V as UIAccessibility
    M->>C: double tap "Continue"
    C->>C: state.currentScreen changes (existing code)
    C->>V: post(.screenChanged, nil) on the next run loop
    V-->>M: focus lands on the new screen's first element, which is read
```

```mermaid
stateDiagram-v2
    [*] --> ScreenA
    ScreenA --> ScreenB: driver value changes
    ScreenB --> Announced: screenChanged posted once
    Announced --> ScreenB: no further posts until the driver changes again
    note right of Announced: VoiceOver off -> the post is a no-op
```

### 3. Component and state specification

No screen or visual state is added. The only state matrix is the deck's accessibility surface:

| Component | State | VoiceOver reads | Traits | Tokens |
|---|---|---|---|---|
| `TitheSwipeDeck` | card *i* selected | label `cards[i].name`; value `cards[i].value`, `cards[i].line` | adjustable | unchanged (`TitheTypography.blockTitle`, `TitheColors.creamInk`, `TitheDark.deckCard`) |
| `TitheSwipeDeck` | first / last card | same, the out-of-range adjust is clamped and silent | adjustable | unchanged |
| `TitheShieldDial` ticks, `TitheCarriedBlock` track | any | nothing (hidden) | — | unchanged |
| `TitheFactCell` row | any | label then value as one stop | static text | unchanged |
| Settings switch rows | on / off | the row's own visible label, then the switch state | switch | unchanged |

Interaction rules: no animation is added; the deck's existing 200ms ease (Reduce-Motion-wrapped,
`:205`) is reused for an accessibility adjust. Carried, not settled: **G8** (second wave, same
modifier), **G9** (founder decision, unchanged).

---

# VoiceOver Fix Wave Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A VoiceOver member can make the Fitness settle choice, hears each onboarding and exit-gate screen arrive, and meets no silent or nameless stops on the session cover, the fact rows or Settings.

**Architecture:** Five view-layer edits at shared primitives plus one small reusable modifier. Each is held by a test in an existing test file: one behavioural test for the deck's new pure index rule, source pins (the house `RedesignSourceScan` pattern, as `test_theGrainLayerIsHiddenFromAccessibility` does) for the rest.

**Tech Stack:** SwiftUI, UIKit accessibility notifications, XCTest. Xcode 26.2 on this Mac.

**Spec:** `.planning/audits/2026-09-21-launch-bar/accessibility-audit.md` and the Gap Audit above.

## Global Constraints

- Work only in `~/Tithe-lane` on `redesign-2026-09`. One writer. No push, reset, stash, clean, rebase, `checkout --`. Commits end with `Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>`.
- No new member-facing string, spoken or drawn. No pixel moves. No `#if` added; `REDESIGN_ENABLED` sites stay 32 (`grep -rhE '^\s*#if REDESIGN_ENABLED' Tithe --include='*.swift' | wc -l`).
- Touch no gated file: SettlementService, ConsequenceService, ConsequenceStore, ObligationPolicy, ObligationSurface, DonationService, LinkedAccountStore, FitnessExitDecisionView, ConsequenceRecord, BankConnectionService, WitnessRule, SessionService, SessionPhase, ShieldEnforcementService, LaunchConfigService, Schema*.swift, TitheMigrationPlan, QuizViewModel, HabitRecommendationEngine, SubscriptionService. `PaywallScreen.swift` is not touched.
- No new files: tests go in `TitheTests/RedesignDesignLinterTests.swift` (632 lines today; stay under 800). Never take a project file written by the `xcodeproj` gem.
- House verification standard (`.planning/plans/2026-08-12-design-implementation.md:27`): every new test is mutation-verified (name the mutant, apply, watch the named test fail, revert by inverse edit, `git status` clean); one full gate at the end behind the gate lock (`mkdir "$HOME/.tithe-gate.lock"`); `pgrep -x xcodebuild` before any build; the floor rises in `scripts/ship-check.sh` with its entry in `scripts/ship-check-history.md` in the same commit.
- This Mac: `export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`; simulator `3B1D3859-0777-4F3F-AFF6-BEE14DA67F54`, text size must read `large` (`xcrun simctl ui <id> content_size`); DerivedData `$HOME/Library/Developer/Xcode/DerivedData/tithe-lane-origmac`; pass `COMPILATION_CACHE_ENABLE_CACHING=NO`.
- Focused test command used by every task (called FOCUSED below):

```bash
cd ~/Tithe-lane && xcodebuild test -scheme Tithe -destination "platform=iOS Simulator,id=3B1D3859-0777-4F3F-AFF6-BEE14DA67F54" -derivedDataPath "$HOME/Library/Developer/Xcode/DerivedData/tithe-lane-origmac" COMPILATION_CACHE_ENABLE_CACHING=NO -only-testing:TitheTests/RedesignDesignLinterTests 2>&1 | grep -E "Test Case .*(VoiceOver|Accessib|adjusted)|Executed [0-9]+ tests|error:"
```

  A run that does not print the new test's own name proves nothing (method doc, "green that proves nothing" §1).

---

### Task 1: The swipe deck is adjustable (G1)

**Files:**
- Modify: `Tithe/Components/Redesign/SessionLoopContentBlocks.swift` (`TitheSwipeDeck.body` `:185-233`, `Metrics` `:307-312`)
- Test: `TitheTests/RedesignDesignLinterTests.swift`

**Interfaces:**
- Produces: `TitheSwipeDeck.Metrics.adjustedIndex(from index: Int, by step: Int, count: Int) -> Int`

- [ ] **Step 1: Write the failing tests** (append inside the test class, before its closing brace)

```swift
    // MARK: - VoiceOver fix wave 2026-09-21

    /// G1: the deck's accessibility adjust moves one card and clamps at both ends.
    /// Mutant: return `index + step` unclamped -> the two clamp assertions fail.
    func test_theSwipeDeckAdjustedIndexMovesOneCardAndClamps() {
        XCTAssertEqual(TitheSwipeDeck.Metrics.adjustedIndex(from: 0, by: 1, count: 2), 1)
        XCTAssertEqual(TitheSwipeDeck.Metrics.adjustedIndex(from: 1, by: -1, count: 2), 0)
        XCTAssertEqual(TitheSwipeDeck.Metrics.adjustedIndex(from: 1, by: 1, count: 2), 1)
        XCTAssertEqual(TitheSwipeDeck.Metrics.adjustedIndex(from: 0, by: -1, count: 2), 0)
        XCTAssertEqual(TitheSwipeDeck.Metrics.adjustedIndex(from: 0, by: 1, count: 0), 0)
    }

    /// G1: a VoiceOver member must be able to change the settle choice. The deck is one adjustable
    /// element that routes through the same `onSettle` a drag uses.
    /// Mutant: delete `.accessibilityAdjustableAction` from `TitheSwipeDeck.body` -> fails.
    func test_theSwipeDeckIsAdjustableForVoiceOver() throws {
        let source = RedesignSourceScan.codeOnly(
            try RedesignSourceScan.sourceFile("Tithe/Components/Redesign/SessionLoopContentBlocks.swift"))
        let start = try XCTUnwrap(source.range(of: "struct TitheSwipeDeck"), "TitheSwipeDeck moved or was renamed")
        let body = source[start.lowerBound...]
        let end = body.range(of: "private func cardView")?.lowerBound ?? body.endIndex
        let deck = body[..<end]
        XCTAssertTrue(deck.contains(".accessibilityElement(children: .ignore)"))
        XCTAssertTrue(deck.contains(".accessibilityAdjustableAction"))
        XCTAssertTrue(deck.contains("onSettle(adjusted)"), "the adjust must report through the same callback a drag uses")
    }
```

- [ ] **Step 2: Run FOCUSED.** Expected: a Swift compile error, `type 'TitheSwipeDeck.Metrics' has no member 'adjustedIndex'`. A succeeding build here is the failure signal.

- [ ] **Step 3: Implement.** In `Metrics`, directly after `settledIndex(from:drag:count:)`:

```swift
        /// VoiceOver / Switch Control adjust: one card per step, clamped, the same
        /// range a settled drag can reach.
        static func adjustedIndex(from index: Int, by step: Int, count: Int) -> Int {
            guard count > 0 else { return 0 }
            return min(count - 1, max(0, index + step))
        }
```

In `body`, replace the two lines

```swift
        .padding(.top, Metrics.deckTopPadding)
        .padding(.bottom, Metrics.deckBottomPadding)
```

with

```swift
        .padding(.top, Metrics.deckTopPadding)
        .padding(.bottom, Metrics.deckBottomPadding)
        // VoiceOver fix wave 2026-09-21 (G1): a drag cannot be performed by VoiceOver, and
        // "Continue" committed card 0 for every such member. One adjustable element; every
        // spoken word is the selected card's own drawn text.
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(cards.indices.contains(index) ? cards[index].name : "")
        .accessibilityValue(cards.indices.contains(index) ? "\(cards[index].value), \(cards[index].line)" : "")
        .accessibilityAdjustableAction { direction in
            let step: Int
            switch direction {
            case .increment: step = 1
            case .decrement: step = -1
            @unknown default: return
            }
            let adjusted = Metrics.adjustedIndex(from: index, by: step, count: cards.count)
            guard adjusted != index else { return }
            withAnimation(TitheAnimation.motion(.easeOut(duration: Metrics.settleDuration), reduceMotion: reduceMotion)) {
                index = adjusted
            }
            onSettle(adjusted)
        }
```

- [ ] **Step 4: Run FOCUSED.** Expected: both new test names printed as passed.
- [ ] **Step 5: Mutation-verify both** (unclamp `adjustedIndex`; delete the adjustable action), observe each named failure, revert by inverse edit, `git diff --stat` shows only the intended change.
- [ ] **Step 6: Commit**

```bash
git add Tithe/Components/Redesign/SessionLoopContentBlocks.swift TitheTests/RedesignDesignLinterTests.swift
git commit -m "fix(a11y): the settle deck is adjustable, so VoiceOver can choose the second card (G1)"
```

### Task 2: Decorative ticks and the carried track are hidden (G2, G3)

**Files:**
- Modify: `Tithe/Components/Redesign/SessionLoopControls.swift:183-193`; `Tithe/Components/Redesign/SessionLoopContentBlocks.swift:47-56`
- Test: `TitheTests/RedesignDesignLinterTests.swift`

- [ ] **Step 1: Write the failing test**

```swift
    /// G2/G3: 60 dial ticks and the carried track are decoration; the clock and the lines beside
    /// them carry the same facts. Same fix as FD-86. Mutants: delete either `.accessibilityHidden(true)`.
    func test_theDialTicksAndCarriedTrackAreHiddenFromVoiceOver() throws {
        let controls = RedesignSourceScan.codeOnly(
            try RedesignSourceScan.sourceFile("Tithe/Components/Redesign/SessionLoopControls.swift"))
        let dialStart = try XCTUnwrap(controls.range(of: "struct TitheShieldDial"))
        let dial = controls[dialStart.lowerBound...]
        let ticksEnd = try XCTUnwrap(dial.range(of: "center()")).lowerBound
        XCTAssertTrue(dial[..<ticksEnd].contains(".accessibilityHidden(true)"), "the tick loop must be hidden")

        let blocks = RedesignSourceScan.codeOnly(
            try RedesignSourceScan.sourceFile("Tithe/Components/Redesign/SessionLoopContentBlocks.swift"))
        let trackStart = try XCTUnwrap(blocks.range(of: "GeometryReader { geo in"))
        let track = blocks[trackStart.lowerBound...]
        let trackEnd = try XCTUnwrap(track.range(of: "Text(windowLine)")).lowerBound
        XCTAssertTrue(track[..<trackEnd].contains(".accessibilityHidden(true)"), "the carried track must be hidden")
    }
```

- [ ] **Step 2: Run FOCUSED.** Expected: the new test FAILS on both assertions.
- [ ] **Step 3: Implement.** In `TitheShieldDial.body`, wrap the tick loop so `center()` stays readable:

```swift
        ZStack {
            ZStack {
                ForEach(0..<Metrics.tickCount, id: \.self) { index in
                    let height = Metrics.tickHeight(at: index)
                    Rectangle()
                        .fill(TitheColors.statementInk.opacity(Metrics.tickOpacity(at: index, progress: progress)))
                        .frame(width: Metrics.tickWidth, height: height)
                        .offset(y: -(Metrics.radius - height / 2))
                        .rotationEffect(.degrees(Metrics.tickAngle(at: index)))
                }
            }
            // Decoration only (VoiceOver fix wave 2026-09-21, G2; same class as FD-86).
            .accessibilityHidden(true)
            center()
        }
        .frame(width: Metrics.size, height: Metrics.size)
```

  Keep the existing three-line comment above `.offset` where it is. In `TitheCarriedBlock`, change `.frame(height: Metrics.trackHeight)` to:

```swift
            .frame(height: Metrics.trackHeight)
            // Decoration only (G3): the lines above and below state the same figures.
            .accessibilityHidden(true)
```

- [ ] **Step 4: Run FOCUSED**, new test passes. **Pixel check:** an inner `ZStack` with no frame of its own lays out identically; confirm with `scripts/cmp-sweep.sh` on the `shield` and carried nodes before and after (byte-identical expected); if not identical, stop and report.
- [ ] **Step 5: Mutation-verify** both deletions, revert by inverse edit.
- [ ] **Step 6: Commit** `fix(a11y): dial ticks and the carried track are hidden from VoiceOver (G2, G3)`

### Task 3: A fact row reads as one stop (G4)

**Files:** Modify `Tithe/Components/Redesign/TitheFactCell.swift:128-133`. Test: same test file.

- [ ] **Step 1: Failing test**

```swift
    /// G4: "Amount" and its figure are one fact. Mutant: delete the combine -> fails.
    func test_theFactCellRowIsOneVoiceOverStop() throws {
        let source = RedesignSourceScan.codeOnly(
            try RedesignSourceScan.sourceFile("Tithe/Components/Redesign/TitheFactCell.swift"))
        let start = try XCTUnwrap(source.range(of: "trailingBlock(value: value)"))
        let tail = source[start.lowerBound...]
        let end = try XCTUnwrap(tail.range(of: ".overlay(alignment: .top)")).lowerBound
        XCTAssertTrue(tail[..<end].contains(".accessibilityElement(children: .combine)"))
    }
```

- [ ] **Step 2: Run FOCUSED**, fails.
- [ ] **Step 3: Implement.** After the row's `.clipShape(...)` line add `.accessibilityElement(children: .combine)`. Before doing so, `grep -n "Button\|onTapGesture" Tithe/Components/Redesign/TitheFactCell.swift`: if a row variant holds a control inside the `HStack`, combine would swallow it; in that case apply the combine only in the non-interactive branch and say so in the commit.
- [ ] **Step 4: FOCUSED passes. Step 5: mutation-verify. Step 6: Commit** `fix(a11y): a fact row is one VoiceOver stop (G4)`

### Task 4: Settings switches carry their row's name (G5)

**Files:** Modify `Tithe/Screens/SettingsView.swift:193-200` and `:1190-1202`. Test: same test file.

- [ ] **Step 1: Failing test**

```swift
    /// G5: a hidden-label switch beside a separate Text has no name. Each row is combined so the
    /// switch is announced with the row's own drawn label. Mutant: delete either combine.
    func test_settingsSwitchRowsAreNamed() throws {
        let source = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/SettingsView.swift"))
        let hidden = source.components(separatedBy: ".labelsHidden()").count - 1
        let combined = source.components(separatedBy: ".accessibilityElement(children: .combine)").count - 1
        XCTAssertGreaterThanOrEqual(hidden, 2)
        XCTAssertGreaterThanOrEqual(combined, hidden, "every hidden-label switch row must be combined with its label")
    }
```

- [ ] **Step 2: Run FOCUSED**, fails (count the existing combines first with `grep -c`; if the file already has some for other rows, tighten the test to the two row bodies by range, the way Task 2 does, before going on).
- [ ] **Step 3: Implement.** On the calendar row's `HStack` (closing brace after `.labelsHidden()` at `:200`) and on `notifToggleRow`'s `HStack`, add `.accessibilityElement(children: .combine)` directly after the `HStack`'s closing brace, before `.padding`. SwiftUI keeps the switch's trait and action on a combined element, so double tap still toggles; this is the *not-yet-checked* item for the device walk.
- [ ] **Step 4: FOCUSED passes. Step 5: mutation-verify. Step 6: Commit** `fix(a11y): Settings switches are announced with their row's label (G5)`

### Task 5: Onboarding announces each new screen (G6)

**Files:** Modify `Tithe/Components/Redesign/TitheHoldButton.swift` (add the modifier beside `TitheConfirmAccessibility`, an already-compiled accessibility home, so no project-file edit); `Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift:53-270`. Test: same test file.

**Interfaces:**
- Produces: `func titheAnnouncesScreenChange<V: Equatable>(on driver: V) -> some View` (extension on `View`)

- [ ] **Step 1: Failing test**

```swift
    /// G6: a screen swapped in place must tell VoiceOver. Mutant: remove the modifier from the
    /// onboarding container -> fails.
    func test_onboardingAnnouncesEachScreenChange() throws {
        let container = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile(
            "Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift"))
        XCTAssertTrue(container.contains(".titheAnnouncesScreenChange(on: state.currentScreen)"))
        let helper = RedesignSourceScan.codeOnly(
            try RedesignSourceScan.sourceFile("Tithe/Components/Redesign/TitheHoldButton.swift"))
        XCTAssertTrue(helper.contains("UIAccessibility.post(notification: .screenChanged, argument: nil)"))
    }
```

- [ ] **Step 2: Run FOCUSED**, fails.
- [ ] **Step 3: Implement.** In `TitheHoldButton.swift`, after the `TitheConfirmAccessibility` enum's closing brace:

```swift
extension View {
    /// VoiceOver fix wave 2026-09-21 (G6/G7). A flow that swaps screens in place inside one
    /// container gives VoiceOver no signal. When `driver` changes, tell it the screen changed;
    /// it then reads the new screen's first element. Speaks no string of its own, and is a no-op
    /// when VoiceOver is off.
    func titheAnnouncesScreenChange<V: Equatable>(on driver: V) -> some View {
        onChange(of: driver) { _, _ in
            guard UIAccessibility.isVoiceOverRunning else { return }
            DispatchQueue.main.async {
                UIAccessibility.post(notification: .screenChanged, argument: nil)
            }
        }
    }
}
```

  Confirm the file already imports `UIKit` or `SwiftUI` on iOS (SwiftUI re-exports it); add nothing else. In the container, add `.titheAnnouncesScreenChange(on: state.currentScreen)` directly after the `Group { … }`'s closing brace at `:270`. `OnboardingScreen` is an `Int` enum (`OnboardingState.swift:76`), so it is `Equatable`.
- [ ] **Step 4: FOCUSED passes. Step 5: mutation-verify. Step 6: Commit** `fix(a11y): onboarding tells VoiceOver when the screen changes (G6)`

### Task 6: The exit chain announces each gate (G7) — HOLD for the founder's word

`Tithe/TitheApp.swift` is not on the gated list, but this edit sits on the cover that carries the money decision. Do not start until the founder's words are recorded in register §T (suggested grant: "announce the exit gates"). Then: add `.titheAnnouncesScreenChange(on: sessionService.phase)` after `.interactiveDismissDisabled()` at `TitheApp.swift:892` (`SessionPhase` is `Equatable`, `SessionPhase.swift:9`; the file is read, not edited), with this pin:

```swift
    /// G7. Mutant: remove the modifier from the exit cover -> fails.
    func test_theExitChainAnnouncesEachGate() throws {
        let app = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/TitheApp.swift"))
        let start = try XCTUnwrap(app.range(of: "sessionService.phase.isExitChainGate"))
        let tail = app[start.lowerBound...]
        let end = try XCTUnwrap(tail.range(of: "sessionService.phase == .fitnessExitDecision")).lowerBound
        XCTAssertTrue(tail[..<end].contains(".titheAnnouncesScreenChange(on: sessionService.phase)"))
    }
```

### Task 7: Close-out

- [ ] `pgrep -x xcodebuild` is empty; take the gate lock; run `TITHE_DD="$HOME/Library/Developer/Xcode/DerivedData/tithe-lane-origmac" bash scripts/ship-check.sh`. Expected: PASS, iOS executed = 2744 + the new tests (5 without Task 6, 6 with it), 0 failed.
- [ ] Measure with `xcrun xcresulttool get test-results summary`, raise `MIN_IOS_TESTS` to the measured number, append the entry to `scripts/ship-check-history.md`, same commit.
- [ ] Add to `.planning/QA-RUNSHEET-BUILD29.md` Leg I, device-only with VoiceOver on: the deck reads one stop and swipe up reaches the second card, and "Continue" then honours it (both screens); the session cover reaches the clock without silent stops; a Settings switch says its name and still toggles on double tap; each onboarding "Continue" is followed by the new headline being read.
- [ ] Restamp `STATUS.md` and `.continue-here.md`, dated. Dispatch `swift-reviewer` and `a11y-architect` on the diff; read their reports as asserted-by-others.

## Self-review

- Coverage: G1→T1, G2/G3→T2, G4→T3, G5→T4, G6→T5, G7→T6 (held), G8/G9 carried with owners.
- Names are consistent: `adjustedIndex(from:by:count:)`, `titheAnnouncesScreenChange(on:)`.
- Honest limit: five of the six pins are text scans, not executed behaviour; only a device with VoiceOver proves the result, which is why Task 7 adds the walk steps.

---

## Task 8 (added 2026-09-21, night): the second wave, G8 — to be built UNLANDED

Not granted (register §T addendum 19 says so). Built on `staged/voiceover-second-wave`, worktree
`~/Tithe-staged-vo2`, cut from the lane at `a3cc4f3c` so it has the helper's `isLive` parameter.
Suggested grant: "go VoiceOver second wave".

**Scope:** every step-driven redesign flow that swaps screens in place and is NOT yet announced.
The audit's list, to be re-verified by the implementer by reading each file (the controller did not
re-open these): `RedesignSetupFlow.swift:54`, `RedesignShieldFlow.swift:52,61`,
`RedesignPermissionsFlowModel.swift:50` / `RedesignPermissionsBridge.swift:24`,
`RedesignPaywallFlowModel.swift:111,137`, `RedesignLinkFlowModel.swift:179,206` /
`RedesignLinkFlow.swift:74`, `RedesignHabitsFlow.swift:194,288,346,379`,
`RedesignFitnessFlow.swift:40`, `RedesignAuditFlow.swift:28` / `RedesignAuditFlowModel.swift:106`.

**Rule per site:** find the VIEW whose body switches on a step/phase value; if that value is
`Equatable`, add `.titheAnnouncesScreenChange(on: <that value>)` to the switch's container, once.
A site nested inside the onboarding container still needs its own call, because the container's
driver (`state.currentScreen`) does not change while an inner flow steps. Do NOT add a call where
the driver is already `sessionService.phase` inside the exit cover (done, G7) or
`state.currentScreen` (done, G6). Do NOT touch `PaywallScreen.swift` (the flow MODEL's view is a
different file; if the only place to attach is `PaywallScreen.swift`, skip the paywall and report).
No gated file, no string, no `#if`, no new file. If a driver is not `Equatable`, do not make it so:
skip and report.

**Pin (one test, in `TitheTests/RedesignDesignLinterTests.swift`, which must stay under 800 lines;
if it would not, put the test in `TitheTests/RedesignCorpusAccessibilityTests.swift`):** a table of
`(file, expected substring)` pairs, one per site actually changed, each asserted with
`RedesignSourceScan.codeOnly(...).contains(...)`; the failure message names the file. Mutation:
remove the modifier from ANY ONE site and see that site's row fail; do this for two different
sites. Run `RedesignDesignLinterTests`, `RedesignFlagPinTests`, `RedesignCorpusAccessibilityTests`
and every test class whose name contains `Flow`; report executed / failed. One commit:
`fix(a11y): the step-driven flows tell VoiceOver when the screen changes (G8; STAGED, unlanded)`.

