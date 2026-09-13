# Task 1 Report: Home refreshes when the consequence is confirmed (must-fix 17)

## What I implemented

1. `Tithe/Screens/Redesign/Integration/RedesignTerminalFlow.swift` — added
   `static func refreshesHome(consequencePhase: ConsequencePhase) -> Bool`, a pure predicate that
   returns `true` only for `.confirmed(_)`, alongside the existing `presentsCover` /
   `autoReturnsToIdle` predicates (ruling L9's pattern), with the doc comment from the brief
   verbatim.

2. `Tithe/Screens/Home/HomeView.swift`:
   - After `@EnvironmentObject var settlementService: SettlementService` (line 106), added a new
     flag site: `@EnvironmentObject var consequenceService: ConsequenceService` under
     `#if REDESIGN_ENABLED`, with a bare `#else` carrying only a comment (Release keeps its
     shipped behavior — Done already refreshes after the append).
   - After the `sessionService.phase` `.onChange` (was `:728-730`, now `:734-736`), added a new
     flag site: `.onChange(of: consequenceService.consequencePhase) { _, newPhase in if
     RedesignTerminalFlow.refreshesHome(consequencePhase: newPhase) { refresh() } }` under
     `#if REDESIGN_ENABLED`, with a bare `#else`/`#endif`.

3. `TitheTests/RedesignSessionLoopFlowPinTests.swift` — added
   `test_homeRefreshesExactlyWhenTheConsequenceIsConfirmed` (the predicate table) and
   `test_homeObservesTheConsequencePhaseUnderTheFlagOnly` (the source-scan pin, using
   `RedesignSourceScan.sourceFile` / `.codeOnly`), verbatim from the brief, placed after the
   existing L9 predicate test (`test_aMoneyEarlyExitPresentsNoCoverAndReturnsToIdleWhileEveryOtherTerminalPresents`).

4. `TitheTests/RedesignHomeFlowPinTests.swift` — changed
   `test_homeViewFlagSitesEachCarryAReleaseBranch`'s expected count from 9 to 11, with the comment
   "Fix plan 17/19: the consequence-service environment object and its observer."

## What I tested and results

### TDD evidence

**RED** — before implementing `refreshesHome`:
```
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
xcodebuild test -project Tithe.xcodeproj -scheme Tithe \
  -destination 'id=21BBED78-8619-4DEC-863D-BC0822AC0764' \
  -derivedDataPath "$HOME/Library/Developer/Xcode/DerivedData/tithe-redesign-p3" \
  COMPILATION_CACHE_ENABLE_CACHING=NO \
  -only-testing:TitheTests/RedesignSessionLoopFlowPinTests \
  -only-testing:TitheTests/RedesignHomeFlowPinTests
```
Output (compile failure, as expected — the tests were added before the production code):
```
.../RedesignSessionLoopFlowPinTests.swift:128:44: error: type 'RedesignTerminalFlow' has no member 'refreshesHome'
... (6 such errors, one per assertion line)
** TEST FAILED **
```
This is exactly the brief's expected RED ("no member 'refreshesHome'"); the count assertion
(9 vs 11) was not separately observed at this step because the build failed first, which is the
stronger and equally valid RED signal.

**GREEN** — after implementing `refreshesHome` and wiring `HomeView`:
```
(same command)
```
Output (tail):
```
Executed 3 tests, with 0 failures (0 unexpected) in 0.008 (0.009) seconds     [RedesignHomeFlowPinTests]
Executed 13 tests, with 0 failures (0 unexpected) in 0.033 (0.036) seconds    [RedesignSessionLoopFlowPinTests]
Executed 16 tests, with 0 failures (0 unexpected) in 0.041 (0.045) seconds
** TEST SUCCEEDED **
```
Both new tests (`test_homeRefreshesExactlyWhenTheConsequenceIsConfirmed`,
`test_homeObservesTheConsequencePhaseUnderTheFlagOnly`) passed, as did the updated count test and
all 13 pre-existing `RedesignSessionLoopFlowPinTests`.

### Debug build

```
xcodebuild build -project Tithe.xcodeproj -scheme Tithe \
  -destination 'id=21BBED78-8619-4DEC-863D-BC0822AC0764' \
  -derivedDataPath "$HOME/Library/Developer/Xcode/DerivedData/tithe-redesign-p3" \
  COMPILATION_CACHE_ENABLE_CACHING=NO
```
`** BUILD SUCCEEDED **` (run twice: once right after implementation, once again after the mutant
round restored the code, to confirm the final state builds clean).

### Mutants

**Mutant (a):** `refreshesHome` returns `false` for `.confirmed` (changed `return true` to
`return false` in the `if case .confirmed` branch).
Ran the focused classes: failed exactly `test_homeRefreshesExactlyWhenTheConsequenceIsConfirmed`
(both its `.confirmed(.owed)` and `.confirmed(.completed)` assertions), no other test affected —
13/16 remaining tests still passed (`Executed 16 tests, with 2 failures`). Restored by inverse
edit (`return false` back to `return true`).

**Mutant (b):** moved the `.onChange(of: consequenceService.consequencePhase)` block outside its
`#if REDESIGN_ENABLED` / `#else` / `#endif` wrapper (kept the `@EnvironmentObject` declaration
flagged, only unwrapped the observer).
Ran the focused classes plus `RedesignFlagPinTests`: failed
`test_homeObservesTheConsequencePhaseUnderTheFlagOnly` (the source pin — "sits inside a
REDESIGN_ENABLED block" assertion), as the brief predicts. It also failed
`test_homeViewFlagSitesEachCarryAReleaseBranch` (count dropped 11→10) as a direct, correct
consequence of removing one `#if REDESIGN_ENABLED` occurrence from the file — the brief's own
parenthetical for this mutant already anticipates more than one test reacting
("the source pin, and `RedesignFlagPinTests` if run"). `RedesignFlagPinTests` itself still passed
(it only checks that every `#if REDESIGN_ENABLED` has a bare `#else`, which remained true).
Restored by inverse edit (re-wrapped the observer in `#if REDESIGN_ENABLED` / `#else` / `#endif`).

**Final re-run after both restores:**
```
Executed 2 tests  [RedesignFlagPinTests]      — 0 failures
Executed 3 tests  [RedesignHomeFlowPinTests]  — 0 failures
Executed 13 tests [RedesignSessionLoopFlowPinTests] — 0 failures
Executed 18 tests, with 0 failures (0 unexpected)
** TEST SUCCEEDED **
```
Final Debug build re-run: `** BUILD SUCCEEDED **`.

## Files changed

- `Tithe/Screens/Home/HomeView.swift`
- `Tithe/Screens/Redesign/Integration/RedesignTerminalFlow.swift`
- `TitheTests/RedesignHomeFlowPinTests.swift`
- `TitheTests/RedesignSessionLoopFlowPinTests.swift`

Commit: `3824374 fix(redesign): Home refreshes when the consequence is confirmed (must-fix 17, the L9 refresh race)`

## The `HomeView(` grep result

```
Tithe/TitheApp.swift:550:                    HomeView(healthKit: healthKitService)
Tithe/TitheApp.swift:571:                    ClarityHomeView()          (unrelated type, substring match on "HomeView")
Tithe/Screens/Home/HomeView.swift:764:                ClarityHomeView() (unrelated type)
Tithe/Screens/Home/HomeView.swift:1603:        HomeView(healthKit: HealthKitService())   (SwiftUI #Preview)
```

Only two real `HomeView(` construction sites: the live app root (`TitheApp.swift:550`) and the
Xcode preview (`HomeView.swift:1603`). The live site is inside `TitheTabShell`, and the
`.environmentObject(consequenceService)` modifier (`TitheApp.swift:624`, in the chain applied to
the whole `TitheTabShell`) covers it, confirmed by reading `TitheApp.swift:545-624`. The preview
site does not inject `ConsequenceService` explicitly, but as an existing `#Preview` (not exercised
by tests or the built app) this is unchanged behavior — it was already relying on default preview
environment objects for the other `@EnvironmentObject` properties on `HomeView`, consistent with
how `sessionService`, `settlementService`, etc. are already unhandled there. No other construction
site needs the new environment object. No change needed beyond what the brief specifies.

## Self-review findings

- **Completeness:** both tests added verbatim; count changed from 9 to 11 with the exact comment
  text specified; grep for other `HomeView(` sites performed and reported (none beyond
  `TitheApp.swift:550`, matching the brief's "there were none on 2026-09-13").
- **Quality:** names match the brief exactly (`refreshesHome`, `consequenceService`,
  `test_homeRefreshesExactlyWhenTheConsequenceIsConfirmed`,
  `test_homeObservesTheConsequencePhaseUnderTheFlagOnly`). Doc comments copied verbatim.
- **Discipline:** diff is exactly the four files the brief names, nothing else touched (verified
  with `git diff --stat` — 51 insertions, 2 deletions across exactly those four files). No
  restructuring of surrounding code.
- **Testing:** both new tests exercise real behavior (the predicate's truth table across every
  `ConsequencePhase` case; the source-scan pin proving both new symbols sit inside the flag).
  TDD evidence recorded above (RED via compile failure — no member 'refreshesHome' — then GREEN).
  Mutants (a) and (b) each ran, killed their target test(s), and were restored by inverse edit;
  final state re-verified GREEN on both the focused test classes and a Debug build. Test output
  was pristine (no unexpected failures, no flakiness) on every run.

## Concerns

None. The change is a pure additive predicate plus two new flag-gated observation sites, matching
the brief's interfaces and line-anchors exactly; the money path
(`SessionService`/`ConsequenceService`/`SettlementService`) was read only, never modified. The
end-to-end simulator walk (money gate → cover 5 → Done → `obOutstanding` on the flagged Home) is
explicitly the controller's responsibility per the brief, not mine.
