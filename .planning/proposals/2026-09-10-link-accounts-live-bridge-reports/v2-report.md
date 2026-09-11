# Task 6 v2 report: link bridge re-based on the witness model, savings-only at V1 (money path; founder converts)

Lane base at the time of this round: `b2a4f5b` (redesign-2026-09, worktree
`/Users/irelandmcgill/Tithe/.claude/worktrees/redesign`).
Proposal branch: `proposal/link-accounts-live-bridge`, worktree
`/Users/irelandmcgill/Tithe/.claude/worktrees/proposal-link`.

Founder rulings, 2026-09-11, verbatim as given: "Go with option 1, savings-only at V1, cut
it." Option 1 is the witness model (an account is linked when Plaid returns it and the
token exchange succeeds, no funding source). Savings-only at V1 hides the Investments
destination until brokerage verification is proven out. Both land in this same staged
proposal.

## Status

DONE. All code and tests live on the proposal branch; the lane's own `Tithe/` and
`TitheTests/` trees are unchanged (`git diff --stat b2a4f5b..HEAD -- Tithe TitheTests` on
the lane is empty). Nothing was applied, pushed, merged, or deployed.

## Step 0: merge

Merged the lane's final fix wave into the proposal branch: `git merge --no-ff
redesign-2026-09` (commit `780c3da`). One conflict, in `RedesignLinkFlow.swift`'s header
comment (the lane's M1 correction versus this branch's Task 6 documentation), resolved by
keeping both. Build succeeded and the focused link test classes
(`LinkAccountsLiveBridgeTests`, `RedesignLinkFlowModelTests`,
`RedesignOnboardingContainerPinTests`, `RedesignLinkFlowPinTests`) passed 31/31 before any
v2 code change (bundle `step0-merge-link-tests.xcresult`).

## Files touched this round

**New:**

- `Tithe/Screens/Redesign/Integration/LinkAccountsPolicy.swift`: `brokerageEnabled = false`,
  `destinations: [RedesignLinkDestination]`, `shippedDestinations: [DestinationType]`.
- `TitheTests/LinkAccountsPolicyTests.swift`: the policy's own behavioral pin plus three
  source-scan pins (LinkChooseScreen's own default stays `allCases`; the live route passes
  the policy; Screen9B gates the Investments card on the policy).

**Modified:**

- `Tithe/Services/BankConnectionService.swift`: the two permitted edits.
  `exchangePublicToken(_:accountId:)` now returns `Bool` (`@discardableResult`); a new
  `recordLinkedAccount(_:)` extracts the four bookkeeping lines `handleSuccess` performed
  before its own detached exchange, and `handleSuccess` now calls it. No other line in this
  file changed.
- `Tithe/Screens/Redesign/Integration/LinkAccountsHandoff.swift`: `linkSource`/
  `linkDestination` re-based on the witness sequence (exchange, then non-blocking identity
  verification for source; exchange only for destination); `createDwollaFundingSource` is no
  longer called from here.
- `Tithe/Screens/Redesign/Integration/LinkAccountsLiveBridge.swift`: `resolve(purpose:
  .source, ...)` now branches on live/mock mode to call `recordLinkedAccount` (live) or
  `handleSuccess` (mock) before awaiting `linkSource`, so live mode never double-exchanges
  the public token. Header and inline comments updated to the witness model.
- `Tithe/Screens/Redesign/LinkChooseScreen.swift`: gains `options: [RedesignLinkDestination]
  = RedesignLinkDestination.allCases`, threaded into `TitheWeightedChoiceBlock`.
- `Tithe/Screens/Redesign/Integration/RedesignLinkFlow.swift`: the `.choose` call site
  passes `options: liveBridge != nil ? LinkAccountsPolicy.destinations :
  RedesignLinkDestination.allCases`.
- `Tithe/Screens/Screen9B_LinkAccounts.swift`: the Investments radio row is now conditional
  on `LinkAccountsPolicy.shippedDestinations.contains(.investments)` (or an
  already-`.investments` member, so nobody already on that path is stranded);
  `handleLinkSuccess`'s `.source` arm now branches live/mock the same way the live bridge
  does; the two Dwolla-era hardcoded error strings are deleted, replaced by a new private
  `linkFailureLine(purpose:)` derived from `BankConnectionService.memberLine`.
- `TitheTests/LinkAccountsLiveBridgeTests.swift`: `LinkAccountsHandoffTests` and
  `LinkAccountsLiveBridgeTests` re-based on the witness model (exchange-outcome tests
  replace funding-source-outcome tests; two zero-calls pins guard against
  `createDwollaFundingSource` returning to either function); `RecordingBankConnectionService`
  now overrides `exchangePublicToken` (with a gate for the in-flight assertion) instead of
  gating `createDwollaFundingSource`.
- `TitheTests/BankConnectionServiceTests.swift`: a new source-scan pin,
  `test_exchangePublicToken_catchBranchReturnsFalse_sourceScanPin`, proving the catch
  branch returns `false` (and the success branch returns `true`) since the callable itself
  cannot be faked without a larger seam change.
- `TitheTests/LinkFailureCopyTests.swift`: `testScreen9BWiresBothOnChangeSitesToTheMapper`
  updated (dated correction) for the two new call sites inside `linkFailureLine`: the
  expected mapper-call count moves from 2 to 4.
- `TitheTests/RedesignLinkFlowModelTests.swift`:
  `test_bridgeProtocolHasNoLiveConformerOnTheLane` replaced with
  `test_noOnboardingSurfaceCallsCreateDwollaFundingSource`, scoped to all of
  `Tithe/Screens/` (not just the two Redesign directories) and asserting the offenders list
  is exactly `["SettingsView.swift"]`, the one carried, disclosed exception.
- `Tithe.xcodeproj/project.pbxproj`: `LinkAccountsPolicy.swift` and
  `LinkAccountsPolicyTests.swift` registered (4 entries each, 8 lines total).

## Verification

Full detail (per-suite counts, shasums, mutant transcripts) lives in the proposal doc,
`.planning/proposals/2026-09-10-link-accounts-live-bridge.md`, section "Tests and mutants."
Summary:

- Focused, post-v2: `LinkAccountsHandoffTests` (8), `LinkAccountsLiveBridgeTests` (9),
  `LinkAccountsPolicyTests` (5), `RedesignLinkFlowModelTests` (12),
  `RedesignLinkFlowPinTests` (8), `LinkAccountsSeededBridgeTests` (5),
  `RedesignOnboardingContainerPinTests` (2), `BankConnectionServiceTests` (7): 56/56 passed.
- `LinkFailureMapperTests`, `SignInErrorCopyTests`, `CoreLoopCopyTests`: 73/73 passed (after
  the dated correction to the mapper-call-count pin).
- Full suite: 2096 total, 2092 passed, 4 skipped (pre-existing), 0 failed.
- Three named mutants (w, x, y), each shasum-verified before mutation, confirmed caught by
  the tests named above, and cleanly restored (shasum matched the baseline exactly in every
  case).
- Post-restore re-run of the full touched-area set: 129/129 passed.
- A `linkChoose-live.png` capture through the actual live route (not the fixture or seeded
  route), taken via `-titheSeedOnboarding linkAccounts -titheSeedMethod future` in mock mode,
  shows exactly one card (Savings), confirming the policy narrows the real live route, not
  only the unit tests.

All ten `.xcresult` bundles cited are confirmed present under
`/private/tmp/claude-501/-Users-irelandmcgill/c117d5eb-b4a9-41c3-b9b9-5a7a97e184a0/scratchpad/`.

## Patch and lane verification

```
git diff redesign-2026-09..HEAD > /Users/irelandmcgill/Tithe/.claude/worktrees/redesign/.planning/proposals/2026-09-10-link-accounts-live-bridge.patch
```

from the proposal branch, then on the lane worktree:

```
git apply --check .planning/proposals/2026-09-10-link-accounts-live-bridge.patch
```

confirmed clean. `git diff --stat b2a4f5b..HEAD -- Tithe TitheTests` on the lane is empty.

## Concerns (disclosed, none blocking)

1. **No redesign surface for a failed link, carried from v1.** `LinkOutcome.failed` still
   carries no message; the four redesign link screens still have no error-line slot. A
   designer item, unchanged by this round.
2. **`SettingsView`'s bank-linking section still calls `createDwollaFundingSource`.** The
   one disclosed exception the source-scan pin allows; a product follow-up, not this
   proposal's scope.
3. **The brokerage flip and the `config/launch.savingsEnabled` flip are both founder
   decisions**, independent of converting this proposal. Neither is touched here.
4. **`RecordingBankConnectionService` relies on `BankConnectionService` staying a
   non-`final` class**, carried from v1: if it is ever hardened to `final`, this test
   double needs a different seam.

## Commits

- Merge, proposal branch: `780c3da` (bring `proposal/link-accounts-live-bridge` up to
  `redesign-2026-09`).
- v2 feature, proposal branch: `fae2d8f` (re-base link bridge v2 on the witness model,
  savings-only at V1).
- Lane (`redesign-2026-09`): docs-only commit adding the v2 proposal document, the
  regenerated patch, and this report under `.planning/proposals/` (see the lane's own git
  log for the exact SHA; the lane's `Tithe/`/`TitheTests/` trees are unchanged by it).
