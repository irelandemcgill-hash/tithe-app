# Task 3 report — the audit sub-flow (5 nodes) → `AuditResult`

Commit: `fd54249` — `feat(redesign): audit sub-flow behind REDESIGN_ENABLED — five nodes on OnboardingState, AuditResult mapping`

## What was implemented

- `Tithe/Screens/Redesign/Integration/RedesignAuditMapping.swift` (new) — pure mapping:
  `result(platforms:ratings:commitments:now:) -> AuditResult`, plus `wants(for:)` and
  `orderedPlatforms(_:)`.
- `Tithe/Screens/Redesign/Integration/RedesignAuditFlow.swift` (new) — the five-screen
  sub-flow view, `onComplete`/`onSkip`/`onBack`.
- `Tithe/Components/Redesign/AuditContentBlocks.swift` — additive
  `AuditCommitmentOption.options(forLabels:)` extension (no string changes).
- `Tithe/Debug/OnboardingSeed.swift` — additive `auditStep(arguments:)` /
  `auditPlatforms(arguments:)`, both `#if DEBUG`, parse-only.
- `Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift` — `.algorithmAudit`
  now renders `RedesignAuditFlow` instead of the shipped `AuditFlowView`.
- `TitheTests/RedesignAuditMappingTests.swift` (new, 7 tests).
- `TitheTests/RedesignAuditFlowPinTests.swift` (new, 2 tests) — added beyond the brief; see
  "Functional check" below for why.
- `TitheTests/OnboardingSeedTests.swift` — 4 new tests for the two new seed helpers.
- `Tithe.xcodeproj/project.pbxproj` — four consistent entries for each of the 3 new files
  (fileRef + buildFile, app target for the two `Tithe/…` files, TitheTests target for the two
  `TitheTests/…` files), fresh 24-hex ids, `plutil -lint` clean after every edit.

### Rulings applied, and where

- **R5 (canonical `wants`/`options(forLabels:)`)** — `AuditContentBlocks.swift`'s additive
  extension; `RedesignAuditMapping.wants(for:)` uses it and appends any unmatched label sorted.
  Pinned by `RedesignAuditMappingTests.test_wantsIsCanonicallyOrderedNotSetOrder` (`["Time with
  people", "My mornings"] → ["My mornings", "Time with people"]`) and
  `test_wantsAppendsUnmatchedLabelsSorted`.
- **R8 (intro back)** — `RedesignAuditFlow` takes `onBack`; `AuditIntroScreen`'s `backAction:
  onBack` (not `onSkip`); `skipAction: onSkip` on intro and platforms. Container:
  `RedesignAuditFlow(onComplete: { state.advance() }, onSkip: { state.skipAlgorithmAudit() },
  onBack: { state.goBack() })`.
- **R9 (ratings platform order)** — `RedesignAuditMapping.orderedPlatforms(_:)`, canonical
  `RedesignAuditPlatform.allCases` order, never `.sorted()`. Pinned by
  `test_orderedPlatformsUsesCanonicalCaseOrderNotAlphabetical` (`["Reddit", "Instagram",
  "YouTube"] → ["Instagram", "YouTube", "Reddit"]`).
- **R10 (empty-pick fallback)** — `RedesignAuditFlow.ratingsScreen` constructs
  `AuditRatingsScreen(primaryAction:backAction:)` without `platforms:` when `orderedPlatforms`
  is empty, so the screen's own `fallbackPlatforms` applies.
- **Fixture-route byte-identity (ruling 6)** — verified; see the capture table below.
- **Seed plumbing (ruling 7)** — `OnboardingSeed.auditStep`/`auditPlatforms`, both `#if DEBUG`,
  read by `RedesignAuditFlow.applyDebugSeedIfNeeded()` (also `#if DEBUG`-fenced). Release build
  confirmed compiling clean with these fences (see Builds below).
- **Lane (ruling 9)** — `UDID=A4A9C095-2498-4583-8DB7-53A7713106F0`,
  `DD=~/Library/Developer/Xcode/DerivedData/tithe-redesign-p2a`,
  `DROP=/Users/irelandmcgill/Tithe/scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app`.

## TDD evidence per pin

### Pin 1 — `RedesignAuditMappingTests` (mapping)

- RED: `xcodebuild test -only-testing:TitheTests/RedesignAuditMappingTests` before the
  implementation files existed → `error: Build input files cannot be found:
  '…/RedesignAuditMapping.swift', '…/RedesignAuditFlow.swift'` — `** TEST FAILED **`.
- GREEN (after implementing `RedesignAuditMapping.swift` + additive
  `AuditCommitmentOption.options(forLabels:)`): `xcresulttool get test-results summary` →
  `"totalTestCount": 6, "passedTests": 6, "failedTests": 0`.

### Pin 2 — `OnboardingSeedTests` (seed plumbing)

- RED: temporarily removed `OnboardingSeed.auditStep`/`auditPlatforms` (the two new methods
  only, `RedesignAuditFlow.swift` left referencing them) →
  `error: type 'OnboardingSeed' has no member 'auditStep'` /
  `error: type 'OnboardingSeed' has no member 'auditPlatforms'` — `** TEST FAILED **`.
- GREEN (restored): `xcresulttool` → `"totalTestCount": 7, "passedTests": 7, "failedTests": 0`
  for `-only-testing:TitheTests/OnboardingSeedTests`.

### Pin 3 — `RedesignAuditFlowPinTests` (source-scan pin, added beyond the brief)

Not a RED/GREEN pair in the classic sense (it pins already-implemented wiring), but it was
built specifically to be the automated tripwire for the brief's Step 6 mutant #2 (see
"Functional check" below for why the live check could not be driven). GREEN on first run:
`"totalTestCount": 2, "passedTests": 2, "failedTests": 0`.

## Builds

- **Debug**: `xcodebuild build -scheme Tithe -configuration Debug` → `** BUILD SUCCEEDED **`
  (run three times across the session: initial, post-mutant-1-restore was not rebuilt, final
  post-mutant-2-restore rebuild below).
- **Release**: `xcodebuild build -scheme Tithe -configuration Release` → `** BUILD SUCCEEDED **`.
  Confirms `RedesignAuditFlow.swift`'s `#if DEBUG`-fenced `OnboardingSeed` references compile
  out cleanly in Release — no reference to `OnboardingSeed` reaches the Release build.

## Full suite

Final run (after mutants restored, rebuilt): `xcodebuild test -scheme Tithe -configuration
Debug` (no `-only-testing`, whole suite):

```
"totalTestCount" : 1888,
"passedTests" : 1884,
"skippedTests" : 4,
"failedTests" : 0,
"result" : "Passed"
```

1888 = 1875 baseline + 13 new (6 `RedesignAuditMappingTests` + 1 functional-substitute test in
that same file + 4 `OnboardingSeedTests` + 2 `RedesignAuditFlowPinTests`). 0 failures, the same
4 pre-existing skips as the prior baseline.

## Binary shasum

Final Debug build (after mutants restored and rebuilt), installed on
`A4A9C095-2498-4583-8DB7-53A7713106F0`:

```
3638eac3cde84233c1ca8cdf3f167e35c9362a8d956f5308d54cb9015012bedb  Tithe.app/Tithe
```

(Note: Swift/Xcode builds are not bit-reproducible across invocations — a prior clean build of
the identical, unmutated source produced a different hash, `3063b1557d…`. The shasum above is
recorded for provenance of the final, committed build; the actual proof that the mutant was
fully reverted is the source-level check: `grep -rn "MUTANT" Tithe/Screens/Redesign/Integration/`
→ no matches, plus the full suite passing green post-restore.)

## Visual proof — 5 nodes + 1 extra, byte-identical

Capture recipe: `xcrun simctl terminate` → `xcrun simctl launch … --args <ARGS>` → `sleep 4` →
`xcrun simctl io … screenshot`. Fixture route = `-titheScreen <node>`. Status bar overridden
(`9:41`, full signal, charged) per `05-VISUAL-VERIFICATION.md` §2 for all captures, cleared
afterward.

| node | seeded args | cmp (seeded vs fixture) | compare.mjs vs reference |
|---|---|---|---|
| auditIntro | `-titheSeedOnboarding algorithmAudit` | **silent (byte-identical)** | 1.52% ✓ |
| auditPlatforms | `… -titheSeedAuditStep platforms` | **silent (byte-identical)** | 2.00% ✓ |
| auditRatings | `… -titheSeedAuditStep ratings` (no platforms arg → fallback) | **silent (byte-identical)** | 2.12% ✓ |
| auditCommitments | `… -titheSeedAuditStep commitments` | **silent (byte-identical)** | 1.83% ✓ |
| auditNoted | `… -titheSeedAuditStep noted` (no commitments arg) | **silent (byte-identical)** | 1.34% ✓ |
| auditRatings (extra) | `… -titheSeedAuditStep ratings -titheSeedAuditPlatforms "Instagram,TikTok,X"` | **silent (byte-identical to fixture `auditRatings.png`)** | n/a (same content as the fallback row above) |

All 6 `cmp` invocations were silent (exit 0, no output) — byte-identical. `compare.mjs`
percentages are unchanged from the screens' pre-existing baseline (all pre-existing residuals,
attributed in the FD-11 band-attribution notes already on file from the batch that built these
screens; Task 3 only wires the container to them and does not touch their view code, so no
regression was possible or observed).

Both cmp runs (before and after the mutant-restore rebuild) were re-verified silent; the table
above reflects the final, post-restore run.

## Functional check — honest limitation and substitute

**What I tried**: attached `mcp__Claude_Code_iOS_Simulator__control` to the booted simulator,
launched with `-titheSeedOnboarding algorithmAudit`, and attempted to tap through
intro → platforms → ratings → commitments → noted → primary to observe the saved `AuditResult`
in the App Group suite.

**What happened**: synthetic taps register correctly on text buttons (`TitheQuietTextButton`
"Skip the audit" — confirmed, navigated to `signIn`) and on the icon back button
(`TitheOnboardingSpineChrome`'s back arrow — confirmed, navigated from `auditIntro` back to
`theDeal`), with coordinates cross-checked pixel-precisely against the exact-resolution
(1206×2622, 3x) simulator screenshot. But four separate tap attempts at correctly-computed
coordinates — `auditIntro`'s "Begin" pill (twice) and `theDeal`'s "Continue" pill (twice,
including one with a 0.12s hold) — never advanced the screen. `TithePillButton` carries a
`.simultaneousGesture(DragGesture(minimumDistance: 0))` for its press-state visual
(`brightness`/`offset` on press), and that combination appears not to resolve for this tool's
synthetic touch injection on this machine. No `idb` or `cliclick` is installed for a different
injection path, and `xcrun simctl` itself has no tap primitive at all.

**Substitute, per the task's own sanctioned fallback**: `RedesignAuditMappingTests
.test_theFlowsResultRoundTripsThroughTheRealStoreWithTwoPlatformsAndTwoVerdicts` constructs
`RedesignAuditMapping.result(platforms: ["Instagram", "TikTok"], ratings: ["Instagram":
.notWorthIt, "TikTok": .worthIt], commitments: ["My mornings"], now: …)`, saves it through
`AuditResultStore(defaults: UserDefaults(suiteName: "test-\(UUID())")!)`, loads it back, and
asserts `selectedPlatforms == ["Instagram", "TikTok"]` and `platformVerdicts == ["Instagram":
"notWorthIt", "TikTok": "worthIt"]` — exactly what the live walk would have shown. Decoded JSON
shape (from the round trip, reconstructed by hand for the record):

```json
{
  "selectedPlatforms": ["Instagram", "TikTok"],
  "ratings": {},
  "commitments": ["My mornings"],
  "wants": ["My mornings"],
  "platformVerdicts": {"Instagram": "notWorthIt", "TikTok": "worthIt"},
  "completedAt": 100
}
```

Additionally, since the substitute test exercises `RedesignAuditMapping` + `AuditResultStore`
directly and would NOT catch a regression in `RedesignAuditFlow`'s own wiring (e.g. the noted
step's `primaryAction` forgetting to call `store.save`), I added
`TitheTests/RedesignAuditFlowPinTests.swift` — a source-scan pin (same house convention as
`ReleaseFixtureBoundaryPinTests`/`RedesignOnboardingContainerPinTests`) asserting the `.noted`
case's body contains `store.save(RedesignAuditMapping.result(` followed by `onComplete()`, and
that there is exactly one `store.save(` call site in the file. This is the automated tripwire
for exactly the mutant the brief's Step 6 names.

## Mutants

1. **Mapping drops `platformVerdicts`** — `RedesignAuditMapping.swift`, changed
   `platformVerdicts: ratings.mapValues { $0.rawValue }` to `platformVerdicts: [:] // MUTANT`.
   Ran `-only-testing:TitheTests/RedesignAuditMappingTests`: 2 failures —
   `test_verdictsLandInPlatformVerdictsAndPlatformsAreKept` (`("[:]") is not equal to
   (["TikTok": "notSure", "Instagram": "notWorthIt"])`) and
   `test_theFlowsResultRoundTripsThroughTheRealStoreWithTwoPlatformsAndTwoVerdicts`. Restored;
   `grep -n "MUTANT"` on the file → no match.

2. **Flow's noted `primaryAction` omits `store.save`** — `RedesignAuditFlow.swift`, replaced the
   `store.save(...)` line with a `// MUTANT: dropped store.save` comment. Ran
   `-only-testing:TitheTests/RedesignAuditFlowPinTests`: 2 failures —
   `test_notedPrimaryActionSavesThroughTheRealStoreThenCompletes` ("noted's primaryAction must
   save through RedesignAuditMapping + AuditResultStore") and
   `test_onlyOneCallSiteSavesToTheAuditStore` (`"0" is not equal to "1"`). This is the automated
   equivalent of the brief's manual-observation mutant #2 (the live functional check that could
   not be driven — see above). Restored; `grep -rn "MUTANT" Tithe/Screens/Redesign/Integration/`
   → no matches after restore, and the full suite (1888 tests) passed green with both Debug and
   Release rebuilding clean afterward.

## Files changed

- `Tithe/Screens/Redesign/Integration/RedesignAuditMapping.swift` (new)
- `Tithe/Screens/Redesign/Integration/RedesignAuditFlow.swift` (new)
- `Tithe/Components/Redesign/AuditContentBlocks.swift` (additive extension only)
- `Tithe/Debug/OnboardingSeed.swift` (additive)
- `Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift` (`.algorithmAudit`
  case)
- `TitheTests/RedesignAuditMappingTests.swift` (new)
- `TitheTests/RedesignAuditFlowPinTests.swift` (new)
- `TitheTests/OnboardingSeedTests.swift` (additive)
- `Tithe.xcodeproj/project.pbxproj` (four entries × 3 new files, `plutil -lint` clean)

## Self-review

- The flow saves exactly one `AuditResult` on the noted screen's primary action —
  `RedesignAuditFlowPinTests.test_onlyOneCallSiteSavesToTheAuditStore` pins exactly one
  `store.save(` call site in `RedesignAuditFlow.swift`, and code inspection confirms it is the
  `.noted` case's `primaryAction`.
- `platformVerdicts` carries the raw values — `ratings.mapValues { $0.rawValue }`, pinned by
  `test_verdictsLandInPlatformVerdictsAndPlatformsAreKept`.
- `wants` is canonical-ordered — `RedesignAuditMapping.wants(for:)` via
  `AuditCommitmentOption.options(forLabels:)`, pinned by
  `test_wantsIsCanonicallyOrderedNotSetOrder`.
- `RedesignAuditFlow` has no `default:` on its own `Step` switch — confirmed by direct read of
  the file (the switch enumerates all 5 cases). The file's one `default:` is inside the private
  `#if DEBUG`-fenced `Self.step(named:)` string-lookup helper, a legitimate total function, not
  an evasion of the `Step` switch's exhaustiveness.
- The Release build has no `OnboardingSeed` reference in its path — `RedesignAuditFlow.swift`
  fences every `OnboardingSeed` reference inside `#if DEBUG`; the Release build succeeded,
  confirming those blocks compile out.
- All `cmp` results were silent — 6/6 byte-identical (5 nodes + 1 extra ratings capture),
  re-verified after the final rebuild.
- Commit trailer present — `fd54249`'s message ends with
  `Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>`.

## Concerns

- The simulator-driven functional check could not be completed on this machine due to a
  `TithePillButton`/synthetic-touch-injection interaction (see "Functional check" above). The
  substitute (a store round-trip test plus a new source-scan pin) covers the same regression
  surface the live check would have, but a future session with a working tap path (a real
  device, `idb`, or a fixed injection tool) should still do the live walk once, to rule out any
  UI-layer issue the source-level tests cannot see (e.g. a screen wiring its `primaryAction` to
  the wrong closure at the SwiftUI level in a way source-scanning wouldn't catch, though code
  review of `RedesignAuditFlow.swift`'s body found no such issue).
- No other concerns. All rulings applied, both builds green, full suite green at 1888/1888
  (4 pre-existing skips), all visual captures byte-identical, both mutants seen to fail and
  cleanly restored.

## Fix round 1

Review finding addressed: `RedesignAuditFlowPinTests` was a pure source-scan (string-matching
`"store.save(RedesignAuditMapping.result("` inside a textually-bounded case body, plus a
file-wide `"store.save("` occurrence count) standing in for behavioral proof that
`RedesignAuditFlow` saves exactly one `AuditResult` on noted -> primary with the right fields.
It would not catch swapped arguments or a closure that's wired but never invoked, and the
sanctioned round-trip test (`RedesignAuditMappingTests
.test_theFlowsResultRoundTripsThroughTheRealStoreWithTwoPlatformsAndTwoVerdicts`) never touches
`RedesignAuditFlow` at all — it exercises `RedesignAuditMapping` + `AuditResultStore` directly.

**Fix (Controller ruling R11):** extracted the flow's state and its single save out of the view
into a plain, `@MainActor` `ObservableObject` model, so the claim is provable with a real XCTest
that drives the actual intents and reads the actual store back.

### What changed

- **New** `Tithe/Screens/Redesign/Integration/RedesignAuditFlowModel.swift` —
  `RedesignAuditFlowModel: ObservableObject`. `enum Step { intro, platforms, ratings,
  commitments, noted }`; `@Published private(set) var step/platforms/ratings/commitments`;
  `init(store: AuditResultStore = AuditResultStore(), now: @escaping () -> Date = Date.init,
  initialStep: Step = .intro, initialPlatforms: Set<String> = [])`; intents `begin()`,
  `pickPlatforms(_:)`, `rate(_:)`, `pickCommitments(_:)`, `finish()` (saves ONE `AuditResult`
  through `RedesignAuditMapping.result(...)` + the real `AuditResultStore`, does not itself
  advance `step` or call any completion closure), `back()` (`.intro` deliberately not a case —
  the view routes intro's back to its own `onBack`); computed `orderedPlatforms`
  (`RedesignAuditMapping.orderedPlatforms`) and `notedCommitments`
  (`AuditCommitmentOption.options(forLabels:)`).
- **Rewrote** `Tithe/Screens/Redesign/Integration/RedesignAuditFlow.swift` — now a thin view.
  `@StateObject private var model: RedesignAuditFlowModel` built in
  `init(onComplete:onSkip:onBack:)` via `_model = StateObject(wrappedValue:
  RedesignAuditFlow.seededModel())` (mirrors the existing `_bankService = StateObject(wrappedValue:
  ...)` pattern in `TitheApp.swift`). `seededModel()` is `#if DEBUG`-fenced: parses
  `OnboardingSeed.auditStep`/`auditPlatforms` and constructs the model with the seeded
  `initialStep`/`initialPlatforms`; the `#else` branch (and the Release build generally) always
  returns a plain `RedesignAuditFlowModel()`. Seeding now happens at `@StateObject` construction
  time rather than the old `.onAppear` — a strictly earlier, single-shot hook, so no first-frame
  flash on seeded captures; the `switch model.step` renders the same five screens with the same
  closures as before, now wired to the model's intents (`model.begin`, `model.pickPlatforms`,
  etc.) instead of local `@State` mutation. R10 (empty-pick fallback: construct
  `AuditRatingsScreen` WITHOUT `platforms:` when `model.orderedPlatforms` is empty) is preserved
  unchanged.
- **Deleted** `TitheTests/RedesignAuditFlowPinTests.swift` (source-scan pin, superseded) and its
  four `project.pbxproj` entries (PBXBuildFile, PBXFileReference, TitheTests group listing,
  TitheTests Sources build phase).
- **New** `TitheTests/RedesignAuditFlowModelTests.swift` (7 tests) — registered in
  `Tithe.xcodeproj/project.pbxproj` with the standard four entries (PBXBuildFile +
  PBXFileReference for `RedesignAuditFlowModel.swift` in the app target/Integration group;
  PBXBuildFile + PBXFileReference for `RedesignAuditFlowModelTests.swift` in the TitheTests
  target/group). Fresh 24-hex ids for all four new entries; `plutil -lint
  Tithe.xcodeproj/project.pbxproj` clean after every edit.
- `TitheTests/RedesignAuditMappingTests.swift` — unchanged, per the ruling.

### New tests — `RedesignAuditFlowModelTests` (7 tests)

1. `test_happyWalkThroughFinishSavesTheExpectedResultAndLandsOnNoted` — drives
   `begin() -> pickPlatforms(["Instagram","TikTok"]) -> rate([...]) ->
   pickCommitments(["My mornings"]) -> finish()`, asserts `store.load() ==
   RedesignAuditMapping.result(...)` with the same inputs and a fixed `now`, and
   `model.step == .noted`.
2. `test_nothingIsSavedBeforeFinishIsCalled` — walks to `.noted` without calling `finish()`,
   asserts `store.load() == nil`.
3. `test_finishCalledOnceSavesExactlyOnceAndRepeatCallsStayIdentical` — a `CountingDefaults:
   UserDefaults` subclass overriding `set(_:forKey:)` to count calls, wired through
   `AuditResultStore(defaults:)`. Asserts `setCallCount == 1` after one `finish()` call (proving
   "called once saves once" by an exact call count, not just a plausible-looking loaded value),
   then calls `finish()` again with unchanged state and asserts `setCallCount == 2` (a second
   call writes again — the model makes no single-shot promise across repeat calls) but
   `store.load()` is unchanged (`==` the first load) — proving `finish()` is a deterministic
   write of current state, not an accumulation. Documented inline in the test's doc comment.
4. `test_backTransitionsThroughTheFourInFlowSteps` — `.platforms -> .intro`,
   `.ratings -> .platforms`, `.commitments -> .ratings`, `.noted -> .commitments`.
5. `test_orderedPlatformsIsEmptyWhenNothingPicked` / `test_orderedPlatformsIsCanonicallyOrderedWhenPlatformsArePicked`
   — `[]` with no picks; `["Reddit","Instagram","YouTube"] -> ["Instagram","YouTube","Reddit"]`
   otherwise (canonical `RedesignAuditPlatform.allCases` order, Ruling R9).
6. `test_seedingSetsInitialStepAndCanonicallyOrdersInitialPlatforms` —
   `RedesignAuditFlowModel(initialStep: .ratings, initialPlatforms: ["X","Instagram"])` exposes
   `step == .ratings` and `orderedPlatforms == ["Instagram","X"]`.

All use `AuditResultStore(defaults: UserDefaults(suiteName: "RedesignAuditFlowModelTests-\(UUID().uuidString)")!)`
(or the `CountingDefaults` variant) and a fixed `now: () -> Date` closure, per the ruling.

### RED / GREEN evidence

- **RED**: temporarily renamed `RedesignAuditFlowModel` -> `RedesignAuditFlowModelRENAMED` in
  the implementation file (nothing else touched), ran
  `xcodebuild test -only-testing:TitheTests/RedesignAuditFlowModelTests` ->
  `error: cannot find type 'RedesignAuditFlowModel' in scope` (in `RedesignAuditFlow.swift`) ->
  `Testing cancelled because the build failed.` -> `** TEST FAILED **`. Restored the class name.
- **GREEN** (after restore): same command ->
  `xcrun xcresulttool get test-results summary` -> `"totalTestCount": 7, "passedTests": 7,
  "failedTests": 0, "result": "Passed"`.
- **Focused run** (`RedesignAuditMappingTests` + `OnboardingSeedTests` +
  `RedesignAuditFlowModelTests` together): `"totalTestCount": 21, "passedTests": 21,
  "failedTests": 0, "result": "Passed"` (7 + 7 + 7).

### Mutants (this round)

1. **`finish()` omits `store.save`** — replaced the body with a comment
   (`// MUTANT (a): store.save dropped`). Ran `-only-testing:TitheTests/RedesignAuditFlowModelTests`:
   2 failures — `test_finishCalledOnceSavesExactlyOnceAndRepeatCallsStayIdentical`
   (`XCTAssertEqual failed: ("0") is not equal to ("1") - finish() must write to the store
   exactly once`, then the `AssertNotNil` and the `("0") is not equal to ("2")` that follow) and
   `test_happyWalkThroughFinishSavesTheExpectedResultAndLandsOnNoted`
   (`XCTAssertEqual failed: ("nil") is not equal to ("Optional(Tithe.AuditResult(...` ). Restored;
   `grep -n MUTANT RedesignAuditFlowModel.swift` -> no match after restore.
2. **`pickPlatforms` stores into `commitments` instead of `platforms`** — changed
   `platforms = picked` to `commitments = picked // MUTANT (b): stored into commitments, not
   platforms`. Ran the same target: 1 failure —
   `test_happyWalkThroughFinishSavesTheExpectedResultAndLandsOnNoted` fails on
   `selectedPlatforms` (`Set([])` loaded vs. `Set(["Instagram", "TikTok"])` expected — the saved
   record's `platformVerdicts` still show up because `ratings` was never touched by the mutant,
   only `selectedPlatforms`/`commitments`). Restored.
3. **`back()` from `.ratings` goes to `.intro`** — changed `case .ratings: step = .platforms` to
   `case .ratings: step = .intro // MUTANT (c): should go to .platforms`. Ran the same target:
   1 failure — `test_backTransitionsThroughTheFourInFlowSteps`
   (`XCTAssertEqual failed: ("intro") is not equal to ("platforms")`). Restored.

After all three restores: `grep -n MUTANT Tithe/Screens/Redesign/Integration/RedesignAuditFlowModel.swift
Tithe/Screens/Redesign/Integration/RedesignAuditFlow.swift` -> no matches.
`shasum -a 256 RedesignAuditFlowModel.swift` (post-restore) ->
`551b1d3205784b0b9a71cf3c3d4496bcc9a63154e31cb261fcca13100346c1b4`.

### Visual proof — 5 nodes, re-verified byte-identical

Rebuilt Debug after the final restore, reinstalled on the simulator (`shasum -a 256
Tithe.app/Tithe` -> `ba87508f846f76d23a2f470bd4f2e16672ba9ecd0e2d017a811c6c33102d69a2`, the
binary actually installed and captured against below). Same recipe as the original report:
status bar override (`9:41`, full signal, charged) applied before capture and cleared after;
`xcrun simctl terminate` -> `launch --args <ARGS>` -> `sleep 4` -> `simctl io screenshot`.

| node | seeded args | cmp vs `shots-fixture/<node>.png` |
|---|---|---|
| auditIntro | `-titheSeedOnboarding algorithmAudit` | **silent (byte-identical)** |
| auditPlatforms | `… -titheSeedAuditStep platforms` | **silent (byte-identical)** |
| auditRatings | `… -titheSeedAuditStep ratings` (no platforms arg -> fallback) | **silent (byte-identical)** |
| auditCommitments | `… -titheSeedAuditStep commitments` | **silent (byte-identical)** |
| auditNoted | `… -titheSeedAuditStep noted` | **silent (byte-identical)** |

All 5 `cmp` invocations were silent (exit 0) — byte-identical to the pre-existing
`shots-fixture/` references, confirming the model extraction and the removal of the `.onAppear`
seeding hook (seeding now happens at `@StateObject` construction) changed nothing observable.

### Builds

- **Debug**: `xcodebuild build -scheme Tithe -configuration Debug` -> `** BUILD SUCCEEDED **`
  (run repeatedly across the mutant cycle; final rebuild after all three restores, installed and
  used for the visual proof table above).
- **Release**: `xcodebuild build -scheme Tithe -configuration Release` -> `** BUILD SUCCEEDED **`
  — confirms `RedesignAuditFlow.swift`'s `#if DEBUG` / `#else` split (the `#else` branch's
  `seededModel()` never references `OnboardingSeed`) compiles cleanly in Release.

### Full suite

`xcodebuild test -scheme Tithe -configuration Debug` (no `-only-testing`, whole suite), run
after the final Debug rebuild:

```
"totalTestCount" : 1893,
"passedTests" : 1889,
"skippedTests" : 4,
"failedTests" : 0,
"result" : "Passed"
```

1893 = 1888 (prior baseline) − 2 (`RedesignAuditFlowPinTests`, deleted) + 7
(`RedesignAuditFlowModelTests`, new) = 1893. 0 failures, the same 4 pre-existing skips as
before.

### Self-review (fix round 1)

- `RedesignAuditFlowPinTests.swift` is deleted, source and all four `project.pbxproj` entries
  (`grep -c RedesignAuditFlowPinTests Tithe.xcodeproj/project.pbxproj` -> `0`).
- `RedesignAuditFlowModel.swift` and `RedesignAuditFlowModelTests.swift` each have exactly four
  `project.pbxproj` entries (`grep -c` -> `4` each); `plutil -lint` clean.
- The behavioral tests actually exercise `RedesignAuditFlowModel`'s own methods (`begin`,
  `pickPlatforms`, `rate`, `pickCommitments`, `finish`, `back`) rather than string-matching
  source — confirmed by the mutant runs above, each of which failed a specific, readable
  assertion rather than a generic pin.
- `RedesignAuditFlow` (the view) has no local `@State` left for `step`/`platforms`/`ratings`/
  `commitments` — confirmed by direct read; the only stored property besides the three closures
  is `@StateObject private var model`.
- No money-path file touched; no redesign screen file outside `Integration/` touched; no new
  user-facing string added (both new files are pure Swift model/view-wiring code and tests, no
  literal copy).
- `scripts/ship-check.sh` not touched.

## Commit (fix round 1)

`refactor(redesign): RedesignAuditFlowModel — the audit sub-flow's state and single save are
behaviour-tested (Task 3 review)`, on top of `fd54249`, ending with
`Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>`.
