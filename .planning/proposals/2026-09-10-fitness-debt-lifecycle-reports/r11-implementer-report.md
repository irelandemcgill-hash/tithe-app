## Status

Done. R11 (founder ruling 2026-09-10): the 48-hour earn-back window now starts at the break
instant, not the midnight after the break day.

## Commit SHAs

- `8f101d1` fix(fitness-debt): earn-back window runs from the break instant (R11)
- `25e0526` test(fitness-debt): pin R11 earn-back-from-instant behavior

Branch `proposal/fitness-debt-lifecycle`, prior HEAD `0372900`, now at `25e0526`. Working tree
clean, nothing pushed, no other worktree touched.

## Test summary

Full foreground suite (`~/Library/Developer/Xcode/DerivedData/tithe-proposal-debt`, simulator
A4A9C095-2498-4583-8DB7-53A7713106F0): **1420 total, 1416 passed, 4 skipped, 0 failed.**
Bundle: `/private/tmp/claude-501/-Users-irelandmcgill/c117d5eb-b4a9-41c3-b9b9-5a7a97e184a0/scratchpad/r11-full.xcresult`

Both named mutants applied, confirmed to kill their target test, reverted, and shasum-verified
back to the committed content before the full run:
- (l) `earnBackWindow = 72 * 3600` killed `FitnessDebtManagerTests.testDesignatedInit_earnBackEndDate_isExactly48HoursAfterLatestBreakDate`.
- (m) mint site passing `startDate` instead of `Date()` as `latestBreakDate` killed `SessionServiceTests.testChooseFitnessDebt_mintsDebtWithLatestBreakDateAtTheBreakInstant`.

## Concerns

- Kept the convenience initializer (`init(..., startDate:, weeklyBreakCount:)` without
  `latestBreakDate`) rather than removing it. No production caller uses it any more after this
  change, but the test suite has dozens of call sites across `FitnessDebtThresholdTests`,
  `FitnessConsequenceTests`, `HomeViewTests`, `SessionCompleteCopyTests`,
  `HealthAuthorizationSeamTests`, and more that rely on it for cases unrelated to
  `latestBreakDate` (alert threshold, ceiling, etc). Removing it would mean touching all of
  those call sites for no behavior change, so I updated its doc comment to say it is now a
  test/legacy convenience only and left it in place. Flagging per the "say which you did"
  instruction rather than deciding this is closed.
- Also tightened the pre-existing `testSecondBreak_largerGap_...` assertion in
  `FitnessDebtManagerTests.swift` from `Calendar.current.date(byAdding: .day, value: 2, ...)` to
  `secondBreakDate.addingTimeInterval(FitnessDebt.earnBackWindow)`, and added a
  `latestBreakDate` assertion to it. The old form would still have passed (2 calendar days ==
  48h except across a DST boundary), but it was asserting exactness against the wrong
  mechanism now that the window is a fixed duration, not a calendar-day add. Small, in-scope
  fix; not one of the four spec'd (a)-(d) tests.
- Home's `carriedStanding` `delivered` value: confirmed (per the task's own note) that it reads
  today's HealthKit day value, so on the break day itself it can include movement from before
  the break. The R10 settlement detector (`settleDeliveredFitnessDebtIfNeeded`) reads from
  `debt.latestBreakDate` via a range fetch and is correct. Follow-up for the Home plan, not
  touched here.
- No HomeView.swift changes were needed or made: `standingCards`/`carriedStanding`'s
  `min(carryForwardDays, ceil(remaining/86_400))` arithmetic reads correctly against an exact
  48-hour window with no compile-time or behavioral change.
