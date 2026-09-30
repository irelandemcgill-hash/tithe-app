# Step 3: findings for the founder

Raised by the exits branch (`staged/step3-exits`) during step 3; each is a known behaviour to sign
off or rule on before build 31. Not the designer's `Findings.md`.

## 1. Force-quitting during earn back can drop it (until M4 lands) — 2026-09-30

Earn back (the member chose "Move now" on E6 and the apps are shielded until the goal is met or the
original end passes) is held only in memory: `SessionService` sets no marker and
`FitnessConsequenceService`'s poller is not restored after a kill (money-path spec, finding F1).
After a force-quit, `reconcile()` either restores the hour as if it were still running (before the
original end) or records it as completed (after it), and no debt is minted. The new E7 screen is
now where this happens: a member looking at "4,800 steps to go" who force-quits the app can come
back to a running hour, or to nothing carried. **M4** (restore earn back after a kill) fixes it and
is waiting on your answer to one question in the spec: a goal met after a kill, when the end time
has also passed, counts as met? (Recommendation: yes.)

## 2. B4's link flow can change the destination type mid-obligation — 2026-09-30

"Link the account" on the not-linked B4 sheet opens the onboarding link flow as it stands. When no
source account is linked, that flow starts at the destination chooser, as onboarding does, so a
member can pick a different destination type while a Future obligation is open (today the live
route offers savings only, `LinkAccountsPolicy.destinations`, which limits the practical effect).
The open obligation keeps the record it was minted with; only the member's setting changes.
Options: accept (as built), or start B4's link flow past the chooser at the record's own
destination.
