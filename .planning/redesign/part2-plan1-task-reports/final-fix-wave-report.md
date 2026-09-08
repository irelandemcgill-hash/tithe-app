# Final-review fix wave report

Branch `redesign-2026-09`, worktree `/Users/irelandmcgill/Tithe/.claude/worktrees/redesign`.
Base HEAD `b9b2240` (end of Part 2 plan 1's Tasks 1-5). Lane:
`UDID=A4A9C095-2498-4583-8DB7-53A7713106F0` (`tithe-p2a-sim`),
`DD=~/Library/Developer/Xcode/DerivedData/tithe-redesign-p2a`,
`DROP=/Users/irelandmcgill/Tithe/scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app`.

This wave addresses all findings from the whole-branch final review of `977f2e0..b9b2240`:
0 Critical, 7 Important (F1-F7), 7 Minor (four folded in as m1-m4, three deferred per the
ledger's own final-review-minors line).

## F1 — Health asked on every path

**Change.** `Tithe/Screens/Redesign/Integration/RedesignPermissionsBridge.swift:36-39` —
`RedesignPermissionsBridge.live(...)` gained `includesHealth: Bool`; `requestHealth` is
`includesHealth ? { await health.requestAuthorization() } : {}`.
`Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift:23-26` — the
container's `permissionsBridge` computed property passes
`includesHealth: state.selectedMethod == .wellbeing`, mirroring the shipped
`PermissionsSequence.steps(includesFitness:)` gate (`PermissionsSequenceView.swift:78-84`).

**Tests (RED then GREEN).** `TitheTests/RedesignPermissionsBridgeTests.swift`:
`test_liveWithIncludesHealthFalseNeverAuthorizesHealth` and
`test_liveWithIncludesHealthTrueAuthorizesHealth`. Before the fix these did not exist; written
against the fixed code they pass (GREEN). RED was proven separately via the mutant below.

**Mutant.** The `includesHealth ? ... : {}` ternary reverted to the unconditional
`{ await health.requestAuthorization() }` (shasum before:
`96255b5799317fe5a063f9885d3c49ccafeec23736a7c080be9c53c77f3cdf19`). Focused run:
`test_liveWithIncludesHealthFalseNeverAuthorizesHealth` failed —
`XCTAssertFalse failed - requestHealth must be a no-op when includesHealth is false`. Restored;
shasum re-verified `96255b5799317fe5a063f9885d3c49ccafeec23736a7c080be9c53c77f3cdf19` (match).

**Screen-owner item (not fixed this wave).** `PermissionsScreen` has no path input, so it
still visually walks the Health step on Future/Cause even though no OS prompt fires. Recorded
in `.planning/redesign/must-fix-before-c7.md` item 2.

## F2 — Sign-in forward-arrival skip missing

**Change.** `RedesignOnboardingContainerView.swift`'s `.signIn` case gained
`.onAppear { if authService.currentUser != nil && !state.lastNavigationWasBack {
state.advance() } }`, verbatim to `Screen3_SignIn.swift:306-311`'s condition and property
names (confirmed by reading those lines before writing the seam).

**Report correction.** `.planning/redesign/part2-plan1-report.md`'s "Sign-in entry point"
paragraph overstated "byte-for-byte copy of the shipped path." Corrected to list exactly what
is mirrored (tap handler, `.onChange`, and now `.onAppear`) and what is not (the signed-in
button label variant at `Screen3_SignIn.swift:114-115`, left as a screen-owner item).

**Test evidence.** No new automated test was added specifically for F2 beyond the existing
byte-identity re-proof (below) — the `signIn` node's seeded capture, re-run through the real
route, is byte-identical to the fixture, which exercises the unauthenticated (no-skip) path.
The authenticated-skip path was verified functionally during this wave's own debugging: a
stale Firebase Auth session on the lane simulator made `authService.currentUser != nil` true
mid-session, and the container correctly advanced past `.signIn` to `.manifesto` as a result —
observed directly (see the harness-flake section below), confirming the `.onAppear` fires and
its condition reads correctly, before the simulator was erased for the final captures.

## F3 — Empty platform pick persists verdicts for unselected platforms

**Change.** `Tithe/Screens/Redesign/Integration/RedesignAuditFlowModel.swift`'s `finish()`
(lines 96-101 in the final file):
```swift
func finish() {
    let finalPlatforms = platforms.isEmpty ? Set(ratings.keys) : platforms
    let normalizedRatings = ratings.filter { finalPlatforms.contains($0.key) }
    store.save(RedesignAuditMapping.result(platforms: finalPlatforms, ratings: normalizedRatings, commitments: commitments, now: now()))
}
```

**Tests (RED then GREEN).** `TitheTests/RedesignAuditFlowModelTests.swift`:
`test_finishWithEmptyPickAdoptsTheRatedPlatformsAndKeepsTheirVerdicts` (empty pick + three
fallback ratings, asserts `selectedPlatforms` equals the three rated platforms and all three
verdicts are kept) and `test_finishDropsAStrayVerdictForAPlatformNotInTheFinalSelection`
(pick `["Instagram"]` with a stray "TikTok" verdict, asserts TikTok's verdict is dropped).

**Mutant.** `finish()` reverted to the pre-fix body (`store.save(RedesignAuditMapping.result(
platforms: platforms, ratings: ratings, ...))`, no normalization). Focused run: both new tests
failed — the empty-pick test on `selectedPlatforms` (`Set([])` vs the expected three), the
stray-verdict test on `platformVerdicts` (TikTok's entry present, expected absent). Restored;
model file shasum re-verified `26f86362dc3c7c60fdd5f07b3af772540207646fa8966087c4ad23f6171d59e7`
matches the pre-mutant baseline captured before the F7 hydration edit was also applied to the
same file (both F3 and F7 mutants were applied and restored against this one file, verified
independently each time).

**Founder item.** Recorded as founder-questions item 9 (A: adopt, this wave's fix; B: disable
Continue on an empty pick, a screen change) — no recommendation given, a genuine
product-behavior choice.

## F4 — R13's cost understated; must-fix list started

**Change.** `.planning/redesign/part2-plan1-founder-questions.md`'s LW-3 item corrected: a
member who denies Screen Time can reach `appSelection`, `amount`, `linkAccounts`, and
`paywall` (all unwired shipped fallbacks in this plan) before cover 1 ever has a chance to
present, not merely "advance one permission step" as the original text implied.
`.planning/redesign/must-fix-before-c7.md` created (new, tracked): five items, each with
owner file and screen-change/wiring-change label — LW-2 (static Done checklist), Health-by-path
(F1's screen-input gap), Screen Time denial not blocking inside the node, the membership-revoked
gate variant (F5), and LW-1 (headline truncation).

## F5 — isMembershipRevoked loses its notice

**Change.** `Tithe/TitheApp.swift:626-654` (cover 1's `#if REDESIGN_ENABLED` branch):
```swift
if focusAuthService.isMembershipRevoked {
    ReAuthorizationModalView()
        .environmentObject(focusAuthService)
        .interactiveDismissDisabled()
} else {
    GateScreenTimeScreen(primaryAction: { ... }, secondaryAction: {})
        .environmentObject(focusAuthService)
        .interactiveDismissDisabled()
}
```
Every branch (both `#if` sub-branches and the `#else`) carries the same
`.environmentObject(focusAuthService)` and `.interactiveDismissDisabled()` modifiers, verified
by direct diff read (not by an automated pin — see m1). The bare `#else` stays the shipped
expression, unedited.

**Verification.** `RedesignFlagPinTests.test_everyRedesignEnabledIfHasAnElse` still passes
(cover 1's `#if`/`#else`/`#endif` structure is unchanged at the preprocessor level; the pin
does not and cannot see the new Swift-level `if`/`else` inside the `#if` branch). The seeded
`gateScreenTime` capture (unauthorized, not revoked) is byte-identical to the fixture (below),
confirming the unauthorized sub-branch renders exactly as before.

**Founder item.** `.planning/redesign/must-fix-before-c7.md` item 4 and founder-questions
item 8: the designer needs to draw a redesign revoked-member variant.

## F6 — Fallback-parity pin names only 6 of 9 fallbacks

**Change.** `TitheTests/RedesignOnboardingContainerPinTests.swift`'s
`test_unwiredCasesFallBackToTheShippedViews` rewritten. New private helper `caseBodies(in:)`
parses `switch state.currentScreen { case .name: <body> ... }` from raw source (brace-depth
tracked from the switch's own opening brace to its matching close) into a case-name to
normalized-body map — handling BOTH the shipped container's one-statement-per-line style and
the redesign container's `case .name: <expr>` same-line style (the redesign file's actual
style; an earlier draft of this parser only handled the shipped file's style and undercounted
because of it — see the debugging note below). Normalization strips inline/full-line `//`
comments and blank lines, trims remaining lines, and joins with `\n`. The test then compares,
for every `OnboardingScreen` case NOT in `{manifesto, thesis, problem, tagline, howItWorks,
redirect, pathConcrete, theDeal, algorithmAudit, familyControls, signIn}`, the redesign body
against the shipped body. 12 cases compared (sweep guard: `>= 9`): `intent`, `appSelection`,
`amount`, `kycCollection`, `linkAccounts`, `healthKitPriming`, `fitnessConfig`, `notifications`,
`paywall`, `startingSchedule`, `celebration`, `charityPicker`.

**Debugging note.** The first draft of `caseBodies(in:)` had an off-by-one (`dropFirst(5)`
instead of `dropFirst(6)` when stripping the 6-character `"case ."` prefix), which made every
case name retain its leading `.` and fail the `allSatisfy({ $0.isLetter || $0.isNumber })`
identifier check, so `caseBodies` silently returned zero markers for both files and the sweep
guard failed with `("0") is less than ("9")`. Fixed; then a second issue surfaced (the parser
only recognized `case .name:` on its own line, missing the redesign file's inline
`case .name: <expr>` style entirely) which was fixed by capturing the case label's own line as
the case's first body line (`inlineRest`). Both fixed before the mutant below was run.

**Mutant.** `case .fitnessConfig: Screen11_FitnessConfig()` changed to
`case .fitnessConfig: EmptyView()` in the redesign container (shasum before
`12ce17ddc43258b78469035bcedad8daf0da2802529ae5b0934cfa6e5783ce3f`). Focused run:
`test_unwiredCasesFallBackToTheShippedViews` failed —
`XCTAssertEqual failed: ("EmptyView()") is not equal to ("Screen11_FitnessConfig()") -
case .fitnessConfig: body diverges from the shipped fallback`. Restored; shasum re-verified
`12ce17ddc43258b78469035bcedad8daf0da2802529ae5b0934cfa6e5783ce3f` (match).

## F7 — No audit hydration

**Change.** `RedesignAuditFlowModel.init` (lines 33-47): when `initialStep == .intro` and
`store.load()` returns a record whose `isRestorable` is true, `platforms`, `ratings` (via
`AuditRatingValue(rawValue:)` on each `platformVerdicts` entry, dropping unrecognized raw
values), and `commitments` are hydrated from the saved record; otherwise `platforms` falls
back to `initialPlatforms` as before. Mirrors `AuditFlowView.restoreIfNeeded()`
(`Tithe/Screens/AuditFlowView.swift:303-309`) and its `shouldRestore(step:saved:)` gate.

**Tests (RED then GREEN).** `test_initHydratesPlatformsRatingsAndCommitmentsFromARestorableRecord`
(saves a record with an unrecognized verdict raw value `"not-a-real-value"` alongside two real
ones, asserts the two real ones hydrate and the unrecognized one is dropped, not decoded as
garbage), `test_initDoesNotHydrateFromANonRestorableRecord` (empty-`selectedPlatforms` record,
asserts nothing hydrates, including `commitments`), `test_initDoesNotHydrateWhenStartingStepIsNotIntro`
(a DEBUG-seeded non-`.intro` start must not be overwritten by a stale saved record).

Two PRE-EXISTING tests (`test_orderedPlatformsIsEmptyWhenNothingPicked`,
`test_orderedPlatformsIsCanonicallyOrderedWhenPlatformsArePicked`) were updated to inject an
isolated `uniqueStore()` instead of the default `AuditResultStore()` (the real App Group
suite) — both default to `initialStep: .intro`, so without this change they would have started
reading real device/simulator state once hydration existed, making them flaky.

**Mutant.** The hydration `if`/`else` block in `init` reverted to the pre-fix
`self.platforms = initialPlatforms` only. Focused run:
`test_initHydratesPlatformsRatingsAndCommitmentsFromARestorableRecord` failed on all three
assertions (`platforms`, `ratings`, `commitments` all empty instead of hydrated). Restored;
shasum re-verified `26f86362dc3c7c60fdd5f07b3af772540207646fa8966087c4ad23f6171d59e7` (match).

**Store-clear note.** Because hydration now reads the App Group's `tithe.audit.result` key,
the App Group defaults were cleared (`xcrun simctl spawn "$UDID" defaults delete
group.com.takeyourtithe.tithe tithe.audit.result`) before the audit-node byte-identity
captures, so a record left by an earlier live walk in the same simulator session could not
silently hydrate into the seeded `auditIntro` capture. Verified empty both before the first
and before the final capture pass (`defaults read` returned "domain/default pair ... does not
exist" both times).

## Minors folded into the wave

**m1.** `.planning/redesign/part2-plan1-report.md`'s Flag sites section corrected: the pin
(`RedesignFlagPinTests.test_everyRedesignEnabledIfHasAnElse`) proves only that a bare `#else`
exists at each site; "identical modifiers on both branches" was, and remains, a manual
diff-review claim, never an automated one. Reworded to say so explicitly, and cover 1's
description updated for F5's new three-way branch.

**m2.** Founder-questions taxonomy sentence corrected (nine items, four category buckets
instead of the prior inaccurate six-item/three-bucket sentence); items 5 (fork back path) and
6 (gateScreenTime "Not now") given the same A/B/C option shape as item 1; three new items
added: 7 (Health-by-path, F1's screen-input gap), 8 (revoked gate copy, F5), 9 (empty-pick
record, F3).

**m3.** `TitheTests/ReleaseFixtureBoundaryPinTests.swift`'s `offendingLines(in:token:)` walker
parameterized over the swept token (was hardcoded to `"ScreenFixtures."`). New test
`test_noOnboardingSeedReferencesOutsideDebug` sweeps `Tithe/Screens/Redesign` and
`Tithe/Components/Redesign` for unfenced `OnboardingSeed.` references, same `#if DEBUG`/comment
exemptions. New test `test_sweepDetectsAPlantedOnboardingSeedOffender` plants an unfenced
`OnboardingSeed.screen(named:)` reference (plus a fenced/commented/unfenced-preview variant
set matching the original `ScreenFixtures.` planted-offender test's shape) and asserts the
walker catches it at the same three line numbers `[1, 2, 5]`.

**Mutant.** An unfenced `let mutantSeedProbe = OnboardingSeed.screen(named: "thesis")` line
planted at the top of `Tithe/Screens/Redesign/SignInScreen.swift` (shasum before
`a6596e22f51359bf3459f969c3447b357df43faeb043049763434704acdd8a73`). Focused run:
`test_noOnboardingSeedReferencesOutsideDebug` failed —
`Release-compile boundary breached (1 site(s)): SignInScreen.swift:51`. Restored; shasum
re-verified `a6596e22f51359bf3459f969c3447b357df43faeb043049763434704acdd8a73` (match).

**m4.** Recorded in `.planning/redesign/part2-plan1-report.md`'s Functional checks section: the
redesign audit saves on LEAVING `.noted` (`finish()` runs from `auditNoted`'s primary action,
immediately before `onComplete()` advances past the sub-flow), the shipped `AuditFlowView`
saves on ENTERING its own noted step. A plan-authored choice (Task 3 Step 3), not a bug; both
produce exactly one save under normal use, but a member who force-quits between reaching
`auditNoted` and tapping through loses the save in the redesign flow where the shipped flow
would already have it. Documented as a deliberate divergence and founder item, not resolved.

## 8-row byte-identity table

Re-proved every node whose wiring changed this wave through the real route, against a fresh
Debug build.

| node | seeded args | cmp vs fixture |
|---|---|---|
| signIn | `-titheSeedOnboarding signIn` | byte-identical |
| permissions | `-titheSeedOnboarding familyControls` | byte-identical |
| auditIntro | `-titheSeedOnboarding algorithmAudit` | byte-identical |
| auditPlatforms | `-titheSeedOnboarding algorithmAudit -titheSeedAuditStep platforms` | byte-identical |
| auditRatings | `-titheSeedOnboarding algorithmAudit -titheSeedAuditStep ratings` | byte-identical |
| auditCommitments | `-titheSeedOnboarding algorithmAudit -titheSeedAuditStep commitments` | byte-identical |
| auditNoted | `-titheSeedOnboarding algorithmAudit -titheSeedAuditStep noted` | byte-identical |
| gateScreenTime | `SIMCTL_CHILD_TITHE_SESSION_PHASE=setup`, `-titheSeedRevokedScreenTime` | byte-identical |

8/8. Binary installed for the final capture pass: `Tithe.app/Tithe` shasum
`ec9c5fae5e30f21b2f5cd32cf199efddfde2d1bd3913c4a2ab277b000b2ab0e4` (Swift/Xcode builds are
not bit-reproducible across invocations — this is the shasum of the specific installed build
these 8 captures were taken against, not a claim of build determinism).

**Store-clear note (F7).** See F7 above — the App Group's `tithe.audit.result` key was
cleared before the audit-node captures.

**Capture-harness flake found and worked around (not a wiring defect).** The first several
capture attempts for `signIn`/`permissions`/the audit nodes landed on the wrong screen
(`.manifesto`, `OnboardingState.currentScreen`'s compile-time default,
`OnboardingState.swift:178`) or past onboarding entirely (`isOnboardingComplete` read back as
`true`), despite `-titheSeedOnboarding` correctly setting both in `OnboardingState.init()`.
Root-caused with a temporary on-screen diagnostic overlay in `TitheApp.body` (never
committed — added, used, then reverted and shasum-verified back to the pre-overlay state each
time): `TitheApp.body`'s `.onReceive(NotificationCenter.default.publisher(for:
UIApplication.protectedDataDidBecomeAvailableNotification))` calls
`onboardingState.handleProtectedDataAvailable()`, which reloads `isOnboardingComplete` (and
`selectedMethod`, benchmarks, etc., but not `currentScreen`) from `OnboardingStore`. On the
simulator this notification's timing relative to the seed is not deterministic. A
`tithe.onboarding.isComplete = true` value left on disk by an earlier
`TITHE_SESSION_PHASE`-seeded capture in the SAME simulator session (this wave's own
`gateScreenTime` node, captured first in one early attempt) could then race back in over the
seed's in-memory `false`. The `.manifesto` landings are a related but distinct symptom: since
`currentScreen`'s own default is `.manifesto` (`OnboardingState.swift:178`, "D15: the cold
open"), any run where `OnboardingSeed.apply`'s effect lost a similar race left `currentScreen`
at its untouched default instead of the seeded value.

Worked around, not fixed (this is Task 2/5 verification-harness infrastructure, out of this
wave's file scope to touch): explicitly reset `tithe.onboarding.isComplete` to `false` via
`xcrun simctl spawn "$UDID" defaults write group.com.takeyourtithe.tithe
tithe.onboarding.isComplete -bool false` immediately before every onboarding-node launch, and
use `xcrun simctl launch --terminate-running-process` in place of a separate `terminate` +
`sleep` + `launch`. Every capture then succeeded on its first attempt (verified by `cmp -s`
against the fixture in the same script, no retries needed on the final pass). This is a
pre-existing harness timing issue, not a defect in F1-F7's wiring: the state was proven
correct in-app via the diagnostic overlay (screen/isOnboardingComplete/authService.currentUser
all read back correctly seeded) before the workaround was found. Recommend this workaround
(explicit `isComplete` reset before onboarding-node launches, `--terminate-running-process`)
be folded into the house capture recipe for future onboarding-node work.

## Builds

Debug: `xcodebuild build -scheme Tithe -destination id=A4A9C095-2498-4583-8DB7-53A7713106F0
-derivedDataPath tithe-redesign-p2a -configuration Debug` — BUILD SUCCEEDED (re-run after the
final revert of all debug-overlay code, confirmed via `git diff`/`git status` clean against
the committed source).

Release: `xcodebuild build -scheme Tithe -destination "generic/platform=iOS Simulator"
-derivedDataPath tithe-redesign-p2a -configuration Release` — BUILD SUCCEEDED.

## Suite total and floor

Full suite: **1907** (1903 passed, 4 skipped, 0 failed), measured via `xcodebuild test -scheme
Tithe -destination id=A4A9C095-2498-4583-8DB7-53A7713106F0 -derivedDataPath tithe-redesign-p2a`
and confirmed with `xcrun xcresulttool get test-results summary` (`totalTestCount: 1907`,
`passedTests: 1903`, `skippedTests: 4`, `failedTests: 0`). Floor: `MIN_IOS_TESTS` in
`scripts/ship-check.sh` moved 1898 -> 1907 (+9: 2 `RedesignPermissionsBridgeTests`, 5
`RedesignAuditFlowModelTests`, 2 `ReleaseFixtureBoundaryPinTests`).
`scripts/ship-check-history.md` carries the matching entry.

## Ship-check tail

`TITHE_SIM=tithe-p2a-sim bash scripts/ship-check.sh` run once in the foreground. Exit code 0.

```
=== iOS tests (tithe-p2a-sim) ===
	 Executed 1907 tests, with 4 tests skipped and 0 failures (0 unexpected) in 26.170 (26.661) seconds
	 Executed 1907 tests, with 4 tests skipped and 0 failures (0 unexpected) in 26.170 (26.661) seconds

=== Backend tests ===
Test Suites: 9 passed, 9 total
Tests:       104 passed, 104 total
Snapshots:   0 total
Time:        0.255 s, estimated 1 s
Ran all test suites.

=== Release build ===

=== Amount clamp literals ===

=== VERDICT ===
PASS — automated invariants hold. Now walk .planning/PRE-SHIP-CHECKLIST.md.
```

## Commits

1. `4d03f43` `fix(redesign): Part 2 plan 1 final-review wave — Health by path, sign-in forward
   skip, empty-pick record, revoked gate, audit hydration, derived fallback pin`: all
   F1-F7/m1-m4 code and test files.
2. `19d8bf0` `chore(gate): bump iOS test floor 1898 -> 1907 (Part 2 plan 1 final-review wave,
   +9)`: `scripts/ship-check.sh` and `scripts/ship-check-history.md` only.
3. `a136c69` `docs(redesign): Part 2 plan 1 report and founder questions after the
   final-review wave; must-fix-before-C7 list`: `.planning/redesign/part2-plan1-report.md`,
   `.planning/redesign/part2-plan1-founder-questions.md`,
   `.planning/redesign/must-fix-before-c7.md`.

## Concerns

- The capture-harness race (`protectedDataDidBecomeAvailableNotification` timing vs.
  `OnboardingSeed.apply`) is pre-existing Task 2/5 infrastructure, not touched by this wave's
  file scope, but it will bite the next session that captures an onboarding node the same way
  unless the workaround above (explicit `isComplete` reset, `--terminate-running-process`) is
  adopted as house practice or the race is fixed at the source.
- F3's "no recommendation" (founder-questions item 9) and F1's Health-by-path,
  screen-input gap (item 7) both leave real screen work outstanding before C7; tracked in
  `must-fix-before-c7.md` but not scheduled.
- `RedesignOnboardingContainerPinTests`'s new `caseBodies(in:)` parser is more complex than
  the hand list it replaces; it is itself only pinned by the F6 mutant (one case body
  swapped), not by a dedicated parser-correctness test. It was hand-verified against both
  files' full case lists during development (see the Debugging note under F6).
