# Task 1 report — the review states the goal the member just chose (F-20, FD-107)

**Status:** complete, fix round 1 applied. **Commits:** `71725c2` (first pass), `fdf3dea` (fix
round 1, rulings S-4 and S-5). **BASE:** `2092cd4`; fix round 1 committed on top of `4ed334a`.
Tree clean at start and at finish of both rounds.

> **Fix round 1, 2026-09-17.** The review returned "needs fixes" on two findings — the App Group
> fallback was still reachable on a live route (S-4), and the byte-identity claims were prose with
> no `cmp` line behind them (S-5). Both are addressed below, and §6 concern 2 is corrected in
> place and dated. Everything the first pass established about the CHOSEN goal is unchanged; what
> changed is the FALLBACK's source and the evidence.

Every claim below is *verified-in-code* with a `file:line` on the committed tree unless it
carries another label.

---

## 1. What changed

| symbol | file:line | what it does |
|---|---|---|
| `SetupFlowModel.chosenGoal` | `Tithe/Screens/SetupFlowView.swift:30` | `@Published var chosenGoal: (type: FitnessGoalType, target: Double)?` — the goal the terms step chose, carried across the flow's three steps. |
| `SessionSetupView.onGoalChosen` | `Tithe/Screens/SessionSetupView.swift:54` | `var onGoalChosen: ((FitnessGoalType, Double) -> Void)?`, defaulting to nil. |
| the call in `beginSession` | `Tithe/Screens/SessionSetupView.swift:654-656` | `if isFitness { onGoalChosen?(fitnessUnit, currentFitnessTarget(for: fitnessUnit)) }`, placed after `persistStakeSelection()` (`:653`) and before the `if let onContinue` branch (`:658`). |
| the flow's `.setup` mount | `Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift:39-40` | `SessionSetupView(onContinue: { flow.advance() }, onGoalChosen: { flow.chosenGoal = ($0, $1) })`. |
| `RedesignSetupFlow.reviewGoal` | `Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift:109-114` | `static func reviewGoal(method:chosenGoal:) -> (type: FitnessGoalType?, target: Double)`. Guards on `method == .wellbeing`, prefers `chosenGoal`, else `storedGoal()`. **Fix round 1:** the `defaults:` parameter is gone with the App Group read it served. |
| `RedesignSetupFlow.storedGoal` | `Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift:124-129` | **New in fix round 1 (S-4).** The member's own durable goal: `OnboardingStore().loadPrimaryGoalType()` plus THAT unit's benchmark. `(nil, 0)` when no benchmark is stored. |
| `RedesignFitnessFlow.loadBenchmark` | `Tithe/Screens/Redesign/Integration/RedesignFitnessFlow.swift:121` | **Fix round 1:** de-privatised (one word) so `storedGoal` reuses the lane's existing unit -> benchmark-key mapping instead of becoming its fourth copy. Body unchanged. |
| `RedesignSetupFlow.reviewCells` | `Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift:81-92` | now reads `Self.reviewGoal(...)` instead of `SessionService.fitnessProgressSnapshot(AppGroup.defaults)` + `AppGroup.Keys.fitnessGoalType` inline. |

**Untouched, as the constraints require:** `ConsequenceRecord.swift` and the other money-path
files, `SessionService.swift`, `SessionPhase.swift`, `ShieldEnforcementService.swift`,
`Schema*.swift`. `SessionService.fitnessProgressSnapshot` is still the fallback's reader — it is
*called*, never edited (`RedesignSetupFlow.swift:110`).

**The Release route is unchanged.** The shipped `onContinue == nil` branch
(`SessionSetupView.swift:658-663`) is byte-identical to BASE; the new call sits ahead of it and
does nothing when nobody injects `onGoalChosen`, which is the shipped `HomeView` path
(`SessionSetupView()` at `SessionSetupView.swift:678`, `SetupFlowView.swift:75`).

**No new `#if REDESIGN_ENABLED` site.** The three edited files carry none; the count arithmetic
is unchanged and `RedesignFlagPinTests` passes.

**No member-facing string minted.** The TITHE row is still
`LedgerNarrative.movementPhrase(goalType:amount:)` (`Tithe/Models/LedgerNarrative.swift:1176`) via
`RedesignSessionLoopMapping.titheLabel` (`:90-95`) — the same formatter over a truthful figure.

## 2. How the goal travels from the terms screen to the review

1. The member drags the CL-9 slider on the terms screen. `activeValue`
   (`SessionSetupView.swift:169-171`) is the dragged value.
2. `Start reclaiming` → `beginSession()` (`:628`). It saves the duration (`:643`), then
   `persistStakeSelection()` (`:653`) writes the benchmark for the selected unit through
   `OnboardingStore` (`:608-622`).
3. **New:** on the Fitness path only, `onGoalChosen?(fitnessUnit, currentFitnessTarget(for: fitnessUnit))`
   (`:654-656`). `currentFitnessTarget` (`:182-189`) reads the benchmark back from
   `OnboardingStore`, so the value handed forward is exactly what step 2 just persisted — the
   ordering is load-bearing and is pinned.
4. `RedesignSetupFlow` writes it onto the model: `flow.chosenGoal = ($0, $1)`
   (`RedesignSetupFlow.swift:40`).
5. `onContinue` advances the model to `.paths`, then a pick advances to `.review`.
6. `reviewCells` (`:81`) calls `reviewGoal(method:chosenGoal:)`, which returns the chosen pair
   when the method is `.wellbeing` and a chosen goal exists, and `(nil, 0)` on Future or
   Philanthropy.
7. `RedesignSessionLoopMapping.reviewCells` formats it (`RedesignSessionLoopMapping.swift:101-109`).

**The fallback (fix round 1, ruling S-4).** A Fitness review reached WITHOUT a chosen goal reads
`storedGoal()`: the member's own primary unit and that unit's benchmark, the same `OnboardingStore`
pair the terms screen reads (`SessionSetupView.swift:182-189`) and writes (`:608-622`). The
session-record keys `AppGroup.Keys.fitnessGoalType` / `fitnessGoalTarget` are **no longer read by
this flow at all** — pinned by two `XCTAssertFalse`s on the file, not by a count.

That closes the live route the Task 1 review found: Future at the terms step hands nothing forward,
the `.paths` chooser then writes `selectedMethod = .wellbeing`
(`RedesignSetupFlow.swift:41-50`), and the review is reached with `chosenGoal == nil`. Before fix
round 1 that read the previous session's goal, or "0 goal" before a first session — F-20 on a
supported route. It now reads the member's own stored goal, and only reads nothing when the member
genuinely has no Fitness goal stored.

## 3. The pins and their mutants

Pins live in the existing session-loop pin class per ruling S-2:
`TitheTests/RedesignSessionLoopFlowPinTests.swift:201-306`. Fix round 1 renamed pin 1 (its
fallback half moved to the new pin 3), kept pin 2, and added pin 3.

**Pin 1 — `test_theReviewStatesTheGoalTheMemberJustChose` (`:208`).** A chosen `(.steps, 5_000)`
yields a TITHE cell of `"5,000 steps"`; it also asserts
`movementPhrase(goalType: nil, amount: 0) == "0 goal"`, which is what the device reported. Call-site
half (R-3-F3): the flow file contains `onGoalChosen: { flow.chosenGoal = ($0, $1) }` and
`chosenGoal: flow.chosenGoal`, and — fix round 1 — contains **neither** `AppGroup.Keys.fitnessGoalType`
**nor** `fitnessProgressSnapshot`. `SessionSetupView`'s `beginSession` tail matches a literal block
that puts the hand-off ahead of the unchanged shipped branch.

*Mutant (t1-chosen-read)* — `chosenGoal: flow.chosenGoal` → `chosenGoal: nil` in
`RedesignSetupFlow.swift`, i.e. the review stops reading the model.
**KILLED by `test_theReviewStatesTheGoalTheMemberJustChose`, 1 assertion failure.**
Log: `task-1-logs/mutants/t1-chosen-read.log`.

**Pin 2 — `test_theReviewReadsAFitnessGoalOnlyOnTheFitnessPath` (`:233`).** Gap Audit item 5. With
BOTH sources seeded (the store at 9,000 steps, the session record at steps/1,500) and a stale chosen
`(.steps, 5_000)`, `reviewGoal` returns `(nil, 0)` for `.future`, `.cause` and `nil`, and the TITHE
cell reads `"$25"`.

*Mutant (t1-method-guard)* — the `guard method == .wellbeing else { return (nil, 0) }` line removed.
**KILLED by `test_theReviewReadsAFitnessGoalOnlyOnTheFitnessPath`, 6 assertion failures.**
Log: `task-1-logs/mutants/t1-method-guard.log`.

**Pin 3 — `test_theReviewFallsBackToTheMembersOwnStoredGoalAndNeverToTheSessionRecord` (`:254`).**
New in fix round 1; it walks the exact route the review named. The store says **9,000 steps**, the
session record says **45 exercise minutes** — a different unit *and* a different figure, so neither
half can pass by coincidence. `reviewGoal(method: .wellbeing, chosenGoal: nil)` returns
`(.steps, 9_000)`, the cell reads `"9,000 steps"`, and an explicit `XCTAssertNotEqual` rules out
`"45 min"`. Then the benchmark is removed: the pair is `(nil, 0)` and the cell equals
`LedgerNarrative.movementPhrase(goalType: nil, amount: 0)` *computed*, never a literal — nothing is
minted (S-3). Source half: the flow contains `return Self.storedGoal()`,
`store.loadPrimaryGoalType()` and `RedesignFitnessFlow.loadBenchmark(from: store)(type)`.

*Mutant (t1-store-read)* — `return Self.storedGoal()` replaced by the old App Group read
(`FitnessGoalType(rawValue: AppGroup.defaults.string(forKey: AppGroup.Keys.fitnessGoalType) ?? "")`
plus `SessionService.fitnessProgressSnapshot(AppGroup.defaults).target`), i.e. F-20 reinstated.
**KILLED by `test_theReviewFallsBackToTheMembersOwnStoredGoalAndNeverToTheSessionRecord`, 8
assertion failures.** Log: `task-1-logs/mutants/t1-store-read.log`.

**Seeding note.** `OnboardingStore` reads `AppGroup.defaults` directly with no injectable suite
(`Tithe/Services/OnboardingStore.swift:181`, `:231-279`), so pins 2 and 3 seed the real App Group
through `seedGoalSources` (`:288`) and restore every key they touched in an `addTeardownBlock` —
the house pattern `OnboardingStoreTests` already uses. This is a deliberate deviation from the
coordinator's suggested `defaults: <fresh empty suite>`: with the App Group read gone there is no
suite left to inject, and seeding the real keys makes the negative assertion *stronger* — it proves
the keys the app actually writes are ignored, not that an unused parameter is.

All mutants ran through the house harness (`scratchpad/lane-tools/mutant-harness.sh`) from
`scratchpad/lane-tools/setupfix-task1-mutants.sh`: one file per mutant, dry-run both directions
first, revert by inverse substitution, and the harness's `verify` / `clean` lines teed into each log
— every one reads `restored (byte-identical to the pre-mutation copy)` and
`tree clean (modified set == the run's own change set)`. **Zero build failures.** Two tooling
results, honestly reported and not banked: `t1-chosen-read` was classified
`RUNNER FAILURE — the test runner hung before establishing connection` on its first run in each
round, and was re-run under the same harness and killed both times. Every log is kept.

**Step 1 red, stated precisely:** the first round's pins were written and run BEFORE the
implementation and failed *by compile error* (`type 'RedesignSetupFlow' has no member 'reviewGoal'`,
10 errors, `task-1-logs/step1-red.log`), not by assertion, because the symbols did not exist yet.
The assertion-level red is the mutant evidence above, which is the load-bearing proof.

## 4. `cmp` evidence and the live captures (ruling S-5)

**All `cmp` lines are in `task-1-logs/cmp.log`**, produced by
`scratchpad/lane-tools/setupfix-task1-cmp.sh`. It captures the three setup nodes by BOTH routes —
`-titheScreen <node>` (fixture) and `-titheSeedSession <node>` (seeded, through the real cover) —
from a given `.app`, so the same script captured BASE and HEAD and the two sets were compared.
The BASE `.app` was built from a **detached worktree at `2092cd4`** (`/tmp/tithe-base-t1`, its own
DerivedData `tithe-base-t1`), not reasoned about.

Per-route `cmp`, BASE vs HEAD — **5 of 6 byte-identical**:

| capture | result |
|---|---|
| `sessionSetup-fixture` | `BASE == HEAD (byte-identical)` |
| `sessionSetup-seeded` | **differs** — see below |
| `commitPaths-fixture` | `BASE == HEAD (byte-identical)` |
| `commitPaths-seeded` | `BASE == HEAD (byte-identical)` |
| `commitReview-fixture` | `BASE == HEAD (byte-identical)` |
| `commitReview-seeded` | `BASE == HEAD (byte-identical)` |

The two apparent divergences on the first HEAD capture were both isolated by capturing the **same
HEAD binary a second time** (`shots-head2`) and comparing HEAD vs HEAD2 — if a difference survives
that, it is not the change:

- **`commitReview-seeded`**: BASE vs HEAD showed **2 pixels, maxChannelSum 1, 0.0001%**, rows 805
  and 807pt (inside the slide-to-commit row). HEAD vs HEAD2 shows *the same 2 pixels at the same
  rows*, and BASE vs HEAD2 shows **0 pixels** and a clean `cmp` byte-identical. Sub-pixel capture
  jitter, not the change.
- **`sessionSetup-seeded`**: differs in **every** pairing including HEAD vs HEAD2 (same binary,
  minutes apart) — 397–461 pixels confined to rows 496–509pt, which is the `Ends <time>` row. The
  terms screen draws a live wall clock, so that capture is not byte-identical to *itself*; it
  cannot be made a byte-identity gate. Pixel counts for all three pairings are in `cmp.log`.

**A correction to the plan's Global Constraints, while I am here.** They list `sessionSetup` among
the fixture captures that `cmp` identical. The two ROUTES for that node differ by **96.29%** at BASE
as well as at HEAD (`cmp.log`, last block): the fixture route draws the router-only
`SessionSetupScreen`, which per FD-34 holds no state and no app picker, while the seeded route draws
the functional `SessionSetupView`. Fixture-route-vs-seeded-route byte-identity was never true for
`sessionSetup` and is not something this task broke. *Verified-in-code and in captures.*

**Live captures**, all in `task-1-logs/shots-live/` (and mirrored into `$DROP/build/shots/`):

| file | what it shows |
|---|---|
| `terms-fitness-goal-chosen.png` | the terms screen on Fitness, hero **11,627 steps**, `STEPS` pill, destination `Apple Health`. |
| `review-goal-chosen-on-terms.png` | the review reached from it: TITHE **`11,627 steps`**, REDIRECTS TO `Fitness`. The deliverable, native units. |
| `review-fallback-stored-goal.png` | **the S-4 route.** Relaunched seeded (method back to Future, session record rewritten to steps/**1,500**), Start reclaiming, then FITNESS picked on the chooser — so `chosenGoal == nil`. The review reads **`11,627 steps`**, the member's stored goal, *not* the record's 1,500. This is the finding-1 route, fixed, on the running app. |
| `review-fallback-no-terms-step.png` | the same route for a member with **no stored Fitness goal**: the cell reads `0 goal`. True (there is no goal), and no string was minted for it — see concern 2. |
| `prefix-*-71725c2.png` | the two pre-fix captures from the first round, kept for the record. |

`task-1-logs/` and `$DROP/` are both gitignored, as every lane log and capture is; the PNGs are
co-located with this report, not committed.

## 5. Test counts

`xcrun xcresulttool get test-results summary`, fix round 1 (the first round's numbers are
superseded):

- **Focused** (`setupfix-task1-focused.sh`, 16 classes: the session-loop pin classes,
  `MoneyPathDigestPinTests`, the setup/terms and core-loop classes, the flag and boundary pins) —
  `result Passed`, **totalTestCount 275, 275 passed, 0 failed, 0 skipped**. Bundle
  `task-1-logs/green3.xcresult`.
- **Full iOS suite**, erased lane sim `21BBED78-…` (`setupfix-task1-full.sh`) — `result Passed`,
  **totalTestCount 2406, 2402 passed, 0 failed, 4 skipped**. Bundle `task-1-logs/full2.xcresult`.

Floor arithmetic, for Task 4 to convert: the committed floor is 2402 (`a3df763`, which counts
`totalTestCount`). `41e682a` added `test_theShieldLogoImagesetIsNotEmpty` to `ShieldCopyTests.swift`
and did **not** bump the floor. So 2402 + 1 (that pre-existing pin) + 3 (this task: two pins in the
first round, one in fix round 1) = **2406**, matching the measurement exactly. *The +1 attribution
is verified-in-code* (`git show 41e682a -- TitheTests/ShieldCopyTests.swift` adds exactly one
`func test`).

One focused run and one full run in this round were lost to
`The test runner hung before establishing connection` (`green2.log`, and the first `t1-chosen-read`
mutant). Both were re-run on the same tree and passed; the failed logs are kept rather than deleted.

## 6. Concerns

1. **The floor is 4 behind, not 3.** Task 4 must bump 2402 → 2406 and should say in its own commit
   body that one of the four came from `41e682a`, not from this plan.

2. ~~**The fallback still exists and is still reachable.** … worth a founder decision alongside
   FD-104.~~
   **CORRECTED 2026-09-17, fix round 1 (ruling S-4).** The original wording called this route
   hypothetical and deferred it. It was neither. The `.paths` step runs *after* `.setup` and writes
   `onboardingState.selectedMethod` (`RedesignSetupFlow.swift:41-50`), so a member who is on Future
   at the terms step and picks Fitness on the chooser reaches the review with
   `method == .wellbeing, chosenGoal == nil` on a fully supported live route — and that was the App
   Group read, i.e. F-20 itself. My first-round report understated a shipped defect as a note.
   **Now:** the review does not read `AppGroup.Keys.fitnessGoalType` or `fitnessProgressSnapshot`
   at all (pinned by two `XCTAssertFalse`s and by mutant `t1-store-read`). The fallback is the
   member's own `OnboardingStore` goal, demonstrated live in `review-fallback-stored-goal.png`.
   **What remains, stated plainly:** a member with no stored Fitness goal who reaches the review by
   that route sees `0 goal` (`review-fallback-no-terms-step.png`). That is the same string F-20
   reported, reached for an honest reason — the member has no Fitness goal — and S-4 rules that it
   renders `movementPhrase(nil, 0)` rather than a new string. Making that screen say something
   better is a copy decision (a founder call, P-number, register), and Task 3's path pill is what
   will let such a member set a goal without leaving the terms step.

3. **`chosenGoal` does not survive the cover being dismissed.** It lives on the `@StateObject` flow
   model, so closing and reopening the setup cover starts it nil and the first review after
   reopening falls back until the member passes the terms step again. With the S-4 fallback that is
   now benign — it falls back to the member's own stored goal, not to a stale session record.
   *Verified-in-code* (`RedesignSetupFlow.swift:20`, `:27-33`).

4. **`storedGoal` reuses `RedesignFitnessFlow.loadBenchmark(from:)` by de-privatising it.** That is
   a cross-flow reference between two `Integration/` files. I chose it over a fourth copy of the
   unit → benchmark-key switch (the file's own comment counts three existing copies:
   `SessionSetupView.currentFitnessTarget(for:)`, `Screen11_FitnessConfig.hydrateFromStore()`, and
   that one). If a reviewer prefers the copy, it is a four-line revert. *Verified-in-code*
   (`RedesignFitnessFlow.swift:121`).

5. **The live capture required switching the path on the chooser**, because no debug seam puts the
   terms step on the Fitness path at step 0 (`SessionSeed.applyOnboarding` forces `.future` for the
   three setup nodes, `SessionSeed.swift:83-89`, and `OnboardingSeed.apply` needs
   `-titheSeedOnboarding`). I did not add a seam: adding a node would break the pinned
   `SessionSeed.nodes.count == 13`. If Task 2 or 3 wants a repeatable seeded Fitness terms capture,
   that seam is the thing to add, deliberately, with the count pin updated. *Verified-in-code.*

6. **`sessionSetup-seeded` can never be a byte-identity gate** — it draws a live wall clock and is
   not byte-identical to itself across two captures of the same binary (§4). If the plan's Global
   Constraints intend a gate there, it needs a frozen clock or a region mask. *Verified in
   captures* (`cmp.log`).

7. **Not-yet-checked:** whether the founder's own device state (a real first Fitness session) now
   reads the goal. The lane captures reproduce both branches with seeded values; neither has been
   walked on hardware.
