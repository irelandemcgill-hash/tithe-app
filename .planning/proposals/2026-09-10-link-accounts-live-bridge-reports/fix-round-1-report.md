# Task 6 fix round 1 report: live link bridge review fixes (ruling S8)

Lane base: `a24acdb` (redesign-2026-09, worktree `/Users/irelandmcgill/Tithe/.claude/worktrees/redesign`).
Proposal branch: `proposal/link-accounts-live-bridge`, worktree
`/Users/irelandmcgill/Tithe/.claude/worktrees/proposal-link`, reviewed head `adbcb8d`, this
round's new head `13c12cd`.

## Status

DONE. Applies the review's I1, I2, M1, M3, and M4 fixes on the proposal branch only; the
lane's own `Tithe/` and `TitheTests/` trees are unchanged (`git diff --stat
a24acdb..HEAD -- Tithe TitheTests` on the lane is empty). Nothing was applied, pushed, merged,
or deployed. `LinkAccountsHandoff.swift` and `Screen9B_LinkAccounts.swift`'s substantive lines
were not touched, so the review's shasum-verified mutants (p, q) still stand.

## What changed, per issue

**I1 (a pending presentation can outlive the flow and re-present on return).**
`Tithe/Screens/Redesign/Integration/LinkAccountsLiveBridge.swift`:

- New `private var generation = 0` and `func abandonPresentation()`: resumes any pending
  continuation with `.exited`, calls `bankService.handleExit()`, clears `pendingLinkToken`,
  and bumps `generation`.
- `requestLink` captures `generation` before its `fetchLinkToken()` await and returns
  `.exited` (rather than presenting or synthesizing a mock success) if the counter moved
  while it awaited.

`Tithe/Screens/Redesign/Integration/RedesignLinkFlow.swift`: the sheet modifier
(`LinkAccountsPlaidSheetModifier`) gains `.onDisappear { bridge.abandonPresentation() }`.

Tests added to `TitheTests/LinkAccountsLiveBridgeTests.swift`, exactly as the review specified:
`test_abandonPresentation_duringPresentPlaidLink_returnsExitedAndClearsState` (test a) and
`test_abandonPresentation_duringRequestLinkFetch_returnsExitedAndNeverPresentsPlaid` (test b).

**I2 (no in-flight guard on the bridge itself).**
`LinkAccountsLiveBridge.swift`: new `private var isRequestInFlight = false`; `requestLink`
guards `!isRequestInFlight` (returns `.failed` otherwise), sets it true, and `defer`s the
reset; `presentPlaidLink` guards `pendingContinuation == nil` (returns `.failed` otherwise).

Test added: `test_requestLink_secondConcurrentCall_refusesWhileFirstInFlight`, two calls on a
mock `BankConnectionService`, the second issued once the first has entered its
`fetchLinkToken()` await (checked via `linkState == .loading`); asserts the first resolves
`.linked` and the second `.failed`.

**M1 (the mock source path omitted the shipped `reset()`).**
`LinkAccountsLiveBridge.swift`'s `resolve(purpose:...)`, `.source` case: after
`LinkAccountsHandoff.linkSource` returns, calls `bankService.reset()` when
`bankService.mode == .mock`, matching the shipped mock branch's own `reset()`
(`Screen9B_LinkAccounts`'s mock-mode `Task` closure, outside the handoff). The shipped
screen's 0.8s beat before that `reset()` is the screen's own animation timing, not part of the
money-path sequence; the bridge does not reproduce it, and the proposal doc now says so
explicitly.

**M3 (cosmetic em-dash-to-colon edits to shipped comment lines).** Reverted, restoring the
shipped text exactly (verified against `git show c726435:Tithe/Screens/Screen9B_LinkAccounts.swift`):

- `Screen9B_LinkAccounts.swift`: the four comment-only hunks (`// Use existing
  BankConnectionService flow`, `// ...match verification stays non-blocking`, and both `//
  Mock mode: no backend wiring` lines).
- `RedesignLinkFlow.swift:15`'s doc-comment line (`"later screen/state" ... anticipates`): this
  one line's em-dash-to-colon edit was cosmetic only (unrelated to the substantive doc-comment
  additions on the surrounding lines, which this round left as-is), so it was reverted to the
  shipped text; the file's other Task 6 additions are new content and were not swept for house
  style, per ruling S3.

**M4 (prose rules on this round's own new content).**
`TitheTests/RedesignOnboardingContainerPinTests.swift`: the dash in the `wiredCases` comment,
between "call)" and "this branch's own container flip", replaced with a colon.
`TitheTests/LinkAccountsLiveBridgeTests.swift`: the mutant (p) doc comment's wording about the
stubbed funding source's report reworded to say "refusal" rather than the banned word; the
assertion message about `reset()` running reworded to name the funding source not being
created, rather than the banned word. (`test_requestLink_tokenFetchFailure_returnsFailed`'s
identifier was left as-is; it is a pre-existing test name, not a comment or assertion message,
and was not named by the review.)

**M2 and M5**, doc-only corrections, made directly in
`.planning/proposals/2026-09-10-link-accounts-live-bridge.md`: one sentence naming the moved
`reset()` (M2); two sentences correcting which branch logs the member line and where a
funding-source refusal is logged (M5), plus the garbled closing paragraph rewritten clearly.

## Tests and mutants

Focused (foreground, `-derivedDataPath ~/Library/Developer/Xcode/DerivedData/tithe-proposal-link`,
simulator `A4A9C095-2498-4583-8DB7-53A7713106F0`, unique `-resultBundlePath` per run):

- `LinkAccountsHandoffTests` (7), `LinkAccountsLiveBridgeTests` (9, three new),
  `RedesignLinkFlowModelTests` (10), `RedesignOnboardingContainerPinTests` (2): **28/28
  passed, 0 failed** (`focused1-1789086500.xcresult`). No `Screen9B_LinkAccounts`-specific
  test file exists in the suite to run separately.
- Full suite (`fullsuite-1789086586.xcresult`): **2084 total, 2080 passed, 4 skipped
  (pre-existing), 0 failed.** 2081 (the reviewed head's total) + 3 new tests = 2084, exactly
  the new total; no other test count moved. Floor untouched.

Named mutants, both against `LinkAccountsLiveBridge.swift`, baseline shasum
`4dff6233dbf46047940ae408be8aa5091bd850aaa707181d2f85eebd479825cf`:

- **(r) remove the generation check** (`guard requestGeneration == generation else { return
  .exited }` deleted from `requestLink`). Mutated shasum
  `9d0fce98395520d1b584e51f59194107ac8fb3781f6ac2af523d5701d82f8e22`
  (`mutant-r-1789086764.xcresult`): `LinkAccountsLiveBridgeTests` 8/9 passed, 1 failed,
  `test_abandonPresentation_duringRequestLinkFetch_returnsExitedAndNeverPresentsPlaid` failed
  as expected (`XCTAssertEqual failed: ("linked(...)") is not equal to ("exited")`). Restored;
  shasum matched the baseline exactly.
- **(s) remove the in-flight guard** (the `guard !isRequestInFlight`/`isRequestInFlight =
  true`/`defer` block deleted from `requestLink`). Mutated shasum
  `74aabcb31f16c3dd36e6b14327196e7469b10ff4e367f263d95bd0fb41ba244f`
  (`mutant-s-1789086888.xcresult`): `LinkAccountsLiveBridgeTests` 8/9 passed, 1 failed,
  `test_requestLink_secondConcurrentCall_refusesWhileFirstInFlight` failed as expected
  (`XCTAssertEqual failed: ("linked(...)") is not equal to ("failed") - a second call while one
  is in flight refuses outright`). Restored; shasum matched the baseline exactly.

Post-restore re-run (`postrevert-1789086987.xcresult`): `LinkAccountsLiveBridgeTests` +
`LinkAccountsHandoffTests` 16/16 passed, 0 failed.

`LinkAccountsHandoff.swift` shasum, confirmed unchanged from the original review:
`cef05327c265230f2086907f7b8468cd3125bd01dfd51e81981517a200888407`. Named mutants (p) and (q)
from the original review stand.

Build: `xcodebuild build` with the same DerivedData and simulator, `** BUILD SUCCEEDED **`,
before committing.

## Patch and lane verification

```
git -C /Users/irelandmcgill/Tithe/.claude/worktrees/proposal-link diff c726435..HEAD > .planning/proposals/2026-09-10-link-accounts-live-bridge.patch
```

from the lane worktree, then:

```
git apply --check .planning/proposals/2026-09-10-link-accounts-live-bridge.patch
```

confirmed clean. `git diff --stat a24acdb..HEAD -- Tithe TitheTests` on the lane is empty
(lane `HEAD` moves from `a24acdb` to this docs-only commit; nothing under `Tithe/`/`TitheTests/`
on the lane changed).

## Concerns (disclosed, none blocking)

1. Same carried items as the original task report: no redesign surface for a link error line
   (designer item), and Dwolla's retirement means the live branch cannot presently succeed
   (mirrored, not fixed).
2. The `RedesignLinkFlow.swift:15` doc-comment revert reintroduces one em dash into the file,
   restoring shipped text rather than sweeping it for house style, per ruling S3 (Swift
   comments follow the file's own house style and are not swept) and the review's own M3 fix
   guidance (drop the cosmetic hunks rather than rewording the report).

## Commits

- Proposal branch (`proposal/link-accounts-live-bridge`): `13c12cd` -
  `fix(proposal): live link bridge abandons a pending presentation and guards in-flight
  requests (Task 6 review I1, I2, M1, M3, M4)`.
- Lane (`redesign-2026-09`): docs-only commit re-cutting the patch and updating the proposal
  document and reports under `.planning/proposals/` (see the lane's own git log for the exact
  SHA; the lane's `Tithe/`/`TitheTests/` trees are unchanged by it).
