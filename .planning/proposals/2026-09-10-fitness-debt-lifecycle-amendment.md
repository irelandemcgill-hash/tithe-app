# Proposal amendment: fitness debt lifecycle 2 / 7 / 14 (founder ruling 2026-09-10)

**Status:** proposal only, NOT applied to any ship branch. Amends `2026-09-day10-session-service.md`
(M2 on the Founder Desk). Founder confirmed Reading A (§5) on 2026-09-10 and asked for the
patch. It was cut on the throwaway branch `proposal/fitness-debt-lifecycle` (head 27979b0,
pushed as a backup), reviewed (0 Critical, 2 Important, 8 Minor; one fix round; full suite
1397 / 0 failures on that branch), and staged as two patch files:

- `2026-09-10-fitness-debt-lifecycle-combined.patch`: mainline `ceb5f5b` to the branch head
  (M2's hunks plus this amendment). `git apply --check` passes against mainline. Convert with
  `git apply` from the repo root, then move the floor to the measured total.
- `2026-09-10-fitness-debt-lifecycle-amendment.patch`: the amendment alone, for a tree that
  already has M2 applied.

Reports (implementer, review, fix round, branch commit list) are in
`2026-09-10-fitness-debt-lifecycle-reports/`.

**R10 ruled and cut (founder, 2026-09-10: "yes to R10").** A carried debt closes as settled
when the member has delivered the remaining gap since the most recent break (HealthKit total
for the metric from `latestBreakDate` to now; compound debts need both metrics covered);
delivery any time before the day-14 ceiling settles it. Implemented on the proposal branch
(27979b0..0372900), reviewed (0 Critical, 3 Important, 8 Minor; one fix round; re-review clean;
full suite 1416 / 0 failures), staged as `2026-09-10-fitness-debt-r10-delivery.patch`, which
applies on top of the first conversion (the tree after the combined patch). The combined patch
file now also carries R10 for a fresh tree. Reports in the reports directory (`r10-*`).

**R11 ruled and cut (founder, 2026-09-10): the 48-hour window starts at the break instant.**
`FitnessDebt.earnBackWindow` (48 hours exact) runs from `latestBreakDate`, which both mint sites
now set to the break instant; `startDate` stays the midnight after the break day and still drives
the carried-days clock, the day-7 alert and the day-14 ceiling; `isActive` runs from the instant.
Implemented on the proposal branch (0372900..7ce89b4), re-reviewed clean, full suite 1420 / 0
failures. Folded into `2026-09-10-fitness-debt-r10-delivery.patch` (R10 plus R11, applies on top
of the first conversion) and into the combined patch. Follow-up for the Home plan, not a defect:
the carried card's delivered figure uses today's HealthKit day value, so on the break day it
includes movement from before the break; the R10 detector reads from the instant and is correct.

**Founder ruling (2026-09-10), the numbers as given:**

| Moment | Ruling |
|---|---|
| Break | Day 0. The consequence is established immediately. |
| Earn-back | 48 hours. |
| Carried | Day 3 onward. No escalation; an open commitment. |
| Alert and settlement | Day 7. Carry it forward or Give instead. |
| Ceiling | Day 14. |
| At the ceiling | Lapsed, not deleted. Kept in history, removed from active Home. |
| Second break | Keep the larger obligation; the original clock never resets. |
| Second-break earn-back | Another 48 hours for the new obligation only. |
| Never | Stack debts. Let an obligation linger past two weeks. |

Founder's framing, kept for the record: consequence, opportunity, choice, closure. "Lapsed"
means the commitment was not completed, not that the member is still being punished for it.

**Supersedes:** the Day-10 alert threshold (`FitnessDebt.alertThresholdDays = 10`, Tabs and
Surfaces Task 1) and the open-ended carry in the M2 proposal. Keeps: the 48-hour earn-back
(founder ruling 2026-07-31, `carryForwardDays = 2`), the gap-over-window arithmetic (spec
§4.1, 2026-08-07), and M2's move of deletion out of the foreground sweep.

---

## 1. Rules, stated so a test can pin each one

R1. A debt's `startDate` is set once, at the first break, and is never moved by a later break.
R2. Earn-back runs for 48 hours from the most recent break instant (`earnBackEndDate`, R11).
R3. Carried days count from `startDate`. Day 7 from `startDate` is the alert; the settle deck
    is reachable only from day 7.
R4. Day 14 from `startDate` is the ceiling. On the first foreground sweep at or after it, an
    unsettled debt becomes Lapsed: removed from the active key, appended to a history record,
    never silently deleted.
R5. A second break while a debt is open keeps the larger of the two obligations (compared by
    the daily figure, the existing rule) and keeps the original `startDate`.
R6. A second break reopens a 48-hour earn-back window for the new obligation only (see the
    open point in §5 for what "new obligation only" means in the record).
R7. Debts never add together.
R8. "Carry it forward" on the settle deck changes nothing: the debt stays open with the same
    `startDate`, and the day-14 ceiling still applies.
R9. "Give instead" and the community settlement surface call `FitnessDebtManager.clearDebt`,
    which records the settlement in history (settled, not lapsed) and clears the active key.
R10. A carried debt closes as settled when the HealthKit total for its metric from
    `latestBreakDate` to now covers `remainingDeficit` (and the secondary gap for a compound
    debt), any time before the ceiling; checked on every foreground reconcile after the sweep,
    only when Health reads are verified, and only if the stored debt is unchanged after the read.

## 2. Model changes: `Tithe/Models/FitnessDebt.swift`

- `alertThresholdDays`: 10 becomes **7**. Doc comment updated to cite this ruling.
- New `static let ceilingDays = 14`, single source of truth, with
  `isPastCeiling(now:)` mirroring `isPastAlertThreshold(now:)`.
- New stored field `latestBreakDate: Date` (decodes to `startDate` when absent, so persisted
  debts keep working). `earnBackEndDate` = `latestBreakDate` + `carryForwardDays`.
  `endDate` keeps its name and meaning for existing callers but is defined from
  `latestBreakDate`, so the polling loop's window follows the most recent break (R2, R6).
- `isActive` reads `earnBackEndDate`.
- New `enum FitnessDebtOutcome: String, Codable { case settled, lapsed }` and a small
  `FitnessDebtHistoryEntry { debt, outcome, closedAt }` persisted as an array under a new
  `AppGroup.Keys.fitnessDebtHistory` key ("tithe.fitness.debtHistory").

## 3. Engine changes: `Tithe/Services/SessionService.swift` (money path, founder converts)

`expireStaleFitnessDebtIfNeeded()` (the M2 hunk's no-op) becomes the ceiling sweep:

```swift
func expireStaleFitnessDebtIfNeeded() {
    guard let debt = FitnessDebtManager.loadStoredDebt() else { return }
    guard debt.isPastCeiling() else {
        if Date() >= debt.earnBackEndDate {
            TitheLog.session.info("fitness debt carried past its 48-hour earn-back; open until day 14")
        }
        return
    }
    TitheLog.session.info("fitness debt reached the 14-day ceiling; closing as lapsed")
    FitnessDebtManager.closeDebt(outcome: .lapsed)
}
```

Called from `reconcile()` exactly as today (foreground sweeps, after onboarding). No other
`SessionService` change. The `ConsequenceRecord` minting path is untouched.

## 4. Manager changes: `Tithe/Views/FitnessExitDecisionView.swift` (`FitnessDebtManager`)

- `saveDebt(_:)`: the merge rule no longer depends on `Date() < existing.endDate`. Whenever a
  stored debt exists, keep the larger daily figure (existing comparison), keep
  `existing.startDate` in every case (R5), and set `latestBreakDate` to now (R6). The
  "extend the window" branch collapses into this single rule.
- `clearDebt(defaults:)` (from M2) becomes `closeDebt(outcome:defaults:)`: appends the
  history entry, then removes the active key. `clearDebt` stays as a thin wrapper calling
  `closeDebt(outcome: .settled)` so M2's intended callers need no rename.
- New `loadHistory(defaults:)` for the Ledger and any "history" surface.

## 5. One open interpretation point (founder to confirm before the patch is cut)

"Another 48 hours for the new obligation only." Two readings, and the record differs:

- **Reading A (default in this amendment).** The stored commitment is the larger figure
  (R5). The reopened 48-hour window applies to that commitment. If the member earns it back,
  the debt closes as settled; if not, it carries on the original clock. Simple, one figure
  on Home, and the member is never asked for more than the larger of the two gaps.
- **Reading B.** The new break's own gap gets the 48-hour window regardless of which figure
  is larger. Earning it back clears only the new event; the older, larger commitment keeps
  carrying. Requires a second stored figure and a second progress target, and Home must
  explain two numbers during the window.

Reading A is proposed because it keeps one figure on Home and matches "keep the larger
obligation" literally. Say B if the intent is that a second lapse must always be repairable on
its own terms.

## 6. Design-side ripples (register entries, designer notes; not code)

- `05-home.md:47-48` and `:85` ("At ten days", "carried 10 days", node `obDayTen`): the
  alert now lands at seven days. Node name can stay `obDayTen` as an identifier or be renamed
  `obDaySeven` at the designer's discretion; the eyebrow and line read seven.
- `07-obligation.md:23-40` (`obDebtSettle` "10 days carried", eyebrow "Carried 10 days",
  "Give instead exists only at ten days carried"): seven.
- `07-obligation.md:11` (`obLapsed`): now reachable by the day-14 ceiling as well as by
  whatever produced it before; the designer should confirm the copy reads as closure.
- `CopyBank.Home.carriedDaysLabel(_:)` already generalises the count; `alertSettleCaption`
  unchanged. Prototype references for `obDayTen` and `obDebtSettle` regenerate after the
  prototype text changes (house rule: back up `reference/` first).
- Register row: FD-22 (below) in `FOUNDER-OPEN-DECISIONS.md`; spec-delta register gains the
  2 / 7 / 14 rule under the obligation section when that plan is written.

## 7. Tests (added with the patch)

- `FitnessDebtDayTenTests` renamed to `FitnessDebtThresholdTests`: alert at day 7 exactly,
  not day 6; ceiling at day 14 exactly, not day 13. Mutants: `alertThresholdDays = 10`,
  `ceilingDays = 30`.
- `SessionServiceTests`: past the earn-back window the debt survives (M2's test stands);
  at day 14 the active key is empty and history holds one lapsed entry; a settled debt is
  never re-lapsed. Mutant: restore deletion at `endDate`.
- `FitnessDebtManagerTests`: second break on day 6 keeps the larger figure and the original
  `startDate` (day 7 still arrives on schedule), and `earnBackEndDate` is 48 hours from the
  second break; a smaller second break changes only `latestBreakDate`. Mutant: reset
  `startDate` on merge.
- Home: `fitnessStanding` flips to `.alert` at day 7; the alert card disappears at day 14
  and the Ledger shows the lapsed entry.

## 8. Apply order

1. Apply M2's patch as staged (`2026-09-day10-session-service.patch`).
2. Apply this amendment's patch on top (cut after §5 is confirmed).
3. Obligation-section plan wires `obDebtSettle` and Community to `closeDebt(outcome: .settled)`.

## 9. Sources

Founder message 2026-09-10 (this session); `2026-09-day10-session-service.md`;
`Tithe/Models/FitnessDebt.swift:42,118-135,160-180`; `Tithe/Views/FitnessExitDecisionView.swift:683-720`;
`Tithe/Services/SessionService.swift:1671-1693` (mainline line numbers, pre-M2);
`Tithe/Screens/Home/HomeView.swift:238-240,402,459-466`; drop `screens/05-home.md`,
`screens/07-obligation.md`.
