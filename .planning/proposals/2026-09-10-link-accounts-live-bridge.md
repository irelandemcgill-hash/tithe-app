# Proposal: live link bridge for the redesign link flow (Part 2 plan 2, Task 6), v2

**Status: NOT APPLIED.** Staged as a proposal only, per the money-path hard gate
(`CLAUDE.md` Engineering Method: "Dwolla / Plaid / StoreKit / settlement /
consequence-execution logic is NEVER changed autonomously; findings are staged as
proposals; the founder converts them with an explicit approval").

**Founder rulings, 2026-09-11, verbatim as given:** "Go with option 1, savings-only
at V1, cut it." Option 1 is the witness model: an account is linked when Plaid
returns it and the public-token exchange succeeds, with no funding source and no
ACH origination anywhere in onboarding. Savings-only at V1 means the Investments
destination is hidden on both link screens until brokerage verification is proven
out. Both rulings are money-path and land in this same staged proposal for the
founder to convert once.

**Branch head:** `fae2d8f` on `proposal/link-accounts-live-bridge`, a throwaway
branch cut from the redesign lane's Task 5 fix-round head, `c726435`. Between v1
and v2 the branch merged the lane's final fix wave (`git merge --no-ff
redesign-2026-09`, commit `780c3da`, resolving one conflict in
`RedesignLinkFlow.swift`'s header comment by keeping both the lane's M1 correction
and this branch's Task 6 documentation), then re-based the money-path sequence on
the witness model and added the savings-only policy (commit `fae2d8f`).

**Patch file:** `.planning/proposals/2026-09-10-link-accounts-live-bridge.patch`
(`git diff redesign-2026-09..fae2d8f` on the proposal branch), unapplied on the
lane. The base is now the lane head `b2a4f5b`, since this branch merged the lane's
fix wave in Step 0: the patch includes everything from `c726435` through `fae2d8f`
that is not already on `redesign-2026-09` at `b2a4f5b`, which is this branch's own
bridge/witness-model work plus the two v1-only files (`LinkAccountsHandoff.swift`,
`LinkAccountsLiveBridge.swift`, `LinkCommitmentText.swift`, carried from v1's Task
6) and the new v2 files. `git apply --check` from the lane passes clean against
`b2a4f5b`.

**Reports:** `.planning/proposals/2026-09-10-link-accounts-live-bridge-reports/`
(v1's `task-6-report.md`, `fix-round-1-report.md`, plus `v2-report.md` for this
round).

## What moves and what changes

**What moves** (carried unchanged from v1): the Dwolla-era money-path sequence
that used to live inside `Screen9B_LinkAccounts`'s private `handleLinkSuccess` is
still out of that method and into a shared type, `LinkAccountsHandoff`, that both
the shipped screen and the new live bridge, `LinkAccountsLiveBridge`, call
through. There remains exactly one copy of the link decision logic in the
codebase.

**What changes** (v2, this round, all under the founder's 2026-09-11 rulings):

- **The witness sequence replaces the Dwolla sequence.** `LinkAccountsHandoff
  .linkSource`/`.linkDestination` no longer call `BankConnectionService
  .createDwollaFundingSource`. Linking succeeds when Plaid returns the account
  and the public-token exchange (`exchangePublicToken`) succeeds, and nothing
  else. No funding source is created or checked anywhere in this path.
- **No funding source.** `createDwollaFundingSource` stays in
  `BankConnectionService` exactly as the lane shipped it (an honest, logged
  refusal, since Dwolla was retired 2026-08-06) but gains no new callers from
  this proposal. A source-scan sweep (`RedesignLinkFlowModelTests
  .test_noOnboardingSurfaceCallsCreateDwollaFundingSource`) now asserts NO file
  under `Tithe/Screens/` calls it, except the one carried, disclosed exception
  below.
- **The two permitted `BankConnectionService.swift` edits, per this task's
  brief:**
  1. `exchangePublicToken(_:accountId:)` now returns `Bool`
     (`@discardableResult`): `true` when the callable succeeded, `false` on the
     caught error, with the existing `.error` state set exactly as before. This
     lets a caller await the outcome instead of firing the exchange off
     detached and hoping `linkState` changed by the time anything looked at it.
  2. A new `recordLinkedAccount(_:)`: the four local bookkeeping lines
     `handleSuccess` performed before its own detached exchange (save, publish,
     clear the active handler), extracted so a live caller can perform that
     SAME bookkeeping without ALSO triggering `handleSuccess`'s detached
     `Task`, which would exchange the same public token a second time.
     `handleSuccess` itself now calls this new method too, so there is one
     copy of the four lines, not two.
- **The double-exchange hazard this closes.** Before this change,
  `LinkAccountsLiveBridge.resolve(purpose: .source, ...)` called
  `bankService.handleSuccess(...)` unconditionally (spawning a detached
  exchange) and then, in the old Dwolla design, called `LinkAccountsHandoff
  .linkSource`, which called `createDwollaFundingSource`: no second exchange,
  because the old `linkSource` never exchanged a token itself. Once
  `linkSource` itself became the ONE place that exchanges the token (the
  witness model), leaving `handleSuccess` in place at that same live call site
  would have exchanged the same public token twice. Both live callers
  (`LinkAccountsLiveBridge` and `Screen9B_LinkAccounts.handleLinkSuccess`) now
  call `recordLinkedAccount` then `LinkAccountsHandoff.linkSource` in live
  mode; mock mode is untouched and still calls `handleSuccess` (which never
  exchanges in mock).
- **The two Dwolla-era error strings are deleted**, not replaced with new
  copy. `Screen9B_LinkAccounts`'s `sourceLinkError`/`destinationLinkError`
  literals ("We couldn't set up transfers from that account…" / "…to that
  account…") are gone. On `.failed`, the screen now shows a line derived from
  `BankConnectionService.memberLine(for:purpose:)`: the real `PlaidLinkError`
  from `bankService.linkState` when one is present (the exchange's catch
  branch sets `.error(.linkError(...))`), falling back to the SAME generic
  exchange-failed line (`.linkError("")`, an EXISTING `PlaidLinkError` case)
  when it is not. No new user-facing string is introduced.
- **Savings-only at V1**: new `Tithe/Screens/Redesign/Integration
  /LinkAccountsPolicy.swift`, `static let brokerageEnabled = false`.
  `destinations: [RedesignLinkDestination]` and `shippedDestinations:
  [DestinationType]` both narrow to `[.savings]` while the flag is off, and to
  every case if it is ever flipped on. The flip is a founder decision, to be
  recorded in the register when it happens, not a code change made
  independently of that decision.
  - `LinkChooseScreen` gains an `options: [RedesignLinkDestination] =
    RedesignLinkDestination.allCases` parameter. The default stays the FULL
    case list on purpose, so the fixture route (`DebugScreenRouter`) and the
    DEBUG-seeded route (`-titheSeedLink`) both keep rendering exactly what
    they did before this proposal: neither route's capture moves. Only the
    LIVE route (`RedesignLinkFlow`'s `.choose` case, when `liveBridge != nil`)
    passes `LinkAccountsPolicy.destinations`, narrowing to Savings alone.
  - `Screen9B_LinkAccounts`'s destination-choice step renders the Investments
    card only when `LinkAccountsPolicy.shippedDestinations.contains
    (.investments)`, OR the member's `state.destinationType` is already
    `.investments` (an escape hatch for a member who already selected it on
    an older install, pre-policy: the ruling narrows what NEW members can
    pick, not what an already-selected member sees, so nobody is stranded).

## Why it is money-path

- The witness sequence exchanges a real Plaid public token for a backend
  access token (`BankConnectionService.exchangePublicToken`), the credential
  that lets the backend read the member's bank data.
- It runs Plaid Identity Match verification (`verifyAccountOwnership`), a
  fraud signal tied to the member's real financial identity.
- It records the member's commitment consent server-side
  (`BankConnectionService.recordConsent`), the same write the session gate
  later holds the member to.
- It decides, for the first time on a live build, whether the redesign's link
  screens or the shipped screens are what a real member sees for the entire
  savings/investments onboarding path: a decision this proposal stages, not
  applies.

None of the above changes what the app does today: the Future/savings path
stays gated dark by `config/launch.savingsEnabled` (`LaunchConfigService`,
fail-closed), so no real member reaches either the shipped or the redesigned
link screens live until the founder flips that flag at cutover, independently
of converting this proposal.

## Exact sequence per purpose (witness model, v2)

**Source (checking):**

1. Local bookkeeping (unconditional, both modes, inline at each caller, not
   moved into the handoff): mock mode calls `bankService.handleSuccess(...)`
   as shipped; live mode calls `bankService.recordLinkedAccount(account)`
   instead, so `handleSuccess`'s own detached exchange never spawns
   alongside the one below.
2. Mock mode: `LinkAccountsHandoff.linkSource` returns `.linked(account)`
   immediately. No network.
3. Live mode: `let ok = await bankService.exchangePublicToken(publicToken,
   accountId: accountId)`, then (non-blocking on the result, a fraud signal
   not a gate) `let _ = await bankService.verifyAccountOwnership(purpose:
   .source)`, then `bankService.reset()`, then return `.linked(account)` if
   `ok`, `.failed` otherwise.

**Destination (savings/investment):**

1. `bankService.activeHandler = nil` (unconditional; not `handleSuccess`,
   which the destination arm never called).
2. Mock mode: `LinkAccountsHandoff.linkDestination` returns `.linked(account)`
   immediately.
3. Live mode: `let ok = await bankService.exchangePublicToken(publicToken,
   accountId: accountId)`, then return `.linked(account)` if `ok`, `.failed`
   otherwise. No funding source is created or checked.

**Commitment (complete step), unchanged from v1:**

1. `UserDefaults.standard.set(text, forKey: "tithe.commitment.text")`.
2. `UserDefaults.standard.set(Date().timeIntervalSince1970, forKey:
   "tithe.commitment.acceptedAt")`.
3. `Task { await bankService.recordConsent(type: "commitment", text: text) }`
   (fire-and-forget in both callers, exactly as shipped).

## Live-route capture

`_claude_code`/reference captures have no `linkChoose-live` node (the fixture
route's own `linkChoose.png` is the reference this task does not touch). To
verify the policy actually narrows the LIVE route (not just the source and the
unit tests), this round launched the built app on `tithe-p2a-sim`
(`A4A9C095-2498-4583-8DB7-53A7713106F0`) via `xcrun simctl launch` with
`-titheSeedOnboarding linkAccounts -titheSeedMethod future`, the existing
`OnboardingSeed.apply` mechanism that sets `state.currentScreen` directly and
boots straight into `RedesignOnboardingContainerView`'s `.linkAccounts` case
WITHOUT `-titheSeedLink`, so the container takes its `liveLinkAccountsFlow`
branch (the real, non-fixture, non-seeded live bridge route) in mock mode
(DEBUG default). The resulting screenshot shows exactly one card, Savings,
with no Investments card present: `linkChoose-live.png`, captured to
`/private/tmp/claude-501/-Users-irelandmcgill/c117d5eb-b4a9-41c3-b9b9-5a7a97e184a0/scratchpad/linkChoose-live.png`.
Reaching this screen from a true cold start (walking the full onboarding flow
manually) would additionally require Sign in with Apple, which this
non-interactive session cannot complete; the seed mechanism reaches the exact
same code path without that dependency.

## Carried items (not resolved by this proposal; disclosed for the founder)

1. **No redesign surface for a failed link.** The redesign's four link screens
   (`LinkChooseScreen`/`LinkCheckingScreen`/`LinkConsentScreen`/
   `LinkCompleteScreen`) still have no error-line slot; `RedesignLinkFlowModel
   .linkSource()`/`linkDestination()` still discard any non-`.linked` outcome
   silently (the pill just re-enables). Carried from v1 unchanged: a designer
   item, not resolved here.
2. **FD-12 CTA.** Not addressed by this proposal; carried from the plan's own
   outstanding items list.
3. **FD-25, commitment act on Continue (ruling B4).**
   `RedesignLinkFlowModel.complete()` calls `bridge.recordCommitment()` then
   `onComplete()`, the shape ruling B4 requires. Unchanged by this round.
4. **`SettingsView`'s bank-linking section still calls
   `createDwollaFundingSource`.** Two call sites (`SettingsView.swift:897,
   927`) still call the honest-refusal stub. This is the ONE disclosed
   exception the source-scan pin
   (`test_noOnboardingSurfaceCallsCreateDwollaFundingSource`) allows: removing
   or rewriting that section is a product follow-up outside this proposal's
   scope, not a regression this proposal introduces.
5. **The brokerage flip is a founder decision.** `LinkAccountsPolicy
   .brokerageEnabled` stays `false` until the founder rules brokerage
   verification is proven out (`FUTURE-PATH-SELF-TRANSFER.md` Decision #7:
   "Brokerage: V2, Plaid Investments = separate evaluation"). Flipping it is
   a one-line change gated on that ruling, to be recorded in the register when
   it happens.
6. **The Future/savings path stays behind `config/launch.savingsEnabled`**
   until the founder flips it at cutover. This proposal changes what happens
   WHEN a member reaches the link screens; it does not change whether they can
   reach them today.

## Tests and mutants

**Focused run** (foreground, `-derivedDataPath ~/Library/Developer/Xcode/DerivedData/tithe-
proposal-link`, simulator `A4A9C095-2498-4583-8DB7-53A7713106F0`), after Step 0's merge, before
any v2 code change: the merge-verification run.

- `LinkAccountsLiveBridgeTests`, `RedesignLinkFlowModelTests`,
  `RedesignOnboardingContainerPinTests`, `RedesignLinkFlowPinTests`: **31/31 passed, 0 failed.**
  Bundle: `step0-merge-link-tests.xcresult`.

**Focused run, after the v2 witness-model + policy changes:**

- `LinkAccountsHandoffTests` (8), `LinkAccountsLiveBridgeTests` (9),
  `LinkAccountsPolicyTests` (5, new), `RedesignLinkFlowModelTests` (12),
  `RedesignLinkFlowPinTests` (8), `LinkAccountsSeededBridgeTests` (5),
  `RedesignOnboardingContainerPinTests` (2), `BankConnectionServiceTests` (7,
  including the new `exchangePublicToken` source-scan pin): **56/56 passed, 0
  failed.** Bundle: `focused-baseline.xcresult`.
- `LinkFailureMapperTests` (5, including the updated
  `testScreen9BWiresBothOnChangeSitesToTheMapper`: the call count moves from
  2 to 4, a dated correction for the two new call sites inside the new
  `linkFailureLine` helper), `SignInErrorCopyTests` (3), `CoreLoopCopyTests`
  (65): **73/73 passed, 0 failed.** Bundle: `copy-fix-rerun.xcresult` (an
  earlier run, `copy-and-boundary.xcresult`, caught the stale pin before the
  fix: one test did not pass, as expected of a legitimate count change not
  yet applied to the test).

**Full suite**, same DerivedData: **2096 total, 2092 passed, 4 skipped
(pre-existing), 0 failed** (`xcrun xcresulttool get test-results summary`).
Bundles: `full-suite-baseline.xcresult` (before mutation testing),
`full-suite-final.xcresult` (final, before committing). The floor
(`MIN_IOS_TESTS`, `scripts/ship-check.sh`) was not touched, matching v1's own
posture and the plan's constraint that floor bumps happen only after Task 1
and at the plan's end.

**Named mutants**, each shasum-verified before and after. Baseline shasums:

```
b493ff5b24b489d052cb7e9ecff3955da4f1e93bd8aff1587b0b6592b5afed12  Tithe/Screens/Redesign/Integration/LinkAccountsHandoff.swift
ddf018f648ca02d7384802f042afab2218bce11d0c0b742ed6cd2f39ba8892a6  Tithe/Screens/Redesign/Integration/LinkAccountsPolicy.swift
```

- **(w) `linkSource` ignores the exchange result.** Mutated
  `return ok ? .linked(account) : .failed` to `return .linked(account)`.
  Mutated shasum
  `76178212906572ec0a9084092679666dd1f8d408142875b312d02411f5354f48`. Bundle
  `mutant-w-1789159850.xcresult`: `LinkAccountsHandoffTests` 7/8 passed, 1
  did not pass, as expected
  (`test_linkSource_liveMode_exchangeFails_returnsFailed`:
  `XCTAssertEqual failed: ("linked(...)") is not equal to ("failed")`).
  Restored; shasum matched the baseline exactly.
- **(x) `linkDestination` calls `createDwollaFundingSource` again.** Added
  `_ = await bankService.createDwollaFundingSource(purpose: .destination,
  accountName: account.institutionName)` after the exchange. Mutated shasum
  `f2950d14ae27f5983c93b6a76f4e4ff18ea3d9f27808ceb1cfef9c1b9cec18b9`. Bundle
  `mutant-x-1789159900.xcresult`: `LinkAccountsHandoffTests` 6/8 passed, 2
  did not pass, as expected: both zero-calls pins
  (`test_linkDestination_liveMode_neverCallsCreateDwollaFundingSource`,
  `test_linkDestination_liveMode_exchangeFails_returnsFailed`'s own zero-calls
  assertion), `XCTAssertEqual failed: ("1") is not equal to ("0")`. Restored;
  shasum matched the baseline exactly.
- **(y) `LinkAccountsPolicy.brokerageEnabled` flips to `true`.** Bundle
  `mutant-y-1789159960.xcresult`: `LinkAccountsPolicyTests` 4/5 passed, 1
  did not pass, as expected
  (`test_destinationsAndShippedDestinationsAreSavingsOnlyWhileBrokerageDisabled`,
  three assertions inside it did not hold). Restored; shasum matched the
  baseline exactly.

Post-restore re-run (`postrevert.xcresult`): the full touched-area set (`LinkAccountsHandoffTests`,
`LinkAccountsLiveBridgeTests`, `LinkAccountsPolicyTests`, `RedesignLinkFlowModelTests`,
`RedesignLinkFlowPinTests`, `LinkAccountsSeededBridgeTests`,
`RedesignOnboardingContainerPinTests`, `BankConnectionServiceTests`, `LinkFailureMapperTests`,
`SignInErrorCopyTests`, `CoreLoopCopyTests`) **129/129 passed, 0 failed.**

All ten `.xcresult` bundles above are confirmed present on disk (checked immediately before
writing this report) under
`/private/tmp/claude-501/-Users-irelandmcgill/c117d5eb-b4a9-41c3-b9b9-5a7a97e184a0/scratchpad/`.

## Apply command

From the redesign lane, at head `b2a4f5b` or later, with a clean working tree:

```bash
git apply .planning/proposals/2026-09-10-link-accounts-live-bridge.patch
```

`git apply --check` was confirmed clean against the lane at `b2a4f5b` (this
document's own verification step). If the lane has moved past `b2a4f5b` by the
time this is converted, re-run `git apply --check` first; a 3-way apply
(`git apply -3`) is the fallback if straightforward context has drifted.

After applying, the new files' project registration lines are already part of the
patch (the `Tithe.xcodeproj/project.pbxproj` hunk), so no manual Xcode
project-file editing is needed. Re-run the focused and full test suites named
above before committing the converted change on the lane.

**Branch head:** `proposal/link-accounts-live-bridge` at `fae2d8f`.
