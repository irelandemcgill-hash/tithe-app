# Review: fitness debt lifecycle amendment (2 / 7 / 14, Reading A)

Worktree `/Users/irelandmcgill/Tithe/.claude/worktrees/proposal-debt`, branch `proposal/fitness-debt-lifecycle`, range d4d5022..61646e5 (5 commits, working tree clean). Read-only review; no edits, builds, or test runs. Line numbers are HEAD (61646e5).

## Scope and money-path hygiene (verified)

- `git diff --stat d4d5022..61646e5` touches exactly 8 files: `project.pbxproj`, `AppGroup.swift`, `Models/FitnessDebt.swift`, `Services/SessionService.swift`, `Views/FitnessExitDecisionView.swift`, and three test files. All on the brief's allowed list. `HomeView.swift`, `HomeViewTests.swift`, `HomeStateResolverTests.swift`, `CopyBank`, screens, and the design drop are untouched.
- `SessionService.swift` diff is confined to the doc comment and body of `expireStaleFitnessDebtIfNeeded()` (1669-1703). The `ConsequenceRecord` mint at 1232-1240 and the debt mint at 1213-1223 appear only as context lines.
- No `ConsequenceRecord`, Dwolla, Plaid, StoreKit, or settlement code in the diff. `carryForwardDays` (FitnessDebt.swift:42) and the gap arithmetic (75-98) are unchanged; the only `carryForwardDays` reference added is in `earnBackEndDate` (135), which reuses it as the window length exactly as `endDate` did.
- Both mint sites compile unchanged against the convenience initializer: `SessionService.chooseFitnessDebt` 1213-1223 and `FitnessConsequenceService.persistCarryForwardDebt` 278-293. Both pass `startDate: startOfDay(tomorrow)` and no `latestBreakDate`.
- Full-suite bundle `full-suite2-1789056454.xcresult` confirms the report: totalTestCount 1394, passed 1390, skipped 4, failed 0, result "Passed". Focused bundle `postmutant-1789056190.xcresult`: 74/74.

## Rules R1 to R9: code and test

| Rule | Code | Test |
|---|---|---|
| R1 startDate set once, never moved | `saveDebt` always passes `startDate: existing.startDate` (FitnessExitDecisionView.swift:690) | FitnessDebtManagerTests.swift:67, :96 |
| R2 earn-back 48h from most recent break | `earnBackEndDate` = `latestBreakDate` + `carryForwardDays` (FitnessDebt.swift:134-136); `endDate` aliases it (141) | FitnessDebtManagerTests.swift:68-72 |
| R3 carried days from startDate; day 7 alert; settle deck only from day 7 | `alertThresholdDays = 7` (242); `isPastAlertThreshold` from `startDate` (251-256); HomeView `fitnessStanding` 238-240 and the alert-card `Button` 835-847 gate on it | FitnessDebtDayTenTests.swift:28-55 (day 6 false, day 7 true, 7d+1h true, constant pinned); HomeViewTests.swift:275-280 (`.alert` at threshold + 60s, parameterized on the constant). The Button wiring (deck reachable only from the alert card) is view code with no unit test. |
| R4 day 14 ceiling; sweep closes as lapsed; history; never silently deleted | `ceilingDays = 14` (248), `isPastCeiling` (259-264); sweep body SessionService.swift:1693-1703 is the spec §3 body verbatim; `closeDebt` writes history before removing the key (FitnessExitDecisionView.swift:720-728) | FitnessDebtDayTenTests.swift:65-93 (13 false, 14 true, 14d+1h true, constant); SessionServiceTests.swift:512-537 (at ceiling: key nil, one `.lapsed` entry), :542-563 (swept twice, one entry), :568-588 (5 days: untouched, no history); M2's :489-504 still stands |
| R5 second break keeps larger daily figure and original startDate | `keepsExistingFigures = existing.carriedDailyGap > debt.carriedDailyGap` (680), winner's figures, `existing.startDate` (683-693) | FitnessDebtManagerTests.swift:49-72, :77-99; pre-existing FitnessConsequenceTests.swift:581-627 |
| R6 second break reopens 48h for the stored commitment | `latestBreakDate: debt.latestBreakDate` (692) on every merge, whichever figures won | FitnessDebtManagerTests.swift:68-72 (larger), :97-98 (smaller: figures kept, `latestBreakDate` moved) |
| R7 debts never add | Only `winner`'s figures are stored; no summing anywhere (683-693) | Implicit: :65-66 asserts the winner's exact `completedProgress`/`originalGoal`; FitnessConsequenceTests.swift:587 asserts the unsummed gap |
| R8 "Carry it forward" changes nothing | No code: `obDebtSettle` is not built (HomeView.swift:140-142 "NOT-BUILT"); `isPresentingDebtSettle` is set but has no destination. Stated only in the `closeDebt` doc comment (718-719) | **No test** (nothing to test yet) |
| R9 "Give instead" / Community call `clearDebt` -> settled history + clear | `clearDebt` is a wrapper over `closeDebt(outcome: .settled)` (732-734), old signature intact | FitnessDebtManagerTests.swift:136-146, :149-159. No app caller exists yet (grep: the only `closeDebt` caller is the sweep, SessionService.swift:1702); the callers are spec §8 step 3 |

Rules without a test: **R8** (no code exists). R3's deck-reachability and R9's callers are future work per spec §8 and cannot be tested in this patch.

## Reading A (verified)

After a second break at day 6 with a larger gap, `loadStoredDebt` returns: the new figures (`completedProgress` 1000, `originalGoal` 8000), `startDate == originalStart`, `latestBreakDate == secondBreakDate`, and `earnBackEndDate == secondBreakDate + carryForwardDays` (FitnessDebtManagerTests.swift:64-72). With a smaller gap, the old figures stay and only `latestBreakDate` moves (:93-98). Mutant 4 (reset `startDate` on merge) killed both, confirmed in `mutant4-1789056132.xcresult`.

Every reader of `endDate`, `isActive`, `startDate`, `carriedDailyGap` on a debt, outside tests and the model (grep across `Tithe/`, `TitheWidgets/`, the three extensions, `TitheWatch/`):

- `HomeView.standingCards` 396-418 reads `debt.endDate` (407, 414) only for `daysLeft` on the carried card. After a second break the countdown restarts from the new window. That is the intended Reading A behaviour: one figure on Home, the larger commitment, the reopened window. `carriedDailyGap` (404-406) reads the stored (larger) figures.
- `HomeView.fitnessStanding` 238-240 and the alert card 835-836 read `isPastAlertThreshold`, which is `startDate`-based; `startDate` never moves, so day 7 still arrives on the original clock.
- `HomeView.daysCarried` 466-468 counts from `startDate`: unchanged meaning.
- `HomeView.alertStanding` 454-461 reads `remainingDeficit` from the stored figures: the larger commitment.
- `FitnessDebtManager.loadActiveDebt` 637-640 reads `isActive` (now `startDate <= now < earnBackEndDate`). Its only consumer is `SessionService.activeFitnessDebt` 144-145, read by `FitnessExitDecisionView.isRepeatBreak` at line 43 (`activeFitnessDebt != nil || weeklyBreakCount > 0`). After a merge the debt reads as active again during the reopened window, which correctly widens "repeat break" to true; the OR with `weeklyBreakCount` means no existing true case becomes false. One asymmetry noted under Minor.
- `SessionCompleteView.expiredDetail` 286-313 reads figures only (no dates); its "carries for the next 2 days" line is still true of the reopened window.
- Ledger: `LedgerView.swift` reads no `FitnessDebt` field and does not call `loadHistory` (see Important 2).
- Widgets, the three extensions, `TitheWatch`, and Live Activity code contain no reference to `activeDebt`, `FitnessDebt`, or `debtHistory`. Nothing there changed meaning.

No reader silently changed meaning in a way Reading A did not intend.

## Persistence compatibility (verified)

- `init(from:)` (FitnessDebt.swift:219-230) decodes the six shipped fields with `decode`/`decodeIfPresent` matching the old synthesized behaviour, then `latestBreakDate = decodeIfPresent(...) ?? startDate`. A shipped JSON with no `latestBreakDate` and no secondary fields decodes. Test: FitnessDebtManagerTests.swift:116-132, hand-built JSON encoding `startDate` as `timeIntervalSinceReferenceDate`, which is what the shipped `JSONEncoder()` default writes (persist at FitnessExitDecisionView.swift:697-701).
- Declaring only `init(from:)` leaves `CodingKeys` and `encode(to:)` synthesized, so `latestBreakDate` is encoded; `Equatable` stays synthesized and includes it. Round trip: `testSaveDebt_noExistingDebt_persistsAsIs` (:102-108) asserts `stored == first` after encode and decode.
- Memberwise init keeps its parameter order with `latestBreakDate` last (161-181); the convenience init (188-209) forwards `startDate`. Both mint sites use it unchanged.

## Sweep (verified)

- Idempotent: `closeDebt` guards on `loadStoredDebt` (721); after the first close the key is gone and the second sweep is a no-op. SessionServiceTests.swift:542-563 pins it; mutant 3 killed it.
- Never lapses before day 14: `guard debt.isPastCeiling() else { ... return }` (1695-1700); the pre-ceiling branch only logs. Tested at 5 days (:568-588) and M2's test (:489-504).
- History append with a corrupt or absent array: `loadHistory` (705-711) returns `[]` on either, so the append and write proceed and the lapse is recorded. A corrupt blob is overwritten rather than preserved; acceptable (see Minor 6 for the one ordering nit).
- `clearDebt(defaults:)` keeps its exact old signature (732-734).

## Tests and mutants (verified from the bundles)

- `mutant1c-1789055915.xcresult`: 8 run, 3 failed: `testAlertThresholdDaysIsSeven`, `testExactlySevenDaysCarried_isPastTheAlertThreshold`, `testSevenDaysAndAnHourCarried_isPastTheAlertThreshold` ("10" is not equal to "7").
- `mutant2-1789055960.xcresult`: 8 run, 3 failed: `testCeilingDaysIsFourteen`, `testExactlyFourteenDaysCarried_isPastTheCeiling`, `testFourteenDaysAndAnHourCarried_isPastTheCeiling` ("30" is not equal to "14").
- `mutant3b-1789056073.xcresult`: 39 run, 2 failed: `..._atCeiling_closesAsLapsed` and `..._sweptTwice_addsNoSecondEntry` (history 0 vs 1).
- `mutant4-1789056132.xcresult`: 9 run, 2 failed: both `testSecondBreak_*` tests on the `startDate` assertion.
- Isolation: `FitnessDebtManagerTests` uses `UserDefaults(suiteName:)` per test with `removePersistentDomain` in `tearDown` (:12-26). The three sweep tests clear both real keys up front and again in `defer` (:513-518, :543-548, :569-574), because the sweep reads `AppGroup.defaults` directly.
- Prose: no em dashes, exclamation points, emoji, or banned words in any added line across the diff (grep of `^+` lines; the only `!` hits are `try!` and implicitly unwrapped optionals in code). Commit messages are clean too.

## Strengths

1. The sweep body (SessionService.swift:1693-1703) is the spec §3 body verbatim, and the diff to that money-path file is confined to one function and its doc comment.
2. One merge rule instead of two (FitnessExitDecisionView.swift:675-695): the old `Date() < existing.endDate` gate and the "extend the window" branch are gone, and the rule reads as R5/R6/R7 in nine lines.
3. `closeDebt` writes the history entry before removing the active key (720-728), so a crash between the two leaves a duplicate rather than a silent deletion; the right side to err on for "never silently deleted".
4. The decode-fallback test builds its JSON by hand (FitnessDebtManagerTests.swift:120-127) in exactly the shape the shipped encoder writes, rather than round-tripping through the new encoder, so it actually exercises the compatibility path.
5. Convenience initializer (FitnessDebt.swift:188-209) keeps both mint sites and `FitnessConsequenceService` untouched; the report correctly identified the second mint site outside the allowed list and confirmed it via `FitnessConsequenceTests` rather than editing it.
6. All four mutants are real, confirmed from the bundles, each killing the tests the brief named, with the failing assertion text matching the mutation.
7. The `saveDebt` and `closeDebt` doc comments state R1/R5/R6/R7/R8/R9 by number, which will make the founder's line-level conversion easy to check against the spec.

## Issues

### Critical

None.

### Important

**1. Boundary tests are DST-sensitive and will fail for one to two weeks every autumn.**
`TitheTests/FitnessDebtDayTenTests.swift:20` builds `startDate` as `now.addingTimeInterval(-days * 86_400)`, while the code under test adds calendar days (`FitnessDebt.swift:252-253`, `260-261`). Across a fall-back transition, `Calendar.date(byAdding: .day, 7, to: now - 7*86400)` lands at `now + 3600`, so `now >= alertDate` is false and `testExactlySevenDaysCarried_isPastTheAlertThreshold` (:39) fails; the same for `testExactlyFourteenDaysCarried_isPastTheCeiling` (:75). On this machine (UTC-4, US Eastern) that is every run from the first Sunday of November for 7 days (alert) and 14 days (ceiling). The pre-existing day-10 test had the same construction, so this is inherited, but the brief asked for exactly this check and the new day-14 case doubles the window. `TitheTests/SessionServiceTests.swift:522` and `:552` (`startOfDay(for: Date().addingTimeInterval(-14 * 86_400))`) have a narrower version: in the 23:00 to 24:00 local hour during the same fortnight, the seconds-based subtraction lands on the next calendar day, `startOfDay` + 14 calendar days is tomorrow midnight, and the `isPastCeiling()` precondition (:528) fails.
Why: `scripts/ship-check.sh` gates on zero failures; a predictable annual red window on the founder's floor is worse than a flake.
Fix: in the threshold helper use `Calendar.current.date(byAdding: .day, value: -days, to: now)!` (with `now` fixed once per test, as it already is), and in the sweep tests use `Calendar.current.date(byAdding: .day, value: -14, to: Date())!` (drop `startOfDay`, which is not needed because the ceiling is `startDate + 14 days <= Date()` and the sweep's own `Date()` is later than the test's). Same change to the one-hour-past cases is optional; they pass in both DST directions as written.

**2. Nothing closes a delivered debt as settled; under the new rules a fulfilled commitment now lapses and is recorded as lapsed.**
The founder's Reading A says "if the member earns it back, the debt closes as settled". No code path detects delivery of the carried gap: the only `closeDebt(.settled)`/`clearDebt` callers in the app are none (grep), the only `closeDebt` caller is the sweep passing `.lapsed` (SessionService.swift:1702), and `FitnessStandingKind.settled` on Home is produced only from `.transferSettled` (HomeView.swift:261), the money standing. Home's carried card (396-418) shows delivered-against-owed but nothing acts on it reaching 100%. Before this patch a fulfilled debt lingered as `.carried` then `.alert` forever (M2); after it, the same debt reaches the day-14 sweep and is written to history with `outcome: .lapsed`.
Why: this is a spec gap, not a patch defect (spec §2 to §4 never ask for a settle-on-delivery closer and the brief forbade adding one), but converting the patch changes the member-facing outcome from "lingers" to "recorded as lapsed", and "Lapsed means the commitment was not completed" is then false for that member.
Fix: founder to rule before or at conversion. Either (a) the obligation-section plan (spec §8 step 3) gains a delivery detector that calls `closeDebt(outcome: .settled)` when HealthKit day values cover `carriedDailyGap` for the window, or (b) the founder accepts that settlement is explicit-only ("Give instead" or Community) and the register records that a delivered-but-unsettled debt lapses at day 14. Either way it should be an FD register row, not a silent default.

### Minor

**1. Misattached doc paragraph retained and described in the report as accurate.**
`Tithe/Services/SessionService.swift:1669-1673` ("Writes the per-session compound fitness goal ... to the App Group ... Current progress starts at 0") describes `persistFitnessGoalForSessionStart()` at :1705, which has no doc comment of its own; the paragraph was orphaned when an earlier fix inserted `expireStaleFitnessDebtIfNeeded` between it and its function. The report's "implementation choice 2" kept it on the grounds that it "describes things still true"; it does, but about the wrong function. Pre-existing, and moving it touches lines outside the brief's allowed region, so this is the founder's call on conversion. Fix: move 1669-1673 (plus the blank `///` at 1674) to sit above :1705.

**2. `latestBreakDate` doc overstates what is stored.**
`Tithe/Models/FitnessDebt.swift:122` says "The most recent break that produced or renewed this debt". Both mint sites pass `startOfDay(tomorrow)` (SessionService.swift:1220, FitnessConsequenceService.swift:275), so `latestBreakDate` is the midnight after the most recent break, and the "48-hour" window is the two calendar days after the break day (up to ~72 hours from the break instant). That is the pre-existing `endDate` convention, not a regression, but the comment and the spec's "48 hours from the most recent break" will mislead the next reader. Fix: one sentence at :122-125 stating it holds the start of the carry window opened by the most recent break, i.e. the following midnight.

**3. An open flag was deleted without being resolved.**
The old `saveDebt` comment ended with "Still unresolved and NOT decided here: the comparison looks only at the primary metric, so a compound debt can lose to a larger single-metric one and take its secondary gap with it" (removed in the diff at `FitnessExitDecisionView.swift` old lines ~676-679). The new rule (680-693) still compares primary `carriedDailyGap` only and still discards the loser's secondary gap; the spec says "compared by the daily figure, the existing rule", so the behaviour is right, but the record of the open question is gone. Fix: restore one line of that flag in the 657-674 doc comment, or add it to the FD register.

**4. Spec §7 names two assertions that were not written, and the brief's Home test was skipped.**
(a) "a settled debt is never re-lapsed" (spec §7, `SessionServiceTests`): `sweptTwice` (:542-563) covers the mechanism (empty key means no-op) but no test does `clearDebt` then sweep and asserts history is still one `.settled` entry. (b) "day 7 still arrives on schedule" after a day-6 second break: `:67` asserts `startDate` is unchanged, which implies it, but no `isPastAlertThreshold(now: originalStart + 7 days)` assertion states it. (c) Brief item 4 asked for `fitnessStanding` `.alert` at day 7 and `.carried` at day 6; the implementer left `HomeViewTests` alone because :278 parameterizes on the constant. That is defensible (and the Home tests do pass with 7), but there is no day-6 `.carried` assertion anywhere at the Home layer: :273 asserts `.carried` at `endDate + 60s` (about day 2). Fix: three short tests; none need production changes.

**5. Report inaccuracies.**
(a) "FitnessDebtManagerTests 12" in the test summary: the file has 9 `func test` methods and `mutant4-1789056132.xcresult` ran 9. The 74 focused total is 8 + 39 + 9 + 12 + 6. (b) The baseline shasums in the mutant section (`76f302...`, `7191eb...`, `b8bf1b...`) do not match any commit: HEAD and aa49b3c both hash to `a3fe83...`, `3504b2...`, `306fa9...`. The report explains this (the em-dash cleanup came after the mutant runs and before the commits, comment-only), and the bundle timestamps support the sequence (mutants 16:01 to 16:02 UTC, final full suite 16:07 UTC, commit 16:09 UTC). But the mutant provenance cannot be tied to a committed state, and "comment-only" cannot be verified from git. Fix: either re-run the four mutants against HEAD or note in the report that the shasums are of an uncommitted working tree; low cost either way.

**6. `closeDebt` removes the active key even if the history write is skipped.**
`FitnessExitDecisionView.swift:724-727`: `if let data = try? JSONEncoder().encode(history) { set } ; removeObject(...)`. Encoding `[FitnessDebtHistoryEntry]` cannot realistically fail, but if it did the debt would be silently deleted, the one outcome R4 forbids. Fix: `guard let data = try? ... else { log; return }` before the `removeObject`, so a failed history write leaves the debt active for the next sweep.

**7. Test file name no longer matches its class.**
`TitheTests/FitnessDebtDayTenTests.swift` now holds `FitnessDebtThresholdTests`. The brief allowed this and the reasoning (zero pbxproj lines) is sound, but the report itself records that `-only-testing:TitheTests/FitnessDebtDayTenTests` silently matched zero tests on the first run; the next person will hit the same. Fix on conversion: `git mv` plus the four pbxproj comment/path entries for `BBB50014`-style references (`AAA50xxx`/`BBB50xxx` for this file).

**8. `isActive` asymmetry after a merge (informational).**
A first-break debt is inactive until the next midnight (`startDate` is tomorrow, FitnessDebt.swift:150), but a merged debt is active immediately because `startDate` is the original, in the past. The only reader is `isRepeatBreak` (FitnessExitDecisionView.swift:43), where "true" is the right answer on a second break, so no fix needed; recorded so nobody reads it as a bug later.

## Recommendations

1. Apply the Important 1 test construction fix before conversion; it is five lines across two test files and removes an annual red window from the ship-check floor.
2. Put Important 2 to the founder as a one-line ruling (settle-on-delivery detector in the obligation plan, or explicit-only settlement) and record it as an FD register row next to FD-22; the patch is correct either way but the outcome for a fulfilled debt is different under each.
3. On conversion, move the orphaned paragraph (Minor 1) and restore the secondary-gap flag (Minor 3); both are comment-only and keep the money-path file's record honest.
4. Add the three short tests in Minor 4; they pin spec §7 lines that are currently only implied.
5. Design-side ripple to hand the designer with spec §6: `SessionCompleteView`'s "the window closed. the debt extends." copy (referenced at FitnessExitDecisionView.swift:661-663) now describes a reopened window on the larger commitment, which is closer to true than before but should be read once against Reading A.

## Assessment

**Ready for the founder to convert: With fixes.**

The patch implements R1 to R9 and Reading A faithfully, stays inside the allowed files, leaves the money path and gap arithmetic untouched, and its four mutants are real and confirmed from the bundles. The two Important items are a DST-sensitive test construction (a small, mechanical fix) and a spec gap the founder must rule on, since under the new ceiling a debt the member actually delivered will be recorded as lapsed with no code path to close it as settled.
