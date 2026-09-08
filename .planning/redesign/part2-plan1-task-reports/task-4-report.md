### Task 4: Sign-in and permissions (2 nodes) — Report

Branch `redesign-2026-09`, worktree `/Users/irelandmcgill/Tithe/.claude/worktrees/redesign`.
Commit: `856994b` `feat(redesign): signIn and permissions behind REDESIGN_ENABLED —
AuthService and the three permission services`.

## What was implemented

- `Tithe/Screens/Redesign/Integration/RedesignPermissionsBridge.swift` (new) — a pure
  dispatcher, `@MainActor func request(_ step: PermissionsScreen.Step) async`, switching
  `.screenTime`/`.notifications`/`.health` to injected closures and `.done` to a no-op.
  `static func live(focus:notifications:health:)` wires the three closures to the exact
  shipped calls `PermissionsSequenceView.swift:797,804,813` makes: `focus.requestAuthorization()`,
  `notifications.requestAuthorization()`, `health.requestAuthorization()` — the container
  passes `NotificationService.shared` as the `notifications` argument, so at the call site
  this is the same singleton the shipped sequence reaches.
- `TitheTests/RedesignPermissionsBridgeTests.swift` (new) — the brief's
  `test_eachStepCallsExactlyItsService` verbatim, plus `test_doneRequestsNothing` (an
  isolated assertion that `.done` alone requests nothing, so a regression that makes `.done`
  fall through can't hide behind the ordering assertion).
- `RedesignOnboardingContainerView.swift` — `.familyControls` now renders
  `PermissionsScreen(primaryAction:)` wired to a `permissionsBridge` computed property
  (`RedesignPermissionsBridge.live(focus: focusAuthService, notifications:
  NotificationService.shared, health: healthKitService)`); `.signIn` now renders
  `SignInScreen(toSignInWithApple:)` plus `.onChange(of: authService.currentUser)`. Added
  three new `@EnvironmentObject`s (`authService`, `focusAuthService`, `healthKitService`) —
  all three already injected by Gate 1's modifier chain in `TitheApp.swift` (confirmed at
  `:462,466,468`), so no `TitheApp.swift` edit was needed.
- `Tithe.xcodeproj/project.pbxproj` — four consistent entries (PBXBuildFile,
  PBXFileReference, group child, Sources-phase entry) each for
  `RedesignPermissionsBridge.swift` (app target) and `RedesignPermissionsBridgeTests.swift`
  (TitheTests target). Fresh 24-hex ids generated with `openssl rand -hex 12`.
  `plutil -lint` OK after both insertions.

### Rulings applied (controller brief overrides)

- **R12** — `PermissionsScreen`'s primary pill is `Button(action: { primaryAction(step);
  advance() })` (`PermissionsScreen.swift:376`); its Later button (`:143`) calls the screen's
  own `advance` directly and its Back control calls its own `goBack` (`:398`) — `laterAction`/
  `backAction` (declared `:54-55`) are never invoked by the screen body. Constructed
  `PermissionsScreen(primaryAction:)` only, left `laterAction`/`backAction` at their `{}`
  defaults, with a comment citing those exact lines. Dropped the brief's `test_laterAdvances`
  pin and its mutant (b) — a source-scan test for `laterAction: { state.advance() }` would
  assert a string that is never written and is dead code if it were.
- **R13** — the bridge's `request(step)` is fired inside `Task { }` without being awaited
  before the screen advances (the screen has already stepped `step` forward synchronously by
  the time the async body runs, per R12's citation). The container advances the SHIPPED state
  machine (`state.advance()`) only when `step == .done`. Did not edit `PermissionsScreen`.
  Screen Time denial is NOT handled at this node — the shipped `PermissionsSequenceView`
  blocks and routes to the gate screen on denial; that app-level gate cover is a later task's
  job (flagged, not silently dropped).
- **R14** — `SignInScreen` invokes only `toSignInWithApple` (`SignInScreen.swift:290`, inside
  `appleButton`); `toCreateAccount` (declared `:52`) is never called anywhere in the screen
  body (the outline pill sets local `view = .create`, not the closure). Wired
  `toSignInWithApple` to exactly `Screen3_SignIn.swift:444`'s logic (`if authService.currentUser
  != nil { state.advance() } else { authService.startSignInWithApple() }`, `isSignedIn`
  inlined from `Screen3_SignIn.swift:240`) and added `.onChange(of: authService.currentUser)`
  mirroring `Screen3_SignIn.swift:313-314` verbatim. `toCreateAccount` left at its `{}`
  default with a comment. No email sheet presented.

## TDD evidence

RED (bridge doesn't exist yet — only the test file + its 4 pbxproj entries added):
```
xcodebuild test -project Tithe.xcodeproj -scheme Tithe -configuration Debug \
  -destination "id=A4A9C095-2498-4583-8DB7-53A7713106F0" \
  -derivedDataPath "$DD" -only-testing:TitheTests/RedesignPermissionsBridgeTests \
  -resultBundlePath "$DD/ResultBundles/red-bridge-*.xcresult"
```
→ `error: cannot find 'RedesignPermissionsBridge' in scope` (`RedesignPermissionsBridgeTests.swift:14`),
cascading errors at `:17,27,30`. `Testing failed`.

GREEN (bridge added, its 4 pbxproj entries added):
```
xcodebuild test ... -only-testing:TitheTests/RedesignPermissionsBridgeTests \
  -resultBundlePath "$DD/ResultBundles/green-bridge-*.xcresult"
```
→ `** TEST SUCCEEDED **`. `xcrun xcresulttool get test-results summary --path <bundle>`:
`"passedTests" : 2, "failedTests" : 0, "totalTestCount" : 2`.

## Both builds

- Debug (`REDESIGN_ENABLED` is baked into `SWIFT_ACTIVE_COMPILATION_CONDITIONS` for the Debug
  config, `project.pbxproj:2860`): `xcodebuild build -configuration Debug -destination
  "id=$UDID" -derivedDataPath "$DD"` → `** BUILD SUCCEEDED **`.
- Release: `xcodebuild build -configuration Release -destination "id=$UDID" -derivedDataPath
  "$DD"` → `** BUILD SUCCEEDED **` (Release excludes `REDESIGN_ENABLED`, so this build
  exercises the shipped-container path and confirms `RedesignPermissionsBridge.swift`
  compiles unconditionally — it is not itself gated).

## Full suite (final run)

```
xcodebuild test -project Tithe.xcodeproj -scheme Tithe -configuration Debug \
  -destination "id=$UDID" -derivedDataPath "$DD" \
  -resultBundlePath "$DD/ResultBundles/full-suite-*.xcresult"
```
`xcrun xcresulttool get test-results summary`:
`"totalTestCount" : 1895, "passedTests" : 1891, "skippedTests" : 4, "failedTests" : 0`.

1895 = 1893 (prior suite total) + 2 new bridge tests. 0 failed.

## Binary shasum (Debug build installed for capture)

```
shasum -a 256 "$DD/Build/Products/Debug-iphonesimulator/Tithe.app/Tithe"
31b34de8fc1cd0585a1b67a2af555a13e263ae7e01e51a89285a8375f32e636d
```
Installed with `xcrun simctl install "$UDID" "$DD/Build/Products/Debug-iphonesimulator/Tithe.app"`.

## Visual proof (2 nodes)

| node | seeded args | cmp | compare.mjs % |
|---|---|---|---|
| signIn | `-titheSeedOnboarding signIn` | silent (byte-identical) | 1.38% (threshold 4.5%, photo screen) — PASS |
| permissions | `-titheSeedOnboarding familyControls` | silent (byte-identical, on second capture — see note) | 2.17% (threshold 4.5%, photo screen) — PASS |

Fixture route captured with `-titheScreen signIn` / `-titheScreen permissions` (the
`DebugScreenRouter.ScreenNode` case names, `DebugScreenRouter.swift:81` — NOT
`familyControls`, which is only the shipped `OnboardingScreen` case name used by the seeded
route). Capture recipe per node: `xcrun simctl terminate; xcrun simctl launch --args <ARGS>;
sleep 4; xcrun simctl io screenshot`, status bar overridden to `9:41`/full signal/100%
charged before every capture per `05-VISUAL-VERIFICATION.md` §2.

**Note on the first `permissions` capture**: the first cmp attempt showed a 1-byte-offset
diff; pixel-diffed it (PIL `ImageChops.difference`) and found exactly 51 differing pixels
confined to bbox `(414,67)-(792,149)` — precisely the Dynamic Island capsule region
`compare.mjs`'s own header comment measures and masks (`x:[415,790] y:[42,151]`), i.e.
cosmetic OS-chrome jitter between two separate app launches, not a rendering difference from
the wiring. Re-captured both shots back-to-back with the status bar override freshly
reapplied immediately before each launch; `cmp` came back silent on the retry. Both
`compare.mjs` percentages (1.38%/2.17%) are pre-existing screen-fidelity numbers from the
batch that built `SignInScreen`/`PermissionsScreen` themselves (not new to this wiring task)
— both already pass the FD-11 threshold (4.5% for photo/statement screens) with a
band-attribution notice printed per FD-11's mandatory-attribution rule (not a new finding;
not chased further here since this task only wires the pre-existing screens into the
container, does not rebuild them).

Status bar override cleared (`xcrun simctl status_bar "$UDID" clear`) after captures, ahead
of the controller's live walk.

## Functional-check substitutes (per ruling 6 — synthetic tap injection does not work on
this machine for `TithePillButton`, confirmed again not re-attempted beyond the Task 3
finding)

- **(a) Bridge behavior** — `test_eachStepCallsExactlyItsService` (brief's own test) plus the
  added `test_doneRequestsNothing`; both pass (GREEN evidence above); the mutant below proves
  the test actually discriminates.
- **(b) Sign-in wiring** — read and cited `Screen3_SignIn.swift:313-314` (the `.onChange`) and
  `:444` (the Apple-button action) directly in the container's `.signIn` case comment
  (`RedesignOnboardingContainerView.swift:71-79`); the container's closure is a byte-for-byte
  match of that logic (see Rulings above).
- **(c) Screen Time entry point** — cited `FocusAuthorizationService.requestAuthorization()`
  at `FocusAuthorizationService.swift:277` in the bridge's `live(...)` doc comment. No debug
  log line added (none exists in the shipped path to mirror).
- **Pending**: the live tap walk (Screen Time ask → FamilyControls system sheet screenshot;
  Later → advances to `.appSelection`; Sign in with Apple tap → invokes the OS sheet) is left
  for the controller to drive with a simulator tool, per the brief's own instruction.

## Mutant (bridge `.health` → calls `requestNotifications`)

- Pre-mutant shasum of `RedesignPermissionsBridge.swift`:
  `c4ac664be9d04f4e6732bed197efa26360178736ae14e43b3a54f01c5882b930`.
- Change: `case .health: await requestHealth()` → `case .health: await requestNotifications()`.
- Test run (`-only-testing:TitheTests/RedesignPermissionsBridgeTests`): `test_doneRequestsNothing`
  passed; `test_eachStepCallsExactlyItsService` FAILED:
  `XCTAssertEqual failed: ("["screenTime", "notifications", "notifications"]") is not equal to
  ("["screenTime", "notifications", "health"]") - .done requests nothing`. `** TEST FAILED **`.
- Restored `case .health: await requestHealth()`. Post-restore shasum:
  `c4ac664be9d04f4e6732bed197efa26360178736ae14e43b3a54f01c5882b930` — matches pre-mutant,
  confirming a clean revert.

**Dropped mutant** (brief's mutant (b), container `.familyControls` `laterAction` → `{}`):
dropped per R12 — the container never passes a `laterAction:` argument (the parameter is left
at its default), so there is no `laterAction: { state.advance() }` string in the source for a
source-scan pin to mutate. Encoding that pin would assert a false claim about the wiring.

## Files changed

- `Tithe/Screens/Redesign/Integration/RedesignPermissionsBridge.swift` (new)
- `TitheTests/RedesignPermissionsBridgeTests.swift` (new)
- `Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift` (modified —
  `.signIn`, `.familyControls` cases, three new `@EnvironmentObject`s, `permissionsBridge`
  computed property)
- `Tithe.xcodeproj/project.pbxproj` (modified — 8 new entries, 4 per new file)

## Self-review (against the brief's checklist)

- Bridge is a pure dispatcher with `.done` a no-op: confirmed (`test_doneRequestsNothing`,
  and the mutant proves discrimination).
- `live(...)` calls exactly the three shipped entry points: confirmed against
  `PermissionsSequenceView.swift:797,804,813`.
- Container's `.signIn` closure and `.onChange` mirror `Screen3_SignIn` verbatim: confirmed
  against `Screen3_SignIn.swift:444,313-314`.
- `.familyControls` advances the state machine only on `.done`: confirmed — `if step == .done
  { state.advance() }`, nowhere else.
- Both `cmp` results silent: confirmed (signIn on first capture, permissions on the
  re-capture after ruling out Dynamic Island jitter as the cause of the first diff).
- Release builds: confirmed, `** BUILD SUCCEEDED **`.
- Commit trailer present: confirmed (`Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>`).
- No edits to any file on the HARD RULES do-not-touch list; no redesign screen file outside
  `Integration/` touched; no `git reset --hard`/`checkout --`/`stash drop`/`clean`/`push`; no
  `CODE_SIGNING_ALLOWED=NO`; `ship-check.sh` untouched.
- No new user-facing strings added (comments only); nothing in the diff is member-facing copy.

## Concerns / divergences to flag

1. **Dead parameters** — `PermissionsScreen.laterAction`/`.backAction` and
   `SignInScreen.toCreateAccount` are declared but never called by their own screen bodies
   (confirmed by direct read, not inference) and remain unwired/at-default per R12/R14. This
   is a pre-existing property of those screens, not introduced by this task, but it means a
   future reader who wires those parameters expecting them to fire is wiring dead code.
2. **Screen Time denial divergence** — this node does not reproduce the shipped sequence's
   block-and-gate behavior on a Family Controls denial; that is explicitly out of scope for
   this task (R13) and is the responsibility of the app-level gate task.
3. **Live tap walk pending** — the controller will need to drive the simulator directly (per
   the brief) since synthetic tap injection on `TithePillButton` does not work on this
   machine (carried over from the Task 3 report's finding, not re-diagnosed here beyond
   confirming the constraint still holds and not spending further time on it per instruction).
4. **compare.mjs percentages are pre-existing** — 1.38%/2.17% come from `SignInScreen`'s and
   `PermissionsScreen`'s own construction (an earlier batch), not from this task's wiring;
   both are within threshold and were not re-litigated here.
