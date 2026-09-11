# Proposal: live link bridge for the redesign link flow (Part 2 plan 2, Task 6)

**Status: NOT APPLIED.** Staged as a proposal only, per the money-path hard gate
(`CLAUDE.md` Engineering Method: "Dwolla / Plaid / StoreKit / settlement /
consequence-execution logic is NEVER changed autonomously; findings are staged as
proposals; the founder converts them with an explicit approval").

**Branch head:** `13c12cd` on `proposal/link-accounts-live-bridge`, a throwaway branch cut
from the redesign lane's Task 5 fix-round head, `c726435`
(`git worktree add /Users/irelandmcgill/Tithe/.claude/worktrees/proposal-link -b
proposal/link-accounts-live-bridge c726435`). `13c12cd` is Task 6 fix round 1 (ruling S8),
applied on top of the reviewed head `adbcb8d`: see "Fix round 1" under "Tests and mutants"
below.

**Patch file:** `.planning/proposals/2026-09-10-link-accounts-live-bridge.patch`
(`git diff c726435..13c12cd` on the proposal branch), unapplied on the lane.

**Reports:** `.planning/proposals/2026-09-10-link-accounts-live-bridge-reports/` (copy of
the implementer's `task-6-report.md`, plus `fix-round-1-report.md` for this round).

## What moves, and why it is money-path

Task 5 (`93e0824`, fix round `c726435`) wired `RedesignLinkFlow` over a `LinkAccountsBridge`
protocol, but ONLY the DEBUG-seeded conformer (`SeededLinkAccountsBridge`) ships on the
lane. Every real member, on every launch, still sees the shipped `Screen9B_LinkAccounts`
for the link-accounts node, because the live conformer that would actually call Plaid and
Dwolla was explicitly deferred to this task, per ruling B2 ("until conversion the flagged
build shows the shipped link screens").

This task builds that live conformer, `LinkAccountsLiveBridge`, and stages it as a proposal
because it is money-path in exactly the sense the hard gate names:

- It creates Dwolla funding sources (`BankConnectionService.createDwollaFundingSource`) for
  both the source (checking, debited) and destination (savings/investment, credited)
  accounts.
- It exchanges a real Plaid public token for a backend access token
  (`BankConnectionService.exchangePublicToken`).
- It runs Plaid Identity Match verification (`verifyAccountOwnership`).
- It records the member's ACH-debit commitment consent server-side
  (`BankConnectionService.recordConsent`), the same write the session gate later holds the
  member to.

None of these were touched in their logic. What moved is WHERE the sequence lives: out of
`Screen9B_LinkAccounts`'s private `handleLinkSuccess` and into a shared enum,
`LinkAccountsHandoff`, that both the shipped screen and the new live bridge call. There is
now exactly one copy of the Dwolla/Plaid decision logic in the codebase; before this task
there was one copy, inside a private method the redesign lane's HARD GATE forbade touching
directly.

## Files

**New, on the proposal branch only:**

- `Tithe/Screens/Redesign/Integration/LinkAccountsHandoff.swift`: the shared money-path
  sequence. `static func linkSource(bankService:account:) async -> LinkOutcome`,
  `static func linkDestination(bankService:account:publicToken:accountId:) async ->
  LinkOutcome`, `static func recordCommitment(bankService:amount:destinationLabel:)`. See
  "Exact call sequence" below.
- `Tithe/Screens/Redesign/Integration/LinkAccountsLiveBridge.swift`: `@MainActor final class
  LinkAccountsLiveBridge: ObservableObject, LinkAccountsBridge`. Owns a `BankConnectionService`
  and an `OnboardingState` reference (the latter only for `recordCommitment`'s read of
  `titheAmount`/`destinationType`, since the protocol method takes no parameters and those
  values cannot be routed through the flow's `setLinked` closure, which only ever carries a
  `LinkedAccount`). Presents Plaid through a `@Published var pendingLinkToken: String?` and a
  `CheckedContinuation`, resumed by `resolvePresentation(_:)`.
  **Fix round 1 (review I1, I2, M1):** gains `func abandonPresentation()`, called by
  `RedesignLinkFlow`'s sheet modifier's `.onDisappear`. It resumes any pending continuation
  with `.exited`, calls `bankService.handleExit()`, clears `pendingLinkToken`, and bumps a
  private `generation` counter; `requestLink` captures that counter before its
  `fetchLinkToken()` await and returns `.exited` instead of acting on the fetch's result if the
  counter moved while it awaited, so a request whose flow disappeared mid-fetch cannot present
  Plaid unbidden on the NEXT visit to `.linkAccounts`. A private `isRequestInFlight` flag
  refuses (`.failed`) a second concurrent `requestLink` call, and `presentPlaidLink` refuses
  (`.failed`) rather than overwrite `pendingContinuation` while one is already pending. The
  mock-mode source resolution in `resolve(purpose:...)` now calls `bankService.reset()` after
  the mock link, matching the shipped mock branch's own `reset()` (`Screen9B_LinkAccounts`'s
  mock-mode `Task` closure, outside the handoff); the 0.8s beat before that `reset()` in the
  shipped screen is a screen-owned UI delay, not part of the money-path sequence, and is not
  reproduced by the bridge.
- `Tithe/Screens/Redesign/Integration/LinkCommitmentText.swift`: `LinkCommitmentText.text(
  amount:destinationLabel:)`, a one-line wrapper around `CopyBank.Commitment.statement` so the
  formula has one call site both the screen (display) and the bridge (write) share.
- `TitheTests/LinkAccountsLiveBridgeTests.swift`: `LinkAccountsHandoffTests` (7 tests) and
  `LinkAccountsLiveBridgeTests` (6 tests). See "Tests and mutants" below.

**Modified, on the proposal branch only:**

- `Tithe/Screens/Screen9B_LinkAccounts.swift`: `handleLinkSuccess`'s two mode-conditional
  Dwolla/Plaid blocks now call `LinkAccountsHandoff.linkSource`/`linkDestination` instead of
  running the sequence inline; the complete step's three writes now call
  `LinkAccountsHandoff.recordCommitment`; `commitmentText` now calls `LinkCommitmentText.text`.
  Every other line (the unconditional `handleSuccess`/`activeHandler = nil` calls, the
  mock-mode synchronous account write and 0.8s beat, the `isVerifyingSource`/
  `isVerifyingDestination` toggling, both hardcoded error strings) is byte-identical to the
  shipped code. This file is otherwise read-only per the Task 6 brief; behavior is unchanged
  and its own tests (`LinkFailureMapperTests`, `SignInErrorCopyTests`, `CoreLoopCopyTests`)
  pass unmodified.
- `Tithe/Screens/Redesign/Integration/RedesignLinkFlow.swift`: gains an optional `liveBridge:
  LinkAccountsLiveBridge? = nil` init parameter. When non-nil, the view attaches
  `LinkAccountsPlaidSheetModifier`, a `ViewModifier` holding `@ObservedObject var bridge:
  LinkAccountsLiveBridge` (non-Optional, since `@ObservedObject` cannot wrap an Optional
  directly), which presents `PlaidLinkView(linkToken:bankService:onSuccess:onExit:)` exactly
  as `Screen9B_LinkAccounts` does (`:95-114`) and forwards Plaid's callbacks to
  `bridge.resolvePresentation(_:)`. `nil` (the seeded route's own default) attaches no sheet.
  **Fix round 1 (review I1):** the modifier's `.onDisappear` calls `bridge.abandonPresentation()`,
  so a request left in flight when the flow is torn down (the member navigated back while a
  fetch or presentation was pending) does not survive to the bridge's next use.
- `Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift`: gains
  `@EnvironmentObject var bankService: BankConnectionService` (already injected by
  `TitheApp.swift`'s Gate 1 modifier chain, no new environment wiring needed upstream) and a
  `@State private var linkAccountsLiveBridgeBox = LinkAccountsLiveBridgeBox()` (a plain
  reference-type cache, so the live bridge's identity survives every body re-evaluation; see
  "The container flip" below). The `.linkAccounts` case's DEBUG-seeded `if let seed = ...`
  branch is unchanged; its `else` (and the non-DEBUG `#else`) now render a `liveLinkAccountsFlow`
  computed view instead of the bare `Screen9B_LinkAccounts()` fallback.

## Exact call sequence (moved unchanged from `Screen9B_LinkAccounts.handleLinkSuccess`)

**Source (checking), shipped `:523-571`:**

1. `bankService.handleSuccess(publicToken:institutionName:accountName:accountMask:accountType:accountId:)`
   (unconditional, both modes; stays inline at each caller, not moved into the handoff).
2. Mock mode: return `.linked(account)` immediately. No network.
3. Live mode: `await bankService.createDwollaFundingSource(purpose: .source, accountName:)`,
   then (regardless of the result) `await bankService.verifyAccountOwnership(purpose: .source)`
   (non-blocking on the outcome, a fraud signal not a gate), then `bankService.reset()`, then
   return `.linked(account)` if the funding source was created, `.failed` otherwise. Correction
   (M2): `reset()` now runs inside the handoff, before the screen's own
   `isVerifyingSource`/`linkedAccount`/`sourceLinkError` writes, rather than after them as
   shipped; the service-call order itself (create, verify, reset) is unchanged.

**Destination (savings/investment), shipped `:576-600`:**

1. `bankService.activeHandler = nil` (unconditional; NOT `handleSuccess`, which the shipped
   destination arm never calls).
2. Mock mode: return `.linked(account)` immediately.
3. Live mode: `await bankService.exchangePublicToken(publicToken:accountId:)`, then `await
   bankService.createDwollaFundingSource(purpose: .destination, accountName:)`, then return
   `.linked(account)` if the funding source was created, `.failed` otherwise. A non-ACH-routable
   brokerage/investment account fails here, exactly as shipped.

**Commitment (complete step), shipped `:481-483`:**

1. `UserDefaults.standard.set(text, forKey: "tithe.commitment.text")`.
2. `UserDefaults.standard.set(Date().timeIntervalSince1970, forKey:
   "tithe.commitment.acceptedAt")`.
3. `Task { await bankService.recordConsent(type: "commitment", text: text) }` (fire-and-forget
   in both callers, exactly as shipped: the screen advances without waiting on it).

## The container flip

Task 5's `.linkAccounts` case rendered the shipped `Screen9B_LinkAccounts()` in every branch
except a DEBUG `-titheSeedLink` launch. This task's flip keeps that DEBUG-seeded branch
(useful for capture/QA) and replaces every OTHER branch (non-seeded DEBUG, and the entire
`#else` for Release) with `RedesignLinkFlow` over the live bridge:

```swift
#if DEBUG
if let seed = OnboardingSeed.link(arguments: ProcessInfo.processInfo.arguments) {
    RedesignLinkFlow(bridge: SeededLinkAccountsBridge(...), initial: ..., ...)
} else {
    liveLinkAccountsFlow
}
#else
liveLinkAccountsFlow
#endif
```

`liveLinkAccountsFlow` builds the initial `LinkFlowState` from the real linked-account facts
(`RedesignLinkFlowModel.initialStep(sourceLinked:destinationLinked:)`, the shipped
`Screen9B_LinkAccounts.swift:88-93` restore rule Task 5 already implements and pins), not a
seed, and passes the SAME `LinkAccountsLiveBridge` instance as both `bridge:` and `liveBridge:`
to `RedesignLinkFlow`.

**Why a box, not a plain `@StateObject`:** `RedesignOnboardingContainerView` has no
environment dependency to construct `LinkAccountsLiveBridge` at struct-init time (its
`bankService`/`state` only become available once the view is placed in the environment), so
it cannot hold the bridge in a `@StateObject` directly. `LinkAccountsLiveBridgeBox` is a plain
class held in `@State` (so the BOX's own identity survives every re-render); its
`bridge(bankService:state:)` method builds the real bridge exactly once, on the first call,
and returns that SAME instance on every later call. Without this, a container re-render could
hand `RedesignLinkFlow` a freshly constructed bridge whose `pendingLinkToken` the already-
running `@StateObject` model's `requestLink` call is not the one driving the `.sheet`: a
silent mismatch, not a crash, and hard to notice in manual testing. The box closes that gap.

**`RedesignOnboardingContainerPinTests.wiredCases`** gains `"linkAccounts"` on this branch
only (the lane's own `wiredCases` set is untouched by this proposal; the note explaining why
`.linkAccounts` is absent there stays correct). The sweep-guard floor in
`test_unwiredCasesFallBackToTheShippedViews` moves from `>= 8` to `>= 7` on this branch,
dated-corrected in place, matching the pattern each earlier wiring task in this plan used.

## Carried items (not resolved by this task; disclosed for the founder)

1. **No redesign surface for the shipped error strings.** `Screen9B_LinkAccounts`'s
   `sourceLinkError`/`destinationLinkError` (`:556`, `:598`) are shown inline on the shipped
   screen. `LinkAccountsBridge.requestLink`/the `LinkOutcome` enum carry no message: `.failed`
   is a bare case. The redesign's four link screens (`LinkChooseScreen` /
   `LinkCheckingScreen` / `LinkConsentScreen` / `LinkCompleteScreen`) have no error-line slot
   at all today, and `RedesignLinkFlowModel.linkSource()`/`linkDestination()` (Task 5) already
   discard any non-`.linked` outcome silently (the pill just re-enables). This task does not
   add one. Correction (M5): only a token-fetch error (`bankService.linkState == .error`)
   logs via `TitheLog.plaid.error(BankConnectionService.memberLine(for:purpose:))`, in
   `LinkAccountsLiveBridge.requestLink`; a funding-source refusal is logged separately, inside
   `createDwollaFundingSource` itself (`TitheLog.bank`), and the bridge is silent about it.
   Both cases otherwise behave like `.exited` from the member's point of view. This is a
   designer item: someone has to decide where an error state lives on the redesigned screens
   before a live error is anything but silent there.
2. **FD-12 CTA.** Not addressed by this task; carried from the plan's own outstanding items
   list (not re-litigated here since it does not intersect the link-account flow).
3. **FD-25, commitment act on Continue (ruling B4).** `RedesignLinkFlowModel.complete()`
   already calls `bridge.recordCommitment()` then `onComplete()` in that order (Task 5), which
   is the shape ruling B4 requires. This task's `LinkAccountsLiveBridge.recordCommitment()`
   performs the actual shipped writes (rather than Task 5's no-op seeded stub); no further
   change to the model or the container's `.linkAccounts` `onComplete` closure was needed.
4. **Dwolla is retired.** `BankConnectionService.createDwollaFundingSource` (shipped
   `:394-415`) was retired 2026-08-06 and unconditionally returns `false`, logging an error,
   regardless of mode. This means `LinkAccountsHandoff.linkSource`/`linkDestination`'s LIVE
   branch can never presently return `.linked` in a real build; every live-mode link attempt
   resolves to `.failed` today. This is inherited shipped behavior (the savings/Future path is
   gated dark by `config/launch.savingsEnabled` and filtered out of onboarding at
   `Screen6_Redirect`, so no member can reach this live path today either way): this task
   mirrors the shipped sequence exactly rather than "fixing" the retirement, which is out of
   scope for a link-bridge task and is itself a money-path decision for the founder.
5. **The source-scan pin `test_bridgeProtocolHasNoLiveConformerOnTheLane` now asserts a
   different set.** On the lane, this test asserts no file under `Tithe/Screens/Redesign` or
   `Tithe/Components/Redesign` calls `createDwollaFundingSource`. On this proposal branch it
   asserts EXACTLY `["LinkAccountsHandoff.swift"]`: the one file that legitimately calls it
   now, per this task's own design. This is a deliberate, disclosed change to the test's
   assertion on this branch only (see the test's own updated doc comment); the lane's own copy
   of this test is untouched (confirmed: `git diff --stat c726435..HEAD -- Tithe TitheTests`
   is empty on the lane).

## Tests and mutants

**Focused run** (foreground, `-derivedDataPath ~/Library/Developer/Xcode/DerivedData/tithe-
proposal-link`, simulator `A4A9C095-2498-4583-8DB7-53A7713106F0`):

- `LinkAccountsHandoffTests` (7), `LinkAccountsLiveBridgeTests` (6),
  `RedesignLinkFlowModelTests` (10, including the changed
  `test_bridgeProtocolHasNoLiveConformerOnTheLane`), `RedesignLinkFlowPinTests` (9),
  `LinkAccountsSeededBridgeTests` (5), `RedesignOnboardingContainerPinTests` (2, including the
  changed sweep-guard floor), `BankConnectionServiceTests` (6): **45/45 passed, 0 failed.**
- `SignInErrorCopyTests` (3), `LinkFailureMapperTests` (5), `CoreLoopCopyTests` (65): confirms
  Screen9B's own edits did not disturb the mapper call-count pin
  (`testScreen9BWiresBothOnChangeSitesToTheMapper`, unaffected since the `onChange` handlers
  themselves were never touched). **73/73 passed, 0 failed.**

**Full suite**, same DerivedData: **2081 total, 2077 passed, 4 skipped (pre-existing), 0
failed** (`xcrun xcresulttool get test-results summary`). Task 5's fix round reported 2068
total; 2068 + 13 new tests (7 + 6) = 2081, exactly the new total, no other test count moved.
The floor (`MIN_IOS_TESTS`, `scripts/ship-check.sh:74`) was not touched, per the plan's own
constraint that floor bumps happen only after Task 1 and at the plan's end.

**Test posture on Firebase network calls.** `BankConnectionService.verifyAccountOwnership`
and `.exchangePublicToken` call real Firebase Functions when `mode == .live`, and
`.recordConsent` does so UNCONDITIONALLY regardless of mode. `FirebaseApp.configure()` runs at
the test host's own launch (`TitheApp.swift:74`), so a naive `mode: .live`
`BankConnectionService` in a test would reach the real backend. `LinkAccountsLiveBridgeTests`
mirrors `BankConnectionServiceTests`' own restraint (mock mode + pure logic only) for the
`BankConnectionService(mode: .mock)` paths, and adds `RecordingBankConnectionService`, a test
subclass (the base class is not `final`) overriding exactly those four methods, to exercise the
LIVE branch of `LinkAccountsHandoff` at runtime with zero network. This subclassing technique
is the escape hatch the Task 6 brief itself offered ("if it cannot be faked without editing it,
test the pure handoff enum through the mode path and say so"), used here to go further than
the brief's fallback, since `BankConnectionService` turned out to be an ordinary (non-final)
class and therefore genuinely fakeable this way.

**Named mutants**, each shasum-verified before and after:

Original `LinkAccountsHandoff.swift` shasum (confirmed identical before mutation and after
each restore):
```
cef05327c265230f2086907f7b8468cd3125bd01dfd51e81981517a200888407  Tithe/Screens/Redesign/Integration/LinkAccountsHandoff.swift
```

- **(p) return `.linked` without awaiting `createDwollaFundingSource` success.** Mutated
  `linkSource`'s `return ok ? .linked(account) : .failed` to `return .linked(account)`.
  Mutated shasum
  `c4eb96b610b847f3b80c3c4c6329dde4769112610f8b5d1f25db71861d6d6d28`. Bundle
  `mutant-p-1789081462.xcresult`: `LinkAccountsHandoffTests` 6/7 passed, 1 failed;
  `test_linkSource_liveMode_fundingSourceRefused_returnsFailed` failed as expected
  (`XCTAssertEqual failed: ("linked(...)") is not equal to ("failed")`). Restored; shasum
  matched the original exactly, `diff` clean.
- **(q) skip `recordConsent` in `recordCommitment`.** Removed the
  `Task { await bankService.recordConsent(...) }` line. Mutated shasum
  `72255503824cf592cb8fed53e29587aee7bc149720b77e35e18f6f8abe3386eb`. Bundle
  `mutant-q-1789081544.xcresult`: `LinkAccountsHandoffTests` 6/7 passed, 1 failed;
  `test_recordCommitment_writesUserDefaultsAndFiresRecordConsent` failed as expected (an
  `XCTestExpectation` timeout, plus the three follow-on assertions on `recordConsentCalls`).
  Restored; shasum matched the original exactly, `diff` clean.

Post-restore re-run (`postrevert` bundle): `LinkAccountsHandoffTests` + `LinkAccountsLiveBridgeTests`
13/13 passed, 0 failed.

### Fix round 1 (Task 6 review I1, I2, M1, M3, M4; ruling S8)

Three tests added to `LinkAccountsLiveBridgeTests` (6 -> 9): the two named in the review's I1
fix (`test_abandonPresentation_duringPresentPlaidLink_returnsExitedAndClearsState`,
`test_abandonPresentation_duringRequestLinkFetch_returnsExitedAndNeverPresentsPlaid`) and the
one named in I2's fix (`test_requestLink_secondConcurrentCall_refusesWhileFirstInFlight`).
`LinkAccountsHandoff.swift` was not touched this round; its shasum
(`cef05327c265230f2086907f7b8468cd3125bd01dfd51e81981517a200888407`) is unchanged from the
original review, so named mutants (p) and (q) above still stand as verified.

- Focused (foreground, same DerivedData and simulator as above): `LinkAccountsHandoffTests` (7),
  `LinkAccountsLiveBridgeTests` (9), `RedesignLinkFlowModelTests` (10),
  `RedesignOnboardingContainerPinTests` (2): **28/28 passed, 0 failed.**
- Full suite: **2084 total, 2080 passed, 4 skipped (pre-existing), 0 failed**
  (`xcrun xcresulttool get test-results summary`). 2081 (original review total) + 3 new tests
  = 2084, exactly the new total; no other test count moved.
- **(r) remove the generation check** (`guard requestGeneration == generation else { return
  .exited }` deleted from `requestLink`). Baseline shasum
  `4dff6233dbf46047940ae408be8aa5091bd850aaa707181d2f85eebd479825cf`
  `Tithe/Screens/Redesign/Integration/LinkAccountsLiveBridge.swift`. Mutated shasum
  `9d0fce98395520d1b584e51f59194107ac8fb3781f6ac2af523d5701d82f8e22`. `LinkAccountsLiveBridgeTests`
  8/9 passed, 1 failed: `test_abandonPresentation_duringRequestLinkFetch_returnsExitedAndNeverPresentsPlaid`
  failed as expected (`XCTAssertEqual failed: ("linked(...)") is not equal to ("exited")`).
  Restored; shasum matched the baseline exactly.
- **(s) remove the in-flight guard** (the `guard !isRequestInFlight ... isRequestInFlight = true
  ... defer { isRequestInFlight = false }` block deleted from `requestLink`). Same baseline
  shasum. Mutated shasum `74aabcb31f16c3dd36e6b14327196e7469b10ff4e367f263d95bd0fb41ba244f`.
  `LinkAccountsLiveBridgeTests` 8/9 passed, 1 failed:
  `test_requestLink_secondConcurrentCall_refusesWhileFirstInFlight` failed as expected
  (`XCTAssertEqual failed: ("linked(...)") is not equal to ("failed") - a second call while one
  is in flight refuses outright`). Restored; shasum matched the baseline exactly.
- Post-restore re-run (`postrevert` bundle): `LinkAccountsLiveBridgeTests` +
  `LinkAccountsHandoffTests` 16/16 passed, 0 failed.

## Apply command

From the redesign lane, at the Task 5 fix-round head (`c726435`) or later, with a clean
working tree:

```bash
git apply .planning/proposals/2026-09-10-link-accounts-live-bridge.patch
```

`git apply --check` was confirmed clean against the lane at `c726435` (this document's own
verification step). If the lane has moved past `c726435` by the time this is converted, re-run
`git apply --check` first; a 3-way apply (`git apply -3`) is the fallback if straightforward
context has drifted.

After applying, the new files' project registration lines are already part of the patch (the
`Tithe.xcodeproj/project.pbxproj` hunk), so no manual Xcode project-file editing is needed.
Re-run the focused and full test suites named above before committing the converted change on
the lane.
