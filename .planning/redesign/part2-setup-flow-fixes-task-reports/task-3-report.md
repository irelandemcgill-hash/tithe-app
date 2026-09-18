# Task 3 report — the terms screen's path pill opens the path chooser (F-16)

**Commits** `14d59b1` (the task) and `67883b5` (**fix round 1**), on `redesign-2026-09`. BASE for
every capture is `6c8ca87`; the controller landed six docs-only commits under `.planning/` around
both, so `14d59b1`'s parent is `46da861` and `67883b5`'s is `deb8b30`.
**Status** DONE_WITH_CONCERNS — the work is complete and green; the concerns are in §10, the
load-bearing one being that the brief's own tap-target recipe (`contentShape` outside the frame)
does not work in SwiftUI and had to be replaced with a layout-neutral one that overlaps the hero.

> **FIX ROUND 1 (`67883b5`)** closed both Important findings. Ruling **S-8**: the hero figure's
> `.allowsHitTesting(false)` is now inside `#if REDESIGN_ENABLED` with a bare `#else`, so the
> Release route compiles exactly what it shipped — flag sites in this file **2 → 3** (§8). Ruling
> **S-9**: the pick re-seeds the stake **only when the method actually changed**, so re-picking the
> path the member is already on no longer throws away a stake they had dragged and not committed —
> new pin, new mutant, and a live measurement (§6, captures `06`/`07`). Every number below is from
> the fix-round-1 run unless it says otherwise.

Every claim below is labelled **verified-in-code** (a `file:line` I read), **verified-by-run** (a
log, a capture or a measurement in `task-3-logs/`), or **not-yet-checked**.

---

## 1. What changed

Two source files and one test file across the two commits — `14d59b1` touched
`SessionSetupView.swift`, `RedesignSetupFlow.swift` and the pin file; `67883b5` (fix round 1)
touched `SessionSetupView.swift` and the pin file. No money-path file was touched — the nine named
in the dispatch are untouched, and `SessionService` / `SessionPhase` / `ShieldEnforcementService` /
`Schema*` / `TitheMigrationPlan` / `QuizViewModel` / `HabitRecommendationEngine` are untouched
(*verified-by-run*: `git show --stat` on both commits; `MoneyPathDigestPinTests` is in the focused
set and passed). Line numbers below are HEAD's.

### `Tithe/Screens/SessionSetupView.swift`

| symbol | line | what it is |
|---|---|---|
| `showPathChooser` | `:81-84` | **Flag site 1.** `@State private var showPathChooser: Bool = false` under `#if REDESIGN_ENABLED` with a bare, empty `#else` — Release compiles no state at all. |
| `pathPillRow(label:)` | `:167-178` | The pill's own group (name + the node's 13pt `chevron.down`, gap 7), lifted out of `headerBlock` unchanged. **Static, and taking its label**, so the tap-target pin can measure the real row without standing the screen up. |
| `pathPillHitGrowth` | `:194` | `CGFloat = 32`. The measured row is 13.33pt; 13.33 + 32 = **45.33pt**. 32 rather than the exact 30.67 floor so a nudge in glyph metrics cannot put it back under 44. |
| `pathDestinationLine` | `:197-202` | The right half of the pill row, extracted so both flag branches draw one definition of it. |
| `seedStakeForCurrentPath()` | `:359-364` | The two lines `loadStateOnAppear` used to run inline (`:300-303` at BASE) — read the stored unit, seed the fraction. `loadStateOnAppear` still calls it (`:348`); the pick calls it too. |
| the pill | `:397-446` | **Flag site 2.** The `#if` branch: a `Button` whose action sets `showPathChooser = true`, the `.fullScreenCover`, the destination line with the matching padding, and `heroSection.padding(.top, 14 - Self.pathPillHitGrowth)`. The bare `#else` branch (`:438-446`) is today's row and today's `heroSection.padding(.top, 14)`, verbatim. |
| the cover | `:412-431` | `CommitPathsScreen(selected: RedesignPathMapping.path(for: onboardingState.selectedMethod ?? .future), destinations: RedesignSetupFlow.pathDestinations(…), backAction: { showPathChooser = false }, pickAction: …)`. The brief writes `$0.titheMethod`; no such member exists — the shipped mapping is `RedesignPathMapping.method(for:)`, which is what the `.paths` step uses (`RedesignSetupFlow.swift:49` at BASE) and what this uses. *verified-in-code.* |
| the pick | `:424-434` | Capture the method, write it, `TitheHaptics.selection()`, **`if wasOn != onboardingState.selectedMethod { seedStakeForCurrentPath() }`** (ruling S-9, fix round 1), `showPathChooser = false`. |
| the a11y label | `:411` | `.accessibilityLabel("\(pathShortLabel), change path")` — see §5. |
| the hero figure | `:483-494` | **Flag site 3** (ruling S-8, fix round 1): `.allowsHitTesting(false)` as a postfix member-chain `#if REDESIGN_ENABLED` with a bare `#else`, under a comment naming the pill it protects. Load-bearing; see §4. |

The pill's `chosenGoal` argument (`:420`) is `isFitness ? (type: fitnessUnit, target: activeValue) : nil`
— the goal the member has **on screen right now**, so the Fitness panel and the hero above it can
never state different figures. Off the Fitness path it hands nothing over and the chain falls back
to the member's own store (ruling S-6). *verified-by-run*: capture `02b`, §6.

### `Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift`

The dispatch's instruction not to write a third copy of the goal chain, discharged:

- `:99-111` — `static func pathDestinations(onboardingState:chosenGoal:)`. The body is Task 2's,
  moved off the instance property so both doors into the chooser compose the panels identically.
- `:92` — the instance `pathDestinations` is now `Self.pathDestinations(onboardingState: onboardingState, chosenGoal: flow.chosenGoal)`.
- `:114-117` — `static func chosenElseStoredGoal(_:)`: the chosen goal, else `storedGoal()`.
- `:150` — `reviewGoal` composes through it, so the chain that Task 2 wrote **twice** is now written
  **once** and read from three places. *verified-in-code*, and pinned: the file contains
  `Self.storedGoal()` exactly once (§2).

## 2. The pins, and the call site each one guards

All in `TitheTests/RedesignSessionLoopFlowPinTests.swift` (ruling S-2). Four new, one amended.

| pin | line | the call site / rule it guards |
|---|---|---|
| `test_theTermsScreenPathPillOpensTheChooserUnderTheFlagOnly` | `:440` | `SessionSetupView.swift:397-446`. The Button and its action, the cover bound to the state, the four `CommitPathsScreen` arguments, the a11y label against the node's own, that the state and the pill both sit inside `#if REDESIGN_ENABLED`, the **flag-site count 3** (2 at the task, 3 after ruling S-8), and that the `#else` branch is today's row and today's hero inset character-for-character. |
| `test_thePathPickWritesTheMembersMethodAndReSeedsTheStake` | `:503` | `SessionSetupView.swift:424-434`. The method write, the haptic, the re-seed, the close, and that the pick names `sessionService` nowhere. Plus: `seedStakeForCurrentPath()` appears three times (declaration, `loadStateOnAppear`, the pick) and `stakeFraction = initialStakeFraction()` exactly once — one seed, not a copy. Plus the mapping's three path→method pairs. **WHAT** it does; *when* is the sibling below. |
| `test_thePathPickReSeedsTheStakeOnlyWhenTheMethodActuallyChanged` | `:530` | **New, fix round 1 (ruling S-9).** `SessionSetupView.swift:429-432`. The capture-before-write, the guarded re-seed verbatim, and their **order** (captured before the write, compared after it). Re-asserts the one-seed counts so the guard cannot be "fixed" by adding a second seed elsewhere, and asserts through the shipped mapping that re-picking the path the member is on cannot change the method — which is why the guard is on the method and not on the path argument. |
| `test_thePathPillsTapTargetClearsFortyFourPointsWithoutReachingTheExitControl` | `:577` | `SessionSetupView.swift:401-402`, `:434`, `:437`, `:483-494`, and the exit control at `:359-364`. **Measures** the drawn row through `UIHostingController.sizeThatFits` and asserts `drawn + growth >= 44`; asserts the growth is a real bottom padding, is *not* handed back by a negative one, never grows upward, that the destination line takes the same padding and the hero gives it back, that the figure row declines hits (and not the slider), **that the declining sits inside a `REDESIGN_ENABLED` block** (ruling S-8, fix round 1), and that Close keeps its `44x44` frame and its 12pt lead. |
| `test_theLivePathsMountPassesTheMembersOwnDestinationsAndTheFixtureRouteDoesNot` | `:383` | **Amended, not weakened.** Task 2 asserted the goal chain as one inline expression; that expression is now the shared helper, so the pin asserts the new call, the chain inside `chosenElseStoredGoal`, that `Self.storedGoal()` appears exactly **once** in the file, and that `reviewGoal` composes through it. Its other assertions are untouched. |

**Step 1 was red by assertion**, not by compile error: `task-3-logs/step1-red.log`, **9 assertion
failures** across the two source-level pins written before the code, e.g.

```
error: -[TitheTests.RedesignSessionLoopFlowPinTests test_theTermsScreenPathPillOpensTheChooserUnderTheFlagOnly] : XCTAssertTrue failed - the pill is a button, not a static row with a decorative chevron
error: -[TitheTests.RedesignSessionLoopFlowPinTests test_thePathPickWritesTheMembersMethodAndReSeedsTheStake] : failed - no pickAction
```

(The first attempt at that run ended `The test runner hung before establishing connection` — a
tooling result, re-run, not banked. *verified-by-run*.)

**Fix round 1's pin was red by assertion too**, written before the guard:
`task-3-logs/fix1-step1-red.log`, **3 assertion failures**, e.g.

```
error: -[TitheTests.RedesignSessionLoopFlowPinTests test_thePathPickReSeedsTheStakeOnlyWhenTheMethodActuallyChanged] : XCTAssertTrue failed - the re-seed runs only when the method actually changed (ruling S-9)
```

Green after the change: `task-3-logs/fix1-step2-green.log`, `Executed 26 tests, with 0 failures`
(the pin class plus `RedesignFlagPinTests`, which is what proves the new flag site's bare `#else`).

## 3. Mutants — one per pin, four of four killed by the named pin's assertion

Harness `scratchpad/lane-tools/mutant-harness.sh`, driver
`scratchpad/lane-tools/setupfix-task3-mutants.sh`. Both substitution directions dry-run in memory
before a byte is written; the revert is the inverse substitution; the tree is checked between
mutants. **Zero build failures, zero runner failures.** *verified-by-run*.

| mutant | what it breaks | log | killed by |
|---|---|---|---|
| `t3-no-cover` | the cover is bound to `.constant(false)` — the pill is a button whose tap does nothing, F-16 exactly as the device pass found it, now with a press animation | `task-3-logs/mutants/t3-no-cover.log` | `test_theTermsScreenPathPillOpensTheChooserUnderTheFlagOnly` → **1** assertion failure, `XCTAssertTrue failed - its action presents the chooser` |
| `t3-pick-no-write` | the pick stops writing `selectedMethod`: the chooser opens, the panels highlight, and the terms screen is on the path it was already on | `task-3-logs/mutants/t3-pick-no-write.log` | `test_thePathPickWritesTheMembersMethodAndReSeedsTheStake` → **1**, `XCTAssertTrue failed - the pick writes the member's method, the same write the '.paths' step makes` |
| `t3-hit-growth` | `pathPillHitGrowth = 0` — the target goes back to the 13.33pt drawn row, under the 44pt exit control | `task-3-logs/mutants/t3-hit-growth.log` | `test_thePathPillsTapTargetClearsFortyFourPointsWithoutReachingTheExitControl` → **1**, `XCTAssertGreaterThanOrEqual failed: ("13.333333333333332") is less than ("44.0")` |
| `t3-reseed-unguarded` *(fix round 1)* | the guard comes off — every pick re-seeds, so the member who dragged $25 to $95 and re-picked the path they were on lands back at $25 | `task-3-logs/mutants/t3-reseed-unguarded.log` | `test_thePathPickReSeedsTheStakeOnlyWhenTheMethodActuallyChanged` → **2**, `XCTAssertTrue failed - the re-seed runs only when the method actually changed (ruling S-9)` |

Each log carries `restored (byte-identical to the pre-mutation copy)` and
`tree clean (modified set == the run's own change set)`. Driver transcript:
`task-3-logs/mutants/driver.log` — **all four re-run start to finish against the fix-round-1
source**, so no kill above is banked from an earlier tree.

**A deviation from the brief's wording, stated plainly.** Step 3 says "remove the presentation".
Deleting the `.fullScreenCover` modifier leaves `showPathChooser` written and never read, which is
the same observable effect reached by a much larger edit; `t3-no-cover` substitutes the smaller one
with that identical effect (the cover can never present). Said so in the driver's own comment.

**An interruption, disclosed.** I stopped the driver mid-run once (to fix a pin assertion) and it
left `t3-no-cover` applied. I reverted it with the harness's own inverse substitution and confirmed
`byte-identical to the harness's pre-mutation copy` before continuing; every mutant above was then
re-run start to finish against the final source. *verified-by-run*.

## 4. The tap target — the measurements, and why the brief's recipe does not work

**The frames.** *Provenance, stated plainly: no log carries these numbers.* The pill row's height
(13.33pt) is **verified-by-run** — the pin measures it and prints it into every run that includes
the class (`task-3-logs/full.log`: `F-16 pill row measured: 130.66666666666666 x 13.333333333333332pt`).
Every **other** number in the table is **derived**: glyph extents read off
`task-3-logs/shots-live/01-terms-before-tap.png` (402x874pt at 3x, so pixel ÷ 3) combined with the
layout constants in the source — the exit control's `.frame(width: 44, height: 44)` and
`.padding(.leading, 12)` inside the header's 24pt gutter, and the header `VStack`'s `spacing: 0`.
Treat them as arithmetic, not measurement. What *is* measured, on the running app, is the pair of
taps below, which is the claim that matters.

| frame | x (pt) | y (pt) | height |
|---|---|---|---|
| exit control's hit frame (`.frame(width: 44, height: 44)`, `.padding(.leading, 12)` inside the header's 24pt gutter) | 36 → 80 | 63.2 → 107.2 | 44 |
| the `xmark` glyph inside it | 51.6 → 64.6 | 78.7 → 91.7 | ~13 |
| the pill row at BASE | 24 → 154.7 | 107.2 → 120.5 | **13.33** (measured by the pin: `F-16 pill row measured: 130.66666666666666 x 13.333333333333332pt`) |
| the pill's hit frame at HEAD | 24 → 154.7 | 109.0 → 154.4 | **45.33** |

The header `VStack` has `spacing: 0`, so the exit control's frame ends **exactly** where the pill
row begins: there is no room above, and growth upward would take points from Close. It grows
downward. The two frames do not overlap — 63.2→107.2 against 109.0→154.4. *verified-by-run* on the
running app: a tap at **(89, 152)** — 43pt below the pill's glyphs — opens the chooser
(`02-chooser-after-tap.png`), and a tap at **(89, 104)**, 3pt above the row and inside Close's
frame, still closes setup and returns Home (`05-close-still-owns-its-44pt.png`).

**The brief's recipe does not work, and this is worth recording.** The dispatch says to grow the
hit area "(`contentShape`) without changing its drawn appearance". The usual idiom —
`padding(g) → contentShape → padding(-g)` — was implemented first and **measured dead**: SwiftUI
clips hit testing to the layout frame, so a tap at y=148 did nothing while the drawn row at y=114
opened the chooser. The shipped construction instead makes the row genuinely 32pt taller and gives
the 32pt straight back:

- the pill's label takes `.padding(.bottom, 32)` then `.contentShape(Rectangle())` (`:401-402`);
- the destination line beside it takes **the same** `.padding(.bottom, 32)` (`:434`) — adding an
  equal constant to both children of a centred `HStack` leaves every offset inside it unchanged;
- the hero takes it off its own top inset: `14 - 32 = -18` (`:437`), so its content draws exactly
  where it did.

That leaves the pill's frame and the hero's content overlapping between y=138.2 and y=154.4. The
hero figure is drawn on top and was swallowing the bottom third of the target — measured: a tap at
y=150 opened nothing, one at y=135 did — so the figure row declines hits (`:478`). It states a
value and never took a tap; on Release nothing sits under it, so that modifier is observably inert
there (*verified-in-code*; it is outside the flag deliberately, see §8 concern 2).

**Dynamic Type** (*verified-in-code*, **not-yet-checked** at a larger type size on a running app).
`pathPillHitGrowth` (32) and the hero's compensating inset (`14 - 32`) are both fixed point values;
neither is scaled, so the pill row's frame is 32pt taller than its content at **every** type size
and the hero's content sits a constant `32 - 14 = 18pt` above that frame's bottom edge. The overlap
the `allowsHitTesting` covers is therefore constant, and it is what the comment at `:483-492` names
so the next editor does not remove it. The *target itself* only grows with type size — the row's
content scales up (`TitheType.eyebrow11` is `relativeTo: .caption`) while the +32 stays — so the
44pt floor cannot be crossed from above. Going the other way, at the smallest type size the row
shrinks toward 13.33pt at most; 13.33 + 32 = 45.33 is the floor, which is why the constant is 32
and not the exact 30.67 the measurement alone would justify.

The prototype node's own copy of this pill (`SessionSetupScreen.swift:126`) uses
`.padding(.vertical, 8)` — symmetric, ~29pt, still under 44 and growing into Close. Not adopted,
and why is stated here rather than silently diverging. *verified-in-code.*

## 5. Ruling S-3 — what I searched, and the string I did not mint

I searched for a shipped string for this control: `CopyBank` (no path-switch entry),
`.accessibilityHint(` across `Tithe/` (the only one on this screen is `:545`'s "Opens duration
picker", which names the length row), and the redesign node for this same screen. The last one hit:

`Tithe/Screens/Redesign/SessionSetupScreen.swift:129` — `.accessibilityLabel("\(Copy.pathName), change path")`,
on the identical control (a `Button` wrapping the path name and the same `chevron.down`).

So a shipped string exists, and the brief asks for "the label naming the current path and the hint
that it changes the path (shipped strings only)". The live screen now says the same thing with its
own live path name: `.accessibilityLabel("\(pathShortLabel), change path")`. **No string was
minted**, and no hint was added. Both halves are pinned (the pin reads the node file too, so the
two cannot drift apart silently). *verified-in-code.*

**This needs a founder eye — see concern 1.** FD-115 (b), opened 2026-09-18, has the new Design Law
naming "path" as a word not to force, and counts that node as the **one** member-facing site. This
makes two. They move together if the word is retired.

## 6. Live captures — `task-3-logs/shots-live/`

All six are from the **final binary** (the build the commit contains), on the lane simulator
`21BBED78-…`, driven by real taps. The simulator had been erased by the full-suite script, so
onboarding was re-marked complete by writing `tithe.onboarding.isComplete = true` into the App
Group container plist and rebooting — a member *preference*, the same key `OnboardingStore` writes
itself. **No money movement was executed or simulated, and no store file was edited.**

| file | what it shows |
|---|---|
| `01-terms-before-tap.png` | The terms screen before the tap: **FUTURE**, "Savings account", `$25`, the $10-$200 slider. |
| `02-chooser-after-tap.png` | The chooser, opened by a tap at **(89, 152)** — 43pt below the pill's glyphs, inside the grown target and nowhere near it at BASE. FUTURE selected; the panels read the member's own **Savings account / Apple Health / your chosen cause**, not the node's Vanguard/10,000 steps/Direct Relief (Task 2's mapping, through the new door). |
| `03-terms-after-picking-fitness.png` | Fitness picked: the pill is **FITNESS**, the destination **Apple Health**, and the hero is the **goal control** — `8,000 steps`, an 8,000-30,000 range, the STEPS/CALORIES/MINUTES/WORKOUTS row with STEPS selected. The stake re-seeded onto the steps curve; no dollars anywhere. |
| `02b-chooser-on-fitness.png` | The chooser reopened from that screen: FITNESS now selected and its panel reads **`8,000 steps`** — the goal that is on screen, not the "Apple Health" fallback. Ruling S-6's first arm through the new door. |
| `04-terms-after-picking-future.png` | Future picked back: **FUTURE**, "Savings account", **`$25`**, the $10-$200 range, no unit row. The round trip is clean. |
| `05-close-still-owns-its-44pt.png` | A tap at **(89, 104)** — 3pt above the pill row, inside Close's 44pt frame but 12pt below its glyph — closes setup and lands on Home. The pill's target took nothing from Close. |
| `06-stake-dragged.png` *(fix round 1)* | The stake dragged from `$25` to **`$95`** — an uncommitted value, chosen and not yet started. |
| `07-same-path-repicked-stake-survives.png` *(fix round 1)* | The chooser opened from that screen and **FUTURE re-picked — the path the member is already on**. The terms screen comes back at **`$95`**. Ruling S-9, live: before the guard this read `$25`. |

Captures `01`-`05` are from the task build; `06`-`07` from the fix-round-1 build. `task-3-logs/`
is gitignored, as every lane log and capture is.

## 7. `cmp` evidence — `task-3-logs/cmp.log`

BASE is a **detached worktree at `6c8ca87`** (`/tmp/tithe-base-t3`, its own DerivedData
`tithe-base-t3`, `base-build.log` → `** BUILD SUCCEEDED **`), built and captured with the same
launch mechanics and the same status-bar override as HEAD (`head-build.log` → `** BUILD SUCCEEDED **`).
The worktree was removed with `git worktree remove` and its DerivedData deleted after the run.

`cmp.log` holds both runs; the **fix-round-1** run (its tail, under `=== FIX ROUND 1 ===`) is the
one against the committed source:

```
cmp sessionSetup-fixture: BASE == HEAD (byte-identical)
cmp sessionSetup-seeded: *** BASE DIFFERS FROM HEAD ***
.../shots-base/sessionSetup-seeded.png .../shots-head/sessionSetup-seeded.png differ: char 101433, line 242
cmp commitPaths-fixture: BASE == HEAD (byte-identical)
cmp commitPaths-seeded: BASE == HEAD (byte-identical)
```

Both **fixture** gates are byte-identical. (`sessionSetup`'s fixture route renders
`SessionSetupScreen`, the router-only node — a different view, untouched here — so that gate is
true by construction as well as by measurement; `commitPaths`' fixture route passes no
`destinations`, unchanged since Task 2. *verified-in-code*.)

The **seeded** terms route is the one that renders `SessionSetupView`, and it is not a `cmp` gate
because its "Ends <time>" row reads the live clock. Quantified with
`scratchpad/lane-tools/exactdiff.mjs`, appended to `cmp.log`:

```
sessionSetup-seeded.png exactDiffPixels=425 maxChannelSum=659 pct=0.0134%
  rows(pt): 496:4 497:33 498:35 499:30 500:32 501:65 502:60 503:30 504:26 505:27 506:23 507:30 508:20 509:10
```

**Rows 496-509pt and nothing else** — exactly the "Ends" row, exactly the band the dispatch
predicted. The pill, the hero, the hairline, the list and the CTA are byte-identical, which is the
proof that the 32pt row growth and the -18 hero inset cancel exactly. Three independent runs of
this comparison agree on the band and differ only in how far the clock had moved (0.0386%, 0.0322%,
0.0134%; one earlier pass came back byte-identical outright because the minute had not rolled).
*verified-by-run.*

## 8. Flag-site arithmetic

`SessionSetupView.swift` carried **0** `#if REDESIGN_ENABLED` sites at BASE
(*verified-by-run*: `git show 6c8ca87:Tithe/Screens/SessionSetupView.swift | grep -c` → 0). It
carries **3** at HEAD:

| # | site | line | why it is gated |
|---|---|---|---|
| 1 | the chooser's state | `:81-84` | Release presents nothing, so it stores nothing |
| 2 | the pill, its cover, and the hero's compensating inset | `:397-446` | Release keeps the static row and `padding(.top, 14)` |
| 3 | the hero figure's `allowsHitTesting` | `:483-494` | **fix round 1, ruling S-8** — Release does not grow the pill, so it has no overlap to protect |

**0 → 2 (task) → 3 (fix round 1)**, each with a bare `#else`
(`RedesignFlagPinTests.test_everyRedesignEnabledIfHasAnElse` passed; site 3 is a postfix
member-chain conditional whose `#else` branch is empty, which compiles — *verified-by-run*,
`head-build.log` `** BUILD SUCCEEDED **`). The count is pinned in
`test_theTermsScreenPathPillOpensTheChooserUnderTheFlagOnly`, which went **2 → 3** with it, and
site 3 additionally has to prove it sits inside a flag block (§2, the tap-target pin).

There is no pre-existing count pin for this file — the two that exist count `HomeView.swift` (21)
and `TitheApp.swift` (8), and neither changed. The repo-wide pin
(`RedesignFlagPinTests`) prints the total rather than asserting it, so nothing else needed
updating. *verified-in-code.*

## 9. Test counts

`xcrun xcresulttool get test-results summary`:

Fix round 1's run (`task-3-logs/focused.xcresult`, `task-3-logs/full.xcresult` — both overwritten
by it, so the bundles on disk are the ones quoted here):

- **Focused** (`setupfix-task3-focused.sh` — Task 2's 16 classes plus the four the dispatch names:
  `HomeCopyPinTests`, `ObligationScreensPinTests`, `OtherTabsPinTests`, `WorthyHabitsPinTests`;
  `CoreLoopCopyTests` was already in the set) — `result Passed`, **totalTestCount 348, 348 passed,
  0 failed, 0 skipped**.
- **Full iOS suite**, erased lane sim (`setupfix-task3-full.sh`) — `result Passed`,
  **totalTestCount 2414, 2410 passed, 0 failed, 4 skipped**.

Floor arithmetic: Task 2 measured 2410. The task added three `func test` (2413, measured), fix
round 1 adds the fourth → **2414**, matching. The committed floor is still 2402 and is now **12
behind** — 1 from `41e682a`, 3 from Task 1, 4 from Task 2, 4 from here. *verified-by-run.*

## 10. Concerns

1. **The a11y label makes a second site of a word the founder has under review.** FD-115 (b)
   (opened 2026-09-18, after this task was dispatched) records that the new Design Law names "path"
   as a word not to force, and counts `SessionSetupScreen.swift:129`'s "change path" as the **one**
   real member-facing site. Reusing it here — which is what ruling S-3 and the brief both point at,
   and what keeps the two copies of this screen announcing the same thing — makes two. Both are
   one-line changes if the founder retires the word. Flagged, not decided.

2. ~~**`.allowsHitTesting(false)` on the hero figure is outside the flag.**~~ **CLOSED in fix
   round 1** (ruling S-8, `67883b5`): it is inside `#if REDESIGN_ENABLED` with a bare `#else`, so
   the Release route compiles what it shipped and "inert" no longer has to be argued. Flag sites
   2 → 3, §8. *(The Release branch is still **not-yet-checked by running a Release build** — this
   lane has no Release capture route — but there is now nothing on it to check.)*

3. **The pick's re-seed is a behaviour this task decided, not one the brief named** — and fix
   round 1 narrowed it. A **path change** re-seeds the stake onto the new curve, because the curves
   differ ($10-$200 versus a unit's floor and cap) and a fraction carried across reads out as a
   figure the member never chose; without it the brief's own step 4 ("Fitness → the goal slider")
   would have shown an arbitrary step count. Ruling S-9 then confined it to a **real** change, so
   re-picking the same path is a no-op (capture `07`). What remains, deliberately: Future → Fitness
   → Future still loses an uncommitted drag, because each leg is a genuine change of curve and
   re-seeding is the right answer to one. It is the same seed `loadStateOnAppear` already ran, so
   it invents no rule — but it is a decision, and both halves are pinned so neither can drift.

4. **The chooser opened from the terms screen commits the path immediately.** There is no undo
   inside setup other than opening the pill again and picking back (which capture `04` shows
   working). `onboardingState.selectedMethod` is the member's durable path, so a member who opens
   the chooser to *look* and picks by accident has changed their standing path, not just this
   session's. That is exactly what the `.paths` step already does (`RedesignSetupFlow.swift:49`),
   so this task did not invent it — but the new door makes it reachable from a screen where the
   member was not asked to choose. Worth a founder eye.

5. **Only the simulator, not the device.** F-16 was reported on hardware. Everything here is
   verified on the lane simulator; the pill's real-thumb feel at 45.33pt is **not-yet-checked** on
   a device.

## 11. Self-review against the brief and the dispatch constraints

| requirement | status |
|---|---|
| Step 1 — the pill is a `Button` presenting the chooser, a11y label naming the path, shipped strings only; expect red | done; **assertion-level** red, 9 failures, `step1-red.log` |
| Step 2 — the presentation with Task 2's mapping, under `#if REDESIGN_ENABLED` with a bare `#else`, count arithmetic stated | done; 0 → 2 → 3, §8; the shipped route keeps the static pill and its hero inset verbatim |
| Step 3 — mutants: remove the presentation; make the pick not write `selectedMethod` | done, plus a third for the tap target and a fourth for the S-9 guard; 4 of 4 killed by their named pin, §3; the "remove the presentation" formulation deviates and is explained |
| Step 4 — captures: terms before and after, the chooser, the terms re-rendered for the new path (Fitness → goal slider, Future → dollars) | done, six on the task build plus two for S-9 on the fix-round-1 build, §6 |
| Step 5 — commit with the brief's message | `14d59b1`, subject verbatim, `Co-Authored-By: Claude Fable 5.1`; fix round 1 is `67883b5` on top |
| Reuse the `.paths` mount's construction; no third copy of the goal chain | done — `chosenElseStoredGoal` folds the **two** existing copies onto one and the new door reads it; existing pins kept green (one amended, §2) |
| Ruling S-2 — pins in `RedesignSessionLoopFlowPinTests.swift` | yes, all four |
| Ruling S-3 — no new member-facing string, accessibility included; report what was searched | yes, §5 — and the shipped label found is the node's own, on the same control |
| 44pt tap target, no overlap with the exit control, exit control not moved, numbers reported | yes — 45.33pt, disjoint frames, both measured live, §4 |
| Drawn appearance unchanged | yes — both fixture `cmp`s identical, and the seeded route differs only in rows 496-509pt (the live clock), §7 |
| Money-path gate — the nine files, `SessionService`, `SessionPhase`, `ShieldEnforcementService`, `Schema*`, `TitheMigrationPlan`, `QuizViewModel`, `HabitRecommendationEngine` untouched | yes; three files changed, none of them |
| Mutant rule — one per pin, one file per mutant, tree clean, verify/clean teed | yes, four logs, all re-run against the fix-round-1 source; one interrupted run disclosed and re-run clean, §3 |
| Test counts — the five named classes plus the focused class, then the full suite once | yes, §9 — re-run for fix round 1 |
| Never push / reset / stash / clean / `checkout --` | none used; the BASE worktree was added detached and removed with `git worktree remove` |
| No subagents, no reviewer | none dispatched |
| Sign in with Apple never driven | never; onboarding was satisfied by a preference key, §6 |
| **Fix round 1**, finding 1 (ruling S-8) — gate the modifier, bare `#else`, count arithmetic, a comment naming the pill and the constant 18pt | done, §1, §4, §8 |
| **Fix round 1**, finding 2 (ruling S-9) — pin first and see it red, then guard the re-seed; one named mutant | done, §2, §3; red is `fix1-step1-red.log` (3 assertion failures), and the guard is measured live in captures `06`/`07` |
| **Fix round 1**, minor — label §4's frame table as derived, add the Dynamic Type reasoning | done, §4 |

**Commits that landed on the branch mid-run.** Three, all the controller's, all docs-only, so
`14d59b1`'s parent is `46da861` rather than `6c8ca87`:

- `b9ae194` — the founder's new Design Law installed and versioned; FD-115.
- `8126a2e` — the founder's rewritten token document installed; FD-116.
- `46da861` — the token rulings recorded verbatim.

Together they touch `.planning/` and one paragraph of `CLAUDE.md` — **no Swift**
(*verified-by-run*, `git diff --stat 6c8ca87 46da861`: seven files, none under `Tithe/`). The app
source at `46da861` is therefore byte-identical to `6c8ca87`, and the BASE-vs-HEAD `cmp` in §7 is
unaffected. I read the law and FD-115; their only bearing on this task is concern 1. The token
document and FD-116 do not reach this change: it adds no colour, no font and no token — the pill
row it moves is the shipped one, drawn with the tokens it already used.
