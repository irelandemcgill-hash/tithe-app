# Audit client fixes (2026-09-22), Task 1 captures: link complete draws the member's own account

Branch `staged/audit-client-fixes`, worktree `~/Tithe-staged-audit`. STAGED, unlanded. The
headline template is PROPOSED P-68 (pending copy review), never granted.

## Capture conditions

- Simulator: iPhone 17, UDID `3B1D3859-0777-4F3F-AFF6-BEE14DA67F54`
- Configuration: Debug (`REDESIGN_ENABLED` is in the Debug compilation conditions)
- Text size: `xcrun simctl ui <id> content_size` reads `large` (the simulator's setting, unchanged)
- Status bar overridden to 9:41 / 4 bars / wifi 3 / charging 100% for the shots, cleared after
- DerivedData: `~/Library/Developer/Xcode/DerivedData/tithe-lane-origmac`, `COMPILATION_CACHE_ENABLE_CACHING=NO`

## 1. `linkComplete-fixture-BEFORE.png`

Built from the UNEDITED tree at `f9b0ba44` (this branch's base for Task 1). Launch args:
`-titheScreen linkComplete` (`DebugScreenRouter`'s bare `LinkCompleteScreen()`). Data: none, the
fixture literal `Copy.headline` ("Chase Checking, ending 4289.").

## 2. `linkComplete-fixture-AFTER.png`

Same launch, built from the Task 1 tree. `cmp` against the BEFORE capture: identical (exit 0,
no output). The fixture route passes no `account` and `isLiveRoute` defaults `false`, so the
literal still draws and nothing else moved.

## 3. `linkComplete-live-seeded-AFTER.png`

The live route (`RedesignOnboardingContainerView.liveLinkAccountsFlow`, `liveBridge != nil`),
reached through two EXISTING DEBUG seams, no new seam added:

1. `xcrun simctl launch <sim> com.takeyourtithe.tithe -titheSeedObligation fulfillLinked`
   writes the REAL Keychain records through `LinkedAccountStore.save(_:role:)`
   (`ObligationSeed.apply`, `Tithe/Debug/ObligationSeed.swift:61-70`): source Chase Checking
   4021, destination Chase Savings 7734. Terminated after 5 s.
2. `SIMCTL_CHILD_TITHE_START_SCREEN=14 SIMCTL_CHILD_TITHE_START_METHOD=future xcrun simctl
   launch <sim> com.takeyourtithe.tithe` (`OnboardingScreen.linkAccounts.rawValue == 14`;
   `applyDebugStartOverridesIfNeeded`, `OnboardingState.swift:355-370`). `OnboardingState.init`
   loads both Keychain roles (`:319`, `:322`), `initialStep(sourceLinked: true, destinationLinked:
   true)` lands on `.complete`, and the flow passes `state.destinationAccount` first.

Visible result: "Chase Savings, ending 7734." (the DESTINATION record, not the source's 4021).
Every other pixel matches the fixture capture by eye (same sub-line, row, footnote, pill).

Cleanup: `-titheSeedObligation clearAccounts` wiped both Keychain roles after the shot.

## Not captured

The live route's "no account on record" state (empty headline slot, sub-line alone) is not
reachable by restore: `initialStep` lands on `.complete` only when BOTH roles are present, and
the in-session path sets `destinationAccount` before moving to `.complete`. It is pinned by
`BranchesPinTests.test_linkCompleteHeadlineFallsBackToTheFixtureOnlyOffTheLiveRoute` instead.

## Pre-existing, not this task

On BOTH the BEFORE and AFTER fixture captures the footnote ("Tithe watches for the transfer …")
sits under the Continue pill at the bottom-left (a "Ca" fragment peeks out beside the pill).
Present on the unedited tree; carried, not touched here.
