# Task 6 report: live link bridge, staged as a proposal (money path; founder converts)

Lane base: `c726435` (redesign-2026-09, worktree `/Users/irelandmcgill/Tithe/.claude/worktrees/redesign`).
Proposal branch: `proposal/link-accounts-live-bridge`, worktree
`/Users/irelandmcgill/Tithe/.claude/worktrees/proposal-link`, cut from `c726435` with
`git worktree add ... -b proposal/link-accounts-live-bridge c726435`.

## Status

DONE. All code, tests, and the patch live on the proposal branch; the lane's own `Tithe/`
and `TitheTests/` trees are unchanged (`git diff --stat c726435..HEAD -- Tithe TitheTests`
on the lane is empty). Nothing was applied, pushed, merged, or deployed.

## Files

**New, proposal branch only:**

- `Tithe/Screens/Redesign/Integration/LinkAccountsHandoff.swift`: the shared Dwolla/Plaid
  money-path sequence (`linkSource`, `linkDestination`, `recordCommitment`), called by both
  the shipped screen and the new live bridge.
- `Tithe/Screens/Redesign/Integration/LinkAccountsLiveBridge.swift`: the live
  `LinkAccountsBridge` conformer over `BankConnectionService` and `PlaidLinkView`.
- `Tithe/Screens/Redesign/Integration/LinkCommitmentText.swift`: shared commitment-string
  helper (`CopyBank.Commitment.statement` unchanged underneath).
- `TitheTests/LinkAccountsLiveBridgeTests.swift`: `LinkAccountsHandoffTests` (7) and
  `LinkAccountsLiveBridgeTests` (6).

**Modified, proposal branch only:**

- `Tithe/Screens/Screen9B_LinkAccounts.swift`: `handleLinkSuccess`'s two Dwolla/Plaid blocks
  and the complete-step's three writes now call into the shared code above; every other line
  (both hardcoded error strings, the mock-mode synchronous account write and 0.8s beat, the
  `isVerifyingSource`/`isVerifyingDestination` toggling, the unconditional `handleSuccess`/
  `activeHandler = nil` calls) is byte-identical to shipped.
- `Tithe/Screens/Redesign/Integration/RedesignLinkFlow.swift`: optional `liveBridge:
  LinkAccountsLiveBridge?` parameter; a private `LinkAccountsPlaidSheetModifier` presents
  `PlaidLinkView` when a live bridge is supplied.
- `Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift`: `bankService`
  environment object added; `.linkAccounts` case's non-seeded branches now render
  `RedesignLinkFlow` over `LinkAccountsLiveBridge` (via a `@State`-held `LinkAccountsLiveBridgeBox`
  so the bridge's identity survives re-renders) instead of the bare shipped fallback.
- `TitheTests/RedesignOnboardingContainerPinTests.swift`: `"linkAccounts"` added to
  `wiredCases`; the sweep-guard floor in `test_unwiredCasesFallBackToTheShippedViews` moved
  from `>= 8` to `>= 7`, dated-corrected in place. **This is a proposal-branch-only change**;
  the lane's own copy of this test file is untouched.
- `TitheTests/RedesignLinkFlowModelTests.swift`: `test_bridgeProtocolHasNoLiveConformerOnTheLane`
  now asserts `offenders == ["LinkAccountsHandoff.swift"]` instead of `offenders == []`, per
  the Task 6 brief's own instruction that this pin fails by design on this branch. **Also
  proposal-branch-only**; the lane's copy is untouched.
- `Tithe.xcodeproj/project.pbxproj`: the four new files registered (4 pbxproj entries each,
  16 lines), same pattern Task 5 used.

## Interfaces

- `LinkAccountsHandoff.linkSource(bankService:account:) async -> LinkOutcome`
- `LinkAccountsHandoff.linkDestination(bankService:account:publicToken:accountId:) async -> LinkOutcome`
- `LinkAccountsHandoff.recordCommitment(bankService:amount:destinationLabel:)`
- `LinkAccountsLiveBridge.init(bankService:state:)`, conforms to `LinkAccountsBridge`
  (`requestLink(purpose:) async -> LinkOutcome`, `recordCommitment() async`,
  `isVerifyingDestination: Bool`); additionally `@Published var pendingLinkToken: String?`,
  `func presentPlaidLink(token:purpose:) async -> LinkOutcome` (not private, so tests can drive
  the continuation directly), `func resolvePresentation(_ result: PlaidPresentationResult)`.
- `LinkCommitmentText.text(amount:destinationLabel:) -> String`
- `LinkAccountsLiveBridgeBox.bridge(bankService:state:) -> LinkAccountsLiveBridge` (`@MainActor`,
  builds once, caches).

## Money-path decisions and their reasoning

1. **What moved vs. what stayed inline.** Only the mode-conditional Dwolla/Plaid decision
   (`if bankService.mode == .live { ... }`) moved into `LinkAccountsHandoff`. The unconditional
   calls that run before that check in the shipped code (`bankService.handleSuccess(...)` for
   source, `bankService.activeHandler = nil` for destination) stay inline at each caller. This
   preserves the shipped code's exact synchronicity: in mock mode, `Screen9B_LinkAccounts`
   still sets `state.linkedAccount`/`state.linkedDestinationAccount` synchronously, in the same
   call stack as `handleLinkSuccess`, with no new `await` inserted before that write. Moving
   those two lines into the (necessarily `async`) shared enum would have delayed that write by
   at least one Task-scheduling tick, a real (if probably imperceptible) behavior change with
   no test in the suite pinning it either way. Keeping them inline is the more conservative,
   more literally faithful choice.
2. **`LinkAccountsLiveBridge` holds `OnboardingState`, not just `BankConnectionService`.** The
   brief allowed this only if the shipped handler's state writes cannot be routed through the
   flow's `setLinked` closure. `setLinked` only ever carries a `LinkPurpose` and a
   `LinkedAccount` (Task 5's own signature); `recordCommitment()` needs `state.titheAmount` and
   `state.destinationType.label` to build the exact same commitment string the screen displays,
   and the `LinkAccountsBridge.recordCommitment()` protocol method (Task 5, unchanged) takes no
   parameters. There is no route for those two values through `setLinked`, so the bridge holds
   `state` directly, read-only, for this one purpose.
3. **Dwolla is retired.** `BankConnectionService.createDwollaFundingSource` (shipped
   `:394-415`) unconditionally returns `false` (Dwolla retired 2026-08-06). This means the live
   branch of `LinkAccountsHandoff.linkSource`/`linkDestination` can never presently produce
   `.linked` in a real build; every live-mode attempt resolves to `.failed`. This task mirrors
   the shipped sequence exactly rather than treating the retirement as something to fix; that
   would be its own money-path decision, out of scope here, and disclosed as a carried item in
   the proposal doc.
4. **Test doubles never touch Firebase.** `verifyAccountOwnership`/`exchangePublicToken` call
   real Firebase Functions in live mode, and `recordConsent` does so unconditionally in every
   mode. `FirebaseApp.configure()` runs at the test host's own launch, so a naive `mode: .live`
   `BankConnectionService` in a test would reach the real backend. `BankConnectionService` is
   an ordinary (non-`final`) class, so `RecordingBankConnectionService` (in the new test file)
   subclasses it and overrides exactly those three methods plus `createDwollaFundingSource`
   (to make it controllable rather than hardcoded `false`), giving full runtime coverage of the
   live branch with zero network calls. This is the brief's own offered escape hatch
   ("test the pure handoff enum through the mock mode path"), extended: since the base class
   turned out to be subclassable, the live branch itself is exercised at runtime, not only
   source-scanned.
5. **`test_bridgeProtocolHasNoLiveConformerOnTheLane` changed on this branch, per the brief's
   own instruction.** It now asserts `offenders == ["LinkAccountsHandoff.swift"]` (the one file
   that legitimately calls `createDwollaFundingSource` now) instead of `offenders == []`. Its
   doc comment states plainly that the lane's own assertion is unaffected. Confirmed by the
   empty `git diff --stat c726435..HEAD -- Tithe TitheTests` on the lane.

## Tests and mutants

Focused runs (foreground, unique `-resultBundlePath` per run, `-derivedDataPath
~/Library/Developer/Xcode/DerivedData/tithe-proposal-link`, simulator
`A4A9C095-2498-4583-8DB7-53A7713106F0`):

- `LinkAccountsHandoffTests` (7), `LinkAccountsLiveBridgeTests` (6), `RedesignLinkFlowModelTests`
  (10), `RedesignLinkFlowPinTests` (9), `LinkAccountsSeededBridgeTests` (5),
  `RedesignOnboardingContainerPinTests` (2), `BankConnectionServiceTests` (6): **45/45 passed,
  0 failed** (`focused1-1789081323.xcresult`).
- `SignInErrorCopyTests` (3), `LinkFailureMapperTests` (5), `CoreLoopCopyTests` (65): **73/73
  passed, 0 failed** (`focused2-1789081403.xcresult`): confirms Screen9B's edits did not
  disturb the shipped mapper call-count pin.

Full suite (`fullsuite-1789081691.xcresult`, `xcrun xcresulttool get test-results summary`):
**2081 total, 2077 passed, 4 skipped (pre-existing), 0 failed.** Task 5's fix round reported
2068 total; 2068 + 13 new tests = 2081, exactly the new total. Floor untouched
(`MIN_IOS_TESTS` bumps only after Task 1 and at the plan's end, per the plan's own constraint).

Named mutants, both against `LinkAccountsHandoff.swift`, original shasum
`cef05327c265230f2086907f7b8468cd3125bd01dfd51e81981517a200888407`:

- **(p) return `.linked` without awaiting `createDwollaFundingSource` success**
  (`linkSource`'s `return ok ? .linked(account) : .failed` -> `return .linked(account)`).
  Mutated shasum `c4eb96b610b847f3b80c3c4c6329dde4769112610f8b5d1f25db71861d6d6d28`.
  `LinkAccountsHandoffTests` 6/7 passed, `test_linkSource_liveMode_fundingSourceRefused_returnsFailed`
  failed as expected. Restored; shasum and `diff` confirmed identical to the original.
- **(q) skip `recordConsent` in `recordCommitment`** (removed the fire-and-forget `Task { await
  bankService.recordConsent(...) }` line). Mutated shasum
  `72255503824cf592cb8fed53e29587aee7bc149720b77e35e18f6f8abe3386eb`. `LinkAccountsHandoffTests`
  6/7 passed, `test_recordCommitment_writesUserDefaultsAndFiresRecordConsent` failed as expected
  (`XCTestExpectation` timeout plus three follow-on assertion failures). Restored; shasum and
  `diff` confirmed identical to the original.

Post-restore re-run (`LinkAccountsHandoffTests` + `LinkAccountsLiveBridgeTests`): 13/13 passed.

## Patch and lane verification

```
git diff c726435..HEAD > /Users/irelandmcgill/Tithe/.claude/worktrees/redesign/.planning/proposals/2026-09-10-link-accounts-live-bridge.patch
```

from the proposal worktree, then on the lane worktree:

```
git apply --check .planning/proposals/2026-09-10-link-accounts-live-bridge.patch
```

confirmed clean (`PATCH APPLIES CLEANLY`). `git diff --stat c726435..HEAD -- Tithe TitheTests`
on the lane is empty (lane `HEAD` is still `c726435`; nothing under `Tithe/`/`TitheTests/` on
the lane changed).

## Concerns (disclosed, none blocking)

1. **No redesign surface for a link failure today.** `LinkOutcome.failed` carries no message,
   and the four redesign link screens have no error-line slot. A live `.failed` outcome is
   presently silent to the member beyond the pill re-enabling. Logged via `TitheLog.plaid`;
   flagged in the proposal doc as a designer item, not something this task's scope covers.
2. **Dwolla's retirement means the live branch cannot presently succeed.** Mirrored, not
   fixed, per the money-path hard gate. See proposal doc carried item 4.
3. **`LinkAccountsLiveBridgeTests`' live-mode coverage relies on subclassing
   `BankConnectionService`.** This works because the base class is not `final`; if it is ever
   made `final` (a reasonable hardening move on its own), this test file's
   `RecordingBankConnectionService` would need a different seam (e.g., a protocol extraction),
   which is out of scope for this task.

## Commits

- Proposal branch (`proposal/link-accounts-live-bridge`): `adbcb8d` -
  `feat(redesign): live link bridge over the shipped Dwolla/Plaid sequence (plan 2 Task 6,
  staged proposal)`.
- Lane (`redesign-2026-09`): docs-only commit adding the proposal document, patch, and this
  report under `.planning/proposals/` (see the lane's own git log for the exact SHA; the
  lane's `Tithe/`/`TitheTests/` trees are unchanged by it).
