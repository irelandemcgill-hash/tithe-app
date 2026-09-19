> **SUPERSEDED BY THE 2026-09-19 REBASE.** This document and its patch
> (`2026-09-12-paywall-live-bridge.patch`) no longer apply to the lane head: the patch
> fails `git apply --check` at `abda1d4` in `Tithe.xcodeproj/project.pbxproj`. The rebased
> proposal is `.planning/proposals/2026-09-19-live-bridges-rebased.md`, with
> `2026-09-19-paywall-live-bridge-v2.patch` (on top of the link v3 patch, the documented
> order) and `2026-09-19-paywall-live-bridge-v2-standalone.patch` (lane head alone). The
> text below is kept unchanged as history: the rebase changed nothing but conflict context.

# Proposal: live paywall bridge for the redesign paywall (Part 2 plan 3, Task 2)

**Status: NOT APPLIED.** Staged as a proposal only, per the money-path hard gate
(`CLAUDE.md` Engineering Method: "Dwolla / Plaid / StoreKit / settlement /
consequence-execution logic is NEVER changed autonomously; findings are staged as
proposals; the founder converts them with an explicit approval") and ruling B2's reading of
it (plan 2): reproducing a shipped private money-path handler in a second place is a
money-path edit, even when the service it calls is untouched.

**Branch head:** `27f9b87` on `proposal/paywall-live-bridge` (a throwaway branch cut from the
lane at `f9e823f`, Task 1's commit; Step 0 merged the lane's Tasks 3 and 4 and the floor bump,
`b832e68`/`f12bc6f`, so the patch applies to the lane head). Worktree
`.claude/worktrees/paywall-proposal` (git-ignored).

**Patch file:** `.planning/proposals/2026-09-12-paywall-live-bridge.patch`
(`git diff redesign-2026-09...proposal/paywall-live-bridge -- Tithe Tithe.xcodeproj TitheTests`),
unapplied on the lane. `git apply --check` from the lane head passes clean (recorded in
`part2-plan3-report.md`).

**Review:** the proposal's focused suite on its own simulator (`tithe-p3-proposal-sim`):
`PaywallLiveBridgeTests` (5), `RedesignPaywallFlowModelTests` (15), `PaywallSeededBridgeTests`
(4), `ConvergencePinTests`, `RedesignOnboardingContainerPinTests` (with `paywall` in
`wiredCases`, guard 5), `ReleaseFixtureBoundaryPinTests`, `RedesignDesignLinterTests`,
`RedesignStartingScheduleFlowModelTests`, `RedesignCelebrationMappingTests`; result in
`part2-plan3-report.md`. No StoreKit network call is exercised by any test; the three
mappings are pure and pinned.

## What moves and what changes

**Nothing moves.** `SubscriptionService.swift` and `Screen13_Paywall.swift` are byte-identical
to the lane. The shipped screen keeps its own handlers and stays compiled (C7 deletes it).

**What is added** (`Tithe/Screens/Redesign/Integration/PaywallLiveBridge.swift`): the live
`PaywallBridge` conformer, the shipped handlers reproduced over the service's existing public
surface, line for line:

| bridge call | shipped source | behaviour reproduced |
|---|---|---|
| `prepare(forwardArrival:)` | `Screen13_Paywall.swift:79-119` | `#if DEBUG` forward-arrival bypass (`:81-86`, returns `.entitled`); `setup()` when `products` is empty else `refreshSubscriptionStatus()` (`:87-97`); `.entitled` iff `isSubscribed && forwardArrival` (`:98-113`); else `.ready(productsAvailable: !productsUnavailable && !products.isEmpty)` (`:180-181`, `:227-231`) |
| `purchase(_ plan:)` | `:336-362` | product by `plan.productID`; no product = silent stay (`:337`); `.subscribed`/`.pending`/`.cancelled` mapped case for case; the pending message verbatim (`:346`); a thrown error = `.failed(purchaseError ?? error.localizedDescription)` (`:357`) |
| `restore()` | `:238-256` | `restore()`, then `.entitled` iff `isSubscribed`, `.failed(purchaseError)` when set, else `.notEntitled` |

**What changes** (`RedesignOnboardingContainerView.swift`): the `.paywall` case renders
`RedesignPaywallFlow` over `PaywallLiveBridge(service: subscriptionService)` on every launch
(`livePaywall`, annual preselected: the shipped default and the node's acceptance line); the
DEBUG `-titheSeedPaywall` branch stays for captures; the container reads `subscriptionService`
from Gate 1's existing modifier chain. `ScreenFixtures.paywallPendingMessage` points at
`PaywallLiveBridge.Copy.pendingApproval` so the shipped string has one source.
`RedesignOnboardingContainerPinTests.wiredCases` gains `paywall`; the sweep guard reads 5.

**What the flow already does on the lane, untouched here:** the forward-only rules, the
once-only advance, the in-flight guard, the stale-after-Back guard, the alert
(`RedesignPaywallFlowModel`, Task 1), and the read of `subscriptionService.isSubscribed` for the
shipped `onChange` (`RedesignPaywallFlow`).

## Founder items that ride with this conversion

- FD-29 (no restore control on the node): the bridge's `restore()` is wired; the control is a
  designer draw.
- FD-30 (no store-unreachable state on the node): the pill disables; the message and retry are
  a designer draw.
- The DEBUG bypass: with this converted, a Debug build clears the paywall on every forward
  arrival exactly as the shipped screen does today; the seeded capture route is unaffected.

## To convert

From the lane head: `git apply .planning/proposals/2026-09-12-paywall-live-bridge.patch`, then
the full suite, floor bump (+5, `PaywallLiveBridgeTests`), `chore(gate):` commit, ship check.
One commit; the container flip is inside the patch.
