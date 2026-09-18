# Final fix wave — report

Plan: `.planning/plans/2026-09-17-setup-flow-truth-fixes.md`. Ledger: `progress.md` (rulings S-1 to
S-10). BASE: `d142314`. Commits: **`d300842`** (items 1-6), **`26fe9d8`** (the gate), **`e0fcfce`**
(item 8, docs). Logs: `fixwave-logs/`.

Every claim below is labelled. *verified-by-run* means a log line in this directory says so;
*verified-in-code* means a `file:line` under `Tithe/` says so.

---

## The order the wave actually ran

Tests first, in one batch, against the unchanged implementation — except for item 5's pure static,
which was added BEFORE the red run so the two pins that reference it could fail **by assertion**
rather than by compile error (Task 1's review called a compile-failure red a minor; this avoids
repeating it). Red run: `step1-red.log`. One earlier attempt died with `The test runner hung before
establishing connection` — a tooling result, re-run after a sim shutdown/boot (*verified-by-run*,
the same class the harness refuses to bank as a kill).

**Red, by assertion — `step1-red.log:1576`, `:1583`, `:1600`** (`Executed 350 tests, with 10
failures`, three named tests):

```
…FlowPinTests.swift:623: error: -[… test_thePathPickComparesAgainstThePathTheChooserDisplayed] : XCTAssertTrue failed - captured BEFORE the write, and defaulted the way the chooser's `selected:` defaults
…FlowPinTests.swift:565: error: -[… test_thePathPickWritesTheMembersMethodAndReSeedsTheStake] : XCTAssertTrue failed - the pick writes the member's method, the same write the `.paths` step makes
…FlowPinTests.swift:334: error: -[… test_theStoredGoalAgreesWithTheGoalTheSessionWillArm] : XCTAssertEqual failed: ("Optional("0 goal")") is not equal to ("Optional("8,000 steps")")
```

That third line **is F-20's residual, reproduced in a test**: the review rendered "0 goal" for the
member the session would have armed at 8,000 steps.

**Green — `step2-green.log:2914`: `Executed 350 tests, with 0 failures (0 unexpected)`.** (That run
also hit one runner hang first; re-run on an erased sim. *verified-by-run*.)

---

## Item 6 — the review states the goal the session will arm (the important one, ruling S-10)

**What changed.** `RedesignSetupFlow.storedGoal()`
(`Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift:173-176`) now reads
`CompoundFitnessGoal.fromOnboarding()` and takes `goal.primary.type` / `goal.primary.target` —
exactly how the two shipped siblings compose the same fact (`CommitReviewView.swift:160`,
`CommitPathsView.swift:229`, both read and mirrored, *verified-in-code*). It previously read the raw
`OnboardingStore` benchmark and answered `(nil, 0)` on an absent key, while the session one tap
later arms from the factory, which floors an absent key to 8,000 steps
(`ConsequenceRecord.swift:80-98`, `OnboardingStore.swift:51`) and migrates first
(`FitnessGoalMigration`, `OnboardingStore.swift:491`). `SessionService.swift:1788` is the arming
call. **`ConsequenceRecord.swift` and `SessionService.swift` were read only — not one byte, not a
comment** (*verified-in-code*, and `git show --stat d300842` lists neither).

The `(nil, 0)` branch survives for the one case the factory itself declines — its `guard target > 0`
(`ConsequenceRecord.swift:98`). With every policy floor > 0 today (`OnboardingStore.swift:51-59`)
that is unreachable as the policy stands; the branch is kept because the API is Optional, documented
at the site, and **no string was minted for it**.

**`RedesignFitnessFlow.loadBenchmark` is `private` again** (`RedesignFitnessFlow.swift:122`): after
this change its only callers are `:25` and `:33`, both inside its own file (`grep` over `Tithe`,
`TitheTests`, `TitheWatch` — the only other hits are `RedesignFitnessFlowModel`'s own injected
closure parameter of the same name, which is a different symbol). *verified-in-code.*

**Tests.** The two implementation pins (`store.loadPrimaryGoalType()`, the `loadBenchmark` one) and
the pin asserting `movementPhrase(nil, 0)` was the correct render are gone. In their place,
`test_theStoredGoalAgreesWithTheGoalTheSessionWillArm`
(`TitheTests/RedesignSessionLoopFlowPinTests.swift:312`) asserts AGREEMENT, twice: (a) a member
seeded at 9,000 steps, (b) a member with the benchmark key removed — `storedGoal()` equals
`fromOnboarding()`'s primary in unit and target in both, the second is the policy floor, and the
rendered TITHE cell is `"8,000 steps"`, explicitly **not** `movementPhrase(nil, 0)`. The App-Group
session-record assertion is kept (the seed writes `exerciseMinutes` / 45 and the cell is neither).

**Mutant `fw-stored-nil`** — `storedGoal()` returns `(nil, 0)` unconditionally.
`fixwave-logs/mutants/fw-stored-nil.log:1215`:
`(fw-stored-nil) KILLED by test_theStoredGoalAgreesWithTheGoalTheSessionWillArm -> 8 assertion
failure(s)`, then `restored (byte-identical to the pre-mutation copy)` and `tree clean`.

## Items 1 and 5 — the pick compares against the path the chooser DISPLAYED

**What changed.** `SessionSetupView.shouldReSeedStake(from:to:)`
(`Tithe/Screens/SessionSetupView.swift:375-377`) is ruling S-9's rule as a pure static. The pick
action (`:448-452`) computes `let displayed = onboardingState.selectedMethod ?? .future` BEFORE the
write — the same default the chooser's `selected:` argument uses one screen up (`:427`) — then
`let picked = …`, the write, the haptic, and `if Self.shouldReSeedStake(from: displayed, to: picked)`.
With `selectedMethod == nil` the member is shown Future, and picking Future is no longer counted as
a change, so an uncommitted slider drag survives it. *verified-in-code.*

**Release.** The static sits outside every flag block and has **no caller on the shipped route** —
acceptable per the brief and stated here as required. The three `#if REDESIGN_ENABLED` sites and
their bare `#else`s are untouched (count pin still `== 3`; `RedesignFlagPinTests` still holds the
bare-`#else` rule). Byte evidence below.

**Tests.** `test_thePathPickReSeedsTheStakeOnlyWhenTheMethodActuallyChanged` (`:600`) is now the rule
over **every ordered pair** of `TitheMethod` (same → false, different → true) instead of a quotation
of the line that implements it. One source pin remains, in
`test_thePathPickComparesAgainstThePathTheChooserDisplayed` (`:619`): the pick computes `displayed`
with `?? .future`, the chooser draws the same default, the guard calls `shouldReSeedStake(`, and the
capture precedes the write.

**Mutants.**
- `fw-reseed-always` (the helper answers `true` for every pair) —
  `mutants/fw-reseed-always.log:1204`: `KILLED by
  test_thePathPickReSeedsTheStakeOnlyWhenTheMethodActuallyChanged -> 3 assertion failure(s)`. First
  attempt was a RUNNER FAILURE, correctly refused as a tooling result by the harness and re-run.
- `fw-wason-raw` (`?? .future` → `?? .cause`) — `mutants/fw-wason-raw.log:1196`: `KILLED by
  test_thePathPickComparesAgainstThePathTheChooserDisplayed -> 2 assertion failure(s)`.
  **Deviation, stated:** the brief describes this mutant as "drop the `?? .future`". Dropping it
  outright does not compile — `shouldReSeedStake` takes a non-optional — and a build failure is a
  tooling result, not a kill. The substitution breaks the SAME property in a form that compiles: the
  default the pick compares against is no longer the one the chooser displays, which is precisely
  the defect the raw optional had. The script says so at the mutant.

## Item 2 — the router pin is scoped to the construction

`XCTAssertFalse(router.contains("destinations:"))` scanned the whole of `DebugScreenRouter.swift`.
It now reads the balanced parenthesis range of the `CommitPathsScreen(` construction
(`…FlowPinTests.swift:466-470`). *verified-in-code*; covered by the green run.

## Item 3 — brace-balanced windows instead of byte budgets

One private helper, `balanced(_:from:open:close:)` (`…FlowPinTests.swift:39-62`), returns the text
between a needle's own opening delimiter and the one that closes it. Both `pickAction` pins use it
(`:562`, `:621`); the router pin uses its paren form. The `prefix(700)` / `prefix(500)` windows are
gone, so an added comment inside the closure can no longer fail a pin. *verified-in-code.*

## Item 4 — the verbatim Release-block assertion is deleted

Gone from `test_theTermsScreenPathPillOpensTheChooserUnderTheFlagOnly`; it pinned the shipped
route's whitespace, which is not a rule of this plan. Everything else in that test stands, including
the flag-site count `== 3`, with a comment naming where each real rule is pinned.

## Item 8 — register pass (docs only, last, dated 2026-09-18, `e0fcfce`)

Corrections are additive — no earlier sentence was deleted; FD-118 (a) is struck through, not
removed.
- `QA-FINDINGS-BUILD29.md` **F-20**: a second FIXED block naming `d300842`, why the fold-in was met
  (the floor-vs-"0 goal" mismatch, with the arming citation) and the live capture.
- **F-16** and **F-23**: each gains the third-door paragraph — `SessionSetupView`'s pick writes
  `.wellbeing`, `includesHealth` is onboarding-only (`RedesignOnboardingContainerView.swift:72`,
  *verified-in-code*), bounded by `SessionService.chooseFitnessEarnBack`
  (`SessionService.swift:1309-1380`, read: it refuses the lock on positive evidence of no read
  access and a tap beating the re-probe clears out), behavioural fix is the founder's.
- `FOUNDER-OPEN-DECISIONS.md`: **FD-118 (a)** closed by this wave; **(b)** marked still open and
  why; **FD-104** gains the four-copies sentence (`SessionSetupView.pathDestination`,
  `CommitPathsView.destinationText`, `CommitReviewView.setValueText`,
  `RedesignSessionLoopMapping.pathDestinations`) and that they already disagreed once; **FD-108**
  gains the third door and its bound.

**Item 7 was not mine** (routing the pill's "Apple Health" line through the mapping) and was not
touched: founder copy call, recorded as still open in FD-118 (b).

---

## Evidence

**Fixture `cmp`, BASE `d142314` (detached worktree `/tmp/tithe-base-fw`, own DerivedData, both
removed after the run) vs HEAD — `fixwave-logs/cmp.log:16-18`** (*verified-by-run*):

```
cmp sessionSetup-fixture: BASE == HEAD (byte-identical)
cmp commitPaths-fixture: BASE == HEAD (byte-identical)
cmp commitReview-fixture: BASE == HEAD (byte-identical)
```

Both builds `** BUILD SUCCEEDED **` (`base-build.log`, `head-build.log`). The seeded `sessionSetup`
capture is not a `cmp` gate (its "Ends <time>" row reads the live clock, rows 496-509pt — the plan's
corrected Global Constraint) and was not captured.

**Live capture — `fixwave-logs/shots-live/review-no-stored-goal-floor.png`.** Fresh install (app and
its container removed first), launched `-titheSeedSession sessionSetup` with
`TITHE_SESSION_PHASE=setup`, so `selectedMethod` is nil and no benchmark key exists. **What I see,
having opened it:** the terms screen drew `FUTURE ˅` / "Savings account" / `$25`; "Start reclaiming"
led to the `.paths` chooser, whose Fitness panel already read **"8,000 steps"** (not the "Apple
Health" fallback — the panels compose through the same chain); picking Fitness landed on the review,
which reads **TIME 20:00 to 22:00 · SHIELDED 0 apps · TITHE 8,000 steps · REDIRECTS TO Fitness**,
over "Nothing moves unless you end early." and SLIDE TO COMMIT. **TITHE states the policy floor in
native units. "0 goal" is gone from this route.** (The footnote's money language on a Fitness
session is F-21, untouched here.)

**Gates.** Focused set (the 20 lane classes, including `RedesignSessionLoopFlowPinTests`,
`RedesignFlagPinTests`, `CoreLoopCopyTests`, `HomeCopyPinTests`, `ObligationScreensPinTests`,
`OtherTabsPinTests`, `WorthyHabitsPinTests`): `step2-green.log:2914` — `Executed 350 tests, with 0
failures (0 unexpected)`. Full iOS suite, once, on an erased lane sim: `full.log:8508` — **`Executed
2416 tests, with 4 tests skipped and 0 failures (0 unexpected)`**, `exit=0`.

**Floor.** 2414 → 2416 in its own `chore(gate):` commit `26fe9d8`, with the arithmetic by name in
`scripts/ship-check-history.md` in the same commit: +`test_theStoredGoalAgreesWithTheGoalTheSessionWillArm`,
+`test_thePathPickComparesAgainstThePathTheChooserDisplayed`, **no test removed** (two were rewritten
in place and keep their names). `scripts/ship-check.sh` itself was NOT run this wave — *not-yet-checked*;
the Release build it performs would also exercise the new static on the shipped route, which is
argued from the code here, not from a Release compile.

**Mutant hygiene.** Three mutants, one file each, both substitution directions dry-run before a byte
was written, every log carrying its own `restored (byte-identical to the pre-mutation copy)` and
`tree clean (modified set == the run's own change set)` lines (teed by the harness). Tree clean
between runs; `git status` after each run showed only the wave's own four files.

## Concerns carried

1. `scripts/ship-check.sh` was not executed (above). The floor it reads is correct and measured; the
   PASS line is not in this directory.
2. The simulator produced three `test runner hung before establishing connection` failures in this
   wave (red, green, and mutant `fw-reseed-always`), each cleared by a shutdown/boot or an erase.
   Tooling, not results — but the lane sim is flaky today and a future run should expect re-runs.
3. `fw-wason-raw`'s substitution is not literally "drop the `?? .future`" (typed out above, with
   why).
4. The third door onto Fitness without a Health request (F-23 / FD-108) is recorded, not fixed —
   founder's call, and the session can still start unverifiable.
5. Nothing in this wave was walked on hardware; the founder deleted build 29 on 2026-09-18 (F-26).
