# Three UX rulings, built UNLANDED so a yes lands the same hour (2026-09-21)

Lane `redesign-2026-09`, commit read `2a60406a`. Source: `.planning/audits/2026-09-21-launch-bar/ux-evaluation.md`
gaps 1, 3, 4 (agent; the controller re-opened gaps 1 and 4 in code the same day). Pattern: controller
ruling G-3 (build each pending decision's recommended answer on a side branch; nothing lands without
the founder's quotable words). Branch: `staged/ux-rulings-2026-09-21`, worktree `~/Tithe-staged-ux`.
**Each item is its own commit and its own grant. None is landed by this plan.**

## Gap Audit

### 1. Checklist

| # | Flow step | What exists (cite) | Gap | Severity | Owner |
|---|---|---|---|---|---|
| R1 | A running session, the cover over Home | `RedesignShieldFlow.swift:33` `stayAction: { TitheHaptics.tap() }`; the cover is `.interactiveDismissDisabled(true)` (`HomeView.swift:1896`); the only Release path to `sessionCoverHidden = true` is the cover binding's setter (`HomeView.swift:1828-1831`), which nothing calls because the redesign screen draws no hide control (FD-35, open since 2026-09-12) | The member cannot reach Home, the terms, a habit mark or any tab while a session runs. Breaks the Build 24 ruling that a running session never locks the member out (`HomeView.swift:1821-1825`) | degrades daily use on every session | Task 1; grant "stay focused returns home" |
| R2 | The exit fork, "Take my Tithe" | `TitheKnobConfirm` is drag-only (`SessionLoopControls.swift:399`); its knob is a bare circle (`:392-395`); the commit slider's knob carries `arrow.right` (`:276-281`) | Nothing on the control says drag. A tap does nothing | degrades, on the most consequential screen | Task 2; grant "arrow on the knob"; **a pixel change: pictures first** |
| R3 | First run, the five-screen audit between the deal and sign-in | Order in `OnboardingState.swift:736-803`; `skipAlgorithmAudit()` already jumps to `.signIn` (`:605-614`); the audit is reachable later from Settings (`SettingsView.swift:1053-1100`, agent's citation, *not re-opened*) | About thirty screens before the first shield; five of them are the audit | conversion | Task 3; grant "audit after sign-up" |
| R4 | Home's outstanding card for a gift says "to Future" / "Complete transfer" (`HomeScreen.swift:534,544,741`) | verified by the controller | A false destination on the path App Review is steered to | blocks an honest Review walk | NOT in this plan: the destination line needs a new string (a P-item) and the card reads the obligation surface; it gets its own plan once the founder rules |

### 2. Interaction model (R1, the only multi-step one)

Decision: "Stay focused" keeps its haptic and also dismisses the cover. The member lands on the
running-session Home, whose "View terms" reopens the cover (`HomeView.swift:373,1186`) and whose
"End early" is the existing exit. The session, the shield and the clock are untouched: only the
cover's presentation changes.

```mermaid
sequenceDiagram
    participant M as Member
    participant C as Cover (RedesignShieldFlow)
    participant H as HomeView
    participant E as SessionService (unchanged)
    M->>C: tap "Stay focused"
    C->>C: haptic, dismiss()
    C->>H: cover binding set(false)
    H->>H: phase.isActive, so sessionCoverHidden = true
    H-->>M: running-session Home (tiles, View terms, End early)
    M->>H: "View terms"
    H->>H: sessionCoverHidden = false, cover returns
    E-->>H: phase leaves active, sessionCoverHidden resets (HomeView.swift:1955)
```

```mermaid
stateDiagram-v2
    [*] --> CoverShown: session starts
    CoverShown --> CoverHidden: "Stay focused"
    CoverHidden --> CoverShown: "View terms"
    CoverShown --> ExitChain: "Unlock options" (unchanged)
    CoverHidden --> ExitChain: "End early" on Home (unchanged)
    CoverHidden --> [*]: session ends (flag reset)
    state "Engine" as Eng { [*] --> Active
      Active --> Active: cover shown or hidden, no engine call }
```

### 3. Component and state specification

R1: no new component, token or string. R2: one glyph, `Image(systemName: "arrow.right")`, on the
knob, sized by the SAME metric the commit slider uses, inked with an existing light token that
reads on `TitheDark.confirmKnob` (the implementer reads the slider's metric and picks the token
already used for light ink on dark in this file; no raw hex). R3: no screen added or removed from
the app, only the first-run order.

---

# Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Three independent, reviewed, unlanded commits the founder can convert one by one.

**Architecture:** View-layer edits only, each pinned by a source-scan test in `TitheTests/RedesignDesignLinterTests.swift`, plus labelled before/after captures for the one pixel change.

**Tech Stack:** SwiftUI, XCTest, Xcode 26.2.

**Spec:** the Gap Audit above and `.planning/audits/2026-09-21-launch-bar/ux-evaluation.md`.

## Global Constraints

- Work only in `~/Tithe-staged-ux`. No push, reset, stash, clean, rebase, merge, `checkout --`, no branch switching. Commits end with `Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>`. Never write "founder-approved".
- No new member-facing string, spoken or drawn. No `#if` added (flag sites stay 32). No new files; no project-file edit. `PaywallScreen.swift` untouched.
- Touch no gated file: SettlementService, ConsequenceService, ConsequenceStore, ObligationPolicy, ObligationSurface, DonationService, LinkedAccountStore, FitnessExitDecisionView, ConsequenceRecord, BankConnectionService, WitnessRule, SessionService, SessionPhase, ShieldEnforcementService, LaunchConfigService, Schema*.swift, TitheMigrationPlan, QuizViewModel, HabitRecommendationEngine, SubscriptionService.
- This Mac: `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`; simulator `3B1D3859-0777-4F3F-AFF6-BEE14DA67F54`, text size must read `large`, change no simulator setting; DerivedData `$HOME/Library/Developer/Xcode/DerivedData/tithe-lane-origmac` only; `COMPILATION_CACHE_ENABLE_CACHING=NO`; `pgrep -x xcodebuild` empty before any build, and if not, stop and report.
- FOCUSED: `xcodebuild test -scheme Tithe -destination "platform=iOS Simulator,id=3B1D3859-0777-4F3F-AFF6-BEE14DA67F54" -derivedDataPath "$HOME/Library/Developer/Xcode/DerivedData/tithe-lane-origmac" COMPILATION_CACHE_ENABLE_CACHING=NO -only-testing:TitheTests/RedesignDesignLinterTests`, and the new test's own name must appear in the log.
- Every new test is mutation-verified (apply the named mutant, see the named test fail, revert by inverse edit).

### Task 1: "Stay focused" returns the member to Home (R1)

**Files:** Modify `Tithe/Screens/Redesign/Integration/RedesignShieldFlow.swift`. Test: `TitheTests/RedesignDesignLinterTests.swift`.

- [ ] **Step 1: failing test** (append before the class's closing brace)

```swift
    // MARK: - UX rulings staged 2026-09-21

    /// R1 (FD-35): a running session must not lock the member out of the app. "Stay focused"
    /// keeps its haptic and dismisses the cover. Mutant: remove `dismiss()` from `stayAction`.
    func test_stayFocusedDismissesTheSessionCover() throws {
        let source = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile(
            "Tithe/Screens/Redesign/Integration/RedesignShieldFlow.swift"))
        XCTAssertTrue(source.contains("@Environment(\\.dismiss) private var dismiss"))
        let start = try XCTUnwrap(source.range(of: "stayAction:"))
        let tail = source[start.lowerBound...]
        let end = try XCTUnwrap(tail.range(of: "unlockAction:")).lowerBound
        XCTAssertTrue(tail[..<end].contains("TitheHaptics.tap()"))
        XCTAssertTrue(tail[..<end].contains("dismiss()"))
    }
```

- [ ] **Step 2:** run FOCUSED, the new test fails.
- [ ] **Step 3:** in `RedesignShieldFlow`, add `@Environment(\.dismiss) private var dismiss` under the two `@EnvironmentObject` lines, and change `stayAction: { TitheHaptics.tap() },` to:

```swift
                    // R1 (FD-35, staged 2026-09-21): the haptic stays; the cover steps aside so the
                    // running-session Home is reachable. The binding's setter records the hide
                    // (`HomeView.swift:1828-1831`); "View terms" brings the cover back.
                    stayAction: { TitheHaptics.tap(); dismiss() },
```

  Also correct the file's header comment sentence `"Stay focused" is the shipped no-op with its haptic;` to say it dismisses the cover, dated.
- [ ] **Step 4:** FOCUSED passes. **Step 5:** mutation-verify. **Step 6:** trace and REPORT, by reading code only: (a) that `dismiss()` inside this `fullScreenCover` reaches the `Binding(get:set:)` setter at `HomeView.swift:1828-1831`; (b) what Home shows next and that "View terms" (`HomeView.swift:373,1186`) restores the cover; (c) whether any OTHER presenter mounts `RedesignShieldFlow` (grep), and what `dismiss()` would do there.
- [ ] **Step 7:** commit `feat(session): "Stay focused" steps the cover aside so Home is reachable mid-session (R1, FD-35; STAGED, unlanded)`.

### Task 2: the drag knob carries the slider's arrow (R2)

**Files:** Modify `Tithe/Components/Redesign/SessionLoopControls.swift` (`TitheKnobConfirm`, the knob `Circle` at about `:392-395`). Test: same file as above.

- [ ] **Step 1: failing test**

```swift
    /// R2: the fork's control is drag-only and said nothing about it. It takes the same arrow the
    /// commit slider's knob has. Mutant: remove the overlay from `TitheKnobConfirm`.
    func test_theConfirmKnobCarriesTheSlidersArrow() throws {
        let source = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile(
            "Tithe/Components/Redesign/SessionLoopControls.swift"))
        let start = try XCTUnwrap(source.range(of: "struct TitheKnobConfirm"))
        let body = source[start.lowerBound...]
        let end = try XCTUnwrap(body.range(of: "DragGesture(")).lowerBound
        XCTAssertTrue(body[..<end].contains("Image(systemName: \"arrow.right\")"))
    }
```

- [ ] **Step 2:** FOCUSED fails. **Step 3:** BEFORE editing, capture the `shieldConfirm` fixture screen from a build of the unedited tree: install `…/tithe-lane-origmac/Build/Products/Debug-iphonesimulator/Tithe.app`, `SIMCTL_CHILD_TITHE_SESSION_PHASE=idle xcrun simctl launch --terminate-running-process <id> com.takeyourtithe.tithe --args -titheScreen shieldConfirm`, wait 5 seconds (one plain `sleep 5`, not a loop), `xcrun simctl io <id> screenshot`. Save as `.planning/proposals/2026-09-21-ux-rulings/captures/shieldConfirm-before.png`.
- [ ] **Step 4:** add to the knob `Circle`, between `.frame(...)` and `.padding(.leading, …)`, an `.overlay(Image(systemName: "arrow.right").font(.system(size: <the slider's knobGlyphSize value, added to TitheKnobConfirm.Metrics under the same name>, weight: .regular)).foregroundStyle(<existing light ink token>))`. `.system(size:)` is allowed here: it sizes an SF Symbol. Read `TitheSlideToCommit.Metrics.knobGlyphSize` for the number; pick the light ink the file already uses on a dark fill and say which.
- [ ] **Step 5:** FOCUSED passes; mutation-verify; rebuild; capture `shieldConfirm-after.png` the same way. Write `.planning/proposals/2026-09-21-ux-rulings/README.md` labelling both captures: simulator (iPhone 17, iOS 26.2), Debug, text size large, fixture data.
- [ ] **Step 6:** commit `feat(exit): the drag knob carries the slider's arrow (R2; STAGED, unlanded, pictures in proposals/)`.

### Task 3: the audit moves out of first run (R3)

**Files:** Modify `Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift` (the `.theDeal` case) only if the trace below is clean. Test: same test file.

- [ ] **Step 1, trace first, by reading:** in `OnboardingState.swift`, how `advance()` and `goBack()` compute the neighbour of `.theDeal` and of `.signIn`. **If Back from `.signIn` would land on an audit screen after this change, STOP this task, change nothing, and report what a correct Back would need.** Also list every reader of the audit's answers later in onboarding (grep the audit flow model's outputs): if any later screen needs them, STOP and report.
- [ ] **Step 2:** only if clean: failing pin that the `.theDeal` case's primary action calls `state.skipAlgorithmAudit()`; change that one call; FOCUSED; mutation-verify; commit `feat(onboarding): the audit moves out of first run (R3; STAGED, unlanded)`.

### Close-out (implementer)

Run `RedesignDesignLinterTests`, `RedesignFlagPinTests`, `RedesignSessionLoopFlowPinTests` and the onboarding test classes that mention `theDeal` or `signIn` (grep `TitheTests` for them) once; report executed / failed per class. Do not run the full suite, do not touch `scripts/ship-check.sh`.

## Carried, not settled

R4 (Home's gift card wording, needs a P-item and its own plan). The controller walks Task 1 on the simulator by hand after the build, and sends the founder the R2 pictures before asking for any grant.
