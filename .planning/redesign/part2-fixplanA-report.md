# Part 2, fix plan A — acknowledgement and truth

**Plan:** `.planning/plans/2026-09-15-redesign-fix-plan-a.md` (Gap Audit rows A1–A15, rulings
A-1 to A-7, a Carried list).
**Lane:** `redesign-2026-09`, checkout `~/Tithe`. **Base** `f76d595` → **head** at this report.
**Executed** 2026-09-15, subagent-driven (Tasks 1, 2, 3, 4, 4b, each implemented then reviewed;
Task 1 one fix round, Task 2 three, Task 3 one, Task 4 none, Task 4b one). Workspace and ledger:
`.superpowers/sdd/2026-09-15-redesign-fix-plan-a/`.

Every claim below is labelled *verified-in-code* (a `file:line` or a measurement taken here),
*asserted* (a number from a task report, quarantined as theirs), or *not-yet-checked*.

---

## 1. Outcome

The fifteen decision-free defects ecosystem pass 1 ranked highest are closed. A member who
declines Screen Time is no longer trapped; Home says so when their money did not move, when a
start was refused, when a Fitness obligation is being carried, and when a session is scheduled;
the hardest exit's last screen holds until it is dismissed; every act in onboarding, on Home and
at the terminals is acknowledged once; the debug grid stopped drawing red rules on shipped
screens; and the OS shield no longer claims a session that is over or composes a figure out of
absent keys.

| | |
|---|---|
| Gap Audit rows closed | **15 of 15** (A1–A15) |
| Code commits | **10** (Task 1 ×2, Task 2 ×4, Task 3 ×2, Task 4 ×1, Task 4b ×2) + this docs commit + the whole-plan **fix wave** (rulings W-1 to W-6; `.superpowers/sdd/2026-09-15-redesign-fix-plan-a/fix-wave-report.md`) |
| Full suite (this report, erased lane sim) | **2393 executed · 2389 passed · 0 failed · 4 skipped** |
| Floor | **2331 → 2393** (`scripts/ship-check.sh:74`) |
| Ship check (erased `iPhone 17`, script defaults) | **PASS** |
| Fixture byte-identity | every task re-proved its own node set: 12/12 (T1), 14/14 (T2), 7/7 (T3), 2/2 (T4), 22/22 (T4b) |
| Mutants | named, applied and killed in every round — per-round table in §5 |
| Money-path files touched | **0** (`MoneyPathDigestPinTests` green in every run) |
| Session engine files touched | **0** (`SessionService.swift`, `ShieldEnforcementService.swift`, `DeviceActivityMonitorExtension`) |
| New member-facing strings | **none outside the register path** — every string mounted already existed; the two prototype FORMATS the upcoming cell mounts (`upcomingNoteFormat`, `upcomingTitleFormat`) were filed in the copy register in the fix wave (ruling W-3), status `final`, source `Tithe Commit Flow.dc.html:534` / `:113-117` |
| Founder decisions opened | **FD-83** (proposed), **P-28** (proposed); **FD-81** applied |

**What a member gets that they did not have before.** A way out of a denied Screen Time step. A
sentence when a transfer did not land, when a relink is needed, when a check failed, and when a
start was refused. A carried Fitness obligation visible on Home from day 0 instead of day 7. The
next scheduled session on Home. A consequence screen that stays until they leave it. A haptic on
every selection and every pill. A shield that says "Shielded until it is back on." instead of
"In session · 0 / 0 steps." when no session is running.

---

## 2. The fifteen rows

| # | row | closed by | task | commits |
|---|---|---|---|---|
| A1 | the trapped Screen Time step (no Not now, no Settings, no back) | the shipped predicate mirrored as `PermissionsScreenState.secondaryLabel`; `skip()` guards on a RECORDED denial, not on the step | T1 | `14ce45d`, `7b37f9e` |
| A2 | every onboarding selection silent across 23 screens | the haptic lands in the primitives: `TithePillButton` (`.action`, one site for 66 pills), `TithePathCell`, `TitheChoiceList`, `TitheSingleChoiceList`, `TitheRateRows`, `HabitsChip`, `TitheAmountBlock`'s steppers (tick on a value change only) | T1 | `14ce45d`, `7b37f9e` |
| A3 | under the flag the member is never told their money did not move | `notice` carried through `RedesignHomeFlow` to six redesign Home surfaces as ONE caption under the state block, retired by the next `refresh()` | T2 | `ceaaa5f`, `6c631fc`, `b7f23f7`, `551c3a2` |
| A4 | Home silent for the whole earn-back, days 0 to 6 | the `.carried` arm draws `05-home.md:44-46`'s outlined progress card off the SHIPPED `standingCards` predicate and the shipped strings | T2 | `ceaaa5f`, `6c631fc` |
| A5 | a scheduled session more than an hour out is invisible | `.upcomingRelevant` leaves the `idleBlock` fallthrough and gets the prototype's `#241A18` cell; the seed's 60-minute ceiling (exactly `imminentThresholdMinutes`) widened to a week so the state has a capture route at all | T2 | `ceaaa5f`, `6c631fc` |
| A6 | a dead tap on today's Release build (Day-7 card) | the `Button` moved inside `#if REDESIGN_ENABLED` with a bare `#else` that still draws the card | T2 | `ceaaa5f` |
| A7 | a refused start is silent on both routes | an `.onChange(of: sessionService.lastStartRefusal)` observer outside every `#if`, narrowed to `.obligationOutstanding` (see §4) | T2 | `ceaaa5f` |
| A8 | two swallowed fetches; the ledger clips and its empty case is a bare headline | `try?` → `do/catch` with `TitheLog` + `ledgerUnreadable`; `LedgerScreen` rows in a `ScrollView`; the empty branch draws `CopyBank.Ledger.empty`, supplied as data from the Integration layer | T2 | `ceaaa5f`, `6c631fc` |
| A9 | Home's acts silent; no 380ms rise | `TitheQuietLink` / `TitheQuietTextButton` gain `tap()` with the pill's opt-out shape; the state block rises 380ms through `TitheAnimation.motion(_:reduceMotion:)`, live route only | T2 | `ceaaa5f`, `6c631fc` |
| A10 | the hardest exit's last screen vanishes at 3.5 s | `ConsequenceConfirmationView.autoDismisses` (default `true`, so Release is unchanged); the flag arm passes `false`; the guard sits BEFORE the sleep | T3 | `c79da52` |
| A11 | the founder-ruled Ceremony Parity cue dropped by the redesign terminals | `RedesignTerminalFlow.playArrivalCue()` on all four terminal arms, the haptic half on the fallback cover's mount (the cover already plays the sound), and — after review — the redesign `conseqConfirm` node | T3 | `c79da52`, `0a33479` |
| A12 | the debug thirds grid draws the one banned colour on eight shipped session views | `showThirds()` reads `-titheShowThirds` inside its existing `#if DEBUG`; all eight call sites stay (walk finding **W7**, now closed) | T3 | `c79da52` |
| A13 | "Unlock options" offered during `.fitnessConsequenceActive` | `ActiveSessionView.showsSecondary` (default `true`); `RedesignShieldFlow` passes `false` for that phase alone. The location was corrected from the ruling's — see §4 | T3 | `c79da52` |
| A14 | the OS shield's false session state and its "0 / 0 steps" | the decision moved out of the extension into `ShieldCopy.subtitle(isActive:isFitness:progress:target:unit:secondary:)`; the provider reads `sessionIsActive` and reads the figures as optionals, never zero-defaulted doubles | T4 | `7c9d2c0` |
| A15 | `ShieldActionExtension`'s comments describe behaviour the code does not have | the header and both arms corrected and dated, naming `3740648` (2026-04-22) as the commit that removed the behaviour the comment still claimed | T4 | `7c9d2c0` |

**Task 4b** is not a Gap Audit row: it carries plan 8's residuals and the founder's own spacing
feedback (**FD-81**). It landed the over-cap custom-field display, the rest-day re-read on
foreground, the cue arm's scroll, a chosen proposal cue drawn before "Keep these", and the
habits head block's breathing room — as ONE rung on every live column, short or overflowing
(`cc3853c`, `eb3cd08`).

---

## 3. Suite, floor, ship check

*Verified here, 2026-09-15, by measurement.*

**Full iOS suite**, lane sim `tithe-p3-sim` (`21BBED78-…`) **erased first**, DerivedData
`tithe-redesign-p3`, at `eb3cd08`:

```
Test Suite 'All tests' passed.
  Executed 2393 tests, with 4 tests skipped and 0 failures (0 unexpected)
xcrun xcresulttool get test-results summary:
  result Passed · totalTestCount 2393 · passedTests 2389 · failedTests 0 · skippedTests 4
```

Bundle: `.superpowers/sdd/2026-09-15-redesign-fix-plan-a/task-5-logs/full.xcresult`.

**The arithmetic, per task.** Test functions added per commit
(`git show <c> -- 'TitheTests/*' | grep -cE "^\+[[:space:]]*func test"`, minus deletions):

| point | commit(s) | added | running total |
|---|---|---|---|
| plan 8's final-review fix wave (the floor this plan inherited) | `9ad5f12` | — | **2331** |
| Task 1 — the hatch and the primitives' haptics | `14ce45d` +12, `7b37f9e` +2 −1 | **+13** | 2344 |
| Task 2 — Home tells the truth | `ceaaa5f` +18, `6c631fc` +4, `b7f23f7` 0, `551c3a2` 0 | **+22** | 2366 |
| Task 3 — the session loop's end | `c79da52` +8, `0a33479` +1 | **+9** | 2375 |
| Task 4 — the OS shield | `7c9d2c0` +12 | **+12** | 2387 |
| Task 4b — Worthy Habits residuals and FD-81 | `cc3853c` +7 −1, `eb3cd08` 0 | **+6** | **2393** |

**2331 + 13 + 22 + 9 + 12 + 6 = 2393**, matching the measured total exactly. No test was deleted
beyond the two renames (`7b37f9e`, `cc3853c`), each of which added its replacement in the same
commit.

> **Correction to ruling R-5-1, stated rather than applied silently.** R-5-1 said the floor moves
> to "the full-suite **passed** count" and named 2389. The floor is compared against the
> `Executed N tests` line (`scripts/ship-check.sh:95, :105`), and xctest counts the 4 XCTSkips in
> that N — which is why every prior entry in `scripts/ship-check-history.md` used
> `totalTestCount` (plan 8's 2331 was totalTestCount; its passed count was 2327). Taking 2389
> would have left the floor four tests below the measured suite, i.e. four tests that could be
> deleted without the gate noticing. The floor is **2393**, the measured `totalTestCount`, and
> the per-task arithmetic above reconciles to it. *The ruling's intent — the floor rises to what
> this plan measures — is met; only the number's definition is corrected.*

**Ship check** — `xcrun simctl shutdown all`, `iPhone 17` (`EA1F7DA0-…`) **erased**, then
`bash scripts/ship-check.sh` with the script's own defaults (its own `tithe-shipcheck`
DerivedData, `COMPILATION_CACHE_ENABLE_CACHING=NO`). Log:
`task-5-logs/ship-check.log`, exit 0.

```
=== iOS tests (iPhone 17) ===
	 Executed 2393 tests, with 4 tests skipped and 0 failures (0 unexpected) in 30.126 s
=== Backend tests ===
Tests:       104 passed, 104 total
=== Release build ===      (no errors)
=== Amount clamp literals ===   (no inline min(max( literal)
=== VERDICT ===
PASS — automated invariants hold. Now walk .planning/PRE-SHIP-CHECKLIST.md.
```

The floor bump is carried in this documentation commit rather than a standalone `chore(gate):`
commit — the same exception the last three entries in `scripts/ship-check-history.md` record, and
it is recorded there again so it stays visible. (`scripts/ship-check.sh`'s own comment claimed the
opposite — "its own `chore(gate):` commit" — while the history recorded the exception; the comment
was corrected in the fix wave under ruling W-4 to name both permitted homes.)

> **The fix wave's own measurement, 2026-09-16.** The wave added one pin
> (`test_theSixNoticeCaptionsReportTheirOwnAppearance`) and renamed two, so the executed total is
> **2394**, one above this floor. The floor is left at **2393** by ruling W-6 — a floor that rises
> is a gate that has been measured, and the wave's own number is recorded in
> `fix-wave-report.md` for the next close-out to raise it to.

---

## 4. The facts that are worth saying plainly

**Two Release-route changes, both deliberate, both named by the plan's global constraint 3.**

1. **A6 — the Day-7 card's tap is gone on Release.** It was a live `Button` whose only
   destination was itself flag-gated, so on Release it set state nothing read. Release still
   SHOWS the card; it is no longer tappable. (`HomeView.swift`, the Day-7 alert card's
   `#if REDESIGN_ENABLED` / bare `#else`.)
2. **A7 — a refused start surfaces on the FLAG ROUTE. Release keeps the silence it shipped
   with.** The observer is narrowed to `.obligationOutstanding` because
   `CopyBank.Obligation.refusalNotice` ("Your Tithe is due. Reclaiming starts again once you move
   it.") is FALSE of `.lifecycleInProgress`; stating it there would have made Home say something
   untrue in order to close a silence. `.lifecycleInProgress` stays silent and has no string — a
   P-item.

   **CORRECTED 2026-09-16 (whole-plan fix wave, ruling W-2).** Tasks 2 to 5 reported this as a
   deliberate Release-behaviour change on both routes, reading Slice 5's contract as covering
   both. The whole-plan review found what that costs on Release: NOTHING on the shipped route
   retires `obligationNotice` (the shipped defect recorded below), so a Release member refused
   once would carry that sentence on Home for the life of the process — including after the
   record it names was settled somewhere else, where the sentence is simply false. A notice that
   cannot be retired is worse than the silence it replaced, and giving Release a notice it cannot
   retire is not this plan's to do. The observer's write moved inside
   `#if REDESIGN_ENABLED` with a bare `#else` (the `#if` wraps the MODIFIER, so Release compiles
   no observer at all), the HomeView flag-site count moved 20 → 21, and **the shipped refusal
   silence stands on Release — changing it is the founder's call.** A6's Release change stands as
   written; this plan therefore leaves ONE Release behaviour change, not two.

**Two shipped defects found on the way, recorded for the founder, NOT fixed here** (both need a
Release behaviour change or a money-path/engine edit):

- **Shipped Home never clears `obligationNotice` on refresh**, while the comment at the shipped
  renderer says it does. The redesign route retires it once a screen has DRAWN it (ruling R-V as
  rewritten by the fix wave's W-1); the two routes now differ in clearing as well as in reach.
  This defect is also why the fix wave took the refusal observer off Release (W-2 above): a
  Release notice is a notice with no way out.
- **A repeat identical refusal is silent on both routes.** `SessionService` re-assigns the same
  `lastStartRefusal` value, and an `.onChange` does not fire on an equal re-assignment. The fix
  is inside the session engine, which this plan may not touch (ruling R-Z).

**The notice's reach, for the flag-flip list (ruling R-AH).** The redesign route draws the notice
on **six** surfaces (`RedesignHomeScreen`'s eight states, `HomeIdleScreen`, `ObLapsedScreen`,
`HomeSoonScreen`, `HomeReclaimedScreen`, `ObPendingScreen`); the shipped route draws it on
**one**. At C7 that asymmetry disappears with the flag, but until then the two routes tell the
member different amounts.

**The upcoming cell's note string exists in the markup, so no P-item was needed.** The plan
allowed a title-only fallback if `Tithe Tabs.dc.html` carried no note; the prototype composes it
at `Tithe Commit Flow.dc.html:534` (`money + ' to ' + path + ' if it ends early'`), and the cell
mounts that composition over the existing strings. A Fitness slot arrives with no amount and the
cell draws its title alone (Do NOT #12).

**A13's location was corrected, and the correction is load-bearing.** Ruling R-S put the hide on
the redesign `ShieldScreen`'s quiet link. `RedesignShieldFlow.keepsShippedView(phase:)` returns
true for `.fitnessConsequenceActive` and only for it (FD-36), so the redesign shield is never
drawn in that phase and a parameter there would have been a dead pin (R-3-F3). The finding's own
citation (S3 F4) names `ActiveSessionView`, which is where the gate went. Ruled accepted as R-3-1.

**A10 is proven by pins, not by a walk, and the reason is a money-path file.** No DEBUG seed can
reach a Philanthropy early exit that lands `.owed`: the one seed that forces the consequence cover
sets `.cause` with a `.completed` fallback, which is exactly a pair the redesign node CLAIMS, so
the seed reaches the node and never the fallback. `ConsequenceService.swift` carries no DEBUG seam
at all and is one of the nine money-path files. A reverted diagnostic showed the flag route does
mount the cover and that it is identical at 5 s and 15 s — but also that the seeded binding cannot
demonstrate the timer in either direction, because `seededConsequenceConfirm` is permanently true
and `acknowledge` early-returns on a non-`.confirmed` phase. **Staged for the founder, not built
(ruling R-3-3):**

> *A one-line DEBUG-only seam in `ConsequenceService.swift` that publishes a `.confirmed(outcome:)`
> for capture would let this path be walked before launch. It is a money-path file, so it is a
> founder decision, not an implementer's.* Registered as a line under FD-73's area.

**The flag-site arithmetic.**

| pin | before | after | why |
|---|---|---|---|
| `RedesignHomeFlowPinTests.test_homeViewFlagSitesEachCarryAReleaseBranch` | 18 | **21** | +1 the Day-7 card's Release branch (A6); +1 the notice's retirement inside `refresh()` (R-V); +1 the refusal observer (fix wave, W-2). Plan 4's 3 + plan 5's 6 + fix plan 17/19's 2 + plan 6's 6 + plan 7's 1 + this plan's 3 = 21 |
| `RedesignTabsFlowPinTests.test_titheAppFlagSiteCountNamesTheThreeTabRoots` | 8 | **8** | the shipped cover's two mounts are already the two arms of ONE `#if` site, so passing `autoDismisses: false` on the flag arm adds no site (R-T's first branch, re-verified at BASE) |

Both counts are *verified-in-code* at HEAD. One gotcha for the next worker: the count pin scans
RAW source, so a prose mention of the flag token inside a comment is counted as a site.

---

## 5. Pins, mutants and captures, per task

**Mutant discipline.** Each mutant is an exact string substitution reverted by its INVERSE
substitution — never `git checkout --`, never stash, never reset. One mutant touches one file. A
kill is the NAMED pin failing by assertion with zero build failures; a `TEST FAILED` from a
compile error or from a hung runner is a **tooling result** and is reported as one.

| task | round | mutants | cmp / captures |
|---|---|---|---|
| T1 | 0 | 6 applied, 6 killed | 11/11 byte-identical |
| T1 | fix 1 | +1 (g), killed | 12/12 (the 11 plus `shield`) |
| T2 | 0 | 13 applied, 13 killed (two round-1 failures corrected rather than reported as passes: one mutant that never read the field it targeted, one whose substitution string was stale and matched nothing) | 13/14 — `ledger` differed 0.120% |
| T2 | fix 1 | 13 applied — **11 proven + 2 re-proven** (mutants y and z ended in `The following build commands failed`, i.e. tooling results, and were re-run to an assertion kill in fix round 2; ruling R-AG restates the round-1 table) | **14/14**, `ledger` closed |
| T2 | fix 2 | 4 applied — 3 killed, 1 **half-killed** (`ad-caption` mutated two files; one half died, the other lived, and one kill line was read as two) | 14/14 |
| T2 | fix 3 | 7 applied, 7 killed — the `ad-caption` mutant split in two plus two new screen→layout hop mutants | 14/14 (run anyway: three of the changed files sit under `Screens/`, and "a comment cannot move a pixel" is a claim, not a measurement) |
| T3 | 0 | 13 applied, 13 killed (four separate per-arm cue mutants, because "pinned per arm" is only true if each arm can die alone) | 7/7; the A12 before/after/with-flag captures |
| T3 | fix 1 | +1 (j), killed on the second pass — its first inverse anchor also matched a sibling cover and left the tree mutated, restored by hand with a unique anchor and re-run from the restored tree | `conseqConfirm` byte-identical |
| T4 | 0 | 11 applied, 11 killed | 2/2 (`shield`, `shieldConfirm`); the OS shield itself cannot be captured |
| T4b | 0 | 6 applied, 6 killed (one `TEST FAILED` from a hung runner, named as a tooling result and re-run) | **22/22**, twice |
| T4b | fix 1 | 8 applied, 8 killed (the six re-run plus the two the review asked for) | 22/22; the three founder captures |
| whole plan | **fix wave** | 13 applied — table in `fix-wave-report.md` | 15/15 (the 14 Home nodes plus `conseqConfirm`); the LIVE notice walk |

**The live notice walk (fix wave, ruling W-1).** Row A3's notice now has a walk on the route its
defect was about. `-titheSeedHomeNotice` reaches `HomeView` under `#if DEBUG` and writes
`CopyBank.Obligation.withdrawnNotice` through the same setter the settle path uses, then calls
`refresh()` — the write-then-refresh half of `applyObligationResult` — and the appear's own
`refresh()` follows it, which is the sequence the fulfill pop produces. Tapping "View terms" and
then Back, Home comes back with the caption on it
(`fixwave-notice-after-pop.png`); the same walk on the round-1 refresh-count latch comes back with
Home silent (`fixwave-notice-after-pop-round1latch.png`). No `SettleResult`, no settlement, no
money movement: the seam writes a string.

**Walks.** T1's denial walk is the only one that shows a fixed defect end to end on a running
app: step 1 with no escape, the denied alert with **"Not now"** below the CTA, step 2 reached,
and the Done checklist reading **Screen Time · OFF** from the service-side fact. T3's A12 walk
shows the two red rules on the shipped terms builder, then their absence, then their return under
`-titheShowThirds`. T2's seeded captures show the carried card on the live route and the notice
caption on the FIXTURE route (round 0's report said "live" of both; the seed was
`DebugScreenRouter`-only, which the fix wave corrected and then closed — see the next
paragraph). T4b's three founder captures show the habits head block before, after, and on a short
column. **A11's cue, A13's phase, A10's timer and A14's OS shield are not capturable**, each for a
stated reason (a haptic and a system sound leave no pixels; the phase needs a repeat fitness break
driven through a money-path file; the seed cannot reach the fallback; `ManagedSettingsUI` renders
only on a real Family Controls block). None of them is reported as walked.

**The haptic invariant's scan boundary (Task 3's Minor 2, ruling R-3-4; recorded here in the fix
wave under W-4, where the ruling had put it and round 0 did not).**
`testNoIntegrationHapticReachesAPillWithoutOptingOut` resolves pill suppliers across
`Screens/Redesign/Integration/` plus `HomeView.swift`, and does NOT scan `TitheApp.swift` or
`DebugScreenRouter.swift`. Both were checked by hand: `TitheApp`'s fallback-cover mount supplies
the HAPTIC half of the arrival cue (`.onAppear { TitheHaptics.tap() }`) and the cover plays the
audio half itself, so it is one half of one cue and not a second fire into a pill;
`DebugScreenRouter` supplies no haptic at all. **No live double-fire exists** — the boundary is
reported so the next author knows the invariant's reach, not because something slipped through it.

**The house mutant runner** (`scratchpad/lane-tools/mutants.sh`, gitignored scratch) was brought
level with these rules under ruling R-5-5 — see §8. The fix wave extracted its harness to
`mutant-harness.sh` and ran its own thirteen mutants through it, which is Task 5's concern 3
(the rewrite was dry-run only, never re-run against a real mutant) closed by exercise.

---

## 6. Rulings

Recorded in `.superpowers/sdd/2026-09-15-redesign-fix-plan-a/`: the plan's own **A-1 to A-7**,
plus

- **Task 1:** the pre-flight scan's rulings; the fix round's re-enumeration by call graph.
- **Task 2:** **R-A to R-G** (dispatch), **R-U to R-AI** (the three fix rounds) — `task-2-rulings.md`.
- **Task 3:** **R-H to R-T** (dispatch, incl. the two grep-fact rulings), **R-3-1 to R-3-5**, and
  the forward rules **R-3-F1 to R-3-F4** — `task-3-rulings.md`.
- **Task 4:** **R-N to R-R**, **R-4-1 to R-4-3** — `task-4-rulings.md`.
- **Task 4b:** **R-4b-1 to R-4b-9** — `task-4b-rulings.md`.
- **Task 5:** **R-5-1 to R-5-6** — `task-5-rulings.md`.

### Forward rules this plan established (carry them into plan 9)

1. **R-3-F1.** A mutant counts as killed only when its log shows the NAMED pin failing by
   assertion with zero build failures; the tree is confirmed clean between mutants; one mutant
   touches one file. A `TEST FAILED` from a compile error or a hung runner is a tooling result.
2. **R-3-F2.** Comments and corrections cite the SYMBOL and give a line only as a parenthetical
   for the commit named. Line-only citations went stale within one round three times in Task 2.
3. **R-3-F3.** A pin that guards a call asserts the CALL SITE, never a token the declaration also
   satisfies; a value that crosses two hops (screen → layout) is pinned at both.
4. **R-3-F4.** Both substitution directions are dry-run for exactly one match, and for round-trip
   equality, before a byte is written.
5. **From Task 4 (its concern 8).** A task that edits an extension provider runs
   `CoreLoopCopyTests` in its focused set, not only at the end: it is where the shield's wiring
   pin lives, and only the full suite caught it this time.
6. **From plan 8, re-earned here.** Run the full suite at each task's fix round. Task 2's round 0
   shipped a red `HomeSeedTests` that a focused set structurally could not see.

---

## 7. Carried, with owners

**Founder — new this plan.**

- **FD-84 (PROPOSED 2026-09-16, the fix wave's shape).** A Home notice now waits until Home is
  next DRAWN: written while another tab is up, it is shown whenever the member next lands on Home,
  and only then retired by the following refresh. The sentence stays true (it is about their
  money), but the plan never ruled on a notice that waits; your word wanted.

- **FD-83 (PROPOSED).** Every flex gap on a live habits column with a practice resolves to zero
  (count → list, list → invitation, invitation → footnote), so the screen's declared rhythm is
  not what a member with habits sees. And `usesFixedHeadRoom` ties the head block's rhythm to the
  TENURE label, so a day-zero member sees the collapsed rhythm until the hero appears — two
  rhythms on one screen. Which gaps become fixed rungs, and whether the fixture follows.
- **P-28 (PROPOSED).** A line naming why the escape is closed during the earn-back lock. A13
  HIDES "Unlock options" during `.fitnessConsequenceActive` rather than disabling it, because a
  disabled control still asserts an escape exists and no register string says why it is shut.
- **The DEBUG-seam proposal** for A10's walk (§4), a money-path file, registered under FD-73's
  area.
- **FD-81 is applied** and its captures are named in the register; the picture judgement is yours.

**Founder — new from the fix wave (2026-09-16).**

- **The shipped refusal silence stands on Release** (ruling W-2). A refused start says nothing on
  the shipped route, exactly as before this plan, because the shipped route has no way to retire
  a notice once it is set. Giving Release the sentence means giving Release a sentence that
  outlives its own truth. Whether Release should carry it — which needs the shipped renderer to
  clear on refresh, i.e. a Release change — is yours.

**Founder — standing, touched by this plan.** P-25 (the shield's line during a schedule window
with no session) is still proposed, so the shield's SUBTITLE no longer lies while its TITLE still
can — the honest state, ruled by R-P. FD-73 (a redesign terminal for the four `(.cause, .owed)`
paths) is what A10's fallback is standing in for. FD-80 (clearing a cue once set; the cue
affordance's sighted indicator) is unchanged.

**Eng — parked for the final fix wave, all CLOSED 2026-09-16** (one dispatch; rulings W-1 to
W-6, report `fix-wave-report.md`). Each item below carries what closed it:

1. **R-3-5. CLOSED.** `test_theRedesignConsequenceNodePlaysTheArrivalCue`'s third assertion
   sliced the file's FIRST `#else`, which belongs to `seededConsequenceConfirm`, so "the shipped
   route is untouched" was vacuous. The slice now starts at the node arm's own anchor and ends at
   `.sheet(isPresented: $showAuditCheckIn)`, taking the cover site's own `#else`; mutant
   (`w5-release-cue`) puts a cue on the shipped arm in a form the count assertion cannot see, and
   it now dies.
2. **R-4-1. CLOSED.** `test_subtitleShowsFitnessProgressOnlyForALiveWellbeingSession` has a named
   mutant (`w5-progress-format`, `ShieldCopy.progressLine`'s separator).
3. **R-4-2. CLOSED.** The three wordings corrected in place in `task-4-report.md`, dated.
4. **R-4b-9. CLOSED.** (i) mutant `w5-head-breath` on `HabitsScreens.swift`'s
   `.padding(.top, usesFixedHeadRoom ? Metrics.headlineBreath : 0)`, killed by the R-4b-3 pin;
   (ii) both "fourteen" comments (`TitheApp.swift`, `RedesignHabitsFlowPinTests.swift`) read
   fifteen, dated, each naming `habViewShort` as the node that moved the count.
5. **Task 1's deferred minors. OPEN, and left open deliberately.** Its report §2 row 12 and its
   "exactly three" sentence lack an in-place correction marker; one citation on the fix line
   drifted. These are corrections to a task report's prose, not to a claim any live document
   repeats — the fix wave's rulings did not carry them (W-5 lists four items) and they are
   recorded here rather than closed quietly.
6. **Task 2's residual doc notes. OPEN, same reason.** Its report §1 cites a deleted mutant log
   (`fix2-mutant-ad-caption.log`, removed because it described a mutant that no longer exists);
   R-AE's triple mixes line kinds across three commits.

**Eng — reported, not fixed, each with a stated reason.**

- `.lifecycleInProgress` is a silent refusal with no string (§4).
- `permissionsDenied` has no hatch fixture: the seeded node still draws the trapped screen,
  because a seeded denial is a DRAWN state and only a member's own request records a failure. The
  hatch is evidenced by the walk, not by a reference PNG.
- The upcoming cell is hand-rolled (`TitheFactCell` carries neither the two-line stack nor the
  chevron) and its 17pt −0.015em tracking has no token rung; both reported, neither silently
  reconciled.
- A compound debt shows its primary metric only in the carried card, as the Day-7 card already
  does.
- `ShieldActionExtension`'s `suiteName` is dead code (dead since `3740648`), left in place with
  the header saying so; mutant (g) shows what reviving it by accident would cost.
- `Int(progress)` would trap on a NaN from the App Group — pre-existing, no writer produces one.
- A third Commit-Flow screen would need the notice's screen→layout hop pin extended, and nothing
  forces a future author to notice that.
- The 380ms rise is ON for the live route and OFF on the fixture route, so the reference PNGs no
  longer show the container the live route renders. There is no way to have both on a
  photo-backed screen.
- The 60-character habit cap is enforced at three call sites (buffer, `content`, write), all
  through one symbol. A fourth would mean the rule is drifting.

**A14 needs one line of device QA.** Nobody in this lane can look at the OS shield. On the first
real-device pass: start a wellbeing session and open a shielded app (expect the figure), end the
session, open it again inside a schedule window (expect "Shielded until it is back on.", not a
figure).

---

## 8. The house mutant runner (ruling R-5-5)

`scratchpad/lane-tools/mutants.sh` is gitignored scratch, so this is the committed record of what
changed in it. Three rounds of this lane's mutant work were wrong in three different ways, each
caught by a reviewer rather than by the runner; the runner now refuses all three:

1. **A kill is the NAMED pin failing by assertion.** The old harness printed the raw
   "Executed N tests, with K failures" line and every caller read a `TEST FAILED` as a kill — which
   is also what a compile error prints (Task 2 fix round 1, mutants y and z) and what a hung
   runner prints (Task 4b's (a)). Build failures and runner failures are now classified as
   **tooling results**, and a failure that is not the named test is reported as such rather than
   banked.
2. **Both directions are dry-run in memory before the tree is touched**, including the round trip:
   forward edit, then the NAMED REVERT ANCHOR, then byte equality with the original. Task 3's
   mutant (j) applied cleanly and then could not be reverted, because its revert anchor also
   matched a sibling cover — and the tree was left mutated.
3. **The revert is the inverse substitution, never a file copy.** The pre-mutation copies are kept
   only as an independent post-run equality check.
4. The tree is checked clean BETWEEN mutants, not only at the end.

*Verified here:* all eight of plan 5's mutant anchors pass the new dry run — one forward match,
one revert match, and a byte-identical round trip — checked in memory with nothing written to the
tree. The eight builds were not re-run (they are plan 5's payload and were killed in their own
plan); the harness change is what Task 5 owns.

---

## 9. The DEBUG seams this plan added

Documented for the next worker (the lane-tools note is untracked scratch, so the table lives here
too). All four are `#if DEBUG` only.

| seam | what it does | added by |
|---|---|---|
| `-titheShowThirds` | draws `ThirdsOverlay`'s two red rules on the eight shipped session views. Before A12 the overlay was unconditional on every DEBUG build, which is walk finding **W7** | T3 (`TitheDesignSystem.showThirds()`) |
| `-titheSeedHomeNotice` | writes `CopyBank.Obligation.withdrawnNotice` into the fixture route's `obligationNotice` so the caption has a capture route. It writes the STRING only; no settlement is driven | T2 (`HomeSeed`) |
| `-titheSeedLedgerEmpty` | renders `LedgerScreen` with no rows, so the empty branch is capturable | T2 (`HomeSeed`) |
| `habViewShort` (a node, not a flag) | `-titheSeedHabits habViewShort` writes the first TWO fixture habits, so a live habits column that FITS its region can be captured. Not one of the twenty-two; no reference PNG | T4b (`HabitsSeed`) |
| `-titheSeedHomeUpcoming` (widened) | its ceiling was 60 minutes — exactly `HomeView.imminentThresholdMinutes` — so the seed could only ever reach `.startingSoon`. Widened to a week; values ≤ 60 behave as before | T2 (`HomeSeed`) |

Existing seams are documented where they always were: `-titheScreen` in
`_claude_code/05-VISUAL-VERIFICATION.md` §2, `-titheSeedTab` at `Tithe/Debug/TabSeed.swift`.

---

## 10. Commits on the lane

| commit | what |
|---|---|
| `14ce45d` | T1 — the step-1 hatch mirrors the shipped predicate; the acknowledgement lands in the primitives |
| `7b37f9e` | T1 fix 1 — the Shield pill's double fire; the haptic pin becomes an invariant by call graph; the predicate pin tied to `escapeLabel` |
| `ceaaa5f` | T2 — the notice, the carried card, the upcoming cell, the dead Release tap, the refusal, the fetches and the ledger, Home's acts and the rise |
| `6c631fc` | T2 fix 1 — `ledger` byte-identity; the notice retired on refresh; the lapsed surface; the day on the upcoming title; the `startReclaiming` double haptic; the card's placement |
| `b7f23f7` | T2 fix 2 — the notice reaches the last three Home surfaces; two mutants re-run on a tree that compiles; three comments corrected |
| `551c3a2` | T2 fix 3 — the caption pin asserts the CALL, and the two screen→layout hops by name |
| `c79da52` | T3 — the fallback cover holds under the flag; the terminals play the acknowledgment cue; the thirds grid is opt-in; "Unlock options" hidden during a fitness consequence |
| `0a33479` | T3 fix 1 — the redesign consequence node plays the arrival cue; the early-exit arm's comment states the truth |
| `7c9d2c0` | T4 — the shield's fitness subtitle needs a live wellbeing session and real keys; comments corrected |
| `cc3853c` | T4b — the rest day re-reads on foreground, the cue arm scrolls, a chosen proposal cue shows before "Keep these" |
| `eb3cd08` | T4b fix 1 — the habits hero's breathing room is one rung on every live column, and the headline gap joins it |
| *(this commit)* | T5 — this report, the floor `2331 → 2393`, the registers |

---

## 11. Status

> **Close-out, 2026-09-16.** The whole-plan review (fable) found one Critical and six lesser
> findings; ONE fix wave (`3c37453`) closed all of them and the four parked items, and its scoped
> re-review closed every ruling W-1 to W-6 by measurement (15/15 fixtures `cmp`-identical, 13/13
> mutants killed by name under a corrected classifier, the live notice walk with a silent control).
> The Critical: the settle notice (row A3) was retired by a refresh COUNT, and the pop of the fulfil
> screen re-fired Home's own refresh before any caption drew — the notice is now retired only once
> a caption has reported its render, proven on the live route by a push-and-pop capture
> (`fixwave-notice-after-pop.png`; the control on the old latch is silent). Release keeps its
> shipped refusal silence (W-2; the A7 line in §4 is corrected). Two prototype formats were filed
> in the register (W-3). Full suite after the wave **2394 executed / 2390 passed / 0 failed /
> 4 skipped**; floor 2393 → 2394. **Residuals adjudicated, no second wave** (rulings X-1, X-2 in the
> archived ledger): a notice REPLACED while its caption is on screen fires no new appear and so is
> retired on Home's next re-appearance rather than the next refresh (bounded; the one-line fix is
> `HomeView.setObligationNotice(_:)` lowering the latch only on an empty → non-empty transition,
> plus a pin), and a sibling pin at `RedesignFixPlanAPinTests.swift` ~:1242 still slices the file's
> first `#else` (vacuous; the code fact is true by hand). Both are owed to **plan 9's Task 0**, with
> the `HomeSeed` comment that says "on the pop" (the seam also fires at launch). Ruling W-4's
> "eight opt-outs" was wrong; the code and the comment say seven pills and two quiet links. The
> two habits `-fixwave` capture sets in `build/shots/` predate the wave (its Home suffix is
> `-t2fixwave2`). Archive: `redesign/part2-fixplanA-task-reports/` (ledger, briefs, reports,
> rulings); logs `scratchpad/fixplanA-logs/`.


**The plan's fifteen rows are closed and its gates are green.** It is **CLOSED** (2026-09-16, whole-plan review and fix wave above; the §7 parked list landed in `3c37453`). Next in the program: **plan 9 Settings** (6 nodes, the last section), then C6
device QA and C7 flag removal.
