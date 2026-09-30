# Step 3: findings for the founder

Raised by the exits branch (`staged/step3-exits`) during step 3; each is a known behaviour to sign
off or rule on before build 31. Not the designer's `Findings.md`.

## 1. Earn back is lost when iOS ends the app in the background (until M4 lands) — 2026-09-30

*Rewritten 2026-09-30 with the whole-branch review's facts. The first version said "force-quit"
and implied only a repeat break was exposed. Both were too narrow.*

Earn back means the member chose "Move now" on E6, and the apps stay shielded until the goal is met
or the original end passes. That state is held only in memory. `SessionService` sets no marker, and
`FitnessConsequenceService`'s poller is not restored after the process ends (money-path spec,
finding F1).

- **It is not only a force-quit.** iOS ending a backgrounded app to reclaim memory is routine, and
  it has the same effect. A member who puts the phone down during earn back and walks is exactly
  the member whose app is likely to be ended.
- **First breaks are exposed too.** M1 offers "Move now" on every fitness break now, not only on a
  repeat one (`RedesignExitChain.swift:143`, `:149`). Any break can put a member into earn back.
- **Before the original end:** on relaunch, `reconcile()` (`SessionService.swift:660`) restores
  the hour as a running S5, not E7. If the member ends early again, the exit counts the break a
  second time.
- **After the original end:** the hour is recorded as completed. S6 reads "Finished on its own.
  Nothing moves." (P-154, `SessionExitScreens.swift:210`), and no debt is minted. The member who
  was 4,800 steps short carries nothing.
- **Shields do not stay up forever.** The DeviceActivity schedule's end (the extension's
  `intervalDidEnd` backstop) still brings the shields down. The failure is losing the commitment,
  not a stuck phone.

**M4** (restore earn back after the app is ended) fixes this, and **must land before build 31**.
It is waiting on your answer to one question in the spec: when the app was ended and the end time
has also passed, does a goal met in the meantime count as met? (Recommendation: yes.)

Verification: the P-154 string, the every-break routing and `reconcile()`'s location were checked
in this worktree's code. The two restore outcomes (a running S5 before the end, no debt after it)
and the backstop are the review's findings as reported to me; I did not reproduce them on the
simulator.

## 2. B4's link flow can change the destination type mid-obligation — 2026-09-30

"Link the account" on the not-linked B4 sheet opens the onboarding link flow as it stands. When no
source account is linked, that flow starts at the destination chooser, as onboarding does, so a
member can pick a different destination type while a Future obligation is open (today the live
route offers savings only, `LinkAccountsPolicy.destinations`, which limits the practical effect).
The open obligation keeps the record it was minted with; only the member's setting changes.
Options: accept (as built), or start B4's link flow past the chooser at the record's own
destination.

## 3. B7 shows two rows for one earn-back break — 2026-09-30

A fitness break that goes to earn back can draw two rows on B7 (the ledger) for one event. The
cause is `ConsequenceService.trigger(.wellbeing)`: it sets `consequencePhase = .executing`, runs
`onTriggerFitness`, and then appends a `ConsequenceRecord` with `outcome: .pending`
(`ConsequenceService.swift:158-174`, the append at `:173`). According to the review, nothing ever
resolves that `.pending` record. The earn-back or carry-forward outcome is recorded separately, so
the ledger lists both.

`ConsequenceService` is a gated money-path file (digest-pinned in `MoneyPathDigestPinTests`), so
this is **a payments proposal, not a fix made here.** The options are to resolve the pending record
when earn back ends (met, or carried), or to stop appending it for the earn-back route. Either one
changes consequence-record logic and needs your approval.

Verification: the `.pending` append was read in code (`ConsequenceService.swift:161-173`). The
claims that nothing resolves it, and that B7 draws two rows, are the review's. I did not trace
every writer or capture B7 with such a record.
