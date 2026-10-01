# Step 3 picture fixes: implementation plan

> **For agentic workers:** REQUIRED SUB-SKILL: use superpowers:subagent-driven-development. Steps use checkbox (`- [ ]`) syntax.

**Goal:** Close her review of the step 3 pictures (register §T addendum 48) on `staged/step3-setup` before "land step 3".

**Architecture:** screen and mapping changes in non-gated files only, plus DEBUG seed corrections so the pictures are true to a real member. No engine change. New member-facing words are numbered P-items, built PROPOSED and brought to her before landing.

**Tech stack:** SwiftUI, XCTest, `simctl` captures (iPhone 17 iOS 26.2, iPhone SE, and iOS 18.6 / 17.5 for any cover change).

**Spec:** her review, verbatim in addendum 48 (lane `ef65c5fd`); the handoff (`design_handoff_tithe_launch/`); the step 3 plan `.planning/plans/2026-09-30-step3-session-loop.md`. The evidence is a read-only trace at `792e5b4e`, spot-checked by the controller: `RedesignSessionLoopMapping.swift:266-273` and `:388-395`, `RedesignTerminalFlow.swift:122-127`, `CommitFlowSessionScreens.swift:411-418, 599-601`, `CopyBank.swift:1897-1898`.

## Gap Audit (founder standing rule, 2026-09-09)

### Checklist (the session loop, S1 to B7)

| # | Her finding | Code today | Kind | Real or fixture | Task |
|---|---|---|---|---|---|
| 1 | S5 on the SE: "End early" and the stake's destination below the fold | `CommitFlowSessionScreens.swift:599-601`: fixed photo 430 and top 374; `:418` `ViewThatFits` falls back to scrolling at 667pt | happy-path gap (ending must always be reachable) | real | T1 |
| 2 | Health unverified shows E8b | `RedesignTerminalFlow.swift:122-127`: there is no Health arm; `SessionService.swift:1473-1483` clears the shield and ends | error state drawn as a settle | real | T2 |
| 3 | S3 refusal: "due", 14pt | `CommitFlowSessionScreens.swift:235-239` `subtitleSmall` (14); `RedesignSessionLoopMapping.swift:147-154` | copy + type | real | T3 |
| 4 | B4 secondary lines 14pt | `ObligationScreens.swift:~259-271` days-left and footnote `subtitleSmall` (14) | type | real | T4 |
| 5 | Light mode | dark-only (`Findings.md:15`, `Playbook.md:19`, ruling 6) | not a gap | n/a | answered, no task |
| 6 | E1 tiles project the full length | `RedesignSessionLoopMapping.swift:266-273` uses `durationMinutes`; plan ruling L7 | wrong source | real (reverses L7) | T5 |
| 7 | E2 "3h still yours" | `SessionSeed.swift:88` `exitPending` has 0 elapsed; the app draws `remainingSeconds` | seed | fixture | T8 |
| 8 | S3 times vs S1 "Now" | S3 start is `reviewStart ?? Date()` (`RedesignSetupFlow.swift:319`); seed anchors 20:00 (`SessionSeed.swift:131-133`) | seed | fixture; a real member sees now to now plus the length | T8 |
| 9 | S2 "your cause" | `SessionSeed.swift:145-147` sets a charity only for `conseqConfirm`; live S2 reads `selectedCharity.name` | seed | fixture | T8 |
| 10 | E7 compound: tracks not paired with labels | `ConsequenceScreens.swift:250-308`: all tracks stacked after the lines | layout | real | T6 |
| 11 | E6 "750 a day" | `RedesignSessionLoopMapping.swift:392-394` bare figure for a single steps goal | copy form | real (her ruling 5) | T7 |
| 12 | B4 Philanthropy "within 7 days" | `CopyBank.swift:1897-1898` static; `RedesignFulfillFlow.swift:162` days-left is Future only | static deadline goes stale (day 5 still says 7) | real | T9 |
| 13 | E4 Future copy vs board | P-128 FINAL by addendum 47 "as the revised plan words it" (plan `:246`, Q13 reason) | none | n/a | answered, no task |

Out of scope, carried as before: Home's schedule-slot app count (`HomeView.swift:957-959`), `SessionService.swift:348` (gated).

### Interaction model: the Health-unverified exit (T2)

```mermaid
sequenceDiagram
  participant M as Member
  participant E6 as E6 Fitness decision
  participant S as SessionService (gated, read only)
  participant T as RedesignTerminalFlow
  M->>E6: Move now
  E6->>S: chooseFitnessEarnBack()
  S->>S: healthReadsVerified == false: clearShields, clearActiveSession, phase = .earlyExit
  S-->>T: phase .earlyExit
  T->>T: fitnessExitTerminal(flag false, no debt, healthUnverified true, target > 0)
  T-->>M: E9 sheet, Health form (P-163, P-164)
  M->>T: Continue
  T->>S: returnToIdle()
```

```mermaid
stateDiagram-v2
  [*] --> E6
  E6 --> EarnBack: Move now, Health verified
  E6 --> Terminal: Move now, Health unverified (shield cleared, nothing minted)
  Terminal --> E9Health: healthUnverified and goal on record
  Terminal --> E9Shield: shieldRestoreFailed
  Terminal --> E8: stored debt
  Terminal --> E8b: otherwise
  E9Health --> Idle: Continue
```

### State matrix and tokens (changed states only)

| Surface | State | Components | Tokens |
|---|---|---|---|
| S5 | any height | photo height `min(430, max(220, H - 384))`; the column; the foot (U3 notice, "End early") pinned to the bottom safe area | `HomeBoardPhoto`, `linkMedium16`; the notice becomes `bodySmall` |
| E9 | Health form | the same sheet as E9 with a title and body passed in; one "Continue" | the title as E9's today; body `bodySmall` 16 |
| S3 | refused | notice line | `bodySmall` 16, ink 75% |
| B4 | all four | days-left and footnote | `bodySmall` 16 |
| E7 | compound | figure + label, its track; each further goal line + its own track; until-line | `bodyLarge` lines, 6pt red track |
| E1 | 0 to 69 s elapsed | tiles and P-157 line hidden when the year projection rounds to 0 h | no zero-value projection |

Interaction rules: no new animation; E9 Health is presented exactly as E9 is (the same sheet, detent and dismissal).

## Global constraints

- No gated file is edited. `SessionService`, `ObligationPolicy` and `WitnessRule` are read only.
- `#if REDESIGN_ENABLED` sites stay 32. No `#if` in `PaywallScreen.swift`.
- New words are P-163 onward, PROPOSED in a doc comment, never in the copy register until her word. Banned words stay banned. "Due" is avoided by her addendum 48.
- New tests go in existing test files. Each fix is pinned by a mutant that dies.
- Text size 100% for every capture; dark only.

## Rulings taken on her behalf (reversible; each is listed for her)

- **R1, the 16px reach (her ruling 4, "to be confirmed").** Every sentence-length line on the step 3 screens moves to `bodySmall` 16:
  - the S1 destination line;
  - the S5 stake destination and the U3 notice;
  - the E4 P-98 notice;
  - the E6 card line;
  - the E8 delivered, days and footnote lines;
  - the B7 note;
  - the S3 refusal;
  - the B4 days-left and footnote.

  Labels stay at the board's scale: the Futura eyebrows and status words at 12, cell keys at 14, and the slider range at 13. They are labels, not lines.
- **R2, E1 at under 70 seconds.** The year projection rounds to 0 h, so the tiles and P-157 line are hidden (no zero-value destinations).
- **R3, S3's clock start.** It stays a clock time, as the board draws S3. S1's "Now" is Q1. They agree to the minute in a live flow; the seed is corrected so the pictures agree.
- **R4, B4 Philanthropy.** A gift sheet states its deadline the way the transfer sheet does: a days-left line under a headline without the number of days (P-165, P-166a to c). The static "within 7 days" goes stale by day 5.

## P-batch (PROPOSED; her word before landing)

| P | Words | Where |
|---|---|---|
| P-124a (redraft; her addendum 48 withdrew "due") | "Move your last Tithe first. Reclaiming starts again once it's moved." | S3 refused, Tithe outstanding |
| P-124b (unchanged draft) | "You are already reclaiming. This can start once that time ends." | S3 refused, an hour already running |
| P-124c (unchanged draft) | "This could not start. Nothing is shielded and nothing moves." | S3 refused, other |
| P-163 | "Apple Health couldn't be read." | E9 Health, title |
| P-164 | "Tithe could not confirm your movement, so your apps are open again. Nothing is carried." | E9 Health, body |
| P-165 | "Give $%@ to %@." | B4 Philanthropy headline (the sheet only; Home keeps its FINAL `giveInstruction`) |
| P-166a / b / c | "%@ days left to give it." / "1 day left to give it." / "Today is the last day to give it." | B4 Philanthropy, the P-60 forms for a gift |

## Tasks

### T1: S5 keeps "End early" on every phone

**Files:** `Tithe/Screens/Redesign/CommitFlowSessionScreens.swift` (ShieldScreen, `Metrics`); tests in `TitheTests/RedesignSessionLoopFlowPinTests.swift`.

- [ ] Write the failing test:

```swift
func test_shieldPhotoGivesWayOnShortPhones() {
    XCTAssertEqual(ShieldScreen.Metrics.photoHeight(forScreenHeight: 874), 430)   // iPhone 17
    XCTAssertEqual(ShieldScreen.Metrics.photoHeight(forScreenHeight: 667), 283)   // iPhone SE
    XCTAssertEqual(ShieldScreen.Metrics.photoHeight(forScreenHeight: 500), 220)   // floor
}
```

Also add a source pin: the foot (`offlineNotice`, `endEarly`) is drawn in `.safeAreaInset(edge: .bottom)`, outside the `ScrollView` fallback.
- [ ] Implement it:

```swift
static func photoHeight(forScreenHeight h: CGFloat) -> CGFloat { min(430, max(220, h - 384)) }
static func contentTop(forScreenHeight h: CGFloat) -> CGFloat { photoHeight(forScreenHeight: h) - 56 }
```

The body reads the height from a `GeometryReader` at the root. The photo and `Spacer().frame(height:)` use those values. The offline notice and "End early" move into `.safeAreaInset(edge: .bottom) { VStack(spacing: 22) { … } }`, so the Q6 swipe key (`ShieldColumnTopKey`) still reads the column's top.
- [ ] Mutants:
  - Put the constant back to 430: the SE row dies.
  - Move "End early" back into the column: the source pin dies.
- [ ] Capture S5 on the iPhone SE and on iPhone 17 (live cover), plus U3 offline on the SE.

### T2: Health unverified goes to E9

**Files:** `Tithe/Screens/Redesign/Integration/RedesignTerminalFlow.swift`, `Tithe/Screens/Redesign/ConsequenceScreens.swift` (`ShieldRestoreFailedSheet`); tests in the existing terminal-flow test class (the `f3-no-e9` home).

- [ ] Failing test:

```swift
XCTAssertEqual(RedesignTerminalFlow.fitnessExitTerminal(shieldRestoreFailed: false, hasStoredDebt: false,
               healthUnverified: true, target: 8000, isDischarged: false), .healthUnverified)
XCTAssertEqual(RedesignTerminalFlow.fitnessExitTerminal(shieldRestoreFailed: false, hasStoredDebt: false,
               healthUnverified: true, target: 0, isDischarged: false), .settled(showsFigure: false))   // no goal: not Health
XCTAssertEqual(RedesignTerminalFlow.fitnessExitTerminal(shieldRestoreFailed: false, hasStoredDebt: true,
               healthUnverified: true, target: 8000, isDischarged: false), .carried)
```

- [ ] Implement it:

```swift
case healthUnverified
static func fitnessExitTerminal(shieldRestoreFailed: Bool, hasStoredDebt: Bool, healthUnverified: Bool,
                                target: Double, isDischarged: Bool) -> FitnessExitTerminal {
    if shieldRestoreFailed { return .shieldRestoreFailed }
    if hasStoredDebt { return .carried }
    if healthUnverified && target > 0 { return .healthUnverified }
    return .settled(showsFigure: target > 0 && isDischarged)
}
```

  - The caller passes `AppGroup.defaults.object(forKey: AppGroup.Keys.healthReadsVerified) as? Bool == false`.
  - `ShieldRestoreFailedSheet` gains `title: String = Copy.title` and `body: String = Copy.body`. The Health arm passes P-163 and P-164, and Continue calls `sessionService.returnToIdle()`.
  - The doc comment at `RedesignTerminalFlow.swift:111-115` gets a dated correction citing addendum 48.
- [ ] Mutants:
  - Delete the Health arm: the first row dies.
  - Drop `target > 0`: the second row dies.
- [ ] Capture E9 Health through a DEBUG seed (`-titheSeedTerminal healthUnverified`, added in `SessionSeed`/the router).

### T3: S3 refusal at 16 without "due"

**Files:** `CommitFlowSessionScreens.swift:235-239`, `RedesignSessionLoopMapping.swift:147-154`; tests in the existing mapping tests.

- [ ] Test: `startRefusalNotice(.obligationOutstanding)` equals P-124a's new words and contains no "due". A source pin: the notice uses `TitheTypography.bodySmall` and `.titheLineBox(.bodySmall)`.
- [ ] Implement it: add a new constant `Copy.startRefusalOutstanding` (P-124a, PROPOSED). Home's `CopyBank.Obligation.refusalNotice` is untouched; it is a separate surface.
- [ ] Mutants:
  - Point the mapping back at `CopyBank.Obligation.refusalNotice`: the test dies.
  - Put the font back to `subtitleSmall`: the pin dies.

### T4: sentence lines at 16 (R1)

**Files:**
- `ObligationScreens.swift` (B4 days-left and footnote, the B7 note);
- `SessionSetupScreen.swift:510` (S1 destination);
- `CommitFlowSessionScreens.swift` (S5 stake destination, U3 notice);
- `ConsequenceScreens.swift` (E4 P-98 notice, E8 delivered, days and footnote lines);
- `SessionExitScreens.swift:312` (E6 card line).

- [ ] Test: one source-scan pin over those call sites asserting `bodySmall` (line box to match). A second pin asserts that no step 3 sentence line uses `subtitleSmall`, `subtitleSmall13` or `Handoff.body`.
- [ ] Implement it: swap each token and its `titheLineBox` role. Nothing else changes.
- [ ] Mutant: revert B4's footnote: the pin dies.
- [ ] Captures: B4 (all four), S1, S5, E4, E6, E8, B7. Check for clipping at 100%.

### T5: E1 projects the hero figure

**Files:** `RedesignSessionLoopMapping.swift:266-273`, `RedesignExitChain.swift:23` (call site), `RedesignSessionLoopMappingTests.swift:118-141`, `RedesignSessionLoopFlowPinTests.swift:~1210`, the `ScreenFixtures` commitUnlock labels.

- [ ] Test: 38 minutes elapsed on a 120-minute hour gives 38m / 2h 32m / 32h 56m, with `yearHours` "32". 60 seconds elapsed gives nil tiles (R2). The L7 assertion (`XCTAssertNotEqual(labels.month, fmtDur(38*60*4))`) is replaced with a dated note citing addendum 48.
- [ ] Implement it:

```swift
static func unlockLabels(elapsedSeconds: Int) -> UnlockLabels {
    let reclaimed = max(0, elapsedSeconds)
    let yearSeconds = reclaimed * 52
    let hidesProjection = yearSeconds / secondsPerHour == 0
    return UnlockLabels(reclaimed: TitheType.fmtDur(reclaimed),
                        month: hidesProjection ? nil : TitheType.fmtDur(reclaimed * 4),
                        year: hidesProjection ? nil : TitheType.fmtDur(yearSeconds),
                        yearHours: hidesProjection ? nil : String(yearSeconds / secondsPerHour))
}
```

`UnlockLabels.month/year/yearHours` become optional. E1 draws the tiles row and the P-157 line only when they are non-nil.
- [ ] Mutants:
  - Put `durationMinutes` back: the 38m row dies.
  - Remove the zero guard: the 60 s row dies.

### T6: E7 pairs each track with its goal

**Files:** `ConsequenceScreens.swift:250-308`, `RedesignSessionLoopMapping.swift:440-478`, `RedesignExitChain.swift:~110`, `Tithe/Debug/DebugScreenRouter.swift:~758`, tests.

- [ ] Test: for a compound goal with both short, `earnBackLabels(...).goals` is `[(line: nil, fraction: 0.4), (line: "20 min to go", fraction: 0.33)]`. The hero's line is its figure label. A source pin: the view draws each goal's track right after its own line, in one `ForEach(goals)`.
- [ ] Implement it: replace `otherGoals: [String]` and `fractions: [Double]` with `goals: [EarnBackGoal]`, where `struct EarnBackGoal: Equatable { let line: String?; let fraction: Double }`. The view order is:
  1. the eyebrow;
  2. the figure and label;
  3. for each goal: its line, then its track;
  4. the until-line.
- [ ] Mutant: draw all tracks after all lines: the pin dies.

### T7: E6 per-day carries its unit (her ruling 5)

**Files:** `RedesignSessionLoopMapping.swift:390-395`, `RedesignSessionLoopMappingTests.swift:287, 354`.

- [ ] Test: a single steps goal gives "2,400 steps a day for the next 2 days."
- [ ] Implement it:

```swift
let perDayFigures: [String] = short.map { c in
    LedgerNarrative.movementPhrase(goalType: c.type, amount: fitnessCarryPerDay(target: c.target, current: c.current))
}
```

- [ ] Mutant: put the single-steps special case back: the test dies.

### T8: seeds tell the truth

**File:** `Tithe/Debug/SessionSeed.swift`.

- [ ] Changes:
  - `exitPending` elapsed 38 × 60, remaining 82 × 60.
  - `commitPaths`, `commitReview` and any Philanthropy-path seed set `selectedCharity` to the seed's `charityName`.
  - The setup-to-review seeds share one anchor, so S3's end equals S1's "Ends".
- [ ] Test: the existing seed tests assert that `exitPending` elapsed plus remaining equals the length, and that `commitPaths` has a charity name.
- [ ] DEBUG only. No release code changes.

### T9: B4 Philanthropy's deadline as a days-left line (R4)

**Files:** `RedesignObligationMapping.swift` (the `.cause` headline, a gift form of `WindowDisclosureCopy`), `RedesignFulfillFlow.swift:162` (pass `windowLabel` for `.cause`), tests.

- [ ] Test:
  - The `.cause` headline is `"Give $25 to American Red Cross."`.
  - The gift window labels read "6 days left to give it." / "1 day left to give it." / "Today is the last day to give it.", at the same boundaries as P-60's table test.
  - Home's `giveInstruction` is unchanged.
- [ ] Implement it: a `GiftWindowDisclosureCopy` beside `WindowDisclosureCopy`, with P-166a to c PROPOSED. `windowLabel` chooses by method, and reads `ObligationPolicy.windowCloses(for:)` (read only).
- [ ] Mutant: pass `nil` for `.cause` again: the label test dies.

### T11 (added 2026-09-30, from fix round C): covers and sheets obey the 100% text cap

**Finding (verified):** the founder's cap (ruling 2026-09-19, "i want to cap text at 100%") is applied only at the root (`Tithe/TitheApp.swift:1354`, `.dynamicTypeSize(...DynamicTypeSize.large)`). The batch B capture `captures/fix-b/U3 S5 offline iPhone SE AX5.png` shows the S5 cover drawn at AX5, so presented content does not inherit the cap. `git grep -nE '\.(fullScreenCover|sheet)\(' -- Tithe` finds 56 presenters across 28 files.

**Gap Audit row:** every presented surface (session covers S1 to S6, the exit chain E1 to E9, B4, B7, the onboarding and paywall sheets, Settings sheets) can render above 100% and break the layouts the boards draw at 100%. Error state: none new. Recovery: none needed. No new screen or state.

**Files:** `Tithe/Design/TitheDesignSystem.swift` (one modifier), every file with a presenter, `Tithe/TitheApp.swift:1354`; tests in `TitheTests/RedesignSessionLoopFlowPinTests.swift`.

- [ ] Test (source scan): for every file under `Tithe/` (excluding `Tithe/Debug/`), the number of `.titheTypeCeiling()` calls is at least the number of `.fullScreenCover(` plus `.sheet(` presenters. A second test checks that the root keeps the ceiling. Mutant: remove the modifier from the S5 cover's content, and the scan for `HomeView.swift` dies.
- [ ] Implement it:

```swift
extension View {
    /// The founder's text-size ceiling (ruling 2026-09-19: "i want to cap text at 100%").
    /// Presented content (sheets, full-screen covers) does not inherit the root's
    /// environment cap, so every presenter's content applies it too.
    func titheTypeCeiling() -> some View { dynamicTypeSize(...DynamicTypeSize.large) }
}
```

  - Replace the root `.dynamicTypeSize(...DynamicTypeSize.large)` with `.titheTypeCeiling()`.
  - Append `.titheTypeCeiling()` to the content view of every `.fullScreenCover` and `.sheet` closure.
  - Leave the four legacy `...accessibility2` caps in place. They narrow nothing under the root cap.
- [ ] Captures: S5 offline on the iPhone SE at AX5, plus B4 linked and E4 at AX5, all drawn as at 100%. Then set the size back to `large`.

### T10: gate, pictures, ledger

- [ ] Full suite on the branch, flags 32, no gated file in `git diff 792e5b4e..HEAD`.
- [ ] Ship check under the gate lock; floor up by the new test count, in its own `chore(gate)` commit.
- [ ] Retake every picture the tasks touch with `final/capture.sh`, plus E9 Health. Rebuild the sheets. Update the README "For her word" section with P-124a to c, P-163 to P-166 and R1 to R4.
- [ ] STATUS and `.continue-here.md`, stamped. Nothing lands before "land step 3".

## Self-review

- Every item of addendum 48 has a task or a stated answer (light mode, E4 copy).
- Every code step carries code, and every test has a mutant.
- No gated file is edited.
- New words are numbered and PROPOSED.
- Type names are consistent: `EarnBackGoal`, `fitnessExitTerminal(...healthUnverified:...)`, `photoHeight(forScreenHeight:)`, `unlockLabels(elapsedSeconds:)`.
