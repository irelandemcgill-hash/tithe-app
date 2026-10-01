# Philanthropy "Coming soon" at launch: implementation plan

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:subagent-driven-development. Steps use checkbox (`- [ ]`) syntax. Every subagent brief carries: no background pollers or wait loops, no desktop automation, no banned git (push, reset, stash, clean, rebase, `checkout --`, amend, `add -p`), never read `.env` or `GoogleService-Info.plist`, reports are asserted-by-others until checked in code. **If the controller's build hold of 2026-10-01 (no `xcodebuild`, `simctl`, build or test runs) is still in force, every RUN step waits for the controller to lift it.** Nothing here is built before her word on this plan (register §T addendum 55), and nothing lands before her word on the pictures and P-183.

**Goal:** at launch, Philanthropy (the `.cause` method: a member's Tithe goes to a cause through Every.org) shows as "Coming soon" and cannot be selected on every surface where a member chooses where the Tithe goes. The control is one in-app launch constant (her delegation, addendum 55 item 5). The downstream gift surfaces stay in code, unreached. A device that already holds `.cause` fails safe: it never crashes, its stored value is never rewritten, and no hour can begin on it until the member picks a live path.

**Architecture:** one constant, `LaunchAvailability.philanthropy = false`, declared beside `TitheMethod` in `Tithe/OnboardingState.swift` (non-gated, no project-file change). Every chooser reads it through one resolver, `RedesignPathMapping.optionState`, which is the same seam the savings kill switch uses (`RedesignPathMapping.offeredPaths`, `RedesignPathMapping.swift:39-41`). Philanthropy stays DRAWN (it is in `offeredPaths`), but it is not SELECTABLE (`selectablePaths`). The doors that start an hour without a chooser (a scheduled block, the watch, a calendar event) are closed by one pure guard in non-gated callers. No gated file is edited.

**Tech stack:** SwiftUI, XCTest, `simctl` captures (iPhone 17, iOS 26.2, dark, text 100%).

**Branch:** `staged/philanthropy-soon` in `/Users/irelandmcgill/Tithe-staged-phil`, from lane `b2f99921`. One writer.

**P-numbering note (controller, 2026-10-01, asserted-by-others, not in this worktree at `b2f99921`):** P-173 to P-181 are taken by her U2/M4 handoff (register addendum 56) and P-182 is held for a time-only E7 line. This plan's one new string is **P-183**.

**Inputs (read, each re-checked at `b2f99921`):**
- Register `.planning/SPEC-DELTA-REGISTER-2026-08-11.md` §T addendum 55 (`:1005-1009`), and addenda 27 to 54 for context: 29 ruling 2 (Community M0 keeps its landed copy, `:870` area), 41 (P-65a: an owed gift gates the next session, `:902`), 45 (M5 "Give instead" deferred; B8 out of launch, `:910`), 51 (P-165 gift headline, `:942-958`), 11 and 12 (the savings kill switch, `:788-790`).
- Board screenshots: `design_handoff_tithe_launch/screenshots/onboarding/10 What do you value.png`, `13 Nothing is lost Philanthropy.png`, `28 Set your Tithe Future and Philanthropy.png`, `29 Where does your Tithe go.png`; `session/S2 Where it redirects.png`; `community-settings/T9 Where it goes.png`, `T9c Your cause.png`, `M0 Coming soon.png` (all opened for this plan).
- Copy register `.planning/audits/2026-09-14-copy-and-docs-audit/copy-register.csv` (grep "Coming soon": no row; see §3).
- House format: `.planning/plans/_GAP-AUDIT-TEMPLATE.md`; `.planning/plans/2026-10-01-u2-m4-gift.md` (on `staged/u2-m4`).

---

## 0. Gap Audit (founder standing rule, 2026-09-09)

Scope: every surface where a member picks the method or path, or sees it, end to end. (1) Onboarding from the fork (10) through the path-specific screens (11 to 16, 28, 29, 35) to the paywall. (2) Starting an hour: S1 terms, S2 "Where it redirects", S3, and the three starts that bypass the app (scheduled block, watch, calendar). (3) Settings: the method switcher (the shipped counterpart of T9) and the Cause row (T9c). (4) Home, Clarity and the Ledger, where the method is shown. (5) A device that already holds `.cause`.

**Release reaches the redesign surfaces.** Both build configurations define `REDESIGN_ENABLED` (`Tithe.xcodeproj/project.pbxproj:3290` Debug, `:3346` Release), so onboarding is `RedesignOnboardingContainerView` (`TitheApp.swift:602-606`) and setup is `RedesignSetupFlow` (`HomeView.swift:2118-2135`). Settings is the shipped `SettingsView` (`TitheApp.swift:722`; plan 9 was cut under register §T, "B-reduced").

### 0.1 Checklist

| # | Flow step / surface | What exists (cite) | Gap | Severity | Owner / task |
|---|---|---|---|---|---|
| 1 | Onboarding 10 "What do you value" (the fork) | `ForkScreen` draws `offeredPaths(savingsEnabled:)` (`ForkScreen.swift:146-159`); Philanthropy is a live, selectable cell; `canContinue` admits it (`:135-138`); the container writes the pick (`RedesignOnboardingContainerView.swift:70-76`) | Philanthropy can be chosen | blocks launch (addendum 55) | T2, T3 |
| 2 | Onboarding resume on a device holding `.cause` | a stored method resumes at `.redirect` (`OnboardingState.swift:338-340`) with the stored path preselected (`RedesignOnboardingContainerView.swift:74`) | a seeded Philanthropy would be marked and committable | blocks launch | T3 |
| 3 | 11 to 13 "Nothing is lost" | `PathConcreteScreen(path:)` from the stored method (`RedesignOnboardingContainerView.swift:77-79`); the Philanthropy line `PathConcreteScreen.swift:61` | 13 is reachable only by choosing Philanthropy at 10 | none once rows 1-2 close (unreached by construction) | D-2 |
| 4 | 14 to 16 "Your Tithe" | `TheDealScreen(path:)` (`RedesignOnboardingContainerView.swift:80-82`); Philanthropy keys `TheDealScreen.swift:67-78` | 16 likewise | none once rows 1-2 close | D-2 |
| 5 | 28 "Set your Tithe" (Future and Philanthropy) | `RedesignAmountFlow` (`RedesignOnboardingContainerView.swift:152-166`), `.cause` arm `RedesignAmountFlow.swift:34`, `:54` | the Philanthropy arm becomes unreached; Future still reaches 28 | none | D-2 |
| 6 | 29 "Where does your Tithe go" | Future only (link accounts) | none | n/a | none |
| 7 | 35 "Which cause" | `RedesignCharityFlow` (`RedesignOnboardingContainerView.swift:276-289`), routed only from `.amount` when the method is not Future (`OnboardingState.swift:779-789`) | unreached once rows 1-2 close; `nextScreen` is not edited (D-2) | none | D-2 |
| 8 | S1 terms for a member holding `.cause` | the path pill label (`SessionSetupView.swift:270-275`) and the board's destination and consequence lines (`:571-597`) state Philanthropy and the cause | S1 states the stored path; it offers nothing new | polish | D-6 (unchanged) |
| 9 | S1 "Start reclaiming" | `continueFromTerms` goes to S3 unless `mustChoosePathFirst` (`RedesignSetupFlow.swift:164-177`), which today only catches Future while savings is off | a member holding `.cause` would start an hour whose early exit is the gift path | blocks launch | T7 |
| 10 | S2 "Where it redirects" | `CommitPathsScreen` (`CommitFlowSessionScreens.swift:51-123`), one screen behind three mounts: `RedesignSetupFlow.swift:89`, `SessionSetupView.swift:387` (board pill), `:734` (shipped-layout pill); `pickAction` writes the method (`RedesignSetupFlow.swift:102`, `SessionSetupView.swift:679-685`) | Philanthropy is a live panel | blocks launch | T4 |
| 11 | S3 "To" cell, S5 stake, E3 / E4 / E5 Philanthropy, the Every.org cover | `RedesignSessionLoopMapping.swift:318-326` (E3 verb and line), `RedesignExitChain.swift:201-231` (E4, E5), `RedesignShieldFlow.swift:71-73` (S5), the donation cover in `TitheApp.swift` (after `:924`) | reached only by an hour that began on `.cause` | none once rows 9, 16-18 close; an hour already running at update is C-1 | T7, T8; D-7 |
| 12 | The suggested-redirect card | `RedirectRecommendationEngine.decide` can propose `.cause` (mapped rule `:148-160`, fingerprint fallback `:134-146`); `validated` gates Future only (`:170-178`); the card is drawn in the shipped layout only (`SessionSetupView.swift:514-517`) and its CTA writes the method (`SessionSetupPeripherals.swift:242-246`) | a door onto Philanthropy, not drawn in Release's board layout today | degrades (latent door) | T6 |
| 13 | Settings "Method" row | `SettingsView.swift:592-609` shows `redirectLabel` of the stored method | states the stored path; truthful | none | unchanged |
| 14 | Settings method switcher (shipped T9 counterpart) | `MethodSwitcherSheet` (`Screen6_Redirect.swift:253-404`): all three visible (`:277`), Future dimmed while savings is dark (`:279-281`, `:320-334`), preselects the stored method (`:390-392`); choosing `.cause` opens an inline cause list (`:337-352`) and Save writes it (`:357-364`) | Philanthropy can be chosen and saved | blocks launch | T5 |
| 15 | Settings "Cause" row (T9c counterpart) | drawn only when the stored method is `.cause` (`SettingsView.swift:614-631`), opens `Screen9C_CharityPicker(settingsMode: true)` (`:1048-1050`) | reached only on a device holding `.cause`; it names who an existing gift goes to and starts no money path | none | D-4 (unchanged) |
| 16 | A scheduled block adopted on return | `ScheduleService.ingest` calls `startScheduledSession` (`ScheduleService.swift:281`), wired in `TitheApp.swift:268-274` to `startSession(source: .scheduled)`; the engine reads the standing method (`SessionService.swift:500-501`, `:589-590`) | an hour can begin on a stored `.cause` with no chooser | blocks launch | T8 |
| 17 | A watch start, and the watch's Begin | `TitheApp.swift:318-340`; `WatchSessionBridge.canStartRemotely` (`WatchSessionBridge.swift:70-72`) | same; Begin lit | blocks launch | T8 |
| 18 | A calendar start | `CalendarService.triggerIfAllowed` (`CalendarService.swift:459-494`, start at `:481`) | same | blocks launch | T8 |
| 19 | Home H2 gift card, B4 Philanthropy sheet, the Every.org hand-off | Home's gift CTA and note (`HomeView.swift:1325`, `:1666-1669`); `RedesignObligationMapping.fulfillCopy` (`:146-164`); `RedesignFulfillFlow.swift:117-129` | reached only by an existing `.cause` record; an owed gift gates the next session (`ObligationPolicy.gatesNextSession`, `ObligationPolicy.swift:92-99`; P-65a, addendum 41) | none (must stay reachable) | D-4 (unchanged) |
| 20 | Home H11 "Where it redirects" | built from records, never from the stored method (`RedesignHomeMapping.swift:287-330`) | history, not a choice | none | unchanged |
| 21 | Ledger | method labels and outcome words (`LedgerView.swift:257`, `:408-425`, `:822`, `:893-907`) | history | none | unchanged |
| 22 | Clarity "Where it went" | the live tab passes `splits: []` (`RedesignClarityTab.swift:201`); the three rails are fixture only (`ClarityScreen.swift:760-766`) | not drawn in the live app | none | unchanged |
| 23 | Manifesto beat 5 | "A cause you believe in." (`ManifestoScreen.swift:405`) | a promise of the path at the cold open | polish (copy) | O-3 (hers) |
| 24 | E6 fitness exit | the board's E6 for every fitness break (`TitheApp.swift:904-910`); "Give instead" exists only on B8 (`ObligationScreens.swift:120-140`), and B8 is out of launch (addendum 45) | no Philanthropy door | none | unchanged |

**Compiled, never reached, not changed** (both configurations define `REDESIGN_ENABLED`, so every `#else` arm is dead): the shipped onboarding fork `Screen6_Redirect` (`OnboardingContainerView.swift:23`), `CommitPathsView` (`SetupFlowView.swift:121`), `FitnessExitDecisionView`'s charity option (`FitnessExitDecisionView.swift:540-543`), and the `RedesignProfileScreen` fixture row "Future, Fitness, Philanthropy" (`ProfileScreen.swift:401`; DEBUG router and previews only). Carried as C-3.

**`Tithe/Debug`, out of scope, noted:** `OnboardingSeed` takes `-titheSeedMethod cause` (`OnboardingSeed.swift:31`); `SessionSeed.method(for: "conseqConfirm")` is `.cause` (`SessionSeed.swift:138`); `DebugScreenRouter` draws `fork`, `charityPicker`, `amountCause`, `conseqConfirm` from fixtures. The fixture route `-titheScreen fork` draws the same `ForkScreen`, so it shows the Coming soon cell too. T9 adds two DEBUG capture aids.

**Gated files touched by this flow, all read only:** `QuizViewModel` and `HabitRecommendationEngine` hold no reference to the method (`grep -cE "TitheMethod|\.cause|selectedMethod|Philanthrop|charity|Charity"` returns 0 for both); the values quiz recommends habits and never writes `TitheMethod` (`SettingsView.swift:584-591`). The only method recommender is the non-gated `RedirectRecommendationEngine` (row 12). `SessionService`, `ConsequenceService`, `ObligationPolicy`, `ObligationSurface`, `DonationService` and `LaunchConfigService` are read, never edited.

### 0.2 The savings switch, and why this plan reuses its seam but not its look

- **The seam.** `LaunchConfigService.savingsEnabled` (gated; `LaunchConfigService.swift:21`) is a server flag, observed by both redesign choosers (`ForkScreen.swift:62`, `CommitFlowSessionScreens.swift:65`) and filtered through one pure resolver, `RedesignPathMapping.offeredPaths(savingsEnabled:)` (`RedesignPathMapping.swift:39-41`). It is honoured at 33 sites in 10 files (`git grep -n savingsEnabled -- Tithe | wc -l`). The recommendation card has the same guard (`RedirectRecommendationEngine.swift:174`), and the start route sends a stored Future through S2 first (`RedesignSetupFlow.swift:175-177`).
- **The look.** With savings dark the choosers HIDE Future: "equal peers, no placeholder, no explanation line" (`RedesignPathMapping.swift:31-33`). Only the shipped Settings switcher keeps Future visible, dimmed, with its sublabel replaced (`Screen6_Redirect.swift:320-334`).
- **This plan.** Her ruling is "showing Philanthropy as 'Coming soon' and not selectable" (addendum 55), so Philanthropy stays in `offeredPaths` (drawn) and leaves a new `selectablePaths` (chosen). The constant is in-app, not a server flag, so it is a `static let`, not an `@ObservedObject`: nothing republishes, and every pure function takes it as a defaulted parameter so tests can pass both values.

### 0.3 Interaction models

#### Onboarding's choice with Philanthropy unavailable

Design decision: the fork draws three cells in the ruled order (R3). Philanthropy's cell is dimmed, its second line reads P-183 "Coming soon", and it is not a button (no haptic, no selection). A device that resumes at the fork holding `.cause` sees no cell marked and a dead Continue until a live path is tapped (the savings precedent, `ForkScreen.swift:120-138`). The Philanthropy-only screens (13, 16, 35) are never reached because nothing can write `.cause` (D-2).

```mermaid
sequenceDiagram
  participant M as Member
  participant C as RedesignOnboardingContainerView
  participant F as ForkScreen (10)
  participant P as RedesignPathMapping
  participant L as LaunchAvailability
  participant S as OnboardingState
  C->>F: .redirect, initialSelection = stored path (nil, or .philanthropy on a device holding .cause)
  F->>P: offeredPaths(savingsEnabled)
  loop each drawn path
    F->>P: optionState(path, availableLine, selection)
    P->>L: isComingSoon(method(for: path))
    L-->>P: true for .cause (philanthropy = false)
  end
  F-->>M: Future and Fitness live; Philanthropy dimmed, "Coming soon", not a button
  alt taps Philanthropy
    M->>F: tap
    F-->>M: nothing (disabled: no haptic, no selection)
  else resumed holding .cause
    F-->>M: no cell marked; Continue dead (canContinue false)
  end
  M->>F: tap Fitness or Future
  F->>F: selection = path; canContinue true
  M->>F: Continue
  F->>C: primaryAction(path)
  C->>S: selectedMethod = .wellbeing or .future; advance()
  S-->>M: 12 or 11, then 15 or 14 (13, 16, 35 never reached)
```

```mermaid
stateDiagram-v2
  state "UI: the fork (10)" as UI {
    [*] --> NothingChosen: fresh member
    [*] --> SeededComingSoon: resumed holding .cause
    NothingChosen --> NothingChosen: tap Philanthropy (disabled)
    SeededComingSoon --> SeededComingSoon: Continue (dead)
    NothingChosen --> LiveChosen: tap Future or Fitness
    SeededComingSoon --> LiveChosen: tap Future or Fitness
    LiveChosen --> LiveChosen: tap the other live path
    LiveChosen --> Advanced: Continue
  }
  state "System: stored method" as SYS {
    [*] --> StoredNil
    [*] --> StoredCause
    StoredNil --> StoredLive: primaryAction writes .future or .wellbeing
    StoredCause --> StoredCause: the fork draws and writes nothing
    StoredCause --> StoredLive: primaryAction
  }
```

#### A device that already holds `.cause`, and the doors into an hour

Design decision: nothing rewrites the stored value (no migration, addendum 55 item 4). Every door into an hour asks one pure question, `LaunchAvailability.storedMethodMayStartAnHour()`, or routes through S2. In the app, "Start reclaiming" sends the member to S2 first, where Philanthropy is Coming soon and nothing is marked current; a pick writes a live path and goes on to S3. The three doors without a chooser start nothing; a scheduled block is not marked consumed, so it is offered again once a live path is chosen.

```mermaid
sequenceDiagram
  participant M as Member
  participant H as Home and S1
  participant RF as RedesignSetupFlow
  participant S2 as CommitPathsScreen (S2)
  participant X as Schedule, watch, calendar
  participant L as LaunchAvailability
  participant E as SessionService (gated, read only)
  Note over M,E: the device holds .cause
  M->>H: Start reclaiming
  H->>RF: continueFromTerms()
  RF->>L: mustChoosePathFirst(.cause) is true
  RF->>S2: .paths, choosingPathBeforeReview
  S2-->>M: Philanthropy "Coming soon", nothing marked current
  M->>S2: pick Fitness or Future
  S2->>RF: selectedMethod written, advance to S3
  RF->>E: startSession (a live path)
  X->>L: storedMethodMayStartAnHour()
  L-->>X: false while .cause is stored
  X-->>X: no startSession; logged; the block is retried at the next ingest
```

```mermaid
stateDiagram-v2
  state "UI" as UI {
    HomeIdle --> S1: Start reclaiming
    S1 --> S2Forced: Start reclaiming, stored .cause
    S1 --> S3: Start reclaiming, live path
    S2Forced --> S3: pick a live path
    S2Forced --> S1: back
    S3 --> S5: slide to commit
  }
  state "System" as SYS {
    HoldsCause --> HoldsCause: schedule, watch or calendar start refused
    HoldsCause --> HoldsLive: S2 pick, Settings save, or the fork
    HoldsLive --> HourRunning: any door
    HoldsCause --> HourRunningOnCause: only an hour already running at the update (C-1)
  }
```

#### Error states and recovery paths

| Error or edge | Where it surfaces | What the member sees | Recovery |
|---|---|---|---|
| Taps the Coming soon cell or panel | fork, S2, Settings | nothing happens; VoiceOver reads it dimmed | tap a live path |
| Resumed onboarding holding `.cause` | fork | no cell marked, Continue dead | tap a live path; the stored value is replaced only by that pick |
| Holds `.cause`, taps "Start reclaiming" | S1 | S2, Philanthropy Coming soon, nothing marked | pick a live path; S3 follows |
| Holds `.cause`, backs out of S2 | S2 back | S1 (`flow.goBackSkippingPaths()`, `RedesignSetupFlow.swift:94-97`) | nothing stored changes; the next Start goes to S2 again |
| Holds `.cause`, a scheduled block begins | `ScheduleService.ingest` | nothing (no shield, no hour) | logged; the block is not marked consumed (`ScheduleService.swift:281-292`), so the next ingest after a live pick adopts it |
| Holds `.cause`, starts from the watch | watch | Begin dimmed (T8); if the context is stale, the phone refuses and logs | open the app and pick a live path |
| Holds `.cause`, a calendar event begins | `CalendarService.triggerIfAllowed` | nothing | the staged event stays (`CalendarService.swift:487-492`), so the next rescan retries |
| Holds `.cause`, opens the Settings switcher | Settings | Philanthropy dimmed with "Coming soon", nothing preselected, Save disabled | pick a live path and save, or close: nothing is written |
| Holds an owed gift (`.cause` record) | Home H2, B4 | the gift card and sheet, as today | "Give now" opens Every.org as today; the gate on the next hour lifts on completion (P-65a) |
| An hour already running on `.cause` when the update installs | E1 to E3 Philanthropy | the gift path for that hour | carried C-1: the engine is gated; she updates with no hour running |
| Savings dark AND Philanthropy coming soon | fork, S2 | Fitness live, Philanthropy Coming soon, Future hidden | Fitness is the one live path (STATUS reports `savingsEnabled = true` in production since 2026-09-22, `.planning/STATUS.md:77`, asserted-by-others) |
| An unreadable stored method (not a raw value) | every door | as today: `TitheMethod(rawValue:)` is nil, so it is not "coming soon"; the engine's own nil handling applies (`ConsequenceService.swift:131-145`) | unchanged by this plan |

### 0.4 State matrix, hierarchy and tokens, interaction rules

**State matrix**

| Surface | Component | Philanthropy coming soon (launch) | Live path, not current | Live path, current | Device holding `.cause` | Philanthropy on (later) |
|---|---|---|---|---|---|---|
| Fork (10) | Philanthropy cell | dimmed name, line P-183, disabled, never selected | n/a | n/a | not marked; Continue dead | as Future and Fitness |
| | Future / Fitness cells | unchanged | unselected tile | selected tile | unselected until tapped | unchanged |
| | Continue pill | enabled only for a live selection | | enabled | disabled until a live tap | unchanged |
| S2 | Philanthropy panel | photo at `TitheOpacity.disabled`, line P-183, no border, disabled | n/a | n/a | not marked current | the member's cause, tappable |
| | Future / Fitness panels | unchanged | no border | glass border | no border until picked | unchanged |
| S1 "Start reclaiming" | route | S3 for a live path | | | S2 first | S3 |
| Settings switcher | Philanthropy card | `SilverCard` at the sheet's dim (`0.45`, existing), subtitle P-183, hint "Not yet available" (existing), not tappable | | | not preselected; Save disabled until a live pick | selectable; picking it opens the cause list |
| Settings | Cause row | absent (method not `.cause`) | | | present, unchanged (D-4) | present for `.cause` |
| Schedule, watch, calendar | start | starts for a live path | | | refused, logged; watch Begin dimmed | starts |
| Home H2 / B4, Ledger, H11 | gift and history | unchanged | | | unchanged; an owed gift stays settleable | unchanged |

**Component hierarchy and tokens: the "Coming soon" card variant**

```
TithePathCell (isAvailable == false)                       Tithe/Components/Redesign/OnboardingContentBlocks.swift
├── Button(.plain) .disabled(!isAvailable)                  no haptic, no action, VoiceOver "dimmed"
│   └── VStack(alignment: .leading, spacing: 6)             `Tithe Prototype.dc.html:300/305`, unchanged
│       ├── Text(name "Philanthropy")
│       │     TitheTypography.blockTitle, RedesignTracking.blockTitle,
│       │     TitheColors.statementInk.opacity(TitheOpacity.disabled = 0.4), .titheLineBox(.blockTitle)
│       └── Text(P-183 "Coming soon")
│             TitheTypography.bodySmall (16), TitheColors.creamInk.opacity(Metrics.unselectedLineOpacity = 0.72),
│             .titheLineBox(.bodySmall)                     the unselected line, legible, not dimmed
│     padding Metrics.padding (20); fill TitheColors.groundTile.opacity(Metrics.unselectedFillOpacity = 0.92);
│     radius Metrics.radius = TitheRadius.block (18); no border; never `.isSelected`
└── (in ForkScreen.pathCells, VStack spacing TithePathCell.Metrics.gap = 9, groupTopMargin 8)

TithePathPanel (isAvailable == false)                      Tithe/Components/Redesign/SessionLoopContentBlocks.swift
├── Button .disabled(!isAvailable)
│   └── ZStack(alignment: .bottomLeading)
│       ├── TitheCoverPhoto("sessionPhoto-s2c") .opacity(TitheOpacity.disabled)   the ground shows through
│       ├── LinearGradient scrim (unchanged: TitheDark.ground 0 at 0.40, 0.85 at 1.0)
│       └── VStack(spacing: Metrics.nameToDestGap = 4)
│           ├── Text(name) TitheTypography.priceFigure, tracking Metrics.nameTracking, TitheDark.ink
│           └── Text(P-183) TitheTypography.Handoff.body, TitheDark.ink80   (the destination slot)
│     radius Metrics.radius (22); no border (isSelected is false); a11y label "Philanthropy, Coming soon" (existing format)

MethodSwitcherSheet card (shipped Settings)                Tithe/Screens/Screen6_Redirect.swift
└── SilverCard(name: "Philanthropy", subtitle: P-183, isSelected: false)
      .opacity(0.45) (existing literal, the savings precedent); .accessibilityHint("Not yet available") (existing)
```

**Interaction rules:** no new animation and no new transition. A tap on a Coming soon option does nothing: no haptic (the cell's `TitheHaptics.selection()` sits inside the disabled button), no selection, no navigation. VoiceOver reads the option's name and line and "dimmed", and never "selected". Type follows each screen's existing cap (S2 is presented with `.titheTypeCeiling()`, `SessionSetupView.swift:752`; the Settings sheet likewise, `SettingsView.swift:1045-1046`). The Coming soon line is a 16pt sentence line on the fork, the panel's existing 15pt destination slot on S2 (an allowed label exception, pinned by `RedesignSessionLoopFlowPinTests.swift:2347`), and the existing subtitle slot in Settings.

---

## 1. Global constraints

- **No gated file is edited.** Files edited (all non-gated): `Tithe/OnboardingState.swift`, `Tithe/Utilities/CopyBank.swift`, `Tithe/Screens/Redesign/Integration/RedesignPathMapping.swift`, `Tithe/Components/Redesign/OnboardingContentBlocks.swift`, `Tithe/Screens/Redesign/ForkScreen.swift`, `Tithe/Components/Redesign/SessionLoopContentBlocks.swift`, `Tithe/Screens/Redesign/CommitFlowSessionScreens.swift`, `Tithe/Screens/Screen6_Redirect.swift`, `Tithe/Services/RedirectRecommendationEngine.swift`, `Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift`, `Tithe/TitheApp.swift`, `Tithe/Services/CalendarService.swift`, `Tithe/Services/WatchSessionBridge.swift`, and DEBUG-only lines in `Tithe/Screens/SettingsView.swift`, `Tithe/Debug/SessionSeed.swift`, `Tithe/Debug/TabSeed.swift`. Calling an existing public read (`LaunchConfigService.shared.savingsEnabled`, `ObligationPolicy`) is allowed and named where used.
- **One source of truth.** `LaunchAvailability.philanthropy` is declared once. Every other read goes through `LaunchAvailability`; no file carries a literal `true` or `false` default for `philanthropyAvailable` (pinned in T1).
- **No migration and no write of member data.** Nothing writes, clears or rewrites a stored `selectedMethod` or `selectedCharity`; only a member's own pick does. No schema or App Group key changes.
- **The downstream gift surfaces stay in code, byte-identical:** E3 / E4 / E5 Philanthropy, B4 gift, the cause pickers, `DonationService`, the Every.org cover, `PathConcreteScreen` / `TheDealScreen` / `RedesignAmountFlow` Philanthropy arms, `OnboardingState.nextScreen`.
- **Money-path posture.** The savings kill switch, which withdrew a path, was converted by her as money-path gating (addenda 11, 12). This plan edits no gated file, but T7 and T8 close doors into the consequence engine, so `tithe-payments-eng` reads T7 and T8 against this plan before landing. Her word on the plan is required before any code (addendum 55).
- `#if REDESIGN_ENABLED` count unchanged from base: `git grep -c "#if REDESIGN_ENABLED" -- Tithe | awk -F: '{s+=$2} END {print s}'` reads 34 at `b2f99921` (this command counts two comment lines, `CommitFlowSessionScreens.swift:62` and `TitheApp.swift:800`; the u2-m4 plan's "32" counted without them). `MoneyPathDigestPinTests.pinned` (`TitheTests/MoneyPathDigestPinTests.swift:21-41`) must pass UNCHANGED: none of its eleven files is touched.
- **Copy.** P-183 is PROPOSED (doc comment, not the register) until her word. FINAL strings reused unchanged: "Philanthropy" (register row 883), "Where it redirects" (row 103), "Continue". No em dashes, no exclamation points, no bold, no banned words in member-facing strings. Log lines carry no em dashes either.
- **Tests go in existing files:** `TitheTests/KillSwitchPathFilterTests.swift` (the path gate's one mutant map, as its header asks, `:16-19`), `TitheTests/SessionLoopPinTests.swift`, `TitheTests/CalendarServiceTests.swift`. Every behaviour has a named mutant that dies, applied in the working tree only and restored by edit. The floor rises by the MEASURED count, with its history entry in the same commit.
- Reviews: `swift-reviewer` on the diff; `a11y-architect` on T3, T4, T5 (screen edits); `tithe-payments-eng` on T7, T8. Captures dark, text 100%, iPhone 17. Nothing lands before her word.

## 2. Design decisions for her (each with a recommendation)

- **D-1: the look of a disabled option against the board.** The board draws no unavailable state for 10, S2 or T9; the nearest drawn pattern is M0's "COMING SOON" eyebrow (`community-settings/M0 Coming soon.png`), and the shipped precedent is the Settings switcher's dimmed card with its sublabel replaced (`Screen6_Redirect.swift:320-334`).
  - **(A) RECOMMENDED: same cell, second line replaced.** The cell keeps its size, place and order; the name dims to `TitheOpacity.disabled`; the second line reads P-183 "Coming soon" at the normal unselected line tone (legible); not a button; never marked. S2: the photograph dims, the destination slot reads P-183, no border. Settings: the shipped dim card with P-183 as its subtitle. Reasons: one pattern on all three surfaces, the shipped precedent, no new element and no new type rung, and the line is 16pt (her floor, addendum 48 item 4).
  - (B) M0's eyebrow: keep the line, add a "COMING SOON" tracked-caps label (Futura 12, `TitheTypography.microValue`) at the top of the cell. Closer to M0, but adds a 12pt element to three surfaces and makes the cell taller than its peers.
  - (C) Hide Philanthropy, as savings does. Contradicts her ruling ("showing Philanthropy as 'Coming soon'").
- **D-2: onboarding's Philanthropy-only screens.** RECOMMENDED: simply skipped, by construction. 13, 16 and 35 (and 28's Philanthropy arm) are reached only through `selectedMethod == .cause`, which nothing can write once the fork refuses it. `OnboardingState.nextScreen` is not edited: an explicit skip would add a route for a state no screen can produce, and the old "`.cause` with no charity" route is the build-23 P0 (`OnboardingState.swift:781-785`). Alternative: an explicit guard in `nextScreen` (rejected for that reason).
- **D-3: what S2 and Settings show.** RECOMMENDED: S2 draws all three panels in R3 order with Philanthropy as Coming soon (photograph dimmed, P-183, never current). Settings: the method switcher shows Philanthropy dimmed with P-183, not tappable and never preselected; Save stays disabled until a live path is tapped; closing writes nothing. The Settings Method row keeps stating the stored method (truthful).
- **D-4: existing `.cause` records and the Cause row.** RECOMMENDED: unchanged. An owed gift gates the next hour (`ObligationPolicy.swift:92-99`, P-65a), so hiding H2 / B4 / Every.org would lock a member holding one out of reclaiming. History (Ledger, H11) is a record, not a choice. The Settings Cause row appears only for a member who still holds `.cause` and names who an existing gift goes to.
- **D-5: hours that begin without the app in front, on a stored `.cause`.** RECOMMENDED: refused (nothing shielded, nothing charged), logged, retried later (schedule) or left staged (calendar); the watch's Begin dims. Alternatives: (b) let them run on `.cause`, which offers the gift path at an early exit (rejected: the ruling says never); (c) rewrite her stored method at launch, which changes her terms without her (rejected: no migration, addendum 55 item 4).
- **D-6: S1 for a member holding `.cause`.** RECOMMENDED: S1 keeps stating the stored path (pill "Philanthropy", the cause in the destination line); "Start reclaiming" goes to S2 first, the savings precedent (`RedesignSetupFlow.swift:171-177`). Alternative: rewrite S1's lines for this one state (new words; rejected for launch).
- **D-7: an hour already running on `.cause` when the update installs.** RECOMMENDED: carried, not built. The hour keeps the terms it began with; the engine that runs its early exit is gated. She is the only TestFlight member, so she installs the update with no hour running.
- **D-8: where the constant lives.** RECOMMENDED: `Tithe/OnboardingState.swift`, beside `TitheMethod`, which is the type it qualifies. Reasons: non-gated; a new file would need four `project.pbxproj` entries (`grep -c RedesignPathMapping.swift project.pbxproj` is 4); and the enum's own doc already says every list of methods derives from it (`OnboardingState.swift:38-51`).

## 3. P-batch

| P | Words | Where | Status |
|---|---|---|---|
| **P-183** | Coming soon | the second line of the Philanthropy option on the fork (10), S2 and the Settings switcher (D-1 A); also read by VoiceOver as part of each option's label | **PROPOSED**. The words are hers in addendum 55 ("Philanthropy coming soon"; the ruling quotes "Coming soon"), and M0 draws the same words as an eyebrow, but no register row holds them (`grep -i "coming soon" copy-register.csv` returns none; the Community placeholder shipped P-70 "This space opens in a later update." instead, `CommunityScreen.swift:384-385`) |

Reused unchanged (FINAL): "Philanthropy" (row 883), "Where it redirects" (row 103), "Continue".
Existing in code, not in the register, now also reached by the Philanthropy card: the Settings switcher's VoiceOver hint "Not yet available" (`Screen6_Redirect.swift:334`, "CMO-flagged inline copy"). No new words; listed for her as O-5.

---

## 4. Tasks

Order: T1 → T2 → T3, T4, T5, T6 (independent, any order) → T7 → T8 → T9 → T10. T3 and T4 both read T2's resolver; T8 and T9 both edit `TitheApp.swift` (disjoint regions); run them in order, never in parallel. Every RUN step uses lane-private DerivedData under the gate lock (the house standard in `2026-08-12-design-implementation.md`).

### T1: the launch constant, one source of truth, and the pin that the app reads it

**Files:** `Tithe/OnboardingState.swift` (after `TitheMethod`, `:74`); tests in `TitheTests/KillSwitchPathFilterTests.swift`.

- [ ] **Write the failing tests** (KillSwitchPathFilterTests, a new section before `// MARK: - Fixtures`, `:247`):

```swift
    // MARK: - Philanthropy coming soon (register section T addendum 55, 2026-10-01)
    //
    // Her words: "plan Philanthropy coming soon". Delegated (item 5): an in-app launch constant,
    // not a server switch. Philanthropy is DRAWN on every chooser and SELECTABLE on none, and a
    // device that already holds `.cause` fails safe without its stored value being rewritten.

    /// *** NAMED MUTANT `lp-true` (`static let philanthropy = true`): dies. ***
    func testPhilanthropyIsComingSoonAtLaunch() {
        XCTAssertFalse(LaunchAvailability.philanthropy, "addendum 55: Philanthropy is Coming soon at launch")
        XCTAssertTrue(LaunchAvailability.isComingSoon(.cause))
        XCTAssertFalse(LaunchAvailability.isComingSoon(.future))
        XCTAssertFalse(LaunchAvailability.isComingSoon(.wellbeing))
        XCTAssertFalse(LaunchAvailability.isComingSoon(nil), "no method is not a coming-soon method")
        XCTAssertFalse(LaunchAvailability.isComingSoon(.cause, philanthropyAvailable: true),
                       "turning Philanthropy on is this one constant")
    }

    /// One definition, no literal second source, and every consumer reads it.
    ///
    /// *** NAMED MUTANTS `lp-second-source` (a second `static let philanthropy`, or a literal Bool
    /// default for `philanthropyAvailable`, anywhere in the app) and `lp-unread` (a consumer in
    /// `availabilityReaders` drops its `LaunchAvailability.` read): each dies. ***
    func testOneConstantAndTheWholeAppReadsIt() throws {
        let literalDefault = try NSRegularExpression(pattern: #"philanthropyAvailable:\s*Bool\s*=\s*(true|false)"#)
        var definitions = 0
        for directory in Self.appDirectories {
            for path in try RedesignSourceScan.swiftFiles(in: directory) {
                let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile(path))
                definitions += code.components(separatedBy: "static let philanthropy = ").count - 1
                XCTAssertEqual(literalDefault.numberOfMatches(in: code, range: NSRange(code.startIndex..., in: code)), 0,
                               "\(path): a literal default is a second source of truth; default to LaunchAvailability.philanthropy")
            }
        }
        XCTAssertEqual(definitions, 1, "exactly one launch constant")
        let home = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/OnboardingState.swift"))
        XCTAssertTrue(home.contains("static let philanthropy = false"), "it lives beside TitheMethod")
        for reader in Self.availabilityReaders {
            let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile(reader))
            XCTAssertTrue(code.contains("LaunchAvailability."), "\(reader) must read the launch constant")
        }
    }

    /// Fail safe for a device that already holds `.cause`: never preselected, never started on,
    /// never rewritten. A stored Future keeps the savings precedent (it stands).
    ///
    /// *** NAMED MUTANTS `lp-preselect-cause` (`preselection` returns the stored value) and
    /// `lp-guard-inverted` (`storedMethodMayStartAnHour` returns `isComingSoon`): each dies. ***
    func testAStoredCauseIsNeitherPreselectedNorStartable() throws {
        XCTAssertNil(LaunchAvailability.preselection(.cause))
        XCTAssertEqual(LaunchAvailability.preselection(.future), .future, "the savings precedent: a stored Future stands")
        XCTAssertEqual(LaunchAvailability.preselection(.wellbeing), .wellbeing)
        XCTAssertNil(LaunchAvailability.preselection(nil))
        XCTAssertEqual(LaunchAvailability.preselection(.cause, philanthropyAvailable: true), .cause)

        let suite = "KillSwitchPathFilterTests.LaunchAvailability"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        defer { defaults.removePersistentDomain(forName: suite) }
        XCTAssertTrue(LaunchAvailability.storedMethodMayStartAnHour(defaults: defaults), "nothing stored: the engine's own rules decide")
        defaults.set(TitheMethod.cause.rawValue, forKey: AppGroup.Keys.selectedMethod)
        XCTAssertFalse(LaunchAvailability.storedMethodMayStartAnHour(defaults: defaults))
        XCTAssertTrue(LaunchAvailability.storedMethodMayStartAnHour(defaults: defaults, philanthropyAvailable: true))
        defaults.set(TitheMethod.wellbeing.rawValue, forKey: AppGroup.Keys.selectedMethod)
        XCTAssertTrue(LaunchAvailability.storedMethodMayStartAnHour(defaults: defaults))
        defaults.set("not a method", forKey: AppGroup.Keys.selectedMethod)
        XCTAssertTrue(LaunchAvailability.storedMethodMayStartAnHour(defaults: defaults),
                      "an unreadable value is not a coming-soon path; the engine's nil handling applies, unchanged")
    }
```

and, in `// MARK: - Fixtures`:

```swift
    /// The app's Swift directories (`swiftFiles(in:)` is not recursive). `Tithe/Debug` is out.
    private static let appDirectories = [
        "Tithe", "Tithe/Components/Redesign", "Tithe/Design", "Tithe/Models", "Tithe/Screens",
        "Tithe/Screens/Home", "Tithe/Screens/Redesign", "Tithe/Screens/Redesign/Integration",
        "Tithe/Screens/Schedules", "Tithe/Services", "Tithe/Utilities", "Tithe/Views",
    ]

    /// Every consumer of the launch constant. Each later task appends its file in its own commit;
    /// T10 checks the final list is exactly these seven.
    private static let availabilityReaders: [String] = [
        // T2: "Tithe/Screens/Redesign/Integration/RedesignPathMapping.swift",
        // T5: "Tithe/Screens/Screen6_Redirect.swift",
        // T6: "Tithe/Services/RedirectRecommendationEngine.swift",
        // T7: "Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift",
        // T8: "Tithe/TitheApp.swift", "Tithe/Services/CalendarService.swift", "Tithe/Services/WatchSessionBridge.swift",
    ]
```

- [ ] **Run; the three fail** (`LaunchAvailability` undefined).
- [ ] **Implement.** `Tithe/OnboardingState.swift`, after the closing brace of `TitheMethod` (`:74`):

```swift
// MARK: - Launch availability

/// What a member may CHOOSE at launch. Register section T addendum 55 (2026-10-01), her words:
/// "plan Philanthropy coming soon"; item 5, delegated: an in-app launch constant, not a server
/// switch (no edit to the gated `LaunchConfigService`, no network, no accidental flip, and turning
/// Philanthropy on warrants its own App Review look, Guideline 3.2.1(vi)).
///
/// THE ONE SOURCE OF TRUTH. Every chooser and every door into an hour reads `philanthropy` through
/// this enum; pure functions take it as a defaulted parameter (`= LaunchAvailability.philanthropy`,
/// never a literal) so tests can pass both values. Pinned by `KillSwitchPathFilterTests`.
///
/// Philanthropy stays DRAWN (shown as "Coming soon") and is not SELECTABLE. Nothing here writes
/// or clears a stored method: a device that already holds `.cause` keeps it, is never offered it,
/// and starts no hour on it until the member picks a live path.
enum LaunchAvailability {
    /// Philanthropy (`.cause`) at launch. Turning it on is this one line and an app update.
    static let philanthropy = false

    /// True for `.cause` while Philanthropy is off: drawn, dimmed, "Coming soon", not a button.
    static func isComingSoon(_ method: TitheMethod?,
                             philanthropyAvailable: Bool = LaunchAvailability.philanthropy) -> Bool {
        method == .cause && !philanthropyAvailable
    }

    /// The method a chooser may preselect: the stored one, unless it is coming soon. A stored
    /// Future while savings is dark still stands (the shipped Settings switcher's precedent).
    static func preselection(_ stored: TitheMethod?,
                             philanthropyAvailable: Bool = LaunchAvailability.philanthropy) -> TitheMethod? {
        isComingSoon(stored, philanthropyAvailable: philanthropyAvailable) ? nil : stored
    }

    /// The doors into an hour that have no chooser (a scheduled block, the watch, a calendar
    /// event) ask this before `startSession`. False only when the STORED method is coming soon;
    /// every other refusal stays the engine's own (`SessionService.canStartSession`).
    static func storedMethodMayStartAnHour(defaults: UserDefaults = AppGroup.defaults,
                                           philanthropyAvailable: Bool = LaunchAvailability.philanthropy) -> Bool {
        let stored = defaults.string(forKey: AppGroup.Keys.selectedMethod).flatMap(TitheMethod.init(rawValue:))
        return !isComingSoon(stored, philanthropyAvailable: philanthropyAvailable)
    }
}
```

- [ ] **Run; the three pass.** Mutants `lp-true`, `lp-second-source` (add `static let philanthropy = true` to `RedesignPathMapping`; and separately a `philanthropyAvailable: Bool = false` default), `lp-preselect-cause`, `lp-guard-inverted`: each dies. (`lp-unread` is exercised from T2 on, when the list has entries.)
- [ ] Commit: `feat(launch): LaunchAvailability.philanthropy = false, one source of truth (register T addendum 55)`.

### T2: the resolver (drawn versus selectable) and P-183

**Files:** `Tithe/Screens/Redesign/Integration/RedesignPathMapping.swift`, `Tithe/Utilities/CopyBank.swift` (`CopyBank.Redesign.Onboarding`, after `screen7CTA`, `:1686`); tests in `TitheTests/KillSwitchPathFilterTests.swift`.

- [ ] **Write the failing tests** (same section) and append `"Tithe/Screens/Redesign/Integration/RedesignPathMapping.swift"` to `availabilityReaders`:

```swift
    /// Drawn is `offeredPaths` (unchanged, savings only); chosen is `selectablePaths`.
    ///
    /// *** NAMED MUTANTS `lp-offered-drops-cause` (`offeredPaths` also filters Philanthropy, so it
    /// is hidden instead of shown) and `lp-selectable-keeps-cause` (`selectablePaths` ignores
    /// `philanthropyAvailable`): each dies. ***
    func testPhilanthropyIsDrawnButNotSelectable() {
        XCTAssertEqual(RedesignPathMapping.offeredPaths(savingsEnabled: true), [.future, .fitness, .philanthropy],
                       "Philanthropy is drawn, in R3 order")
        XCTAssertEqual(RedesignPathMapping.selectablePaths(savingsEnabled: true), [.future, .fitness])
        XCTAssertEqual(RedesignPathMapping.selectablePaths(savingsEnabled: false), [.fitness],
                       "savings dark and Philanthropy coming soon: Fitness alone")
        XCTAssertEqual(RedesignPathMapping.selectablePaths(savingsEnabled: true, philanthropyAvailable: true),
                       [.future, .fitness, .philanthropy])
        XCTAssertTrue(RedesignPathMapping.isComingSoon(.philanthropy))
        XCTAssertFalse(RedesignPathMapping.isComingSoon(.fitness))
        XCTAssertFalse(RedesignPathMapping.isComingSoon(.future))
    }

    /// The one resolver every chooser draws an option through.
    ///
    /// *** NAMED MUTANTS `opt-line-kept` (the coming-soon option keeps its own line), `opt-marked`
    /// (a coming-soon option can be marked current) and `opt-live` (`isAvailable` true): each dies. ***
    func testTheOptionStateTable() {
        typealias O = RedesignPathMapping.OptionState
        XCTAssertEqual(CopyBank.Redesign.Onboarding.pathComingSoon, "Coming soon")   // P-183, PROPOSED
        XCTAssertEqual(RedesignPathMapping.optionState(.philanthropy, availableLine: "Feeding America", selected: .philanthropy),
                       O(line: "Coming soon", isSelected: false, isAvailable: false))
        XCTAssertEqual(RedesignPathMapping.optionState(.philanthropy, availableLine: "Feeding America", selected: nil),
                       O(line: "Coming soon", isSelected: false, isAvailable: false))
        XCTAssertEqual(RedesignPathMapping.optionState(.fitness, availableLine: "8,000 steps", selected: .fitness),
                       O(line: "8,000 steps", isSelected: true, isAvailable: true))
        XCTAssertEqual(RedesignPathMapping.optionState(.future, availableLine: "Chase Savings", selected: .fitness),
                       O(line: "Chase Savings", isSelected: false, isAvailable: true))
        XCTAssertEqual(RedesignPathMapping.optionState(.philanthropy, availableLine: "Feeding America", selected: .philanthropy,
                                                       philanthropyAvailable: true),
                       O(line: "Feeding America", isSelected: true, isAvailable: true))
    }
```

- [ ] **Run; they fail.**
- [ ] **Implement.** `CopyBank.Redesign.Onboarding`, after `screen7CTA`:

```swift
            /// P-183, PROPOSED (register section T addendum 55; not FINAL until her word). The second
            /// line of the Philanthropy option on the fork, S2 and the Settings switcher while
            /// Philanthropy is off (`LaunchAvailability.philanthropy`).
            static let pathComingSoon = "Coming soon"
```

`RedesignPathMapping`, after `offeredPaths` (`:41`); `offeredPaths` itself is unchanged:

```swift
    /// Register section T addendum 55. The paths a member may CHOOSE: what is drawn
    /// (`offeredPaths`), less what is coming soon. Order survives the filter.
    static func selectablePaths(savingsEnabled: Bool,
                                philanthropyAvailable: Bool = LaunchAvailability.philanthropy) -> [RedesignOnboardingPath] {
        offeredPaths(savingsEnabled: savingsEnabled).filter { !isComingSoon($0, philanthropyAvailable: philanthropyAvailable) }
    }

    static func isComingSoon(_ path: RedesignOnboardingPath,
                             philanthropyAvailable: Bool = LaunchAvailability.philanthropy) -> Bool {
        LaunchAvailability.isComingSoon(method(for: path), philanthropyAvailable: philanthropyAvailable)
    }

    /// One drawn option, as every chooser draws it: a coming-soon option reads P-183 in place of
    /// its line, is never marked current, and is not a button.
    struct OptionState: Equatable {
        let line: String
        let isSelected: Bool
        let isAvailable: Bool
    }

    static func optionState(_ path: RedesignOnboardingPath, availableLine: String, selected: RedesignOnboardingPath?,
                            philanthropyAvailable: Bool = LaunchAvailability.philanthropy) -> OptionState {
        let comingSoon = isComingSoon(path, philanthropyAvailable: philanthropyAvailable)
        return OptionState(line: comingSoon ? CopyBank.Redesign.Onboarding.pathComingSoon : availableLine,
                           isSelected: !comingSoon && path == selected,
                           isAvailable: !comingSoon)
    }
```

- [ ] **Run; they pass;** `testTheFilterOnlyEverRemovesFuture` and `SessionLoopPinTests:1153-1154` pass unchanged (`offeredPaths` untouched). Mutants `lp-offered-drops-cause`, `lp-selectable-keeps-cause`, `opt-line-kept`, `opt-marked`, `opt-live`, `lp-unread` (drop the `LaunchAvailability.` read in `isComingSoon`, replacing it with `path == .philanthropy && !philanthropyAvailable`): each dies.
- [ ] Commit: `feat(paths): selectablePaths and optionState; P-183 Coming soon PROPOSED (register T addendum 55)`.

### T3: the fork (10), and onboarding's resume

**Files:** `Tithe/Components/Redesign/OnboardingContentBlocks.swift` (`TithePathCell`, `:196-282`), `Tithe/Screens/Redesign/ForkScreen.swift`; tests in `TitheTests/KillSwitchPathFilterTests.swift`.

- [ ] **Write the failing tests:**

```swift
    /// *** NAMED MUTANT `fork-cause-continues` (`canContinue` reads `offeredPaths` again): dies. ***
    func testTheForkCannotCommitPhilanthropy() {
        XCTAssertFalse(ForkScreen.canContinue(selection: .philanthropy, savingsEnabled: true),
                       "a resumed .cause seed is not a choice")
        XCTAssertFalse(ForkScreen.canContinue(selection: .philanthropy, savingsEnabled: false))
        XCTAssertTrue(ForkScreen.canContinue(selection: .philanthropy, savingsEnabled: true, philanthropyAvailable: true))
        XCTAssertTrue(ForkScreen.canContinue(selection: .fitness, savingsEnabled: false))
        XCTAssertTrue(ForkScreen.canContinue(selection: .future, savingsEnabled: true))
    }

    /// *** NAMED MUTANTS `fork-cell-tappable` (drop `.disabled(!isAvailable)` from `TithePathCell`),
    /// `fork-name-undimmed` (drop the `TitheOpacity.disabled` on the name) and `fork-no-option-state`
    /// (the fork passes `path.line` and `selection == path` again): each dies. ***
    func testTheForkDrawsPhilanthropyAsComingSoon() throws {
        let fork = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/ForkScreen.swift"))
        XCTAssertTrue(fork.contains("RedesignPathMapping.optionState(path, availableLine: path.line, selected: selection)"))
        XCTAssertTrue(fork.contains("isAvailable: option.isAvailable"))
        XCTAssertFalse(fork.contains("isSelected: selection == path"), "a coming-soon seed must not be marked")
        let blocks = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Components/Redesign/OnboardingContentBlocks.swift"))
        let cell = try XCTUnwrap(blocks.range(of: "struct TithePathCell").map {
            String(blocks[$0.lowerBound...].prefix(upTo: blocks.range(of: "enum Metrics", range: $0.upperBound..<blocks.endIndex)!.lowerBound))
        })
        XCTAssertTrue(cell.contains(".disabled(!isAvailable)"), "a coming-soon cell is not a button")
        XCTAssertTrue(cell.contains("TitheOpacity.disabled"), "its name is dimmed")
        XCTAssertTrue(cell.contains("TitheHaptics.selection(); action()"), "the live cell's haptic is unchanged (ruling A-3)")
    }
```

and the dated correction to `testTheCtaIsUnchangedForEveryPathTheListStillDraws` (`:116-125`), whose Philanthropy rows now need the constant passed:

```swift
    /// DATED CORRECTION 2026-10-01 (register section T addendum 55): Philanthropy is still DRAWN
    /// whatever the savings switch says, but it commits only while Philanthropy is on. The savings
    /// claim this test makes is unchanged; `testTheForkCannotCommitPhilanthropy` holds the new rule.
    func testTheCtaIsUnchangedForEveryPathTheListStillDraws() {
        XCTAssertTrue(ForkScreen.canContinue(selection: .fitness, savingsEnabled: false))
        XCTAssertTrue(ForkScreen.canContinue(selection: .fitness, savingsEnabled: true))
        XCTAssertTrue(ForkScreen.canContinue(selection: .philanthropy, savingsEnabled: false, philanthropyAvailable: true))
        XCTAssertTrue(ForkScreen.canContinue(selection: .philanthropy, savingsEnabled: true, philanthropyAvailable: true))
        XCTAssertFalse(ForkScreen.canContinue(selection: nil, savingsEnabled: true),
                       "nothing selected is still nothing selected — the shipped `selection != nil` behaviour")
        XCTAssertFalse(ForkScreen.canContinue(selection: nil, savingsEnabled: false))
    }
```

- [ ] **Run; the new two fail; the corrected one fails to compile** (no `philanthropyAvailable:`).
- [ ] **Implement.** `TithePathCell`: add, between `let isSelected: Bool` (`:199`) and `let action`:

```swift
    /// Register section T addendum 55. False draws the "Coming soon" variant: the name dimmed to
    /// `TitheOpacity.disabled`, the line as passed (P-183), not a button, never selected.
    var isAvailable: Bool = true
```

in `body`, the name's style becomes

```swift
                    .foregroundStyle((isSelected ? TitheColors.espressoDeep : TitheColors.statementInk)
                        .opacity(isAvailable ? 1 : TitheOpacity.disabled))
```

and after `.buttonStyle(.plain)` (before `.accessibilityAddTraits`):

```swift
        // Register section T addendum 55: a coming-soon option is not a button (no haptic, no
        // selection); VoiceOver reads it dimmed.
        .disabled(!isAvailable)
```

`ForkScreen.canContinue` (`:135-138`):

```swift
    static func canContinue(selection: RedesignOnboardingPath?, savingsEnabled: Bool,
                            philanthropyAvailable: Bool = LaunchAvailability.philanthropy) -> Bool {
        guard let selection else { return false }
        // DATED 2026-10-01 (register section T addendum 55): the SELECTABLE list, not the drawn
        // one, so a resumed `.cause` seed (drawn, coming soon) commits nothing.
        return RedesignPathMapping.selectablePaths(savingsEnabled: savingsEnabled,
                                                   philanthropyAvailable: philanthropyAvailable).contains(selection)
    }
```

`ForkScreen.pathCells` (`:146-159`), the `ForEach` line unchanged (pinned):

```swift
            ForEach(RedesignPathMapping.offeredPaths(savingsEnabled: launchConfig.savingsEnabled), id: \.self) { path in
                let option = RedesignPathMapping.optionState(path, availableLine: path.line, selected: selection)
                TithePathCell(
                    name: path.name,
                    line: option.line,
                    isSelected: option.isSelected,
                    isAvailable: option.isAvailable
                ) {
                    selection = path
                }
            }
```

and add to the `pathCells` comment: `// Register section T addendum 55: Philanthropy is drawn as "Coming soon" and is not a button.`

- [ ] **Run; all pass;** `testTheCtaIsDeadWhenTheSeededSelectionIsNoLongerOffered`, `testForkScreenIteratesTheFilteredList`, `RedesignFixPlanAPinTests.testTheFourSelectionPrimitivesFireTheSelectionHaptic` pass unchanged. Mutants `fork-cause-continues`, `fork-cell-tappable`, `fork-name-undimmed`, `fork-no-option-state`: each dies.
- [ ] Dispatch `a11y-architect` on the two files.
- [ ] Commit: `feat(onboarding): the fork draws Philanthropy as Coming soon and cannot commit it (register T addendum 55)`.

### T4: S2 "Where it redirects"

**Files:** `Tithe/Components/Redesign/SessionLoopContentBlocks.swift` (`TithePathPanel`, `:501-570`), `Tithe/Screens/Redesign/CommitFlowSessionScreens.swift` (`CommitPathsScreen`, `:87-104`); tests in `TitheTests/KillSwitchPathFilterTests.swift`.

- [ ] **Write the failing test:**

```swift
    /// One screen covers all three S2 mounts (`testBothChoosersAreTheOnlyTwoMountsOfTheChooserScreen`).
    ///
    /// *** NAMED MUTANTS `s2-panel-tappable` (drop `.disabled(!isAvailable)` from `TithePathPanel`),
    /// `s2-no-option-state` (the chooser passes `destination(for: path)` and `path == selected` again)
    /// and `s2-pick-unguarded` (the action calls `pickAction(path)` unguarded): each dies. ***
    func testS2DrawsPhilanthropyAsComingSoonAndNeverPicksIt() throws {
        let screens = RedesignSourceScan.codeOnly(
            try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/CommitFlowSessionScreens.swift"))
        XCTAssertTrue(screens.contains(Self.filteredForEach), "the drawn list is unchanged")
        XCTAssertTrue(screens.contains("RedesignPathMapping.optionState(path, availableLine: destination(for: path), selected: selected)"))
        XCTAssertTrue(screens.contains("action: { if option.isAvailable { pickAction(path) } }"))
        XCTAssertFalse(screens.contains("isSelected: path == selected,"), "a coming-soon panel is never current")
        let blocks = RedesignSourceScan.codeOnly(
            try RedesignSourceScan.sourceFile("Tithe/Components/Redesign/SessionLoopContentBlocks.swift"))
        let panel = try XCTUnwrap(blocks.range(of: "struct TithePathPanel").map {
            String(blocks[$0.lowerBound...].prefix(upTo: blocks.range(of: "enum Metrics", range: $0.upperBound..<blocks.endIndex)!.lowerBound))
        })
        XCTAssertTrue(panel.contains(".disabled(!isAvailable)"))
        XCTAssertTrue(panel.contains(".opacity(isAvailable ? 1 : TitheOpacity.disabled)"), "the photograph dims")
    }
```

- [ ] **Run; it fails.**
- [ ] **Implement.** `TithePathPanel`: after `var isSelected: Bool = false` (`:506`):

```swift
    /// Register section T addendum 55. False: the photograph dims, the caller passes P-183 as the
    /// destination line, no border, not a button.
    var isAvailable: Bool = true
```

`TitheCoverPhoto(name: photo, anchor: photoAnchor)` (`:512`) gains `.opacity(isAvailable ? 1 : TitheOpacity.disabled)`; after `.buttonStyle(.plain)` add `.disabled(!isAvailable)`. The label, the trait and `if isSelected {` stay byte-identical (pinned, `SessionLoopPinTests.swift:697-708`, `:1104-1106`).

`CommitPathsScreen`, the panel list (`:91-104`), `ForEach` line unchanged:

```swift
                    ForEach(RedesignPathMapping.offeredPaths(savingsEnabled: launchConfig.savingsEnabled), id: \.self) { path in
                        // Register section T addendum 55: Philanthropy is drawn as "Coming soon", is
                        // never current and never picked.
                        let option = RedesignPathMapping.optionState(path, availableLine: destination(for: path), selected: selected)
                        TithePathPanel(
                            name: path.name,
                            destination: option.line,
                            photo: Metrics.photoAsset(for: path),
                            isSelected: option.isSelected,
                            isAvailable: option.isAvailable,
                            action: { if option.isAvailable { pickAction(path) } }
                        )
                        .frame(maxHeight: .infinity)
                    }
```

- [ ] **Run; it passes;** `testCommitPathsScreenIteratesTheFilteredList`, `testPathPanelTellsVoiceOverWhichPathIsSelected`, `RedesignSessionLoopFlowPinTests.test_stepThreeScreensKeepSmallTypeForLabelsOnly` (no new type token) pass unchanged. Mutants `s2-panel-tappable`, `s2-no-option-state`, `s2-pick-unguarded`: each dies.
- [ ] Dispatch `a11y-architect` on the two files.
- [ ] Commit: `feat(session): S2 draws Philanthropy as Coming soon, never current, never picked (register T addendum 55)`.

### T5: the Settings method switcher (the shipped T9 counterpart)

**Files:** `Tithe/Screens/Screen6_Redirect.swift` (`MethodSwitcherSheet`, `:279-281`, `:320-334`, `:390-392`); tests in `TitheTests/KillSwitchPathFilterTests.swift`.

- [ ] **Write the failing test** and append `"Tithe/Screens/Screen6_Redirect.swift"` to `availabilityReaders`:

```swift
    /// The sheet keeps all three visible (`MethodSwitcherSheet.methods`, R3) and makes Philanthropy
    /// unselectable, unpreselected and labelled P-183. `canSave` is unchanged, so with nothing
    /// preselected Save stays disabled until a live path is tapped, and closing writes nothing.
    ///
    /// *** NAMED MUTANTS `set-cause-selectable` (drop `&& !LaunchAvailability.isComingSoon(m)`),
    /// `set-cause-preselected` (`method = state.selectedMethod` again) and `set-subtitle-kept`
    /// (the Philanthropy card keeps its sublabel): each dies. ***
    func testTheSettingsSwitcherShowsPhilanthropyAsComingSoon() throws {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Screen6_Redirect.swift"))
        XCTAssertTrue(code.contains("(m != .future || LaunchConfigService.shared.savingsEnabled) && !LaunchAvailability.isComingSoon(m)"))
        XCTAssertTrue(code.contains("method = LaunchAvailability.preselection(state.selectedMethod)"))
        XCTAssertFalse(code.contains("method = state.selectedMethod\n"), "a stored .cause is not preselected")
        XCTAssertTrue(code.contains("subtitle: LaunchAvailability.isComingSoon(m)"))
        XCTAssertTrue(code.contains("? CopyBank.Redesign.Onboarding.pathComingSoon"))
        XCTAssertEqual(MethodSwitcherSheet.methods, TitheMethod.allCases, "Philanthropy stays visible, in R3 order")
    }
```

- [ ] **Run; it fails.**
- [ ] **Implement.** `isSelectable` (`:279-281`):

```swift
    private func isSelectable(_ m: TitheMethod) -> Bool {
        // DATED 2026-10-01 (register section T addendum 55): Philanthropy is shown, dimmed, as
        // "Coming soon", and is not selectable. The savings rule is unchanged.
        (m != .future || LaunchConfigService.shared.savingsEnabled) && !LaunchAvailability.isComingSoon(m)
    }
```

the card's subtitle (`:323-326`):

```swift
                                subtitle: LaunchAvailability.isComingSoon(m)
                                    ? CopyBank.Redesign.Onboarding.pathComingSoon   // P-183, PROPOSED
                                    : isSelectable(m)
                                        ? CopyBank.Redesign.Onboarding.redirectSublabel(for: m)
                                        // CMO-flagged inline copy (dual-track policy).
                                        : "Opens when savings activates.",
```

and `.onAppear` (`:390-392`):

```swift
        .onAppear {
            // Register section T addendum 55: a stored `.cause` is not preselected, so Save waits
            // for a live pick and closing the sheet writes nothing.
            method = LaunchAvailability.preselection(state.selectedMethod)
            charity = state.selectedCharity
        }
```

The dim (`.opacity(isSelectable(m) ? 1 : 0.45)`, `:333`), the hint (`:334`), `canSave` (`:285-288`) and the inline cause list (`:337-352`) are unchanged.

- [ ] **Run; it passes;** `testTheShippedChooserStillCarriesTheExpressionBeingMirrored`, `testStoredFutureStandsBecauseTheSwitcherNeverGatesSaving`, `RedirectOrderTests` (`:84`) pass unchanged. Mutants `set-cause-selectable`, `set-cause-preselected`, `set-subtitle-kept`: each dies.
- [ ] Dispatch `a11y-architect` on the sheet.
- [ ] Commit: `feat(settings): the method switcher shows Philanthropy as Coming soon and never preselects it (register T addendum 55)`.

### T6: the suggested-redirect card never proposes Philanthropy

**Files:** `Tithe/Services/RedirectRecommendationEngine.swift` (`Signals` `:94`, `validated` `:170-178`, `currentSignals` `:228`); tests in `TitheTests/KillSwitchPathFilterTests.swift`.

- [ ] **Write the failing tests** and append `"Tithe/Services/RedirectRecommendationEngine.swift"` to `availabilityReaders`. The fixture `signals(preferred:savingsEnabled:)` (`:257-269`) gains a parameter, with a dated note:

```swift
    /// DATED 2026-10-01 (register section T addendum 55): `philanthropyAvailable` defaults to true
    /// HERE (a test fixture, outside the app scan), so every existing test keeps reading "while
    /// Philanthropy is live"; the coming-soon tests pass false.
    private static func signals(preferred: TitheMethod?, savingsEnabled: Bool,
                                philanthropyAvailable: Bool = true) -> RedirectRecommendationEngine.Signals {
        RedirectRecommendationEngine.Signals(
            primaryUseIntent: nil,
            emotionalPattern: nil,
            valuesDelta: nil,
            preferredRedirect: preferred,
            currentMethod: nil,
            configuredMethods: Set(TitheMethod.allCases),
            calendarEventTitle: nil,
            hourOfDay: 9,
            savingsEnabled: savingsEnabled,
            philanthropyAvailable: philanthropyAvailable
        )
    }
```

```swift
    /// Both doors (the fingerprint fallback and the mapped inspiration rule) run through `validated`.
    ///
    /// *** NAMED MUTANT `rec-cause-offered` (drop `candidate.method != .cause || signals.philanthropyAvailable`): dies. ***
    @MainActor
    func testTheSuggestedRedirectCardNeverProposesPhilanthropyWhileItIsComingSoon() {
        XCTAssertNil(RedirectRecommendationEngine.decide(Self.signals(preferred: .cause, savingsEnabled: true,
                                                                      philanthropyAvailable: false)))
        typealias Response = AuditQuestionBank.UniversalQuestion.Response
        var mapped = Self.signals(preferred: nil, savingsEnabled: true, philanthropyAvailable: false)
        mapped.primaryUseIntent = Response.inspiration
        mapped.emotionalPattern = Response.emptier
        XCTAssertNil(RedirectRecommendationEngine.decide(mapped), "the mapped inspiration rule is the other door")
        mapped.philanthropyAvailable = true
        XCTAssertEqual(RedirectRecommendationEngine.decide(mapped)?.method, .cause)
        XCTAssertEqual(RedirectRecommendationEngine.decide(Self.signals(preferred: .wellbeing, savingsEnabled: true,
                                                                        philanthropyAvailable: false))?.method, .wellbeing)
    }

    /// *** NAMED MUTANT `rec-shell-literal` (the shell passes a literal, or omits the argument and a
    /// literal default creeps in): dies. ***
    func testTheEngineShellFeedsTheLaunchConstant() throws {
        let code = RedesignSourceScan.codeOnly(
            try RedesignSourceScan.sourceFile("Tithe/Services/RedirectRecommendationEngine.swift"))
        XCTAssertTrue(code.contains("philanthropyAvailable: LaunchAvailability.philanthropy"))
    }
```

- [ ] **Run; they fail.**
- [ ] **Implement.** `Signals`, after `savingsEnabled` (`:94`):

```swift
        /// Register section T addendum 55: Philanthropy at launch. The shell passes the constant;
        /// the default IS the constant, never a literal.
        var philanthropyAvailable: Bool = LaunchAvailability.philanthropy
```

`validated`'s guard (`:174`) gains a line, with the doc comment extended ("and Philanthropy while it is coming soon, register section T addendum 55"):

```swift
        guard candidate.method != .future || signals.savingsEnabled,
              candidate.method != .cause || signals.philanthropyAvailable,
              signals.configuredMethods.contains(candidate.method),
              candidate.method != signals.currentMethod else { return nil }
```

`currentSignals` (`:228`): `savingsEnabled: LaunchConfigService.shared.savingsEnabled,` then `philanthropyAvailable: LaunchAvailability.philanthropy`.

- [ ] **Run; they pass;** `testFitnessAndCharitySuggestionsAreIndifferentToTheSwitch` passes unchanged through the fixture default. Mutants `rec-cause-offered`, `rec-shell-literal`: each dies.
- [ ] Commit: `feat(recommendation): the suggested-redirect card never proposes Philanthropy while it is Coming soon (register T addendum 55)`.

### T7: S1 "Start reclaiming" sends a member holding `.cause` through S2

**Files:** `Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift` (`mustChoosePathFirst`, `:174-177`); tests in `TitheTests/SessionLoopPinTests.swift`.

- [ ] **Write the failing test** (after `test_a2fix_savingsOffFutureRoutesThroughS2`, `:1376-1390`) and append `"Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift"` to `KillSwitchPathFilterTests.availabilityReaders`:

```swift
    /// Register section T addendum 55. A member who still holds `.cause` goes through S2 before S3,
    /// where Philanthropy is Coming soon and nothing is marked current; a pick writes a live path.
    ///
    /// *** NAMED MUTANT `s1-cause-skips-s2` (`mustChoosePathFirst` ignores Philanthropy): dies here. ***
    @MainActor
    func test_storedCauseRoutesThroughS2WhilePhilanthropyIsComingSoon() throws {
        XCTAssertTrue(RedesignSetupFlow.mustChoosePathFirst(method: .cause, savingsEnabled: true))
        XCTAssertTrue(RedesignSetupFlow.mustChoosePathFirst(method: .cause, savingsEnabled: false))
        XCTAssertFalse(RedesignSetupFlow.mustChoosePathFirst(method: .cause, savingsEnabled: true, philanthropyAvailable: true))
        XCTAssertFalse(RedesignSetupFlow.mustChoosePathFirst(method: .wellbeing, savingsEnabled: true))
        XCTAssertFalse(RedesignSetupFlow.mustChoosePathFirst(method: .future, savingsEnabled: true))
        let flow = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift"))
        XCTAssertTrue(flow.contains("|| LaunchAvailability.isComingSoon(method, philanthropyAvailable: philanthropyAvailable)"))
    }
```

and the dated correction of `test_a2fix_savingsOffFutureRoutesThroughS2`'s line `:1381`:

```swift
        // DATED CORRECTION 2026-10-01 (register section T addendum 55): `.cause` is exempt from the
        // savings rule only while Philanthropy is on; `test_storedCauseRoutesThroughS2WhilePhilanthropyIsComingSoon`
        // holds the coming-soon rule.
        XCTAssertFalse(RedesignSetupFlow.mustChoosePathFirst(method: .cause, savingsEnabled: false, philanthropyAvailable: true))
```

- [ ] **Run; the new test fails; the corrected line fails to compile.**
- [ ] **Implement** (`:174-177`):

```swift
    /// Item 3's rule. A nil method is drawn as Future (`?? .future`), so it counts as Future.
    /// DATED 2026-10-01 (register section T addendum 55): a stored `.cause` while Philanthropy is
    /// coming soon also goes through S2 first, so no hour begins on it.
    static func mustChoosePathFirst(method: TitheMethod?, savingsEnabled: Bool,
                                    philanthropyAvailable: Bool = LaunchAvailability.philanthropy) -> Bool {
        (!savingsEnabled && (method ?? .future) == .future)
            || LaunchAvailability.isComingSoon(method, philanthropyAvailable: philanthropyAvailable)
    }
```

`continueFromTerms()` (`:164-172`) is unchanged; its pinned argument `savingsEnabled: LaunchConfigService.shared.savingsEnabled` stays.

- [ ] **Run; both pass.** Mutants `s1-cause-skips-s2` and the existing `f3-skips-chooser`: each dies.
- [ ] Commit: `feat(setup): Start reclaiming sends a stored Philanthropy through S2 first (register T addendum 55)`.

### T8: the doors without a chooser (scheduled block, watch, calendar)

**Files:** `Tithe/TitheApp.swift` (`:268-274`, `:318-340`), `Tithe/Services/CalendarService.swift` (`:479-486`), `Tithe/Services/WatchSessionBridge.swift` (`:70-72`); tests in `TitheTests/KillSwitchPathFilterTests.swift` and `TitheTests/CalendarServiceTests.swift`.

- [ ] **Write the failing tests.** Append `"Tithe/TitheApp.swift"`, `"Tithe/Services/CalendarService.swift"`, `"Tithe/Services/WatchSessionBridge.swift"` to `availabilityReaders`. In KillSwitchPathFilterTests:

```swift
    /// The three doors into an hour that have no chooser. Each asks the one guard BEFORE the engine.
    ///
    /// *** NAMED MUTANTS `start-guard-schedule`, `start-guard-watch` (drop either guard) and
    /// `watch-begin-lit` (drop the clause from `canStartRemotely`): each dies. ***
    func testHoursStartedOutsideTheAppCarryNoComingSoonPath() throws {
        let app = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/TitheApp.swift"))
        let guardCall = "guard LaunchAvailability.storedMethodMayStartAnHour() else"
        let schedule = try XCTUnwrap(app.range(of: "scheduleSvc.startScheduledSession = {").map { String(app[$0.upperBound...].prefix(1_200)) })
        let sGuard = try XCTUnwrap(schedule.range(of: guardCall)), sStart = try XCTUnwrap(schedule.range(of: "sessionSvc?.startSession("))
        XCTAssertLessThan(sGuard.lowerBound, sStart.lowerBound, "the schedule door asks before the engine")
        let watch = try XCTUnwrap(app.range(of: "WatchSessionBridge.shared.onStartRequest = {").map { String(app[$0.upperBound...].prefix(2_400)) })
        let wGuard = try XCTUnwrap(watch.range(of: guardCall)), wStart = try XCTUnwrap(watch.range(of: "sessionSvc.startSession(durationMinutes: minutes"))
        XCTAssertLessThan(wGuard.lowerBound, wStart.lowerBound, "the watch door asks before the engine")
        let bridge = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Services/WatchSessionBridge.swift"))
        XCTAssertTrue(bridge.contains("BlockedApps.persistedSelection != nil && LaunchAvailability.storedMethodMayStartAnHour()"),
                      "Begin is not lit for a start the phone will refuse (the audit P0-1 lesson)")
    }
```

In CalendarServiceTests: add `AppGroup.Keys.selectedMethod,` to `clearAppGroupSessionKeys()` (after `:135`, cleared on both sides), and after `testPriorityGuard_idleSession_triggersWithCalendarSource` (`:274-292`):

```swift
    /// Register section T addendum 55. A calendar event that begins while the stored path is coming
    /// soon starts nothing, and the staged event stays for the next rescan.
    ///
    /// *** NAMED MUTANT `start-guard-calendar` (drop the guard in `triggerIfAllowed`): dies here. ***
    func testACalendarTriggerOnAComingSoonPathStartsNothing() async throws {
        let sessionStore = MockSessionStore()
        let sessionService = SessionService(store: sessionStore, notificationService: MockNotificationService())
        XCTAssertEqual(sessionService.phase, .idle)
        try stageBlockedApps()
        AppGroup.defaults.set(Data([0x7B, 0x7D]), forKey: AppGroup.Keys.calendarPendingEvent)
        AppGroup.defaults.set(TitheMethod.cause.rawValue, forKey: AppGroup.Keys.selectedMethod)

        let service = makeService(sessionService: sessionService)
        let started = await service.triggerIfAllowed(proxy: makeProxy(startingIn: -1, endingIn: 1800))

        XCTAssertFalse(started)
        XCTAssertEqual(sessionService.phase, .idle, "no hour begins on a coming-soon path")
        XCTAssertNotNil(AppGroup.defaults.data(forKey: AppGroup.Keys.calendarPendingEvent), "the next rescan retries")
    }
```

- [ ] **Run; they fail** (the calendar test starts an hour).
- [ ] **Implement.** `TitheApp.swift:268-274`:

```swift
        scheduleSvc.startScheduledSession = { [weak sessionSvc] minutes, selection in
            MainActor.assumeIsolated {
                // DATED 2026-10-01 (register section T addendum 55): the one gate TitheApp adds here,
                // and it is not the engine's judgement copied: a block adopted on a stored path that
                // is coming soon would run the gift path at an early exit. It starts nothing, and the
                // block is not marked consumed (`ScheduleService.ingest`'s refusal arm), so it is
                // offered again once the member has chosen a live path in the app.
                guard LaunchAvailability.storedMethodMayStartAnHour() else {
                    TitheLog.schedule.notice("Scheduled start refused: the stored path is coming soon")
                    return false
                }
                return sessionSvc?.startSession(durationMinutes: minutes,
                                                activitySelection: selection,
                                                source: .scheduled) ?? false
            }
        }
```

and amend the comment above it (`:255-267`, "`TitheApp` adds no gate of its own") with: `DATED 2026-10-01: one gate, for a stored path that is coming soon (register section T addendum 55); see the closure.`

`TitheApp.swift`, the watch handler, between the `persistedSelection` guard (`:335-338`) and the start (`:339`):

```swift
            // Register section T addendum 55: no hour begins on a stored path that is coming soon.
            // `canStartRemotely` dims Begin for the same reason; this is the backstop for a stale
            // watch context.
            guard LaunchAvailability.storedMethodMayStartAnHour() else {
                TitheLog.session.error("Watch start refused: the stored path is coming soon")
                return
            }
```

`CalendarService.swift`, before `let started = sessionService?.startSession(` (`:481`):

```swift
        // Register section T addendum 55: no hour begins on a stored path that is coming soon. The
        // staged event is left in place, as for any refused start, so the next rescan retries.
        guard LaunchAvailability.storedMethodMayStartAnHour() else {
            TitheLog.calendar.notice("Calendar start refused: the stored path is coming soon")
            return false
        }
```

`WatchSessionBridge.canStartRemotely` (`:70-72`), with one doc line added ("and not when the stored path is coming soon, register section T addendum 55"):

```swift
    static var canStartRemotely: Bool {
        BlockedApps.persistedSelection != nil && LaunchAvailability.storedMethodMayStartAnHour()
    }
```

- [ ] **Run; they pass;** `ScheduleAdoptionTests` (closures injected) and every other `CalendarServiceTests` case pass unchanged. Mutants `start-guard-schedule`, `start-guard-watch`, `watch-begin-lit`, `start-guard-calendar`: each dies.
- [ ] Dispatch `tithe-payments-eng` to read T7 and T8 against this plan (doors into the consequence engine; no gated edit) and report by number.
- [ ] Commit: `feat(start): no hour begins on a stored path that is Coming soon (schedule, watch, calendar; register T addendum 55)`.

### T9: DEBUG capture aids (no behaviour in Release)

**Files:** `Tithe/Debug/SessionSeed.swift` (`applyOnboarding`, after `:177`), `Tithe/Debug/TabSeed.swift`, `Tithe/TitheApp.swift` (the DEBUG `.onAppear` at `:735-746`), `Tithe/Screens/SettingsView.swift` (`titheSection`'s modifiers, after `:1047`); tests in `TitheTests/KillSwitchPathFilterTests.swift`.

- [ ] **Write the failing test:**

```swift
    #if DEBUG
    /// Capture aids for T10. Parsed and scanned only: running `SessionSeed.applyOnboarding` here
    /// would write onboarding, charity and fitness keys into the shared App Group.
    ///
    /// *** NAMED MUTANTS `t9-seed-ignored` (the override line removed) and `t9-flag-unread`
    /// (`opensMethodSwitcher` returns false): each dies. ***
    func testTheCaptureAidsParseTheirArguments() throws {
        XCTAssertTrue(TabSeed.opensMethodSwitcher(arguments: ["-titheSeedMethodSwitcher"]))
        XCTAssertFalse(TabSeed.opensMethodSwitcher(arguments: []))
        XCTAssertEqual(TabSeed.profileTabIndex, 4)
        let seed = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Debug/SessionSeed.swift"))
        let apply = try XCTUnwrap(seed.range(of: "state.selectedMethod = method(for: node)").map { String(seed[$0.upperBound...].prefix(400)) })
        XCTAssertTrue(apply.contains(#"arguments.value(after: "-titheSeedMethod").flatMap(OnboardingSeed.method(named:))"#),
                      "S2 can be captured for a member who still holds .cause")
    }
    #endif
```

- [ ] **Run; it fails.**
- [ ] **Implement.** `SessionSeed.applyOnboarding`, after `state.selectedMethod = method(for: node)`:

```swift
        // Philanthropy coming soon plan (2026-10-01), T9: `-titheSeedMethod <name>` overrides the
        // node's method, so S2 can be captured for a member who still holds `.cause`.
        if let m = arguments.value(after: "-titheSeedMethod").flatMap(OnboardingSeed.method(named:)) {
            state.selectedMethod = m
        }
```

`TabSeed`, after `communityTabIndex`:

```swift
    static let profileTabIndex = 4

    /// Philanthropy coming soon plan (2026-10-01), T9: `-titheSeedMethodSwitcher` opens the Settings
    /// tab and presents the method switcher on appear, so it can be captured without a tap.
    static func opensMethodSwitcher(arguments: [String]) -> Bool {
        arguments.contains("-titheSeedMethodSwitcher")
    }
```

`TitheApp.swift`, inside the DEBUG `.onAppear` (`:736`), after the `-titheSeedTab` block:

```swift
                if TabSeed.opensMethodSwitcher(arguments: ProcessInfo.processInfo.arguments) {
                    selectedTab = TabSeed.profileTabIndex
                }
```

`SettingsView.titheSection`, after the `showMethodSwitcher` sheet (`:1044-1047`):

```swift
        #if DEBUG
        .onAppear {
            if TabSeed.opensMethodSwitcher(arguments: ProcessInfo.processInfo.arguments) { showMethodSwitcher = true }
        }
        #endif
```

- [ ] **Run; it passes.** Mutants `t9-seed-ignored`, `t9-flag-unread`: each dies. `#if REDESIGN_ENABLED` count unchanged.
- [ ] Commit: `chore(debug): capture aids for the method switcher and a stored Philanthropy (DEBUG only)`.

### T10: gate, pictures, ledger

- [ ] **Reviews.** `swift-reviewer` on `b2f99921..HEAD`; `a11y-architect` on T3 to T5 (if not already); `tithe-payments-eng` on T7, T8. Fix only inside this plan's edit surface; anything else goes to "Carried".
- [ ] **Scope checks.** `git diff --stat b2f99921..HEAD -- Tithe/` lists exactly the sixteen files of §1. `git diff b2f99921..HEAD -- Tithe/Services/SessionService.swift Tithe/Services/ConsequenceService.swift Tithe/Services/LaunchConfigService.swift Tithe/Screens/Quiz Tithe/Services/HabitRecommendationEngine.swift Tithe/OnboardingState.swift` shows only the `LaunchAvailability` addition in `OnboardingState.swift`. `git grep -c "#if REDESIGN_ENABLED" -- Tithe | awk -F: '{s+=$2} END {print s}'` is 34. `MoneyPathDigestPinTests` passes with `pinned` UNCHANGED. `KillSwitchPathFilterTests.availabilityReaders` holds exactly the seven files named in T1.
- [ ] **Ship check** under the gate lock: `scripts/ship-check.sh` (iOS suite, backend, Release build). New tests: T1 3, T2 2, T3 2, T4 1, T5 1, T6 2, T7 1, T8 2, T9 1 = 15. `MIN_IOS_TESTS` (`scripts/ship-check.sh:84`, 2951 at base; it may have moved if other branches landed first) is set to the MEASURED count from `xcrun xcresulttool get test-results summary`, never this estimate, and `scripts/ship-check-history.md` gets its entry in the same commit (`## 2026-10-01: floor <old> → <measured> (Philanthropy coming soon; register T addendum 55)`).
- [ ] **Pictures** (iPhone 17, iOS 26.2, UDID `3B1D3859-0777-4F3F-AFF6-BEE14DA67F54`, dark, `content_size large` = 100%, status bar 9:41). Copy `.planning/proposals/2026-09-30-step3/final/capture.sh` (and `sel.hex`) to `.planning/proposals/2026-10-01-philanthropy-soon/capture.sh`; each shot as that script's `shot()`. Every surface is captured twice: BEFORE at a `b2f99921` Debug build, AFTER at the branch head.

| Name | Env | Args | Shows |
|---|---|---|---|
| 10 fork | none | `-titheSeedOnboarding redirect` | Future, Fitness live; Philanthropy Coming soon |
| 10 fork Fitness chosen | none | `-titheSeedOnboarding redirect -titheSeedMethod wellbeing` | a selected live cell beside the Coming soon cell |
| 10 fork holding cause | none | `-titheSeedOnboarding redirect -titheSeedMethod cause` | nothing marked, Continue dead |
| 10 fork savings off | none | `-titheSeedOnboarding redirect -launchConfig.savingsEnabled NO` | Fitness alone live |
| S2 | `TITHE_SESSION_PHASE=setup` | `-titheSeedSession commitPaths` | Future current; Philanthropy panel dimmed, "Coming soon" |
| S2 holding cause | `TITHE_SESSION_PHASE=setup` | `-titheSeedSession commitPaths -titheSeedMethod cause` | nothing current |
| S2 savings off | `TITHE_SESSION_PHASE=setup` | `-titheSeedSession commitPaths -launchConfig.savingsEnabled NO` | Fitness and the Coming soon panel |
| Settings switcher | `TITHE_SESSION_PHASE=idle`, `TITHE_START_METHOD=future` | `-titheSeedMethodSwitcher` | Philanthropy dimmed, "Coming soon" |
| Settings switcher holding cause | `TITHE_SESSION_PHASE=idle`, `TITHE_START_METHOD=cause` | `-titheSeedMethodSwitcher` | nothing preselected, Save disabled |

If a shot does not draw (a boot gate the seed does not pass), record it as not captured with the reason; do not add an engine seed. VoiceOver is checked in source by `a11y-architect`; a VoiceOver walk on a device is hers (not-yet-checked). Build the sheet PDF with `sheets.py`; label every picture BEFORE / AFTER; mark P-183 PROPOSED on the sheet.
- [ ] **Docs.** `.planning/STATUS.md` and `.planning/.continue-here.md`, stamped with the head hash and the ship-check result. The copy register gets P-183 only on her word. A README "For her word" section lists P-183, D-1 to D-8, O-1 to O-8 and the carried items.
- [ ] Nothing lands before her word on the pictures and P-183.

---

## 5. Carried, not settled

- **C-1 (an hour running at the update).** An hour that began on `.cause` before the update keeps its terms; E3 / E4 / E5 Philanthropy and Every.org stay reachable for that one hour. The exit is run by the gated engine (`SessionService.confirmTitheAndExit`, `ConsequenceService.trigger` `.cause` arm `:155-156`). She installs with no hour running (D-7).
- **C-2 (the gift surfaces).** E3 / E4 / E5 Philanthropy, B4 gift (P-165), the cause pickers, `DonationService` and the Every.org cover stay in code, unreached for new hours, reachable for an existing `.cause` record (D-4).
- **C-3 (compiled, never reached).** The shipped onboarding fork `Screen6_Redirect`, `CommitPathsView` and `FitnessExitDecisionView`'s charity option do not read the constant. They are in dead `#else` arms in both configurations today; if `REDESIGN_ENABLED` were ever removed from a configuration, they would offer Philanthropy again.
- **C-4 (the values fingerprint).** `RedirectRecommendationEngine.refreshValuesFingerprint` may still record `.cause` as `preferredRedirect`; harmless, since `validated` now refuses it.
- **C-5 (a stale watch context).** `canStartRemotely` is pushed with the next session transition, so Begin may stay lit until then; the phone-side guard refuses and logs (the same shape as the `.ephemeral` gap, `WatchSessionBridge.swift:65-69`).
- **C-6 (outside the app).** The App Store listing and takeyourtithe.com may describe Philanthropy as available; route to `tithe-website` and her (CLAUDE.md: no website work here).
- **C-7 (the onboarding tree, step 4).** Board 10 draws "Where should your Tithe go?" with three-line cells; the code draws "What do you value?" with two-line cells (`ForkScreen.swift:162-166`, `OnboardingContentBlocks.swift:37-43`). The redraw is the onboarding tree's work; the Coming soon variant lives in `TithePathCell` and `optionState`, so the redraw inherits it.

## 6. Open questions

- **O-1 (hers):** P-183 "Coming soon", and D-1's look (A recommended).
- **O-2 (hers):** D-2 to D-8, each with its recommendation above.
- **O-3 (hers):** manifesto beat 5 "A cause you believe in." (`ManifestoScreen.swift:405`) promises the path at the cold open. Keep it (the path is coming), or change it in the onboarding tree's P-batch (the handoff's beat 5, addendum 30, already replaces it).
- **O-4 (hers, with counsel if she wants):** App Review notes. The Every.org code stays in the binary, unreached; whether the review notes should say Philanthropy is coming soon (Guideline 3.2.1(vi)).
- **O-5 (hers):** the Settings switcher's existing VoiceOver hint "Not yet available" (`Screen6_Redirect.swift:334`) is not in the copy register and will now be read on Philanthropy too. Register it, or drop it (VoiceOver already reads "dimmed").
- **O-6 (payments engineer):** whether a refused scheduled or calendar start needs a member-visible notice (today a refusal is silent unless an obligation gates, `ScheduleService.swift:282-291`). No words are proposed here.
- **O-7 (controller):** merge order with `staged/u2-m4`, which also edits `TitheApp.swift` (the fitness wiring and the access observer); the regions are disjoint, and the later branch rebases its line numbers.
- **O-8 (hers):** with savings dark and Philanthropy coming soon, Fitness is the only live path. STATUS reports savings on in production since 2026-09-22 (asserted-by-others); confirm that holds for submission.

## Self-review

- **The ask, item by item.** Coming soon and not selectable on every surface where the method is chosen: the fork (T3), S2's three mounts (T4), the Settings switcher (T5), the suggestion card (T6). The in-app constant with one source of truth and a pin that the app reads it (T1, its readers list filled by T2, T5 to T8). The gift surfaces stay in code, unreached (§1, C-2). A device holding `.cause`: never crashes (no force unwrap, an unreadable value is tested), never rewritten (§1), never offered (T3 seed, T5 preselection), and no hour begins on it (T7 in the app, T8 outside it).
- **Reconnaissance.** 24 surfaces in §0.1, each with a citation; 9 change (rows 1, 2, 9, 10, 12, 14, 16, 17, 18), the rest are unreached by construction or are history; four compiled-unreached surfaces and the Debug seeds noted.
- **Gated files.** None edited. `QuizViewModel` and `HabitRecommendationEngine` hold no method reference (grep count 0), so recommendations are kept clean in the non-gated `RedirectRecommendationEngine` (T6). `LaunchConfigService` is read, not changed; the savings seam is reused (`offeredPaths`), not edited.
- **Tests and mutants.** Every behaviour has a named mutant: `lp-true`, `lp-second-source`, `lp-unread`, `lp-preselect-cause`, `lp-guard-inverted`, `lp-offered-drops-cause`, `lp-selectable-keeps-cause`, `opt-line-kept`, `opt-marked`, `opt-live`, `fork-cause-continues`, `fork-cell-tappable`, `fork-name-undimmed`, `fork-no-option-state`, `s2-panel-tappable`, `s2-no-option-state`, `s2-pick-unguarded`, `set-cause-selectable`, `set-cause-preselected`, `set-subtitle-kept`, `rec-cause-offered`, `rec-shell-literal`, `s1-cause-skips-s2`, `start-guard-schedule`, `start-guard-watch`, `watch-begin-lit`, `start-guard-calendar`, `t9-seed-ignored`, `t9-flag-unread`. Three existing tests get dated corrections, each named in its task; the existing pins on the drawn lists, the CTA call, the panel label and the savings expression stay byte-identical.
- **Copy.** One new string, P-183, PROPOSED, numbered after the controller's P-182 hold. No em dashes, no exclamation points, no bold, no banned words.
- **Placeholders.** None: every code step carries the code. The T9 test scans and parses only, so no test writes onboarding or charity keys into the shared App Group; T1's stored-method test uses its own `UserDefaults` suite, and T8's calendar test clears `selectedMethod` on both sides.
- **Names are consistent:** `LaunchAvailability.philanthropy`, `isComingSoon`, `preselection`, `storedMethodMayStartAnHour`; `RedesignPathMapping.selectablePaths`, `isComingSoon`, `OptionState`, `optionState`; `CopyBank.Redesign.Onboarding.pathComingSoon`; `TithePathCell.isAvailable`, `TithePathPanel.isAvailable`; `TabSeed.opensMethodSwitcher`, `profileTabIndex`.
