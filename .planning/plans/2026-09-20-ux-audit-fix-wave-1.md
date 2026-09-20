# UX audit fix wave 1 — the fixes that need no ruling

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:subagent-driven-development. One
> implementer, one batch (small, same-shape edits), one task review, then land.

**Goal:** close the usability findings from `.planning/audits/2026-09-20-ux-heuristic-audit/`
that are safe inside the freeze: no new member-facing string, no gated file, and no pixel a member
would notice at rest.

**Spec:** the audit README (rows U-2, U-3, U-5, U-6, U-7) and the evaluators' rows D11, D12, D13,
D14 / B-23, D15, D18. Founder instruction that produced the audit, 2026-09-20: "run a holistic
audit across Tithe's interface to ensure it follows UX design best practices". The audit's own
"Proposed order of work", group 1, is this plan. Groups 2 to 4 are NOT in this plan.

## Gap Audit (scaled to a batch of point fixes)

**1. Checklist.** Each row: the gap, the evidence, the state after.

| Item | Gap (what a member meets) | Evidence (read it before editing; line numbers drift) | After |
|---|---|---|---|
| U-2 | Back arrow on the path-choice screen does nothing | `ForkScreen.swift:73,114`; `RedesignOnboardingContainerView.swift:70-71` builds it with no `backAction`; neighbours pass `{ state.goBack() }` (`:73-74`) | The arrow goes back |
| U-3 | "End early" / "View terms" on the running-session Home are ~23pt tall | `HomeScreen.swift:607-630`: `.padding(.vertical, Metrics.quietLinkVerticalPadding)` sits on the enclosing `HStack`, outside both `Button`s | Each button's hit area is at least 44pt; the drawn text does not move |
| U-5 | A habit mark on Clarity fails silently | `RedesignClarityTab.swift:236-245` (`catch` logs and reloads) vs `RedesignHabitsFlow.swift:465-473` (sets the unreadable state) | Clarity raises its own existing unreadable state on a failed write |
| U-6 | Slide to commit does nothing if the app selection is empty | `RedesignSetupFlow.swift` `attemptCommit()` `case .chooseApps:` logs only; `SetupFlowView.swift` the same | The app picker opens (the FD-103(a) answer, already ruled for the terms screen) |
| U-7 | VoiceOver is not told which path is selected on the commit step | `SessionLoopContentBlocks.swift:424-438`: label only, no trait | `.accessibilityAddTraits(isSelected ? .isSelected : [])`. The visible micro-label is NOT in this plan (needs a string) |
| D11 | Quiet text buttons have no pressed look | `AuditContentBlocks.swift:42-58` (`TitheQuietTextButton`), `SessionExitScreens.swift:412-426` (`TitheQuietLink`); the pill's treatment is `TithePillButton.swift:177-206` | Same pressed treatment as the pill, Reduce-Motion-wrapped |
| D12 | `TitheQuietTextButton` looks identical when disabled | same file; `PaywallScreen.swift` "Restore purchases" uses `.disabled` | Reads `\.isEnabled`; disabled ink drops to the existing faint rung |
| D13 | The link flow hides its secondary control while requesting, so the layout jumps | `RedesignLinkFlow.swift:85,99,108`; `LinkCheckingScreen.swift:77-79` | The control stays in the tree, disabled (needs D12) |
| D14 / B-23 | Four back controls under 44pt | `CommitFlowSessionScreens.swift:154,157,334,617`; `ShieldPhaseScreens.swift:205` | Hit area 44pt; the 20pt glyph does not move |
| D15 | The paywall's two legal links touch (0pt apart) | `PaywallScreen.swift` `legalLinksRow`: `HStack(spacing: 0)` | At least 8pt between the two hit areas with NO visible movement (each button carries 18pt horizontal padding: separate the hit shapes, not the glyphs); if the text must move, stop and report |
| D18 | One transition ignores Reduce Motion | `RedesignHabitsFlow.swift:139` | Wrapped in `TitheAnimation.motion(_:reduceMotion:)` |

**2. Async / multi-step gaps.** Two items touch a flow:

```mermaid
stateDiagram-v2
    [*] --> Review
    Review --> Commit: slide
    Commit --> Started: gate == .begin
    Commit --> HealthCover: gate == .connectHealth
    Commit --> Picker: gate == .chooseApps (U-6, NEW)
    Commit --> Review: gate == .screenTimeGate (logged, ruled gap)
    Picker --> Review: selection made or cancelled
```

```mermaid
sequenceDiagram
    participant M as Member
    participant C as Clarity tab
    participant H as HabitsService
    M->>C: tap a habit mark
    C->>H: write today's mark
    alt write succeeds
        H-->>C: ok
        C-->>M: mark shown, haptic
    else write throws (U-5, NEW)
        H-->>C: error
        C-->>M: Clarity's existing unreadable state, "Try again"
    end
```

Recommended UX decision for U-6: reuse the picker presentation the terms screen already has; the
member returns to Review and slides again. For U-5: the unreadable state, not a toast (the house
has no toast), exactly as the Habits flow does.

**3. Missing screens or states.** None is added. Component states added: `pressed` and `disabled`
on the two quiet text primitives, using existing tokens (`TitheOpacity`, the pill's brightness
settle). No new token.

## Global Constraints

- NEVER edit: SettlementService, ConsequenceService, ConsequenceStore, ObligationPolicy,
  ObligationSurface, DonationService, LinkedAccountStore, FitnessExitDecisionView,
  ConsequenceRecord, BankConnectionService, WitnessRule, SessionService, SessionPhase,
  ShieldEnforcementService, LaunchConfigService, Schema*.swift, TitheMigrationPlan, QuizViewModel,
  HabitRecommendationEngine, SubscriptionService.
- No member-facing string added, changed or removed.
- No `#if` in `PaywallScreen.swift` (standing pin). `REDESIGN_ENABLED` flag sites in `Tithe/` stay
  32, counted with `^\s*#if REDESIGN_ENABLED`.
- No project-file edit, no `xcodeproj` gem: new tests go into EXISTING test files.
- Pixel rule: a screen AT REST must be byte-identical before and after for U-2, U-3, U-7, D14,
  D15, D18 (prove with `cmp` on the fixture captures: `fork`, `homeActive`, `commitPaths`,
  `commitReview`, `commitUnlock`, `shieldConfirm`, `paywall`). D11 changes only the pressed frame;
  D12 / D13 change only disabled frames: capture those two (paywall "Restore purchases" disabled;
  `linkChecking` while requesting) and label them for the founder.
- The 44pt lint (`RedesignDesignLinterTests`, `RedesignSourceScan.frames(in:)`) must still pass,
  and its allow-list may only shrink: remove every entry this plan makes unnecessary.
- TDD; one named mutant per behaviour, run once. Source scans go through
  `RedesignSourceScan.codeOnly`. Floor is 2723.

## Task 1 (the only task): the batch

Files: as cited in the checklist, plus the matching existing test files
(`RedesignDesignLinterTests.swift`, `RedesignOnboardingContainerPinTests.swift`,
`RedesignSessionLoopFlowPinTests.swift`, `PaywallTermsLinksTests.swift`, the Clarity tab's and the
link flow's existing pin files: find them with `grep -l`).

For each item, in this order (U-2, U-3, D14, D15, U-7, D18, D12, D11, D13, U-5, U-6):
- [ ] Open the cited code. If the evidence is wrong, stop that item and report; do not improvise.
- [ ] Write the failing test. Behavioural where a pure function exists or can be extracted in a
      few lines; otherwise a `codeOnly` source pin plus the lint.
- [ ] Watch it fail for the right reason.
- [ ] Make the smallest change.
- [ ] Run the item's test class; confirm it executed more than 0 tests.
- [ ] Run the named mutant once; confirm the named test dies; restore.
- [ ] Commit the item on its own, conventional message in the repo's style.

Mutants: U-2 drop the `backAction:` argument; U-3 move the padding back onto the row; D14 set one
target back to 42; D15 restore `spacing: 0` with touching hit shapes; U-7 drop the trait; D18
unwrap the animation; D12 ignore `isEnabled`; D11 remove the pressed branch; D13 re-hide the
control; U-5 swallow the error again; U-6 log-only again.

Finish: full suite once (exact counts), the `cmp` table, the two labelled captures, a report at
`.superpowers/sdd/2026-09-20-ux-audit-fix-wave-1/task-1-report.md`.

## Not in this plan (needs the founder)

Audit group 2 (pixels move: U-1, U-4, U-8, U-9, D16, D17, D25) is drawn first. Group 3 (U-10 to
U-14 and the held items) needs strings, a design ruling, or a money-path proposal. Group 4 is after
submission.
