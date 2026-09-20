# Task 2 — the redesigned sign-in renders auth errors and loading

Hunt #6 (2026-09-20), silent-failure hunt, Critical. Worktree
`.claude/worktrees/agent-adb3098b88b369df3`, branch `fix/signin-auth-states`, based on
`redesign-2026-09` at `95096af`.

## The defect

`RedesignOnboardingContainerView.swift`'s `.signIn` case wired `SignInScreen` to
`authService.startSignInWithApple()` but read neither `authService.errorMessage` nor
`authService.isLoading`. No Apple Account on the device, or a Firebase token-exchange failure,
and the member's tap produced nothing on screen — no notice, no spinner, no VoiceOver
announcement, and tapping again did the same thing. The shipped `SignInView.swift:51-79` has
drawn all three since launch.

## TDD

**Red** — `TitheTests/SignInThresholdTests.swift`, two pins added (using the existing
`RedesignSourceScan` helper, `TitheTests/RedesignSourceScan.swift` — the brief's assumed name was
correct, no substitute needed):

- `test_theRedesignedSignInDrawsTheAuthErrorAndTheWait` — source-scans `SignInScreen.swift` for
  `noticeLine` / `TitheAccessibility.announce` / `var errorLine: String?` / `var isWorking: Bool`,
  and `RedesignOnboardingContainerView.swift` for `errorLine: authService.errorMessage` /
  `isWorking: authService.isLoading`.
- `test_aCancelledSignInIsSilent` — pins `AuthService.memberMessage(for:)` returning `nil` for
  `.canceled`, the shipped strings for `.unknown` / `.failed`. Required `@MainActor` on the test
  method (`AuthService` is `@MainActor`; precedent `ConvergencePinTests.swift:65`).

Recorded red output (first run, before implementation):

```
Test Case '-[TitheTests.SignInThresholdTests test_theRedesignedSignInDrawsTheAuthErrorAndTheWait]' started.
.../SignInThresholdTests.swift:117: error: ... XCTAssertTrue failed - the panel must draw the auth error line
.../SignInThresholdTests.swift:118: error: ... XCTAssertTrue failed - a line nobody can see is the silent failure again
.../SignInThresholdTests.swift:120: error: ... XCTAssertTrue failed - the message is injected, never invented here
.../SignInThresholdTests.swift:121: error: ... XCTAssertTrue failed - the wait is injected
.../SignInThresholdTests.swift:123: error: ... XCTAssertTrue failed - wired to the real service fact
.../SignInThresholdTests.swift:124: error: ... XCTAssertTrue failed - wired to the real service fact
Test Case '-[TitheTests.SignInThresholdTests test_theRedesignedSignInDrawsTheAuthErrorAndTheWait]' failed (0.321 seconds).
Executed 10 tests, with 6 failures (0 unexpected)
```

`test_aCancelledSignInIsSilent` was already green on this first run — it pins EXISTING
`AuthService` behavior (see "the cancel behaviour" below), not new behavior; correct, not a bug
in the pin.

**Green** — after implementation, `SignInThresholdTests`: 10/10 executed, 0 failures.

## Implementation

- `Tithe/Screens/Redesign/SignInScreen.swift` — added `errorLine: String? = nil` and
  `isWorking: Bool = false` beside the existing `toCreateAccount`/`toSignInWithApple` (both
  defaulted, so every existing fixture call site is unchanged). Added `noticeLine`
  (`SignInScreen.swift:295-313`) — the same recipe as `LinkCheckingScreen.noticeLine`
  (`:94-107`): `subtitleSmall` at `TitheOpacity.faint`, `titheLineBox`, `fixedSize`,
  `.onAppear { TitheAccessibility.announce(errorLine) }`. Inserted between `appleButton` and
  `backTextButton` in `panelBlock`. `appleButton` gained a `ProgressView` in its `HStack`
  (labelled `Copy.working`, the shipped `"Signing in"` from `SignInView.swift:70`),
  `.disabled(isWorking)`, `.opacity(isWorking ? TitheOpacity.heavy : 1)`; `backTextButton` gained
  `.disabled(isWorking)`.
- `Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift` — the `.signIn` case
  now passes `errorLine: authService.errorMessage` / `isWorking: authService.isLoading` (no new
  flag site — inside the existing `.signIn` case, which this file's switch already carries with
  no `#if REDESIGN_ENABLED` guard of its own).
- `Tithe/Debug/DebugScreenRouter.swift` / `Tithe/Debug/ScreenFixtures.swift` — DEBUG-fenced fixture
  inputs `-titheSeedSignInError` / `-titheSeedSignInWorking` (`ScreenFixtures.signInErrorLine(
  arguments:)` / `.signInIsWorking(arguments:)`) let the `.signIn` router case render the
  Noticed/Working panel states directly, without ever driving Apple sign-in. No new `ScreenNode`
  case was added (would have moved `DebugScreenRouterPinTests`'s pinned `allCases.count == 104`
  and its dependent pins — out of scope for this task), so the screen universe count is
  unchanged.
- `AuthService.swift` — **not edited.** `git diff --stat -- Tithe/Services/AuthService.swift`
  prints nothing.

## Strings (all shipped, none new; register rows below)

| String | Source | Redesign draw site |
|---|---|---|
| "Signing in needs an Apple Account on this device. Add one in Settings, then try again." | `CopyBank.SignIn.errorNoAppleAccount`, `CopyBank.swift:85` | `SignInScreen.swift:301-313` (`noticeLine`) |
| "Sign in did not complete. Try again." | `CopyBank.SignIn.errorGeneric`, `CopyBank.swift:88` | `SignInScreen.swift:301-313` |
| "Apple didn't send back what sign-in needs. Try again." | `CopyBank.SignIn.errorInvalidCredential`, `CopyBank.swift:94` | `SignInScreen.swift:301-313` |
| "Signing in" | `SignInScreen.Copy.working`, mirrors `SignInView.swift:70` | `SignInScreen.swift:330` (`accessibilityLabel`) |

All three error strings are drawn by the shipped `SignInView.swift:51-59`; the VoiceOver label is
`SignInView.swift:70`. Four rows appended to
`.planning/audits/2026-09-14-copy-and-docs-audit/copy-register.csv` (Python `csv`,
`lineterminator='\n'`), status `final`, note "existing string, new surface — shipped at
SignInView.swift:52-59 / :70, CopyBank.swift:85,88,94; hunt #6, 2026-09-20".
`git diff --stat` on the register shows only the 4 new rows (`4 insertions(+)`), no reformatting.

## The cancel behaviour (verified in code, not restyled)

`AuthService.memberMessage(for:)` (`AuthService.swift:143-159`) already returns `nil` for
`ASAuthorizationError.canceled` (`:148-150`, comment: "The member changed their mind — not an
error, no message") — a member who cancels Apple's sheet sees nothing today, and that is by
design (Gap Audit G7 in the plan). `noticeLine` draws nothing for a `nil` `errorLine`, so this
behavior is preserved unchanged, and `test_aCancelledSignInIsSilent` pins it (was already green
before implementation — it pins existing `AuthService` behavior, not the new screen code). No
finding here: this is not a silent-failure regression, it is intentional and already correct.

## Mutants

- **signin-notice-gone** (named in the brief: "delete `noticeLine` from `panelBlock`"). Deleting
  only the call site inside `panelBlock` does NOT kill the pin, because the source-scan test
  checks for the literal substring `"noticeLine"` anywhere in the file, and the property
  declaration's name still matches. Deleting the entire `noticeLine` property (declaration +
  doc comment + call site) does kill it — `test_theRedesignedSignInDrawsTheAuthErrorAndTheWait`
  failed on its first assertion ("the panel must draw the auth error line"), 2 failures. Restored
  from the pre-mutation file; `git diff` confirms `SignInScreen.swift` is back to the implemented
  (41-insertion) state.
- **signin-cancel-speaks** (`return CopyBank.SignIn.errorGeneric` for `.canceled` instead of
  `nil`). Killed `test_aCancelledSignInIsSilent` (1 failure, the `XCTAssertNil` assertion).
  Restored via `Edit`; `git diff --stat -- Tithe/Services/AuthService.swift` confirms no diff
  remains (AuthService.swift was never actually part of the fix — this was mutation-testing an
  existing pin, not code this task changed).

## Test runs (`TitheTests`, simulator `E8ABAB3C-B453-4E75-99E2-B8084043B39E`, DerivedData
`tithe-proposals`)

| Class | Executed | Failures |
|---|---|---|
| `SignInThresholdTests` | 10 | 0 |
| `OnboardingFinalScreensPinTests` | 15 | 0 |
| `RedesignDesignLinterTests` | 9 | 0 |
| `RedesignCorpusAccessibilityTests` | 16 | 0 |
| `RedesignOnboardingContainerPinTests` | 2 | 0 |
| `ReleaseFixtureBoundaryPinTests` | 11 | 0 |
| `DebugScreenRouterPinTests` | 18 | 0 |

## Full suite

`xcodebuild test -scheme Tithe` (no `-only-testing`), same simulator/DerivedData: **2600 tests
executed, 4 skipped, 0 failures.** Plan's stated base before this task was 2598 (`MIN_IOS_TESTS
2597` + 1 for `e3d2b8f`); this task adds 2 (`test_theRedesignedSignInDrawsTheAuthErrorAndTheWait`,
`test_aCancelledSignInIsSilent`) → 2598 + 2 = 2600, exact match. `scripts/ship-check.sh`'s
`MIN_IOS_TESTS` floor is left at 2597 per the plan's "the final close-out bumps the floor once" —
not this task.

## Builds

- Debug, simulator `E8ABAB3C-…`, DerivedData `tithe-proposals`: **BUILD SUCCEEDED**.
- Release, same destination/DerivedData: **BUILD SUCCEEDED**.

## Hard limits verified

- `AuthService.swift`: no diff.
- `Tithe.xcodeproj/project.pbxproj`: no diff (no new test file was needed).
- Flag-site count: `grep -rc "#if REDESIGN_ENABLED" Tithe --include='*.swift'` sums to **34**,
  unchanged.
- No new member-facing string: all four register rows are `existing string, new surface`.

## Captures

All at `.planning/redesign/signin-auth-states/`, simulator iPhone 17 Pro (E8ABAB3C-B453-4E75-
99E2-B8084043B39E), Debug, text size 100%, fixture route (`-titheScreen signIn`), status bar
overridden to 9:41 (cleared after capture). The Apple control was never tapped in any capture.

- **threshold-before.png** / **threshold-after.png** — the threshold screen (before tapping
  anything), captured from a build with `SignInScreen.swift` and `DebugScreenRouter.swift`
  temporarily reverted to their pre-fix `HEAD` content (before), then from the real implemented
  build (after). `cmp threshold-before.png threshold-after.png` → **identical, exit 0.** The
  threshold screen is untouched by this fix (the diff only touches `panelBlock`/`appleButton`/
  `backTextButton`, never `thresholdBlock`), and the byte-identical result confirms it.
- **panel-normal.png** — reached by tapping "Sign in" (never the Apple control) from the
  threshold; no error, no loading; pixel-identical in shape to the pre-fix panel (the notice view
  builder renders nothing for `nil`).
- **panel-error.png** — launched with `-titheSeedSignInError` (DEBUG fixture, never a driven Apple
  sign-in), then the same "Sign in" tap. Shows the notice line "Signing in needs an Apple Account
  on this device. Add one in Settings, then try again." at the faint ink tier below the Apple
  button, no failure colour, no modal. The panel visibly grows upward and the Apple button/back
  button remain tappable.
- **panel-loading.png** — launched with `-titheSeedSignInWorking`, same tap. Shows the Apple
  button dimmed (`TitheOpacity.heavy`) with a small `ProgressView` in its trailing slot
  (accessibility label "Signing in"); no notice line; Back is also visibly dimmed/disabled.

I looked at all five images before writing this file.

**Panel-height delta.** Comparing the Apple button's screen row-range between `panel-normal.png`
(y≈2225–2398px, 3x scale) and `panel-error.png` (y≈2053–2226px): the button moved up by
**172px = 57.3pt**. This matches layout math almost exactly: the notice's two wrapped lines at
`subtitleSmall` (14pt / 1.40 line height ≈ 19.6pt/line × 2 ≈ 39.2pt) plus one additional
`Metrics.panelGap` (18pt) inserted between `appleButton` and `backTextButton` = 39.2 + 18 =
57.2pt. The `backTextButton`'s own screen position is unchanged between the two captures (both
at y≈2467–2502px) — `panelBlock` is bottom-anchored inside `ZStack(alignment: .bottom)`, so
`Back`'s distance from the screen's bottom edge is fixed regardless of notice height; everything
above `Back` (the notice, the Apple button, the kicker) shifts up by the added height instead.

## Commits (this branch)

1. `fix(sign-in): the redesigned sign-in renders auth errors and the wait (hunt #6)` — code:
   `SignInScreen.swift`, `RedesignOnboardingContainerView.swift`, `DebugScreenRouter.swift`,
   `ScreenFixtures.swift`, `TitheTests/SignInThresholdTests.swift`.
2. `docs(register): four shipped sign-in strings recorded on the redesign surface` — the copy
   register CSV rows, the captures, and this file.

## Concerns / notes for the founder

- The brief cited `RedesignSourceScan` as the file's source-scan helper "if the file's source
  helper is not `RedesignSourceScan`, use the one it has" — it turned out `RedesignSourceScan`
  really is the shared helper (`TitheTests/RedesignSourceScan.swift`, landed in a prior fix
  round), so no substitution was needed; used it directly.
- No `ScreenNode` case was added for the two new fixture states (would require moving
  `DebugScreenRouterPinTests`'s pinned counts, out of scope); instead the existing `.signIn`
  router case reads two new DEBUG-only launch flags. `ReleaseFixtureBoundaryPinTests` and
  `DebugScreenRouterPinTests` both stay green (29/29 executed, 0 failures).
