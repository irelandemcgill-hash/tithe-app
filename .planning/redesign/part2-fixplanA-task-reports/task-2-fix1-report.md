# Fix Plan A · Task 2, fix round 1 — report

Branch `redesign-2026-09`, from `d1abdc9` (the docs commit on top of Task 2's `ceaaa5f`);
committed as **`6c631fc`**. 2026-09-15.

Rulings applied: **R-U** (ledger byte-identity), **R-V** (the notice is retired by the next
refresh), **R-W** (`ObLapsedScreen` draws the notice), **R-X** (the upcoming title carries its
day), **R-Y** (the `startReclaiming` double haptic), **R-AA** (the carried card's placement),
**R-AB** (minors 8–12). **R-Z** is recorded below and carries no code, as ruled.

Every claim is labelled *verified-in-code* (a `file:line` against the committed file), *asserted*
(someone else's number, quarantined as theirs), or *not-yet-checked*.

---

## 0 · Headline

| | |
|---|---|
| Fixture byte-identity | **14 / 14 nodes byte-identical by `cmp`**, including `ledger` (round 0's one failure) |
| Focused suite | **242 passed, 0 failed, 0 skipped** |
| Full iOS suite | **2,362 passed, 0 failed, 4 skipped** (lane sim erased first) |
| Mutants | **13 applied, 13 KILLED**, each reverted by its inverse substitution |
| Money path | untouched — `MoneyPathDigestPinTests` green; `SessionService.swift` unedited |
| HomeView flag sites | 19 → **20**, each with a bare `#else` (`RedesignFlagPinTests` green) |
| New member-facing strings | **none** |

---

## 1 · Per ruling, what changed

### R-U — `ledger` is byte-identical (Critical 1). *verified-in-code*

**Two measurements, and the first one disproved the ruling's own prescription. Reported, not
smoothed over.**

R-U named plan 8's shape: `GeometryReader` → `ScrollView` → a floor `Layout` reporting
`max(natural, regionHeight)`. I applied it exactly (a sibling `LedgerScrollFloor`, not an import
of the Habits symbol) and re-measured:

| attempt | `ledger` vs `ledger-t2before.png` |
|---|---|
| round 0's bare `ScrollView` | 3,786 px (0.120%), max channel delta 207 |
| **plan 8's shape, as ruled** | **3,786 px, max channel delta 207, best-fit dy 0 — unchanged** |
| the scroll gated on overflow (landed) | **byte-identical** |

That the number did not move by a single pixel is what identifies the cause, and it is not the
proposal the column resolves against — it is the scroll layer itself. A `ScrollView` hosts its
content in its own rasterised layer; text laid out at a fractional y renders one sub-pixel
differently there than drawn straight into the column. No floor can fix that, because the floor is
*inside* the layer. Band analysis (`scratchpad/lane-tools/band-fix1.mjs`): one 15pt band at pt
376–391 with max delta 207 — a whole glyph edge present in one capture and absent in the other —
plus four 17pt bands at max delta 13. Best-fit vertical shift search over the rows' band: dy = 0
minimises, so the shift is strictly sub-pixel (round 0's −0.45 device px, *asserted* by the review,
is consistent with what I measured).

**Landed shape** — `Tithe/Screens/Redesign/ObligationScreens.swift:596-613`:
`ViewThatFits(in: .vertical)` with two candidates. Candidate 1 is the **verbatim pre-Task-2
shape** (`rowsColumn` + `Spacer(minLength: Metrics.gap)`, `:604`), so a record that FITS renders
with no scroll view anywhere in the tree. Candidate 2 is plan 8's shape (`:607-612`), where the
floor earns its keep. `ViewThatFits` measures the first candidate's *ideal* height against the
available space, which is exactly the "does it overflow" question.

- `LedgerScrollFloor` — `ObligationScreens.swift:673`. One difference from `HabitsScrollFloor`,
  measured not transcribed: the natural height is measured against an **unbounded** height, not
  against `regionHeight`. A ledger row's label wraps, and a `VStack` handed less height than its
  content compresses the compressible children — so measuring against the region made
  `$10 to American Red Cross` truncate to `$10 to American Red Cro…` *inside* the scroll where it
  wrapped outside it. Seen in the 15-row diagnostic capture
  (`t2fix1ledger-overflow-diag-truncating.png`), fixed, re-captured
  (`t2fix1ledger-overflow-diag.png`). The Habits column has no wrapping child and never hit it.
- `rowsColumn` extracted (`:627`) so the two candidates render ONE column, not two transcriptions.
- **The false comment is corrected in place, dated** (`:565-590`). It had claimed "no row and no
  control moved" and read the difference as antialiasing; the max channel delta is 207 and the
  rows did move sub-pixel. Written as a dated correction, not a silent edit.

**The overflow arm was verified by a diagnostic, not by reading.** `RedesignLedgerRow.fixture`
tripled to 15 rows (applied by exact substitution in `DebugScreenRouter.swift`, **reverted by the
inverse substitution**; `git status --porcelain` clean afterwards): the column scrolls, the
headline and the "Done" pill stay put, the wrapping label wraps.

### R-V — the notice is retired by the next refresh (Critical 2). *verified-in-code*

- `Tithe/Screens/Home/HomeView.swift:1419-1442` — inside `refresh()`, in a `#if REDESIGN_ENABLED`
  arm with a bare `#else`. **HomeView count pin 19 → 20**, arithmetic restated in the pin's own
  comment (`RedesignHomeFlowPinTests.swift`, `3 + 6 + 2 + 6 + 1 + 1 + 1 = 20`).
- **It is a latch, not a bare clear, and that is load-bearing.** `applyObligationResult` writes the
  notice and *then* calls `refresh()` (`HomeView.swift:1397`), so `obligationNotice = nil` at the
  top of `refresh()` would wipe the notice on the very refresh that puts it on screen — a silent
  money failure re-introduced by "fixing" it. The latch (`obligationNoticeHasRendered`, `:168`)
  lets a notice survive exactly the refresh its own act triggers and retires it on the next.
  Mutant (o) is precisely that mistake, and it dies.
- The two false comments are corrected, dated: `RedesignHomeFlow.swift:82-90` and
  `HomeScreen.swift:82-88`. Both had asserted the clear before any code did it.
- **Carried, not fixed** (as ruled): the SHIPPED `#else` renderer's own comment at
  `HomeView.swift:975-978` says "Cleared on the next refresh"; nothing clears it on that route
  either. Recorded in the plan's Carried list (already committed as `d1abdc9`) for the founder.

### R-W — `ObLapsedScreen` draws the notice (Important 3). *verified-in-code*

`ObligationScreens.swift:60` (`var notice: String = ""`) and `:96-107` (the same caption,
`TitheDark.ink62` / `subtitleSmall`, gated so the default draws nothing). Passed at
`RedesignHomeFlow.swift:115`. `obLapsed` **byte-identical** by `cmp`. Mutant (n) drops the
pass-through and dies.

### R-X — the upcoming title carries its day (Important 4). *verified-in-code*

`RedesignHomeMapping.upcomingTitle(start:end:locale:calendar:)` —
`RedesignHomeMapping.swift:224-238`, called at `:200`, format at `:341` (`"%@ %@ to %@"`, the
prototype's own shape from `Tithe Commit Flow.dc.html:113-117`). Round 0 had taken the title from
the shipped `HomeView.upcomingTimeLine`, which renders a clock interval with **no day**, on a
relevance window that runs a full 24 hours (`HomeView.upcomingRelevanceWindow`) — "8:00 PM" could
mean tonight or tomorrow night.

**The one recorded divergence:** the markup's clock is 24-hour ("Thursday 20:00 to 22:00"); this
renders the member's own locale short time style. The prototype's 24-hour clock is a design-tool
locale artefact, not copy (R-X), and a hard-coded 24-hour clock would be the app's only one.
Seeded capture reads **"Tuesday 9:19 PM to 11:19 PM"**. *(Corrected in fix round 2 under R-AF: this report first said "9:15 PM to 11:15 PM". The capture says 9:19; the number was mis-read off the screenshot, not mis-rendered by the app. Re-read against a crop of `t2fix1upcoming.png`.)* Pin: a seeded Thursday (17 Sep 2026)
renders a title beginning "Thursday". Mutant (s) drops the weekday and dies in two classes.

Not changed: the shipped card's own line, and `HomeView.upcomingTimeLine` itself.

### R-Y — the `startReclaiming` double haptic (Important 5). *verified-in-code*

`haptic: .none` at the three pill sites: `HomeScreen.swift:701`, `:753`,
`HomeIdleScreen.swift:168`. `beginSetupFlow` keeps its own `TitheHaptics.action()` (it also feeds
the shipped heroes).

`testNoIntegrationHapticReachesAPillWithoutOptingOut` now **reaches the supplier boundary the
review found outside it**. Two changes: `Tithe/Screens/Home/HomeView.swift` joins the supplier
file set, and the resolver gains a **second hop** (`supplierMember`) that resolves `actions.foo`
to whatever the `RedesignHomeActions(...)` construction passes for `foo`, then asks `fires()` in
the source where that construction lives. The detected set is now five, re-derived on every run:

```
ShieldScreen.stayAction · ExitConfirmScreen.moveAction · FulfillScreen.transferAction
RedesignHomeScreen.startReclaiming · HomeIdleScreen.startReclaiming
```

Opt-out arithmetic, restated in the assertion: 5 resolved consumers + 1
(`StartingScheduleScreen.primaryAction`, two hops through a `ScheduleWriter` *value* rather than a
struct member, so the resolver still cannot see it — named) + 1 (`RedesignHomeScreen`'s SECOND
`startReclaiming` pill: `idleBlock` and `emptyBlock` both draw one from the same parameter) = **7**
opted-out call sites. Mutant (v) removes one `.none` and dies.

### R-Z — the repeat identical refusal. **Recorded only, no code.** *verified-in-code (the cause)*

The observer is the shipped `.onChange(of: sessionService.lastStartRefusal)`, outside every `#if`
(`HomeView.swift:856-858`). SwiftUI's `onChange` fires on a *change*; `SessionService.swift:263`
re-assigns the same value, so a member who is refused twice in a row for the same reason is told
once. Fixing it needs `SessionService` (off limits under the money-path/session-engine gate) or a
Release change. **Carried, per R-Z:** *"a repeat identical refusal is silent on both routes
(`SessionService.swift:263` re-assigns the same value)"*. Not fixed here. No file was touched for
this ruling.

### R-AA — the carried card's placement (Important 7). *verified-in-code*

Round 0 transcribed the card into the standard variant and routed `.idle` + a carried standing
there so it would be seen. The review found the cure was no cure: the standard variant's own
`.empty` capture clipped the card under the tab bar, one state over.

What landed:

| file:line | change |
|---|---|
| `HomeScreen.swift:1138` | **`HomeCarriedStandingCard`** — the card as ONE type. Neither host keeps a second copy of the drawing. |
| `HomeScreen.swift:927-935` | the standard variant's `.carried` arm composes it. |
| `HomeIdleScreen.swift:267-275` | **the record sheet draws it**, where `05-home.md:44-46` puts it, gated on `hasCarriedStanding` (`:69`) with every value defaulting to `""`/`0` — the same absent-by-default shape as `notice: String = ""`, so `homeIdle` does not move by a byte. |
| `HomeIdleScreen.swift:195-229` | the sheet forks on `respectsBottomInset`: the **live** arm ends the sheet at the screen's own bottom and scrolls its column (the source's `padding-bottom: 80` moved INSIDE the scroll content, so the bar's clearance is scrollable rather than stolen from the visible region); the **fixture** arm keeps the literal 754pt panel and no scroll view at all. |
| `RedesignHomeFlow.swift:136` | the routing is back to `if standing == .alert` — a carried standing no longer diverts Home to the standard variant. |
| `HomeScreen.swift:336-339` | the standard column reserves the floating tab bar's own height, **live route only**. Measured: without it the last module can be scrolled only until the content's bottom meets the viewport's, which leaves it under the floating bar. |

**Acceptance, and where I could not meet it as written — flagged.** R-AA asks for "a capture at
day 2 with no history in which the whole card clears the shipped tab bar **at rest**, plus a
capture with history."

*Verified-in-code:* "no history" is `HomeInputs.noHistory` ← `ledgerNarrative.reclaimed.isEmpty`
(`HomeView.swift:421, :444`), and `HomeStateResolver.swift:68` resolves that to `.empty`. `.empty`
is a **standard-variant** state (`RedesignHomeFlow.swift:95`); the Commit-Flow record sheet is
reached only from `.idle`, which by construction requires history. So the no-history capture is
necessarily the standard variant, not the sheet — the two acceptance captures cannot both be
sheet captures.

On that screen the card cannot clear the bar at rest. The arithmetic, measured off the captures:
the state block is a fixed 472pt box (`05-home.md`'s own `min-height:472`), `.empty` adds its
`padding-top: 64` sub line, the card's gap is 26 and the card is 151pt tall — the card's top lands
at ~703pt and the floating bar's top at ~800pt, so clearing at rest needs ~64pt that only the
prototype's own 472 / 64 / 26 values can supply. Reordering does not help either: putting the card
above the empty sub simply clips the sub instead.

What I did instead, and what the captures show:
- `t2fix1carried-standard.png` — at rest, the card's lower third is under the bar.
- `t2fix1carried-standard-scrolled.png` — **after a short scroll the whole card (figure,
  "delivered", track, "1 day remaining", CARRIED) is fully clear of the bar**, which is what the
  new bottom inset buys. Before the inset it could not be brought clear at all.
- `t2fix1carried-idle.png` / `t2fix1carried-idle-scrolled.png` — the with-history pair, on the
  record sheet, same story: reachable and fully clear once scrolled.

**Controller call needed:** accept "reachable and fully clear once scrolled" on `.empty`, or rule
a change to the prototype's 472 / 64 / 26 geometry for that one state. I did not make that call.

### R-AB — minors 8–12. *verified-in-code*

| item | what landed |
|---|---|
| (8) the misplaced comment at `HomeIdleScreen.swift:195-198` | gone — the whole block was rewritten for the sheet fork, and the carried-card comment now sits on the carried card (`:262-266`). |
| (9) "delivered"/"Carried" re-minted | now DATA: `RedesignHomeContent.carriedDeliveredLabel` / `.carriedEyebrowLabel` (`:95`, `:97`), supplied from `CopyBank.Home.deliveredCaption` / `.carriedLabel` at `RedesignHomeMapping.swift:190-191`. The screen file mints neither; the pin asserts the literals are ABSENT from `HomeScreen.swift`. |
| (10) empty ledger + idle notice uncaptured | two DEBUG seams, both purely presentational: `HomeSeed.emptyLedger` (`:61`) → `DebugScreenRouter.swift:686`, and `HomeSeed.notice` (`:55`) → `DebugScreenRouter.swift:448`. **The notice seed writes the STRING only** — no record, no `SettleResult`, no settlement driven, so the lane's "never execute or simulate money movement" rule holds and the caption still gets a photograph. Captures below. |
| (11) `upcomingTitleTracking` computed at the call site | now a ladder rung: `TitheTypography.RedesignTracking.bodyMedium` (`TitheDesignSystem.swift:950`, 17 × −0.015), used at `HomeScreen.swift:835`; the call-site constant is deleted, not shadowed. The FACE divergence (markup says weight 500, `bodyMedium` is Roman 17) is unresolved and re-reported on the rung itself. |
| (11b) chevron not `accessibilityHidden` | `HomeScreen.swift:854`. |
| (12) `ledgerUnreadable` set on a schedule-store failure | **left, as ruled**, and noted: `HomeView.swift:1447` routes a schedule-fetch failure to the same `ledgerUnreadable` flag the ledger uses. It is honest (Home says it cannot read rather than saying there is nothing), but the flag's *name* now covers two stores. A rename is a Release-behaviour-neutral refactor and is not this round's. |

---

## 2 · `cmp` table — the fixture route

Captured through `-titheScreen <node>`, same simulator, same status-bar override, fresh install
per launch. `scratchpad/lane-tools/capture-fixplanA-t2.sh final`; before files are round 0's own
`$DROP/build/shots/<node>-t2before.png` (pre-Task-2), after files
`$DROP/build/shots/<node>-t2final.png`. Verified three times across the round (`fix1`, `fix3`,
`final`); the `final` run is the one after the lane sim was erased for the full suite.

| node | result |
|---|---|
| `homeIdle` | byte-identical |
| `homeFailure` | byte-identical |
| `obOutstanding` | byte-identical |
| `obDayTen` | byte-identical |
| `homeActive` | byte-identical |
| `homeActiveBound` | byte-identical |
| `homeSoon` | byte-identical |
| `homeReclaimed` | byte-identical |
| `obPending` | byte-identical |
| `obVerified` | byte-identical |
| `homeEmpty` | byte-identical |
| `homeUnreadable` | byte-identical |
| `obLapsed` | byte-identical |
| `ledger` | **byte-identical** (round 0's one failure, closed) |

**14 of 14.** A note on the count: the dispatch asked for "all 14 nodes of round 0 plus
`obLapsed`", i.e. 15. `obLapsed` was already inside round 0's fourteen
(`capture-fixplanA-t2.sh`'s `NODES` list, and §5 of the round-0 report). The set is the same one;
it is 14 nodes, not 15, and every one of them is identical. Stated rather than padded.

---

## 3 · Seeded captures — looked at, described

All in `$DROP/build/shots/`.

| file | what it shows |
|---|---|
| `t2fix1carried-standard.png` | **carried, day 2, NO history** (`.empty`, standard variant), at rest. "Start with what your attention is worth." + the pill, "Your first session starts the count.", then the outlined card: **"0 of 750 steps"** Bold 22, **"delivered"** at 0.72. The card's lower third (track, "1 day remaining", CARRIED) is under the floating bar — see R-AA's flagged item. |
| `t2fix1carried-standard-scrolled.png` | the same screen after a short scroll: the **whole** card clears the bar — figure, "delivered", the empty 5pt track (nothing delivered on a fresh simulator, which is the truth rather than a fabricated fraction), **"1 day remaining"** at 0.62 and **CARRIED** tracked-caps at 0.56 on the same baseline, with clear space below. |
| `t2fix1carried-idle.png` | **carried, day 2, WITH history** (`.idle`, the Commit-Flow record sheet). The sheet at its resting 583: drag handle, **"2h 30m"**, RECLAIMED THIS MONTH, "+1h from August", then the card beginning. This is the placement `05-home.md:44-46` specifies, which round 0 had abandoned. |
| `t2fix1carried-idle-scrolled.png` | the same sheet scrolled — the card fully clear of the bar. Before this round the sheet did not scroll at all and the card was simply cut. |
| `t2fix1upcoming.png` | **a session 120 minutes out.** The `#241A18` cell under the pill: **"Tuesday 9:19 PM to 11:19 PM"** — the weekday R-X requires — with **"$25 to Future if it ends early"** at 0.58 and the (now accessibility-hidden) chevron. |
| `t2fix1ledgerEmpty.png` | **the empty ledger**, fixture route (`-titheScreen ledger -titheSeedLedgerEmpty`): "Every Tithe." and one line, **"Your tithes will appear here."** (`CopyBank.Ledger.empty`), the "Done" pill where it always is. Do-NOT #9 honoured — this is its own state, not the unreadable one. |
| `t2fix1homeIdleNotice.png` | **the idle sheet's obligation caption**, fixture route (`-titheScreen homeIdle -titheSeedHomeNotice`): under "42h 18m / RECLAIMED THIS MONTH / +8h 12m from July", the caption **"Your bank reversed the transfer. It stays open until you move it."** in `ink62`. Round 0 had no notice capture at all. No settlement was driven to produce it. |
| `t2fix1ledger-overflow-diag-truncating.png` | diagnostic, 15 rows, floor measuring against the region: the wrapping label truncated to "$10 to American Red Cro…". |
| `t2fix1ledger-overflow-diag.png` | the same diagnostic after the fix: the label wraps, the rows scroll, the headline and "Done" stay put. Diagnostic reverted by its inverse substitution. |

---

## 4 · Test counts

From `xcrun xcresulttool get test-results summary`.

- **Focused set** (`Test-Tithe-2026.09.15_19-39-54--0400.xcresult`): **242 passed, 0 failed, 0
  skipped.** Classes: `RedesignFixPlanAPinTests`, `RedesignHomeMappingTests`,
  `RedesignHomeFlowPinTests`, `RedesignFlagPinTests`, `HomeCopyPinTests`,
  `ObligationScreensPinTests`, `OtherTabsPinTests`, `WorthyHabitsPinTests`,
  `MoneyPathDigestPinTests`, `HomeScreensPinTests`, `RedesignDesignLinterTests`,
  `RedesignCorpusAccessibilityTests`, `HomeIdleScreenPinTests`, `DebugScreenRouterPinTests`,
  `TithePrimitivesPinTests`, `RedesignObligationFlowPinTests`, `ReleaseFixtureBoundaryPinTests`,
  `HomeSeedTests`. `testNoIntegrationHapticReachesAPillWithoutOptingOut` is inside the first.
- **Full iOS suite**, lane sim erased first (`Test-Tithe-2026.09.15_19-37-20--0400.xcresult`):
  **2,362 passed, 0 failed, 4 skipped, 0 expected failures.**

### The full suite earned its keep — a red test round 0 shipped

The first full run was **2,360 passed / 1 failed**:
`HomeSeedTests.test_captureSeedsParseAndRangeCheck`. Round 0 deliberately widened
`-titheSeedHomeUpcoming`'s ceiling from 60 to a week (row A5 — 60 was exactly
`HomeView.imminentThresholdMinutes`, so the seed could never reach `.upcomingRelevant`), and left
the assertion `XCTAssertNil(upcomingMinutes(… "90"))` standing. Round 0's focused set did not
include `HomeSeedTests`, so nobody saw it. The code change is right and was ruled; the assertion
was stale. Corrected with a dated note in the test itself (`HomeSeedTests.swift`), plus ceiling
coverage (10,080 accepted, 10,081 refused) and a new
`test_theFixRoundOneCaptureSeamsParse` for R-AB's two seams.

---

## 5 · Mutants

`scratchpad/lane-tools/fixplanA-task2-fix1-mutants.sh`; logs
`task-2-logs/fix1-mutant-{n..z}.log`, `fix1-mutants-{1..4}.out`. Each applied by an EXACT string
substitution and reverted by the INVERSE substitution — no `git checkout --`, no stash, no reset.

| # | mutant | killed by |
|---|---|---|
| n | `notice:` dropped from the `ObLapsedScreen` call — a withdrawn transfer that lands on `obLapsed` says nothing again | `RedesignFixPlanAPinTests` |
| o | R-V's latch dropped for a bare `obligationNotice = nil` — the clear fires on the refresh `applyObligationResult` itself triggers, so the member never sees the notice | `RedesignFixPlanAPinTests` |
| p | the card removed from `HomeIdleScreen`'s sheet — the Commit-Flow variant silent for the whole earn-back again | `RedesignFixPlanAPinTests` |
| q | "delivered" re-minted in `HomeScreen.swift` — the card's words get two sources | `RedesignFixPlanAPinTests` |
| r | `.accessibilityHidden(true)` dropped from the chevron | `RedesignFixPlanAPinTests` |
| s | the weekday dropped from the composed upcoming title — R-X reverted | `RedesignFixPlanAPinTests` + `RedesignHomeMappingTests` |
| t | `ViewThatFits` dropped, scroll unconditional — R-U reverted, `ledger` stops matching | `RedesignFixPlanAPinTests` |
| u | the mapping mints the card's words instead of reading `CopyBank` | `RedesignHomeMappingTests` |
| v | one of R-Y's three `haptic: .none` removed — the extended two-hop scan must SEE it | `RedesignFixPlanAPinTests` |
| w | round 0's routing restored (`standing == .alert \|\| standing == .carried`) | `RedesignFixPlanAPinTests` |
| x | the whole R-V flag site removed — the count arithmetic must be load-bearing | `RedesignFixPlanAPinTests` + `RedesignHomeFlowPinTests` |
| y | the live bottom inset removed — the standard column's last module unreachable | `RedesignFixPlanAPinTests` |
| z | the floor measures against `regionHeight` — the wrapping ledger label truncates inside the scroll | `RedesignFixPlanAPinTests` |

**13 applied, 13 KILLED.**

**One tooling failure, recorded rather than hidden.** Mutant (x)'s first substitution pair was
written against the wrong anchor (it did not account for the doc comment between the `#if` and the
`if`): the apply printed `EXPECTED EXACTLY ONE MATCH, found 0`, the mutation applied only
partially, and the revert then left a DUPLICATED `#if REDESIGN_ENABLED` in `refresh()` — the flag
count went to 21. Caught by re-reading `refresh()` and the flag count immediately after the run,
repaired by hand, the mutant's substitutions rewritten against correct anchors, and (x) re-run
clean. The "KILLED" in `fix1-mutants-3.out` for (x) is therefore a tooling result; the one in
`fix1-mutants-4.out` is the code result. Count pin back at **20**; `git diff` on `HomeView.swift`
is 29 insertions, 0 deletions, exactly the intended change.

---

## 6 · Constraints

1. **No new member-facing string.** The only strings added are `CopyBank.Home.deliveredCaption`,
   `CopyBank.Home.carriedLabel` (both shipped, now read instead of re-minted) and
   `Copy.upcomingTitleFormat = "%@ %@ to %@"` — the prototype's own shape, settled as the
   prototype's by R-C and applied by R-X, not a P-item. Nothing was rewritten or shortened.
2. **Every `#if REDESIGN_ENABLED` carries a bare `#else`** — `RedesignFlagPinTests` green.
   HomeView count pin **19 → 20**, arithmetic in the comment.
3. **The nine money-path files and `SessionService.swift` untouched** — `MoneyPathDigestPinTests`
   green; `git diff --name-only` contains neither. Nothing in this round executes or simulates
   money movement, including the notice capture seam.
4. **Byte-identity** — 14 of 14, §2.
5. **Named mutants with logs** — §5, 13 of 13 killed.
6. **Tests** — focused set and the FULL suite, §4.
7. **Restricted git** — one commit; no push, reset, stash, clean or `checkout --`. Every mutant and
   the one diagnostic reverted by an inverse substitution; `git status --porcelain` after each run
   shows only the intended change set (14 modified files, no additions, no deletions).

---

## 7 · Concerns

1. **The no-history carried capture does not clear the tab bar at rest** (R-AA's acceptance
   sentence). `.empty` is a standard-variant state and the Commit-Flow sheet is unreachable from
   it; on the standard column the card cannot clear at rest without moving the prototype's 472 /
   64 / 26 values. Reachable and fully clear once scrolled, captured both ways. **Needs a
   controller call.** §1/R-AA.
2. **Plan 8's shape did not close R-U on its own**, and the measurement says why: the difference is
   the scroll LAYER, not the proposal. The landed answer is the shape plus an overflow gate. If the
   house wants the Habits floor to be the single idiom, that idiom needs the gate too — the Habits
   shell's `scrolls: Bool = false` is that gate by another name, set by hand at each call site.
   Worth a line in the QA agent's memory alongside round 0's compositing note.
3. **A wrapping child inside `HabitsScrollFloor`'s exact form truncates.** The Habits copy measures
   against `regionHeight`; that is safe only because its column has no wrapping child. If a
   wrapping row is ever added there, it will truncate silently. *not-yet-checked* against the
   Habits arms — I did not re-measure that phase.
4. **`ledgerUnreadable` now names two stores** (R-AB (12), left as ruled). Honest behaviour, a name
   that has outgrown itself.
5. **`.lifecycleInProgress` is still a silent refusal** (round 0's P-4, unchanged). `CopyBank` has
   no string for "a session is already running" and this round writes none.
6. **A repeat identical refusal is silent on both routes** (R-Z). Carried, needs `SessionService`
   or a Release change.
7. **The notice reaches three of five redesign Home variants** (round 0's P-5, improved by R-W).
   `RedesignHomeScreen`, `HomeIdleScreen` and now `ObLapsedScreen`. `HomeSoonScreen`,
   `HomeReclaimedScreen` and `ObPendingScreen` still draw no caption, so a refusal during
   `.startingSoon` is still silent. One file plus one, mechanical, outside this round's list.
8. **The upcoming cell's face divergence stands.** The markup says `font-weight:500`;
   `TitheTypography.bodyMedium` is Roman 17. Only the TRACKING moved to the ladder this round; the
   face is re-reported on the new rung, not reconciled.
9. **The deviation round 0 recorded is withdrawn.** Round 0 reported "the carried card renders in
   the standard variant's column, a deviation from `05-home.md:44-46`". After R-AA it renders in
   the record sheet, as specified. The deviation no longer exists and the old report's §9 item 6
   should be read as superseded by this one.
10. **A compound debt still shows its primary metric only** (round 0's P-9, unchanged).
    `HomeView.standingCards` returns two cards for a compound debt on the shipped route.

---

## 8 · Logs and tools

`.superpowers/sdd/2026-09-15-redesign-fix-plan-a/task-2-logs/`: `fix1-build-ru.log`,
`fix1-build-ru2.log`, `fix1-build-{1..4}.log`, `fix1-ledger-overflow-diag{,2}.log`,
`fix1-capture{,2,3,-final,-seeded}.log`, `fix1-focused-1.log`, `fix1-focused-final.log`,
`fix1-full-suite.log`, `fix1-full-suite-2.log`, `fix1-mutant-{n..z}.log`,
`fix1-mutants-{1..4}.out`.

Tools (untracked, `scratchpad/lane-tools/`): `capture-fixplanA-t2-fix1.sh`,
`fixplanA-task2-fix1-mutants.sh`, `band-fix1.mjs` (per-row diff bands with max channel delta),
`band2.mjs` (best-fit vertical shift), `band3.mjs` (x-extent and sample pixels), `cropy.mjs`.

---
---

# Fix round 2 — report

Branch `redesign-2026-09`, from `6c631fc`; committed as **`b7f23f7`**. 2026-09-15.
Scope is exactly the three rulings the re-review produced: **R-AD** (the notice reaches the last
three Home surfaces), **R-AE** (mutants (y) and (z) re-run on a tree that compiles), **R-AF**
(three stale comments, and this report's own mis-read time). The re-review's thirteen closed
findings are untouched.

Everything below is *verified-in-code* against the committed file unless labelled otherwise.

## Headline

| | |
|---|---|
| Fixture byte-identity | **14 / 14 nodes byte-identical by `cmp`** |
| Focused suite | **242 passed, 0 failed, 0 skipped** |
| Mutants this round | 4 new (R-AD) — **3 killed, 1 (`ad-caption`) half-killed; corrected in fix round 3, see §2** — plus (y) and (z) re-run and KILLED by assertion |
| HomeView flag sites | **20**, unchanged — no new flag site, so the count pin's arithmetic does not move |
| New member-facing strings | **none** — no new string of any kind; the notice is the same `CopyBank.Obligation` value already in flight |
| Money path | untouched — `MoneyPathDigestPinTests` green; `SessionService.swift` unedited |

## 1 · R-AE — mutants (y) and (z), re-run on a clean tree

The re-review is right and the old logs prove it: both
`task-2-logs/fix1-mutant-y.log` and `-z.log` ended in

```
The following build commands failed:
	SwiftDriver Tithe normal arm64 com.apple.xcode.tools.swift.compiler
```

— i.e. mutant (x)'s botched revert had left a duplicated `#if REDESIGN_ENABLED` in
`HomeView.swift`, so (y) and (z) never compiled and their "KILLED" was the script's `TEST FAILED`
grep matching a **build** failure. A mutant that does not compile proves nothing. Round 1's
headline "13 killed" was therefore 11 proven and 2 unproven.

Re-run on the clean tree at `6c631fc`, logs **replaced in place**:

| mutant | pin | line | assertion |
|---|---|---|---|
| (y) the live bottom inset removed | `RedesignFixPlanAPinTests.test_theCarriedStandingIsNoLongerEmpty` | `:636` | `XCTAssertTrue failed - the live column reserves the floating bar's height so its last module is reachable` |
| (z) the floor measures against `regionHeight` | `RedesignFixPlanAPinTests.test_theLedgerScrolls` | `:790` | `XCTAssertTrue failed - the natural height is measured unbounded, or a wrapping row truncates in the scroll` |

*(Line numbers pinned to their commits in fix round 3 under R-AI. `RedesignFixPlanAPinTests.swift`
has grown above these two assertions in every round since, so a bare number is only ever true of
one commit:*

| assertion | `6c631fc` | `b7f23f7` | this round's commit |
|---|---|---|---|
| (y) *"the live column reserves the floating bar's height…"* | `:636` | `:662` | `:704` |
| (z) *"the natural height is measured unbounded…"* | `:790` | `:816` | `:858` |

*Ruling R-AE cites the re-run logs' numbers, which are `6c631fc`'s. All six are correct, for three
different commits. Stated as a table rather than a single number so the next reader is not sent to
the wrong line — and taken as the argument for citing a SYMBOL, not a line, in a file under
active growth.)*

Both fail by name, at the two lines R-AE names, with the intended message and no build error.
`git status --porcelain` clean after the run. **Round 1's "13 applied, 13 killed" now stands.**

**And the lesson is in the tooling, not just the log.** `fixplanA-task2-fix2-mutants.sh`'s `run()`
no longer treats `TEST FAILED` as a kill: a kill must ALSO carry a
`RedesignFixPlanAPinTests test_…] failed` line, and a `TEST FAILED` without one reports
`*** BUILD FAILED, NOT A KILL ***`. That check earned its keep immediately — see §3.

## 2 · R-AD — the notice reaches the last three Home surfaces

Round 1 closed the caption on three of the six redesign Home surfaces. The three left silent were
`HomeSoonScreen`, `HomeReclaimedScreen` and `ObPendingScreen` — so a withdrawn transfer, a bank
that needed relinking or a refused start that landed while a session was about to begin, had just
finished, or had money actually in flight, said nothing at all. The last of those is the worst of
the three: `obPending` is the screen a member sits on *while the transfer is moving*.

All three take the R-W shape — `notice: String = ""`, absent by default:

| file:line | change |
|---|---|
| `Tithe/Screens/Redesign/HomeCommitFlowScreens.swift:43`, `:51` | `HomeSoonScreen.notice`, threaded to the shared layout. |
| `…:81`, `:89` | `HomeReclaimedScreen.notice`, the same. |
| `…:117`, `:288-300` | `HomeCommitFlowLayout.notice` + `noticeLine` — ONE caption line in the record sheet, `TitheDark.ink62` / `subtitleSmall`, byte-for-byte the same view as `HomeIdleScreen.noticeLine` and `RedesignHomeScreen.noticeLine`. Drawn after the reclaimed block, before the pending-transfer widget. |
| `Tithe/Screens/Redesign/ObPendingScreen.swift:42`, `:99-111`, `:179` | `notice` + the same caption under the record's two cells, with its own preceding gap **inside** the gate so an absent notice adds no spacer either. `Metrics.noticeGap = 26`, the only gap value that column uses between blocks (`:104`'s own). |
| `Tithe/Screens/Redesign/Integration/RedesignHomeFlow.swift:170`, `:182`, `:191` | the three pass-throughs. |
| `Tithe/Debug/DebugScreenRouter.swift:562`, `:572`, `:579` | `-titheSeedHomeNotice` reaches the three fixture nodes too, so the caption can be looked at on this route. Absent by default. |

**No new flag site, no new string, no new primitive.** Every fixture node is `cmp` identical (§4).

### The pin

`RedesignFixPlanAPinTests.test_theNoticeRendersOnTheRedesignSurface:511-541`. Two changes, both
because round 1's version could not have caught this:

- The screen loop grew from two files to **four** — every Home surface that can host the notice —
  and now also asserts each draws it in `TitheDark.ink62`, so a screen cannot invent a tone.
- The flow's pass-through is asserted **per screen**, inside the construction's own argument list.
  Round 1 asserted `flow.contains("notice: notice")`, which a single surviving call site satisfies
  — exactly the kind of assertion that let three screens stay silent while the pin stayed green.

### Mutants

`scratchpad/lane-tools/fixplanA-task2-fix2-mutants.sh`; logs `task-2-logs/fix2-mutant-*.log`,
`fix2-mutants.out`, `fix2-mutants-adsoon.out`. One per screen, plus one that keeps every
pass-through and removes the drawing.

| mutant | what it reverts | round 2's result |
|---|---|---|
| `ad-soon` | the flow stops handing `HomeSoonScreen` the notice | KILLED — *"the flow must hand HomeSoonScreen the notice — round 1 left it silent"* |
| `ad-reclaimed` | the same for `HomeReclaimedScreen` | KILLED — *"…hand HomeReclaimedScreen the notice…"* |
| `ad-pending` | the same for `ObPendingScreen` | KILLED — *"…hand ObPendingScreen the notice…"* |
| `ad-caption` | every pass-through survives; the two screens simply draw nothing | **HALF KILLED.** Its `ObPendingScreen` half died; its **Commit-Flow half SURVIVED** |

> **CORRECTED 2026-09-15 (fix round 3, ruling R-AI).** This table first read "4 applied, 4
> KILLED". That was wrong, and round 2's own log says so: `fix2-mutant-ad-caption.log` carried
> **one** `error: -[TitheTests…]` line, naming only `ObPendingScreen`. `ad-caption` mutated TWO
> files at once, so one dead half masked one live half — and the live half was live because the
> pin asserted the token `noticeLine`, which the `private var` DECLARATION satisfies with the
> call deleted. I bundled two files into one mutant and then read a single kill as covering both.
> A mutant that touches two files can only ever prove as much as its weakest half. Split into
> four in fix round 3, where the Commit-Flow half survived a second time against my first
> corrected pin before the pin was made right. See the fix round 3 section.

**Round 2's true score: 4 applied, 3 killed, 1 half-killed.** Each was reverted by its inverse
substitution.

## 3 · The one tooling failure this round, recorded

`ad-soon`'s first substitution pair was written without the two comment lines that sit between
`respectsBottomInset:` and `notice:` in that arm, so it matched nothing: the script printed
`EXPECTED EXACTLY ONE MATCH, found 0`, the mutation never applied, and the run reported
`*** SURVIVED ***`. **That "SURVIVED" was a tooling result, not a code result** — `git diff` on
`RedesignHomeFlow.swift` immediately afterwards showed the tree exactly as intended, so nothing
had been mutated to survive. Anchors corrected, re-run, killed by name.

One related repair: `run()`'s kill line was grepping the first `RedesignFixPlanAPinTests test_…`
token anywhere in the log, which matches PASSING test lines too, so all four kills were reported
under the same wrong test name. Narrowed to `…] failed`. The table in §2 is read off the
`error: -[TitheTests…]` lines in the logs themselves, not off that echo.

## 4 · `cmp` table delta

Same set, same method as round 1 (`capture-fixplanA-t2.sh fix2r`, `before` files unchanged):

| node | round 1 | fix round 2 |
|---|---|---|
| `homeSoon` | byte-identical | **byte-identical** (now carries a `notice` parameter) |
| `homeReclaimed` | byte-identical | **byte-identical** (same) |
| `obPending` | byte-identical | **byte-identical** (same) |
| the other eleven (`homeIdle`, `homeFailure`, `obOutstanding`, `obDayTen`, `homeActive`, `homeActiveBound`, `obVerified`, `homeEmpty`, `homeUnreadable`, `obLapsed`, `ledger`) | byte-identical | **byte-identical** |

**14 / 14, no delta.** The three screens that changed default to an absent caption, so nothing
moved — the same shape R-W used for `obLapsed`.

## 5 · Capture

R-AD asks for one; I took two, because `ObPendingScreen` draws the caption in a different column
from the Commit-Flow pair and reading one proves nothing about the other.

| file | what it shows |
|---|---|
| `t2fix2homeSoonNotice.png` | `-titheScreen homeSoon -titheSeedHomeNotice`. "You start reclaiming in 20 minutes." / "14 apps will be shielded until 22:00." / View terms, then the record sheet: "42h 18m", RECLAIMED THIS MONTH, "+8h 12m from July", and below it the caption **"Your bank reversed the transfer. It stays open until you move it."** in `ink62`, wrapping to two lines, clear of the tab bar. |
| `t2fix2obPendingNotice.png` | `-titheScreen obPending -titheSeedHomeNotice`. TRANSFER PENDING / "$25" / "On its way to Vanguard brokerage." / the note / the ATTESTED and VERIFIED cells, then the same caption 26pt below the cells, with the "Done" pill where it always is. |

Neither capture drives a settlement: the seed writes the string and nothing else.

## 6 · R-AF — three comments, dated, no behaviour change

| file:line | what it said, and what it says now |
|---|---|
| `Tithe/Screens/Redesign/RedesignHomeContent.swift:105-118` | said `upcomingTitle` came "from the SHIPPED `HomeView.upcomingTimeLine(start:end:)` so the two routes cannot state the same session two different ways". True of round 0; false since round 1, which replaced it under R-X precisely because the shipped formatter carries no day. Now states the prototype's shape and why the shipped line could not supply it. |
| `Tithe/Screens/Redesign/ObligationScreens.swift:658-676` | credited `LedgerScrollFloor` with the fixture's byte-identity — "five fixture rows therefore resolve identically to before (`ledger` byte-identical by `cmp`)". They do not reach it: they FIT, so they take `ViewThatFits`'s first candidate, and the measurement says so (with the floor in place the pair still differed in 3,786 px). Now states what the host actually does — keep an overflowing column honest — and what makes `ledger` identical. |
| `Tithe/Screens/Home/HomeView.swift:1427-1437`, `Tithe/Screens/Redesign/Integration/RedesignHomeFlow.swift:84-94`, `Tithe/Screens/Redesign/HomeScreen.swift:84-90` | all three said a notice survives "exactly one refresh". True of a SETTLE notice (`applyObligationResult` writes and immediately refreshes, so that refresh raises the latch and the next retires it) and **false of a REFUSAL notice**: the observer at `HomeView.swift:856-858` writes *without* refreshing, so the first refresh raises the latch and the one after retires it — two refreshes of life. Both bounded, neither a modal. The count now lives in `refresh()`'s own note and the two screen comments no longer claim a number they cannot keep. |

Also corrected in this report: §1/R-X and §3 said the upcoming capture reads "Tuesday 9:15 PM to
11:15 PM". **It reads "Tuesday 9:19 PM to 11:19 PM"** — re-read against a crop of the capture. The
number was mis-read off the screenshot, not mis-rendered by the app; the correction is dated in
place rather than silently swapped.

## 7 · Constraints

1. **No new member-facing string** — none of any kind this round.
2. **Flag sites unchanged at 20**, each with a bare `#else` (`RedesignFlagPinTests` green). The
   count pin's arithmetic does not move.
3. **Money path and `SessionService.swift` untouched** — `MoneyPathDigestPinTests` green;
   neither appears in `git diff --name-only`.
4. **`cmp` on the full fixture set** — 14 / 14, §4.
5. **Focused suite** (including `HomeSeedTests`, `RedesignFixPlanAPinTests`,
   `WorthyHabitsPinTests`, `MoneyPathDigestPinTests`) — 242 passed, 0 failed, 0 skipped. **No full
   suite this round:** no literal another file's pin greps for moved — the round's only string
   changes are comments, and the one new constant (`ObPendingScreen.Metrics.noticeGap`) is private
   to that file. *Asserted on that reasoning, not re-measured by a full run.*
6. **Restricted git** — one commit; no push, reset, stash, clean or `checkout --`. Every mutant
   reverted by its inverse substitution.

## 8 · Concerns

1. **Round 1's headline needed this round to become true.** "13 applied, 13 killed" was 11 proven
   and 2 unproven, and the script's grep is what hid it. The narrowed kill check is in the round-2
   script only; `fixplanA-task2-fix1-mutants.sh` and the older `mutants.sh` still treat any
   `TEST FAILED` as a kill. Worth pushing into the house mutant runner rather than leaving three
   scripts with two different definitions of "killed".
2. **All six redesign Home surfaces now draw the caption; the shipped route still has one
   renderer.** No change there and none intended — but the two routes now differ in reach as well
   as in clearing (R-V's carried defect), which is worth one line to the founder when the flag
   flips.
3. **`ObPendingScreen`'s caption gap is a judgement, not a transcription.** The prototype has no
   notice on this node, so `noticeGap = 26` reuses the column's own between-block gap rather than
   citing a markup line. Stated on the constant itself.
4. Everything carried out of round 1 is unchanged: R-Z's repeat-refusal silence, the shipped
   route's missing clear, `.lifecycleInProgress`, the upcoming cell's face divergence, the
   compound-debt single metric, and R-AC's accepted at-rest clipping on `.empty`.

---
---

# Fix round 3 — report

Branch `redesign-2026-09`, from `b7f23f7`; committed as **`551c3a2`**. 2026-09-15.
Scope is ruling **R-AI** alone. **Tests, comments and scripts only** — no screen or flow logic
changed, and the three Swift files under `Screens/` that changed carry comment edits and nothing
else.

## Headline

| | |
|---|---|
| Focused suite | **242 passed, 0 failed, 0 skipped** |
| Mutants | **7 (the R-AD set, `ad-caption` split in two plus two new hop mutants) — 7 KILLED**, each by one named assertion, zero build failures |
| Fixture byte-identity | **14 / 14 byte-identical** — run anyway, because three files under `Screens/` changed (comments only) and "a comment cannot move a pixel" is a claim, not a measurement |
| HomeView flag sites | **20**, unchanged |
| New member-facing strings | **none**; no behaviour change of any kind |

## 1 · The finding, confirmed before it was fixed

R-AI says round 2's notice pin asserts the TOKEN `noticeLine`, which the `private var noticeLine`
declaration satisfies on its own — so deleting the CALL leaves the caption undrawn and the pin
green. *Verified-in-code, two ways:*

- `HomeCommitFlowScreens.swift` declares the caption at `:288` and calls it at `:260`. Round 2's
  assertion was `screen.contains("noticeLine")`. The declaration alone satisfies it.
- Round 2's own log proves the mutant did not catch it:
  `fix2-mutant-ad-caption.log` carries **one** `error: -[TitheTests…]` line, and it names
  `ObPendingScreen`. `ad-caption` mutated two files at once; the ObPending half died, the
  Commit-Flow half lived, and one kill was read as covering both.

And the hop was unpinned: `HomeSoonScreen` (`:51`) and `HomeReclaimedScreen` (`:89`) do not draw
the caption — they hand the notice to `HomeCommitFlowLayout`, whose own `notice` defaults to `""`
(`:117`). Round 2 pinned the flow's hop INTO those screens and the layout's drawing, and nothing
in between. Either screen could have dropped the value on the floor and every assertion would
still have passed. **That is a silent money failure behind a green pin, not a compile error.**

## 2 · The pin

`RedesignFixPlanAPinTests.test_theNoticeRendersOnTheRedesignSurface`:

- **`:517-546` — the CALL, not the declaration.** For a file that declares `private var
  noticeLine`, the assertion is now that some line's whole trimmed content is `noticeLine` — an
  invocation. For a file that inlines the caption instead, it is the `if !notice.isEmpty {` gate.
- **`:548-570` — the two screen→layout hops, by name.** Each of `HomeSoonScreen` and
  `HomeReclaimedScreen` is extracted as its own struct block, its `HomeCommitFlowLayout(`
  construction is read, and its `notice` argument must be exactly `notice`.

**The first version of this pin was wrong, and the mutant is what said so.** I first wrote the two
shapes as one `||`: *invocation OR inline gate*. `ad-caption-commit` **survived it** — because the
extracted `noticeLine`'s own body contains `if !notice.isEmpty {`, so the inline-gate branch was
satisfied by the very declaration whose call had just been deleted. Exactly round 2's mistake in a
new costume. The branches are now chosen by the file (`screen.contains("private var noticeLine")`)
rather than OR-ed, the mutant was re-run, and it dies. The survival is recorded in
`task-2-logs/fix3-mutants.out`; the kill in `fix3-mutants-2.out`.

## 3 · Mutants — the R-AD set, split and re-run

`scratchpad/lane-tools/fixplanA-task2-fix2-mutants.sh`, logs `task-2-logs/fix2-mutant-*.log`
(the combined `fix2-mutant-ad-caption.log` is deleted — it described a mutant that no longer
exists), runs in `fix3-mutants{,-2,-3}.out`.

| mutant | what it reverts | result | the ONE assertion in its log |
|---|---|---|---|
| `ad-soon` | the flow stops handing `HomeSoonScreen` the notice | KILLED | *"the flow must hand HomeSoonScreen the notice — round 1 left it silent"* |
| `ad-reclaimed` | the same for `HomeReclaimedScreen` | KILLED | *"…hand HomeReclaimedScreen the notice…"* |
| `ad-pending` | the same for `ObPendingScreen` | KILLED | *"…hand ObPendingScreen the notice…"* |
| **`ad-caption-commit`** (new) | the `noticeLine` CALL deleted, the declaration left standing | KILLED | *"HomeCommitFlowScreens.swift declares a notice caption and must CALL it — a `private var noticeLine` nothing invokes draws nothing"* |
| **`ad-caption-pending`** (new) | ObPending's caption gated off | KILLED | *"ObPendingScreen.swift draws the notice caption inline, gated on the notice itself"* |
| **`ad-hop-soon`** (new) | `HomeSoonScreen` drops the notice on the floor | KILLED | *"HomeSoonScreen must hand its notice to HomeCommitFlowLayout — the layout's own default is "", so a dropped hop is a silent money failure, not a compile error"* |
| **`ad-hop-reclaimed`** (new) | the same for `HomeReclaimedScreen` | KILLED | *"HomeReclaimedScreen must hand its notice to HomeCommitFlowLayout…"* |

**7 applied, 7 KILLED.** Every log audited, not just grepped: **one** `error: -[TitheTests…]` line
each, **zero** `The following build commands failed` lines, so no kill is a build failure (round
1's R-AE lesson) and no kill is masking a live half (round 2's `ad-caption` lesson). Tree confirmed
clean between runs — `git status --porcelain` after each batch shows only this round's intended
change set.

**One rule out of three rounds of getting this wrong, worth carrying:** *one mutant, one file, one
assertion.* A mutant that touches two files can only prove as much as its weakest half, and a
single kill line is not evidence about the other.

## 4 · Citation drift

*Verified-in-code, each re-read against the file at HEAD:*

| comment | was | is |
|---|---|---|
| `Tithe/Screens/Home/HomeView.swift:1427-1440` | the refusal observer at `:856-858`; `applyObligationResult` at `:1391-1400` | the observer at **`:860-862`**, its write at **`:861`**; the settle writes at **`:1391`** (withdrawn), **`:1393`** (needsRelink), **`:1395`** (failed), with `refresh()` at **`:1402`** |
| `Tithe/Screens/Redesign/Integration/RedesignHomeFlow.swift:88-96` | no line citations | the same four, cited |
| `Tithe/Screens/Redesign/HomeScreen.swift:86-92` | no line citations | the same, cited |

Each carries a dated note that round 2's numbers were four lines stale. **No behaviour change.**
The hazard is named in the comment itself: a file cited from inside itself drifts every time
anything above the citation grows.

The same hazard, measured, for R-AE's two numbers — now a table in the fix-round-2 section rather
than a bare pair, because `RedesignFixPlanAPinTests.swift` has grown above those assertions in
every round: (y) is `:636` at `6c631fc`, `:662` at `b7f23f7`, `:704` at this round's commit; (z) is
`:790` / `:816` / `:858`. R-AE cites the re-run logs' numbers, which are `6c631fc`'s. All six are
correct, for three different commits.

## 5 · The round-2 table, restated

The fix-round-2 section's mutant table and headline now read **"4 applied, 3 killed, 1
half-killed"**, with a dated correction block explaining that `ad-caption`'s Commit-Flow half
survived and why one kill line was read as two. The original claim is quoted in the correction
rather than deleted.

## 6 · Constraints

1. **No screen or flow logic changed.** `git diff --stat` for this round is four files: three
   comment-only edits under `Screens/`, and `RedesignFixPlanAPinTests.swift`.
2. **Fixture `cmp` run anyway** — the dispatch made it optional for comment-only changes, but
   three of the changed files sit under `Screens/` and "a comment cannot move a pixel" is a claim.
   Measured: **14 / 14 byte-identical**.
3. **Flag sites unchanged at 20**; money path and `SessionService.swift` untouched
   (`MoneyPathDigestPinTests` green, neither in `git diff --name-only`).
4. **Focused suite** including `RedesignFixPlanAPinTests`, `HomeSeedTests`,
   `WorthyHabitsPinTests`, `MoneyPathDigestPinTests` — 242 passed, 0 failed, 0 skipped.
5. **Restricted git** — one commit; no push, reset, stash, clean or `checkout --`. Every mutant
   reverted by its inverse substitution.

## 7 · Concerns

1. **Three rounds, three versions of the same mistake, and each was found by a reviewer rather
   than by me.** Round 1: a `TEST FAILED` grep counted a build failure as a kill. Round 2: one
   mutant spanning two files, one kill line read as two. Round 3's first attempt: an `||` that let
   a declaration stand in for a call. The pattern is that each pin or script was checked against
   the case it was written for and not against the case it was meant to exclude. The strict kill
   check now lives in `fixplanA-task2-fix2-mutants.sh` only; `fixplanA-task2-fix1-mutants.sh` and
   the house `mutants.sh` still count any `TEST FAILED` as a kill. **That is the one thing in this
   round I would push upstream before the next task.**
2. **Line-number citations in this lane are load-bearing and unstable.** R-AF's corrections went
   stale within one round, and R-AE's pin lines have three values across three commits. Citing the
   SYMBOL (`test_theLedgerScrolls`'s "the natural height…" assertion) survives; citing `:790` does
   not. Worth a house rule.
3. **`HomeSoonScreen` and `HomeReclaimedScreen` are still the only Home surfaces whose caption
   reaches the member through two hops** (screen → layout → view), which is what made the second
   hop invisible to a one-file pin. The shape is `HomeCommitFlowLayout`'s own and predates this
   plan; the pin now covers it, but a third Commit-Flow screen would need the same treatment and
   nothing forces a future author to notice that.
4. Everything carried out of rounds 1 and 2 is unchanged: R-Z's repeat-refusal silence, the
   shipped route's missing clear, `.lifecycleInProgress`, the upcoming cell's face divergence, the
   compound-debt single metric, R-AC's accepted at-rest clipping, and the two routes now differing
   in reach as well as in clearing.
