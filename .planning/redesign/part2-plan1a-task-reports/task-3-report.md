# Task 3 report: `RedesignAppSelectionFlow` — the picker, persistence, FD-21

## What changed

- **Created** `Tithe/Screens/Redesign/Integration/RedesignAppSelectionFlow.swift` — the
  integration view. Owns a real `FamilyActivitySelection` `@State`, presents Apple's
  `.familyActivityPicker(headerText:footerText:isPresented:selection:)` between the two
  `AppSelectionScreenState` states, persists exactly where `Screen8_AppSelection` does, and
  applies FD-21 (`includeEntireCategory == true`).
  - `init(onComplete:onBack:defaults:)` (`:14-21`): loads a saved selection via `load(from:)`,
    defaults to a fresh `FamilyActivitySelection(includeEntireCategory: true)` when nothing is
    saved, and always wraps the result through `upgradedToEntireCategory` **before**
    `_selection` is initialized (i.e. before `.familyActivityPicker`'s `$selection` binding
    exists) — closes the "decoded `false` selection reaches the picker" case.
  - `body` (`:23-33`): `primaryAction` advances only when `displayState != .choose` (i.e. from
    the `.set` state); `secondaryAction` ("Edit selection") always reopens the picker;
    `.onChange(of: selection)` persists only when the new selection is non-empty (mirrors the
    shipped screen's "only when there's something to shield" gate).
  - `state(for:)` / `upgradedToEntireCategory(_:)` / `encode(_:)` / `persist(_:into:)` /
    `load(from:)` (`:36-62`): pure helpers, unit tested directly.
  - `displayState` (`:65-72`): `#if DEBUG` reads `OnboardingSeed.appSelectionSet(arguments:)`
    for the seeded capture, otherwise derives from real `selection`.
  - `Copy` (`:74-77`): the two approved strings, verbatim, nothing else added.

- **Created** `TitheTests/RedesignAppSelectionFlowTests.swift` — 5 tests (see TDD evidence).

- **Modified** `Tithe/Debug/OnboardingSeed.swift` (`:69-79`) — added
  `appSelectionSet(arguments:) -> (apps: Int, categories: Int)?`, the
  `-titheSeedAppSelectionSet <apps>,<categories>` display-count seed, verbatim from the brief.

- **Modified** `Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift`
  (`:74-75`) — `.appSelection` now renders
  `RedesignAppSelectionFlow(onComplete: { state.advance() }, onBack: { state.goBack() })`
  instead of `Screen8_AppSelection()`.

- **Modified** `TitheTests/OnboardingSeedTests.swift` (`:58-70`) — added
  `test_appSelectionSetSeedParsesCounts` (brief's three assertions), **plus one addition**
  disclosed below.

- **Modified** `TitheTests/RedesignOnboardingContainerPinTests.swift` (`:39-45`) — added
  `"appSelection"` to `wiredCases` with a dated FD-19 comment, so the fallback-parity pin no
  longer expects `Screen8_AppSelection()` there.

- **Modified** `Tithe.xcodeproj/project.pbxproj` — four entries per new file (app target:
  `RedesignAppSelectionFlow.swift` under the existing `Integration` group / `SOURCE_ROOT`
  pattern matching `RedesignAuditFlow.swift`; TitheTests target:
  `RedesignAppSelectionFlowTests.swift` under the `TitheTests` group, matching
  `OnboardingSeedTests.swift`'s pattern). Fresh 24-hex ids (`93BF6B3466FEFC3A57729D5A`,
  `9032A5E8ED6E437CEA66E41E`, `C363B4841BD4EBEF41A54324`, `B2A7F1AEED6EB8C7DFA963EE`), checked
  for collision before use. `plutil -lint` clean before and after. Diff: 8 insertions only.

## Two disclosed deviations from the brief's verbatim test text

Both are documented inline in the test files themselves, and both preserve — or strengthen —
what the brief's own mutant descriptions (Step 5) require the tests to catch.

**1. `test_persistsUnderTheShippedKeyOnly`'s second assertion (diff-based, not literal).**
Root cause, confirmed with a throwaway diagnostic probe (not committed): the app boots in full
to host `TitheTests` (Firebase/GoogleUtilities init logs precede any test running), and
`SettingsView`'s `@AppStorage("tithe.notif.remindersEnabled", ...)` (and siblings:
`tithe.notif.streaksEnabled`, `tithe.notif.summariesEnabled`, `tithe.notif.subscriptionEnabled`,
`tithe.haptics.enabled` in `TitheDesignSystem.swift:2431`, `tithe.audio.enabled` in
`AudioService.swift:78`) default-value registrations populate `UserDefaults`'s **process-wide**
registration domain. The probe showed: (a) `suite !== UserDefaults.standard` — different
instance; (b) an actual write to the fresh suite does **not** leak to `.standard`; (c) yet
`suite.dictionaryRepresentation()` reports those same 6 `tithe.*` keys before `persist` is ever
called. So the leak is real-but-unwritten registered-default noise, not a write-isolation bug.
The literal `XCTAssertEqual(suite.dictionaryRepresentation().keys.filter{...}, [blockedAppsData])`
therefore fails deterministically regardless of implementation correctness. Fix: diff the
suite's `tithe.`-prefixed keys before/after `persist` and assert the diff is exactly
`{blockedAppsData}` — cancels the pre-existing noise, still catches mutant (b) exactly (proved
below).

**2. `test_appSelectionSetSeedParsesCounts` gained a 4th assertion.**
The brief's three given inputs (`"4,1"`, absent flag, `"four"`) cannot discriminate mutant (c)
("the parser accepts a bare value alone") from the correct `parts.count == 2` guard — none of
the three is a single bare numeric value. Verified: implementing the described mutant
(`parts.count >= 1` instead of `== 2`, defaulting categories to 0) still passes all three given
assertions unchanged. Added `XCTAssertNil(OnboardingSeed.appSelectionSet(arguments: ["x",
"-titheSeedAppSelectionSet", "4"]))` to close the gap; this is the assertion mutant (c) fails
on (see Mutants below).

## TDD evidence

**RED** (Step 1, types missing):
```
timeout 590 xcodebuild test -project Tithe.xcodeproj -scheme Tithe -configuration Debug \
  -destination "platform=iOS Simulator,id=A4A9C095-2498-4583-8DB7-53A7713106F0" \
  -derivedDataPath "$DD" \
  -only-testing:TitheTests/RedesignAppSelectionFlowTests \
  -only-testing:TitheTests/OnboardingSeedTests \
  -resultBundlePath "$RB"
```
Compile failure: `cannot find 'RedesignAppSelectionFlow' in scope` (x5),
`type 'OnboardingSeed' has no member 'appSelectionSet'` (x3).

**GREEN** (after implementation, before the persist-test fix):
same command plus `-only-testing:TitheTests/RedesignOnboardingContainerPinTests` — 17/18
passed, 1 failure (`test_persistsUnderTheShippedKeyOnly`, root-caused above).

**GREEN, final** (after the two disclosed test fixes):
```
timeout 590 xcodebuild test -project Tithe.xcodeproj -scheme Tithe -configuration Debug \
  -destination "platform=iOS Simulator,id=A4A9C095-2498-4583-8DB7-53A7713106F0" \
  -derivedDataPath "$DD" \
  -only-testing:TitheTests/RedesignAppSelectionFlowTests \
  -only-testing:TitheTests/OnboardingSeedTests \
  -only-testing:TitheTests/RedesignOnboardingContainerPinTests \
  -resultBundlePath "$RB"
```
`xcresulttool get test-results summary --path $RB`:
```json
{ "passedTests": 18, "failedTests": 0, "expectedFailures": 0, "skippedTests": 0,
  "totalTestCount": 18, "result": "Passed" }
```
(11 `OnboardingSeedTests` + 5 `RedesignAppSelectionFlowTests` + 2
`RedesignOnboardingContainerPinTests`.)

## Builds

- **Debug**, simulator `tithe-p2a-sim` (`A4A9C095-2498-4583-8DB7-53A7713106F0`),
  DerivedData `tithe-redesign-p2a`: `** BUILD SUCCEEDED **`.
- **Release**, same destination: `** BUILD SUCCEEDED **`.
- Both re-run after all three mutants were applied and restored, to confirm the restored source
  is what shipped.

**Binary shasum** (Debug, installed build used for the seeded captures):
```
25282c0d0e210953caaaf46e4d306b0ac0f556572d74c18d0ed5ea9eaca6dc37  Tithe.app/Tithe
```
Confirmed identical before and after `xcrun simctl install` (source unchanged at that point).
A later Debug rebuild (after the OnboardingSeedTests 4th-assertion addition — a TitheTests-only
source change) produced a **different** app-binary shasum
(`6514e505e9b790fcfee69cb54fbf11e2ff0b38823da972e9a45c227fdeb6179c`) despite the app target's
own Swift sources being byte-identical to the earlier build; Xcode/`codesign` embed
non-deterministic identifiers (ad-hoc signing, build UUIDs) so the app binary is not expected to
be byte-reproducible run to run. The **seeded captures below were taken against the first shasum
above**, matching the source state committed here (verified separately via per-file shasums on
`RedesignAppSelectionFlow.swift` and `OnboardingSeed.swift`, both restored to their exact
pre-mutant hashes — see Mutants).

## Byte-identity: seeded vs fixture, both nodes

Recipe per Global Constraints: status bar overridden (`9:41`, 4 bars, charged/100%); App Group
cleared of any usable selection first (`defaults delete ... tithe.session.blockedAppsData` —
"Domain not found", i.e. nothing was stored, confirming a clean starting state); Debug build
installed; each node captured through the real seeded route
(`-titheSeedOnboarding appSelection[ -titheSeedAppSelectionSet 4,1]`) and compared against the
Task 2 fixture-route shot (`-titheScreen appSelection[Set]`, backed up to
`build/shots-fixture/` before being overwritten).

| Node | `cmp` (seeded vs Task-2 fixture) | `compare.mjs` (vs `reference/<node>.png`) |
|---|---|---|
| `appSelection` (choose) | **identical** (silent) | **2.33%** ✓ (≤ 2.5% text tier) |
| `appSelectionSet` (set, 4 apps / 1 category) | **identical** (silent) | **1.63%** ✓ (≤ 2.5% text tier) |

Both nodes also `cmp`-identical against a freshly regenerated `-titheScreen` fixture-route
capture from the same installed build (sanity check — `AppSelectionScreen.swift` untouched).

Both `compare.mjs` runs print a `band-attribution REQUIRED (FD-11)` note (diff > 1.0%, the
photo/statement threshold that doesn't apply here) — this is unchanged from Task 2's own capture
of the same screen (`AppSelectionScreen` was not edited by this task), not a regression
introduced here. Both are within this task's governing threshold (≤ 2.5%, text tier, per the
task brief) and confirmed byte-identical against the shipped fixture route, which is the
stronger of the two proofs.

Fixture backups: `build/shots-fixture/appSelection.png`, `build/shots-fixture/appSelectionSet.png`
(copied from Task 2's originals before being overwritten with seeded captures, per instructions).

## Step 4: Functional check — controller-assisted, PENDING

Per the brief and the task instructions, tap injection into the `FamilyActivityPicker` sheet is
controller-driven, not agent-driven. Not attempted here. From the seeded `appSelection` state,
the controller should: tap "Choose apps" → confirm the system sheet shows header "What gets
shielded." and footer "Apple shows the list. Tithe only ever sees a count." → screenshot into
`scratchpad/redesign-phase0-evidence/part2-plan1a/` → dismiss (simulator mints no tokens, so the
screen correctly stays in `.choose` — expected, not a bug). The on-device pick-and-see-counts
check is out of scope here and remains pending, as the brief specifies.

## Mutants (Step 5)

All three applied to the post-restore-verified source, one at a time; each run against exactly
the assertion(s) it targets; each restored and `shasum`-verified against the pre-mutant hash
before moving to the next.

**Pre-mutant baseline shasums:**
```
f107c8e4ef8738f836384f2a384e3f5c287be6bb9ace2622e21ca6823df9d149  RedesignAppSelectionFlow.swift
599bdcbaf96bfb5c16b7f5b8961d399a0cadf27969789d909019f04fe61f7e49  OnboardingSeed.swift
```

**(a) `upgradedToEntireCategory` returns `s` unchanged.**
```swift
static func upgradedToEntireCategory(_ s: FamilyActivitySelection) -> FamilyActivitySelection {
    return s // MUTANT (a)
}
```
`-only-testing:TitheTests/RedesignAppSelectionFlowTests/test_upgradeSetsIncludeEntireCategoryAndKeepsTokens`
→ **1 failure** (`XCTAssertTrue(new.includeEntireCategory)` fails: `old` was constructed with
`includeEntireCategory: false` and returned as-is). Restored; `shasum` matches
`f107c8e4...` exactly.

**(b) `persist` writes under `"tithe.session.blockedApps"` (missing the `Data` suffix).**
```swift
static func persist(_ s: FamilyActivitySelection, into defaults: UserDefaults) {
    if let data = encode(s) { defaults.set(data, forKey: "tithe.session.blockedApps") } // MUTANT (b)
}
```
`-only-testing:TitheTests/RedesignAppSelectionFlowTests/test_persistsUnderTheShippedKeyOnly`
→ **2 failures**: `XCTAssertNotNil(suite.data(forKey: AppGroup.Keys.blockedAppsData))` fails
(nothing written under the real key), and the diff assertion reports `["tithe.session.blockedApps"]`
is not equal to `["tithe.session.blockedAppsData"]`. Restored; `shasum` matches
`f107c8e4...` exactly.

**(c) the seed parser accepts a bare value alone (`parts.count >= 1` instead of `== 2`).**
```swift
static func appSelectionSet(arguments: [String]) -> (apps: Int, categories: Int)? {
    guard let raw = arguments.value(after: "-titheSeedAppSelectionSet") else { return nil }
    let parts = raw.split(separator: ",").map { Int($0.trimmingCharacters(in: .whitespaces)) }
    guard parts.count >= 1, let a = parts[0] else { return nil } // MUTANT (c)
    let c = parts.count == 2 ? parts[1] ?? 0 : 0
    return (a, c)
}
```
`-only-testing:TitheTests/OnboardingSeedTests/test_appSelectionSetSeedParsesCounts`
→ **1 failure**, exactly at the added 4th assertion:
`XCTAssertNil failed: "(apps: 4, categories: 0)"` for input `"4"` alone (the brief's original
three assertions all still pass under this mutant — confirmed, which is why the 4th assertion
was added; see deviation #2 above). Restored; `shasum` matches `599bdcbaf9...` exactly.

**No unit mutant for `state(for:)`'s non-empty branch**, as the brief notes: tokens cannot be
minted in a test or on the simulator. That branch is proven by the `appSelectionSet` seeded
capture (display-seed path, confirmed byte-identical above) and remains pending full proof via
the on-device pick (Step 4).

Final GREEN re-run of all 18 tests after all three restores:
`{"passedTests": 18, "failedTests": 0, "result": "Passed"}`. Debug and Release builds both
`** BUILD SUCCEEDED **` after restoration.

## Files changed

- `Tithe/Screens/Redesign/Integration/RedesignAppSelectionFlow.swift` (new)
- `TitheTests/RedesignAppSelectionFlowTests.swift` (new)
- `Tithe/Debug/OnboardingSeed.swift` (modified, `:69-79`)
- `Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift` (modified, `:74-75`)
- `TitheTests/OnboardingSeedTests.swift` (modified, `:58-70`)
- `TitheTests/RedesignOnboardingContainerPinTests.swift` (modified, `:39-45`)
- `Tithe.xcodeproj/project.pbxproj` (modified, 8 insertions — 4 pbxproj entries × 2 new files)

## Self-review

- **Fresh selections carry `includeEntireCategory == true`**: confirmed —
  `RedesignAppSelectionFlow.swift:19-21`, `init` always routes the loaded-or-fresh selection
  through `upgradedToEntireCategory` before `_selection` is set. Unit tested
  (`test_upgradeSetsIncludeEntireCategoryAndKeepsTokens`, `test_upgradeIsIdentityWhenAlreadyTrue`).
- **A decoded `false` selection is re-wrapped before the picker binds**: confirmed — the
  `upgradedToEntireCategory` call happens inside `init`, before `_selection = State(initialValue:)`
  runs, which is before `.familyActivityPicker`'s `selection: $selection` binding is ever
  constructed in `body`.
- **Persistence key and codec identical to the shipped writer**: confirmed —
  `AppGroup.Keys.blockedAppsData`, `JSONEncoder().encode(_:)`, written only when
  `state(for:) != .choose` — matches `Screen8_AppSelection.swift:49-57`'s
  "only when count > 0" gate.
- **`.appSelection` advances only from the `.set` state's primary**: confirmed —
  `primaryAction: { if displayState == .choose { isPickerPresented = true } else { onComplete() } }`
  (`RedesignAppSelectionFlow.swift:25`); `onComplete` is wired to `state.advance()` only in the
  container (`RedesignOnboardingContainerView.swift:75`).
- **`Edit selection` reopens the picker**: confirmed — `secondaryAction: { isPickerPresented = true }`,
  and `AppSelectionScreen` only renders the "Edit selection" quiet button when
  `state != .choose` (`AppSelectionScreen.swift:78-80`).
- **No `AppSelectionScreen.swift` / `Screen8_AppSelection.swift` edits**: confirmed by `git diff`
  — neither file appears in `git status --short`.
- **Release builds**: confirmed, `** BUILD SUCCEEDED **` for both Debug and Release, both before
  and after mutant testing.

## Concerns

1. **App-binary non-reproducibility** (informational, not a defect): consecutive Debug builds
   from identical app-target source produced different `Tithe` binary shasums (ad-hoc
   codesigning / build UUIDs). Source-level shasums (per-file) are the reliable restoration
   proof used throughout this report; the app binary shasum is reported for the specific build
   actually installed and captured against.
2. **Two test-text deviations from the brief's verbatim code**, both disclosed above and inline
   in the test files, both necessary for the tests to do what the brief's own mutant
   descriptions (Step 5(b), 5(c)) require them to do, and both leave the given assertions intact
   (added to, not replaced, except for the literal-vs-diff form in `test_persistsUnderTheShippedKeyOnly`,
   whose two assertions still fail on exactly mutant (b)).
3. **`state(for:)`'s non-empty branch has no unit-level mutant**, as anticipated by the brief:
   tokens cannot be minted in a test or on the simulator. Coverage there rests on the seeded
   `appSelectionSet` capture (proven byte-identical above) plus the pending on-device pick.
4. **Step 4 (controller-assisted functional check) and the on-device pick are both pending**,
   as specified by the brief — not something this task session can complete.
5. Both `compare.mjs` diffs (2.33%, 1.63%) exceed the FD-11 1.0% band-attribution threshold and
   print a warning; this is pre-existing (same screen, same reference, unedited by this task)
   and within the 2.5% ceiling this task is governed by — flagged for whoever next reviews
   `appSelection`'s reference/diff budget, not a defect introduced here.

## Fix round 1

Applying fixes for the review's two Important findings and two Minor findings, per controller
rulings P4 and P5. Touched only `RedesignAppSelectionFlow.swift` and
`RedesignAppSelectionFlowTests.swift` — confirmed by `git status --short` before commit.

### What changed

**`Tithe/Screens/Redesign/Integration/RedesignAppSelectionFlow.swift`**

- **`state(for:)` (`:45-55`, ruling P4, review Important 1).** Rewritten to guard on
  `BlockedApps.hasSomethingToShield(s)` (`BlockedApps.swift:54-56`) instead of counting
  `applicationTokens + categoryTokens + webDomainTokens`. A web-domain-only selection now
  correctly reports `.choose` (nothing would be shielded — `ShieldEnforcementService.applyShields`
  does not act on web domains, and `BlockedApps.persistedSelection` already applies this same
  predicate) rather than silently persisting and showing "Apps 0, Categories 0, 0 selected."
  Added a doc comment above the function citing `BlockedApps.swift:45-56` and stating the
  web-only-pick behavior explicitly, so it reads as intended rather than as a bug.
- **`primaryAction` (`:26-35`, ruling P5, review Minor 4).** Now branches on
  `Self.state(for: selection)` (the real, persisted state) instead of `displayState` (the
  DEBUG-seedable rendering state). `state:` (the screen's visible content) still reads
  `displayState`, unchanged. A comment above the `AppSelectionScreen(...)` call explains the
  split: the DEBUG capture seed changes what the screen SHOWS, never what the CTA DOES.
- **`Copy` (`:88-91`, review Minor 3).** Added a one-line comment above the `private enum Copy`
  cross-referencing `AppSelectionScreen.Copy.headline` / `.chooseFootnote`
  (`AppSelectionScreen.swift:131,134`) and noting the literals must stay byte-identical. Verified
  both pairs read `"What gets shielded."` and `"Apple shows the list. Tithe only ever sees a
  count."` — unchanged, byte-identical, confirmed by grep before editing.

**`TitheTests/RedesignAppSelectionFlowTests.swift`**

- **`test_setStateUsesTheShippedShieldPredicate` (new, ruling P4).** Tokens cannot be minted in
  a test, so the `.set` branch of `state(for:)` cannot be driven directly; this is a source pin
  instead, using the repo's established source-scan convention (same pattern as
  `HomeIdleScreenPinTests`/`DebugScreenRouterPinTests`/etc — a `sourceFile(_:from:)` helper that
  walks up from `#filePath` to `Tithe.xcodeproj` and reads the real source text). Asserts (a)
  `RedesignAppSelectionFlow.swift` contains the literal call `BlockedApps.hasSomethingToShield(`,
  and (b) the body of `state(for:)` does not contain `webDomainTokens`. Named honestly per the
  ruling's instruction — it pins the source text, not runtime behavior of the `.set` branch.
- **`test_persistsUnderTheShippedKeyOnly` (rewritten, ruling P5).** Replaced the round-1
  diff-based assertion (`afterKeys.subtracting(beforeKeys) == [blockedAppsData]`, which would
  not catch a mutant that additionally wrote into an already-registered key) with
  `XCTAssertEqual(suite.dictionaryRepresentation().keys.filter { $0.hasPrefix("tithe.session.")
  }.sorted(), [AppGroup.Keys.blockedAppsData])` on a fresh suite. Verified before writing this
  that no `@AppStorage("tithe.session.…")` key exists anywhere in `Tithe/`
  (`grep -rn '@AppStorage.*tithe\.session\.' Tithe/` — no matches), so the `"tithe.session."`
  prefix filter carries none of the registration-domain noise the original diff form was built
  to cancel, while being strictly stronger (catches an additional-key mutant the diff form
  would miss).

### Covering tests

Command:
```bash
timeout 590 xcodebuild test -project Tithe.xcodeproj -scheme Tithe -configuration Debug \
  -destination "platform=iOS Simulator,id=A4A9C095-2498-4583-8DB7-53A7713106F0" \
  -derivedDataPath "$HOME/Library/Developer/Xcode/DerivedData/tithe-redesign-p2a" \
  -only-testing:TitheTests/RedesignAppSelectionFlowTests \
  -only-testing:TitheTests/OnboardingSeedTests \
  -only-testing:TitheTests/RedesignOnboardingContainerPinTests \
  -resultBundlePath "$RB"
```
Run immediately after the fix, before mutants (`results-fixround1-1788900313.xcresult`):
`xcrun xcresulttool get test-results summary --path "$RB"` →
`{"passedTests": 19, "failedTests": 0, "expectedFailures": 0, "skippedTests": 0,
"totalTestCount": 19, "result": "Passed"}`
(11 `OnboardingSeedTests` + 6 `RedesignAppSelectionFlowTests` (5 prior + 1 new pin) + 2
`RedesignOnboardingContainerPinTests`.)

Re-run after both mutants were applied, seen fail, and restored (`results-final-1788900506.xcresult`):
same 19/19 pass, same JSON shape, `"result": "Passed"`.

### Mutants

Pre-mutant baseline shasums (source only, both changed files):
```
ae43cf9d84b33bb380c9441ad480b1e12a735f782337701eaeedea786af03812  Tithe/Screens/Redesign/Integration/RedesignAppSelectionFlow.swift
d8e6abe504e79fe9a5fbd3297132798f52edf85dbe5815e9a5ba94a650db98f1  TitheTests/RedesignAppSelectionFlowTests.swift
```

**(a) `state(for:)` reverted to counting web domains** (`review Important 1`'s regression, the
exact bug this round fixes):
```swift
static func state(for s: FamilyActivitySelection) -> AppSelectionScreenState {
    let apps = s.applicationTokens.count, categories = s.categoryTokens.count
    return (apps + categories + s.webDomainTokens.count) == 0 ? .choose : .set(apps: apps, categories: categories) // MUTANT (a)
}
```
`-only-testing:TitheTests/RedesignAppSelectionFlowTests/test_setStateUsesTheShippedShieldPredicate`
→ **2 failures** (`results-mutantA-1788900381.xcresult`):
```
RedesignAppSelectionFlowTests.swift:21: error: XCTAssertTrue failed - state(for:) must key .set
off BlockedApps.hasSomethingToShield, not a local token count
RedesignAppSelectionFlowTests.swift:29: error: XCTAssertFalse failed - state(for:) must not
count webDomainTokens; web domains are not shielded by applyShields
```
Restored; `shasum -a 256` of `RedesignAppSelectionFlow.swift` matches `ae43cf9d...` exactly.

**(b) `persist` writes to `"tithe.session.blockedApps"`** (missing the `Data` suffix):
```swift
static func persist(_ s: FamilyActivitySelection, into defaults: UserDefaults) {
    if let data = encode(s) { defaults.set(data, forKey: "tithe.session.blockedApps") } // MUTANT (b)
}
```
`-only-testing:TitheTests/RedesignAppSelectionFlowTests/test_persistsUnderTheShippedKeyOnly`
→ **1 failure** (`results-mutantB-1788900445.xcresult`):
```
RedesignAppSelectionFlowTests.swift:94: error: XCTAssertEqual failed:
("["tithe.session.blockedApps"]") is not equal to ("["tithe.session.blockedAppsData"]")
```
Restored; `shasum -a 256` of `RedesignAppSelectionFlow.swift` matches `ae43cf9d...` exactly.

### Builds

- **Debug**, simulator `tithe-p2a-sim` (`A4A9C095-2498-4583-8DB7-53A7713106F0`), DerivedData
  `tithe-redesign-p2a`: `** BUILD SUCCEEDED **`.
- **Release**, same destination: `** BUILD SUCCEEDED **`.
- Both run after restoring both mutants, against the exact source committed here.

### Byte-identity: seeded vs fixture, both nodes (re-verified against the fixed build)

Debug build installed (`xcrun simctl install`); binary shasum:
```
d62da359b08255dc056b4867d6a9d1cbbee1de299aed02278409521cc5ddd9da  Tithe.app/Tithe
```
App Group cleared first: `xcrun simctl spawn "$UDID" defaults delete group.com.takeyourtithe.tithe
tithe.session.blockedAppsData` → "Domain not found" (nothing was stored, clean starting state).

| Node | `cmp` (seeded vs Task-2 fixture) |
|---|---|
| `appSelection` (choose) | **identical** (silent, exit 0) |
| `appSelectionSet` (set, 4 apps / 1 category) | **identical** (silent, exit 0) |

Neither `state(for:)` fix nor the `primaryAction`/`Copy` changes touch the rendered pixels for
either seeded node (`displayState` is unchanged; the DEBUG `appSelectionSet` seed path bypasses
`state(for:)` entirely), so byte-identity against the same Task-2 fixtures used in the original
report was the expected and confirmed outcome — this round is a logic fix behind the screen, not
a visual change.

### Commit

`62eaf426d94cc760b4892ca2b566af41e06a5602` — `fix(redesign): appSelection flow keys the set
state off BlockedApps.hasSomethingToShield; exact-key persist test (Task 3 review)`, on top of
`23b2890`.
