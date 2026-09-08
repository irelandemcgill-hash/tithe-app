# Proposal: Day-10 fitness-debt engine — money-path hunks (SessionService half)

**Status:** proposal only — NOT applied to any branch. Staged for founder review/conversion.
**Source:** `git show 9e47053` (`feat(home): Day-10 fitness-debt engine + HomeStanding.alert`, Tabs & Surfaces lane, 2026-08-31), split under Task 6 (C3a) of the redesign integration. The non-money-path eight files from that commit were ported to `port/day10-engine`; these three were held back per the money-path hard gate (`CLAUDE.md` §Engineering Method: "Dwolla / Plaid / StoreKit / settlement / consequence-execution logic is NEVER changed autonomously").
**Patch file:** `.planning/proposals/2026-09-day10-session-service.patch` (generated via `git show 9e47053 -- Tithe/Services/SessionService.swift Tithe/Views/FitnessExitDecisionView.swift TitheTests/SessionServiceTests.swift`, 184 lines).

## Files and line counts (per the brief; matches the patch)

| File | Lines changed |
|---|---|
| `Tithe/Services/SessionService.swift` | 45 (patch lines 60-117) |
| `Tithe/Views/FitnessExitDecisionView.swift` | 11 (patch lines 120-139) |
| `TitheTests/SessionServiceTests.swift` | 32 (patch lines 142-181) |

## What the `SessionService` hunk does (verified-in-code from the patch)

`SessionService.expireStaleFitnessDebtIfNeeded()` (patch lines 107-117, method body at patch line 113) fires on every foreground `reconcile()` sweep once onboarding is complete (per the hunk's own doc comment, patch lines 96-106). Its detection guard is unchanged by this hunk: it reads `FitnessDebtManager.loadStoredDebt()` — the unfiltered accessor for the `FitnessDebt` struct persisted as a JSON blob under `AppGroup.Keys.activeFitnessDebt` ("tithe.fitness.activeDebt", defined `Tithe/AppGroup.swift:311`) — and checks `Date() >= debt.endDate` (patch line 113, unchanged from mainline). What the hunk changes is the consequence of that guard firing: mainline (pre-hunk, still the current shipped behavior on `port/day10-engine` after this proposal is held back) calls `AppGroup.defaults.removeObject(forKey: AppGroup.Keys.activeFitnessDebt)` (patch line 115, a `-` line — removed by this hunk) to delete the debt record outright once its 2-day carry-forward window closes; the hunk replaces that deletion with a no-op log statement (patch line 116: `TitheLog.session.info("fitness debt past its 2-day earn-back window; now carried indefinitely pending settlement")`), so a debt now survives indefinitely past Day 2 instead of being auto-cleared. The companion hunk in `Tithe/Views/FitnessExitDecisionView.swift` adds `FitnessDebtManager.clearDebt(defaults:)` (patch lines 135-137) as the only remaining way to remove a debt record — `defaults.removeObject(forKey: AppGroup.Keys.activeFitnessDebt)`, moved out of the automatic sweep and into an explicit-settlement call site — but per the commit message (patch lines 39-41) that call site (the Debt Settle deck's "Give instead", Task 4; Community's settlement surface, Task 2) is **not wired to any caller in this hunk**; those are future tasks' seams. `TitheTests/SessionServiceTests.swift` adds one pinning test, `testExpireStaleFitnessDebtIfNeeded_pastEndDate_debtSurvives()` (patch lines 165-180), asserting the debt is `NotNil` after the method runs past its window — the inverse of the old "must be deleted" assertion.

## Why this is money-path (consequence execution)

`FitnessDebt` (`Tithe/Models/FitnessDebt.swift:5`) is the record of what a member owes after breaking a wellbeing session early — "the gap between the goal and what they had done IS the consequence" (`FitnessDebt.swift:8`), explicitly analogized in the model's own doc comment to a money member's Dwolla redirection, and the model's NOTE (`FitnessDebt.swift:26-28`) states `ConsequenceRecord`s are minted from this debt's value elsewhere in `SessionService`. This hunk does not move money and does not touch `ConsequenceRecord`, Dwolla, Plaid, or StoreKit directly — but it changes **when and how a consequence obligation is discharged**: from "auto-cleared by a background sweep after a fixed window" to "held open indefinitely until an explicit settlement action clears it." That is a change to settlement/consequence-execution lifecycle logic, squarely inside the money-path hard gate's "consequence-execution logic" clause, even though the affected obligation type (Fitness) is denominated in steps/minutes rather than dollars. Changing when a debt disappears without founder sign-off risks silently changing what a member is understood to owe and for how long — exactly the kind of autonomous change the gate exists to prevent.

## What ships without this hunk

`FitnessStandingKind.alert` (added by the ported, non-money-path half of this commit, `Tithe/Screens/Home/HomeStateResolver.swift`) and its Home rendering (`HomeComponents.swift`, `HomeView.swift`) render correctly on `port/day10-engine` without this hunk. `HomeView.fitnessStanding(for:now:)` derives the `.alert` case purely from `FitnessDebt.isPastAlertThreshold(now:)` (Day 10, `FitnessDebt.alertThresholdDays`) — a read of the stored debt's dates, not of whether `expireStaleFitnessDebtIfNeeded()` has run or what it does. In other words: **the resolver reads the standing; this hunk changes what the engine writes (or, here, stops writing).** The only behavioral gap left by holding this hunk back is that the pre-existing (build-24/audit-P1) auto-delete-on-Day-2 behavior remains in place on `port/day10-engine` — a debt still gets silently removed from `AppGroup.defaults` two days after `endDate`, before Day 10, which would make the `.alert` state effectively unreachable in practice (the debt is gone before Day 10 arrives) until this hunk (or an equivalent founder-approved fix) is applied. This is a known, accepted limitation of the split, not a defect in the ported half — `.alert` is fully wired and will render as soon as the engine hunk is approved.

## Exact apply command

```bash
git apply .planning/proposals/2026-09-day10-session-service.patch
```

Run from the repo root on the branch that has already received the eight non-money-path files from `9e47053` (i.e., `port/day10-engine` or its descendant). The patch is a `git show` output (includes the original commit message as a header) and applies cleanly with `git apply` because none of its three target files diverge from the commit's parent tree on that branch — they were deliberately left untouched by the cherry-pick-and-restore split (Task 6, Step 1).
