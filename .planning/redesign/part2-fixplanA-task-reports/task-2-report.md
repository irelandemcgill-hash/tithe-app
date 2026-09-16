# Fix Plan A · Task 2 report — Home tells the truth and acknowledges (A3 to A9)

Branch `redesign-2026-09`, from `7b37f9e`; committed as **`ceaaa5f`**. 2026-09-15.
Rulings applied: **R-A** (quiet links get `tap()` with the pill's opt-out shape), **R-B** (the
notice is a caption on the redesign screens), **R-C** (the upcoming cell is the prototype's own),
**R-D** (the carried card's shipped strings), **R-E** (the count pin moves 18 → 19), **R-F** (the
refusal observer on both routes), **R-G** (byte-identity + two seeded captures), plus the plan's
**A-2** (caption, not modal) and **A-3** (haptics in the primitives).

Everything below is *verified-in-code* with a `file:line` against the committed file, or is
labelled otherwise.

---

## 1 · What changed (file:line, post-change)

### A3 — the money-failure notices reach the flag route

| file:line | change |
|---|---|
| `Tithe/Screens/Redesign/Integration/RedesignHomeFlow.swift:83` | `var notice: String? = nil` — the one-render notice, carried through the flow. Default nil, so no fixture capture moves. |
| `Tithe/Screens/Redesign/Integration/RedesignHomeFlow.swift:136` | handed to `HomeIdleScreen`. |
| `Tithe/Screens/Redesign/Integration/RedesignHomeFlow.swift:195` | handed to `RedesignHomeScreen` (the eight standard states). |
| `Tithe/Screens/Redesign/HomeScreen.swift:84` | `var notice: String = ""`. |
| `Tithe/Screens/Redesign/HomeScreen.swift:309, :770-786` | `noticeLine` — ONE caption under the state block, `TitheDark.ink62` / `subtitleSmall`, `accessibilityLabel`. Never a modal (ruling A-2). |
| `Tithe/Screens/Redesign/HomeIdleScreen.swift:57, :199, :223-234` | the same caption inside the record sheet. |
| `Tithe/Screens/Home/HomeView.swift:319` | `notice: obligationNotice` on the live redesign surface. `applyObligationResult` (`:1376-1405`) is unchanged — it already wrote the value; it simply had no renderer under the flag. |

The shipped `#else` renderer (`HomeView.swift:975-985`) is untouched, and `RedesignFulfillFlow`
still dismisses: the notice is Home's, drawn on Home's next render, cleared by the next
`refresh()` (Slice 5's contract, ruling R-B).

### A4 — the carried Fitness standing, days 0 to 6

| file:line | change |
|---|---|
| `Tithe/Screens/Redesign/RedesignHomeContent.swift:85-90, :107` | `carriedProgressLabel` / `carriedProgressFraction` / `carriedDaysRemainingLabel` + `hasCarriedProgress`, defaults `""`/`0`. |
| `Tithe/Screens/Redesign/Integration/RedesignHomeMapping.swift:133-137` | `CarriedProgress { delivered, target, goalType }`. |
| `Tithe/Screens/Redesign/Integration/RedesignHomeMapping.swift:175-187` | the mapping: `CopyBank.Home.carriedProgressFormat` over `Int.formatted()` and `LedgerNarrative.movementPhrase(goalType:amount:)`; the fraction with a zero-target guard; `carriedWindowFormat` with the bank's own singular/plural nouns. Byte-for-byte the shipped `HomeView.carriedStanding`'s composition. |
| `Tithe/Screens/Redesign/HomeScreen.swift:887-936` | the `.carried` arm: was `EmptyView()`, now the outlined card of `05-home.md:44-46` / `Tithe Tabs.dc.html:242-254` — Bold 22 tabular figure, "delivered" at 0.72, a 5pt track (0.16 ground, 0.66 fill), the window line at 0.62, and a `CARRIED` micro value at 0.56 (`TitheMicroLabel.Tone.surfaceInsightKicker`, the existing rung for that alpha). Gated on `content.hasCarriedProgress` — absent, never zeroed. |
| `Tithe/Screens/Redesign/Integration/RedesignHomeFlow.swift:126` | a CARRIED standing now routes Home to the standard variant, exactly as an ALERT standing already did (`obDayTen`). The Commit-Flow variant grows no card: its record sheet is fixed-height and non-scrolling, and the card landed under the shipped tab bar there. Measured, with the two rejected alternatives, in §6. |
| `Tithe/Screens/Home/HomeView.swift:270-280` | the sources. The SHIPPED `standingCards(...)` predicate decides whether a card exists at all (it returns `[]` past the Day-7 threshold and at a zero gap), so the redesign card appears on exactly the days the Release card appears, off the same `healthKit.dayValue(for:)` read. |
| `Tithe/Screens/Home/HomeView.swift:636, :654-663` | `carriedDaysRemaining(endDate:now:)` EXTRACTED from `carriedStanding`, which now calls it. Pure refactor, Release-identical — the expression was inline at `:610-613` before. |

### A5 — a scheduled session more than an hour out

| file:line | change |
|---|---|
| `Tithe/Screens/Redesign/RedesignHomeContent.swift:100-104, :108` | `upcomingTitle` / `upcomingNote` + `hasUpcoming`, defaults `""`. |
| `Tithe/Screens/Redesign/Integration/RedesignHomeMapping.swift:142-147` | `Upcoming { start, end, amount, pathName }`. |
| `Tithe/Screens/Redesign/Integration/RedesignHomeMapping.swift:194-207, :308` | the title from the SHIPPED `HomeView.upcomingTimeLine(start:end:)`; the note as `Copy.upcomingNoteFormat` = `"%@ to %@ if it ends early"`, the prototype's own composition (`Tithe Commit Flow.dc.html:534`: `money + ' to ' + path + ' if it ends early'`). |
| `Tithe/Screens/Redesign/HomeScreen.swift:443, :790-833` | `.upcomingRelevant` leaves the `idleBlock` fallthrough list and gets `upcomingBlock`: the idle statement, then the prototype's `#241A18` cell (radius 18, padding 15/17, gap 14, title Medium 17, note 14pt at 0.58, an 18pt chevron at 0.4). Tapping it reaches the schedule through the existing `viewTerms` closure. |
| `Tithe/Screens/Home/HomeView.swift:285-288` | the sources, off the same `upcoming` the shipped card reads. `nextUpcoming` sets `stake` only for a Future slot with a positive amount, so a Fitness slot arrives with no amount and the cell draws its title alone (Do-NOT #12). |
| `Tithe/Debug/HomeSeed.swift:24-36` | `-titheSeedHomeUpcoming`'s ceiling was 60 — exactly `HomeView.imminentThresholdMinutes` — so the seed could only ever reach `.startingSoon` and `.upcomingRelevant` had no capture route at all. Widened to a week. DEBUG only; values ≤ 60 behave as before. |

### A6 — the Day-7 card is inert on Release

`Tithe/Screens/Home/HomeView.swift:1146-1169`: the `Button` now sits inside `#if
REDESIGN_ENABLED`, with a bare `#else` rendering `HomeStandingCard(standing: alertCard)`. Its only
destination (site (iii), `:852`) is itself flag-gated, so on Release this was a live control that
set state nothing read. Release still SHOWS the card; it is simply not tappable.

### A7 — a refused start is surfaced

`Tithe/Screens/Home/HomeView.swift:855-857`:
`.onChange(of: sessionService.lastStartRefusal) { _, refusal in if refusal == .obligationOutstanding { obligationNotice = CopyBank.Obligation.refusalNotice } }`
— outside every `#if`, so it fires on BOTH routes (Slice 5's contract; global constraint 3's named
exception). `SessionService.swift` is untouched: `lastStartRefusal` is a `@Published` property
(`:90`) and this only reads it.

**Narrowed deliberately, and reported.** The brief's sketch was `if r != nil`. `StartRefusal` has
two cases (`SessionService.swift:89`); `refusalNotice` ("Your Tithe is due. Reclaiming starts again
once you move it.") is true of `.obligationOutstanding` and FALSE of `.lifecycleInProgress`, where
a session lifecycle is simply already running. Stating it there would have made Home say something
untrue to close a silence. The lifecycle case stays silent and is a P-item (§7).

### A8 — the two swallowed fetches, and the ledger

| file:line | change |
|---|---|
| `Tithe/Screens/Home/HomeView.swift:1429-1442` | the schedule fetch: `try?` → `do/catch`, logging `TitheLog.schedule.error` and setting `ledgerUnreadable = true`. |
| `Tithe/Screens/Home/HomeView.swift:1477-1486` | the recorded-sessions fetch: the same shape, `TitheLog.storage.error`. |
| `Tithe/Screens/Redesign/ObligationScreens.swift:512, :548-577` | `LedgerScreen`: rows inside `ScrollView(.vertical).scrollIndicators(.hidden).scrollBounceBehavior(.basedOnSize)`, and an `rows.isEmpty` branch drawing `emptyLine`. |
| `Tithe/Screens/Redesign/Integration/RedesignLedgerFlow.swift:66-67` | supplies `emptyLine: CopyBank.Ledger.empty`. The screen file is router-only visual and `ObligationScreensPinTests.testPhase7NeverTouchesTheMoneyPathOrTheObligationEngine` bans `CopyBank` there, so the shipped string comes in as data from the Integration layer. Both halves are pinned. |

### A9 — Home's acts, and the 380ms rise

| file:line | change |
|---|---|
| `Tithe/Screens/Redesign/SessionExitScreens.swift:395, :407-410` | `TitheQuietLink` gains `enum Haptic { case tap, none }`, `var haptic: Haptic = .tap`, and `handleTap()` firing `TitheHaptics.tap()` — the pill's exact opt-out shape (ruling R-A). |
| `Tithe/Components/Redesign/AuditContentBlocks.swift:33, :37-40` | the same on `TitheQuietTextButton`. |
| `Tithe/Screens/Redesign/CommitFlowSessionScreens.swift:515-520` | `haptic: .none` on `CommitUnlockScreen.endNowAction` (`RedesignExitChain.gateCross()` already fires). |
| `Tithe/Screens/Redesign/ObligationScreens.swift:414` | `haptic: .none` on `FulfillScreen.attestAction` (`RedesignFulfillFlow.attest` already fires). |
| `Tithe/Screens/Redesign/HomeScreen.swift:849` | the Day-7 alert card's tap (`TitheHaptics.tap()`). |
| `Tithe/Screens/Redesign/HomeScreen.swift:579, :589` | the active session's two inline quiet links ("View terms", "End early"). |
| `Tithe/Screens/Redesign/HomeScreen.swift:805` | the upcoming cell. |
| `Tithe/Screens/Redesign/HomeScreen.swift:91, :286-307, :1047-1048` + `RedesignHomeFlow.swift:198` | `05-home.md:30`'s 380ms ease-out rise, as a transition on the state block's insertion, through `TitheAnimation.motion(_:reduceMotion:)`. |

**The rise is off by default and on for the live route** (`RedesignHomeFlow.swift:198`
`entranceRise: true`), and that is a measured decision, not timidity — §4.

---

## 2 · The haptic call-graph audit for Home (by the call graph, never by parameter name)

Task 1's lesson applied: every row below was resolved by reading the CONSUMING control out of the
consuming struct's body, and the SUPPLYING expression out of the Integration file, never by
matching parameter names.

### (a) Home's own controls — every interactive element in the five Home files

| # | control | file:line | supplier closure | fires | verdict |
|---|---|---|---|---|---|
| 1 | Day-7 alert card `Button` | `HomeScreen.swift:846-850` | `RedesignHomeActions.carriedAlertTap` = `{ isPresentingDebtSettle = true }` (`HomeView.swift:364`) | nothing | **NEW `tap()`**, cannot double |
| 2 | "View terms" inline link | `HomeScreen.swift:576-580` | `viewTerms` = `{ … sessionCoverHidden = false / showSchedule = true }` (`HomeView.swift:353`) | nothing | **NEW `tap()`** |
| 3 | "End early" inline link | `HomeScreen.swift:586-590` | `endEarly` = `{ sessionService.requestEarlyExit() }` (`HomeView.swift:354`) | nothing | **NEW `tap()`** |
| 4 | upcoming cell `Button` | `HomeScreen.swift:803-806` | `viewTerms`, as row 2 | nothing | **NEW `tap()`** |
| 5 | every CTA pill on Home (`restoreAccess`, `completeTransfer`, `startReclaiming`, `done`, `tryAgain`) | `HomeScreen.swift`'s state blocks; `HomeIdleScreen.swift:146` | `RedesignHomeActions` (`HomeView.swift:349-365`) | `completeTransfer` sets two `@State`s; `startReclaiming` = `beginSetupFlow`, which plays `TitheHaptics.action()` (`HomeView.swift:1411`) | Task 1's `TithePillButton` `.action` default. **`startReclaiming` DOUBLES — reported, §7 P-3**, not silently opted out: that is a ruling, not an implementation choice |
| 6 | the reclaimed record card, the terms tiles, the bound-habits cell | `HomeScreen.swift:940-1010` | — | — | not controls; nothing added |

### (b) The quiet-link primitives' call graph (ruling R-A), as an invariant

`testNoIntegrationHapticReachesAQuietLinkWithoutOptingOut`
(`RedesignFixPlanAPinTests.swift`) re-runs the pill pin's parser over `TitheQuietLink` /
`TitheQuietTextButton`: 13 call sites parsed into `(struct, action-parameter)` consumer pairs, then
every `Integration/*.swift` construction of those structs searched for the argument, resolved one
hop through a local `func`.

| supplier | parameter | consuming control | opt-out |
|---|---|---|---|
| `RedesignExitChain.swift:32` `gateCross()` | `CommitUnlockScreen.endNowAction` | `TitheQuietLink` `CommitFlowSessionScreens.swift:515-520` | **`.none` (NEW)** |
| `RedesignFulfillFlow.swift:108` `action()` (via `func attest`) | `FulfillScreen.attestAction` | `TitheQuietLink` `ObligationScreens.swift:414` | **`.none` (NEW)** |

Every other quiet-link consumer was confirmed NOT fed by a firing closure, by reading the supplier:
`ExitPendingScreen.goBackAction`, `ShieldScreen.unlockAction` (`{ sessionService.requestUnlockOptions() }`),
`ShieldConfirmScreen.stayAction` / `.backToShieldAction`, `ObLapsedScreen.detailsAction`
(`actions.pendingDone` = `{ showLedgerFromLine = true }`), and the six `TitheQuietTextButton`
sites (`LinkChooseScreen`, `LinkConsentScreen`, `LinkCheckingScreen`, `AuditIntroScreen`,
`SettingsScreens` ×2). The pin asserts the detected set EXACTLY and asserts
`optedOutCount == detected.count`, so a new firing supplier, a removed opt-out, or a quiet opt-out
nobody needs all fail.

**Task 1's pill invariant (`testNoIntegrationHapticReachesAPillWithoutOptingOut`) is green,
unchanged** — this task added no pill call site and no Integration haptic that reaches one.

---

## 3 · TDD evidence

**Step 1–2 (red).** Tests written before any implementation.
`task-2-logs/step2-red.log` — **40 compile errors**, all of the shape *"value of type
`RedesignHomeMapping.Sources` has no member `carriedProgress`"* / *"value of type
`RedesignHomeContent` has no member `upcomingTitle`"*, `** TEST FAILED **`.

**Step 4 (green).** `task-2-logs/step4-green.log` — **280 tests, 0 failures**,
`** TEST SUCCEEDED **`, over the plan's constraint-5 set plus this task's:
`RedesignHomeMappingTests`, `RedesignHomeFlowPinTests`, `RedesignFixPlanAPinTests`,
`RedesignFlagPinTests`, `HomeCopyPinTests`, `ObligationScreensPinTests`, `OtherTabsPinTests`,
`WorthyHabitsPinTests`, `RedesignCorpusAccessibilityTests`, `RedesignObligationFlowPinTests`,
`MoneyPathDigestPinTests`, `HomeScreensPinTests`, `DebugScreenRouterPinTests`,
`TithePrimitivesPinTests`, `RedesignDesignLinterTests`, `SessionLoopPinTests`, `SettingsPinTests`,
`RedesignTabsFlowPinTests`, `ReleaseFixtureBoundaryPinTests`.

### New behaviour tests — `RedesignHomeMappingTests` (8 added)

`test_carriedStandingMapsProgressAndDaysRemaining` · `test_carriedWindowUsesTheSingularNounOnTheClosingDay` ·
`test_noCarriedStandingLeavesTheCardAbsentNotZeroed` · `test_carriedProgressCarriesTheGoalTypesOwnUnitNeverDollars` ·
`test_aZeroTargetNeverDividesByZero` · `test_upcomingCellMapsTheShippedLines` ·
`test_theUpcomingNoteIsAbsentWithoutADollarStake` · `test_noUpcomingSessionLeavesTheCellAbsent`

Each asserts against the SHIPPED source (`CopyBank.Home.*`, `LedgerNarrative.movementPhrase`,
`HomeView.upcomingTimeLine`) as well as the literal, so the two routes cannot drift together.

### New source pins — `RedesignFixPlanAPinTests` (8 added, all comment-stripped)

`test_theNoticeRendersOnTheRedesignSurface` · `test_theCarriedStandingIsNoLongerEmpty` ·
`test_upcomingRelevantHasItsOwnBlock` · `test_theDayTenCardIsInertOnRelease` ·
`test_aRefusedStartIsSurfaced` · `test_homeViewSwallowsNoFetch` · `test_theLedgerScrolls` ·
`test_theQuietLinksFireTheTapHaptic` · `test_homeAcknowledgesItsOwnActs` ·
`testNoIntegrationHapticReachesAQuietLinkWithoutOptingOut`

`test_aRefusedStartIsSurfaced` does not just look for the observer: it counts `#if` / `#endif`
before it and asserts they balance, which is what proves the observer is on BOTH routes rather
than inside a flag arm.

### Dated correction to an existing pin

`TitheTests/HomeScreensPinTests.swift:77-83` — `testObDayTenAlertCardNeverUsesARedToken` anchored
the `.alert` branch's END on `case .none, .carried, .settled:`. `.carried` left that group when it
stopped being `EmptyView()`, so the anchor is now `case .carried:`. Correction written into the
test, dated, with the reason; the assertion itself is unchanged and still reads the same branch.

---

## 4 · The 380ms rise, and why it is off on the fixture route

`05-home.md:30` names the rise; global constraint 3 names byte-identity. On a photo-backed screen
they are in tension, and I measured it rather than guessing:

| variant tried | `obOutstanding` vs before |
|---|---|
| held `.opacity(hasRisen ? 1 : 0)` + `.offset(...)` | 73 px differ (0.002%), max channel delta **1** |
| `.transition(.opacity.combined(with: .offset))` on insertion | 73 px, identical bbox |
| bare animated `.offset` alone, no fade | 73 px, identical bbox |
| no rise at all (diagnostic) | **byte-identical** |
| **rise behind `entranceRise`, default off** | **byte-identical** |

Any entrance rasterises the block into its own layer, and the gradient dithering where its
translucent cards meet the PHOTOGRAPH lands one least-significant bit differently on 73 of 3.16M
pixels. `homeFailure` — the one standard state with no photograph — stayed byte-identical under
every variant, which is what identifies the cause. Nothing moves and nothing is visible, but `cmp`
is exact.

So the rise follows the plan's own architecture sentence — *"screen-level changes carry a no-op
default so every fixture capture stays byte-identical"*: `RedesignHomeScreen.entranceRise` defaults
`false` (the fixture route, which holds a reference PNG and a static diff), and
`RedesignHomeFlow.swift:198` passes `true` on the live route, where a member actually sees the
entrance and there is no reference to hold. A pin asserts both halves, so "off by default" cannot
quietly become "off everywhere".

---

## 5 · Byte-identity (`cmp`) — 13 / 14 nodes identical

Captured through the fixture route (`-titheScreen <node>`) before and after, same simulator, same
status-bar override, fresh install per launch:
`scratchpad/lane-tools/capture-fixplanA-t2.sh {before,after3}`, shots in
`$DROP/build/shots/<node>-t2{before,after3}.png`. Every Home node `DebugScreenRouter` lists, plus
`ledger`.

```
homeIdle:        byte-identical      obVerified:      byte-identical
homeFailure:     byte-identical      homeEmpty:       byte-identical
obOutstanding:   byte-identical      homeUnreadable:  byte-identical
obDayTen:        byte-identical      obLapsed:        byte-identical
homeActive:      byte-identical      homeSoon:        byte-identical
homeActiveBound: byte-identical      homeReclaimed:   byte-identical
obPending:       byte-identical
ledger:          DIFFER — 3,786 px (0.120%), bbox pt y 380-552
```

Thirteen nodes moved zero pixels, so their reference diffs are unchanged from the numbers they
last recorded. Every value this task adds defaults to `""` / `0` / `nil` — an absent module — and
the 380ms rise is off on this route by construction (§4).

### The one node that is not byte-identical: `ledger`

`ledger` is the one node that moved, and it moved because the fix for A8 is structural: the rows
now live in a `ScrollView`, which redistributes the column's free space, and the rows land
**~0.33pt (one device pixel) higher**. Measured:

- `plan4-pairdiff`: **3,786 px (0.120%)**, bounding box `pt y 380-552` — the rows' own band.
- The band **excludes the headline above it and the "Done" pill below it**: neither moved. The
  CTA is where it was; the gap arithmetic the old `Spacer(minLength:)` produced is reproduced by
  the `ScrollView` taking the same flexible space.
- Side-by-side crops of the first two rows (`$SCRATCH/l2-{before,after}.png`) show identical
  content one pixel apart.
- 0.120% is well inside `_claude_code/05-VISUAL-VERIFICATION.md`'s < 1.0% threshold.

**Why it is not defaulted away like the rise.** The rise is MOTION — invisible in a static capture,
so a fixture default costs nothing. The scroll is the node's own CONTAINER; hiding it behind a
default would mean the reference PNG no longer shows the shipping screen's structure, which is a
worse lie than a one-pixel offset. Flagged for the controller: accept the 0.120%, or the only
alternative is to leave a member's ledger clipping past the fifth row, which is the defect A8
exists to close.

---

## 6 · Seeded captures on the live route

Live route (`-titheSeed…` with NO `-titheSeedHome`, so the REAL resolver answers over real seams),
`scratchpad/lane-tools/capture-fixplanA-t2-seeded.sh`, shots in `$DROP/build/shots/`.

**1 · `t2upcoming` — a session 120 minutes out (`.upcomingRelevant`).** The photograph and header
as before; "Your time is still yours." and the Start reclaiming pill; then, 26pt below the pill,
the `#241A18` cell: **"7:38 – 9:38 PM"** on the first line, **"$25 to Future if it ends early"** in
14pt at 0.58 below it, an 18pt chevron at 0.4 on the right. Below that, the reclaimed record card
("2h 30m / reclaimed this month / +1h from August"). Before this task that screen was plain idle:
the scheduled session was nowhere on it.

> **Recorded divergence (ruling R-C's own instruction).** The prototype's literal is the 24-hour
> "Thursday 20:00 to 22:00"; the render is "7:38 – 9:38 PM" because the title comes from the
> SHIPPED `HomeView.upcomingTimeLine`, whose format is the locale's own interval rendering and is
> what the Release build's upcoming card already shows the member. The shipped line wins — one
> session must not be stated two ways — and the divergence is recorded here and in the mapping's
> own comment rather than resolved by minting a second formatter.

**2 · `t2upcoming-soon-control` — the same seed at 20 minutes.** Still `HomeSoonScreen` ("You start
reclaiming in 20 minutes."), i.e. the imminence boundary is untouched and the new block is
genuinely the far-side state.

**3 · `t2carried-idle` — a carried Fitness standing at day 2, with history.** The outlined card
under the statement: **"0 of 750 steps"** Bold 22 tabular, **"delivered"** at 0.72, the 5pt track
(empty — nothing delivered on a fresh simulator, which is the truth, not a fabricated fraction),
**"1 day remaining"** at 0.62 and **CARRIED** tracked-caps at 0.56 on the same baseline. Fully
clear of the shipped tab bar, with "Start reclaiming" still visible above it. Before this task this
screen said nothing at all until day seven.

**4 · `t2carried-standard` — the same debt with no history.** Same card, under "Start with what your
attention is worth."; the column scrolls, so the card is reachable.

> **The first run of capture 3 found a defect and it was fixed, not filed.** With the card in
> `HomeIdleScreen`'s record sheet (where `05-home.md:44-46` places it) the sheet is a FIXED-HEIGHT,
> non-scrolling column and the shipped tab bar cut the card in half. Resting the sheet at the
> prototype's raised position (`Tithe Commit Flow.dc.html:517`, 396) fits the card but covers the
> member's own "Start reclaiming" CTA — worse. So a carried standing now routes Home to the
> STANDARD variant, exactly as an alert standing has since plan 4
> (`RedesignHomeFlow.swift:126`): the standard variant is the one that owns a standing section and
> the one that scrolls. Deviation from `05-home.md`'s "record sheet" placement, recorded here.

**No obligation-notice capture.** Forcing a `SettleResult` means driving the fulfill flow's claim,
which calls `SettlementService.settle` — money movement. The lane never executes or simulates it,
so A3 is held by its source pin (`test_theNoticeRendersOnTheRedesignSurface`) and by the fact that
`applyObligationResult`'s writes are unchanged and now have a renderer on both routes. Stated
plainly rather than worked around.

---

## 7 · Mutants

`scratchpad/lane-tools/fixplanA-task2-mutants.sh`; logs `task-2-logs/mutant-{a..m}.log`,
`mutants.out`, `mutants-round2.out`. Each is applied by an EXACT string substitution and reverted
by the INVERSE substitution — no `git checkout --`, no stash, no reset.

| # | mutant | killed by |
|---|---|---|
| a | the carried figure re-minted here instead of `CopyBank.Home.carriedProgressFormat` + `movementPhrase` — the two routes free to say the same standing two ways | `RedesignHomeMappingTests` |
| b | the struct's `carriedProgressFraction` default flipped to 1 — a full track on every fixture capture | `RedesignHomeMappingTests` |
| c | a second time format minted for the upcoming cell instead of the shipped `upcomingTimeLine` | `RedesignHomeMappingTests` |
| d | `notice:` dropped from the live surface — pass 1's silent money failure, restored | `RedesignFixPlanAPinTests` |
| e | the `.carried` arm silent again for days 0 to 6 | `RedesignFixPlanAPinTests` |
| f | `.upcomingRelevant` back in the `idleBlock` fallthrough — the scheduled session invisible | `RedesignFixPlanAPinTests` |
| g | the Day-7 card's `#else` dropped — Release loses the card entirely | `RedesignFixPlanAPinTests` |
| h | the refusal observer gutted — a refused start silent on both routes again | `RedesignFixPlanAPinTests` |
| i | `try? modelContext.fetch` restored — an unreadable schedule store reads as "no schedules" | `RedesignFixPlanAPinTests` |
| j | the empty ledger back to a bare headline | `RedesignFixPlanAPinTests` |
| k | `TitheHaptics.tap()` deleted from `TitheQuietLink` — ruling R-A reverted at its one site | `RedesignFixPlanAPinTests` |
| l | the exit gate's quiet-link opt-out dropped — a double buzz under `gateCross()` | `RedesignFixPlanAPinTests` (the call-graph invariant, naming `CommitUnlockScreen.endNowAction`) |
| m | the MAPPING's absent-fraction fallback flipped to 1 | `RedesignHomeMappingTests` |

**13 applied, 13 KILLED, each reverted by its inverse edit.** `git status --porcelain` after the
run shows only the intended change set — 16 modified files, no additions, no deletions.

**Two round-1 failures, both mine, both corrected rather than reported as passes.**
(b) first targeted the struct default while the only assertion covering it went through
`RedesignHomeMapping.content`, which always SETS that field — so the default was never read and
the mutant SURVIVED. The pin now also reads `ScreenFixtures.homeContent(for: .idle)`, the fixture
route's own construction, and (m) was added to cover the mapping's fallback separately. (j)'s
substitution string was stale (`Text(CopyBank.Ledger.empty)`, from before the Phase-7 `CopyBank`
ban moved that string into the Integration layer): the substitution matched nothing, the mutation
was never applied, and the "SURVIVED" line in round 1 is a tooling result, not a code result —
`git status --porcelain` confirmed the tree was untouched by it. Both corrected and re-run.

---

## 8 · The count-pin arithmetic (ruling R-E)

`RedesignHomeFlowPinTests.test_homeViewFlagSitesEachCarryAReleaseBranch`, **18 → 19**:

| plan | sites |
|---|---|
| Plan 4 — the surface, the refresh read, the habits seam | 3 |
| Plan 5 (L1, L9) — setup cover, its DEBUG builder, active cover, terminal cover, terminal binding, the phase handler's auto-return | 6 |
| Fix plan 17/19 — the consequence-service environment object and its observer | 2 |
| Plan 6 (obligation Task 2) — ledger destinations, fulfill, debt-settle, completeTransfer's push, the lapsed flag, the carried-window label | 6 |
| Plan 7 (Other tabs Task 2) — the cross-tab start-intent consumer | 1 |
| **Fix plan A Task 2 (row A6) — the Day-7 card's Release branch** | **1** |
| **total** | **3 + 6 + 2 + 6 + 1 + 1 = 19** |

Each carries a bare `#else` (`RedesignFlagPinTests.test_everyRedesignEnabledIfHasAnElse`, green).
`TitheApp`'s count is untouched.

One gotcha recorded for the next worker: the count pin scans RAW source, so a prose mention of the
flag token inside a comment is counted as a site. The Day-7 comment says "behind the redesign flag"
and says why (`HomeView.swift:1157-1161`).

---

## 9 · Constraints and concerns

**Constraints met.**
1. **Money path untouched** — `MoneyPathDigestPinTests` green. The nine files are unedited;
   `applyObligationResult` (HomeView's, not a money-path file) is unchanged; nothing in this task
   executes or simulates money movement, which is also why there is no seeded notice capture (§6).
2. **Session engine untouched** — no edit to `SessionService.swift`, `ShieldEnforcementService`,
   `DeviceActivityMonitorExtension`. The refusal observer reads the published
   `lastStartRefusal` and writes nothing back.
3. **Release behaviour** — the two named exceptions only: A6 (the dead tap) and A7 (the refusal
   notice, Slice 5's own contract for both routes). Everything else is under the flag, in a
   redesign-only file, or invisible. Count pin 18 → 19, each site with a bare `#else`
   (`RedesignFlagPinTests` green). 13 of 14 fixture captures byte-identical; the 14th is `ledger`,
   measured and argued in §5.
4. **No new member-facing string.** `CopyBank.Home.carriedProgressFormat` / `carriedWindowFormat` /
   `windowDay(s)Noun`, `CopyBank.Obligation.refusalNotice`, `CopyBank.Ledger.empty`, and the
   prototype's own `"delivered"`, `"Carried"` and `"%@ to %@ if it ends early"` (`Tithe
   Tabs.dc.html:245, :253`; `Tithe Commit Flow.dc.html:534`). Nothing was rewritten or shortened.
5. **Tests** — the constraint-5 set plus this task's focused classes, named mutants, §3 and §7.
6. **Restricted git** — one commit, no push, no reset, no stash, no `git checkout --`. Every
   mutant reverted by its inverse substitution; `git status --porcelain` after the run shows only
   the intended change set.

**Concerns, carried, and P-items:**

1. **P — `ledger` is not byte-identical (0.120%).** §5. Needs a controller call: accept the
   one-pixel row offset, or the ledger goes on clipping.
2. **P — the rise is off on the fixture route.** §4. Measured and pinned, but it does mean the
   reference PNGs no longer show the container the live route renders. There is no way to have
   both on a photo-backed screen.
3. **P — `startReclaiming` double-fires.** `beginSetupFlow` plays `TitheHaptics.action()`
   (`HomeView.swift:1411`) AND the pill it feeds fires Task 1's `.action` default — on `homeIdle`,
   `homeEmpty` and the idle standard block. The one-hop call-graph pin does not see it because
   `beginSetupFlow` lives in `HomeView`, not in `Integration/`, so the scan's stated reach misses
   it. NOT silently opted out: which side loses its haptic is a ruling (the shipped route's own
   `beginSetupFlow` haptic predates the redesign and Release still uses it), and ruling A-3 named
   the opt-out sites. Recommend: `haptic: .none` on the five `startReclaiming` pills, or drop the
   line in `beginSetupFlow` — one line either way, controller's call.
4. **P — `.lifecycleInProgress` is still a silent refusal.** §1/A7. `CopyBank.Obligation` has no
   string for "a session is already running" and this task writes none.
5. **P — the notice reaches two of the five redesign Home variants.** `RedesignHomeScreen` (eight
   states) and `HomeIdleScreen`. `HomeSoonScreen`, `HomeReclaimedScreen` and `ObPendingScreen`
   live in files outside this task's list and draw no caption. A refusal during
   `.startingSoon` would therefore still be silent. Small, mechanical, one file
   (`HomeCommitFlowScreens.swift`) plus `ObPendingScreen.swift`.
6. **Deviation from `05-home.md:44-46`, recorded.** The carried card is specified as a record-sheet
   module; it renders in the standard variant's column instead, because a carried standing now
   routes Home to that variant. Reason and rejected alternatives in §6 and in
   `RedesignHomeFlow.swift:126`'s own comment.
7. **Reported ladder gap.** The upcoming cell's title is `letter-spacing:-0.015em` at 17pt
   (`Tithe Commit Flow.dc.html:116`). 02-TOKENS §3 has a 17pt Roman row and 18/19pt Medium rows at
   −0.015em, but no 17pt −0.015em rung, so the number is computed at the call site
   (`HomeScreen.Metrics.upcomingTitleTracking`) rather than minted as a design-system token — the
   same class of reported gap `TitheMicroLabel.Tone` already documents. The FACE is also a
   divergence: the markup says weight 500 and `TitheTypography.bodyMedium` is Roman 17. Reported,
   not silently reconciled.
8. **The upcoming cell is hand-rolled**, like `boundHabitsCell` and the Day-7 alert card beside it.
   `TitheFactCell` is a label/value cell and carries neither the two-line leading stack nor the
   chevron this markup draws. A `TitheFactCell` variant is a reasonable follow-up; forking the
   primitive was out of this task's scope.
9. **A compound debt shows its primary metric only** in the carried card, as the Day-7 alert card
   already does. `standingCards` returns two cards for a compound debt on the shipped route. A
   real gap, reported rather than invented.
10. **Environment note.** The lane's byte-identity gate is sensitive to compositing: any modifier
    that rasterises content over the Home photograph moves gradient dithering by one LSB. Diagnose
    with `plan4-pairdiff` plus a max-channel-delta read before assuming a layout bug — a delta of
    1 is a layer, a delta of 200 is geometry. Worth a line in the QA agent's memory.

---

## 10 · Logs and tools

`.superpowers/sdd/2026-09-15-redesign-fix-plan-a/task-2-logs/`: `build-before.log`,
`capture-before.log`, `step2-red.log`, `build-impl-1.log`, `build-impl-2.log`, `step4-green.log`,
`capture-after.log`, `capture-seeded.log`, `mutants.out`, `mutant-{a..l}.log`.

Tools added (untracked, `scratchpad/lane-tools/`): `capture-fixplanA-t2.sh`,
`capture-fixplanA-t2-seeded.sh`, `fixplanA-task2-mutants.sh`.
