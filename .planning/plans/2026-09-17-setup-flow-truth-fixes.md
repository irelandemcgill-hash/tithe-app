# Setup-flow truth fixes — implementation plan

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:subagent-driven-development.

**Goal:** the three defects from the build-29 device pass that block honest testing of the session loop, fixed small, ahead of the setup-flow redesign (FD-104) that will later reshape these screens.

**Why now and not with FD-104:** FD-104 starts with a founder draw and is weeks out. Until then every first Fitness review says the member has no goal, the path panels name a brokerage the member never linked, and the terms screen draws a switcher that does nothing. Each fix is a few lines on the current screens and survives the redesign as data plumbing.

**Spec:** `.planning/QA-FINDINGS-BUILD29.md` F-20, F-12, F-16 (corrected). Register: FD-107, FD-97's F-12 note, FD-101/FD-102.

## Global Constraints

- The nine money-path files untouched. `ConsequenceRecord.persist` keeps writing the App Group keys at session start; this plan stops the review from READING those keys before a session exists. `SessionService.swift`, `SessionPhase.swift`, `ShieldEnforcementService.swift`, `Schema*.swift` untouched.
- **No new member-facing string.** Every value this plan draws already exists: the linked destination's display name and the destination label (`SessionSetupView.swift:141-147`), `LedgerNarrative.movementPhrase` for the goal in native units, the charity's name and the shipped `"your chosen cause"` fallback (`:144`), the shipped `"Apple Health"` fallback (`:146`).
- Every `#if REDESIGN_ENABLED` keeps a bare `#else`; no new site expected (all three changes sit inside the redesign's own integration files or on the shipped terms screen's data, which both routes share).
- Fixture byte-identity: `commitPaths`, `commitReview`, `sessionSetup` and the seeded terms capture `cmp` identical *(corrected 2026-09-17 after Task 1 fix round 1: the seeded `sessionSetup` capture differs from itself across two captures of one binary because its "Ends <time>" row reads the live clock, rows 496–509pt; it is a regression gate by inspection, not a `cmp` gate. `commitReview-seeded` showed 2 sub-pixel differences on one capture and 0 on a second; treat a single-capture miss as a re-capture, not a failure)* — every new parameter defaults to today's behaviour. The LIVE captures change and are the deliverable: a Fitness review naming the goal, panels naming the member's own destinations.
- Pins guard call sites (R-3-F3); one named mutant per pin, killed by name with zero build failures, one file per mutant; harness verify/clean lines teed into each log.

---

## Gap Audit

**Happy path:** terms → paths → review → start. The member's choices on the terms screen (path, amount or goal, apps, time) are what the review must state and what the panels must name.

1. **The review reads the wrong source.** `RedesignSetupFlow.reviewCells` (`:80-90`) reads `SessionService.fitnessProgressSnapshot(AppGroup.defaults)` and `AppGroup.Keys.fitnessGoalType`, written only by `ConsequenceRecord.persist` at session start. Before the first session: nil type, 0 target → `movementPhrase(goalType: nil, amount: 0)` → **"0 goal"**. On later sessions: the *previous* session's goal. **Decision:** the terms screen hands its chosen goal to the flow model when the member continues; the review reads the model; the App Group is never read before a session exists.
2. **The panels are prototype literals on a live surface.** `CommitPathsScreen.Copy.destination(for:)` (`CommitFlowSessionScreens.swift:115-120`) returns "Vanguard brokerage" / "10,000 steps" / "Direct Relief" and the init (`:46-48`) has no way to pass anything else. **Decision:** an optional `destinations` parameter, nil on the fixture route (prototype literals, byte-identical), the member's own values on the live route.
3. **The path pill draws a switcher that does not exist.** `SessionSetupView.swift:329-345`: static text plus a chevron, no handler, by a ruling made before `CommitPathsScreen` existed. **Decision:** the pill presents `CommitPathsScreen`; `pickAction` writes `onboardingState.selectedMethod` (the same write the legacy Settings switcher makes, `SettingsView.swift:554-979`) and dismisses; the terms screen re-derives its path-dependent rows. The alternative, removing the chevron, is rejected: FD-102 wants exactly this route, and a member changing their mind on the terms screen is the normal case.
4. **State-machine note for FD-97.** If paths later move before the terms, Task 3's presentation becomes the way BACK to that step rather than the way to it; the data flow in Tasks 1 and 2 is unchanged by the reorder. Nothing here pre-empts FD-104.
5. **A goal chosen then path changed.** If the member sets a Fitness goal, then switches to Future on the pill, the model's chosen goal must be cleared or ignored: the review reads the goal only when `selectedMethod == .wellbeing`. Pinned.

---

## Task 1: the review states the goal the member just chose (F-20, FD-107)

**Files:** `Tithe/Screens/SetupFlowView.swift` (`SetupFlowModel`, `:13-27`), `Tithe/Screens/SessionSetupView.swift` (`onContinue` at `:48`, `beginSession` at `:640-652`), `Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift` (`:38`, `:80-90`); tests `TitheTests/RedesignSessionLoopMappingTests.swift` (or the pin file the survey names).

- [ ] **Step 1, failing pin.** `SetupFlowModel` carries `chosenGoal: (type: FitnessGoalType, target: Double)?`; `RedesignSetupFlow.reviewCells` passes `flow.chosenGoal` when the method is `.wellbeing` and reads the App Group only when it is nil. Pin: a review built with a chosen goal of `(.steps, 5000)` and EMPTY App Group defaults yields a TITHE cell of "5,000 steps"; a second pin: with the method `.future` and a stale chosen goal, the TITHE cell is the dollar amount. Expect red.
- [ ] **Step 2.** `SessionSetupView` gains `var onGoalChosen: ((FitnessGoalType, Double) -> Void)?`, called in `beginSession` just before `onContinue` with `(fitnessUnit, currentFitnessTarget(for: fitnessUnit))` on the Fitness path only (the shipped `onContinue == nil` branch is untouched, so the Release route is byte-identical in behaviour). `RedesignSetupFlow` passes `onGoalChosen: { flow.chosenGoal = ($0, $1) }`.
- [ ] **Step 3.** Green; then the mutants: (a) drop the `chosenGoal` read in `reviewCells` (pin 1 red), (b) drop the method guard (pin 2 red).
- [ ] **Step 4.** Live capture: a Fitness session at a seeded goal reaches the review; the TITHE row reads the goal in native units. Fixture `commitReview` `cmp` identical.
- [ ] **Step 5.** Commit `fix(redesign): the review states the goal the member just chose, never the App Group's last session (device pass F-20)`.

## Task 2: the panels name the member's own destinations (F-12)

**Files:** `Tithe/Screens/Redesign/CommitFlowSessionScreens.swift` (`CommitPathsScreen`, `:46-48`, `:115-120`), `Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift` (`:42`), `Tithe/Screens/Redesign/Integration/RedesignSessionLoopMapping.swift` (a `pathDestinations(...)` mapping); pins in the session-loop pin file.

- [ ] **Step 1, failing pin.** `RedesignSessionLoopMapping.pathDestinations(linkedDestinationName:destinationLabel:goalType:goalTarget:charityName:)` returns `[RedesignOnboardingPath: String]` composed only from shipped values and the shipped fallbacks named in Global Constraints. Pins: Future = the linked account's display name when present, else the destination label; Fitness = `movementPhrase` of the goal when present, else "Apple Health"; Philanthropy = the charity's name, else "your chosen cause". Expect red.
- [ ] **Step 2.** `CommitPathsScreen` gains `var destinations: [RedesignOnboardingPath: String]? = nil` and draws `destinations?[path] ?? Copy.destination(for: path)`. `RedesignSetupFlow.swift:42` passes the mapping from `onboardingState` and the model's chosen goal (Task 1). The debug router (`DebugScreenRouter.swift:611`) passes nothing.
- [ ] **Step 3.** Pin the live mount passes `destinations:` (call-site pin, R-3-F3); mutant: drop the argument. Pin the screen never draws a `Copy.destination` literal when `destinations` is non-nil; mutant: swap the `??` order.
- [ ] **Step 4.** `commitPaths` fixture `cmp` identical; live capture with the founder's state shape (a linked savings account, a step goal, a charity) shows the member's own three lines.
- [ ] **Step 5.** Commit `fix(redesign): the path panels name the member's own destinations, not the prototype's (device pass F-12)`.

## Task 3: the path pill opens the path chooser (F-16 corrected; FD-101 + FD-102)

**Files:** `Tithe/Screens/SessionSetupView.swift` (`:329-345`), `Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift`; pins in the session-loop pin file.

- [ ] **Step 1, failing pin.** The pill is a `Button` whose action presents the path chooser, with `accessibilityLabel` naming the current path and the hint that it changes the path (shipped strings only; if none exists, the pill's label is the path name and no hint is added). Expect red.
- [ ] **Step 2.** The presentation: `CommitPathsScreen(selected: current, destinations: <Task 2's mapping>, backAction: dismiss, pickAction: { onboardingState.selectedMethod = $0.titheMethod; dismiss })` as a full-screen cover under `#if REDESIGN_ENABLED` inside the terms screen's existing flag site if one exists, else its own with a bare `#else` (count pin arithmetic stated). The shipped route keeps the static pill: the chevron stays decorative there until plan 9 retires the Settings switcher.
- [ ] **Step 3.** Mutants: remove the presentation (pin red); make the pick not write `selectedMethod` (a second pin on the write, red).
- [ ] **Step 4.** Captures: the terms screen before and after the tap; the chooser; the terms screen re-rendered for the new path (Fitness → the goal slider; Future → dollars).
- [ ] **Step 5.** Commit `fix(redesign): the terms screen's path pill opens the path chooser it always implied (device pass F-16)`.

## Task 4: gates and registers

- [ ] Full suite on the erased lane sim; floor from 2402 to the new executed total, own `chore(gate):` commit; ship check with defaults, PASS.
- [ ] `.planning/QA-FINDINGS-BUILD29.md`: F-20, F-12, F-16 marked fixed with the commits. Register rows FD-107, FD-101/102 closed; FD-97 and FD-104 note the data flow they inherit. STATUS and `.continue-here.md` stamped.

## Self-review

- Three defects, three tasks, each independently testable and reviewable.
- No string minted: every drawn value is an existing shipped string or the member's own data.
- The money-path writer (`ConsequenceRecord.persist`) is read about, never edited; the review simply stops reading its keys too early.
- FD-104 is not pre-empted: these are data-flow fixes the redesign inherits.
