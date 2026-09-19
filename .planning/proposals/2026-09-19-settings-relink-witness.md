# Proposal: Settings' two re-link paths run the onboarding witness sequence (2026-09-19)

**Status: NOT APPLIED.** Staged as a proposal only, per the money-path hard gate
(`CLAUDE.md` Engineering Method: "Dwolla / Plaid / StoreKit / settlement /
consequence-execution logic is NEVER changed autonomously — findings are staged as proposals;
the founder converts them with an explicit approval"). Nothing here has been merged,
cherry-picked, pushed or deployed. No Plaid call was made, and no money movement was executed
or simulated, in producing it.

**Approach chosen by the founder, verbatim as given:** *"fix Settings, add
BankConnectionService to the digest pin"*. That is a choice of approach, **not a conversion**:
this patch is still unapplied and still needs the founder's explicit conversion. The second
half of that ruling was carried out on the lane, not here — `BankConnectionService.swift` is
the tenth file in `MoneyPathDigestPinTests.pinned` as of `5c43d5b`
(`TitheTests/MoneyPathDigestPinTests.swift:31-33`). This document adds no approval language of
its own.

**Base branch:** `proposal/paywall-live-bridge-v2` (`e844908126f4a8234ec6ca0ab1e7b8a8e4400ca1`)
= lane head `abda1d4` + link bridge v3 + paywall bridge v2. This patch is the **third** in the
conversion order.

**Proposal branch:** `proposal/settings-relink-witness` (`d8ab48b`).

---

## The defect

Line numbers are on the base branch, `proposal/paywall-live-bridge-v2`; both are unchanged
from the lane head.

`SettingsView.swift:897` (source) and `SettingsView.swift:927` (destination) both gated a
re-link on `bankService.createDwollaFundingSource(...)`. That method has been an honest,
logged refusal returning `false` unconditionally since Dwolla was retired 2026-08-06
(`Tithe/Services/BankConnectionService.swift:432-435`). `BankConnectionService` runs `.live`
in Release (`Tithe/Services/BankConnectionService.swift:85-93`).

So in a Release build, **both** Settings re-link paths:

- **Source** (`SettingsView.swift:894-909`): set `isSourceLinking`, received `ok == false`,
  **reverted** `onboardingState.linkedAccount` to the previous account, and showed *"We
  couldn't set up transfers from that account. Make sure it's a checking account that supports
  transfers, then try again."* (`:905`).
- **Destination** (`SettingsView.swift:910-938`): exchanged the public token (which succeeds),
  then received `false` from the funding-source call, **reverted**
  `onboardingState.linkedDestinationAccount`, and showed *"We couldn't set up transfers to that
  account. For investments, connect your brokerage's cash or spending account…"* (`:935`).

Once the link bridge converts, the shipped onboarding screen succeeds on the same account:
`Screen9B_LinkAccounts.swift:567` awaits `LinkAccountsHandoff.linkSource`, whose success rule
is the public-token exchange alone
(`Tithe/Screens/Redesign/Integration/LinkAccountsHandoff.swift:47-53`). The result is **two
shipped surfaces disagreeing about whether the same bank account can be linked**, with the
member-facing copy on the losing side naming a transfer rail that no longer exists. Under the
founder's launch ruling of 2026-09-18 (B-reduced), `SettingsView` ships as it is, so this
reaches members on 2026-09-28.

## The change

Both Settings re-link paths now await **the same functions** the converted onboarding screen
awaits — `LinkAccountsHandoff.linkSource` (`SettingsView.swift:900` on the proposal branch) and
`LinkAccountsHandoff.linkDestination` (`:936`) — so the success rule is called, not restated:
an account is linked when Plaid returns it and the public-token exchange succeeds. The live
source arm does its local bookkeeping through `bankService.recordLinkedAccount(account)`
(`:897`) rather than `handleSuccess`, whose detached `Task` would exchange the same public
token a second time; mock mode keeps `handleSuccess` byte-for-byte as shipped. The optimistic
show-then-revert behaviour, the `isSourceLinking`/`isDestinationLinking` race guards, the
trailing `bankService.reset()` and `activeHandler = nil` are all unchanged — only the rule that
decides success changed. On failure the member sees the line from the same mapper the
onboarding screen uses, via a four-line private `linkFailureLine(purpose:)` (`:963`) whose body
is identical to `Screen9B_LinkAccounts.swift:651-656`; both resolve through
`BankConnectionService.memberLine(for:purpose:)` to `CopyBank.LinkFailure.exchangeFailed`
(`Tithe/Utilities/CopyBank.swift:1930`).

**No new abstraction and no new service method were introduced.** Link v3 already had functions
that fit, and they are the ones called.

**Lines changed in `SettingsView.swift`: +60 / −37** (one function body plus the four-line
helper). No other app file is touched.

### Copy: no string was minted

**No member-facing string was written, proposed or changed by this patch.** The two Dwolla-era
literals at `:905` and `:935` are *deleted*, and the replacement line is the existing
`CopyBank.LinkFailure.exchangeFailed` reached through the existing mapper — the same string,
through the same code path, that link v3 already routes the onboarding failure to. Its source
of record is the `LinkFailure` enum, `Tithe/Utilities/CopyBank.swift:1919-1931` (CopyBank §15,
Link Failure), pinned and swept in `TitheTests/LinkFailureCopyTests.swift:159-166`, marked
`// pending review` in
CopyBank — i.e. it is an existing shipped string, not a `final` register row, and this patch
neither promotes nor alters it. **Not-yet-checked, said out loud:** CopyBank §15's strings do
not appear in `.planning/audits/2026-09-14-copy-and-docs-audit/copy-register.csv` at all
(`grep` finds no row). Getting §15 into the register is a pre-existing gap that this patch
neither creates nor closes; it is raised here, not fixed.

The two deleted literals are also the only place in Settings that said "transfers" — a word on
`LinkFailureCopySupport.bannedWords` (`TitheTests/LinkFailureCopyTests.swift:264-268`). Their
removal moves Settings toward that sweep, not away from it.

## Why this is money-path, and what it does not touch

It is money-path because it changes the rule by which the app decides a member's bank account
is linked, on the surface that repoints where money is debited from and credited to. That is
exactly the class the hard gate names, and the reason this is a proposal rather than a commit
on the lane.

What it **does not** touch, verified by the diff:

- **No transfer.** Nothing is originated, scheduled, initiated or simulated. No ACH call.
- **No funding source.** The opposite: the last two funding-source call sites in the app are
  removed. Nothing creates, updates or reads one.
- **No settlement.** `SettlementService`, `ConsequenceService`, `ConsequenceStore`,
  `ObligationPolicy`, `ObligationSurface`, `DonationService`, `ConsequenceRecord` — untouched.
- **No service, model or backend change.** The patch touches exactly three files:
  `Tithe/Screens/SettingsView.swift` and two test files.
  `Tithe/Services/BankConnectionService.swift` is **not** edited by this patch, `backend/` is
  not touched at all, and no `Tithe.xcodeproj` change is needed (no file added or removed).
- **No revoke-path change.** `revokeBankAuthorization` (`SettingsView.swift:774-792`) is
  untouched.

### `createDwollaFundingSource` now has zero callers — deliberately not deleted

After this patch, `grep` over `Tithe/` finds **no call site** for
`BankConnectionService.createDwollaFundingSource`. The method is **left in place**: one kind of
change per proposal, and deleting a money-path service method is its own decision with its own
digest consequence. Noted here for a later cleanup, not done here. The backend callable of the
same name (`backend/functions/`, listed in `DEPLOYED.md:60`) is likewise untouched and
undeployed-against.

## Tests

TDD, red before green. Both outputs recorded.

**Red** (before the change), both new assertions run together:

```
Test Case '-[TitheTests.LinkFailureMapperTests testSettingsRelinkRunsTheSameWitnessSequenceAsOnboarding]' failed (0.465 seconds).
Test Case '-[TitheTests.RedesignLinkFlowModelTests test_noOnboardingSurfaceCallsCreateDwollaFundingSource]' failed (0.120 seconds).
Executed 2 tests, with 8 failures (0 unexpected)
```

The 8 failures are the 7 assertions in the new pin plus the tightened sweep, which reported
`("["SettingsView.swift"]") is not equal to ("[]")`.

The two tests:

1. `TitheTests/RedesignLinkFlowModelTests.swift:387-401` —
   `test_noOnboardingSurfaceCallsCreateDwollaFundingSource`, **tightened, not added**. The
   existing sweep over `Tithe/Screens/` and `Tithe/Components/Redesign/` carried exactly one
   disclosed exception, `["SettingsView.swift"]`; the expectation is now `[]` and the exception
   is gone, with a dated correction in the doc comment. Deleting the exception is the whole
   assertion: a regression that puts the funding-source gate back anywhere under either root
   fails it.
2. `TitheTests/LinkFailureCopyTests.swift:204-249` —
   `testSettingsRelinkRunsTheSameWitnessSequenceAsOnboarding`, **new**, one test. Settings'
   logic is reachable only through the view, so **nothing was extracted**: this is a source pin
   in the same posture as `testScreen9BWiresBothOnChangeSitesToTheMapper` immediately above it
   (which is itself the house pattern `RedesignOnboardingContainerPinTests` uses for view call
   sites), sharing that file's existing `LinkFailureCopySupport.sourceFile` helper. It asserts
   the retired gate is absent, both handoff functions are called, the live source arm uses
   `recordLinkedAccount`, both failure lines come from `linkFailureLine`, and neither
   Dwolla-era literal remains. Named mutants it kills: the gate reintroduced in either path;
   either literal typed back in; the handoff call dropped while the revert stays (a re-link
   that "succeeds" without the exchange).

**Green**, focused run — **48 executed, 0 failures**:

| class | executed |
|---|---|
| `BankConnectionServiceTests` | 7 |
| `LinkAccountsHandoffTests` | 8 |
| `LinkAccountsLiveBridgeTests` | 9 |
| `LinkFailureMapperTests` | 6 |
| `MoneyPathDigestPinTests` | 1 |
| `RedesignLinkFlowModelTests` | 14 |
| `SignInErrorCopyTests` | 3 |

**Full suite, once, on this branch: 2537 executed, 4 skipped (pre-existing), 0 failures.**
`** TEST SUCCEEDED **`, exit 0.

**Release-configuration build** (`-configuration Release build`), the configuration in which
the defect exists: **`** BUILD SUCCEEDED **`, exit 0, zero `error:` lines.**

All runs used `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`, scheme `Tithe`,
simulator **iPhone 17 Pro `E8ABAB3C-B453-4E75-99E2-B8084043B39E`**, and
`-derivedDataPath ~/Library/Developer/Xcode/DerivedData/tithe-proposals`. The lane's own
simulator (`21BBED78-…`) and DerivedData (`tithe-redesign-p3`) were not touched, and
`scripts/ship-check.sh` was not run.

### The digest pin

**On this branch `MoneyPathDigestPinTests` PASSES, and nothing was re-pinned.** That is a fact
about this branch's base, not a clean bill of health — read the next paragraph.

This branch is cut from `proposal/paywall-live-bridge-v2`, which predates the lane's
`5c43d5b`, so it does **not** carry the tenth pin. Per the coordinator's instruction the pin
was **not** back-ported here, and no digest was re-pinned.

**This patch does not edit `Tithe/Services/BankConnectionService.swift`** — verified:
`git diff --name-only` over the patch lists only `SettingsView.swift` and the two test files.
The digest still moves on conversion, but because of **link v3**, not this patch:

| tree | `shasum -a 256 Tithe/Services/BankConnectionService.swift` |
|---|---|
| lane `abda1d4` / the lane's pinned value (`MoneyPathDigestPinTests.swift:33`) | `4480845d96e6f4adbf721087900aaa8c8d444272ec9d46a5ebe2e3079a591e48` |
| `proposal/link-accounts-live-bridge-v3` | `bda34be7980cedf70510f7d8699f64d7650fb67b324c8c945cbfa8e551c100eb` |
| `proposal/paywall-live-bridge-v2` | `bda34be7980cedf70510f7d8699f64d7650fb67b324c8c945cbfa8e551c100eb` |
| `proposal/settings-relink-witness` (this patch applied) | `bda34be7980cedf70510f7d8699f64d7650fb67b324c8c945cbfa8e551c100eb` |

The value is identical across the last three: link v3 moves it (its two edits,
`exchangePublicToken` gaining a `Bool` return and the new `recordLinkedAccount`), and neither
paywall v2 nor this patch moves it again.

## Conversion order and floor arithmetic

**Third**, after link v3 and paywall v2. On the lane with a clean tree:

```bash
git apply .planning/proposals/2026-09-19-link-accounts-live-bridge-v3.patch
git apply .planning/proposals/2026-09-19-paywall-live-bridge-v2.patch
git apply .planning/proposals/2026-09-19-settings-relink-witness.patch
```

This patch is **not** compatible with the paywall standalone route, and must not be applied to
the bare lane head: it calls `LinkAccountsHandoff`, which link v3 is what puts in the shipped
path, and its sweep assertion presumes link v3's onboarding conversion. Applied without link
v3 the build fails.

**Floor arithmetic** (`MIN_IOS_TESTS`, `scripts/ship-check.sh:84`):

| | tests |
|---|---|
| lane baseline | 2506 |
| link v3: 26 added, 1 removed | **+25** → 2531 |
| paywall v2: 5 added | **+5** → 2536 |
| **this patch: 1 added, 0 removed** | **+1** → **2537** |
| observed, full suite on this branch | **2537** ✓ |

Bump the floor to 2537 in the same commit that lands the tests, as the house standard requires.

**The digest re-pin, on the lane, is real and is the founder's step.** After all three patches
apply on a lane that carries `5c43d5b`, `MoneyPathDigestPinTests` **fails by design** on
`Tithe/Services/BankConnectionService.swift` — that is the tripwire doing its job, firing on
link v3's edit. The conversion commit re-pins it with `shasum -a 256` and says why in the
message, per `MoneyPathDigestPinTests.swift:19-20` ("Updated only in a commit whose message says why"). The value it should land on, computed from
this branch, is `bda34be7980cedf70510f7d8699f64d7650fb67b324c8c945cbfa8e551c100eb` — **recompute
it on the lane after applying, do not copy it in on trust.** No other pinned digest moves; the
other nine files are untouched by all three patches.

Then re-run the focused classes and the full suite on the lane's own simulator and
DerivedData, and re-run `scripts/ship-check.sh` (this proposal deliberately did not).

## What the Release hardware walk must show in Settings

On a **Release build on real hardware** (`mode == .live`; the defect does not exist in Debug,
where `mode == .mock`), after conversion. None of this has been done here: no sandbox account
was linked and no Plaid call was made.

1. **Reach Settings with a linked checking account.** The Future/savings path is gated dark by
   `config/launch.savingsEnabled` (`LaunchConfigService`, fail-closed); that flip is a separate
   founder action.
2. **Settings → Checking account → Change.** Run Plaid Link against a **sandbox** institution
   and pick a different checking account.
   - **Success looks like:** the row settles on the **new** institution and mask, the spinner
     clears, and **no error line appears** under the row. Before this change the row snapped
     **back to the old account** every time and showed the "couldn't set up transfers from that
     account" line. The old account reappearing is the defect; if it reappears, the patch did
     not take.
3. **Settings → destination account → Change.** Same walk on the savings account.
   - **Success looks like:** the destination row settles on the new account, no error line.
4. **The failure path is still a real path.** Force the exchange to fail (revoke the sandbox
   item, or take the device offline after Plaid returns). The row **must** revert to the
   previous account and show *"The connection couldn't be completed. Try again, or choose a
   different bank."* — the same line the onboarding screen shows for the same failure. A revert
   with **no** line, or a row left on an account the backend holds no token for, is a defect.
5. **The two surfaces must now agree.** Link the same account through onboarding and through
   Settings and confirm both accept it. That agreement is the whole point of the patch, and it
   is the one thing a unit test cannot show.
6. **Read the log.** `createDwollaFundingSource`'s refusal line
   (`BankConnectionService.swift:433`) must **not** appear during either walk. If it does, a
   call site survived.

## The alternative, and why it is a historical note

The founder has chosen *"fix Settings"*. The alternative considered and not taken, stated
neutrally and recorded for the trail: hide the two re-link controls at launch instead — the
`accountRow`'s "Change" action for both purposes (`SettingsView.swift:801-833`, reached from
`:653-657` for the source row and `:674-678` for the destination row) — so no member can reach
a path that cannot succeed, leaving the two surfaces unable to disagree because only one of
them exists. A member who then needed to change bank accounts would have to use the full revoke
control already on the screen (`:694-710`, `revokeBankAuthorization` at `:774`) and re-link
from scratch, which clears both accounts and the commitment record together; there would be no
way to change one account while keeping the other.

## Open risks carried, not introduced

1. **Local bookkeeping is written before the exchange is known to succeed.**
   `recordLinkedAccount` (`BankConnectionService.swift:147-152`) saves and publishes before
   `linkSource` awaits the exchange, so on `.failed` the local store holds an account the
   backend has no token for — while `onboardingState.linkedAccount` has been reverted. The two
   disagree until the next successful link. This is carried from link v3 (its open risk #3) and
   from the shipped `handleSuccess` before it; this patch inherits the shape rather than
   diverging from onboarding, which was the instruction. **Worth the founder's eye:** it is now
   inherited on two surfaces instead of one.
2. **CopyBank §15 is not in the copy register.** Raised above; not closed here.
3. **No visual verification was run.** This is a wiring change on an existing screen with no
   layout change and no reference PNG in scope; no screenshot diff was produced.

---

*Produced in an isolated worktree. The lane was never written to; `/Users/irelandmcgill/Tithe`
was not edited, built or committed in. Branches are local and unpushed.*
