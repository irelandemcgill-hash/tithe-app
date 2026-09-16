# Fix plan A — the whole-plan fix wave (rulings W-1 to W-6)

**Lane** `redesign-2026-09`, checkout `~/Tithe`. **BASE** `5b2f262` (clean). **Commit
`3c37453`** — one commit, 18 files (13 app/test, 5 documents). **One dispatch, one implementer,
no subagents.** Executed 2026-09-16.

Every claim below is labelled *verified-in-code* (a `file:line` read at this commit, or a
measurement taken here), *asserted* (a number from an earlier report, quarantined as theirs), or
*not-yet-checked*.

Line numbers are parentheticals for the commit named at the end of this report; the SYMBOL is the
citation (R-3-F2).

---

## 1 · What the wave closed

| ruling | finding | state |
|---|---|---|
| **W-1** (Critical C1) | the settle notice was retired by a refresh COUNT, and the fulfill pop's own refresh retired it before any screen drew it — row A3 silent on the live route | closed; render latch + live walk |
| **W-2** (Important I1) | the refusal observer wrote on Release, where nothing can retire a notice | closed; Release keeps its shipped silence |
| **W-3** (Important I2) | the upcoming cell's two prototype formats never reached the copy register | closed; two rows filed `final`, dated method note |
| **W-4** (Important I3, I4; Minor M1, M2) | four stale or false statements in comments and the report | closed; each corrected in place, dated |
| **W-5** (parked) | R-3-5, R-4-1, R-4-2, R-4b-9 | closed |
| **W-6** (verification) | fixture `cmp`, mutants, focused + full suite, floor | done; numbers in §7–§9 |

---

## 2 · W-1 — the notice is retired on render, not on refresh count

### The mechanism, stated exactly

*Verified-in-code.*

**Before.** `HomeView.refresh()` carried a three-armed latch: no notice → lower the latch; notice
and latch up → retire; notice and latch down → RAISE the latch. So the latch counted refreshes.
`RedesignFulfillFlow.claim` calls `dismiss()` and then `onResult`, so the sequence on a real
settle was: `HomeView.applyObligationResult` writes the notice and calls `refresh()` (latch up),
the pop then re-fires `HomeView.body`'s `.onAppear { refresh() }` (retire). The notice was gone
before a screen had drawn it. Row A3's own route never showed the caption.

**After.** The latch is raised by the RENDER.

| hop | symbol | file (line at this commit) |
|---|---|---|
| the write | `HomeView.setObligationNotice(_:)` — writes the string, lowers the latch | `Tithe/Screens/Home/HomeView.swift` (`:1468`) |
| the retire | `HomeView.refresh()`'s `#if REDESIGN_ENABLED` arm — `if obligationNoticeHasRendered { … }` and nothing else | `Tithe/Screens/Home/HomeView.swift` (`:1512`) |
| the raise | `RedesignHomeFlow(… onNoticeShown: { obligationNoticeHasRendered = true })` in `HomeView.redesignLiveSurface` | `Tithe/Screens/Home/HomeView.swift` (`:335`) |
| the carrier | `RedesignHomeFlow.onNoticeShown`, passed to all six surfaces | `…/Integration/RedesignHomeFlow.swift` (`:106`; six `onNoticeShown: onNoticeShown` passes) |
| the report ×5 | `.onAppear(perform: onNoticeShown)` INSIDE each caption's `notice.isEmpty` gate | `HomeScreen.swift` (`:818`), `HomeIdleScreen.swift` (`:306`), `HomeCommitFlowScreens.swift` (`:320`), `ObligationScreens.swift` (`:115`), `ObPendingScreen.swift` (`:118`) |
| the two extra hops | `HomeSoonScreen` / `HomeReclaimedScreen` → `HomeCommitFlowLayout` (`onNoticeShown: onNoticeShown`) | `HomeCommitFlowScreens.swift` (`:58`, `:103`) |

Six surfaces, five drawing sites: `HomeSoonScreen` and `HomeReclaimedScreen` share
`HomeCommitFlowLayout`'s caption, which is why the hop is pinned at both ends (R-3-F3).

`setObligationNotice(_:)` is the one write path (`applyObligationResult`'s `.withdrawn`,
`.needsRelink` and `.failed`, and the refusal observer). It lowers the latch on every write, so
the latch always describes the notice that is in the property NOW — a new notice written while a
previous one is on screen is not measured on its predecessor's render.

Release is untouched: the arm has its bare `#else`, and on Release the latch is written and never
read.

### The live proof

*Measurement taken here.* The seam is `-titheSeedHomeNotice`, already in `HomeSeed.notice(_:)`,
now also read by `HomeView` under `#if DEBUG` (the block opens at `HomeView.swift:822`; the
call is `:841`), at the HEAD of
`.onAppear` — deliberately **before** the appear's own `refresh()`, because the ORDER is the
defect: it writes `CopyBank.Obligation.withdrawnNotice` through `setObligationNotice(_:)` and
calls `refresh()` (that is `applyObligationResult`'s half), and the appear's own `refresh()`
follows it (that is the pop's half). No `SettleResult`, no `ConsequenceRecord`, no settlement, no
money movement — the seam writes a string.

Walk, on the live route (no `-titheSeedHome`), lane sim `21BBED78`, args
`-titheSeedHomeUpcoming 20 -titheSeedHomeNotice`, env `TITHE_SESSION_PHASE=idle`
`TITHE_DEMO_DATA=1` → `.startingSoon` → `HomeSoonScreen`:

| capture | what it shows |
|---|---|
| `fixwave-notice-step1-home.png` | Home at launch, the soon hero and "View terms" |
| `fixwave-notice-step2-pushed.png` | the pushed destination (`ScheduleMonthView`) after tapping "View terms" |
| **`fixwave-notice-after-pop.png`** | **Home after tapping Back: the caption "Your bank reversed the transfer. It stays open until you move it." stands under "+1h from August" in the record sheet, `TitheDark.ink62` / `subtitleSmall`** |
| `fixwave-notice-after-pop-round1latch.png` | the SAME walk with round 1's refresh-count latch restored by substitution: Home comes back **silent** — the notice was retired before it was drawn |

The last row is the control, and it is what makes the first one evidence rather than a
photograph: the only difference between the two builds is `refresh()`'s arm (applied by exact
substitution, reverted by its inverse, tree checked). C1 is reproduced and closed on the live
route.

One measured fact worth recording for the next worker: **on a pop SwiftUI runs the reappearing
view's `.onAppear` BEFORE the popped destination's `.onDisappear`.** The first attempt at this
seam hung it off the destination's `.onDisappear`, and both latches kept the caption — the seam
could not reproduce the order. That is why it sits at the head of Home's own `.onAppear`.

A second measured fact: at LAUNCH the caption is drawn and then retired within the same second,
because the scene-phase change to `.active` calls `refresh()` again — correct one-render
behaviour, and the reason the deliverable capture is the one after the pop.

### Pins

- `RedesignFixPlanAPinTests.test_theNoticeIsRetiredOnlyOnceItHasBeenDrawn` (was
  `test_theNoticeIsRetiredByTheNextRefresh`): the retire is latch-guarded, `refresh()` no longer
  raises the latch, the setter lowers it, all three settle results write through the setter, the
  act still refreshes, Release's arm is empty, and the live surface hands the flow the raising
  closure.
- `RedesignFixPlanAPinTests.test_theSixNoticeCaptionsReportTheirOwnAppearance` (new): every
  caption file takes the closure, reports from INSIDE its gate, reports exactly once; both
  screen→layout hops; the flow's six passes.

---

## 3 · W-2 — Release keeps its shipped refusal silence

*Verified-in-code.* `HomeView.body`'s `.onChange(of: sessionService.lastStartRefusal)`
(`HomeView.swift:910`) now sits inside `#if REDESIGN_ENABLED` with a bare `#else`. The `#if` wraps
the MODIFIER, not a condition inside its closure, so Release compiles no observer at all (plan 5's
final review, Minor 5 — the same lesson that produced `TitheApp`'s DEBUG seed hook).

Why: the shipped route has no retirement for `obligationNotice` at all — its own inline `Text` in
`HomeView.homeSurface`'s `#else` arm says "Cleared on the next refresh" and nothing clears it (the
shipped defect this plan already recorded). A Release member refused once would carry that
sentence on Home for the life of the process, including after the record it names had been settled
elsewhere, where the sentence is false. Release therefore returns to the silence it shipped with;
the flag route keeps the notice under W-1's latch.

**Flag-site arithmetic.** `RedesignHomeFlowPinTests.test_homeViewFlagSitesEachCarryAReleaseBranch`
moves **20 → 21**: plan 4's 3 + plan 5's 6 + fix plan 17/19's 2 + plan 6's 6 + plan 7's 1 + fix
plan A Task 2's 1 (the Day-7 card) + its fix round 1's 1 (the notice's retirement) + **this wave's
1 (the refusal observer)** = 21. Stated in the pin's own comment.

`test_aRefusedStartIsSurfaced` pinned the OPPOSITE (the observer outside every `#if`) and is
reversed, renamed
`test_aRefusedStartIsSurfacedOnTheFlagRouteAndReleaseKeepsItsShippedSilence`, with the reasoning
in its doc comment. Recorded for the founder in the plan report §4 and §7: **the shipped refusal
silence stands on Release, and changing it is the founder's call.** This plan now leaves ONE
Release behaviour change (A6's dead Day-7 tap), not two.

---

## 4 · W-3 — the two prototype formats are filed

*Verified-in-code.* `RedesignHomeMapping.Copy.upcomingNoteFormat` (`"%@ to %@ if it ends early"`,
`RedesignHomeMapping.swift:338`) and `…Copy.upcomingTitleFormat` (`"%@ %@ to %@"`, `:341`) now have
rows in `.planning/audits/2026-09-14-copy-and-docs-audit/copy-register.csv`, status `final`, source
`Tithe Commit Flow.dc.html:534` and `:113-117`, law check pass. The register goes 903 → **905**
rows. A dated note in the audit's `method.md` records the addition.

Two facts stated rather than smoothed over, in the note and in each row's `notes` column:

1. `tools/build_register.py` assigns `derived` to every FORMAT string, so a regeneration from HEAD
   would file these two as `derived`. W-3 rules them `final` — they are the prototype's own fixed
   words, and `final` is what stops a future author rewriting them. They are hand annotations of
   the same kind as the 60 the method already records. *(This is a divergence from the
   generator's rule, recorded rather than applied silently.)*
2. The title format carries one recorded divergence (R-X): the clock renders in the member's
   locale short time style where the design tool's capture shows a 24-hour clock. The only
   member-facing WORD in that format is "to".

The plan report's "New member-facing strings: none" line now reads "none outside the register
path", naming the two formats and where they were filed.

---

## 5 · W-4 — four statements corrected in place, dated

*Verified-in-code, each by reading the thing it describes.*

1. **`TithePillButton.Haptic`'s doc** (`TithePillButton.swift`) said `.none` was for "the three
   call sites" — Task 1's three. Ruling R-Y added three more the same day and the count was never
   moved. It now ENUMERATES them in a table with each site's own supplier haptic. **The count is
   SEVEN pill sites, not eight** (`grep -rn 'haptic: .none' Tithe/` returns nine lines: seven
   `TithePillButton` and two `TitheQuietLink`, which carries the same opt-out shape under R-A).
   W-4 said eight; the code says seven pills, and the invariant pin's own arithmetic
   (`optedOutCount == detected.count + 2`, i.e. 7) agrees. Both counts are named in the comment so
   the next reader's grep and the comment cannot disagree. *(Correction to the ruling, stated, not
   applied silently.)*
2. **The R-3-4 Minor 2 line** is now in the plan report §5: the haptic invariant does not scan
   `TitheApp.swift` or `DebugScreenRouter.swift`; `TitheApp`'s fallback-cover mount supplies one
   HALF of one cue (the cover plays the audio half itself) and `DebugScreenRouter` supplies none,
   so there is **no live double-fire**. Reported as a boundary, not as a miss.
3. **`LedgerScrollFloor.sizeThatFits`'s reason** (`ObligationScreens.swift`) closed with "The
   Habits column has no wrapping child and never hit it", which Task 4b measured and disproved
   (its 15-row diagnostic gave both Habits arms wrapping children on every row and nothing
   truncated). The reason is now the measured one: `HabitsScrollFloor`'s subview is
   `HabitsFlexColumn`, which measures every `.content` child UNBOUNDED and places it at that
   natural height, so the region height never reaches a text child; this host's subview is a bare
   `VStack` with nothing in between. Two distinct scroll idioms, not one with a lucky exception.
4. **`scripts/ship-check.sh`'s floor-bump comment** said the bump goes in "its own `chore(gate):`
   commit" while the last several entries in `scripts/ship-check-history.md` carry it in the
   plan's close-out docs commit. The comment now names the standing exception — either home, with
   the history entry in the SAME commit as the number — instead of being contradicted by its own
   history.

---

## 6 · W-5 — the four parked items

*Verified-in-code.*

1. **R-3-5.** `test_theRedesignConsequenceNodePlaysTheArrivalCue`'s third assertion sliced
   `TitheApp.swift`'s FIRST `#else` (`seededConsequenceConfirm`'s), so "the shipped route is
   untouched" asserted the absence of a symbol from an arm that was never going to carry it. The
   slice now runs from the node arm's own anchor to `.sheet(isPresented: $showAuditCheckIn)` and
   takes the cover site's own `#else`. Both anchors are CODE (the helper strips comments, so a
   comment anchor would not exist). Mutant `w5-release-cue` puts a cue on the shipped arm in a
   form the count assertion cannot see — the discriminator for exactly this fix.
2. **R-4-1.** `test_subtitleShowsFitnessProgressOnlyForALiveWellbeingSession` now names mutant
   `w5-progress-format` on `ShieldCopy.progressLine`'s separator. It was the one test in the file
   with no named mutant.
3. **R-4-2.** Three wordings corrected in place in `task-4-report.md`, each dated and quoting what
   it replaced: "now dead code" → dead since `3740648` (2026-04-22); the between-mutants tree
   check is "the modified set equals the task's change set", never "empty" (the task's own change
   set was uncommitted throughout); and the runner script post-dates the dry-run log cited beside
   it.
4. **R-4b-9.** (i) mutant `w5-head-breath` named on the R-4b-3 pin
   (`HabitsScreens.swift`'s `.padding(.top, usesFixedHeadRoom ? Metrics.headlineBreath : 0)`).
   (ii) Both stale "fourteen" comments now read fifteen, dated, each naming `habViewShort` as the
   node that moved the count: `TitheApp.swift`'s tab-seed hook and
   `RedesignHabitsFlowPinTests.wireableNodes`. `HabitsSeed.nodes.count` is 15 (counted).

---

## 7 · Fixture `cmp` (W-6)

*Measurement taken here*, lane sim `21BBED78`, `-titheScreen <node>`, `cmp -s` pair by pair.
BASE is Task 2's fix-round-3 re-capture (`-t2fix3r`) for the Home set and Task 3's fix-round-1
capture (`-t3fix1`) for `conseqConfirm` — sound bases because **no commit between `551c3a2` and
`5b2f262` touched any file these nodes render** (`git log 551c3a2..HEAD --` over the five screen
files, `RedesignHomeFlow.swift`, `DebugScreenRouter.swift` and `Components/Redesign/`: empty;
the one shared file that did change, `TitheDesignSystem.showThirds()`, reaches only the eight
session views, none of them in this set). *Verified-in-code.*

| node | result | node | result |
|---|---|---|---|
| `homeIdle` | identical | `obPending` | identical |
| `homeFailure` | identical | `obVerified` | identical |
| `obOutstanding` | identical | `homeEmpty` | identical |
| `obDayTen` | identical | `homeUnreadable` | identical |
| `homeActive` | identical | `obLapsed` | identical |
| `homeActiveBound` | identical | `ledger` | identical |
| `homeSoon` | identical | `conseqConfirm` | identical |
| `homeReclaimed` | identical | | |

**15 of 15 byte-identical** (suffix `-t2fixwave2`, taken from the final build, after the mutant
run and after the seam moved from the destination to `.onAppear`; an earlier set `-t2fixwave` off
the intermediate build was also 15/15). Every value this wave adds is a closure defaulting to a
no-op and a modifier inside an empty-notice gate, so the fixture route draws exactly what it drew
— which is a claim until it is measured, and this is the measurement. The 22 habits nodes were
NOT re-captured: `HabitsScreens.swift` is unchanged by this wave (only its pin's comment and
`TitheApp.swift`'s comment changed, and `conseqConfirm` covers the latter).


## 8 · Tests (W-6)

*Measurements taken here*, `xcrun xcresulttool get test-results summary`.

**Focused** — `RedesignFixPlanAPinTests`, `RedesignHomeFlowPinTests`, `RedesignHabitsFlowPinTests`,
`ShieldCopyTests`, `RedesignFlagPinTests`, `RedesignTabsFlowPinTests`, `HomeSeedTests`,
`CoreLoopCopyTests`:

```
result Passed · totalTestCount 174 · passedTests 174 · failedTests 0 · skippedTests 0
```

Bundle `fix-wave-logs/focused.xcresult`. (The first attempt ended in "The test runner hung before
establishing connection" — a TOOLING result, the lane's known flake; the sim was shut down,
rebooted and the set re-run. A second attempt failed by assertion on
`test_aRefusedStartIsSurfaced`, which pinned the OPPOSITE of W-2; that pin was reversed, see §3.)

**Full suite**, lane sim `21BBED78` **erased first**, DerivedData `tithe-redesign-p3`:

```
Executed 2394 tests, with 4 tests skipped and 0 failures (0 unexpected)
result Passed · totalTestCount 2394 · passedTests 2390 · failedTests 0 · skippedTests 4
```

Bundle `fix-wave-logs/full.xcresult`, log `full.log`, `** TEST SUCCEEDED **`.

**The count, and the floor.** 2393 → **2394**: one test added
(`test_theSixNoticeCaptionsReportTheirOwnAppearance`) and two renamed
(`test_theNoticeIsRetiredByTheNextRefresh` → `test_theNoticeIsRetiredOnlyOnceItHasBeenDrawn`,
`test_aRefusedStartIsSurfaced` →
`test_aRefusedStartIsSurfacedOnTheFlagRouteAndReleaseKeepsItsShippedSilence`; a rename is net
zero). **`MIN_IOS_TESTS` stays at 2393** per ruling W-6 — the count did not drop, and the new
total is recorded here and in the plan report §3 for the next close-out to raise the floor to.

**Money path.** Zero of the nine money-path files, `SessionService.swift`, `SessionPhase.swift`,
`ShieldEnforcementService.swift`, `Schema*.swift`, `TitheMigrationPlan.swift`,
`QuizViewModel.swift` or `HabitRecommendationEngine.swift` appear in this wave's change set
(`git status --porcelain`, checked), and `MoneyPathDigestPinTests` is green inside the full suite.
No money movement was executed or simulated: the one seam this wave adds writes a String.


## 9 · Mutants (W-6)

Runner `scratchpad/lane-tools/fixwave-mutants.sh`, harness `scratchpad/lane-tools/mutant-harness.sh`
(both gitignored scratch); logs `fix-wave-logs/<letter>.log`. **13 applied, 13 killed**, each by
its NAMED pin's assertion with **zero build errors in every kill log** (counted:
`grep -cE "\.swift:[0-9]+:[0-9]+: error:"` = 0 in all thirteen).

| mutant | file | change | killed by | assertions |
|---|---|---|---|---|
| `w1-refresh` | `HomeView.swift` | retire on `obligationNotice != nil` instead of on the latch (round 0's bare clear) | `test_theNoticeIsRetiredOnlyOnceItHasBeenDrawn` | 1 |
| `w1-setter` | `HomeView.swift` | `setObligationNotice` stops lowering the latch | same | 1 |
| `w1-closure` | `HomeView.swift` | the live surface hands the flow `onNoticeShown: {}` | same | 1 |
| `w1-cap-home` | `HomeScreen.swift` | the caption stops reporting (`.onAppear(perform: {})`) | `test_theSixNoticeCaptionsReportTheirOwnAppearance` | 2 |
| `w1-cap-idle` | `HomeIdleScreen.swift` | same, one file | same | 2 |
| `w1-cap-commit` | `HomeCommitFlowScreens.swift` | same, one file | same | 2 |
| `w1-cap-lapsed` | `ObligationScreens.swift` | same, one file | same | 2 |
| `w1-cap-pending` | `ObPendingScreen.swift` | same, one file | same | 2 |
| `w1-hop-soon` | `HomeCommitFlowScreens.swift` | `HomeSoonScreen` drops the closure on the way into the layout | same | 1 |
| `w2-observer` | `HomeView.swift` | the refusal observer leaves its flag arm (fence removed, modifier kept) | `test_homeViewFlagSitesEachCarryAReleaseBranch` | 1 |
| `w5-release-cue` | `TitheApp.swift` | the cover's SHIPPED arm gains a cue, in a form the count assertion cannot see | `test_theRedesignConsequenceNodePlaysTheArrivalCue` | 1 |
| `w5-progress-format` | `ShieldCopy.swift` | `progressLine`'s separator closes up | `test_subtitleShowsFitnessProgressOnlyForALiveWellbeingSession` | 1 |
| `w5-head-breath` | `HabitsScreens.swift` | FD-81's headline rung collapses to 0 | `test_theTenureHeroCarriesItsOwnBreathingRoomAndTheFixtureBranchDoesNot` | 1 |

One mutant per file, applied by exact substitution, reverted by its inverse (never
`git checkout --`, never stash or reset), with both directions and the byte round trip dry-run in
memory first; every `verify` line reads "restored (byte-identical to the pre-mutation copy)".

**The classifier was exercised, and it had a hole (Task 5's concern 3).** `w2-observer`'s first
form deleted only the `#if` line and left the `#else`/`#endif`, so the file did not compile. The
harness's build-failure test enumerated compiler-error PHRASES (`cannot`, `type`, `value`,
`missing`, `Build input`); `expected '}' at end of brace statement` is none of them, so the run
fell through to the `TEST FAILED` branch and was reported as "FAILED, BUT NOT BY the named test".
**It was not banked as a kill — the rule held — but the reason given was wrong**, and a wrong
reason is how a tooling result gets treated as a real one. Fixed by SHAPE rather than by adding
phrases: swiftc prints `File.swift:LINE:COL: error:` (with a column), XCTest prints
`File.swift:LINE: error: -[…]` (no column), and the test now matches the column form. Verified
against this wave's own logs: 22 column-form lines in the build-failure log, 0 in all thirteen
kill logs. The first attempt is kept as `w2-observer-attempt1-buildfailure.log`; the mutant was
rewritten to remove the whole fence (which compiles) and re-run to an assertion kill.

**Harness extraction.** The house runner's harness moved out of `mutants.sh` into
`mutant-harness.sh`, sourced by both it and this wave's runner, so plan 5's payload and this
wave's run through the same classifier. One behaviour change beyond the widening above, under
ruling R-4-2: `clean()` compares the modified set against a snapshot taken before the run instead
of requiring an EMPTY tree — a fix wave runs its mutants on top of uncommitted work, so "empty"
was never the right invariant.

**One noise source, named.** *(Corrected 2026-09-16 at close-out, from the re-review: `mutants-run.out` carries 13 "TREE NOT CLEAN" lines and one "tree clean", not five; the substance below stands — every drift line is a `.planning/` document and every mutant line reads "restored (byte-identical)". The `w2-observer` transcript line records attempt 1's tooling result; the kill is `w2-observer.log`.)* Thirteen of the thirteen `clean` lines report drift, and in every case
the drift is `.planning/…/copy-register.csv`, `method.md` or `part2-fixplanA-report.md` — the
documentation this same session was writing while the mutants ran in the background, never a
source file and never mutant residue (every `verify` in those same runs reads "restored"). The
snapshot was retaken and the final `clean`, after the last mutant, reads clean.


## 10 · Documents touched

| document | what changed |
|---|---|
| `.planning/audits/2026-09-14-copy-and-docs-audit/copy-register.csv` | **+2 rows** (903 → 905): `upcomingNoteFormat`, `upcomingTitleFormat`, status `final`, prototype-sourced, each with a `notes` line saying it was hand-filed and why the status diverges from the generator's rule |
| `.planning/audits/2026-09-14-copy-and-docs-audit/method.md` | dated note recording the two hand rows, the new total, the generator divergence, and R-X's clock divergence |
| `.planning/redesign/part2-fixplanA-report.md` | §1 strings line and commit count; §3 the wave's own executed total and the floor ruling; §4 the A7 Release correction (dated, quoting what it replaced) and the flag arithmetic 20 → **21**; §4 the shipped-defect bullet; §5 the notice-capture route correction (fixture, not live) plus the live walk, the R-3-4 Minor 2 line, the fix-wave mutant row; §7 the four parked items marked CLOSED with what closed them, the two Task-1/Task-2 doc minors marked OPEN deliberately, and the new founder line for the Release refusal silence |
| `scripts/ship-check.sh` | the floor-bump comment names the standing exception (own `chore(gate):` commit OR the plan's close-out docs commit) instead of being contradicted by its own history. **`MIN_IOS_TESTS` is unchanged at 2393** |
| `.superpowers/sdd/…/task-4-report.md` | R-4-2's three wordings, each corrected in place and dated |
| `.superpowers/sdd/…/fix-wave-report.md` | this report |

Scratch (gitignored, recorded here because the record must be committed somewhere):
`scratchpad/lane-tools/mutant-harness.sh` (new — the house harness, extracted and widened),
`scratchpad/lane-tools/mutants.sh` (sources it now), `scratchpad/lane-tools/fixwave-mutants.sh`
(new — this wave's thirteen).

Captures, in `$DROP/build/shots/`: `fixwave-notice-step1-home.png`,
`fixwave-notice-step2-pushed.png`, **`fixwave-notice-after-pop.png`** (the deliverable),
`fixwave-notice-after-pop-round1latch.png` (the control), plus the `-t2fixwave` / `-t2fixwave2`
fixture sets.


## 11 · Concerns

1. **The live walk proves the ORDER through a seam, not through `SettlementService`.** The seam
   reproduces `applyObligationResult`'s write-then-refresh exactly, and the control build shows
   the round-1 latch failing the same walk — but the real path still cannot be walked, because
   reaching a `SettleResult` means `ConsequenceService`/`SettlementService`, money-path files.
   The plan's staged DEBUG-seam proposal for the founder (report §4) is still the only way to
   close that last inch. *Labelled: the mechanism is verified-in-code and the walk is a
   measurement; the identity of seam-order and settle-order is my reading of both call sites, not
   an executed settle.*
2. **A notice now survives an arbitrary number of refreshes until something draws it.** That is
   the fix, and it is also a new shape: if a notice is written while Home is not the visible tab,
   it waits, and the member sees it whenever they next land on Home. I believe that is right (the
   sentence is about their money and is still true), but it is a behaviour the plan never
   explicitly ruled on, and it is the founder's to confirm.
3. **`.onAppear` on the caption is SwiftUI's definition of "drawn", not the member's eye.** A
   caption inside a scrolled-off region of the idle sheet still reports. Nothing in this wave can
   distinguish the two, and the alternative (a visibility reader) would be a far larger surface.
   Stated so it is not mistaken for a stronger claim than it is.
4. **W-4 said "eight opt-outs"; the code says seven pills** (nine `haptic: .none` lines in all,
   two of them `TitheQuietLink`'s). The comment enumerates both numbers. Flagged as a correction
   to the ruling rather than applied silently.
5. **W-3's `final` status diverges from the register generator's own rule** (formats → `derived`).
   Filed as W-3 directs, with the divergence written into both the `notes` column and the method
   note, so a regeneration that flips them back is visibly a regeneration and not a decision.
6. **Two doc minors from Tasks 1 and 2 are still open** (plan report §7 items 5 and 6). W-5 did
   not carry them; they are corrections to task-report prose that no live document repeats. Named
   rather than closed quietly.
7. **The fixture `cmp` BASE is Task 2's captures, not a fresh BASE build.** Rebuilding `5b2f262`
   in a worktree would have been the stronger proof; instead I verified by `git log` that no
   commit between `551c3a2` and `5b2f262` touched any file these fifteen nodes render. That is a
   reasoned base, and it is stated as one.
8. **The copy register is a CRLF file, and my first write of it was not.** Python's text-mode
   read/write normalised all 904 line endings, so the first commit (`389c17d`) rewrote the whole
   file for a two-row addition. Caught by reading `git show --stat` rather than trusting the
   edit; the bytes were restored with an explicit `\n` → `\r\n` pass and the commit amended
   (`3c37453`), after which the register's diff against the pre-wave commit is exactly **+2
   lines, 0 deletions**. No `git checkout --`, reset or stash was used. Recorded because the
   next worker editing this file with a script will hit the same thing.
9. **`.planning/STATUS.md` and `.continue-here.md` were NOT updated.** The wave's rulings name the
   plan report and the register; the lane's session handoff is the controller's to stamp with
   `3c37453`.
