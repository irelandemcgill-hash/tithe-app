# Task 6 review: live link bridge, staged as a proposal (money path; founder converts)

Reviewed read-only. Proposal branch `proposal/link-accounts-live-bridge` at `adbcb8d`
(worktree `.claude/worktrees/proposal-link`, range `c726435..adbcb8d`, 10 files, +764/-52),
and the lane's docs commit `a24acdb` (range `c726435..a24acdb`, 3 files under
`.planning/proposals/`). Inputs: the Task 6 brief and report, plan rulings B2 and B4 and
section 2.1, ledger rulings S1 to S7, the proposal document, the shipped
`Screen9B_LinkAccounts.swift` at `c726435`, `BankConnectionService.swift`,
`PlaidLinkView.swift`, `LinkAccountsBridge.swift`, `RedesignLinkFlowModel.swift`,
`RedesignLinkFlow.swift`, `TitheApp.swift`, and the six cited `.xcresult` bundles under
`scratchpad/task6/`.

## Verification record

- `git diff --stat c726435..a24acdb -- Tithe TitheTests` on the lane: empty. The lane commit
  touches only `.planning/proposals/2026-09-10-link-accounts-live-bridge.md`, `.patch`, and
  `-reports/task-6-report.md` (identical to the sdd copy).
- `git apply --check .planning/proposals/2026-09-10-link-accounts-live-bridge.patch` on the
  lane: clean. The patch is byte-identical to `git diff c726435..adbcb8d` on the branch.
- Proposal branch `git diff --stat` on `BankConnectionService.swift`, `PlaidLinkView.swift`,
  `CopyBank.swift`, `OnboardingState.swift`, `OnboardingStore.swift`,
  `ConsequenceService.swift`, `SessionService.swift`, `DonationService.swift`: empty; none of
  those names appear in `git diff --name-only`.
- `REDESIGN_ENABLED` sites: 5 on `c726435`, 5 on `adbcb8d` (no new site; the container's
  `.linkAccounts` case is inside Gate 1's existing `#if` at `TitheApp.swift:455`).
- Bundles (`xcrun xcresulttool get test-results summary`):
  `fullsuite-1789081691`: 2081 total, 2077 passed, 4 skipped, 0 failed.
  `focused1-1789081323`: 45/45. `focused2-1789081403`: 73/73. `postrevert-1789081633`: 13/13.
  `mutant-p-1789081462`: 7 total, 6 passed, 1 failed,
  `test_linkSource_liveMode_fundingSourceRefused_returnsFailed()`.
  `mutant-q-1789081544`: 7 total, 6 passed, 1 failed,
  `test_recordCommitment_writesUserDefaultsAndFiresRecordConsent()`.
- `LinkAccountsHandoff.swift` shasum on the branch head and in the clean working tree:
  `cef05327c265230f2086907f7b8468cd3125bd01dfd51e81981517a200888407`, matching the cited
  original.
- `createDwollaFundingSource` (`BankConnectionService.swift:412-415`): logs an error and
  returns `false` unconditionally, every mode. Confirmed.

## Strengths

1. **One copy of the Dwolla/Plaid sequence, and it is the shipped one.**
   `LinkAccountsHandoff.linkSource` runs `createDwollaFundingSource(.source, "\(institution)
   \(account)")`, then `verifyAccountOwnership(.source)` regardless of the result, then
   `reset()`, then `.linked` only when the funding source was created. `linkDestination` runs
   `exchangePublicToken(publicToken, accountId:)` then `createDwollaFundingSource(.destination,
   ...)`. That is the shipped `:535-571` and `:576-600` order exactly. `handleSuccess` (source)
   and `activeHandler = nil` (destination) stay inline and unconditional at both callers, with
   the reasoning for leaving them out of the async enum recorded in the file header. A
   `grep` of the branch shows `createDwollaFundingSource`, `exchangePublicToken` and
   `verifyAccountOwnership` called from exactly one onboarding file, the handoff.
2. **The shipped screen's behaviour survives.** Both hardcoded error strings are present
   verbatim and still shown on `Screen9B_LinkAccounts` (`.failed, .exited` arms); the mock
   branches (synchronous account write, 0.8s beat, source-side `reset()`) are untouched;
   `isVerifyingSource` and `isVerifyingDestination` toggle at the same points; the two
   `.onChange` sites the mapper pin counts were not touched (`focused2` 73/73 confirms).
3. **Funding-source refusal matches on both surfaces at the money layer.** With Dwolla retired,
   every live attempt resolves to `.failed` in both the screen and the bridge; in both, the
   account is NOT committed to `state.linkedAccount`/`linkedDestinationAccount`, and in both,
   `handleSuccess` has already persisted the source account to `LinkedAccountStore` and kicked
   the token exchange, exactly as shipped. The only difference is the member-facing surface
   (shipped error line versus a silently re-enabled pill), which the doc discloses as carried
   item 1.
4. **Commitment writes are the shipped three.** `tithe.commitment.text`,
   `tithe.commitment.acceptedAt`, and a fire-and-forget `recordConsent(type: "commitment",
   text:)`, over `LinkCommitmentText.text(amount:destinationLabel:)`, which is
   `CopyBank.Commitment.statement(amount:destination:)` with `Int(state.titheAmount)` and
   `state.destinationType.label`, the same two inputs the old private computed property used.
   Mutant q proves the consent write is load-bearing in the tests.
5. **Plaid presentation reuses `PlaidLinkView` unchanged**, so `activeHandler` is still stored
   by the view (`PlaidLinkView.swift:52`) and `continueFromOAuth` (`TitheApp.swift:338, 380`)
   still resumes the same handler. `onExit` maps to `bankService.handleExit()`; a Plaid
   handler-creation error flows through `onExit` too. The sheet's `bankService` comes from the
   same environment object the bridge holds (`TitheApp.swift:463`).
6. **Container flip is minimal and honest.** DEBUG seed branch kept; both non-seeded branches
   render `liveLinkAccountsFlow`; initial state comes from the shipped restore rule via
   `RedesignLinkFlowModel.initialStep`; `wiredCases` gains `"linkAccounts"` and the sweep
   floor moves 8 to 7 with a dated correction, and the fallback-parity pin still runs over the
   remaining unwired cases. The `LinkAccountsLiveBridgeBox` reasoning (a stable bridge identity
   across container re-renders) is sound and explained.
7. **Test posture is careful about the network.** `RecordingBankConnectionService` overrides
   exactly the three live-mode Firebase calls plus the unconditional `recordConsent`;
   `init(mode: .live)` itself only loads the store (`BankConnectionService.swift:85-97`), so
   the live branch of the handoff is exercised at runtime with zero network. The
   `isVerifyingDestination` test gates inside `createDwollaFundingSource` and asserts while the
   call is parked, which is the right proof.
8. **The lane is clean and the doc carries what the brief asked for**: apply command, branch
   head, carried items (error-line surface, FD-12, FD-25, Dwolla retirement, the changed
   source-scan pin), and an accurate exact-call-sequence section.

## Issues

### Critical

None.

### Important

**I1. A pending presentation survives the flow leaving the screen; on return it presents
Plaid unbidden and resumes a dead model's request.**
`Tithe/Screens/Redesign/Integration/LinkAccountsLiveBridge.swift:109-113`
(`presentPlaidLink`), `RedesignLinkFlow.swift:94-100` (the sheet modifier),
`RedesignOnboardingContainerView.swift:200-210` (the box).
What: the bridge is cached for the container's lifetime in `LinkAccountsLiveBridgeBox`, but
the flow view and its `@StateObject` model are recreated each time `.linkAccounts` is shown.
`RedesignLinkFlowModel.back()` is callable while a request is in flight (by design, Task 5),
so from `checking` a member can tap Continue (live `fetchLinkToken` in flight), Back (to
`choose`, same flow), Back again (`state.goBack()`, flow removed). When the token then
arrives, `requestLink` publishes `pendingLinkToken` with no sheet attached and parks the
continuation. On the next visit to `.linkAccounts`, the same bridge is handed to a new flow
whose modifier sees `pendingLinkToken != nil` and presents Plaid immediately, for the stale
purpose, before any tap. Completing it resumes the OLD model's task: `handleSuccess` (store
save, live token exchange) and the Dwolla sequence run, then the old model's stale-step guard
discards the outcome, so `LinkedAccountStore` holds an account that `state.linkedAccount`
does not. The shipped screen does not have this shape: `showingPlaidLink` is screen `@State`,
fresh on return, and a lingering `.ready` does not retrigger `onChange`.
Why: this is constraint 2's "no leaked continuation if the flow disappears mid-request", and
the divergence lands on the money path (a token exchange and a store write whose result the
flow throws away). Narrow window (one to two seconds on a live fetch, two quick taps), dark
today (Dwolla retired, Future path gated), but it is exactly the kind of state split a
conversion should not inherit.
Fix (bridge and flow only; handoff and Screen9B untouched): add
`func abandonPresentation()` to the bridge that resumes any pending continuation with
`.exited`, calls `bankService.handleExit()`, clears `pendingLinkToken`, and bumps a private
generation counter; have `requestLink` capture the generation before `fetchLinkToken()` and
return `.exited` instead of presenting when it has moved. Call `abandonPresentation()` from
the sheet modifier's `.onDisappear`. Two tests: (a) start `presentPlaidLink`, abandon, expect
`.exited`, nil token, `linkState == .idle`; (b) start `requestLink` on a mock service (1.5s
fetch), abandon before it resolves, expect `.exited` and that `pendingLinkToken` was never
set.

**I2. The bridge itself neither refuses nor serialises a second `requestLink` while one is in
flight.** `LinkAccountsLiveBridge.swift:49-52` (`requestLink`) and `:109-113`
(`presentPlaidLink`).
What: a second call re-sets `linkingPurpose`, refetches, and `presentPlaidLink` overwrites
`pendingContinuation`, so the first continuation is released un-resumed (runtime
"leaked its continuation" warning; the first caller's task never returns). Today this cannot
happen from production because `RedesignLinkFlowModel.linkSource()/linkDestination()` guard
on `state.isRequesting` and there is one model per flow, so the system as a whole serialises.
Why: constraint 5 names the bridge, the bridge is a public `@MainActor` class with two
non-private entry points, and the guard is two lines. I1's fix makes a second in-flight
request slightly more plausible (a re-entered flow over the same bridge), so the guard should
land with it.
Fix: `private var isRequestInFlight = false`; in `requestLink` `guard !isRequestInFlight
else { return .failed }`, set true, `defer { isRequestInFlight = false }`; in
`presentPlaidLink` `guard pendingContinuation == nil else { return .failed }`. Test: two
concurrent `requestLink` calls on a mock service; assert one `.linked`, one `.failed`, and a
single `fetchLinkToken` transition (or `mockLinkedAccount` read).

### Minor

**M1. The bridge's mock source path omits the shipped `reset()` and the 0.8s beat.**
`LinkAccountsLiveBridge.swift:83-93, 140-150` versus `Screen9B_LinkAccounts.swift:570-578`
(branch numbering). The mock-mode `reset()` lives in the screen's mock branch, outside the
handoff, so after a mock source link through the bridge `linkState` stays `.success(account)`.
No effect on the flow (`fetchLinkToken` sets `.loading` first) and DEBUG-only (`mode` is
`.mock` only under `#if DEBUG`, `BankConnectionService.swift:89-93`), but it is a second
description of the mock sequence and the brief said "link and advance after the shipped
beat". Fix: call `bankService.reset()` in `resolve(.source)`'s mock return, or state in the
doc that the beat and the mock-side `reset()` are screen concerns left behind on purpose.

**M2. `reset()` now runs before the screen's own writes, not after.**
`LinkAccountsHandoff.swift:37`; shipped `Screen9B_LinkAccounts.swift:560`. Shipped order inside
`MainActor.run`: `isVerifyingSource = false`, `linkedAccount`/`linkStep` or `sourceLinkError`,
then `reset()`. Now `reset()` runs inside the handoff, before `isVerifyingSource = false` and
the writes. The service-call order (create, verify, reset) is unchanged; `reset()` only sets
`linkState = .idle` (`:200-202`); the screen's `onChange` ignores `.idle` and the spinner keys
on `isVerifyingSource`, so I found no observable effect. The report's "every other line is
byte-identical" overstates; the doc's "Exact call sequence" describes the new order
accurately. Fix: one sentence in the report and doc naming the moved `reset()`.

**M3. Cosmetic edits to shipped comment lines in the money-path file.**
`Screen9B_LinkAccounts.swift` at the `// Use existing BankConnectionService flow`, `// Identity-
match verification`, and both `// Mock mode: no backend wiring` comments (plus the
`RedesignLinkFlow.swift:15` doc comment): em dashes replaced with colons. Harmless, but the
brief called the file otherwise read-only, ruling S3 says Swift comments follow house style and
are not swept, and it contradicts the "byte-identical" claim. Fix: drop those four comment
hunks from the patch, or leave them and reword the report.

**M4. Prose rules.** The report (both copies; the lane commit carries the
`-reports/task-6-report.md` copy) uses "failure"/"failures" at lines 143 and 166. New Swift
comment in `TitheTests/RedesignOnboardingContainerPinTests.swift` (the `wiredCases` note,
"...call) — this branch's own container flip...") carries an em dash; the test doc comment
and one assertion message in `LinkAccountsLiveBridgeTests.swift` (mutant p note, "reset()
runs on failure too") use the banned word. S3 exempts Swift comments; listed because the brief
asked. Proposal doc and both commit messages are clean. Fix: controller normalises the report
as under S3; swap the em dash for a colon in the pin comment on the branch.

**M5. Two inaccuracies in the proposal doc.** Carried item 1 says a `.failed` outcome "logs via
`TitheLog.plaid.error(BankConnectionService.memberLine(...))`"; only the token-fetch `.error`
branch does (`LinkAccountsLiveBridge.swift:59-62`). A funding-source refusal is logged only
inside `createDwollaFundingSource` itself (`TitheLog.bank`), and the bridge is silent about it.
The closing paragraph is garbled ("After applying, register the four new files' registration
lines are already part of the patch"). Fix: two sentence edits.

## Recommendations

1. Land I1 and I2 together on the proposal branch as a fix round, regenerate the patch
   (`git diff c726435..<new head>`), re-run `git apply --check` on the lane, and update the
   branch head in the doc. Neither touches `LinkAccountsHandoff.swift` or
   `Screen9B_LinkAccounts.swift`, so the shasum-verified mutants stand; add the three tests
   named above to `LinkAccountsLiveBridgeTests`.
2. Observation, no action: the sheet binding's `set(false)` maps any non-Plaid dismissal to
   `.exited` plus `handleExit()`, where the shipped swipe path only cleared `showingPlaidLink`.
   Plaid's own modal sits over the sheet so real swipes reach Plaid's `onExit` anyway; the
   binding path is belt-and-braces and its `handleExit()` is the better reset.
3. Observation, no action: `isVerifyingDestination` is published on the bridge, but the flow
   reads it through the model, which does not republish on bridge changes. There is no gap
   because `state.isRequesting` (which the model does publish) spans the same interval and
   the `showsLater` expression ORs the two.
4. For the founder's conversion decision: the doc's carried item 4 is the one that matters.
   With Dwolla retired, the live route can only ever resolve `.failed`, and on the redesign
   surface that is silent (carried item 1). Converting the flip before an error-line slot
   exists on the redesign link screens means a live member who reaches the Future path sees
   a pill that re-enables and nothing else. Recommend converting the handoff extraction and
   the bridge now (they are faithful and tested) but holding the container flip until the
   designer item in carried item 1 is settled, or until the Future path is un-gated with a
   rail behind it.
5. Report hygiene for the next brief: cite bundle paths (they were under `scratchpad/task6/`
   and had to be searched for), and reserve "byte-identical" for lines that are.

## Assessment

**Ready for the founder to convert: With fixes.** The money-path sequence is moved without
reordering, the shipped screen keeps its behaviour and its error strings, the commitment
writes are the shipped three, and every cited bundle and shasum checks out. Two bridge-only
Important items (a presentation that outlives the flow and re-presents on return, and no
in-flight guard on the bridge itself) should land as a small fix round before the patch is
applied.
