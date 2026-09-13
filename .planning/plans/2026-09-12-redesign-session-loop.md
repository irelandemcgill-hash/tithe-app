# Redesign Integration, Part 2, Plan 5: Session loop (seventeen nodes) — FOUNDER HARD STOP

This plan opens with the Gap Audit required of every plan from 2026-09-09
(`.planning/plans/_GAP-AUDIT-TEMPLATE.md`). The audit covers the whole loop end to end: entry
from Home's "Take Your Tithe", the three-step terms flow, the running session under its cover and
under the OS shield, the three-gate exit chain with the money gate at its end, the fitness exit,
the terminals, the consequence lifecycle, and the return to Home. Every gap maps to a task or to a
carried item with an owner. The Session loop is the integration design's second founder hard stop
(C5: "Home and Session loop wired = review packets; money gate wiring is read-only display of
shipped state"): Task 3 produces the review packet and nothing merges to the mainline from here.

Written 2026-09-12 after plan 4 (Home) closed at `db4e4e7`, suite 2151, ship check green, with the
Home packet's rulings (H1, H2, FD-31 to FD-33) still open. This plan carries FD-33 forward rather
than waiting on it (§1 G16, ruling L10).

> **Correction 2026-09-13 (live walk).** Three places below (the Sources paragraph, the §2.1
> sequence diagram, §2.3) say `confirmTitheAndExit` awaits the trigger before setting
> `.earlyExit`. It does not: the trigger runs in an unawaited `Task`
> (`Tithe/Services/SessionService.swift:610-618`) and `phase = .earlyExit` follows at `:643`. The
> record is appended inside that task after `await onTriggerSavings`
> (`ConsequenceService.swift:191-206`). Consequence for ruling L9: Home's auto-return and its
> terminal refresh run before the record exists, and cover 5's Done refreshes nothing, so the
> flagged Home shows idle over an owed record until the next foreground. Recorded as must-fix 17
> and packet item 10; the text below is left as written so the error stays visible.

---

# Gap Audit: Session loop

**Role and goal.** Principal UX and Systems Architect inspecting the redesign's Session loop
(prototype nodes `sessionSetup`, `sessionSetupDark`, `commitPaths`, `commitReview`,
`sessionActive`, `shield`, `shieldConfirm`, `shieldEnded`, `commitUnlock`, `exitPending`,
`exitConfirm`, `sessionComplete`, `fitnessExit`, `conseqActive`, `conseqCompleted`,
`conseqExpired`, `conseqConfirm`; spec `$DROP/_claude_code/screens/06-session-loop.md`) against
the shipped loop, end to end: a member taps "Take Your Tithe", sets the terms, picks a path,
slides to commit, sits under the shield, either runs out (complete) or ends early through three
gates, and every consequence surface and return path the shipped app owns keeps working
underneath. Every "exists" or "missing" claim cites code or the prototype.

**The structural fact.** The shipped loop was already rebuilt to this design's own prototype on
2026-08-30 (`.planning/specs/2026-08-29-core-loop-rebuild-design.md`, Tasks 6 to 12): the terms
builder `SessionSetupView` is `SetTermsADark.dc.html` made functional (`Tithe/Screens/
SessionSetupView.swift:1-35`, the stake slider, the wheel, the `FamilyActivityPicker`, the
calendar card, the authorization chain); `CommitPathsView` is the three photo bands (`:47`
`bandOrder`, `:186-190` tap selects and advances); `CommitReviewView` carries `SlideToCommit`
(`:129-133`); `ActiveSessionView` is the dial (`:212-220`); `CommitUnlockView`,
`EarlyExitDecisionView` (`HoldToConfirm` 900 ms, `:110-122`) and `ExitConfirmView` are the three
gates; `SessionCompleteView` the terminal. The engine is one state machine, `SessionPhase`
(`Tithe/Models/SessionPhase.swift:9-56`, predicates `isActive` `:73`, `isRunningFocusSession`
`:98`, `shieldsUp` `:140`, `isTerminal` `:190`, `isExitChainGate` `:216`) driven by
`SessionService` (`Tithe/Services/SessionService.swift`: `beginSetup` `:231`, `startSession`
`:271`, `requestUnlockOptions` `:753`, `keepReclaiming` `:770`, `endNow` `:778`,
`confirmEarlyExit` `:477`, `confirmTitheAndExit` `:556` **the money gate**, `reapplyShields`
`:810`, `chooseFitnessCharity/Debt/EarnBack` `:889/:1192/:1300`, `returnToIdle` `:1466`). The
covers are six: Home's setup, active and terminal covers (`Tithe/Screens/Home/HomeView.swift:
737-739`, bodies `:1382-1418`, bindings `:1369-1380`) and TitheApp's exit chain, fitness exit and
consequence confirmation (`Tithe/TitheApp.swift:688-694` over `exitChainCover` `:399-419`,
`:696-703`, `:750-756`). The redesign side is fourteen router-only screens across five files, every
CTA already an action closure defaulting to `{}` (`SessionSetupScreen.swift:72-76`,
`CommitFlowSessionScreens.swift:45-48, 174-177, 327-332, 436-442`, `ShieldPhaseScreens.swift:
57-61, 223-226`, `SessionExitScreens.swift:35-38, 131-135, 200-202, 268-271`,
`ConsequenceScreens.swift:28-43, 153-156, 235-238`), none referenced outside `DebugScreenRouter`
(`Tithe/Debug/DebugScreenRouter.swift:594-657`) and the pins. The Phase-6 screen files are banned
from naming `SessionService`, `SessionPhase`, `ConsequenceService`, `CopyBank` or any money
symbol (`TitheTests/SessionLoopPinTests.swift:349-364`), so, as in plans 1 to 4, every mapping
lives in `Tithe/Screens/Redesign/Integration/`.

**Two facts that shape the rulings.** (1) Three nodes are OS-shield phases, not app screens:
`shield`, `shieldConfirm` and `shieldEnded` are `Tithe Shield.dc.html`'s `start-phase` states
(`ShieldPhaseScreens.swift:3-14`), the panel Screen Time draws over a shielded app. The OS shield
is text, colours and buttons only (`ShieldConfigExtension/ShieldConfigurationProvider.swift`;
copy in `Tithe/ShieldCopy.swift:29-74`; the action extension writes `earlyExitRequested`,
`ShieldActionExtension/ShieldActionExtension.swift:60`), so no in-app view can be that panel and
no capture through the app can be gated against those references. (2) The redesign's fitness
exit has two choices (carry it forward, keep reclaiming; `SessionExitScreens.swift:302-308`,
pinned by `testFitnessExitOffersExactlyTwoChoicesInNativeUnits`) where the shipped one has
three plus a discharged state (`FitnessExitDecisionView.swift:161-172, 515-517, 536-545`); the
earn-back branch (`chooseFitnessEarnBack`, phases `.fitnessConsequenceActive/Completed/Expired`)
has no redesign draw at all. The nodes `conseqActive/Completed/Expired` describe the CARRY-FORWARD
debt (two days, `FitnessDebt.carryForwardDays`, `Tithe/Models/FitnessDebt.swift:48`), not the
earn-back lock.

**Sources.** Shipped, as cited above, plus `SetupFlowView.swift:13-41` (`SetupFlowModel`, the
linear step chain), `:75/:78/:81` (the three steps), `:109-118` (`commitAndStartSession`);
`SessionSetupView.swift:48` (`onContinue`), `:162-169` (`closeSetup` → `returnToIdle` + dismiss),
`:626-654` (`beginSession`: auth guard, `resetStrikes`, `saveDuration`, `persistStakeSelection`);
`ActiveSessionView.swift:167-180` (`redirectPathLabel`), `:194-209` (`scheduledEnd`,
`remainingMinutes`), `:228-236` ("Stay focused" is a deliberate no-op with a haptic), `:242-243`
(`requestUnlockOptions`), `:259` (the hide chevron → `dismiss()`, Build 24 ruling: the cover is
dismissible); `CommitUnlockView.swift:125-128` (elapsed), `:145-152` (tiles = elapsed × 4 / × 52),
`:94-95, 226-228` (`keepReclaiming`), `:241-243` (`endNow`); `EarlyExitDecisionView.swift:69-89`
(hero = `fmtDur(remainingSeconds)`), `:96-98` (`reapplyShields`), `:110-122` (hold →
`confirmEarlyExit`); `ExitConfirmView.swift:85` (amount), `:96-106` (headline by path), `:122-125`
(`confirmTitheAndExit`), `:136-138` (`reapplyShields`); `SessionCompleteView.swift:141-160`
(headline by phase: completed / "Cleared." / "Carried."), `:402-404` (`returnToIdle`);
`ReceiptView.swift:14-19, 153`; `ConsequenceConfirmationView.swift:53-54, 84-91` (Continue and
the auto-dismiss), `:96-102` (`.confirmed(outcome)`), `:170-179` (`resetForNewSession` +
`returnToIdle`); `ConsequenceService.swift:125` (`trigger`), `:191-206` (`triggerSavings` ends in
`.confirmed(.owed)`: the witness model, the member moves the money), `:259-322` (`triggerCharity`:
`.confirmed(.completed)` `:310` after Every.org, `.owed` otherwise), `:571` (`resetForNewSession`);
`SessionService.swift:203-228` (the DEBUG `TITHE_SESSION_PHASE` seam: `active`, `earlyExitUnlock`,
`earlyExitPending`, `earlyExitConfirm`, `earlyExit`, `sessionComplete`; no fitness phases),
`:556-643` (`confirmTitheAndExit` awaits the trigger `:609-617` BEFORE `phase = .earlyExit`
`:643`); `HomeView.swift:706` (`TITHE_SESSION_PHASE=setup`), `:1212-1215` (`beginSetupFlow`),
`:1443-1467` (`handlePhaseChange`); `TitheApp.swift:626-660` (cover 1's flagged content swap, the
precedent for swapping a cover's content under `REDESIGN_ENABLED`). Redesign: the five screen
files above; `Tithe/Components/Redesign/SessionLoopControls.swift:96-99` (`TitheSessionChrome
(showBack:backAction:)`), `:177-179` (`TitheShieldDial(progress:)`); `SessionLoopContentBlocks.
swift:167-178` (`TitheSwipeDeck`, `@State index` private to the deck); fixtures
`Tithe/Debug/ScreenFixtures.swift:279-341`; `Integration/RedesignHomeMapping.swift:160-168`
(`proseDuration`); recon `integration-recon.md:146-172`; spec `06-session-loop.md`.

## 1 · Gap Audit Checklist

Severity: **blocks** (launch), **degrades**, **polish**. Owner: T1..T4 (this plan's tasks), FD
(founder decision, registered in Task 4), MF (`must-fix-before-c7.md`), D (designer draw).

| # | flow step | what exists (cite) | gap | severity | owner |
|---|---|---|---|---|---|
| G1 | Entry: Home "Take Your Tithe" → setup cover | `HomeView.beginSetupFlow` `:1212-1215` (`beginSetup()` then `showingSetup = true`); plan 4's `startReclaiming` action already calls it | none; the cover's CONTENT is the seam (ruling L1) | — | T2 |
| G2 | `sessionSetup`: the terms builder | Shipped `SessionSetupView` IS `SetTermsADark.dc.html` made functional (`:1-35`); the redesign `SessionSetupScreen` is router-only with literal terms (`Copy` `:317-346`: "Chase savings 4021", "Today", "9:00 AM", "2h 30m", a literal calendar suggestion) and holds no state | the redesign node cannot be wired without rebuilding the terms builder a second time; it draws no app-selection control (the shipped picker is the only way to choose what is shielded, `SessionSetupView.swift:63, 239`) and its range labels ("$10" to "$500", `:328-329`) contradict CL-9's $200 cap and the spec's "$5 → $100" | degrades | ruling L3, FD |
| G3 | `sessionSetupDark` | `SessionSetupScreen(variant: .standalone)`; recon: no standalone route (`:157`) | Debug-only by design (a ground variant of G2) | polish | recorded |
| G4 | `commitPaths` | `CommitPathsScreen(selected:backAction:pickAction:)` `:45-48`; shipped `select` writes `onboardingState.selectedMethod` and advances (`CommitPathsView.swift:186-190`) | spec says "Selecting returns to the terms"; the shipped and rebuilt flow is linear setup → paths → review (`SetupFlowModel` `:13-41`, pinned by `CoreLoopControlsTests`) | polish | ruling L4 |
| G5 | `commitReview` cells and headline | `CommitReviewScreen(cells:)` `:174-177`; the headline is a literal "Two hours. Reclaim them." (`:281`); shipped renders three fact cells over `titheAmount` (`CommitReviewView.swift:150-163`) | the four cells (TIME / SHIELDED / TITHE / REDIRECTS TO) and the headline's spelled-out duration have no live source on the redesign side; the headline needs a parameter | degrades | T1 (mapping), P-1 |
| G6 | `commitReview` commit | `SlideToCommit` → `commitAndStartSession` (`SetupFlowView.swift:109-118`: duration from `SessionPreferencesStore`, selection from `AppGroup.Keys.blockedAppsData`, `startSession`, dismiss) | `commitAndStartSession` is private to the shipped view | — | T2 (extract, same body) |
| G7 | `sessionActive`/`shield` in-app | `ShieldScreen(sessionName:pathLine:clock:stayAction:unlockAction:)` `:327-332`; `TitheShieldDial(progress:)` `:177-179`; shipped dial reads `scheduledEnd` and `durationMinutes` (`ActiveSessionView.swift:194-220`) | the session name has NO live source (the markup literal "Evening", `ScreenFixtures.swift:324`); the redesign screen draws no hide control while the shipped cover is dismissible only through its chevron (`:259`) and `fullScreenCover` has no interactive dismiss | degrades | T1 (P-2), FD, D |
| G8 | `shield`, `shieldConfirm`, `shieldEnded` as OS phases | OS-drawn (`ShieldConfigurationProvider.swift`, `ShieldCopy.swift:29-74`); the action extension's primary button writes `earlyExitRequested` (`:60`) which `checkEarlyExitFlag` (`SessionService.swift:798`) turns into `.earlyExitPending` | not drawable in-app; the redesign screens exist for the Debug route and as the text/colour reference for the OS panel | — | ruling L5, recorded |
| G9 | `commitUnlock` | `CommitUnlockScreen(reclaimedLabel:monthLabel:yearLabel:keepAction:endNowAction:backAction:)`; shipped tiles = ELAPSED × 4 / × 52 (`:145-152`), spec says DURATION × 4 / × 52 | a divergence between the Aug 30 rebuild and the Sept 2 drop | polish | ruling L7 (spec wins), recorded |
| G10 | `exitPending` | `ExitPendingScreen(remainingLabel:keepGoingAction:stepAwayAction:)`; its hold control is 900 ms (pinned `:180`); shipped hero `fmtDur(remainingSeconds)` (`:69-89`) | none | — | T2 |
| G11 | `exitConfirm`, the money gate | `ExitConfirmScreen(amountLabel:headline:moveAction:goBackAction:)`; shipped `confirmTitheAndExit()` `:122-125`; headline per path `:96-106`; fitness never reaches this gate (`confirmEarlyExit` routes wellbeing to `.fitnessExitDecision`, `:477`) | the redesign's philanthropy headline names the charity ("To American Red Cross, given by you.") → live `selectedCharity?.name`; the fitness headline is unreachable live | — | T1, ruling L2 |
| G12 | After the money gate | Spec: "→ `obOutstanding` (money)"; shipped presents `ReceiptView` on Home's terminal cover for `.earlyExit` on money paths (`HomeView.swift:1408-1418`), then Done → `returnToIdle` | the design has NO in-app terminal for a money early exit; `shieldEnded` is the OS panel's ended phase, not this screen | degrades | ruling L9, FD |
| G13 | `conseqConfirm` | `ConsequenceConfirmScreen(headline:)` "$25 to American Red Cross." with eyebrow TRANSFER PENDING and "Tithe is watching for it."; shipped cover 5 on `.confirmed(outcome)`; Future ends `.confirmed(.owed)` (witness: the member's transfer is outstanding, `:206`), cause `.completed` after Every.org (`:310`) or `.owed` | the node fits Future `.owed` (pending the member's transfer) and cause `.completed`; a cause `.owed` (the donation did not complete) has no draw; the shipped auto-dismiss (`:84-91`) is not in the node | degrades | ruling L11, FD |
| G14 | `fitnessExit` | `FitnessExitScreen(carryValue:remainingLabel:continueAction:)` with a fixed two-card deck; the deck's settled index is `@State` inside `TitheSwipeDeck` (`:178`) | the parent cannot know which card "Continue" applies to; the shipped charity, earn-back and discharged variants have no draw | blocks (the CTA would be a silent no-op) | T1 (param), ruling L8, FD |
| G15 | `conseqActive` / `conseqCompleted` / `conseqExpired` | Recon: NEW (`:167-169`); shipped: after `chooseFitnessDebt()` the terminal cover shows `SessionCompleteView` "Carried." (`:158`); `.fitnessConsequenceCompleted/Expired` show "Cleared." / "Carried." (`:152-154`); `ConsequenceCarriedScreen`'s window line is a literal by state ("2 days remaining" / "Closed", `:114`) | the nodes describe the carry-forward debt; the two terminal phases describe the earn-back lock; the window line needs a live parameter | degrades | ruling L8, T1, recorded |
| G16 | `sessionComplete` → `homeReclaimed` | `SessionCompleteScreen(durationLabel:doneAction:)`; shipped Done → `returnToIdle` → `.idle` → `homeIdle`; `homeReclaimed` is masked while the cover is up (FD-33) and draws no Done (FD-32) | the design has two screens for one engine state | degrades | ruling L10, FD-33 carried |
| G17 | Kill-during-session, reconcile | `SessionService.reconcile` `:646` restores the phase on cold launch; `.earlyExitUnlock` resumes `.active` (core-loop spec §3) | none on this plan; `consequencePhase` is in-memory, so a kill after the money gate and before cover 5's Done relaunches in `.earlyExit` with no confirmation (shipped shows the receipt) | degrades | ruling L9 (auto-return covers it) |
| G18 | Cancel from the terms | `closeSetup` → `returnToIdle` + dismiss (`:162-169`); the redesign `closeAction` exists | none (the shipped view stays, L3) | — | — |
| G19 | Screen Time authorization lost mid-setup | `beginSession` auth guard → `authPrompt` (`:626-635`); cover 1 (plan 1) | none | — | — |
| G20 | Start refused (lifecycle in progress, obligation outstanding) | `canStartSession` `:240`, `lastStartRefusal` `:89-90`; Home's obligation states own the message | none | — | — |
| G21 | DEBUG seeding for captures | `TITHE_SESSION_PHASE` seam covers six phases with fixed values (`:203-228`); no `setup`-with-values, no `fitnessExitDecision`, no `fitnessConsequence*`; Home seeds are `-titheSeedHome*` only | the seeded route needs per-node values (duration, remaining, elapsed, amount, method, charity, goal, debt) so the live mapping reproduces each fixture string | — | T2 (`SessionSeed`, DEBUG-only) |
| G22 | Captures under the shell | Every session node is a COVER (no tab bar), so the sub-pixel rasterization shift plan 4 found under Gate 4 (FD-33) does not apply; the OS-shield nodes cannot be captured through the app at all (G8) | expect byte-identical fixture-vs-seeded for the fourteen in-app nodes; three nodes fixture-route only | — | T2 |

**Copy PROPOSED for the founder (not settled; captured values are the fixture strings):**
P-1 the commitReview headline's spelled-out duration for values other than "Two hours." ("One
hour.", "Three hours.", and "2h 30m." in figures when minutes are present); P-2 the shield's
session name from the clock when no schedule label exists ("Morning" 5:00–11:59, "Afternoon"
12:00–16:59, "Evening" 17:00–21:59, "Night" otherwise); P-3 the carried window line for one day
("1 day remaining"); P-4 the conseqConfirm headline on the Future path ("$25 to Future." — the
node's fallback is a charity name).

## 2 · Interaction models

### 2.1 The seam (ruling L1)

Every session node is a cover's content. The six shipped covers keep their bindings, their
`interactiveDismissDisabled`, their environment objects and the four-cover ceiling; under
`REDESIGN_ENABLED` each cover renders a redesign flow view in place of the shipped view, exactly
as cover 1 renders `GateScreenTimeScreen` in place of `ReAuthorizationModalView`
(`TitheApp.swift:626-660`). Three flow views in `Integration/`: `RedesignSetupFlow` (Home's setup
cover), `RedesignShieldFlow` (Home's active cover), `RedesignTerminalFlow` (Home's terminal
cover); and three flagged branches inside TitheApp's `exitChainCover`, fitness cover and
consequence cover. Each receives data and closures built at the site from the same service reads
the shipped view makes; each reads no service inside the Phase-6 screen files (the ban pin
stays). Every flag site carries a bare `#else` (`RedesignFlagPinTests`).

```mermaid
sequenceDiagram
    participant M as Member
    participant H as HomeView (shipped orchestrator)
    participant F as Redesign flow views (Integration/)
    participant S as SessionService (unchanged)
    participant A as TitheApp covers (shipped)
    M->>H: Take Your Tithe
    H->>S: beginSetup()
    H->>F: setup cover → RedesignSetupFlow
    F->>F: SessionSetupView (shipped, L3) onContinue → CommitPathsScreen → CommitReviewScreen
    M->>F: slide to commit
    F->>S: startSession(durationMinutes:activitySelection:)  [same body as SetupFlowView]
    S-->>H: phase .active
    H->>F: active cover → RedesignShieldFlow (ShieldScreen, dial from scheduledEnd)
    M->>F: Unlock options
    F->>S: requestUnlockOptions()  → .earlyExitUnlock
    A->>F: exit-chain cover → CommitUnlockScreen
    M->>F: End now
    F->>S: endNow() → .earlyExitPending
    A->>F: ExitPendingScreen (hold 900 ms)
    F->>S: confirmEarlyExit() → .earlyExitConfirm (money) | .fitnessExitDecision (fitness)
    A->>F: ExitConfirmScreen — the money gate, read-only display
    M->>F: Move it and step away
    F->>S: confirmTitheAndExit()  [the shipped call, unchanged]
    S->>S: await ConsequenceService.trigger(...) then phase .earlyExit
    A->>F: cover 5 → ConsequenceConfirmScreen ("$25 to Future.", L11)
    H->>S: returnToIdle() on money .earlyExit (L9: no in-app receipt under the flag)
    M->>F: Done
    F->>S: resetForNewSession(); returnToIdle()
    S-->>H: .idle → Home obOutstanding / obPending (plan 4)
```

### 2.2 The state machine, unchanged, with the redesign surface per state

```mermaid
stateDiagram-v2
    state "SessionPhase (shipped, untouched)" as P {
        idle --> setup: beginSetup
        setup --> active: startSession (slide)
        setup --> idle: close
        active --> earlyExitUnlock: requestUnlockOptions
        earlyExitUnlock --> active: keepReclaiming
        earlyExitUnlock --> earlyExitPending: endNow
        earlyExitPending --> active: reapplyShields
        earlyExitPending --> earlyExitConfirm: confirmEarlyExit (money)
        earlyExitPending --> fitnessExitDecision: confirmEarlyExit (fitness)
        earlyExitConfirm --> active: reapplyShields
        earlyExitConfirm --> earlyExit: confirmTitheAndExit (money gate)
        fitnessExitDecision --> active: reapplyShields (Keep reclaiming)
        fitnessExitDecision --> earlyExit: chooseFitnessDebt (Carry it forward)
        fitnessExitDecision --> fitnessConsequenceActive: chooseFitnessEarnBack (no redesign draw)
        active --> completed: natural end
        completed --> idle: returnToIdle
        earlyExit --> idle: returnToIdle
        fitnessConsequenceActive --> fitnessConsequenceCompleted
        fitnessConsequenceActive --> fitnessConsequenceExpired
        fitnessConsequenceCompleted --> idle: returnToIdle
        fitnessConsequenceExpired --> idle: returnToIdle
    }
    note right of P
      surface under the flag:
      setup → RedesignSetupFlow (shipped terms → CommitPathsScreen → CommitReviewScreen)
      active → ShieldScreen · earlyExitUnlock → CommitUnlockScreen
      earlyExitPending → ExitPendingScreen · earlyExitConfirm → ExitConfirmScreen
      fitnessExitDecision → FitnessExitScreen (first break) / shipped (repeat, discharged)
      completed → SessionCompleteScreen · earlyExit(money) → no cover, auto returnToIdle
      earlyExit(fitness) → ConsequenceCarriedScreen(.open)
      fitnessConsequenceActive → shipped ActiveSessionView (no draw)
      fitnessConsequenceCompleted → ConsequenceCompletedScreen
      fitnessConsequenceExpired → ConsequenceCarriedScreen(.expired)
      ConsequencePhase .confirmed → ConsequenceConfirmScreen (L11) / shipped for cause .owed
    end note
```

### 2.3 Nothing asynchronous is added

The only asynchronous work in the loop is the shipped trigger inside `confirmTitheAndExit`
(`:609-617`), awaited before `.earlyExit` is set; the redesign screens display the phases the
engine already publishes. No timers beyond the shipped one-minute `TimelineView`s; the
redesign shield and unlock screens are driven by the same `TimelineView(.periodic(by: 60))`
the shipped views use.

## 3 · Component and state specification

Only parameters are added to the Phase-6 screens (plan 4 precedent: non-visual, defaulted so the
fixture route is byte-identical, `NodePairIdentityPinTests`). No new screen is drawn; every
missing draw is a founder decision (§1).

| screen | added parameter | default (fixture route) | live source (Integration/) |
|---|---|---|---|
| `CommitReviewScreen` | `headline: String` | `Copy.headline` ("Two hours. Reclaim them.") | `RedesignSessionLoopMapping.reviewHeadline(durationMinutes:)` (P-1) |
| `ShieldScreen` | `progress: Double` (dial), passed to `TitheShieldDial(progress:)` | `TitheShieldDial.Metrics.defaultProgress` | elapsed ÷ total from `scheduledEnd` and `durationMinutes` |
| `FitnessExitScreen` | `continueAction: (Choice) -> Void` where `enum Choice { case carryForward, keepReclaiming }` mirrors the card order | `{ _ in }` | card 0 → `chooseFitnessDebt()`, card 1 → `reapplyShields()` |
| `TitheSwipeDeck` | `onSettle: (Int) -> Void` | `{ _ in }` | feeds the screen's selected index |
| `ConsequenceCarriedScreen` | `windowLabel: String?` | `nil` → `Copy.windowLine(for:)` | `RedesignSessionLoopMapping.windowLine(daysLeft:)` (P-3) |

**State matrix (the flows).** `RedesignSetupFlow`: `step ∈ {setup, paths, review}` on the shipped
`SetupFlowModel` (reused, not copied); `review` cells recomputed on appear from the stores the
shipped `commitAndStartSession` reads. `RedesignShieldFlow`: `phase == .active` → `ShieldScreen`;
`phase == .fitnessConsequenceActive` → shipped `ActiveSessionView` (no draw); `.earlyExitUnlock`
is also `isActive` and is covered by TitheApp's exit-chain cover above this one, as shipped.
`RedesignTerminalFlow`: `.completed` → `SessionCompleteScreen`; `.earlyExit` + wellbeing →
`ConsequenceCarriedScreen(.open)`; `.fitnessConsequenceCompleted` → `ConsequenceCompletedScreen`;
`.fitnessConsequenceExpired` → `ConsequenceCarriedScreen(.expired)`; `.earlyExit` + money → not
presented (L9). Exit chain: one screen per gate phase, exhaustive switch, no default.

**Tokens.** None new: the screens are built; the flows are containers with no chrome of their
own. Formatting reuses `TitheType.fmtDur` (`TitheDesignSystem.swift:2021`) for "38m" / "8h" /
"104h" / "3h" and `RedesignHomeMapping.proseDuration` for prose.

**Interaction rules.** Hold-to-step-away 900 ms and slide-to-commit are the screens' own
controls (pinned). "Stay focused" stays the shipped no-op with `TitheHaptics.tap()`. Back on
`CommitUnlockScreen` → `keepReclaiming()` (as the shipped chevron, `:94-95`). Back on
`ConsequenceCarriedScreen`/`ConsequenceCompletedScreen`/`ConsequenceConfirmScreen` (`backAction`)
→ no-op on a terminal cover (there is nothing behind it; the shipped terminals draw no back).
`SessionSetupScreen.closeAction` is not wired (L3).

---

## Global Constraints

1. **Money-path hard gate.** `confirmTitheAndExit`, `ConsequenceService.trigger`,
   `SettlementService`, `DonationService` and every consequence-execution line are read, cited
   and called through their existing public entry points; not one line of them changes. The
   redesign money gate is a pass-through of the same call the shipped `ExitConfirmView` makes
   (ruling L2). A named pin scans the lane's diff for those files.
2. **No Release behaviour change.** Everything sits behind `REDESIGN_ENABLED` (Debug only) with a
   bare `#else`; `SessionSeed` and the seam extension are `#if DEBUG`. The Release build is
   byte-for-byte the shipped loop.
3. **Copy is FINAL.** Fixture strings render as drawn; P-1 to P-4 are PROPOSED and go to the
   founder in the packet; no other member-facing string is added.
4. **Shipped views stay compiled and pinned.** `SessionSetupView`, `CommitPathsView`,
   `CommitReviewView`, `ActiveSessionView`, `CommitUnlockView`, `EarlyExitDecisionView`,
   `ExitConfirmView`, `SessionCompleteView`, `ReceiptView`, `FitnessExitDecisionView`,
   `ConsequenceConfirmationView` are untouched except two private-to-internal extractions
   (`SetupFlowView.commitAndStartSession`, `ConsequenceConfirmationView.acknowledge`) whose
   bodies do not change.
5. **Captures.** Fixture route (`-titheScreen <node>`) vs seeded route (`-titheSeedSession
   <node>` through the real cover) byte-identical for the fourteen in-app nodes; compare.mjs
   scores recorded against the drop references for the four that have them (`shield`,
   `commitReview`, `sessionComplete`, `exitConfirm`); the OS-shield nodes are fixture-route only
   and say so.
6. **Tests.** Named mutants per pin; floor bumped from 2151 via xcresulttool; ship check with
   defaults only after `xcrun simctl erase` of the default iPhone 17.
7. **Restricted git.** No push, reset, checkout of paths, stash or clean without the founder's
   word. Commits end with `Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>`.

## Rulings (controller, overridable at the hard stop)

- **L1 — The seam.** Cover content swaps under the flag; bindings, dismiss rules, environment
  objects and the four-cover ceiling untouched (precedent: cover 1, plan 1).
- **L2 — The money gate is a pass-through.** `ExitConfirmScreen.moveAction` calls
  `sessionService.confirmTitheAndExit()` and nothing else, the identical call at
  `ExitConfirmView.swift:125`; `goBackAction` calls `reapplyShields()` (`:138`). The founder may
  instead keep the shipped `ExitConfirmView` for this one gate under the flag; the packet shows
  both.
- **L3 — The terms builder stays shipped.** `RedesignSetupFlow` hosts the shipped
  `SessionSetupView` for the `setup` step (it IS the same prototype markup, functional, with the
  app picker and the CL-9 cap) and the redesign `CommitPathsScreen` and `CommitReviewScreen`
  for the next two. The router-only `SessionSetupScreen` is not wired; it is the OB-1/FD-28
  shape again. Alternative for the founder: a state-driven rebuild of the redesign node with the
  app picker added (a designer draw) and the range labels reconciled with CL-9. Registered as
  FD-34.
- **L4 — Linear order kept.** setup → paths → review, as the shipped `SetupFlowModel` and its
  pins; `pickAction` writes `selectedMethod` and advances (the shipped `select`). The spec's
  "Selecting returns to the terms" is recorded as a divergence, not built.
- **L5 — OS-shield nodes are references, not routes.** `shield` (as the OS panel), `shieldConfirm`
  and `shieldEnded` stay fixture-route only; `ShieldScreen` is wired as `sessionActive` (the
  in-app cover), which the router already treats as the same surface (`:605-610`, pinned).
- **L6 — Shield content.** Session name = the schedule block's label when the session started
  from one, else P-2; path line = "Redirecting to " + the path's display name
  (`CommitPathsScreen.Copy.destination(for:)` family); clock = remaining as `h:mm`; progress =
  elapsed fraction; "Stay focused" = haptic no-op; "Unlock options" = `requestUnlockOptions()`.
  The hide affordance is a designer draw (FD-35); until then the flagged active cover has no
  in-cover exit and the packet says so.
- **L7 — Unlock tiles follow the spec** (duration × 4, × 52), a recorded divergence from the
  shipped elapsed-based tiles; figure = elapsed via `fmtDur`.
- **L8 — Fitness exit.** First break of the week: `FitnessExitScreen`, card 0 → `chooseFitnessDebt()`,
  card 1 → `reapplyShields()`. Repeat break or discharged (`FitnessExitDecisionView.exitState`
  `:161-172`, recomputed at the site from the same inputs): the shipped view (no draw; FD-36,
  together with the retired earn-back and charity-at-exit branches). `.earlyExit` on wellbeing →
  `ConsequenceCarriedScreen(.open)` over the stored `FitnessDebt`; the two earn-back terminals →
  `ConsequenceCompletedScreen` / `ConsequenceCarriedScreen(.expired)` with the semantic gap
  recorded (G15).
- **L9 — No in-app money terminal.** Under the flag Home's terminal cover excludes `.earlyExit`
  on money paths, and `handlePhaseChange` calls `returnToIdle()` on entering it (the call the
  shipped receipt's Done makes, made automatically); cover 5 (`conseqConfirm`) carries the
  confirmation over Home, and Home shows `obOutstanding`/`obPending` (plan 4). `ReceiptView`
  keeps compiling for Release. FD-37 offers the alternatives (keep the receipt; draw a terminal).
- **L10 — `sessionComplete` is the surface; FD-33 carried.** Done → `returnToIdle()` → `homeIdle`.
  `homeReclaimed` stays Debug-only until FD-32 gives it a Done; the alternative seam (a
  `terminalCoverHidden` state mirroring `sessionCoverHidden`, Done hides the cover, Home's
  reclaimed Done returns to idle) is specified in the packet and is one task once ruled.
- **L11 — `conseqConfirm`.** `.confirmed(.owed)` on Future → the node with P-4;
  `.confirmed(.completed)` on cause → the node with the charity name; every other outcome/path →
  the shipped view (no draw; FD-38). Done → `acknowledge()` (the shipped `resetForNewSession` +
  `returnToIdle`). The shipped auto-dismiss is not carried into the node (the node has Done).
- **L12 — Seeds feed inputs, never strings.** `-titheSeedSession <node>` sets the engine and
  store values (duration, start, remaining, amount, method, charity, goal target/current, debt)
  that make the live mapping produce the fixture's strings, through the same DEBUG seam that
  exists (`applyDebugSessionPhaseIfNeeded`, extended with the missing phases), plus
  `-titheSeedSessionShieldedCount <n>` for the app count the picker's opaque tokens cannot seed.

## File structure

| file | change |
|---|---|
| `Tithe/Screens/Redesign/Integration/RedesignSessionLoopMapping.swift` | NEW. Pure functions: `reviewCells(...)`, `reviewHeadline(durationMinutes:)`, `timeRange(start:durationMinutes:)`, `shieldedLabel(count:)`, `titheLabel(method:amount:fitnessTarget:unit:)`, `redirectLabel(path:)`, `sessionName(scheduleLabel:now:)`, `pathLine(path:)`, `clockLabel(remainingSeconds:)`, `progress(elapsed:total:)`, `unlockLabels(elapsedSeconds:durationMinutes:)`, `exitConfirmHeadline(method:charityName:)`, `amountLabel(...)`, `completeDuration(seconds:)`, `carriedBlock(debt:now:)`, `windowLine(daysLeft:)`, `confirmHeadline(method:amount:destination:)`, `fitnessChoice(index:)` |
| `Integration/RedesignSetupFlow.swift` | NEW. Home setup cover content: shipped `SessionSetupView` → `CommitPathsScreen` → `CommitReviewScreen`; commit = `SetupFlowView.commitAndStartSession(sessionService:)` |
| `Integration/RedesignShieldFlow.swift` | NEW. Home active cover content over `phase`, `TimelineView` by 60 s |
| `Integration/RedesignTerminalFlow.swift` | NEW. Home terminal cover content over `phase` + method |
| `Integration/RedesignExitChain.swift` | NEW. The three gate screens with their closures, used by TitheApp's `exitChainCover`; plus `RedesignFitnessExit` and `RedesignConsequenceConfirm` builders |
| `Tithe/Screens/Home/HomeView.swift` | flag sites: `setupCover`, `activeCover`, `terminalCover`, `terminalCoverBinding` (L9), `handlePhaseChange` (L9), all with bare `#else` |
| `Tithe/TitheApp.swift` | flag branches in `exitChainCover` (three cases), the fitness cover, the consequence cover |
| `Tithe/Screens/SetupFlowView.swift` | `commitAndStartSession` → `static func commitAndStartSession(sessionService:)` + the instance call (body unchanged) |
| `Tithe/Views/ConsequenceConfirmationView.swift` | `dismiss()` → `static func acknowledge(consequenceService:sessionService:)` + the instance call (body unchanged) |
| `Tithe/Screens/Redesign/CommitFlowSessionScreens.swift` | `CommitReviewScreen.headline`, `ShieldScreen.progress` |
| `Tithe/Screens/Redesign/SessionExitScreens.swift` | `FitnessExitScreen.Choice`, `continueAction: (Choice) -> Void` |
| `Tithe/Components/Redesign/SessionLoopContentBlocks.swift` | `TitheSwipeDeck.onSettle` |
| `Tithe/Screens/Redesign/ConsequenceScreens.swift` | `ConsequenceCarriedScreen.windowLabel` |
| `Tithe/Debug/SessionSeed.swift` | NEW, `#if DEBUG`: `-titheSeedSession <node>` parsing and per-node value table |
| `Tithe/Services/SessionService.swift` | `#if DEBUG` seam only: `applyDebugSessionPhaseIfNeeded` reads `SessionSeed` values and gains `fitnessExitDecision`, `fitnessConsequenceActive/Completed/Expired`, `earlyExitFitness` |
| `Tithe/OnboardingState.swift` | `#if DEBUG`: `-titheSeedSession` implies onboarding complete (as `TITHE_SESSION_PHASE` does, `:360`) and seeds method/amount/charity/goal per node |
| `TitheTests/RedesignSessionLoopMappingTests.swift` | NEW: every mapping function against the fixture strings and the edge rows |
| `TitheTests/RedesignSessionLoopFlowPinTests.swift` | NEW: exhaustive switches; money-gate pass-through pin; diff-scope pin over the money files; seeds resolve; L9 auto-return; flag-site `#else` (via the house pin) |
| `TitheTests/NodePairIdentityPinTests.swift`, `SessionLoopPinTests.swift` | extended for the added parameters' defaults |
| `scripts/ship-check.sh` | `MIN_IOS_TESTS` bump (Task 4) |
| `.planning/redesign/part2-plan5-report.md`, `part2-plan5-review-packet.md`, `part2-plan5-task-reports/` | reports |
| `.planning/FOUNDER-OPEN-DECISIONS.md`, `redesign/must-fix-before-c7.md`, `STATUS.md` | FD-34 to FD-38, must-fix items, status |

### Task 1: Mapping, parameters, mapping tests

1. Write `RedesignSessionLoopMapping` as pure static functions over plain values (no service
   types in signatures beyond `TitheMethod`, `SessionPhase`, `FitnessDebt`, `Date`); every
   function's fixture row is a test (`"20:00 to 22:00"`, `"14 apps"`, `"$25"`, `"1,500 steps"`,
   `"Future"`, `"Two hours. Reclaim them."`, `"Evening"`, `"Redirecting to Future"`, `"1:12"`,
   `"38m"/"8h"/"104h"`, `"Into your savings, moved by you."`, `"To American Red Cross, given by
   you."`, `"3h"`, `"1,100"`, `0.73`, `"400 steps"`, `"2 days remaining"`, `"Closed"`,
   `"$25 to American Red Cross."`, P-1 to P-4 rows).
2. Add the five parameters of §3 with defaults; extend `NodePairIdentityPinTests` /
   `SessionLoopPinTests` so the fixture route still constructs every screen with defaults only.
3. Named mutants: (a) `reviewHeadline` drops the period; (b) `clockLabel` pads minutes wrongly
   ("1:2"); (c) `unlockLabels` uses elapsed for the tiles; (d) `fitnessChoice(1)` returns
   carry-forward; (e) `windowLine(1)` pluralises. Each must fail exactly its test.

### Task 2: The seams, the seeds, the captures

1. Extract `commitAndStartSession` and `acknowledge` as static, bodies unchanged; pin the
   extraction (source scan: the same three reads and the same two calls).
2. `RedesignSetupFlow`, `RedesignShieldFlow`, `RedesignTerminalFlow`, `RedesignExitChain`; the
   five flag sites in `HomeView` and the three in `TitheApp`, each with a bare `#else`; the L9
   auto-return in `handlePhaseChange` under the flag.
3. `SessionSeed` and the DEBUG seam extension; `OnboardingState`'s DEBUG seed for method, amount,
   charity ("American Red Cross"), goal target 1,500 / current 1,100, debt.
4. Captures on `tithe-p3-sim` after a fresh install per launch (plan 4's `reset_group`), status
   bar 9:41: for each of the fourteen in-app nodes, fixture route vs seeded route through the
   real cover, `cmp` byte-identical; `-live` captures where a shipped seam already reaches the
   state (`TITHE_SESSION_PHASE=active|earlyExitUnlock|earlyExitPending|earlyExitConfirm|
   sessionComplete`); compare.mjs for the four referenced nodes; the three OS-shield nodes
   fixture-route only, stated.
5. Pins with named mutants: exhaustive switches (a `default:` fails compile: recorded as the
   mutant); money-gate pass-through (the flagged move action's only call is
   `confirmTitheAndExit`; mutant: add a second call); diff-scope (no hunk in `SessionService`
   outside `#if DEBUG`, none in `ConsequenceService`, `SettlementService`, `DonationService`;
   mutant: a comment-only hunk outside the DEBUG block, which the scan must flag); L9 auto-return
   fires for money `.earlyExit` and not for wellbeing (mutant: invert the method guard); every
   `SessionSeed` node resolves to a phase and the live mapping reproduces its fixture strings.

### Task 3: The review packet (founder hard stop)

Node-by-node: fixture capture, seeded capture, live capture where reachable, the seam that
selects the state, the shipped call each CTA makes, the compare.mjs score where a reference
exists; the rulings L1 to L12 with their alternatives; FD-34 to FD-38 and FD-33's carried
question with the alternative seam; P-1 to P-4. Published as an artifact (plan 4's packet shape:
one capture per state with a masked note where a node is not capturable live, collapsed layout
under 700 px).

### Task 4: Suite, floor, ship check, report, registers

Full suite via xcresulttool (total, passed, skipped, failed), `MIN_IOS_TESTS` 2151 → new total,
`xcrun simctl erase` of the default iPhone 17 then `bash scripts/ship-check.sh` with defaults;
`part2-plan5-report.md` with the seventeen-node table (route, seam, seeded-vs-fixture,
compare.mjs, recorded), the SDD ledger; FD-34 to FD-38 registered with binding sites; must-fix
items; STATUS stamped. Nothing merges past the packet.

## Self-review

- Every G row maps to a task, a ruling with a registered FD, or "recorded". G14 is the one
  "blocks" row and Task 1 closes it (the deck's settled index).
- No money-path file changes; the DEBUG seam extension in `SessionService` is inside the
  existing `#if DEBUG` block and the diff-scope pin proves it.
- The Release build is unchanged: every site has a bare `#else`, `SessionSeed` is `#if DEBUG`.
- Copy: no new member-facing string is settled; P-1 to P-4 are proposals.
- FD-33 is carried, not decided: L10 keeps the shipped exit (Done → idle) and specifies the
  alternative for the founder.

## Carried, not settled

FD-33 (Home states masked by covers; the `terminalCoverHidden` alternative), FD-34 (terms
builder: shipped vs a state-driven rebuild of the redesign node with an app picker), FD-35
(the shield's hide affordance, a designer draw), FD-36 (fitness exit: repeat-break, discharged,
earn-back and charity-at-exit have no redesign draw), FD-37 (no in-app money terminal: auto-return
vs the receipt vs a draw), FD-38 (`conseqConfirm` for a cause `.owed`; Future wording P-4), FD-3
(fitnessExit escape hatch: the node's "Keep reclaiming" card is that hatch, which answers it if
the founder agrees), FD-7 (sub-line typography on `sessionComplete`/`conseqConfirm`).
