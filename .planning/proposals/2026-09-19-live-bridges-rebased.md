# Proposal: the two live bridges, rebased onto the lane head (2026-09-19)

**Status: NOT APPLIED.** Both patches are staged proposals only, per the money-path hard gate
(`CLAUDE.md` Engineering Method: "Dwolla / Plaid / StoreKit / settlement /
consequence-execution logic is NEVER changed autonomously — findings are staged as proposals;
the founder converts them with an explicit approval"). Nothing here has been merged,
cherry-picked, pushed or deployed. No Plaid call, no StoreKit purchase and no money movement was
executed or simulated in producing it.

This document does not add approval language of its own. The rulings quoted below are quoted
from the two original proposal documents; they are the founder's words as those documents
recorded them, not a new grant.

**Base hash:** `abda1d47bdb41ac0555679f68380b8b4f36efa5b` (`abda1d4`), the `redesign-2026-09`
lane head at the time of this rebase.

> **Added 2026-09-18, after the rebase, on the founder's word (verbatim: "fix Settings, add BankConnectionService to the digest pin").** `TitheTests/MoneyPathDigestPinTests.swift` now pins `Tithe/Services/BankConnectionService.swift` at the lane's digest `4480845d…591e48`. This document's "no digest moved, nothing to re-pin" finding below is therefore superseded: **applying link v3 now FAILS that test by design**, and the conversion commit must re-pin the file to the v3 digest `bda34be7980cedf70510f7d8699f64d7650fb67b324c8c945cbfa8e551c100eb` (computed from `proposal/link-accounts-live-bridge-v3`; re-compute with `shasum -a 256` after applying, and again after the Settings proposal if it edits the file). The Settings fix is the third patch in the order: `2026-09-19-settings-relink-witness.{md,patch}`.

## Why this rebase exists

A Release build cannot link a bank account today. `BankConnectionService` runs `.live` in
Release (`Tithe/Services/BankConnectionService.swift:88-92`), and `createDwollaFundingSource` is
a hard `return false` since Dwolla was retired 2026-08-06
(`Tithe/Services/BankConnectionService.swift:432-435`), so the shipped link screen's source step
always errored. The fix already existed as a reviewed proposal, but both staged patches had
drifted off the lane head (202 lane commits since the link proposal's base) and no longer
applied. This rebase brings them forward. **A rebase resolves conflicts and nothing else — no
proposal's design was changed.**

## The founder rulings these proposals carry (quoted from the original documents)

From `.planning/proposals/2026-09-10-link-accounts-live-bridge.md`:

> **Founder rulings, 2026-09-11, verbatim as given:** "Go with option 1, savings-only
> at V1, cut it." Option 1 is the witness model: an account is linked when Plaid
> returns it and the public-token exchange succeeds, with no funding source and no
> ACH origination anywhere in onboarding. Savings-only at V1 means the Investments
> destination is hidden on both link screens until brokerage verification is proven
> out. Both rulings are money-path and land in this same staged proposal for the
> founder to convert once.

From `.planning/proposals/2026-09-12-paywall-live-bridge.md` (that proposal records no separate
founder quote; it rests on the gate itself and on ruling B2's reading of it):

> **Status: NOT APPLIED.** Staged as a proposal only, per the money-path hard gate
> (`CLAUDE.md` Engineering Method: "Dwolla / Plaid / StoreKit / settlement /
> consequence-execution logic is NEVER changed autonomously; findings are staged as
> proposals; the founder converts them with an explicit approval") and ruling B2's reading of
> it (plan 2): reproducing a shipped private money-path handler in a second place is a
> money-path edit, even when the service it calls is untouched.

## Branches and artifacts

| branch | head | contents |
|---|---|---|
| `proposal/link-accounts-live-bridge-v3` | `89cac13eb1097de698d9969d2d5f0e564b1fb9d1` | link bridge, merged onto `abda1d4` |
| `proposal/paywall-live-bridge-v2` | `e844908126f4a8234ec6ca0ab1e7b8a8e4400ca1` | paywall bridge, cut from link v3 |
| `tmp/paywall-standalone` | `0443593` | paywall on `abda1d4` alone (source of the standalone patch) |
| `proposal/live-bridges-docs-2026-09-19` | this commit | documents and patches only |

Route taken: `git merge --no-ff` of each original proposal head (`91d5c7c` for link, `27f9b87`
for paywall) rather than `git apply --3way`. Both proposal branches share a real ancestor with
the lane (`b2a4f5b` and `f12bc6f` respectively), so a merge gives git a true three-way base and
the most faithful carry-over; `--3way` on the old patch files would have discarded that history.

Patches (regenerated from the lane head; the 2026-09-10 and 2026-09-12 patch files are kept
unchanged as history):

- `.planning/proposals/2026-09-19-link-accounts-live-bridge-v3.patch` — applies to `abda1d4`.
- `.planning/proposals/2026-09-19-paywall-live-bridge-v2.patch` — applies **on top of** the link
  v3 patch. This is the documented order: link first, then paywall.
- `.planning/proposals/2026-09-19-paywall-live-bridge-v2-standalone.patch` — applies to
  `abda1d4` alone, for converting the paywall without the link bridge. The standalone variant
  is mechanical: merging the paywall proposal onto the bare lane head conflicts **only** in
  `project.pbxproj`, and only as a union of file registrations.

## What changed since v2: the conflict table

Six conflicted regions across three merges. **None of the resolutions is more than context.**
Every one is either "both sides added distinct things at the same anchor, keep both" or
arithmetic on a counter that both proposals were already decrementing.

| # | merge | file | what the lane changed since | what the proposal wanted | resolution | why context-only |
|---|---|---|---|---|---|---|
| 1 | link → `abda1d4` | `RedesignOnboardingContainerView.swift` | added `modelContext`, `scheduleService`, `auditService`, `didFireCelebrationHaptic` properties (plan 3 Tasks 3/4) | adds `bankService` and `linkAccountsLiveBridgeBox` properties | kept both, in lane-then-proposal order | Two disjoint sets of property declarations at the same insertion point. Neither references the other; no expression, branch or call changed. |
| 2 | link → `abda1d4` | `RedesignOnboardingContainerPinTests.swift` | added `startingSchedule` and `celebration` to `wiredCases`; added a NOTE saying `.paywall` and `.linkAccounts` are deliberately absent | adds `linkAccounts` to `wiredCases` | kept the lane's two entries and its `.paywall` NOTE; dropped the lane's `.linkAccounts` NOTE; added the proposal's `linkAccounts` entry | The dropped NOTE is a prose assertion that `.linkAccounts` is unwired. Wiring it is precisely what the proposal does and what its own comment says ("THIS DIFFERS FROM THE LANE"). Leaving the NOTE would have left a false statement beside the entry that contradicts it. No test logic changed. |
| 3 | link → `abda1d4` | `RedesignOnboardingContainerPinTests.swift` (sweep guard) | moved the floor 8 → 6 | moved it 8 → 7 | 5 | The guard is `XCTAssertGreaterThanOrEqual(unwired.count, N)` and tracks down by one per newly wired case. The two decrements are independent: lane 6, minus `linkAccounts`, = 5. Proven by the test passing (see below), not asserted. |
| 4 | paywall → link v3 | `Tithe.xcodeproj/project.pbxproj` (8 regions) | many new lane file registrations | two new paywall file registrations | union of both sides | Additive list entries in four sections. Verified by build, not by eye: `PaywallLiveBridge.swift` and `PaywallLiveBridgeTests.swift` each carry all four entries (PBXBuildFile, PBXFileReference, group children, Sources phase), and both Debug and Release builds link. |
| 5 | paywall → link v3 | `RedesignOnboardingContainerView.swift` | link v3 appends `liveLinkAccountsFlow` plus the `LinkAccountsLiveBridgeBox` class after the struct | appends `livePaywall` | both properties inside the struct, `livePaywall` placed before the closing brace, class kept after it | Two disjoint computed properties. The only judgement was placement: `livePaywall` must sit inside the struct, since the HEAD side's closing brace had moved down past the appended class. Bodies are byte-identical to the proposal's. |
| 6 | paywall → link v3 | `RedesignOnboardingContainerPinTests.swift` | link v3's floor is 5 and its `.linkAccounts` NOTE is gone | paywall's floor is 5 and its `.paywall` NOTE is gone | **4**, and both NOTEs dropped | See the warning below. |
| — | paywall → `abda1d4` (standalone) | `project.pbxproj` only (8 regions) | lane file registrations | paywall's two | union | Same as #4. The container view and the pin tests auto-merged; the standalone floor reads 5, the paywall proposal's own original arithmetic. |

### The one thing a textual merge got silently wrong

Conflict #6 deserves the founder's eye, because it is the kind of thing that passes review by
looking unchanged. Each proposal independently computed the sweep-guard floor for **its own**
single conversion, and both arrived at the number **5** — link because 6 − `linkAccounts` = 5,
paywall because 6 − `paywall` = 5. Git therefore merged that assertion line with no conflict at
all and kept 5. But with **both** applied the lane's 6 loses **two** wired cases, so the floor
is **4**. Corrected to 4 on `proposal/paywall-live-bridge-v2`, with the reasoning recorded as a
dated comment in the file. This is arithmetic on a counter, not a behaviour change — and it is
proven by the suite passing, not by this paragraph.

## Test results

All runs used `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`, scheme `Tithe`,
simulator **iPhone 17 Pro `E8ABAB3C-B453-4E75-99E2-B8084043B39E`**, and
`-derivedDataPath ~/Library/Developer/Xcode/DerivedData/tithe-proposals`. The lane's own
simulator (`21BBED78-…`) and DerivedData (`tithe-redesign-p3`) were not touched, and
`scripts/ship-check.sh` was not run.

**`proposal/link-accounts-live-bridge-v3` — focused: 67 executed, 0 failures.**

| class | executed |
|---|---|
| `BankConnectionServiceTests` | 7 |
| `LinkAccountsLiveBridgeTests` | 9 |
| `LinkAccountsPolicyTests` | 5 |
| `MoneyPathDigestPinTests` | 1 |
| `RedesignLinkFlowModelTests` | 14 |
| `RedesignOnboardingContainerPinTests` | 2 |
| `LinkAccountsHandoffTests` | 8 |
| `LinkAccountsSeededBridgeTests` | 5 |
| `LinkFailureMapperTests` | 5 |
| `RedesignLinkFlowPinTests` | 8 |
| `SignInErrorCopyTests` | 3 |

> **Note on the requested class list.** `LinkFailureCopyTests` is a **file name, not a class**:
> `TitheTests/LinkFailureCopyTests.swift` contains `SignInErrorCopyTests` (:32) and
> `LinkFailureMapperTests` (:97). `-only-testing:TitheTests/LinkFailureCopyTests` matches
> nothing and **fails silently** — the run reports success having executed none of it. Both real
> classes were run by name instead, and both pass. Worth knowing before anyone writes that
> filter into a gate.

**`proposal/paywall-live-bridge-v2` — full suite: 2536 executed, 4 skipped (pre-existing), 0
failures.** This is the single full-suite run, on the final paywall-on-link branch.

Reconciliation against the lane's floor (`MIN_IOS_TESTS=2506`, `scripts/ship-check.sh:84`):

| | tests |
|---|---|
| lane baseline | 2506 |
| link v3: 26 added, 1 removed | **+25** → 2531 |
| paywall v2: 5 added | **+5** → 2536 |
| observed | **2536** ✓ |

The one removed test is `RedesignLinkFlowModelTests.test_bridgeProtocolHasNoLiveConformerOnTheLane`,
which asserts no live conformer exists. The link proposal adds exactly that conformer, so its
removal is the proposal's own design, carried from the original patch — not something this
rebase decided.

**`tmp/paywall-standalone` — focused: 8 executed, 0 failures** (`PaywallLiveBridgeTests` 5,
`RedesignOnboardingContainerPinTests` 2, `MoneyPathDigestPinTests` 1). One earlier attempt hit
a simulator flake ("The test runner hung before establishing connection"), not a code failure;
the retry passed.

**Release-configuration builds** (`-configuration Release build`), the configuration in which
the defect exists: **clean, exit 0**, on both `proposal/link-accounts-live-bridge-v3` and
`proposal/paywall-live-bridge-v2`. Zero `error:` lines. Pre-existing warnings only, including a
Swift 6 main-actor conformance warning on `LinkAccountsLiveBridge` (`:23`) that is carried from
the original proposal, not introduced here.

## The digest pin finding

**No digest moved. `MoneyPathDigestPinTests` PASSES on every branch, unchanged. Nothing needs
re-pinning, so nothing was re-pinned.**

The pin hashes nine files (`TitheTests/MoneyPathDigestPinTests.swift:21-30`):
`SettlementService.swift`, `ConsequenceService.swift`, `ConsequenceStore.swift`,
`ObligationPolicy.swift`, `ObligationSurface.swift`, `DonationService.swift`,
`LinkedAccountStore.swift`, `FitnessExitDecisionView.swift`, `ConsequenceRecord.swift`.

Neither proposal edits any of the nine. The link proposal's one service edit is
`Tithe/Services/BankConnectionService.swift`, which **is not in the pinned set**; the paywall
proposal leaves `SubscriptionService.swift` byte-identical. So the guard that would have forced
a founder re-pin never fires here.

That is worth reading twice rather than as reassurance: **`BankConnectionService.swift` is a
money-path file that the digest pin does not cover.** The link proposal changes it (two edits:
`exchangePublicToken` gains a `Bool` return at `:282`, and a new `recordLinkedAccount` at
`:147`), and no automated pin objects. The gate that holds this change is the founder's own
conversion, not the test. Whether `BankConnectionService.swift` should join the nine is a
founder call, and is not made here.

## Does the blocker close? Read it in the code

On `proposal/link-accounts-live-bridge-v3`, in `.live` mode, the shipped
`Screen9B_LinkAccounts` source-link step now calls:

1. `bankService.recordLinkedAccount(account)` — `Screen9B_LinkAccounts.swift:559`. Local
   bookkeeping only (save, publish, clear the handler), deliberately **not**
   `handleSuccess`, whose detached `Task` would exchange the same public token a second time.
2. `await LinkAccountsHandoff.linkSource(...)` — `Screen9B_LinkAccounts.swift:567`.

And `linkSource` (`Tithe/Screens/Redesign/Integration/LinkAccountsHandoff.swift:47-53`) is:

```swift
guard bankService.mode == .live else { return .linked(account) }
let ok = await bankService.exchangePublicToken(publicToken, accountId: accountId)
let _ = await bankService.verifyAccountOwnership(purpose: .source)
bankService.reset()
return ok ? .linked(account) : .failed
```

**What makes it succeed is the public-token exchange and nothing else** — the witness model.
`createDwollaFundingSource` is not called; identity-match verification is awaited but its result
is discarded (a fraud signal, not a gate). The destination arm
(`LinkAccountsHandoff.swift:60-64`) is the same shape with no `reset()` and no verification.
`grep` over `Tithe/` confirms zero calls to `createDwollaFundingSource` from any onboarding
surface on this branch; the only two remaining callers are the Settings ones below.

### Finding for the founder: Settings still hits the hard `false`

**Yes — and it is worse than a no-op.** `SettingsView.swift:897` and `:927` (both line numbers
unchanged) still call `bankService.createDwollaFundingSource(...)`, which is the honest-refusal
stub returning `false` (`BankConnectionService.swift:432-435`). Under the B-reduced ruling
Settings stays a shipped screen at launch, so this ships.

In a Release build (`mode == .live`) both re-link paths therefore:

- **Source** (`:894-909`): sets `isSourceLinking`, gets `ok == false`, **reverts**
  `onboardingState.linkedAccount` to the previous account, and shows the Dwolla-era string
  *"We couldn't set up transfers from that account. Make sure it's a checking account that
  supports transfers, then try again."*
- **Destination** (`:910-938`): exchanges the public token (which succeeds), then calls
  `createDwollaFundingSource`, gets `false`, **reverts**
  `onboardingState.linkedDestinationAccount`, and shows *"We couldn't set up transfers to that
  account. For investments, connect your brokerage's cash or spending account…"*

So on a Release build, "Change account" in Settings always appears to fail, always reverts, and
always shows copy naming a transfer rail that no longer exists — while the onboarding path,
once this proposal is converted, succeeds. The two surfaces would disagree about whether the
same bank account can be linked.

This is **not fixed here**: it is money-path, it is outside both proposals' scope, and the link
proposal already discloses it as carried item #4. It is raised as a founder decision. The
options, not chosen here, are roughly: route those two call sites through
`LinkAccountsHandoff` as onboarding now does; remove the re-link controls for V1; or leave them
and accept the divergence. The copy in those two strings is also Dwolla-era and would need the
copy-register path if it changes.

## Conversion steps (for the founder, or the controller after the founder's word)

Nothing below has been done. It is written out so the conversion is mechanical when it is
authorized.

1. From the lane at `abda1d4` with a clean tree, in this order:
   ```bash
   git apply .planning/proposals/2026-09-19-link-accounts-live-bridge-v3.patch
   git apply .planning/proposals/2026-09-19-paywall-live-bridge-v2.patch
   ```
   To convert the paywall **alone**, use
   `2026-09-19-paywall-live-bridge-v2-standalone.patch` against `abda1d4` instead, and do not
   apply the other two. Do not mix the standalone patch with the stacked one.
2. If the lane has moved past `abda1d4`, re-run `git apply --check` first; `git apply -3` is the
   fallback, and a fresh merge from the two proposal branches is better than forcing a patch.
3. **Floor arithmetic** (`MIN_IOS_TESTS`, `scripts/ship-check.sh:84`): 2506 → **2531** after the
   link patch (+25 net: 26 added, 1 removed) → **2536** after the paywall patch (+5). For the
   standalone paywall route it is 2506 → **2511**. Bump the floor in the same commit that lands
   the tests, as the house standard requires.
4. **The digest re-pin: there is none to do.** `MoneyPathDigestPinTests` passes unchanged; no
   pinned digest moved. Do not re-pin anything on account of these patches. If a future round
   edits one of the nine files, that re-pin is the founder's step, not an agent's.
5. Re-run the focused classes named above and the full suite on the lane's own simulator and
   DerivedData before committing, and re-run `scripts/ship-check.sh` (this rebase deliberately
   did not).
6. Decide the Settings question above before the Release hardware walk, or the walk will surface
   it as a bug.

## What a Release-build hardware walk must show

None of this has been done: no sandbox account was linked, and no Plaid call was made. This is
the acceptance walk the conversion still needs, on a **Release build on real hardware** (the
defect does not exist in Debug, where `mode == .mock`).

1. **Reach the link screens.** The Future/savings path is gated dark by
   `config/launch.savingsEnabled` (`LaunchConfigService`, fail-closed), so the flag must be
   flipped for the test account first. That flip is a separate founder action and is not part of
   converting these patches.
2. **Onboarding → source (checking).** Choose Future, reach the link step, run Plaid Link
   against a **sandbox** institution, select a checking account.
   - **Success looks like:** the spinner (`isVerifyingSource`) clears, and the screen **advances
     to the destination step**. Before this change it stopped and showed an error every time.
   - Confirm the backend holds an access token for the item — the exchange is what the advance
     now depends on.
3. **Onboarding → destination (savings).** Link a savings account.
   - **Success looks like:** the screen advances to the complete step and Continue appears (it
     gates on `linkedDestinationAccount != nil`).
   - **Only a Savings card must be offered.** No Investments card: `LinkAccountsPolicy
     .brokerageEnabled == false` is the savings-only ruling. If an Investments card renders, the
     policy did not take.
4. **The failure path is still a real path.** Force the exchange to fail (revoke the sandbox
   item, or take the device offline after Plaid returns). The screen must show a member-facing
   line and **not** advance — the member must be able to retry. It must not advance into a link
   the backend cannot honour.
5. **Settings → Change account.** Walk it in the same Release build and record what happens.
   Per the finding above this is expected to revert and show the Dwolla-era copy. Capture it so
   the founder is deciding against an observation, not a prediction.
6. **Paywall (if that patch is converted).** On a Release build the DEBUG forward-arrival bypass
   is compiled out, so the paywall must actually render products from StoreKit, and purchase /
   restore must behave as the shipped `Screen13_Paywall` does. **Do not execute a real purchase
   to test this** — use a StoreKit sandbox account, and the founder decides whether even that
   happens.

## Open risks

1. **Settings vs onboarding will disagree** until the founder rules on the two
   `createDwollaFundingSource` call sites (above). This is the largest open item.
2. **`BankConnectionService.swift` is money-path but not digest-pinned**, so the automated guard
   that would flag a future edit to it does not exist. Raised, not fixed.
3. **Local bookkeeping is written before the exchange is known to succeed** —
   `recordLinkedAccount` (`BankConnectionService.swift:147-152`) saves and publishes before
   `linkSource` awaits the exchange, so on `.failed` the local store holds an account the
   backend has no token for. This is carried behaviour from the shipped `handleSuccess`, not
   introduced by the rebase, and the original proposal discloses it as carried item #7. The
   strictly honest ordering is a third `BankConnectionService` edit and a founder call.
4. **No redesign surface for a failed link.** The four redesign link screens still have no
   error-line slot; `RedesignLinkFlowModel` discards non-`.linked` outcomes silently. Carried
   item #1, a designer item, unresolved.
5. **The savings gate is a separate flip.** These patches change what happens *when* a member
   reaches the link screens, not *whether* they can. `config/launch.savingsEnabled` stays
   fail-closed until the founder flips it.
6. **The brokerage flip stays `false`** pending the founder's ruling that brokerage verification
   is proven out (carried item #5).
7. **Two proposals, one counter.** The sweep-guard floor is the only place where applying both
   patches produces a number neither proposal wrote. If the founder converts them separately,
   over time, the second conversion must revisit that floor — a textual merge will not.
8. **No visual verification was run.** These are integration/wiring changes with no reference
   PNG in scope, but the live link route's own capture (`linkChoose-live`) is not part of the
   sweep and no screenshot diff was produced in this rebase.

---

*Rebase performed in an isolated worktree; the lane was never written to. Branches listed above
are local and unpushed.*
