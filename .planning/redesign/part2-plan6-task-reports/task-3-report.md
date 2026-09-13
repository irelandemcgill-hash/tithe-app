# Task 3 report — Proposal, suite, floor, ship check, report, registers

**Status: BLOCKED at Step 2 (full suite).** One failing test, a real regression introduced by
this plan's own Task 1 (commit `ded202c`), never caught because Tasks 1 and 2 ran only focused
suites (per their own reports) and this is the first full-suite run since `7b3381b`. Per the
brief ("Failed must be 0; if a test fails, report BLOCKED with the failing test's name and
output (do not fix app code)"), Steps 3 (floor), 4 (ship check), and the registers/report
content that depends on a green suite are not done. Step 1 (the FD-6 proposal) is complete and
is not affected by the blocker. This document is the honest record of what happened, not the
`part2-plan6-report.md` the brief also asked for — writing that report with fabricated or
provisional suite/floor/ship-check numbers would misstate project state, which the brief and
`CLAUDE.md`'s sourcing rule both forbid.

## Step 1 — the FD-6 proposal (done)

`.planning/proposals/2026-09-13-fitness-debt-give-instead.md` — written, following
`2026-09-12-paywall-live-bridge.md`'s header shape (Status: NOT APPLIED, money-path hard gate
cited). Content:
- The exact shipped calls: `SettlementService.onOpenDonationFlow` (`Tithe/Services/
  SettlementService.swift:74`, used at `:346-349`) / the live fallback `donationService
  .startDonation(charity:amount:)` for the member's set Tithe (`OnboardingStore()
  .loadTitheAmount() ?? TitheAmountPolicy.floor`, already computed by Task 1's
  `RedesignObligationMapping.debtValues`); `FitnessDebtManager.closeDebt(outcome: .settled)`
  (`Tithe/Views/FitnessExitDecisionView.swift:725-740`, with `.clearDebt()` at `:742-744` noted
  as the same mutation under a different name), to fire only on donation completion via an
  `awaitingDonation`-shaped recovery analogous to `ConsequenceService.handleDonationComplete`'s
  existing one.
- The apply site: `RedesignDebtSettleFlow.body`'s `continueAction: { _ in dismiss() }`
  (`Tithe/Screens/Redesign/Integration/RedesignDebtSettleFlow.swift:27`) — read the file first;
  confirmed this is in fact the one-closure apply site the brief describes.
- The ledger record that would follow (flagged as a SEPARATE unanswered gap: `closeDebt` writes
  to `AppGroup.Keys.fitnessDebtHistory` via `FitnessDebtHistoryEntry`, a store
  `RedesignObligationMapping.ledgerRows`/`LedgerView` never reads — grepped both files, neither
  references `FitnessDebtHistoryEntry`).
- The Home state that follows (the standing card disappears once `loadStoredDebt()` returns nil
  on the next refresh, the same re-resolve every other `SettleResult` already triggers).
- Explicitly said: no patch file, per the brief's "No patch file is required; say so" — and why
  (the routing is one closure, small enough that a written description carries it; the
  meaningful engineering work is the completion-recovery marker design, which the proposal
  scopes for the converting session rather than sketching wrong).

No app code was touched writing this file.

## Step 2 — full suite (BLOCKED HERE)

`tithe-p3-sim` (`21BBED78-8619-4DEC-863D-BC0822AC0764`) erased first (`xcrun simctl shutdown
all`, `xcrun simctl erase 21BBED78-8619-4DEC-863D-BC0822AC0764`), then:

```
xcodebuild test -project Tithe.xcodeproj -scheme Tithe -destination 'id=21BBED78-8619-4DEC-863D-BC0822AC0764' \
  -derivedDataPath "$HOME/Library/Developer/Xcode/DerivedData/tithe-redesign-p3" COMPILATION_CACHE_ENABLE_CACHING=NO \
  -resultBundlePath /Users/irelandmcgill/Tithe/scratchpad/plan6/fullsuite.xcresult
```

Ran to completion on the first attempt (no hang; "Testing started" to finish inside the normal
window). Log: `/Users/irelandmcgill/Tithe/scratchpad/plan6/fullsuite.log`. Result bundle:
`/Users/irelandmcgill/Tithe/scratchpad/plan6/fullsuite.xcresult`.

`xcrun xcresulttool get test-results summary --path .../fullsuite.xcresult`, verbatim:

```json
{
  "devicesAndConfigurations" : [
    {
      "device" : {
        "architecture" : "arm64",
        "deviceId" : "21BBED78-8619-4DEC-863D-BC0822AC0764",
        "deviceName" : "tithe-p3-sim",
        "modelName" : "iPhone 16 Pro",
        "osBuildNumber" : "23F77",
        "osVersion" : "26.5",
        "platform" : "iOS Simulator"
      },
      "expectedFailures" : 0,
      "failedTests" : 1,
      "passedTests" : 2200,
      "skippedTests" : 4,
      "testPlanConfiguration" : {
        "configurationId" : "1",
        "configurationName" : "Test Scheme Action"
      }
    }
  ],
  "environmentDescription" : "Tithe · Built with macOS 26.5.1",
  "expectedFailures" : 0,
  "failedTests" : 1,
  "finishTime" : 1789327719.367,
  "passedTests" : 2200,
  "result" : "Failed",
  "skippedTests" : 4,
  "startTime" : 1789327651.298,
  "statistics" : [],
  "testFailures" : [
    {
      "failureText" : "XCTAssertTrue failed - obDayTen: the string \"carried 10 days\" (Tabs:233) is no longer in Tithe/Screens/Redesign/HomeScreen.swift. Copy in the prototypes is FINAL and founder-reviewed; a member-facing string change is a founder decision, not an edit.",
      "targetName" : "TitheTests",
      "testIdentifier" : 767,
      "testIdentifierString" : "HomeCopyPinTests/testEveryHomeStateCarriesItsPrototypeCopyByteVerbatim()",
      "testIdentifierURL" : "test://com.apple.xcode/Tithe/TitheTests/HomeCopyPinTests/testEveryHomeStateCarriesItsPrototypeCopyByteVerbatim",
      "testName" : "testEveryHomeStateCarriesItsPrototypeCopyByteVerbatim()"
    }
  ],
  "title" : "Test - Tithe",
  "topInsights" : [
    {
      "category" : "Longest Test Runs",
      "impact" : "58% of duration",
      "text" : "10 longest test runs with outlier durations exceeding 0.39s (three standard deviations)"
    }
  ],
  "totalTestCount" : 2205
}
```

**Total 2205, passed 2200, skipped 4, failed 1.**

### Root cause (verified in code, not guessed)

`git diff ccdecc9 ded202c -- Tithe/Screens/Redesign/HomeScreen.swift` (Task 1's own commit)
shows the exact hunk:

```diff
-                Text(Copy.carriedTenDays)
+                Text(content.carriedWindowLabel)
@@
-        static let carriedTenDays = "carried 10 days"
```

Task 1 deliberately replaced the locked literal `Copy.carriedTenDays = "carried 10 days"` with
`content.carriedWindowLabel` (a live value defaulting to the same string via
`ScreenFixtures.carriedWindowLabel = "carried 10 days"`, per the Task 1 report) so the Day-7
card could show the real carried-day count on the live route (closing must-fix 20). That is the
right functional change — Task 2's ledger and the walk captures confirm "CARRIED 8 DAYS" now
renders live. But `TitheTests/HomeCopyPinTests.swift`'s
`testEveryHomeStateCarriesItsPrototypeCopyByteVerbatim` (the H-4 pin, `cca6f16`, pre-dating this
plan) source-scans `Tithe/Screens/Redesign/HomeScreen.swift` specifically and asserts the
literal string `"carried 10 days"` appears there byte-verbatim (`HomeCopyPinTests.swift:110`).
Once the literal moved to `ScreenFixtures.swift`, the string is no longer present in
`HomeScreen.swift` and the pin fails — correctly, by its own design (it exists precisely to
catch a member-facing string leaving the file it's pinned to), even though nothing here is an
actual copy change: the fixture route still renders "carried 10 days" (Task 1's own five-node
cmp table records `obDayTen` byte-identical), and the live route's new dynamic value is the
policy-correct fix for must-fix 20, not a copy edit.

Confirmed this was never run against the full suite before now: Task 1's report's GREEN run
lists five suites (`RedesignObligationMappingTests`, `ObligationScreensPinTests`,
`NodePairIdentityPinTests`, `RedesignHomeMappingTests`, `HomeScreensPinTests` — 59 tests);
Task 2's report's final run lists six (`ObligationScreensPinTests`, `RedesignFlagPinTests`,
`RedesignHomeFlowPinTests`, `RedesignHomeStateTests`, `RedesignObligationFlowPinTests`,
`RedesignObligationMappingTests` — 61, later 58/59 pre-fix-rounds). `HomeCopyPinTests` is in
neither list. This is exactly the class of gap the brief's Step 2 (a full run, not focused
runs) exists to catch, and it caught one.

### What is NOT wrong

- Not a money-path issue — `HomeScreen.swift` is not one of the eight money-path files; `git
  diff --stat` against them (re-confirmed) is still empty.
- Not a fixture-route regression — the fixture route's `obDayTen` capture is still
  byte-identical (Task 1's own report), because `ScreenFixtures.carriedWindowLabel` still reads
  the fixed string `"carried 10 days"`.
- Not a live-route defect — the live route showing the real count ("CARRIED 8 DAYS", walked in
  Task 2) is must-fix 20 closing correctly, per the plan's own intent.
- It is a stale pin: `HomeCopyPinTests` was written before this plan existed and encodes an
  assumption (every Home copy string is a literal in one of four named files) that Task 1's
  legitimate, in-scope change invalidated for exactly one row.

### Why this is not fixed here

The brief for this task is explicit: **"do not fix app code."** `HomeCopyPinTests.swift` is a
test file, not app code, and updating its `file:` citation for this one row (from `home` to
`fixtures`, matching the same pattern already used for `homeSoon`/`homeReclaimed`'s
template-derived rows) would very likely be the correct, minimal fix — but:
1. Doing so was not enumerated in this task's Files list or the brief's steps, and changing a
   pin's expected file is exactly the kind of edit that needs its own scrutiny (is
   `content.carriedWindowLabel` really always "carried 10 days" on the route the pin is meant to
   cover, or could a future default drift silently once the pin no longer watches
   `HomeScreen.swift` itself?) rather than a reflexive edit under a "the suite must be green"
   deadline.
2. The task's own escalation rule is unambiguous for exactly this shape of problem: "report
   BLOCKED or NEEDS_CONTEXT with specifics (a failing test, a hung runner twice, a count that
   does not add up)."

## Steps 3, 4, 6 — not done

Not attempted, because each depends on a green suite:
- **Floor bump** (`scripts/ship-check.sh` `MIN_IOS_TESTS`): not changed. The measured total
  (2205) cannot be trusted as "the new floor" while one test in that total is a failure the
  brief says to leave alone, not silently paper over by bumping a number past it.
- **Ship check**: not run. `bash scripts/ship-check.sh` would fail on the same test (the ship
  check runs the same suite) — running it now would only reproduce this finding at higher cost
  (a full erase + iOS + backend + Release-build pass) for no new information.
- **`part2-plan6-report.md`** (the four-node table, walk disposition, Gap Audit disposition,
  rulings, suite/floor/ship-check section): not written. Every fact the brief asks for from
  Tasks 0-2 (the four-node table, the walks, G1-G23, O1-O8, P-5 to P-8) is fully available from
  the task reports and the SDD ledger and could be assembled now, but §6 of that report
  (Suite, floor, ship check) cannot honestly say PASS, and a report whose one section is wrong
  is worse than no report — `CLAUDE.md`'s sourcing rule exists because of exactly this failure
  mode ("a task title... forwarded to counsel as fact"). Not written rather than written wrong.
- **`must-fix-before-c7.md` items 18 and 20 closed with commits**: not done, for the same
  reason — these are meant to travel with the same report/commit that verifies the suite, and
  writing "DONE" prefixes on their own would be safe (the commits are real and already landed)
  but was deferred to keep this task's partial output minimal and unambiguous about what is and
  is not settled.
- **`STATUS.md` / `.continue-here.md` stamps**: not done — both name suite/floor/ship-check
  numbers this session cannot honestly supply yet.

## Step 6 (partial) — FOUNDER-OPEN-DECISIONS.md

One edit made, independent of the suite blocker: the existing **FD-6** row (`.planning/
FOUNDER-OPEN-DECISIONS.md`, Open table) got a pointer appended naming the new proposal file and
the apply site (`RedesignDebtSettleFlow`'s `.giveInstead` arm). FD-39 to FD-42 (the four new
rows the brief asks for after FD-44) are **not yet added** — deferred alongside the report,
since the brief bundles all four registers changes with the (unwritten) `part2-plan6-report.md`
and this session did not want to half-write the register ahead of the report that explains the
findings those FDs are drawn from. The four candidate texts (from the plan's Gap Audit and this
task's context) are recorded here so the next session does not have to re-derive them:
- FD-39: a link control on the not-linked `fulfill` node (the sub tells the member to link, the
  node draws no control; the CTA still claims, as the shipped sheet does).
- FD-40: the claim's failure, withdrawn and relink notices have no redesign draw (under the flag
  Home re-resolves and logs the notice); the attest-always alternative to ruling O4.
- FD-41: a second outstanding record has no reach to `fulfill` under the flag (the ledger rows
  carry no action; the shipped ledger's per-row `fulfill` has no draw).
- FD-42: the ledger's empty and unreadable states (empty is the node with zero rows; unreadable
  keeps the shipped `LedgerView`, ruling O6); two draws wanted.

## Files changed this task

- `.planning/proposals/2026-09-13-fitness-debt-give-instead.md` (NEW)
- `.planning/FOUNDER-OPEN-DECISIONS.md` (FD-6 row: pointer appended)
- `.superpowers/sdd/2026-09-13-redesign-obligation/task-3-report.md` (this file, NEW)
- Untracked, not part of any commit: `scratchpad/plan6/fullsuite.log`,
  `scratchpad/plan6/fullsuite.xcresult` (gitignored `scratchpad/`)

No file under `Tithe/`, `TitheTests/`, or `Tithe.xcodeproj/` was touched. `git status` at
report time shows exactly the two tracked files above as modified/new, nothing else.

## Self-review

- Confirmed the failure is real by reading the diff that caused it (`git diff ccdecc9 ded202c`),
  not merely by trusting the error string.
- Confirmed the failure is not money-path: `HomeScreen.swift` is not on the eight-file hard-gate
  list; re-ran `git diff --stat` against them, still empty.
- Confirmed the fixture route is unaffected (Task 1's own byte-identical `obDayTen` cmp result)
  and the live route's new behavior is must-fix 20 closing as intended, not a bug — this is a
  stale-pin problem, not a functional regression, but "do not fix app code" was read as covering
  "do not fix the test either without it being enumerated as this task's work," given the
  brief's literal escalation instruction names exactly this situation.
- Did not run the ship check (would reproduce the identical failure at higher cost) and did not
  bump the floor (would misstate a red suite as the new green baseline).
- Did not write `part2-plan6-report.md`, `part2-plan6-task-reports/sdd-ledger.md`, or touch
  `must-fix-before-c7.md` / `STATUS.md` / `.continue-here.md` — all of them either assert a
  passing suite/floor/ship-check or are meant to land in the same commit as those numbers, and
  writing them now would require asserting numbers this run does not have.
- Left the FD-6 proposal and the FD-6 register pointer in the working tree, uncommitted (per the
  task's own restricted-git rule, nothing here was pushed, reset, stashed, or cleaned) — they
  are correct and independent of the blocker, so the next session (or the founder) does not lose
  this work, but nothing is committed under a message claiming the floor moved, since it did not.

## Concerns

1. **The actual fix is almost certainly a two-line test edit** (re-cite `HomeCopyPinTests.swift`
   row `obDayTen`/`"carried 10 days"` from `file: home` to `file: fixtures`, matching the
   pattern already used for `homeSoon`'s and `homeReclaimed`'s template rows two rows below it
   in the same table) — but that edit was not enumerated in this task's Files list, so it is
   surfaced here rather than made unilaterally.
2. **This is a cross-task gap, not a Task 3 defect**: Task 1 changed `HomeScreen.swift`'s copy
   surface correctly for its own purpose (must-fix 20) but never ran the one suite that would
   have caught the collateral break in a pin it doesn't own; Task 2 likewise never ran it. The
   plan's own pre-flight scan (SDD ledger) reasoned about interface conflicts between tasks but
   not about which tests each task's focused runs would leave unexercised until Task 3's full
   run. Worth naming for future plans: a focused-suite-only cadence across sequential tasks
   defers ALL cross-cutting pin failures to whichever task happens to run the full suite last.
3. Once this is resolved (by whoever the founder assigns, or by a scoped instruction to this
   session to fix the test), Steps 2-7 of this task are otherwise ready to run immediately: the
   proposal is done, the report's other seven sections could be assembled today from the task
   reports and the SDD ledger, and the registers text is drafted above.
