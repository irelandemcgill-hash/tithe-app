# Task 6 fix round 1 report: live link bridge abandons a pending presentation and guards in-flight requests (review I1, I2, M1, M3, M4; ruling S8)

Proposal branch `proposal/link-accounts-live-bridge` (worktree
`/Users/irelandmcgill/Tithe/.claude/worktrees/proposal-link`), reviewed head `adbcb8d`, this
round's new head `13c12cd`. Lane `redesign-2026-09` (worktree
`/Users/irelandmcgill/Tithe/.claude/worktrees/redesign`), base `a24acdb`.

## Status

DONE. All five issues named in the review's fix instructions (I1, I2, M1, M3, M4) are closed
on the proposal branch; M2 and M5 are doc-only corrections, made in the proposal document.
`LinkAccountsHandoff.swift` and `Screen9B_LinkAccounts.swift`'s substantive lines were not
touched, so the review's shasum-verified mutants (p, q) still stand unchanged. The patch was
re-cut and `git apply --check` confirmed clean on the lane. Lane `Tithe/`/`TitheTests/` trees
are unchanged (`git diff --stat a24acdb..HEAD -- Tithe TitheTests` empty).

## Edits (proposal branch)

- `Tithe/Screens/Redesign/Integration/LinkAccountsLiveBridge.swift`:
  - I1: new `private var generation = 0`; new `func abandonPresentation()` (resumes any
    pending continuation with `.exited`, calls `bankService.handleExit()`, clears
    `pendingLinkToken`, bumps `generation`); `requestLink` captures the generation before
    `fetchLinkToken()` and returns `.exited` if it moved during the await.
  - I2: new `private var isRequestInFlight = false`; `requestLink` guards on it (`.failed`
    otherwise), sets it, `defer`s the reset; `presentPlaidLink` guards
    `pendingContinuation == nil` (`.failed` otherwise).
  - M1: `resolve(purpose:...)`'s `.source` case calls `bankService.reset()` after
    `LinkAccountsHandoff.linkSource` returns, when `bankService.mode == .mock`.
- `Tithe/Screens/Redesign/Integration/RedesignLinkFlow.swift`: the sheet modifier's `body`
  gains `.onDisappear { bridge.abandonPresentation() }` (I1); the cosmetic em-dash-to-colon
  edit at line 15's pre-existing doc-comment sentence was reverted to the shipped text (M3).
- `Tithe/Screens/Screen9B_LinkAccounts.swift`: the four comment-only em-dash-to-colon hunks
  reverted, restoring the exact shipped text at each line (verified against `git show
  c726435:Tithe/Screens/Screen9B_LinkAccounts.swift`) (M3). No other line touched.
- `TitheTests/LinkAccountsLiveBridgeTests.swift`: three tests added (below); the mutant (p)
  doc comment and one assertion message reworded off the banned word (M4).
- `TitheTests/RedesignOnboardingContainerPinTests.swift`: the em dash in the `wiredCases`
  comment replaced with a colon (M4).

No other file touched. `Tithe.xcodeproj/project.pbxproj` unchanged (no new files this round).

## Interfaces added

- `LinkAccountsLiveBridge.abandonPresentation()`.
- `LinkAccountsLiveBridge`'s private `isRequestInFlight`/`generation` are implementation
  detail, not part of the `LinkAccountsBridge` protocol surface.

## Tests

Three added to `TitheTests/LinkAccountsLiveBridgeTests.swift`:

1. `test_abandonPresentation_duringPresentPlaidLink_returnsExitedAndClearsState` (review's
   test a): starts `presentPlaidLink`, calls `abandonPresentation()` once the token is
   pending, asserts `.exited`, `pendingLinkToken == nil`, `bankService.linkState == .idle`.
2. `test_abandonPresentation_duringRequestLinkFetch_returnsExitedAndNeverPresentsPlaid`
   (review's test b): starts `requestLink` on a mock `BankConnectionService` (1.5s fetch),
   calls `abandonPresentation()` once `linkState == .loading`, asserts `.exited` and
   `pendingLinkToken` never set.
3. `test_requestLink_secondConcurrentCall_refusesWhileFirstInFlight`: a second `requestLink`
   call issued once the first has entered its `fetchLinkToken()` await; asserts the first
   resolves `.linked` and the second `.failed`.

### Focused run

`focused1-1789086500.xcresult` (foreground, `-derivedDataPath
~/Library/Developer/Xcode/DerivedData/tithe-proposal-link`, simulator
`A4A9C095-2498-4583-8DB7-53A7713106F0`): `LinkAccountsHandoffTests` (7),
`LinkAccountsLiveBridgeTests` (9), `RedesignLinkFlowModelTests` (10),
`RedesignOnboardingContainerPinTests` (2): **28/28 passed, 0 failed**
(`xcrun xcresulttool get test-results summary`). No dedicated `Screen9B_LinkAccounts` test
file exists in the suite.

### Full suite

`fullsuite-1789086586.xcresult`: **2084 total, 2080 passed, 4 skipped (pre-existing), 0
failed.** 2081 (the reviewed head's own full-suite total) + 3 new tests = 2084, exactly the
new total; no other count moved. `MIN_IOS_TESTS` floor untouched (not a floor-bump point per
the plan's constraints).

### Build

`xcodebuild build`, same DerivedData and simulator: `** BUILD SUCCEEDED **`.

## Named mutants (r, s)

Baseline `LinkAccountsLiveBridge.swift` shasum (confirmed identical before mutation and after
each restore):

```
4dff6233dbf46047940ae408be8aa5091bd850aaa707181d2f85eebd479825cf  Tithe/Screens/Redesign/Integration/LinkAccountsLiveBridge.swift
```

**(r) remove the generation check.** Deleted `guard requestGeneration == generation else {
return .exited }` from `requestLink`. Mutated shasum
`9d0fce98395520d1b584e51f59194107ac8fb3781f6ac2af523d5701d82f8e22`. Bundle
`mutant-r-1789086764.xcresult` (`LinkAccountsLiveBridgeTests` only): 8/9 passed, 1 failed;
`test_abandonPresentation_duringRequestLinkFetch_returnsExitedAndNeverPresentsPlaid` failed as
expected (`XCTAssertEqual failed: ("linked(...)") is not equal to ("exited")`). Restored;
`shasum -a 256` matched the baseline exactly.

**(s) remove the in-flight guard.** Deleted the `guard !isRequestInFlight else { return
.failed }` / `isRequestInFlight = true` / `defer { isRequestInFlight = false }` block from
`requestLink`. Mutated shasum
`74aabcb31f16c3dd36e6b14327196e7469b10ff4e367f263d95bd0fb41ba244f`. Bundle
`mutant-s-1789086888.xcresult` (`LinkAccountsLiveBridgeTests` only): 8/9 passed, 1 failed;
`test_requestLink_secondConcurrentCall_refusesWhileFirstInFlight` failed as expected
(`XCTAssertEqual failed: ("linked(...)") is not equal to ("failed") - a second call while one
is in flight refuses outright`). Restored; `shasum -a 256` matched the baseline exactly.

**Post-restore re-run** (`postrevert-1789086987.xcresult`): `LinkAccountsLiveBridgeTests` +
`LinkAccountsHandoffTests` 16/16 passed, 0 failed.

**Original mutants (p, q) confirmed still standing.** `LinkAccountsHandoff.swift` was not
touched this round; its shasum matches the original review's cited value exactly
(`cef05327c265230f2086907f7b8468cd3125bd01dfd51e81981517a200888407`).

## Doc corrections (M2, M5), on the lane

Made directly in `.planning/proposals/2026-09-10-link-accounts-live-bridge.md`:

- M2: one sentence in the "Exact call sequence" section naming that `reset()` now runs inside
  the handoff, before the screen's own state writes, with the service-call order itself
  (create, verify, reset) unchanged.
- M5: carried item 1 corrected to say only the token-fetch error branch logs the member line
  (`TitheLog.plaid.error`), and a funding-source refusal is logged separately, inside
  `createDwollaFundingSource` itself (`TitheLog.bank`); the garbled closing paragraph in
  "Apply command" rewritten clearly.
- M1 (doc half): the "Files" section's `LinkAccountsLiveBridge.swift` bullet now states the
  0.8s beat is the shipped screen's own animation timing, not part of the money-path
  sequence, and is not reproduced by the bridge.

## Patch and lane verification

```
git -C /Users/irelandmcgill/Tithe/.claude/worktrees/proposal-link diff c726435..HEAD > .planning/proposals/2026-09-10-link-accounts-live-bridge.patch
```

from the lane, then `git apply --check .planning/proposals/2026-09-10-link-accounts-live-bridge.patch`
confirmed clean. `git diff --stat a24acdb..HEAD -- Tithe TitheTests` on the lane is empty.

## Concerns (disclosed, none blocking)

1. Same carried items as the original task report: no redesign surface for a link error line
   (designer item, unresolved by this round), and Dwolla's retirement means the live branch
   cannot presently succeed (mirrored, not fixed).
2. The `RedesignLinkFlow.swift:15` revert reintroduces one em dash into the file, restoring
   shipped text rather than sweeping it for house style, per ruling S3 and the review's own
   M3 fix guidance (drop the cosmetic hunk rather than rewording the report).

## Commits

- Proposal branch (`proposal/link-accounts-live-bridge`): `13c12cd` -
  `fix(proposal): live link bridge abandons a pending presentation and guards in-flight
  requests (Task 6 review I1, I2, M1, M3, M4)`.
- Lane (`redesign-2026-09`): `docs(proposals): live link bridge patch re-cut after review
  fixes (Task 6 fix round 1)` (docs-only, `.planning/proposals/` only; lane `Tithe/`/
  `TitheTests/` unchanged).

(`.superpowers/` is gitignored on this lane; this report is not part of the commit.)
