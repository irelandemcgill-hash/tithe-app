# Redesign Integration, Part 2, Plan 4: Home (eleven states) — FOUNDER HARD STOP

This plan opens with the Gap Audit required of every plan from 2026-09-09
(`.planning/plans/_GAP-AUDIT-TEMPLATE.md`). The audit covers the whole Home surface end to end:
entry from the Gate 4 tab shell, the eleven states in their precedence order, every CTA on
them, the four covers Home presents (setup, active, terminal, upsell), its ledger and schedule
destinations, and the return to rest. Every gap maps to a task or to a carried item with an
owner. Home is the integration design's first founder hard stop (C5: "Home and Session loop
wired = review packets; money gate wiring is read-only display of shipped state"): Task 3
produces the review packet and nothing merges to the mainline from here.

Written 2026-09-12 after plan 3 (Convergence) closed at `13e5970`, suite 2124, ship check green.

---

# Gap Audit: Home

**Role and goal.** Principal UX and Systems Architect inspecting the redesign's Home section
(prototype nodes `homeFailure`, `obOutstanding`, `obDayTen`, `homeActive`, `homeSoon`,
`homeReclaimed`, `obPending`, `obVerified`, `homeIdle`, `homeEmpty`, `homeUnreadable`; spec
`$DROP/_claude_code/screens/05-home.md`, state model `04-STATE-MODEL.md` §3) against the
shipped Home, end to end: a member lands on the Home tab, sees exactly one of eleven states
chosen by precedence, acts on its one primary (start, restore access, complete a transfer,
end early, done, try again), and every cover, sheet and destination the shipped Home owns
keeps working underneath. Every "exists" or "missing" claim cites code or the prototype.

**The structural fact.** The shipped app already has this state machine. `HomeStateResolver
.resolve(HomeInputs) -> HomeState` (`Tithe/Screens/Home/HomeStateResolver.swift:44-66`) is
the §8.21 precedence as one function, with one documented tie rule (a gating obligation never
displaces a running session). The redesign's `RedesignHomeStateResolver`
(`Tithe/Screens/Redesign/RedesignHomeState.swift:70-90`) is a case-for-case mirror of it,
pinned by `RedesignHomeStateTests` (20 rows) and recorded as identical in
`integration-recon.md:263-267`. The shipped `HomeView` (`Tithe/Screens/Home/HomeView.swift`,
1,394 lines) is the orchestrator: it builds the inputs from live signals in one static function
(`makeInputs`, `:207-231`, source map `:169-206`), re-resolves once a minute
(`TimelineView(.everyMinute)`, `:640`), renders one hero per state (`heroContent(for:)`,
`:676-826`), the record section (`:830-901`) and Act III (`:917-960`), loads everything in
`refresh()` (`:1095-1120`: `ConsequenceStore`, `FitnessDebtManager`, SwiftData schedules,
`LedgerNarrative.fetch`), and owns the four covers (`:617-620`), two ledger destinations, the
schedule and Clarity reaches (`:621-632`), and the money-path obligation actions
(`obligationPrimaryAction` `:1029`, `obligationAttest` `:1047`, both through
`SettlementService`). The redesign Home is five views: `RedesignHomeScreen` (eight states over
`RedesignHomeContent`, `HomeScreen.swift:40-57`), `HomeIdleScreen` (`homeIdle`), `HomeSoonScreen`
and `HomeReclaimedScreen` (the Commit Flow variants, `HomeCommitFlowScreens.swift:24-56`), and
`ObPendingScreen` (`:26-30`), all router-only: every CTA is `TithePillButton(...) {}` or a
static text (`HomeScreen.swift:353, 391, 531, 555, 582, 611`; `HomeIdleScreen.swift:140`;
`ObPendingScreen.swift:84`), and each draws its own non-interactive `TitheTabBar`
(`HomeScreen.swift:195`; the primitive "takes no action closure", `TitheTabBar.swift:282`).

**Sources.** Tab root `TitheApp.swift:516-520` (`NavigationStack { HomeView(healthKit:) }`
inside `TitheTabShell`). Shipped: `HomeView.swift` as cited above plus `futureStakeText` `:969`,
`activeAppCount` `:978`, `activeEndText` `:985`, `obligationSurface(now:)` `:994`,
`obligationCard` `:1008`, `dismissRecede` `:1082`, `beginSetupFlow` `:1087`, `metricModel`
`:324-332`, `destinations(from:)` `:355`, `nextUpcoming` `:492`, `minutesToImminent` `:539`,
`upcomingTimeLine` `:559`, `fitnessStanding(for:)` `:238-241`, `heroKind` `:248`;
`ObligationSurface.swift:7-48` (payload-carrying cases and the pure resolver);
`SessionPhase.swift:11-56` (`isRunningFocusSession` `:98`, `isActive` `:73`, `isTerminal`);
`SessionService` (`remainingSeconds` `:49`, `lastSessionDurationSeconds` `:60`, `beginSetup`
`:231`, `requestEarlyExit` `:735`, `returnToIdle` `:1466`); `LedgerNarrative.swift` (`Reclaimed`
`:114`, `MonthlyStandard.make` `:238`, `focusDeltaLine`, `formatDuration`);
`FocusAuthorizationService` (`isAuthorized`, `lastFailure`); `FitnessDebt`
(`isPastAlertThreshold`, `alertThresholdDays`); `HabitsService` (the seam `part2-entry-notes.md`
opened for `boundHabitsCountLabel`). Redesign: `RedesignHomeState.swift`, `RedesignHomeContent
.swift` (eleven display strings), the five screens, `ScreenFixtures.swift:142-242` (the
router's fixture content: `homeMonogram` "I", `homeStandardDateLabel` "Tuesday, Aug 11",
`homeActiveHeadline`, `homeActiveRemainingLabel` "2h 52m", `homeActiveAppCount` 4,
`homeActiveBoundHabitsLeft` "3", `homeSoonHeroLine/SubLine`, `homeReclaimed*`, `obPending*`),
`DebugScreenRouter.swift:486-560, 711`. DEBUG seams: `TITHE_OBLIGATION_STATE`
(`OnboardingState.swift:372-412`: `outstanding|lapsed|pending|verified|attested|charity|
unlinked` seed one `ConsequenceRecord` and the linked-account fact), `TITHE_SESSION_PHASE`,
`TITHE_DEMO_DATA` (`HomeView.swift:1110`). Pins to keep green: `HomeViewTests` (11),
`HomeStateResolverTests`, `HomeCopyTests`, `HomeCopyPinTests`, `HomeScreensPinTests`
(`testPhase5ScreensNeverReferenceTheShippedHomeStateMachine`, `:171`: the four redesign Home
files must not call `HomeStateResolver.resolve` or name `HomeView`), `HomeIdleScreenPinTests`,
`RedesignHomeStateTests`. Register: FD-1 (Lapsed vs Unresolved vocabulary), FD-6 (J.1 charity
re-route: value design-answered, routing founder-gated), FD-7 (sub-line typography).

## 1 · Gap Audit Checklist

Severity: **blocks** (must land before the flag is shown to a person or before C7), **degrades**, **polish**.

| # | Flow step | What exists (cite) | Gap | Severity | Owner |
|---|---|---|---|---|---|
| G1 | Home tab root | `TitheApp.swift:516-520` renders the shipped `HomeView`; recon route point 5 names `RedesignHomeScreen` as the target | Under the flag the member still sees the shipped Home. The redesign screens have no orchestration of their own (no inputs, no refresh, no covers) | blocks | ruling H1; Task 2 |
| G2 | The state machine | Shipped `HomeStateResolver` and the redesign mirror are identical in precedence and tie rule (`integration-recon.md:264`); `HomeState` and `RedesignHomeState` differ only in case names (`:263`) | A case-for-case mapping is missing; `ObligationSurface` carries payloads the redesign `RedesignObligation` does not (`:266`); `FitnessStandingKind.alert` now exists on the lane (C3 port) | blocks | Task 1 (`RedesignHomeMapping`, pure, pinned per rank) |
| G3 | Content values | `RedesignHomeContent` needs eleven display strings; the shipped Home computes each from a real source: reclaimed figure and comparison (`metricModel`, `:324`, comparison only when `focusDeltaLine` is non-nil), active headline (`CopyBank.Home.activeHeadlineFormat` with `activeEndText`, `:704-707`), remaining (`remainingSeconds`), apps shielded (`activeAppCount`, `:978`), stake tile (`futureStakeText`, Future members only, `:969`), outstanding amount (`record.amountOrGoal`, `:689`), settled figure (`:803`), carried remaining (`standingCards`/`alertStanding`), bound habits (`HabitsService`) | No mapping from shipped values to the eleven strings; the `dateLabel` ("Thursday, Aug 28") and `monogram` are fixture literals with no live source | blocks | Task 1 (`RedesignHomeMapping.content`), rulings H3, H4 |
| G4 | CTAs | Every redesign Home CTA is a no-op (`HomeScreen.swift:353, 391, 531, 555, 582, 611`; `HomeIdleScreen.swift:140`; `ObPendingScreen.swift:84`); the shipped heroes wire: restore access (`focusAuthService.requestAuthorization`, `:683`), complete transfer (`obligationPrimaryAction`, money path, `:695`), view terms / end early (`:712-713`), start now / start reclaiming (`beginSetupFlow`, `:723, 808-812`), done / protect more (`returnToIdle`, `beginSetupFlow`, `:731-732`), view details (`showLedgerFromLine`, `:748`), settled done (`dismissRecede`, `:800`), try again (`refresh`, `:815`), the Day-10 card tap (`isPresentingDebtSettle`, `:850`) | The screens need additive, default-no-op action parameters; the closures must be the shipped ones, passed through, never re-implemented (money path) | blocks | Task 1 (parameters), Task 2 (wiring) |
| G5 | Obligation CTA copy | Shipped `obOutstanding` CTA varies: link CTA when the Future destination is unlinked, give CTA for a cause, claim CTA otherwise (`:692-694`); the redesign draws one locked "Complete transfer" (`HomeScreen.swift:723`). Shipped pending shows an attest secondary when the last check's capability is not available (`:743-746`); the redesign `obPending` draws Done only (spec says a quiet "View details") | The redesign renders its locked string for all three shipped variants; the attest secondary has no redesign affordance | blocks launch (copy) | **Founder, FD-31** (carried); Task 2 passes the shipped action regardless of label |
| G6 | Tab bar chrome | The redesign screens draw a static `TitheTabBar` inside their own bodies (`HomeScreen.swift:195`; `HomeCommitFlowScreens.swift`, `ObPendingScreen.swift`); the shipped shell's real `UITabBar` sits under the Home root (`TitheApp.swift:516`, `TitheTabShell`); the shell's chrome swap is route point 4, the Other-tabs plan | Under the flag Home would show two bars, one of them dead | blocks | ruling H2; Task 1 (`showsTabBar`), Task 2 |
| G7 | Covers and destinations | `HomeView` presents setup, active, terminal and upsell covers (`:617-620`) and the ledger/schedule/Clarity destinations (`:621-632`); their contents are Session-loop (plan 5) and Other-tabs nodes | Must keep working under the flag exactly as shipped | blocks | ruling H1 keeps them untouched |
| G8 | Refresh and re-resolution | `refresh()` on appear, on scene active, on `fitnessDebtRevision`, on phase change (`:603-615`); resolution once a minute (`:640`) | The redesign surface must re-render from the same triggers | blocks | ruling H1 (the surface is rendered inside the shipped timeline) |
| G9 | Record sheet modules | Spec `05-home.md` lists monthly standard, WHERE IT REDIRECTS tiles, the upcoming cell and one insight; the shipped record renders standard, destinations, unsettled line, upcoming context and insight (`:830-960`); the built `RedesignHomeScreen` renders only the reclaimed figure, comparison, carried card and the bound-habits cell (`HomeScreen.swift:620-680`, no standard/redirect/upcoming/insight text anywhere in the file) | The redesign sheet drops four modules the shipped Home shows. Not a wiring gap: the reference PNGs are the frames as drawn | degrades | Designer / Founder (carried, **FD-32**); Task 1 wires only what the screen renders |
| G10 | `homeSoon` and `homeReclaimed` variants | The router uses the Commit Flow variants (`HomeSoonScreen` "You start reclaiming in 20 minutes." / "14 apps will be shielded until 22:00."; `HomeReclaimedScreen` "38 minutes came back to you." with a "$25 / moved to Future, pending" widget, `ScreenFixtures.swift:175-191`); shipped soon shows the time line, countdown, app count and stake with a Start now (`:716-724`); shipped reclaimed shows the duration with Done and Protect more (`:727-732`) | The variants' hero lines are data sentences the mapping must compose from real values (minutes, app count, end time, duration); the reclaimed widget names a moved Tithe that only exists after an early exit, not after a completed session | blocks | ruling H5; Task 1 |
| G11 | `homeReclaimed` reachability | Shipped `justReclaimed` is `phase == .completed` and the terminal cover presents over it (`:180-183`, `:619`) | The redesign state renders under the cover, as shipped; nothing new | — | — |
| G12 | Shield failure copy | Shipped repair hero uses `CopyBank.ScreenTimeFailure.headline/body(for: lastFailure)` (`:679-683`, four buckets); redesign draws one locked pair ("Screen Time access is off." / "Tithe can't shield anything without it.", `HomeScreen.swift:716-717`), which the tabs spec adopted as Home's (`2026-08-31-tabs-surfaces-redesign-design.md:66`) | The four-bucket copy collapses to one pair on the redesign | degrades (copy, ruled) | recorded; Task 2 renders the locked pair |
| G13 | `homeUnreadable` | Shipped `tryAgain: refresh` (`:815`) | Wire the same | blocks | Task 2 |
| G14 | `obDayTen` | `.alert` standing exists on the lane (`FitnessStandingKind.alert`, `HomeStateResolver.swift:24-30`); the threshold is now day 7 (`FitnessDebt.alertThresholdDays = 7`, FD-22, the node keeps its `obDayTen` name); shipped renders the alert card tappable to `isPresentingDebtSettle` (`:850-857`, no destination wired yet, the shipped comment says Task 4 of the tabs plan owns it) | Map `.alert`; pass the tap through | blocks | Tasks 1, 2 |
| G15 | `homeActiveBound` | Phase 9 node; `RedesignHomeScreen(habitsBound:)` and `boundHabitsCountLabel`; the seam is `HabitsService` through the environment (`part2-entry-notes.md`); `HabitsService.isBound()` hard-returns false while `isBindingSchemaLive` is false (`HabitsService.swift:93-104`, Schema V5 not enabled) and `unmarkedTodayCount()` (`:54-56`) is the count | Unreachable live until the founder enables Schema V5; the count maps today, the variant never shows | polish here | carried to the Worthy Habits plan; Task 1 maps `unmarkedTodayCount()` and `habitsBound: isBound()` |
| G16 | Seeds and captures | `-titheScreen <node>` fixture route exists for all eleven; `TITHE_OBLIGATION_STATE` and `TITHE_SESSION_PHASE` put the real app into obligation and session states; no seed makes the live route render the fixture's literal values (date "Tuesday, Aug 11", monogram "I", "2h 52m") | A seeded-route capture through Gate 4 cannot be byte-identical to the fixture capture without a content seed, and the shell's bar differs from the drawn bar (G6) | degrades (Debug) | ruling H6; Task 2 |
| G17 | Visual residuals on record | `homeFailure` 2.02 ✓, `obOutstanding` 5.64 ✗ (photography placeholder), `obDayTen` 4.46 ✓, `homeActive` 7.14 ✗ (photography), `homeSoon` 4.09 ✓, `homeReclaimed` 2.56 ✓, `obPending` 1.62 ✓, `obVerified` 4.61 ✗ (border stroke registering), `homeIdle` 2.14 ✓, `homeEmpty` 4.99 ✗, `homeUnreadable` 4.45 ✗ (`coverage-matrix.md:47-57`) | Screen-build residuals, five over their gates, unchanged by wiring | degrades | recorded; not re-tuned here (FD-16 precedent) |

**Rulings this plan makes (recorded here; the founder can reverse them):**

- **H1 (G1, G7, G8, the seam).** The shipped `HomeView` stays the orchestrator. One
  `#if REDESIGN_ENABLED` site inside `HomeView.homeSurface`, at the point where the resolved
  `state` and `now` exist (`:650-653`), renders `RedesignHomeFlow` in place of the shipped
  `ZStack` surface, handing it the resolved `HomeState`, the standing kind, the content
  (`RedesignHomeMapping.content(...)` over the same instance values the shipped heroes read),
  and the shipped action closures verbatim. Every modifier on `homeSurface` (`refresh` triggers,
  the four covers, the sheet, the destinations) is untouched, so covers and money-path actions
  keep working exactly as shipped. The `#else` branch is the shipped `ZStack` byte for byte.
  Why not the tab root: replacing `HomeView` at `TitheApp.swift:516` would require reproducing
  1,000 lines of orchestration including two money-path actions; the design's own C5 rule for
  Home is "money gate wiring is read-only display of shipped state". Cost if wrong: one site to
  move.
- **H2 (G6, the tab bar).** The five redesign Home views gain `showsTabBar: Bool = true`
  (additive); with `false` the drawn bar is omitted and the content region keeps the same inset
  so nothing moves. In the shell, `RedesignHomeFlow` passes `false` and the shipped `UITabBar`
  stays the one functional bar until the Other-tabs plan swaps the chrome (route point 4). The
  fixture route keeps `true`, so every reference capture is unchanged. Cost if wrong: one
  boolean.
- **H3 (G3, the date and monogram).** `dateLabel` = `now` formatted "EEEE, MMM d" in the
  member's locale (the frame's "Thursday, Aug 28" grammar); `monogram` = the first letter of
  the member's given name from the sign-in record when known, else the Tithe mark's fallback
  the fixture uses ("I" is the fixture's; the live fallback is `"T"`, PROPOSED). A DEBUG content
  seed (H6) renders the fixture values for byte-identity.
- **H4 (G3, the figures).** Every content string is produced by the shipped formatters:
  `LedgerNarrative.formatDuration` (remaining, reclaimed, outstanding reclaimed), `LedgerNarrative
  .formatDollars` (stake, outstanding and settled amounts), `metricModel`'s `value` and
  `comparison` (comparison nil when the narrative's delta line is nil: "only when both months have
  data"), `activeAppCount` as "\(n) apps" (nil count = the tile is absent, never "0 apps"),
  `standingCards`/`alertStanding` values for the carried card. No new number formatting.
- **H5 (G10, the Commit Flow variants).** `homeSoon`'s hero line is composed from the same
  values the shipped countdown reads: "You start reclaiming in \(minutes) minutes." and
  "\(apps) apps will be shielded until \(endTime)." are the frame's sentences with the frame's
  own numbers replaced by the live ones (a sentence the prototype states as data with
  placeholders, like `activeHeadline`); the apps clause is omitted when the count is nil.
  `homeReclaimed`'s hero line "\(duration) came back to you." likewise; its "$25 / moved to
  Future, pending" widget renders ONLY when the obligation surface is `.pending` for a record
  triggered by the session that just ended (an early exit), never after a completed session,
  where the widget is absent (the frame's `isMoved` variant is the early-exit case). PROPOSED
  wording differences are none: the sentences are the frame's.
- **H6 (G16, seeds).** `-titheSeedHome <node>` (DEBUG) makes `RedesignHomeFlow` render from
  `ScreenFixtures.homeContent(for:)`, the fixture date and monogram, with `showsTabBar: true`
  and the shell's bar hidden (`.toolbar(.hidden, for: .tabBar)`), so the seeded-route capture
  through Gate 4 is byte-identical to the fixture-route capture; the state itself still comes
  from the real resolver over the real seams (`TITHE_OBLIGATION_STATE`, `TITHE_SESSION_PHASE`),
  so the route is proven. Live-route captures (real values, shipped bar) are filed beside each,
  labelled.
- **H7 (G5).** Until FD-31 is ruled, the redesign `obOutstanding` renders its locked "Complete
  transfer" and invokes whichever shipped action applies (link, give, claim); `obPending`
  renders Done and invokes the shipped view-details route; the shipped attest secondary has no
  redesign affordance and is listed.

## 2 · Interaction models

### 2.1 The seam (ruling H1)

```mermaid
sequenceDiagram
    participant Shell as TitheTabShell (Gate 4)
    participant HV as HomeView (shipped orchestrator)
    participant R as HomeStateResolver (shipped)
    participant M as RedesignHomeMapping (pure)
    participant F as RedesignHomeFlow (redesign surface)
    participant S as shipped services
    Shell->>HV: Home tab root
    HV->>S: refresh() on appear / scene active / phase change / debt revision
    loop every minute (TimelineView)
        HV->>R: resolve(makeInputs(live signals, now))
        R-->>HV: HomeState
        HV->>M: state, standing, content sources
        M-->>HV: RedesignHomeState, RedesignFitnessStanding, RedesignHomeContent
        HV->>F: render(state, content, closures)
    end
    F->>HV: primary tapped (closure)
    HV->>S: the shipped action (beginSetup / requestAuthorization / settle / returnToIdle / refresh)
    Note over HV: covers, sheets and destinations are HomeView's own modifiers, unchanged
```

```mermaid
stateDiagram-v2
    [*] --> resolve
    resolve --> shieldFailure : !isAuthorized
    resolve --> actionOutstanding : outstanding or lapsed, no running session
    resolve --> sessionActive : phase.isRunningFocusSession
    resolve --> startingSoon : imminent upcoming
    resolve --> justReclaimed : phase == .completed
    resolve --> transferPending : obligation .pending
    resolve --> transferSettled : obligation .settledRecede
    resolve --> upcomingRelevant : upcoming within 24h
    resolve --> unreadable : ledger unreadable
    resolve --> empty : no history
    resolve --> idle
    note right of resolve : the shipped resolver, unchanged; the mapping renames the answer
```

### 2.2 Nothing asynchronous is added

Every async operation on Home (settle, attest, authorization request, refresh) is the shipped
one, invoked through the passed closure; its outcome re-renders through the shipped
`refresh()` and the minute timeline exactly as today. No new state machine, no new bridge.

## 3 · Component and state specification

**Action parameters (additive, default `{}`), per screen.** `RedesignHomeScreen`:
`restoreAccess`, `completeTransfer`, `viewTerms`, `endEarly`, `startReclaiming`, `done`
(settled), `tryAgain`, `carriedAlertTap`. `HomeIdleScreen`: `startReclaiming`.
`HomeSoonScreen`: `viewTerms` (the Commit Flow variant's link; the frame draws no pill).
`HomeReclaimedScreen`: none drawn (`cta: .none`); the shipped Done/Protect more have no
affordance on this variant (listed under FD-32). `ObPendingScreen`: `done` (routes to the
shipped view-details ledger reach per H7). Every screen: `showsTabBar: Bool = true`.

**State matrix.** Unchanged from the screens as built; the only new visual state is
`showsTabBar == false` (bar omitted, inset kept). Tokens unchanged.

**Interaction rules.** Taps call the shipped closures; the shipped haptics fire inside those
closures where they already do (`beginSetupFlow`, `obligationPrimaryAction`). No new
animation; the shipped surface's minute re-resolution and `refresh()` govern updates.

---

## Global Constraints

- Money-path HARD GATE (never modified): `SettlementService.swift`, `ConsequenceService.swift`,
  `ConsequenceStore`, `ObligationSurface.swift`, `ObligationPolicy`, `SessionService.swift`,
  `WitnessRule`, Plaid/Dwolla/StoreKit, `HomeView.swift`'s `obligationPrimaryAction`,
  `obligationAttest`, `applyObligationResult` (`:1029-1080`). The redesign surface only receives
  closures that call them; it never reads a record to decide anything money-related.
- `HomeStateResolver.swift` untouched; `HomeView.swift` gains exactly one `#if REDESIGN_ENABLED`
  site (H1) whose `#else` is the shipped surface byte for byte, plus no other change. The
  redesign screen files gain only additive parameters (actions, `showsTabBar`); the
  `HomeScreensPinTests` boundary (`:171`) holds: no redesign screen file names `HomeView` or calls
  the shipped resolver; the mapping lives in `Integration/`.
- Copy is FINAL. Strings the section renders: the screens' locked `Copy`, the shipped
  `CopyBank.Home.activeHeadlineFormat`, the frame's variant sentences with live numbers (H5),
  the shipped formatters' output. PROPOSED: the "T" monogram fallback (H3). FD-31 records the
  CTA-label divergences.
- No `ScreenFixtures` outside `Tithe/Debug/`; every seed under `#if DEBUG`.
- Visual gate: eleven nodes, seeded-route (H6) byte-identical to fixture-route; compare.mjs
  recorded against G17 (no node may get worse); live-route captures per node beside them with
  the shipped bar, labelled. `homeActiveBound` is the Worthy Habits plan's.
- Tests: `RedesignHomeMappingTests` (state and standing case tables; every content string from
  a fixed source set; comparison nil without two months; apps tile absent on nil count;
  reclaimed widget only on an early-exit pending record); `HomeViewTests`/`HomeScreensPinTests`
  green; a pin that the `#else` branch of the H1 site equals the shipped surface (source scan
  against the mainline file at the merge base is not possible on the lane, so the pin asserts
  the branch is present and that Release compiles it).
- Floors exact; counts via `xcresulttool`; named mutants per pin; ship check with the script's
  defaults only (plan 3 ledger S7).
- Lane: `~/Tithe`, `redesign-2026-09`; DerivedData `tithe-redesign-p3`; simulator `tithe-p3-sim`
  by id for direct runs; `DROP` as plan 3. `$DROP` read-only.
- ANY restricted git op = STOP and report BLOCKED. Every commit carries the trailer.

---

## File structure

| file | responsibility |
|---|---|
| `Tithe/Screens/Redesign/Integration/RedesignHomeMapping.swift` | `state(HomeState)`, `standing(FitnessStandingKind)`, `content(...)`, `dateLabel(now:)`, `monogram(givenName:)`, the H5 sentences; pure |
| `Tithe/Screens/Redesign/Integration/RedesignHomeFlow.swift` | renders the right redesign view for a `RedesignHomeState`, with actions and `showsTabBar`; DEBUG `-titheSeedHome` fixture mode |
| `Tithe/Screens/Redesign/HomeScreen.swift`, `HomeIdleScreen.swift`, `HomeCommitFlowScreens.swift`, `ObPendingScreen.swift` | additive action parameters and `showsTabBar` |
| `Tithe/Screens/Home/HomeView.swift` | the one `#if REDESIGN_ENABLED` site in `homeSurface` |
| `Tithe/Debug/OnboardingSeed.swift` or a new `HomeSeed.swift` | `-titheSeedHome <node>` |
| Tests: `RedesignHomeMappingTests`, `RedesignHomeFlowPinTests`, `HomeSeedTests` | pins |
| `.planning/redesign/part2-plan4-report.md`, `part2-plan4-review-packet.md`, `part2-plan4-task-reports/` | report, the founder's review packet, ledger |

---

### Task 1: Mapping, action parameters, `showsTabBar`

**Files:** create `Integration/RedesignHomeMapping.swift`; modify the four redesign Home screen
files (parameters only); tests `RedesignHomeMappingTests.swift`, `HomeScreensPinTests` (+ the
`showsTabBar` inset pin).

- [ ] **Step 1: Failing tests.** State table (11 shipped states to 11 redesign states, one row each,
      plus `.upcoming` to `.upcomingRelevant`); standing table (4 cases); `content` from a
      `RedesignHomeSources` value: reclaimed and comparison (nil comparison when `focusDeltaLine`
      nil), active headline/remaining/apps/stake, outstanding figure/amount, settled figure, carried
      remaining, bound habits count; `dateLabel` grammar; monogram from a name and the fallback;
      the H5 sentences with and without an app count; the reclaimed widget rule.
- [ ] **Step 2: Implement.** Fixture route unchanged (all new parameters default).
- [ ] **Step 3: Mutants.** (a) `.outstandingAction` mapped to `.idle` dies in the state table;
      (b) comparison rendered when the delta line is nil dies; (c) "0 apps" on a nil count dies;
      (d) the widget shown after a completed session dies. Commit
      `feat(redesign): Home mapping from the shipped resolver and record; action and tab-bar parameters on the Home screens (plan 4 Task 1)`.

### Task 2: The seam, the seed, the captures

**Files:** create `Integration/RedesignHomeFlow.swift`; modify `HomeView.swift` (H1 site),
`OnboardingSeed.swift` (`home(arguments:)`); tests `RedesignHomeFlowPinTests.swift`,
`OnboardingSeedTests` (+).

- [ ] **Step 1: Failing tests.** The flow renders one view per state (source-scan switch
      exhaustive, no default); the H1 site's `#else` branch is present and Release-shaped
      (source scan); seed parse.
- [ ] **Step 2: Implement.** Closures passed from `HomeView` verbatim (the exact expressions at
      `:683, :695, :712-713, :723, :731-732, :748, :800, :815, :850`).
- [ ] **Step 3: Captures.** For each of the eleven nodes: fixture (`-titheScreen`), seeded
      (`-titheSeedHome <node>` plus the state seam that makes the real resolver answer that state:
      `TITHE_OBLIGATION_STATE` for the three obligation nodes, `TITHE_SESSION_PHASE=active` for
      `homeActive`, an imminent seeded schedule for `homeSoon`, `.completed` for `homeReclaimed`,
      an unauthorized Screen Time seed for `homeFailure`, an unreadable-store seed for
      `homeUnreadable`, an empty ledger for `homeEmpty`, a Day-10 debt for `obDayTen`), `cmp`; live
      (same seams, no `-titheSeedHome`, shipped bar) filed beside, labelled. compare.mjs per node
      against G17.
- [ ] **Step 4: Live walks** on the simulator per state: the primary tap reaches the shipped
      action (setup cover opens on Start reclaiming; End early enters the exit chain; Try again
      re-reads; Done recedes the settled card; the Day-10 card opens the settle sheet). Commit
      `feat(redesign): Home surface behind the flag inside the shipped orchestrator; seeds; eleven captures (plan 4 Task 2)`.

### Task 3: The review packet (founder hard stop)

**Files:** create `.planning/redesign/part2-plan4-review-packet.md`.

- [ ] One page per state: the fixture capture, the seeded capture, the live capture, the shipped
      Home's capture of the same state, the state's inputs and the closure each CTA reaches, the
      divergences (FD-31, FD-32, G12), and what the founder is asked to rule. Delivered as an
      artifact and in the repo. Nothing merges past this packet.

### Task 4: Suite, floor, report, register

**Files:** `scripts/ship-check.sh`, `scripts/ship-check-history.md`, `.planning/redesign/part2-plan4-report.md`,
`FOUNDER-OPEN-DECISIONS.md` (FD-31 CTA labels, FD-32 record-sheet modules and the reclaimed
variant's missing Done/Protect more), `must-fix-before-c7.md`, `STATUS.md`, `.continue-here.md`,
`progress.md`.

---

## Self-review

**Gap coverage.** G1, G7, G8 → H1, T2. G2, G3 → T1. G4 → T1, T2. G5 → H7, FD-31. G6 → H2, T1, T2.
G9 → FD-32. G10 → H5, T1. G11 nothing. G12 recorded. G13, G14 → T2. G15 carried. G16 → H6, T2.
G17 recorded.

**Founder items surfaced with this plan (the hard-stop checkpoint).** Ruling H1 (seam inside
the shipped `HomeView`, not a replaced tab root); ruling H2 (shipped bar stays functional under
the flag); FD-31 (obligation CTA labels and the missing attest affordance); FD-32 (the
redesign record sheet drops four shipped modules; the reclaimed variant draws no Done or
Protect more); the "T" monogram fallback; the review packet format.
