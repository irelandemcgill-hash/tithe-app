# Proposal: "Give instead" routing for a carried Fitness debt (Part 2 plan 6, Task 3)

**Status: NOT APPLIED.** Staged as a proposal only, per the money-path hard gate
(`CLAUDE.md` Engineering Method: "Dwolla / Plaid / StoreKit / settlement /
consequence-execution logic is NEVER changed autonomously; findings are staged as
proposals; the founder converts them with an explicit approval") and the plan's own
Global Constraint 1: `FitnessDebtManager` is read and called through its existing entry
points only; not one line of it changes on the lane. Choosing to OPEN a donation flow and
CLOSE a Fitness debt from `RedesignDebtSettleFlow`'s `.giveInstead` arm is consequence
execution — it moves the member from "a debt is carried" to "a debt is settled" — even
though every symbol it calls is already shipped and unchanged.

**Branch head:** not cut as a patch branch (unlike the paywall and link-accounts
proposals). FD-6's VALUE half is already ruled (`.planning/FOUNDER-OPEN-DECISIONS.md`
FD-6: "the VALUE is design-answered — the member's set Tithe amount"); what remains is
the ROUTING half, and the routing is exactly one closure. No patch file is produced —
the diff below is small enough, and localized enough to one already-identified line,
that a written description carries it faithfully; a `git apply`-able patch would not add
information a reviewer could not get from reading this file plus the two shipped call
sites it names. If the founder wants a patch anyway before conversion, say so and one
will be cut from `redesign-2026-09` at this plan's HEAD.

**Review:** none run — no code exists to review. The two shipped entry points cited
below (`SettlementService`'s `onOpenDonationFlow` property, `FitnessDebtManager
.closeDebt(outcome:)`) are exercised today by other callers and are covered by their own
existing suites (`SettlementServiceTests`, `FitnessDebtManagerTests`/
`FitnessExitDecisionViewTests` — grep for the exact suite names before relying on this
line; not re-verified for this proposal). No new test exists for the ROUTING because no
routing code exists.

## What "Give instead" would do

Today, `RedesignDebtSettleFlow.body` (`Tithe/Screens/Redesign/Integration/
RedesignDebtSettleFlow.swift:23-29`) constructs:

```swift
ObDebtSettleScreen(
    carryValue: values.carry,
    giveValue: values.give,
    eyebrow: RedesignObligationMapping.carriedEyebrow(days: HomeView.daysCarried(debt, now: Date())),
    continueAction: { _ in dismiss() },
    backAction: { dismiss() }
)
```

`continueAction: (ObDebtSettleScreen.Choice) -> Void` already receives which of the two
deck cards the member landed on (Task 1's `Choice.carryForward` / `.giveInstead`,
mirroring the deck's index the same way `FitnessExitScreen.Choice` does); the flow
throws the value away (`{ _ in dismiss() }`) precisely because FD-6's routing half is
unruled. The apply site, once converted, is that one closure — nothing else in the file,
in `ObligationScreens.swift`, or in `ObDebtSettleScreen` itself needs to change; `Choice`
already exists and is already pinned (`RedesignObligationMappingTests
.test_theChoiceMirrorsTheDeckOrder`).

### The exact shipped calls it would make

1. **Open the donation flow.** `SettlementService` already carries a donation-flow
   opener as a constructor-injected closure: `private let onOpenDonationFlow: ((Double)
   async -> Bool)?` (`Tithe/Services/SettlementService.swift:74`), used inside the
   service's own donation-consequence path at `:346-349`:

   ```swift
   let opened: Bool
   if let onOpenDonationFlow {
       opened = await onOpenDonationFlow(record.amountOrGoal)
   } else if let donationService, let charity = donationService.selectedCharity {
       await donationService.startDonation(charity: charity, amount: record.amountOrGoal)
       opened = true
   } else {
       // …
   }
   ```

   The give routing would call the SAME thing this closure calls in production — the
   live conformer is `donationService.startDonation(charity:amount:)`, which in
   production flips `donationState` to `.donating` and drives the `SafariView` cover
   already wired in `TitheApp.swift` (this call does not itself open a browser; the
   cover presentation is the actual UI). The amount is **not** the debt's remaining
   deficit (that is a Fitness quantity — steps, calories, minutes — with no dollar
   figure); it is the member's set Tithe, exactly as FD-6's VALUE ruling and Task 1's
   `RedesignObligationMapping.debtValues(debt:titheAmount:)` already compute
   (`giveValue`, sourced from `OnboardingStore().loadTitheAmount() ?? TitheAmountPolicy
   .floor`, the same fallback `RedesignDebtSettleFlow` already reads at line 21).
   Converted, the `.giveInstead` arm would call `donationService.startDonation(charity:
   amount:)` for the member's currently-selected charity (`donationService
   .selectedCharity`) with that same Tithe-amount figure — not a new call, the identical
   one `SettlementService` itself falls back to when no `onOpenDonationFlow` closure is
   injected (`:349`), i.e. the live, non-test path.

2. **On the app's return, close the debt — only if the donation completed.** Settling a
   carried Fitness debt has exactly one shipped mutator, `FitnessDebtManager
   .closeDebt(outcome: .settled)` (`Tithe/Views/FitnessExitDecisionView.swift:725-740`):

   ```swift
   static func closeDebt(outcome: FitnessDebtOutcome, defaults: UserDefaults = AppGroup.defaults) {
       guard let debt = loadStoredDebt(defaults: defaults) else { return }
       var history = loadHistory(defaults: defaults)
       history.append(FitnessDebtHistoryEntry(debt: debt, outcome: outcome, closedAt: Date()))
       guard let data = try? JSONEncoder().encode(history) else { /* leaves debt active for the next sweep */ return }
       defaults.set(data, forKey: AppGroup.Keys.fitnessDebtHistory)
       defaults.removeObject(forKey: AppGroup.Keys.activeFitnessDebt)
   }
   ```

   (`FitnessDebtManager.clearDebt()`, `:742-744`, is a thin wrapper over the same call
   with `outcome: .settled` fixed — either name is the identical mutation; the comment
   at `:741` says it exists so "every existing Give instead / community-settlement
   caller needs no rename," i.e. this IS the caller it was named for.) `closeDebt` must
   fire only when the donation actually completed — the exact recovery `ConsequenceService
   .handleDonationComplete` already performs for a fresh (non-debt) donation consequence,
   which persists a settling-record id and an `awaitingDonation` timestamp in the App
   Group before opening the flow, and only finalizes on the completion callback the
   `SafariView` cover reports back through `TitheApp.swift`, never on the mere act of
   opening the browser. Converting this arm means giving the carried-debt give a
   companion `awaitingDonation`-shaped recovery: a marker (e.g. an
   `AppGroup.Keys.awaitingDebtGiveSettlement` boolean or debt id, mirroring the
   consequence path's own key) written before `startDonation` is called and read back
   when the donation flow's completion (or cancellation) callback returns, so that
   `closeDebt(outcome: .settled)` fires on completion and nothing fires (the debt stays
   open, unchanged) on cancellation or on a kill-and-relaunch mid-flow. Getting this
   recovery shape right — not merely calling `closeDebt` — is the actual engineering
   content of the conversion; it is not sketched further here because it is a money-path
   design decision (where the marker lives, what a relaunch mid-donation should show)
   that belongs in the converted patch's own plan, not asserted casually in a proposal.

### The ledger record that follows

`closeDebt` does not itself write a `ConsequenceRecord` / `ObligationPolicy` row — the
Fitness debt lifecycle's history lives in `AppGroup.Keys.fitnessDebtHistory`
(`FitnessDebtHistoryEntry`), a separate store from `ConsequenceStore`'s money-obligation
records that `RedesignObligationMapping.ledgerRows` reads. Under Task 1's mapping, a
Fitness ledger row's status word is computed from `settledAt`/`outcome` directly
(`ledgerStatus`: `settledAt != nil` → "Settled", `outcome == .completed` → "Completed",
else "Carried" — P-7). Whether `FitnessDebtHistoryEntry`'s new `.settled` entry ever
surfaces as its own `ledger` row (today's ledger fixture only has `ConsequenceRecord`
rows; there is no existing bridge from `fitnessDebtHistory` into `LedgerView`/
`RedesignLedgerFlow`) is itself unanswered by the shipped app — grep confirms
`LedgerView.swift` and `RedesignObligationMapping.swift` reference `ConsequenceRecord`
only, never `FitnessDebtHistoryEntry`. If the founder wants a closed debt to appear as a
ledger row, that is a second, separate gap (a mapping from `FitnessDebtHistoryEntry` into
`RedesignLedgerRow`) beyond this proposal's routing question, and is flagged here rather
than assumed away.

### The Home state that follows

Home's carried-debt alert card (`RedesignHomeScreen.standingCard`, the same card whose
literal-vs-real-day-count bug this plan's Task 2 fixed) is driven by `FitnessDebtManager
.loadStoredDebt()` returning non-nil (via `HomeView`'s existing `storedDebt` read,
threaded into `RedesignHomeMapping.Sources.carriedWindowLabel`). Once `closeDebt` removes
`AppGroup.Keys.activeFitnessDebt`, the next `refresh()` (the same re-resolve every other
`SettleResult` already triggers via `applyObligationResult`, ruling O5) finds
`loadStoredDebt() == nil` and the standing card disappears — Home gets shorter with less
to show, matching Do NOT #8, with no new code needed on the Home side beyond a refresh
call after `RedesignDebtSettleFlow` pops (the same `dismiss()` → pop → re-resolve shape
every other Obligation push in this plan already uses).

## The apply site

`RedesignDebtSettleFlow.body`'s `continueAction` closure — today:

```swift
continueAction: { _ in dismiss() },
```

would become (sketch, not applied):

```swift
continueAction: { choice in
    switch choice {
    case .carryForward:
        dismiss()   // unchanged: O2 in the plan text — "Stays open. No deadline changes."
    case .giveInstead:
        // mark awaitingDebtGiveSettlement, then:
        Task { @MainActor in
            let opened = await donationService.startDonation(charity: charity, amount: values.giveAmount)
            // completion recovery per the sketch above, NOT sketched further here
        }
    }
},
```

This one-line (well, one-closure) apply site is the entirety of what a founder approval
converts. Nothing else in `RedesignDebtSettleFlow.swift`, `ObligationScreens.swift`, or
`RedesignObligationMapping.swift` changes.

## What is NOT proposed here

- No change to `SettlementService`, `ConsequenceService`, `ConsequenceStore`,
  `ObligationPolicy`, `ObligationSurface`, `DonationService`, or `FitnessDebtManager`
  themselves — every call named above is an existing public entry point, called by name,
  unchanged.
- No ledger-row bridge for `FitnessDebtHistoryEntry` (flagged above as a possibly-needed
  follow-on, not designed here).
- No UI for the `awaitingDonation`-shaped recovery state (a kill mid-donation, a
  cancelled donation) — the shape exists on the fresh-consequence path and needs the
  same design attention here, not a shortcut.

## To convert

1. Rule the routing (this proposal's only open question — the VALUE is already FD-6-ruled).
2. Design the completion-recovery marker (a debt-give analog of `awaitingDonation`) —
   this is money-adjacent state, not a redraw, and belongs in the converting session's own
   plan.
3. Implement the `.giveInstead` arm in `RedesignDebtSettleFlow.body` per the sketch
   above, with its own pin (an equivalent of `RedesignObligationFlowPinTests
   .test_theDebtSettleFlowWritesNothingOnEitherChoice` updated to assert `.carryForward`
   still writes nothing while `.giveInstead` reaches exactly `donationService
   .startDonation` and, on completion, exactly `FitnessDebtManager.closeDebt(outcome:
   .settled)` — no other mutator).
4. Full suite, floor bump, ship check, one `chore(gate):`-shaped or `feat(redesign):`
   commit converting the proposal, same pattern as the paywall/link-accounts bridges.
