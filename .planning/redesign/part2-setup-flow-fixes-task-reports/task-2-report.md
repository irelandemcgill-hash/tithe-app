# Task 2 report — the panels name the member's own destinations (F-12)

**Commit** `be1718d`, on `redesign-2026-09`, on top of `6fb9056` (BASE).
**Status** DONE_WITH_CONCERNS — the work is complete and green; two concerns are in §7, the
load-bearing one being that the Future panel's *linked-account* arm has no live capture because
linking runs the Plaid rail.

Every claim below is labelled **verified-in-code** (a `file:line` I read), **verified-by-run** (a
log or capture in `task-2-logs/`), or **not-yet-checked**.

---

## 1. What changed

Three source files and one test file. No `#if REDESIGN_ENABLED` site was added or altered; no
money-path file was touched (the nine named in the dispatch are untouched — *verified-by-run*,
`MoneyPathDigestPinTests` is in the focused set and passed).

### `Tithe/Screens/Redesign/Integration/RedesignSessionLoopMapping.swift`

- `:52-55` — `Copy.fitnessDestinationFallback = "Apple Health"` and
  `Copy.causeDestinationFallback = "your chosen cause"`. Both are the *shipped* terms screen's own
  literals (`SessionSetupView.swift:144`, `:146` — *verified-in-code*), named here rather than
  minted. Ruling S-3.
- `:115-144` — `pathDestinations(linkedDestinationName:destinationLabel:goalType:goalTarget:charityName:)
  -> [RedesignOnboardingPath: String]`, a pure function:
  - `.future` = `linkedDestinationName ?? destinationLabel` (`:139`)
  - `.fitness` = `goalType.map { LedgerNarrative.movementPhrase(goalType: $0, amount: goalTarget) }
    ?? Copy.fitnessDestinationFallback` (`:140-141`) — **a nil goal type takes the fallback, never
    `movementPhrase(nil, 0)`'s "0 goal"** (ruling S-6)
  - `.philanthropy` = `charityName ?? Copy.causeDestinationFallback` (`:142`)

  It does not trim whitespace, deliberately: the shipped source it mirrors
  (`SessionSetupView.swift:141-147`) does not trim either, and a second cleaning rule here would be
  a behaviour this task invented. *(The sibling `confirmDestination` at `:246` does trim; that is
  its own shipped rule for a different surface, left alone.)*

### `Tithe/Screens/Redesign/CommitFlowSessionScreens.swift`

- `:47-51` — `CommitPathsScreen` gains `var destinations: [RedesignOnboardingPath: String]? = nil`,
  between `selected` and `backAction`, so every existing call site still type-checks by position.
- `:53-59` — `func destination(for path:) -> String { destinations?[path] ?? Copy.destination(for: path) }`.
  Extracted as a named method rather than left inline so the rule is assertable from a test without
  rendering the view.
- `:101` — the panel loop draws `destination(for: path)` in place of `Copy.destination(for: path)`.
- `Copy.destination(for:)` (`:126`) is unchanged and still pinned by
  `SessionLoopPinTests:527-530`. The node's own three lines remain the no-destinations answer.

### `Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift`

- `:45` — the live `.paths` mount passes `destinations: pathDestinations`.
- `:83-100` — `private var pathDestinations`, which composes the goal from **the review's own source
  chain** (ruling S-6): `flow.chosenGoal` if the member set one on the terms step, else
  `Self.storedGoal()` (`:92`), then hands the five shipped reads to the mapping (`:94-99`):
  `onboardingState.linkedDestinationAccount?.displayName`,
  `onboardingState.destinationType.accountLabel`, the goal type and target, and
  `onboardingState.selectedCharity?.name`.

  It is **not** gated on the current method, unlike `reviewGoal` (`:118`): a chooser panel names its
  own path's destination whichever path is currently selected. The "no goal" case therefore reaches
  the panel as `(nil, 0)` and takes the "Apple Health" fallback, exactly as S-6 requires.
  *verified-in-code*, and *verified-by-run* by the mutant `t2-goal-fallback` below.

- `Tithe/Debug/DebugScreenRouter.swift:611` is **unchanged** — the fixture route passes no
  destinations, which is what keeps the `commitPaths` capture byte-identical. *verified-in-code*
  and pinned (§2, pin 3).

## 2. The pins, and the call site each one guards

All four are in the existing session-loop pin class
`TitheTests/RedesignSessionLoopFlowPinTests.swift` (ruling S-2). Written **before** the
implementation and run red: `task-2-logs/step1-red.log`, 20 compile errors of the form
`type 'RedesignSessionLoopMapping' has no member 'pathDestinations'` — red by compile error, not by
assertion, because the symbols did not yet exist. The assertion-level red is the mutant evidence in
§3, which is the load-bearing proof. *verified-by-run*.

| pin | line | the call site / rule it guards |
|---|---|---|
| `test_thePathPanelsNameTheMembersOwnDestinations` | `:333` | `pathDestinations`' three value arms (`RedesignSessionLoopMapping.swift:139-142`). Asserts the member's linked-account name, the goal in native units, and the charity come out, and that **no** path's value equals `CommitPathsScreen.Copy.destination(for:)` — the prototype line. |
| `test_thePathDestinationsFallBackOnlyToTheShippedFallbacks` | `:356` | The three fallback arms. Asserts the account label, "Apple Health", "your chosen cause", that the Fitness fallback is **not** `movementPhrase(nil, 0)` (ruling S-6), and that both fallback constants hold the shipped strings. |
| `test_theLivePathsMountPassesTheMembersOwnDestinationsAndTheFixtureRouteDoesNot` | `:383` | The **call sites** (R-3-F3): `RedesignSetupFlow.swift:45` passes `destinations: pathDestinations`; `:91-99` reads the five shipped sources; `:92` is the S-6 goal chain verbatim; and `DebugScreenRouter.swift:611` passes nothing (`XCTAssertFalse(router.contains("destinations:"))`). |
| `test_theChooserDrawsTheNodeLiteralOnlyWhereTheMemberHasNoDestination` | `:400` | `CommitFlowSessionScreens.swift:57-59`. A live mount's three values are drawn and none equals the node literal; a `nil`-destinations mount (the fixture route) draws the node literal for every path, which is why the fixture capture cannot move. |

## 3. Mutants — one per pin, four of four killed by the named pin's assertion

Harness `scratchpad/lane-tools/mutant-harness.sh`, driver
`scratchpad/lane-tools/setupfix-task2-mutants.sh`. Both substitution directions dry-run in memory
before a byte is written; the revert is the inverse substitution; the tree is checked between
mutants. All four logs carry `restored (byte-identical to the pre-mutation copy)` and
`tree clean (modified set == the run's own change set)`. **Zero build failures, zero runner
failures.** *verified-by-run*.

| mutant | file mutated | what it breaks | log | killed by |
|---|---|---|---|---|
| `t2-future-source` | `RedesignSessionLoopMapping.swift` | `.future` stops reading the linked account: everyone reads the generic type label | `task-2-logs/mutants/t2-future-source.log` | `test_thePathPanelsNameTheMembersOwnDestinations` → **1** assertion failure |
| `t2-goal-fallback` | `RedesignSessionLoopMapping.swift` | ruling S-6 undone — no goal treated as a zero goal, so the panel reads "0 goal" | `task-2-logs/mutants/t2-goal-fallback.log` | `test_thePathDestinationsFallBackOnlyToTheShippedFallbacks` → **2** assertion failures |
| `t2-mount-destinations` | `RedesignSetupFlow.swift` | the live mount drops the argument — F-12 exactly as the device pass found it | `task-2-logs/mutants/t2-mount-destinations.log` | `test_theLivePathsMountPassesTheMembersOwnDestinationsAndTheFixtureRouteDoesNot` → **1** assertion failure |
| `t2-literal-wins` | `CommitFlowSessionScreens.swift` | the screen ignores what the mount passed and always draws the node literal | `task-2-logs/mutants/t2-literal-wins.log` | `test_theChooserDrawsTheNodeLiteralOnlyWhereTheMemberHasNoDestination` → **6** assertion failures |

**A deviation from the brief's wording, stated plainly.** Step 3 names the fourth mutant as "swap
the `??` order". A literal swap does not type-check: the right operand `Copy.destination(for: path)`
is non-optional, so `Copy.destination(for: path) ?? destinations?[path]` is not valid Swift. The
swap's *observable effect* is that the literal always wins, and that is what `t2-literal-wins`
substitutes in. Noted in the driver script's own comment for the next reader. *verified-by-run* —
the mutant compiled and was killed by assertion, not by a build failure.

## 4. `cmp` evidence

**All `cmp` lines are in `task-2-logs/cmp.log`**, produced by
`scratchpad/lane-tools/setupfix-task2-cmp.sh` (the Task 1 script, narrowed to the `commitPaths`
node). BASE is a **detached worktree at `6fb9056`** (`/tmp/tithe-base-t2`, its own DerivedData
`tithe-base-t2`, build log `task-2-logs/base-build.log`, `** BUILD SUCCEEDED **`), built and
captured with the same launch mechanics and the same status-bar override as HEAD
(`task-2-logs/head-build.log`). The worktree and its DerivedData were removed after the run.

| capture | result |
|---|---|
| `commitPaths-fixture` | **`BASE == HEAD (byte-identical)`** — the gate |
| `commitPaths-seeded` | `*** BASE DIFFERS FROM HEAD ***`, first differing byte at char 1194296 |

The seeded difference **is the change**, not a regression: at BASE the fixture and seeded routes of
this node were byte-identical to each other (`cmp commitPaths: fixture route == seeded route`,
first block of `cmp.log`) because both drew the node's `pathData`; at HEAD the seeded route goes
through the live mount and draws the member's own lines. Quantified with
`scratchpad/lane-tools/exactdiff.mjs` (appended to `cmp.log`):

```
commitPaths-seeded.png exactDiffPixels=18547 maxChannelSum=504 pct=0.5865%
  rows(pt): 325-339, 578-592, 832-841
```

Three bands, one per panel, each on that panel's second line — and nothing else on the screen
moved. *verified-by-run*.

A single capture per binary was taken; no re-capture was needed, and no pair of captures of one
binary disagreed, so nothing here is a sub-pixel-jitter case.

## 5. Live captures — `task-2-logs/shots-live/`

Driven on the lane simulator `21BBED78-…` against the HEAD build. Member state was seeded by
writing the App Group container plist directly
(`tithe.onboarding.stepsBenchmark = 9000`, `tithe.onboarding.fitnessPrimaryType = steps`,
`tithe.donation.selectedCharity` = the encoded curated `Charity`) and restarting the simulator so
`cfprefsd` reloaded it. **No money movement was executed or simulated**, and no store file was
edited — the seed writes member *preferences*, the same keys `OnboardingStore` and `DonationStore`
write themselves. *verified-by-run*.

| file | what it shows |
|---|---|
| `paths-stored-goal-and-charity.png` | The chooser reached with **no goal chosen on the terms step**: FUTURE **`Savings account`**, FITNESS **`9,000 steps`**, PHILANTHROPY **`Doctors Without Borders`**. The App Group's session record held `tithe.fitness.targetGoal = 1500` at that moment (written by `SessionSeed.applyOnboarding`, `SessionSeed.swift:116-117`) and **1,500 is nowhere on the screen** — the fallback is the member's own stored goal, not the record's. Ruling S-6's second arm, live. |
| `paths-through-the-real-terms-step.png` | The same three lines reached by pressing **Start reclaiming** on the real terms cover rather than by a seed — the live route, not a router fixture. |
| `review-agrees-with-the-fitness-panel.png` | FITNESS picked on that chooser: the review states TITHE **`9,000 steps`**, REDIRECTS TO `Fitness`. The panel and the review name the **same** goal, which is what ruling S-6 exists to guarantee (and Task 1's fix, still holding). |
| `terms-fitness-goal-chosen-17185.png` | Back on the terms step, now on FITNESS, stake moved to **17,185 steps**. |
| `paths-goal-just-chosen.png` | The chooser reached straight from that terms step: FITNESS reads **`17,185 steps`** — the goal the member *just chose*, with the panel now selected. Ruling S-6's first arm, live. |

`task-2-logs/` is gitignored, as every lane log and capture is; the PNGs sit beside this report and
are not committed.

## 6. Test counts

`xcrun xcresulttool get test-results summary`:

- **Focused** (`setupfix-task2-focused.sh`, the same 16 classes Task 1 used) — `result Passed`,
  **totalTestCount 279, 279 passed, 0 failed, 0 skipped**. Bundle `task-2-logs/focused.xcresult`.
- **Full iOS suite**, erased lane sim (`setupfix-task2-full.sh`) — `result Passed`,
  **totalTestCount 2410, 2406 passed, 0 failed, 4 skipped**. Bundle `task-2-logs/full.xcresult`.

Floor arithmetic: Task 1 measured 2406 total / 2402 passed. This task adds exactly four `func test`
to `RedesignSessionLoopFlowPinTests`, and 2406 + 4 = **2410**, matching the measurement. The
committed floor remains 2402 and is now **8 behind** — see concern 1. *verified-by-run*.

## 7. Concerns

1. **The floor is now 8 behind, not 4.** Task 1's report asked Task 4 to bump 2402 → 2406 (3 from
   Task 1, 1 pre-existing from `41e682a`). With this task's four pins the number to bump to is
   **2410**. Task 4 should say in its commit body that one of the eight came from `41e682a`, three
   from Task 1 and four from here.

2. **The Future panel's linked-account arm has no live capture.** Every live capture above shows
   `Savings account` — the shipped `DestinationType.accountLabel` fallback — because the simulator
   has no linked destination account. `LinkedAccountStore.loadDestination()` reads the **Keychain**
   (`LinkedAccountStore.swift:39-41`, *verified-in-code*); there is no App Group route to seed it,
   and the only ways to populate it are the Plaid link flow or a new DEBUG seam that writes a
   fabricated bank account into a money-path store. Both are outside the money-path gate, so I did
   neither. That arm is therefore **verified-in-code plus verified-by-run at unit level only** —
   pin `test_thePathPanelsNameTheMembersOwnDestinations` asserts it and mutant `t2-future-source`
   kills the defect — and **not-yet-checked on a running app**. If the founder wants it seen, the
   cheapest honest route is the device, where an account is already linked; a seam for it should be
   staged as a proposal, not written by an agent.

3. **`pathDestinations` does not trim whitespace** (§1). A linked account whose display name is
   blank-but-present, or a charity named `" "`, would draw an empty line rather than the fallback.
   The shipped source behaves identically, so this task did not change behaviour — but the sibling
   `confirmDestination` (`:246-256`) *does* trim, so the lane now has two rules in one file. Worth a
   founder or reviewer decision; not something to unify inside a truth-fix task.

## 8. Self-review against the brief and the dispatch constraints

| requirement | status |
|---|---|
| Step 1 — `pathDestinations(…)` with the three arms and the shipped fallbacks; expect red | done; red is `step1-red.log` (compile-error red, stated as such) |
| Step 2 — `destinations` on `CommitPathsScreen`, drawn as `destinations?[path] ?? Copy.destination`, passed at `RedesignSetupFlow.swift:45`, router passes nothing | done, all four sites pinned |
| Step 3 — call-site pin + mutant; literal pin + mutant | done; the `??`-swap mutant's formulation deviates and is explained in §3 |
| Step 4 — `commitPaths` fixture `cmp` identical; live capture with the founder's state shape | fixture `cmp` identical; live captures show the goal (both arms) and the charity — **the linked savings account is concern 2** |
| Step 5 — commit with the brief's message | `be1718d`, message verbatim, `Co-Authored-By: Claude Fable 5.1` |
| Ruling S-2 — pins in `RedesignSessionLoopFlowPinTests.swift` | yes, all four |
| Ruling S-3 — no new member-facing string | yes; the only two literals added are the terms screen's own, and the pin asserts their values |
| Ruling S-6 — the review's source chain, `(nil, 0)` is "no goal" | yes (`RedesignSetupFlow.swift:92`, `RedesignSessionLoopMapping.swift:140-141`), pinned and mutated |
| Money-path gate — nine files untouched, `LinkedAccountStore` read only | yes; `git show --stat be1718d` lists four files, none of them money-path; the only money-path contact is reading `linkedDestinationAccount?.displayName` |
| `SessionService` / `SessionPhase` / `ShieldEnforcementService` / `Schema*` / `TitheMigrationPlan` untouched | yes |
| Every `#if REDESIGN_ENABLED` keeps a bare `#else` | no flag site was added or edited |
| Mutant rule — one per pin, one file per mutant, tree clean, verify/clean teed | yes, four logs |
| Never push / reset / stash / clean / `checkout --` | none used; the BASE worktree was added detached and removed with `git worktree remove` |
| One writer per branch | **one code writer, but not one committer** — see the note below |

**A commit landed on the branch mid-run.** `002f337` (*docs: FD-111 ruled by the founder …*,
Ireland McGill, 07:34 today) arrived between my BASE capture and my commit, so `be1718d`'s parent is
`002f337`, not `6fb9056`. It changes **only** `.planning/FOUNDER-OPEN-DECISIONS.md` and
`.planning/SPEC-DELTA-REGISTER-2026-08-11.md` — no Swift, so the app source at `002f337` is
byte-identical to `6fb9056` and the BASE-vs-HEAD `cmp` in §4 is unaffected
(*verified-by-run*, `git show --stat 002f337`). I read the ruling: it is FD-111, Home around a
session (threshold, absorb, rows, empty, ink, rule) plus FD-112's overlap-at-setup edge. **It does
not touch the `.paths` chooser or any destination line**, so nothing in this task conflicts with it.
*verified-in-code.*

**What I did not do:** no subagents, no reviewer, no deploy, no push. The design linter and the
accessibility pins were exercised only insofar as they sit in the full suite (`RedesignTokenPinTests`,
`RedesignCorpusAccessibilityTests` — both passed); I did not run a separate a11y sweep, since the
change adds no view, no control and no new string, only a different value in an existing
`TithePathPanel` label.
