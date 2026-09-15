# Redesign Integration, Part 2, Plan 8: Worthy Habits (22 nodes)

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

This plan opens with the Gap Audit required of every plan from 2026-09-09
(`.planning/plans/_GAP-AUDIT-TEMPLATE.md`), filled in for the Worthy Habits flow end to end: the
member reaches the habits from the Clarity card, takes the values quiz, keeps a proposal, marks
habits day by day, adds from the library or writes their own, and (optionally) puts the habits in
the terms so the shield holds past the scheduled end. Every gap maps to a task, a ruling with a
registered FD, a staged proposal, or "fixture-only, recorded".

Written 2026-09-14 after plan 7 (Other tabs) closed on the lane (`e6a6370`; suite 2254, floor 2254,
ship check green). Recon for this plan: `scratchpad/recon-worthy-habits.md` (2026-09-14, every
claim below that names a line was verified there against the tree at `e6a6370` or re-read for this
plan). The section's design authority is `$DROP/WORTHY_HABITS.md` (31 Aug 2026) as reconciled by
`$DROP/_claude_code/screens/09-worthy-habits.md` (`$DROP` =
`scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app`). Worthy Habits is not a founder hard
stop (C5 names Home and Session loop), so the plan ends in a report with a founder note; nothing
merges past the open Session-loop packet regardless.

**The plan's first sizing fact.** Plan 7 wired tab roots whose screens already took `content:`.
`RedesignHabitsScreen` (`Tithe/Screens/Redesign/HabitsScreens.swift:35`) takes **no data props and
no argument-carrying closures** (`:83-100`: every closure is `() -> Void`; every list is read
straight off `HabitsFixture`, `Tithe/Components/Redesign/HabitsContentBlocks.swift:23-141`). So this
plan's Task 0 is a screen change, not wiring: the screens gain a `content:` value with a fixture
default and closures that carry an argument, and the twenty-two fixture captures must stay
byte-identical through it. **The second fact:** six of the twenty-two nodes (`clarHabitsBound`,
`habViewBound`, `habBind`'s switch, `homeActiveBound`, `habHold`, `habHoldClear`) are dead until the
SchemaV4→V5 container migration flips `isBindingSchemaLive`
(`Tithe/Services/HabitsService.swift:93`, `:100`, `:110`), which FD-17 makes a founder hard stop;
and three (`habHold`, `habHoldClear`, `habLifted`) have no shipped model at all (no hold field, no
timer, no session hook: `grep habitsBound Tithe/Services/SessionService.swift` and
`ShieldEnforcementService.swift` return nothing). Those are specified here as a staged proposal
with the engine design and the ceiling mechanism, never implemented in this plan.

---

# Gap Audit: Worthy Habits

**Role and goal.** Principal UX and Systems Architect inspecting the redesign's Worthy Habits
section (prototype nodes `clarHabits`, `clarHabitsUnset`, `clarHabitsBound`, `habQuizValues`,
`habQuizUnanswered`, `habQuizWeighs`, `habQuizPace`, `habProposal`, `habView`, `habNone`, `habAll`,
`habViewLight`, `habViewBound`, `habAdd`, `habCustom`, `habEmpty`, `habUnreadable`, `habBind`,
`homeActiveBound`, `habHold`, `habHoldClear`, `habLifted`; spec `$DROP/WORTHY_HABITS.md` §3–§8;
`Tithe Habits.dc.html`) against the shipped habits stack, end to end: entry from the Clarity card,
the quiz, the proposal, the daily marks, the library and the custom habit, the opt-in, the bound
session's end, and every exit.

**The structural facts.** (1) The redesign screens are one view with a twelve-case `Screen`
(`HabitsScreens.swift:39-64`) inside `TitheHabitsShell` (a `TitheGroundScreen` with the habits
chrome, `HabitsContentBlocks.swift:486-510`), never `TitheTabSurface`: habits screens are
full-bleed pushed surfaces, and the library is a hand-built overlay over the habits column
(`HabitsScreens.swift:147-152`, `:784-864`), not a `.sheet`. The three `clar*` nodes are
`RedesignClarityScreen(focus: .habits, habitsState:)` (`ClarityScreen.swift:73`, `:82-85`); its card
draws `HabitsFixture.habits` (`:248-258`) and its two links are plain `Text` (`:296-308`), so "All
habits" and "Take the values quiz" are dead controls today. `homeActiveBound` is
`RedesignHomeScreen(habitsBound: true)` (`HomeScreen.swift:57`, cell `:497-500`) and is **already
wired live** (`HomeView.swift:230`, `:262`, `:289`; `RedesignHomeMapping.swift:132`). (2) The shipped
stack: `HabitsService` (`Tithe/Services/HabitsService.swift:30-150`) exposes `activeHabits()`
`:41`, `unmarkedTodayCount()` `:54`, `isCompletedToday(_:)` `:58`, `isBound()` `:99` and
`setBound(_:)` `:109` (the last two inert behind `isBindingSchemaLive = false` `:93`), publishes
nothing (no `@Published`, no `objectWillChange`), and has no add/mark/unmark/remove API: the shipped
views write SwiftData directly (`DashboardHabitCard.swift:84-100` inserts a `HabitCompletion`;
`AddHabitSheet.swift:120-132` inserts `WorthyHabit(from:)`, `:224-239` inserts a custom
`WorthyHabit`). The models are `SchemaV3.WorthyHabit` (`Tithe/Models/SchemaV3.swift:19-74`; `id`,
`name`, `categoryRawValue`, `curatedID`, `isCustom`, `isActive`, `createdAt`, `completions`;
`daysActive` `:81`, `isCompletedToday` `:93`), `SchemaV3.HabitCompletion` (`:104-114`) and
`SchemaV3.HabitQuizResponse` (`:122-157`); `habitsBound` is one `Bool` on `SchemaV5.UserProfile`
(`SchemaV5.swift:115`), and the app container still opens at V4
(`ModelContainerLoader.swift:115`, `:178`, `:202`). The values quiz is shipped in full
(`Tithe/Screens/Quiz/ValuesQuizContainerView.swift`, `QuizViewModel.swift`: `selectedCategories`
`:10`, `selectedStressSources` `:13`, `pacePreference` `:16`, `recommendedHabits` `:19`,
`generateRecommendations()` `:38-45`, `saveResults(context:)` `:49-93`), reachable only from
Settings (`SettingsView.swift:969-978`). `CuratedHabit.library` (`HabitCategory.swift:65-101`,
22 rows) is byte-identical in names and order to `HabitsFixture.library`; `HabitCategory.allCases`,
`StressSource.allCases` and `PacePreference.allCases` are in the fixture's order, and
`PacePreference.subtitle`/`habitCount` equal the fixture's pace rows. The recommendation engine is
`HabitRecommendationEngine.recommend(categories:stressSources:pace:)`
(`HabitRecommendationEngine.swift:16-20`). (3) The session end: `SessionService.tick(scheduledEnd:)`
(`Tithe/Services/SessionService.swift:1509-1515`) calls `completeNaturally()` (`:1532`) when the
remaining seconds reach zero, which clears the shields first (`:1534`) and sets `.completed`
(`:1571`); `autoComplete(scheduledEnd:)` (`:1630`) is the foreground-catch-up twin (`:1642`,
`:1699`). The DeviceActivity extension clears the store on its own at the interval's end when it
owns the shields (`DeviceActivityMonitorExtension.swift`, `intervalDidEnd`), and the interval is
the session's own length (`ShieldEnforcementService.makeSchedule(durationMinutes:)` `:123-136`).
(4) Architecture pins: `WorthyHabitsPinTests.swift:1203-1214` forbids `HabitsService`,
`@EnvironmentObject` and `@StateObject` inside `HabitsScreens.swift`, `HabitsContentBlocks.swift`,
`ClarityScreen.swift` and `HomeScreen.swift`; `HabitsIsolationTests.swift:170-175` allowlists the
service's non-private accessors that touch a habit's name (`activeHabits` only). Every live read
and write therefore lives in `Tithe/Screens/Redesign/Integration/`.

## 1 · Gap Audit Checklist

Severity: **blocks** (a member under the flag cannot complete the step) · **degrades** · **polish**.
Owner: **T0–T3** (this plan's tasks), **P** (staged proposal), **F** (founder decision, registered),
**X** (fixture-only, recorded).

| # | flow step | what exists (cite) | gap | severity | owner |
|---|---|---|---|---|---|
| G1 | Reaching the habits from Clarity | the card's links are `Text` in an `HStack` (`ClarityScreen.swift:296-308`); the shipped card pushes `HabitsView` (`DashboardHabitCard.swift:185`) | "All habits" and "Take the values quiz" do nothing under the flag | blocks | T0 (action closures on the card), T1 (the push) |
| G2 | The card's rows | `HabitsFixture.habits` / `markedHabits` drawn directly (`ClarityScreen.swift:248`, `:251`, `:258`); header count and state already live (`RedesignClarityTab.swift:139-144`, `:170-173`) | the rows are the fixture's five; a tap does nothing; the design says a tap toggles today's mark (`WORTHY_HABITS.md:157`) | blocks | T0 (rows from content), T1 (the toggle write) |
| G3 | `clarHabitsUnset` | `habitsState(activeCount: 0,…) → .unset` (`RedesignClarityMapping.swift:157-160`) | live; only the link is dead (G1) | — | T1 |
| G4 | Quiz 1, `habQuizValues` / `habQuizUnanswered` | chips are `HabitsChip` with an `action` never passed (`HabitsScreens.swift:209`; `HabitsContentBlocks.swift:568`); shipped `QuizViewModel.selectedCategories` `:10`; gate `canProceedFromWhatMatters` is 2–4 (`QuizViewModel.swift:24-26`) while the node's copy is "Choose any" (`HabitsScreens.swift:990`) and its gate is ≥1 (`isGated` `:174-180`, footnote `:1001`) | no selection callback; the shipped gate contradicts the final copy | blocks | T0 (callback), T1 (view model), **FD-54** (the gate; ruling H3 follows the copy) |
| G5 | Quiz 2, `habQuizWeighs` | same chip gap; `StressSource.displayLabel` carries trailing periods ("Work.", `HabitCategory.swift:122-132`) while the node's labels have none (`HabitsFixture.weighs`) | labels differ between shipped and node | degrades | T0/T1 (the node's labels, enum values by index; ruling H3) |
| G6 | Quiz 3, `habQuizPace` | `paceRow` draws no button (`HabitsScreens.swift:248-275`); `PacePreference` subtitle/count identical to the fixture (`HabitCategory.swift:152-166`) | no selection callback | blocks | T0/T1 |
| G7 | `habProposal` | rows from `HabitsFixture.proposals` (`:288`); `Swap` is `Button(action: {})` (`:316`); headline literal "Five habits, proposed." (`:1005`) while the design says the count follows the pace (`WORTHY_HABITS.md:183`); the engine has no "next alternate" API | rows not live; Swap dead; four/six variants of the headline unstated | blocks | T0 (rows, swap callback), T1 (engine + `saveResults`), ruling H4 (swap from the library), **P-14** (the two headline variants) |
| G8 | `habView` / `habNone` / `habAll` | rows from the fixture (`:360-363`); `HabitsHabitRow.action` never passed (`:361`, `HabitsContentBlocks.swift:630`); the count row interpolates the fixture (`:406`); the shipped model marks one-way (`DashboardHabitCard.swift:104`, `HabitsView.swift:245`) and the design says a tap toggles (`WORTHY_HABITS.md:157`) | rows not live; tenure ("12 days") needs `daysActive`, which the service does not expose; unmark does not exist in shipped code | blocks | T0 (rows), T1 (fetch the models; toggle write; ruling H5), **P-15** (the singular "1 day" and the absent tenure at zero) |
| G9 | `habViewLight` | `mode: .paper` is a router-only prop (`DebugScreenRouter.swift:732-735`); nothing in the app selects the paper ground | no live rule | polish | **X**, **FD-55** (what selects the paper ground) |
| G10 | `habAdd` (the library) | rows from `HabitsFixture.library` with no tap target (`:834`, `:872-911`); `CuratedHabit.library` byte-identical; the shipped row inserts `WorthyHabit(from:)` (`AddHabitSheet.swift:120-132`); "Added" = an active habit with that `curatedID` | no add/remove callback; "Tapping toggles membership immediately" (`WORTHY_HABITS.md:207`) means Added → deactivate | blocks | T0 (callback), T1 (the writes; ruling H7) |
| G11 | `habCustom` | a static placeholder `Text` (`:929`), a static "60 left" (`:948`, `Copy.customRemaining` `:1039`), the first category hard-selected (`:963`), the CTA gated forever (`:970`, `isGated(.custom)` `:177`); the shipped form has no 60-char cap (`AddHabitSheet.swift:167-245`) | no field binding, no live counter, no category callback, no add write | blocks | T0 (binding + callbacks), T1 (the cap, the write; ruling H8) |
| G12 | Custom text privacy | "shown only to its author" is a hard constraint (`WORTHY_HABITS.md:221`); `HabitsIsolationTests.swift:160-175` allowlists service accessors touching names | the flow must never log or export the name | blocks if broken | T1 (pin: the flow's `TitheLog` calls never interpolate a habit name) |
| G13 | `habEmpty` | `HabitsView.swift:23-24`, `:56` (shipped empty); the node's two CTAs route to the quiz and the library | live-derivable (`activeHabits().isEmpty`); CTAs need targets | blocks | T1 (resolver + routes) |
| G14 | `habUnreadable` | no shipped source: `@Query` cannot report a read failure; `storeOutcome == .ephemeral` takes over at Gate 0 (`TitheApp.swift:479-488`) | the state has no fact | degrades | T1 (the container fetches with `do/catch`, plan 7's `RedesignClarityTab.reload()` shape `:112-121`: a thrown fetch is unreadable, never empty) |
| G15 | `habBind` (the opt-in) | the screen draws the switch OFF and the CTA "Leave it off" as literals (`:1074-1076`), no toggle closure; `setBound(_:)` is a no-op (`HabitsService.swift:110`) | a live switch would never stick | degrades | reachable and drawn as the node (T1); the switch and its persistence are **FD-17**'s (the V5 migration) and go in the proposal (P) |
| G16 | `habViewBound`, `clarHabitsBound`, `homeActiveBound` | `isBound()` is hard-false (`:93`, `:100`); the card, Home and the habits view already take `bound`/`habitsState` | unreachable until FD-17 | degrades | wired to `isBound()` (T1: `bound: habitsService.isBound()`), dead by design until the migration; **F** (FD-17) |
| G17 | The bound session's end: `habHold` / `habHoldClear` | no hold state, timer or session hook exists (`HabitsService.swift:50-53` describes it in a comment); `tick` → `completeNaturally()` clears shields at zero (`SessionService.swift:1509-1515`, `:1534`); the extension clears the store at the interval end regardless (`DeviceActivityMonitorExtension.swift` `intervalDidEnd`); FD-5 rules the ceiling at 10 minutes; `reference/habHold.png` carries the FD-5 line (*corrected 2026-09-14 by the copy audit, CONF-20: the reference was regenerated after the Sep 7 markup edit; `phase9b-report.md:37` is history and this row's first draft repeated it*) | a session-engine change plus an extension-schedule change; not this plan's to make | blocks the bound flow | **P** (`.planning/proposals/2026-09-14-habits-shield-hold.md`, §2.3 below), **FD-56** (convert); Task 0 re-runs the `habHold` diff and amends the stale code comment at `HabitsScreens.swift:1115-1120` (CONF-21) |
| G18 | `habLifted` | the completion cover is `SessionCompleteScreen` (`RedesignTerminalFlow.swift:22-25`); the node's figure is the session's reclaimed time (`Copy.liftedFigure` `:1129`) | the phase that would mount it does not exist (G17) | blocks the bound flow | **P** |
| G19 | "End now instead" from the hold | `endNowAction` exists on the screen (`:100`, `:670`); the ordinary early-exit chain is `requestEarlyExit` → `exitConfirm` (plan 5, L2) | nothing mounts the hold (G17) | — | **P** |
| G20 | Refresh after a write | `HabitsService` publishes nothing (`HabitsService.swift:30-150`); the Clarity tab reloads on appear/retry/cover-dismiss only (`RedesignClarityTab.swift:104-106`) | a mark made in the flow must show on the card when the push pops | degrades | T1 (the flow re-reads after every write; the tab reloads on the push's `onDisappear`, the retake-cover precedent `:58-64`) |
| G21 | The Settings "Worthy habits" row | a fixture literal (`ProfileScreen.swift:406`); the shipped entry is `SettingsView.swift:960-991` | plan 9's (Settings) | — | carried to plan 9 |
| G22 | Post-session handoff (one unmarked habit as a quiet suggestion) | "designed intent, not yet drawn" (`WORTHY_HABITS.md:310`) | no node | — | recorded, not built |
| G23 | Reference debt | `clarHabits` 3.84%, `clarHabitsUnset` 4.43%, `clarHabitsBound` 4.01%, `habBind` 3.20%, `habHold` (*the 3.68% was measured against a since-regenerated reference; Task 0 re-runs it; corrected 2026-09-14 per CONF-20*), `homeActiveBound` 6.98% (placeholder photography) over FD-11's gate (`phase9a-report.md:43-55`, `phase9b-report.md:27-39`) | wiring rows into `clarHabits` will move its number | polish | T2 records before/after; the residuals stay attributed |

## 2 · Interaction models

### 2.1 The flow (rulings H1 to H9)

```mermaid
sequenceDiagram
    participant M as Member
    participant C as RedesignClarityTab (Integration)
    participant F as RedesignHabitsFlow (Integration, pushed)
    participant Q as QuizViewModel (shipped)
    participant E as HabitRecommendationEngine (shipped)
    participant D as ModelContext (SwiftData, V4 container)
    M->>C: tap "Take the values quiz" (clarHabitsUnset) / "All habits" (clarHabits)
    C->>F: navigationDestination(item:) entry .quiz / .habits, .titheRedesignPush()
    F->>D: fetch WorthyHabit (isActive) with do/catch → rows | unreadable
    Note over F: step = .quizValues → chips toggle Q.selectedCategories; gate = selected.isEmpty (H3, FD-54)
    M->>F: Continue ×2, pick a pace
    F->>Q: generateRecommendations()
    Q->>E: recommend(categories:stressSources:pace:)
    E-->>Q: [CuratedHabit] (pace.habitCount rows)
    Note over F: step = .proposal; Swap → RedesignHabitsMapping.swapped (library alternates, H4)
    M->>F: Keep these
    F->>Q: saveResults(context:)  (deactivate / reactivate / insert / HabitQuizResponse)
    F->>F: reload() → step = .habits
    M->>F: tap a row
    F->>D: insert HabitCompletion | delete today's completion (H5), save, reload()
    M->>F: Add a habit → library overlay; Add / Added toggles (H7); Write your own → custom (H8)
    M->>F: back at the root step
    F-->>C: pop; onDisappear → C.reload() (G20)
```

The flow is **one pushed container whose step is state** (ruling H2): the prototype's screens are
one component switched by a `screen` prop, and a nested `NavigationStack` inside the shell's stack
is not allowed. Back walks the steps the design names (`WORTHY_HABITS.md:285`): custom → library,
bind → habits, the quiz in reverse and out to the habits view (or out of the push when the quiz was
the entry from the unset card). Screen changes fade (Animation Rules).

### 2.2 The flow's state machine (pure resolver + step)

```mermaid
stateDiagram-v2
    [*] --> Loading: push
    Loading --> Unreadable: fetch throws (H9)
    Loading --> Empty: fetch ok, no active habit
    Loading --> Habits: fetch ok, ≥1 active
    Unreadable --> Loading: Try again
    Empty --> QuizValues: Take the values quiz
    Empty --> Library: Choose from the library instead
    Habits --> QuizValues: Retake the values quiz
    Habits --> Library: Add a habit
    Habits --> Bind: Put them in the terms (drawn; switch inert until FD-17)
    Bind --> Habits: Leave it off / back
    QuizValues --> QuizWeighs: Continue (≥1 selected)
    QuizWeighs --> QuizPace: Continue
    QuizPace --> Proposal: Continue → generateRecommendations()
    Proposal --> Proposal: Swap (row i)
    Proposal --> Loading: Keep these → saveResults → reload
    Library --> Custom: Write your own
    Library --> Loading: Done → reload
    Custom --> Library: back
    Custom --> Loading: Add to your habits → insert → reload
    Habits --> Habits: row tap → toggle mark → reload
```

`RedesignHabitsResolver.resolve(isUnreadable:activeCount:)` returns the entry state (`unreadable >
empty > habits`), the same precedence shape as plan 7's resolvers.

### 2.3 What is asynchronous, and the staged hold (rulings H10, H11)

Nothing in the wired flow awaits a network: every write is a SwiftData save on the main actor with
the shipped views' own rollback-on-failure shape (`DashboardHabitCard.swift:91-100`). The one
genuinely asynchronous, multi-step gap is the bound session's end, which is **not built here**:

```mermaid
sequenceDiagram
    participant S as SessionService
    participant X as DeviceActivity extension
    participant H as HabitsService
    participant T as RedesignTerminalFlow
    Note over S: proposal only — session-engine change, founder-gated (FD-17, FD-56)
    S->>S: tick: remaining == 0
    S->>H: isBound() && unmarkedTodayCount() > 0 ?
    alt not bound, or all marked
        S->>S: completeNaturally() (as shipped: clearShields, .completed)
    else bound with habits outstanding
        S->>S: phase = .bindingHold(until: scheduledEnd + 10 min)  (FD-5)
        Note over X: the shipped interval ends at scheduledEnd and clears the store; the proposal registers the bound session's schedule as duration + 10 min so the extension's end is the ceiling
        T->>T: mounts habHold (outstanding from H.unmarkedTodayCount())
        loop each mark
            T->>H: mark → S re-reads; when 0 → habHoldClear (CTA live)
        end
        alt Lift the shield
            S->>S: completeNaturally() → .completed; T mounts habLifted (figure = lastSessionDurationSeconds)
        else ceiling reached
            S->>S: completeNaturally() ("lifts on its own, no obligation at ceiling", FD-5)
        else End now instead
            S->>S: requestEarlyExit() → the ordinary chain (plan 5, L2)
        end
    end
```

```mermaid
stateDiagram-v2
    state "SessionService (proposal)" as P {
        active --> completed: remaining 0, not bound or none outstanding
        active --> bindingHold: remaining 0, bound, outstanding > 0
        bindingHold --> completed: outstanding reaches 0 and Lift, or ceiling (10 min)
        bindingHold --> earlyExitPending: End now instead
    }
```

The proposal file (Task 3) carries the exact hunks: the phase case, the `tick` branch, the schedule
length at session start when bound, `RedesignTerminalFlow`'s two arms, and the pins. It is
converted only with the founder's word and the V5 migration; until then the three hold nodes render
from the fixture route.

## 3 · Component and state specification

No node is missing; the states this plan makes live are the nodes as drawn. The values that are
new on a live surface, with their tokens (all from `HabitsScreens.swift` / `HabitsContentBlocks.swift`
already):

| surface | state | what changes | token / rule |
|---|---|---|---|
| proposal headline | pace gentle / moderate / ambitious | "Four habits, proposed." / "Five habits, proposed." / "Six habits, proposed." | `HabitsHeadline`, 34/700, −0.032em; **P-14** (the design's own rule, `WORTHY_HABITS.md:183`) |
| habit row tenure | 0 / 1 / n marked days | absent / "1 day" / "n days" | 13pt `inkQuiet` tabular; **P-15** (singular; zero is an absent column, Do-NOT #8) |
| custom field | typing | live text at 22/500 −0.018em; counter "N left" (60 − count); CTA gated while trimmed-empty; input capped at 60 | `HabitsMetrics.mediumField22`, `theme.rail` underline; `Copy.customCharacterLimit` |
| library pill | Add ↔ Added | tap toggles membership (insert / deactivate) with the 200ms colour transition | `theme.cellBgAlt` / `theme.rail` |
| Clarity card rows | marked / unmarked | tap toggles today's mark in place, no animation beyond colour | `HabitsMarkCircle`, `TitheDark.ink62` on marked |
| flow entry | loading (one frame) | the shell ground with no claim, plan 7's Minor-5 shape | `TitheHabitsShell` with `EmptyView` |

Interaction rules: pushes fade (`.titheRedesignPush()`); the library overlay enters with the
node's own 320ms rise; the quiz rail animates width over 300ms (already built); no haptic on a
mark beyond `TitheHaptics.tap()` (the shipped card's); no celebration at "5 of 5"; the back control
at the root step pops the push.

---

> **Amendment 2026-09-15 (founder-approved, quoted in the register at FD-57 to FD-66).** The
> loved-products research (`.planning/research/2026-09-15-loved-products/gap-analysis.md`) adds to
> this plan before execution: FD-57 the cue on a habit (Task 0 sub-line, Task 1 store in
> `habitDescription`, copy P-16); FD-61 day one ends with a mark (Task 0, the first row's circle in
> the accent outline); FD-62 tenure as the habits hero with the count subordinate (Task 0, P-18);
> FD-63 a rest day (Task 0/1 if drawn in time, else the next plan); FD-64 reword a proposed habit
> (Task 0/1 or the next plan); PC-9 a haptic on every mark (Task 1). FD-54 is ruled (c): the
> proposal tops up from the unchosen values in a pure step after the engine (Task 0 mapping,
> `RedesignHabitsMapping.toppedUp(proposals:categories:stress:pace:library:)`, engine untouched).
> Task briefs are regenerated from this note before dispatch; the Gap Audit above is unchanged.
>
> **Amendment 2026-09-15, second (ecosystem pass 1, S8 and S10, all verified;
> `research/2026-09-15-loved-products/ecosystem-pass-1/REPORT.md` §4).** (i) FD-54 (c): the chosen
> categories are sorted deterministically in the mapping before the engine, so the same answers
> return the same proposal every launch; pinned. (ii) FD-57: the cue is a property of the habit
> (proposal, library add, `habCustom`, the habits row); stored in `habitDescription` under a pin
> that every `CuratedHabit.library` entry carries `description: nil` and that reactivation never
> rewrites the field (the field is written by `WorthyHabit(from:)`, `SchemaV3.swift:69`; the
> first amendment called it unused, which was wrong). (iii) FD-62: the tenure hero is days
> practised across the practice (distinct completion days over active habits, a read-only tally;
> an unmark of today never decrements a past day) and is ABSENT, never "0", until at least 1;
> FD-61's day one therefore lands on the count line. (iv) FD-63: the rest day lands in this plan.
> (v) `HabitsHabitRow` and the Clarity card row carry an accessibility label, value and the
> selected trait, and the mark circle animates its 200ms colour transition. (vi) Task 1 replaces
> `HabitsService`'s two `try?` fetches with do/catch and surfaces `isReadable` so unreadable is
> never empty (S10 F3), before PC-6 depends on it.

# Worthy Habits Implementation Plan

**Goal:** Wire the redesign's Worthy Habits screens to the shipped habits stack behind
`REDESIGN_ENABLED` as a flow pushed off the Clarity card: the quiz on the shipped view model and
engine, the proposal with library swaps, the habits view with toggling marks and tenure, the
library and the custom habit with the 60-character cap, the empty and unreadable states, and the
opt-in drawn; the bound family wired to `isBound()` and the shield hold staged as a proposal.

**Architecture:** Plan 7's shape. Pure content structs and mappings in
`Tithe/Screens/Redesign/Integration/RedesignHabitsMapping.swift`; the screens take `content:` with
a fixture default and argument-carrying closures with no-op defaults so every fixture capture is
byte-identical; one container `RedesignHabitsFlow` owns the step, the shipped `QuizViewModel`, the
SwiftData reads and writes (`RedesignHabitsWrites`, testable in memory), and the resolver; the
Clarity tab pushes it and reloads when it pops. DEBUG seeds write real rows. No new flag site.

**Tech Stack:** SwiftUI, SwiftData (`SchemaV3.WorthyHabit`, `HabitCompletion`,
`HabitQuizResponse` through the V4 container), XCTest source pins and in-memory container tests.

**Spec:** `$DROP/WORTHY_HABITS.md`, `$DROP/_claude_code/screens/09-worthy-habits.md`,
`.planning/redesign/2026-09-07-integration-design.md` (C5), and the Gap Audit above.

## Global Constraints

1. **Money-path hard gate.** No file in `Tithe/Services/{Settlement,Consequence}Service.swift`,
   `ConsequenceStore.swift`, `ObligationPolicy.swift`, `ObligationSurface.swift`,
   `DonationService.swift`, `LinkedAccountStore.swift`, `Tithe/Views/FitnessExitDecisionView.swift`,
   `Tithe/Models/ConsequenceRecord.swift` changes; `MoneyPathDigestPinTests` proves it.
2. **Session engine and schema untouched.** `SessionService.swift`, `ShieldEnforcementService.swift`,
   the DeviceActivity extension, `ModelContainerLoader.swift`, `SchemaV*.swift`,
   `TitheMigrationPlan.swift` and `HabitsService.swift` are not edited; the hold is a proposal.
3. **No Release behaviour change.** No new `#if REDESIGN_ENABLED` site (counts stay HomeView 18,
   TitheApp 8); seeds `#if DEBUG`; every fixture capture byte-identical (`cmp`) before and after
   every task.
4. **Copy is FINAL.** P-14 (the proposal headline's four/six variants) and P-15 (the singular
   tenure) are PROPOSED and drawn from the design's own rules; no other member-facing string is
   added. Weighs chips use the node's labels, never `StressSource.displayLabel`'s.
5. **Router-only screen files.** `HabitsScreens.swift`, `HabitsContentBlocks.swift`,
   `ClarityScreen.swift`, `HomeScreen.swift` gain no `HabitsService`, `@EnvironmentObject`,
   `@StateObject` (`WorthyHabitsPinTests.swift:1203-1214`); `HabitsIsolationTests`' allowlist is
   not widened (no new `HabitsService` accessor; the flow reads the models itself).
6. **Custom text never leaves the device.** No log line, analytics call or Firestore write in this
   plan interpolates a habit name (pinned in Task 1).
7. **Captures.** Fixture vs seeded for every wireable node under FD-33's gate; `-live` where a
   shipped seam reaches the state (`habEmpty` on a fresh install); numbers recorded, FD-11
   attribution for anything over 1.0%.
8. **Tests.** Every task that changes a Redesign screen file runs `WorthyHabitsPinTests`,
   `HabitsIsolationTests`, `HabitsServiceTests`, `OtherTabsPinTests`, `HomeCopyPinTests`,
   `ObligationScreensPinTests` and `AccessibilitySizeFallbackPinTests` with its focused classes.
   Named mutants per pin; floor from 2254; ship check with defaults after the erases.
9. **Restricted git.** No push, reset, checkout of paths, stash or clean. Commits end with
   `Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>`.

## Rulings (controller; the founder can reverse)

- **H1 — Screens stay router-only; data arrives as `content`.** `RedesignHabitsScreen` gains
  `content: RedesignHabitsContent?` (nil → `RedesignHabitsContent.fixture(for: screen)`, which bakes
  `doneSet(marked)` and the quiz `selection` in, so the router's calls and the `doneSet`/`isGated`
  pins are unchanged) and closures that carry an argument. `RedesignClarityScreen` gains
  `habitRows` on its content plus three actions.
- **H2 — One pushed container; the step is state.** `RedesignHabitsFlow(entry:)` is pushed from the
  Clarity tab with `navigationDestination(item:)` and `.titheRedesignPush()`; its `Step` swaps the
  screen in place; back at the root step pops.
- **H3 — The quiz runs on the shipped `QuizViewModel` with the node's gate.** Values: ≥1 selected
  (`RedesignHabitsMapping.valuesGated(selected:)`), not `canProceedFromWhatMatters` (2–4); the
  conflict is **FD-54**. Categories, weighs and paces map by index onto `HabitCategory.allCases`,
  `StressSource.allCases`, `PacePreference.allCases` (verified same order as the fixture); the chip
  labels are the node's.
- **H4 — Swap cycles the row through the library.** `swapped(proposals:at:library:)` replaces row
  `i` with the next `CuratedHabit` of the same category, in library order, not already proposed
  (wrapping); no candidate → unchanged. The engine is not touched. "Keep these" writes
  `viewModel.recommendedHabits` through `saveResults(context:)`.
- **H5 — A row tap toggles today's mark** (`WORTHY_HABITS.md:157`): unmarked → insert a
  `HabitCompletion` (the shipped write); marked → delete today's completions for that habit. A
  failed save rolls back and shows nothing (no red, no notice). The shipped card's one-way marking
  is recorded as the divergence.
- **H6 — Tenure is `daysActive` read from the model** by the flow's own fetch; 0 → the column is
  absent; 1 → "1 day" (P-15); n → "n days".
- **H7 — The library toggles membership.** Add → insert `WorthyHabit(from:)`; Added → set
  `isActive = false` (history preserved, `saveResults`' own convention `QuizViewModel.swift:58-60`).
  A deactivated curated habit re-added later is reactivated, not duplicated.
- **H8 — The custom habit.** A real `TextField` bound through `customTextChanged`; input capped at
  `Copy.customCharacterLimit` (60) by the mapping; counter "N left"; category chips single-select;
  CTA gated while the trimmed text is empty; the write is `WorthyHabit(name:categoryRawValue:isCustom: true)`
  (`AddHabitSheet.swift:227-232`'s shape); after the add the flow shows the habits view.
- **H9 — Resolution.** `unreadable` when the flow's fetch throws; `empty` when no active habit;
  else `habits`. Never collapsed.
- **H10 — The bound family is wired to `isBound()` and dead by design.** `bound:
  habitsService.isBound()` on the habits view; the card and Home already read it. `habBind` is
  reachable from the invitation row and drawn as the node (switch off, "Leave it off" pops); its
  switch and `setBound` are FD-17's and are written into the proposal.
- **H11 — The shield hold is a staged proposal** (`.planning/proposals/2026-09-14-habits-shield-hold.md`,
  **FD-56**): a `.bindingHold(until:)` phase, the `tick` branch, the bound session's schedule
  registered at duration + 10 minutes so the extension's own end is FD-5's ceiling,
  `RedesignTerminalFlow` arms for `habHold`/`habHoldClear`/`habLifted`, "End now instead" →
  `requestEarlyExit()`. Fixture-only until converted. the `habHold` reference carries the FD-5 line (corrected 2026-09-14, CONF-20) and its
  residual is re-measured in Task 0.
- **H12 — `habViewLight` is fixture-only** (FD-55: what selects the paper ground).
- **H13 — Seeds feed inputs, never strings.** `-titheSeedHabits <node>` writes real `WorthyHabit`,
  `HabitCompletion` and `HabitQuizResponse` rows through the model context, selects the Clarity
  tab and opens the flow at the node's step; `habUnreadable` forces the resolver input;
  `habViewLight`, the bound family and the hold trio are fixture-only.
- **H14 — Refresh.** The flow calls `reload()` after every write; the Clarity tab reloads on the
  push's `onDisappear`; the service's silence is recorded, not patched.
- **H15 — Entry is the Clarity card only.** The Settings row is plan 9's; the shipped
  `SettingsView` entry stays as shipped.

## File structure

| file | change |
|---|---|
| `Tithe/Screens/Redesign/Integration/RedesignHabitsMapping.swift` | NEW: `RedesignHabitsContent`, `RedesignHabitRowContent`, `RedesignPaceContent`, `RedesignProposalContent`, `RedesignLibraryGroupContent`, `RedesignHabitsResolver`, `RedesignHabitsMapping` (pure) |
| `Tithe/Screens/Redesign/Integration/RedesignHabitsWrites.swift` | NEW: the SwiftData writes over a `ModelContext` (mark toggle, add curated, deactivate, add custom), testable in memory |
| `Tithe/Screens/Redesign/Integration/RedesignHabitsFlow.swift` | NEW: the pushed container (step, `QuizViewModel`, fetch, resolver, seeds) |
| `Tithe/Screens/Redesign/HabitsScreens.swift` | `content:` + argument closures; rows, chips, pace rows, proposals, library, custom field from content |
| `Tithe/Screens/Redesign/ClarityScreen.swift` | card rows from `content.habitRows`; `markHabitAction`, `allHabitsAction`, `takeQuizAction`; the links become Buttons |
| `Tithe/Screens/Redesign/Integration/RedesignClarityMapping.swift` | `habitRows` on `RedesignClarityContent` (fixture default) + `habitRows(records:isCompletedToday:)` |
| `Tithe/Screens/Redesign/Integration/RedesignClarityTab.swift` | rows live, the mark write, the push, reload on pop |
| `Tithe/Debug/HabitsSeed.swift` | NEW, `#if DEBUG` |
| `TitheTests/RedesignHabitsMappingTests.swift`, `RedesignHabitsWritesTests.swift`, `RedesignHabitsFlowPinTests.swift` | NEW |
| `scratchpad/lane-tools/capture-habits.sh` | NEW (gitignored) |
| `.planning/proposals/2026-09-14-habits-shield-hold.md`, `.planning/redesign/part2-plan8-report.md`, registers, `scripts/ship-check.sh` | Task 3 |

pbxproj registration: `python3 scratchpad/lane-tools/pbxadd.py Tithe.xcodeproj/project.pbxproj <anchor> <path>`
with anchors `RedesignClarityTab.swift` (Integration files), `TabSeed.swift` (`Tithe/Debug/HabitsSeed.swift`),
`RedesignTabsFlowPinTests.swift` (test files); the anchor needs exactly four pbxproj lines, which these have.

### Task 0: Content, mappings, resolver, the screens' parameters, byte-identity

**Files:** Create `Integration/RedesignHabitsMapping.swift`, `TitheTests/RedesignHabitsMappingTests.swift`.
Modify `HabitsScreens.swift` (`:83-100` props; `:107-144` arms; `:198-224` quiz; `:228-275` pace;
`:279-332` proposal; `:336-425` habits; `:784-913` library; `:917-972` custom), `ClarityScreen.swift`
(`:40-55` props; `:213-308` card and links), `RedesignClarityMapping.swift` (`:55-80` content).

**Interfaces.** Produces:

```swift
struct RedesignHabitRowContent: Equatable, Identifiable { let id: String; let label: String; let tenure: String; let marked: Bool }
struct RedesignPaceContent: Equatable { let name: String; let sub: String; let count: String }
struct RedesignProposalContent: Equatable { let category: String; let label: String }
struct RedesignLibraryGroupContent: Equatable { let name: String; let rows: [String] }
struct RedesignHabitsContent: Equatable {
    var categories: [String]; var selectedCategories: Set<Int>
    var weighs: [String]; var selectedWeighs: Set<Int>
    var paces: [RedesignPaceContent]; var selectedPace: Int
    var proposalHeadline: String; var proposals: [RedesignProposalContent]
    var habits: [RedesignHabitRowContent]
    var library: [RedesignLibraryGroupContent]; var addedLibraryLabels: Set<String>
    var customText: String; var customRemaining: String; var customCategory: Int; var customGated: Bool
    static let fixture: RedesignHabitsContent           // marked .some, selection .some
    static func fixture(for screen: RedesignHabitsScreen.Screen) -> RedesignHabitsContent  // bakes doneSet / selection
}
enum RedesignHabitsResolver { static func resolve(isUnreadable: Bool, activeCount: Int) -> RedesignHabitsScreen.Screen }  // .unreadable | .empty | .habits(marked: .some)
enum RedesignHabitsMapping {
    static func valuesGated(selected: Set<Int>) -> Bool                                     // selected.isEmpty
    static func proposalHeadline(count: Int) -> String                                       // 4 "Four habits, proposed." 5 "Five…" 6 "Six…" (P-14)
    static func proposals(_ habits: [CuratedHabit]) -> [RedesignProposalContent]
    static func swapped(proposals: [CuratedHabit], at index: Int, library: [CuratedHabit] = CuratedHabit.library) -> [CuratedHabit]
    static func tenure(daysActive: Int) -> String                                            // 0 "" · 1 "1 day" (P-15) · n "\(n) days"
    static func countLabel(marked: Int, total: Int) -> String                                // "\(marked) of \(total)"
    static func libraryGroups(_ library: [CuratedHabit] = CuratedHabit.library) -> [RedesignLibraryGroupContent]  // HabitCategory.allCases order, displayName
    static func addedLabels(activeCuratedIDs: Set<String>, library: [CuratedHabit] = CuratedHabit.library) -> Set<String>
    static func customCapped(_ text: String) -> String                                       // prefix(60)
    static func customRemaining(_ text: String) -> String                                    // "\(60 - count) left"
    static func customGated(_ text: String) -> Bool                                          // trimmed empty
}
```

- [ ] **Step 1: Write the failing tests** (`RedesignHabitsMappingTests`):

```swift
final class RedesignHabitsMappingTests: XCTestCase {
    func testFixtureContentMatchesTheScreensFixtureFieldForField() {
        let c = RedesignHabitsContent.fixture
        XCTAssertEqual(c.categories, HabitsFixture.categories)
        XCTAssertEqual(c.selectedCategories, HabitsFixture.selectedCategories)
        XCTAssertEqual(c.weighs, HabitsFixture.weighs)
        XCTAssertEqual(c.paces.map(\.name), HabitsFixture.paces.map(\.name))
        XCTAssertEqual(c.selectedPace, HabitsFixture.selectedPace)
        XCTAssertEqual(c.proposalHeadline, RedesignHabitsScreen.Copy.proposalHeadline)
        XCTAssertEqual(c.proposals.map(\.label), HabitsFixture.proposals.map(\.label))
        XCTAssertEqual(c.habits.map(\.id), HabitsFixture.habits.map(\.id))
        XCTAssertEqual(c.habits.map(\.tenure), HabitsFixture.habits.map(\.days))
        XCTAssertEqual(Set(c.habits.filter(\.marked).map(\.id)), HabitsFixture.markedHabits)
        XCTAssertEqual(c.library.map(\.name), HabitsFixture.library.map(\.name))
        XCTAssertEqual(c.addedLibraryLabels, HabitsFixture.addedLibraryLabels)
        XCTAssertEqual(c.customRemaining, RedesignHabitsScreen.Copy.customRemaining)
        XCTAssertTrue(c.customGated)
    }
    /// Mutant (a): `fixture(for: .habits(marked: .none))` returning the `.some` rows fails this.
    func testFixtureForAScreenBakesTheDoneSetAndTheSelectionIn() {
        XCTAssertTrue(RedesignHabitsContent.fixture(for: .habits(marked: .none)).habits.allSatisfy { !$0.marked })
        XCTAssertTrue(RedesignHabitsContent.fixture(for: .habits(marked: .all)).habits.allSatisfy(\.marked))
        XCTAssertEqual(RedesignHabitsContent.fixture(for: .quizValues(selection: .none)).selectedCategories, [])
        XCTAssertEqual(RedesignHabitsContent.fixture(for: .quizValues(selection: .some)).selectedCategories, [0, 4])
    }
    func testTheResolverNeverCollapsesUnreadableIntoEmpty() {
        XCTAssertEqual(RedesignHabitsResolver.resolve(isUnreadable: true, activeCount: 0), .unreadable)
        XCTAssertEqual(RedesignHabitsResolver.resolve(isUnreadable: true, activeCount: 3), .unreadable)
        XCTAssertEqual(RedesignHabitsResolver.resolve(isUnreadable: false, activeCount: 0), .empty)
        XCTAssertEqual(RedesignHabitsResolver.resolve(isUnreadable: false, activeCount: 1), .habits(marked: .some))
    }
    /// Ruling H3 / FD-54: one chip is enough. Mutant (b): `selected.count < 2` fails the second line.
    func testTheValuesGateIsAtLeastOneNotTwoToFour() {
        XCTAssertTrue(RedesignHabitsMapping.valuesGated(selected: []))
        XCTAssertFalse(RedesignHabitsMapping.valuesGated(selected: [3]))
        XCTAssertFalse(RedesignHabitsMapping.valuesGated(selected: [0, 1, 2, 3, 4]))
    }
    func testTheEnumsAreInTheFixturesOrderSoIndexMappingIsSafe() {
        XCTAssertEqual(HabitCategory.allCases.map(\.displayName), HabitsFixture.categories)
        XCTAssertEqual(StressSource.allCases.map(\.rawValue), ["work", "relationships", "health", "money", "time", "sleep", "purpose"])
        XCTAssertEqual(PacePreference.allCases.map(\.subtitle), HabitsFixture.paces.map(\.sub))
        XCTAssertEqual(PacePreference.allCases.map { "\($0.habitCount) habits" }, HabitsFixture.paces.map(\.count))
    }
    func testTheProposalHeadlineFollowsThePace() {   // P-14
        XCTAssertEqual(RedesignHabitsMapping.proposalHeadline(count: 4), "Four habits, proposed.")
        XCTAssertEqual(RedesignHabitsMapping.proposalHeadline(count: 5), RedesignHabitsScreen.Copy.proposalHeadline)
        XCTAssertEqual(RedesignHabitsMapping.proposalHeadline(count: 6), "Six habits, proposed.")
    }
    /// Ruling H4. Mutant (c): returning the same list fails the first assertion.
    func testSwapCyclesThroughTheCategorysUnproposedLibraryEntriesInOrder() {
        let health = CuratedHabit.libraryByCategory[.healthAndMovement]!   // 4 entries
        var proposals = [health[0]]
        proposals = RedesignHabitsMapping.swapped(proposals: proposals, at: 0)
        XCTAssertEqual(proposals[0].id, health[1].id)
        proposals = RedesignHabitsMapping.swapped(proposals: proposals, at: 0)
        XCTAssertEqual(proposals[0].id, health[2].id)
        proposals = RedesignHabitsMapping.swapped(proposals: RedesignHabitsMapping.swapped(proposals: proposals, at: 0), at: 0)
        XCTAssertEqual(proposals[0].id, health[0].id, "wraps")
        let all = [health[0], health[1], health[2], health[3]]
        XCTAssertEqual(RedesignHabitsMapping.swapped(proposals: all, at: 1).map(\.id), all.map(\.id), "no unproposed alternate: unchanged")
    }
    func testTenureIsAbsentAtZeroSingularAtOneAndPluralAbove() {   // P-15, Do-NOT #8
        XCTAssertEqual(RedesignHabitsMapping.tenure(daysActive: 0), "")
        XCTAssertEqual(RedesignHabitsMapping.tenure(daysActive: 1), "1 day")
        XCTAssertEqual(RedesignHabitsMapping.tenure(daysActive: 12), "12 days")
    }
    func testTheLibraryGroupsAreTheSevenCategoriesWithTheirLabels() {
        let groups = RedesignHabitsMapping.libraryGroups()
        XCTAssertEqual(groups.map(\.name), HabitsFixture.library.map(\.name))
        XCTAssertEqual(groups.map(\.rows), HabitsFixture.library.map(\.rows))   // byte-identical library
        XCTAssertEqual(RedesignHabitsMapping.addedLabels(activeCuratedIDs: ["health-10min-walk"]), ["Take a 10-minute walk"])
    }
    /// Ruling H8. Mutant (d): dropping `.prefix(60)` fails the first line.
    func testTheCustomFieldIsCappedCountedAndGated() {
        let long = String(repeating: "a", count: 70)
        XCTAssertEqual(RedesignHabitsMapping.customCapped(long).count, 60)
        XCTAssertEqual(RedesignHabitsMapping.customRemaining(""), "60 left")
        XCTAssertEqual(RedesignHabitsMapping.customRemaining("Take a 10-minute walk"), "39 left")
        XCTAssertTrue(RedesignHabitsMapping.customGated("   "))
        XCTAssertFalse(RedesignHabitsMapping.customGated(" walk "))
    }
    func testTheClarityCardRowsComeFromTheRecords() {
        let rows = RedesignClarityMapping.habitRows(
            records: [(id: "A", name: "Take a 10-minute walk", isCompletedToday: true), (id: "B", name: "Read ten pages", isCompletedToday: false)])
        XCTAssertEqual(rows.map(\.id), ["A", "B"])
        XCTAssertEqual(rows.map(\.marked), [true, false])
        XCTAssertEqual(RedesignClarityContent.fixture.habitRows.map(\.id), HabitsFixture.habits.map(\.id))
    }
}
```

  (`health-10min-walk` is the first Health & Movement entry's id, `HabitCategory.swift:67`.)

- [ ] **Step 2: Run, expect FAIL** (types missing). Focused command as in plan 7 with
  `-only-testing:TitheTests/RedesignHabitsMappingTests`.
- [ ] **Step 3: Implement `RedesignHabitsMapping.swift`.** The content structs as in Interfaces;
  `fixture` built from `HabitsFixture`; `fixture(for:)`:

```swift
static func fixture(for screen: RedesignHabitsScreen.Screen) -> RedesignHabitsContent {
    var c = fixture
    switch screen {
    case .quizValues(let selection):
        c.selectedCategories = selection == .none ? [] : HabitsFixture.selectedCategories
    case .habits(let marked), .hold(let marked):
        let done = RedesignHabitsScreen.doneSet(marked)
        c.habits = HabitsFixture.habits.map { .init(id: $0.id, label: $0.label, tenure: $0.days, marked: done.contains($0.id)) }
    default: break
    }
    return c
}
```

  `swapped`:

```swift
static func swapped(proposals: [CuratedHabit], at index: Int, library: [CuratedHabit] = CuratedHabit.library) -> [CuratedHabit] {
    guard proposals.indices.contains(index) else { return proposals }
    let current = proposals[index]
    let proposedIDs = Set(proposals.map(\.id))
    let sameCategory = library.filter { $0.categoryRawValue == current.categoryRawValue }
    guard let position = sameCategory.firstIndex(where: { $0.id == current.id }) else { return proposals }
    let rotated = sameCategory[(position + 1)...] + sameCategory[..<position]
    guard let next = rotated.first(where: { !proposedIDs.contains($0.id) }) else { return proposals }
    var out = proposals; out[index] = next; return out
}
```

  `proposalHeadline`: `["Four", "Five", "Six"]` by count with `Copy.proposalHeadline` for 5 and the
  same sentence shape for 4 and 6 (a `switch`, default the five-string). `tenure`, `countLabel`,
  `libraryGroups` (`HabitCategory.allCases.map { cat in .init(name: cat.displayName, rows: library.filter { $0.category == cat }.map(\.name)) }`),
  `addedLabels`, `customCapped` (`String(text.prefix(Copy.customCharacterLimit))`),
  `customRemaining`, `customGated`. `RedesignClarityContent` gains
  `var habitRows: [RedesignHabitRowContent]` with the fixture default (`HabitsFixture.habits` +
  `markedHabits`, tenure unused on the card) and `RedesignClarityMapping.habitRows(records:)` over
  `[(id: String, name: String, isCompletedToday: Bool)]`.
- [ ] **Step 4: The screens' parameters.** `RedesignHabitsScreen`:

```swift
/// Plan 8 Task 0 (ruling H1). nil → the screen's own fixture for this node, byte-identical.
var content: RedesignHabitsContent? = nil
private var resolved: RedesignHabitsContent { content ?? RedesignHabitsContent.fixture(for: screen) }
var toggleChip: (Int) -> Void = { _ in }          // quiz 1 and 2 (the screen says which via `screen`)
var selectPace: (Int) -> Void = { _ in }
var swap: (Int) -> Void = { _ in }
var markHabit: (String) -> Void = { _ in }         // row id
var toggleLibrary: (String) -> Void = { _ in }     // row label
var customTextChanged: (String) -> Void = { _ in }
var selectCustomCategory: (Int) -> Void = { _ in }
```

  and every arm reads `resolved` instead of `HabitsFixture`: quiz chips
  `HabitsChip(label:selected:action: { toggleChip(index) })`, pace rows wrapped in a
  `Button(action: { selectPace(index) }) { … }.buttonStyle(.plain)` with `.accessibilityAddTraits(.isSelected)`
  when selected, `proposalRow`'s Swap `Button(action: { swap(index) })`, the habits rows
  `HabitsHabitRow(label:days:marked:showsTenure: !row.tenure.isEmpty, action: { markHabit(row.id) })`,
  `countRow` → `RedesignHabitsMapping.countLabel(marked:total:)`, the proposal headline
  `resolved.proposalHeadline`, the library rows as `Button(action: { toggleLibrary(label) })` with
  `.buttonStyle(.plain)` and `.accessibilityValue(added ? Copy.added : Copy.add)`, the custom field a
  `TextField(Copy.customPlaceholder, text: Binding(get: { resolved.customText }, set: customTextChanged))`
  styled exactly as the placeholder `Text` (`:929-935`: `mediumField22`, the tracking, `fieldPlaceholder`
  for the prompt via `.foregroundStyle` on the prompt), the counter `resolved.customRemaining`, the
  category chips `selected: index == resolved.customCategory` with `action: { selectCustomCategory(index) }`,
  the CTA `gated: resolved.customGated`. `isGated(.custom)` stays (the fixture is gated) and the live
  gate is the content's. `RedesignClarityScreen`: `var markHabitAction: (String) -> Void = { _ in }`,
  `var allHabitsAction: () -> Void = {}`, `var takeQuizAction: () -> Void = {}`; the rows from
  `content.habitRows` inside `Button(action: { markHabitAction(row.id) })` with `.buttonStyle(.plain)`;
  `habitsLink` becomes a `Button` with `.buttonStyle(.plain)` and `.contentShape(Rectangle())` (plan 7's
  final-review lesson: navigation-triggering elements are Buttons).
- [ ] **Step 5: Run, expect PASS**, plus the whole constraint-8 set. Byte-identity: capture the
  twenty-two nodes via `-titheScreen <node>` before Step 4 (on a build of HEAD) and after; `cmp`
  each pair; record. Any difference is a defect of this task (a `TextField` that draws differently
  from the placeholder `Text` is the likely one; match the prompt styling until `cmp` is silent, or
  keep the `Text` when the field is empty and not focused and say so in the report).
- [ ] **Step 6: Mutants** (a)–(d) above, each reverted by inverse edit; plus (e) pass `HabitsFixture.habits`
  instead of `resolved.habits` in `habitsColumn` → the seeded capture in Task 2 would not move, so pin
  it now with a source pin in `RedesignHabitsFlowPinTests` (Task 1 creates the file; for Task 0 add the
  pin to `RedesignHabitsMappingTests` as a source scan: `HabitsScreens.swift`'s code-only source no
  longer contains `HabitsFixture.habits` outside `RedesignHabitsContent`'s file).
- [ ] **Step 6a: The habHold reference (CONF-20, CONF-21).** Re-run `compare.mjs` for `habHold` against
  the current `reference/habHold.png` (it carries the FD-5 line) and record the number; amend the
  comment at `HabitsScreens.swift:1115-1120` so it no longer claims the string is absent from the
  markup (`Tithe Habits.dc.html:212` carries it since the Sep 7 edit). No string changes.
- [ ] **Step 6b: The carried plan 7 residual.** Plan 7's fix-wave re-review parked one item for this
  task: `RedesignCommunityTab.swift`'s feed cell carries `.accessibilityAddTraits(.isButton)` and an
  `.accessibilityAction`, but only the trait is pinned, so deleting the action would leave a trait
  that lies. Add to `RedesignCorpusAccessibilityTests` one assertion that the feed cell's code carries
  `.accessibilityAction {` on the same element as the trait (a `functionBody` scan of `feedCell`'s
  caller), with the named mutant "delete the `.accessibilityAction` line" killed and reverted.
- [ ] **Step 7: Commit** `feat(redesign): Worthy Habits content, mapping, resolver; the screens take content and carry argument closures (plan 8 Task 0)`.

### Task 1: The writes, the flow, the Clarity push, the pins

**Files:** Create `Integration/RedesignHabitsWrites.swift`, `Integration/RedesignHabitsFlow.swift`,
`TitheTests/RedesignHabitsWritesTests.swift`, `TitheTests/RedesignHabitsFlowPinTests.swift`. Modify
`RedesignClarityTab.swift` (`:28-48` state; `:50-65` body; `:80-100` screen; `:135-175` reload).

**Interfaces.** Consumes Task 0's types. Produces:

```swift
@MainActor enum RedesignHabitsWrites {
    static func activeHabits(in context: ModelContext) throws -> [SchemaV3.WorthyHabit]          // isActive, createdAt ascending
    static func toggleTodayMark(habitID: UUID, in context: ModelContext) throws                   // H5
    static func addCurated(_ curated: CuratedHabit, in context: ModelContext) throws              // H7 (reactivates if present)
    static func deactivate(curatedID: String, in context: ModelContext) throws                    // H7
    static func addCustom(name: String, category: HabitCategory, in context: ModelContext) throws // H8 (capped, trimmed)
}
struct RedesignHabitsFlow: View { enum Entry: String, Identifiable, Hashable { case habits, quiz }; init(entry: Entry) }
```

- [ ] **Step 1: Write the failing tests.** `RedesignHabitsWritesTests` on an in-memory container
  (`ModelContainer(for: SchemaV3.WorthyHabit.self, SchemaV3.HabitCompletion.self, SchemaV3.HabitQuizResponse.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))`;
  `HabitsServiceTests` has the precedent):

```swift
@MainActor final class RedesignHabitsWritesTests: XCTestCase {
    func testToggleMarksThenUnmarksToday() throws {
        let ctx = try Self.context()
        let habit = SchemaV3.WorthyHabit(name: "Read ten pages", categoryRawValue: "learning_growth")
        ctx.insert(habit); try ctx.save()
        try RedesignHabitsWrites.toggleTodayMark(habitID: habit.id, in: ctx)
        XCTAssertTrue(habit.isCompletedToday)
        try RedesignHabitsWrites.toggleTodayMark(habitID: habit.id, in: ctx)   // Mutant (a): a no-op on marked fails this
        XCTAssertFalse(habit.isCompletedToday)
        XCTAssertEqual(habit.completions.count, 0)
    }
    func testAddCuratedReactivatesInsteadOfDuplicating() throws {
        let ctx = try Self.context()
        let walk = CuratedHabit.library[0]
        try RedesignHabitsWrites.addCurated(walk, in: ctx)
        try RedesignHabitsWrites.deactivate(curatedID: walk.id, in: ctx)
        XCTAssertTrue(try RedesignHabitsWrites.activeHabits(in: ctx).isEmpty)
        try RedesignHabitsWrites.addCurated(walk, in: ctx)
        let all = try ctx.fetch(FetchDescriptor<SchemaV3.WorthyHabit>())
        XCTAssertEqual(all.count, 1, "Mutant (b): inserting again fails this")
        XCTAssertTrue(all[0].isActive)
    }
    func testAddCustomTrimsCapsAndFilesUnderTheCategory() throws {
        let ctx = try Self.context()
        try RedesignHabitsWrites.addCustom(name: "  " + String(repeating: "x", count: 70), category: .financialWellness, in: ctx)
        let h = try XCTUnwrap(try RedesignHabitsWrites.activeHabits(in: ctx).first)
        XCTAssertEqual(h.name.count, 60); XCTAssertTrue(h.isCustom); XCTAssertEqual(h.category, .financialWellness)
    }
    func testAddCustomRefusesAnEmptyName() throws {
        let ctx = try Self.context()
        try RedesignHabitsWrites.addCustom(name: "   ", category: .lifeAdmin, in: ctx)
        XCTAssertTrue(try RedesignHabitsWrites.activeHabits(in: ctx).isEmpty)
    }
}
```

  `RedesignHabitsFlowPinTests` (source pins, `codeOnly` + `functionBody` helpers copied from
  `RedesignTabsFlowPinTests.swift:24-31`, `:219-227`):

```swift
func test_theFlowIsPushedFromTheClarityTabWithTheSharedChrome() throws {
    let tab = codeOnly(try sourceFile("Tithe/Screens/Redesign/Integration/RedesignClarityTab.swift"))
    XCTAssertTrue(tab.contains("navigationDestination(item: $habitsEntry)"))
    XCTAssertTrue(tab.contains("RedesignHabitsFlow(entry:"))
    XCTAssertTrue(functionBody(tab, "private func habitsDestination(").contains(".titheRedesignPush()"))
    XCTAssertTrue(functionBody(tab, "private func habitsDestination(").contains(".onDisappear { reload() }"), "H14")
}
func test_theFlowResolvesAThrownFetchAsUnreadableNeverEmpty() throws {   // H9; Mutant (c): try? … ?? [] fails this
    let flow = codeOnly(try sourceFile("Tithe/Screens/Redesign/Integration/RedesignHabitsFlow.swift"))
    XCTAssertFalse(flow.contains("try? RedesignHabitsWrites.activeHabits"))
    XCTAssertTrue(functionBody(flow, "private func reload(").contains("isUnreadable = true"))
    XCTAssertTrue(flow.contains("RedesignHabitsResolver.resolve(isUnreadable:"))
}
func test_theQuizGateIsTheNodesAndNotTheShippedTwoToFour() throws {       // FD-54; Mutant (d): using canProceedFromWhatMatters fails this
    let flow = codeOnly(try sourceFile("Tithe/Screens/Redesign/Integration/RedesignHabitsFlow.swift"))
    XCTAssertFalse(flow.contains("canProceedFromWhatMatters"))
    XCTAssertTrue(flow.contains("RedesignHabitsMapping.valuesGated(selected:"))
    XCTAssertTrue(flow.contains("viewModel.generateRecommendations()"))
    XCTAssertTrue(flow.contains("viewModel.saveResults(context: modelContext)"))
}
func test_nothingInTheFlowLogsOrExportsAHabitName() throws {              // constraint 6
    for file in ["RedesignHabitsFlow", "RedesignHabitsWrites"] {
        let code = codeOnly(try sourceFile("Tithe/Screens/Redesign/Integration/\(file).swift"))
        for line in code.split(separator: "\n") where line.contains("TitheLog.") {
            XCTAssertFalse(line.contains("name") || line.contains("label") || line.contains("customText"), "\(file): \(line)")
        }
        XCTAssertFalse(code.contains("Firestore")); XCTAssertFalse(code.contains("Analytics"))
    }
}
func test_theFlowTouchesNoEngineAndNoServiceAccessorBeyondTheAllowlist() throws {
    let flow = codeOnly(try sourceFile("Tithe/Screens/Redesign/Integration/RedesignHabitsFlow.swift"))
    for banned in ["SessionService", "ShieldEnforcementService", "setBound(", "ManagedSettingsStore"] { XCTAssertFalse(flow.contains(banned), banned) }
    XCTAssertTrue(flow.contains("habitsService.isBound()"), "H10: the bound family reads the gate, dead by design")
}
func test_theScreenFilesStayRouterOnly() throws {  // constraint 5, this plan's own copy of the Phase 9 scan
    for path in ["Tithe/Screens/Redesign/HabitsScreens.swift", "Tithe/Components/Redesign/HabitsContentBlocks.swift", "Tithe/Screens/Redesign/ClarityScreen.swift"] {
        let code = codeOnly(try sourceFile(path))
        for banned in ["HabitsService", "@EnvironmentObject", "@StateObject", "modelContext"] { XCTAssertFalse(code.contains(banned), "\(path) \(banned)") }
    }
}
func test_theClarityCardRowsAreLiveAndTheLinksAreButtons() throws {
    let tab = codeOnly(try sourceFile("Tithe/Screens/Redesign/Integration/RedesignClarityTab.swift"))
    XCTAssertTrue(tab.contains("habitRows: RedesignClarityMapping.habitRows("))
    XCTAssertTrue(tab.contains("markHabitAction: toggleMark"))
    let screen = codeOnly(try sourceFile("Tithe/Screens/Redesign/ClarityScreen.swift"))
    XCTAssertTrue(functionBody(screen, "private func habitsLink(").contains("Button(action:"))
    XCTAssertFalse(screen.contains("HabitsFixture.markedHabits"))
}
```

- [ ] **Step 2: Run, expect FAIL.**
- [ ] **Step 3: Implement `RedesignHabitsWrites`.** `activeHabits`:
  `try context.fetch(FetchDescriptor<SchemaV3.WorthyHabit>(predicate: #Predicate { $0.isActive }, sortBy: [SortDescriptor(\.createdAt)]))`.
  `toggleTodayMark`:

```swift
static func toggleTodayMark(habitID: UUID, in context: ModelContext) throws {
    let all = try context.fetch(FetchDescriptor<SchemaV3.WorthyHabit>(predicate: #Predicate { $0.id == habitID }))
    guard let habit = all.first else { return }
    let calendar = Calendar.current
    let today = habit.completions.filter { calendar.isDateInToday($0.completedAt) }
    if today.isEmpty {
        let completion = SchemaV3.HabitCompletion()   // the shipped write, DashboardHabitCard.swift:87-89
        completion.habit = habit
        context.insert(completion)
    } else {
        today.forEach(context.delete)                  // ruling H5: a marked row toggles off
    }
    do { try context.save() } catch { context.rollback(); throw error }
}
```

  `addCurated` fetches by `curatedID`; present → `isActive = true`; absent → `insert(SchemaV3.WorthyHabit(from:))`;
  save. `deactivate` sets `isActive = false` and saves. `addCustom` trims, `guard !name.isEmpty`,
  caps with `RedesignHabitsMapping.customCapped`, inserts `SchemaV3.WorthyHabit(name:categoryRawValue: category.rawValue, isCustom: true)`,
  saves with rollback on failure. Every `catch` logs a constant message (no name).
- [ ] **Step 4: Implement `RedesignHabitsFlow`.**

```swift
struct RedesignHabitsFlow: View {
    enum Entry: String, Identifiable, Hashable { case habits, quiz; var id: String { rawValue } }
    enum Step: Equatable { case loading, habits, quizValues, quizWeighs, quizPace, proposal, library, custom, bind }
    let entry: Entry
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var habitsService: HabitsService
    @StateObject private var viewModel = QuizViewModel()
    @State private var step: Step = .loading
    @State private var screen: RedesignHabitsScreen.Screen?     // resolver's answer for the root step
    @State private var records: [SchemaV3.WorthyHabit] = []
    @State private var customText = ""
    @State private var customCategory = 0
    @State private var isUnreadable = false

    var body: some View {
        Group {
            if let node = currentScreen {
                RedesignHabitsScreen(screen: node, content: content, bound: habitsService.isBound(),
                                     backAction: back, primaryAction: primary, addAction: { step = .library },
                                     retakeAction: { startQuiz() }, bindAction: { step = .bind },
                                     customAction: { step = .custom },
                                     toggleChip: toggleChip, selectPace: selectPace, swap: swapProposal,
                                     markHabit: markHabit, toggleLibrary: toggleLibrary,
                                     customTextChanged: { customText = RedesignHabitsMapping.customCapped($0) },
                                     selectCustomCategory: { customCategory = $0 })
                    .id(step)
                    .transition(.opacity)
            } else {
                TitheHabitsShell(theme: .espresso, quizProgress: nil, backAction: back) { EmptyView() }
            }
        }
        .animation(.easeOut(duration: 0.24), value: step)
        .onAppear { reload(); if entry == .quiz { startQuiz() } }
    }
```

  `currentScreen`: `.loading` → nil; `.habits` → `screen` (the resolver's, which is `.habits(marked: .some)`, `.empty` or `.unreadable`);
  `.quizValues` → `.quizValues(selection: viewModel.selectedCategories.isEmpty ? .none : .some)`; the rest one-to-one
  (`.library` → `.addLibrary`, `.custom` → `.custom`, `.bind` → `.bind`, `.proposal` → `.proposal`).
  `content`: assembled from `records` and the view model:

```swift
private var content: RedesignHabitsContent {
    var c = RedesignHabitsContent.fixture
    c.selectedCategories = Set(viewModel.selectedCategories.compactMap { HabitCategory.allCases.firstIndex(of: $0) })
    c.selectedWeighs = Set(viewModel.selectedStressSources.compactMap { StressSource.allCases.firstIndex(of: $0) })
    c.selectedPace = PacePreference.allCases.firstIndex(of: viewModel.pacePreference) ?? 1
    c.proposalHeadline = RedesignHabitsMapping.proposalHeadline(count: viewModel.recommendedHabits.count)
    c.proposals = RedesignHabitsMapping.proposals(viewModel.recommendedHabits)
    c.habits = records.map { .init(id: $0.id.uuidString, label: $0.name, tenure: RedesignHabitsMapping.tenure(daysActive: $0.daysActive), marked: $0.isCompletedToday) }
    c.library = RedesignHabitsMapping.libraryGroups()
    c.addedLibraryLabels = RedesignHabitsMapping.addedLabels(activeCuratedIDs: Set(records.compactMap(\.curatedID)))
    c.customText = customText
    c.customRemaining = RedesignHabitsMapping.customRemaining(customText)
    c.customCategory = customCategory
    c.customGated = RedesignHabitsMapping.customGated(customText)
    return c
}
```

  `reload()`: `do { records = try RedesignHabitsWrites.activeHabits(in: modelContext); isUnreadable = false } catch { TitheLog.general.error("RedesignHabitsFlow: habits fetch failed; unreadable, not empty"); records = []; isUnreadable = true }`;
  `screen = RedesignHabitsResolver.resolve(isUnreadable: isUnreadable, activeCount: records.count)`; `if step == .loading { step = .habits }`.
  `primary()` per step: `.habits` with `screen == .unreadable` → `reload()`; `.quizValues` → `guard !RedesignHabitsMapping.valuesGated(selected: content.selectedCategories) else { return }; step = .quizWeighs`;
  `.quizWeighs` → `.quizPace`; `.quizPace` → `viewModel.generateRecommendations(); step = .proposal`;
  `.proposal` → `viewModel.saveResults(context: modelContext); reload(); step = .habits`; `.library` → `reload(); step = .habits`;
  `.custom` → `guard !content.customGated`; `try? RedesignHabitsWrites.addCustom(name: customText, category: HabitCategory.allCases[customCategory], in: modelContext)` (log on failure, no name); `customText = ""; reload(); step = .habits`;
  `.bind` → `step = .habits` (H10: "Leave it off" as drawn). `back()`: `.custom` → `.library`; `.bind`, `.library` → `.habits`;
  `.quizPace` → `.quizWeighs`; `.quizWeighs` → `.quizValues`; `.quizValues` → `entry == .quiz && records.isEmpty ? dismiss() : (step = .habits)`;
  `.habits`/`.loading` → `dismiss()`. `startQuiz()`: `viewModel.selectedCategories = []; viewModel.selectedStressSources = []; viewModel.pacePreference = .moderate; step = .quizValues`.
  `toggleChip(i)`: on `.quizValues` toggle `HabitCategory.allCases[i]` in `viewModel.selectedCategories`; on `.quizWeighs` the `StressSource`.
  `selectPace(i)`: `viewModel.pacePreference = PacePreference.allCases[i]`. `swapProposal(i)`: `viewModel.recommendedHabits = RedesignHabitsMapping.swapped(proposals: viewModel.recommendedHabits, at: i)`.
  `markHabit(id)`: `guard let uuid = UUID(uuidString: id)`; `try? RedesignHabitsWrites.toggleTodayMark(habitID: uuid, in: modelContext)` (log constant on failure); `reload()`.
  `toggleLibrary(label)`: find the `CuratedHabit` by name in `CuratedHabit.library`; if `content.addedLibraryLabels.contains(label)` → `deactivate(curatedID:)` else `addCurated`; `reload()`.
  The DEBUG seed arm (Task 2) hooks `onAppear` before `reload()`.
- [ ] **Step 5: The Clarity tab.** `@State private var habitsEntry: RedesignHabitsFlow.Entry?`;
  `.navigationDestination(item: $habitsEntry) { habitsDestination($0) }` with

```swift
private func habitsDestination(_ entry: RedesignHabitsFlow.Entry) -> some View {
    RedesignHabitsFlow(entry: entry).titheRedesignPush().onDisappear { reload() }
}
```

  `screen(...)` passes `markHabitAction: toggleMark`, `allHabitsAction: { habitsEntry = .habits }`,
  `takeQuizAction: { habitsEntry = .quiz }`; `reload()` builds
  `habitRows: RedesignClarityMapping.habitRows(records: activeHabits.map { (id: $0.id.uuidString, name: $0.name, isCompletedToday: habitsService.isCompletedToday($0.id)) })`;
  `toggleMark(_ id: String)` = `UUID(uuidString:)` → `try? RedesignHabitsWrites.toggleTodayMark(habitID:in: modelContext)` → `reload()`.
- [ ] **Step 6: Run, expect PASS** (focused: the three new classes + `RedesignTabsFlowPinTests`,
  `RedesignTabsMappingTests`, `RedesignCorpusAccessibilityTests`, the constraint-8 set,
  `MoneyPathDigestPinTests`). Byte-identity of the 22 fixture nodes again (`cmp`).
- [ ] **Step 7: Mutants** (a)–(d) above, reverted by inverse edit.
- [ ] **Step 8: Commit** `feat(redesign): Worthy Habits behind the flag: the writes, the pushed flow on the shipped quiz model, the Clarity card's live rows and links (plan 8 Task 1)`.

### Task 2: Seeds, captures, the walk

**Files:** Create `Tithe/Debug/HabitsSeed.swift` (`#if DEBUG`), `scratchpad/lane-tools/capture-habits.sh`.
Modify `RedesignHabitsFlow.swift` (the seed arm), `RedesignClarityTab.swift` (`seedIfNeeded` accepts
the habits nodes and opens the flow), `Tithe/TitheApp.swift` DEBUG seed hook (`:625-648`: select the
Clarity tab for a habits node; inside the existing `#if DEBUG`, no new flag site),
`TitheTests/RedesignHabitsFlowPinTests.swift` (seed pins).

- [ ] **Step 1: Failing pins.** `test_habitsSeedsWriteRealRowsAndForceOnlyTheUnreadableInput`: the
  seed file is wholly `#if DEBUG`; `HabitsSeed.nodes` equals the fourteen wireable names
  (`clarHabits`, `clarHabitsUnset`, `habQuizValues`, `habQuizUnanswered`, `habQuizWeighs`,
  `habQuizPace`, `habProposal`, `habView`, `habNone`, `habAll`, `habAdd`, `habCustom`, `habEmpty`,
  `habUnreadable`); `forcesUnreadable(arguments:)` is true only for `habUnreadable`; `apply(to:node:)`
  contains `SchemaV3.WorthyHabit(from:` and `SchemaV3.HabitCompletion()` and no `Copy.` string. Mutant:
  make `forcesUnreadable` true for `habEmpty` → the pin fails.
- [ ] **Step 2: Implement `HabitsSeed`.** `node(arguments:)` parses `-titheSeedHabits <name>`
  (`TabSeed.node(arguments:)`'s shape). `apply(to context: ModelContext, node:)`: for the habits
  nodes insert the five fixture habits as `WorthyHabit(from:)` of the library entries whose names
  equal `HabitsFixture.habits.map(\.label)` (walk, write, expense, text, silence), with completions:
  `habView`/`clarHabits`/`habAdd`/`habCustom` → today for walk and write, plus past-day completions
  so tenure reads the fixture's 12/26/3/5/8 days (one completion per day at noon, `days - 1` past
  days each); `habNone` → the past days only; `habAll` → today for all five; `habEmpty`,
  `clarHabitsUnset`, the quiz nodes → nothing; `habProposal` → a `HabitQuizResponse` is not needed
  (the seed sets the view model: `seedQuiz(viewModel:)` selects categories 0 and 4, weighs 3 and 4,
  pace 1, and for `habProposal` calls `generateRecommendations()` then overrides
  `recommendedHabits` with the five fixture proposals by name). `stepFor(node:) -> RedesignHabitsFlow.Step`
  (`clar*` → the tab only; `habQuizValues`/`habQuizUnanswered` → `.quizValues` (the unanswered seed
  leaves the selection empty); `habQuizWeighs`; `habQuizPace`; `habProposal`; `habView`/`habNone`/`habAll`
  → `.habits`; `habAdd` → `.library`; `habCustom` → `.custom`; `habEmpty`/`habUnreadable` → `.habits`).
  `forcesUnreadable`. The flow's seed arm: `#if DEBUG if let node = HabitsSeed.node(arguments: ProcessInfo.processInfo.arguments) { … apply once (a `@State hasSeeded`), seed the view model, isUnreadable = HabitsSeed.forcesUnreadable(...), step = HabitsSeed.stepFor(node:) } #endif`.
  The Clarity tab's `seedIfNeeded()` opens `habitsEntry = .habits` for every habits node except
  `clarHabits`/`clarHabitsUnset`. Seeds clear nothing in the keychain (habits are SwiftData only).
- [ ] **Step 3: Captures.** `capture-habits.sh` in `capture-tabs.sh`'s shape: for each of the
  fourteen nodes, fixture (`-titheScreen`) vs seeded (`-titheSeedHabits <node>` with
  `SIMCTL_CHILD_TITHE_SESSION_PHASE=idle`, fresh install per launch), `compare.mjs` for the fixture and
  `plan4-pairdiff.mjs` for the pair; `-live`: `habEmpty` and `clarHabitsUnset` on a fresh install with
  `-titheTab clarNormal` and the card's link tapped by the iOS Simulator tool. The proposal capture
  is seeded (the engine's real answer for categories 0 and 4 differs from the fixture's five; the
  seed overrides by name so the pair diff is about layout, and the report says so). Expect
  `clarHabits` to move against its reference (rows are now live but the seed reproduces the fixture,
  so the pair should be near byte-identical; the reference residual 3.84% stays attributed).
  Examine every seeded PNG and describe it; no bottom control under the shipped bar on the `-live`
  shots (the flow is a push that hides the bar; the card scrolls in the tab).
- [ ] **Step 4: The walk.** Fresh install, `-titheSeedHabits habView`: tap a row (mark), tap it again
  (unmark), Add a habit → Add one → Done, Write your own → type 70 characters (the counter reads "0
  left", the field holds 60) → pick Finances → Add to your habits → the habits view lists it; Retake
  the values quiz → choose one category → Continue (FD-54) → Continue → Ambitious → Continue → "Six
  habits, proposed." → Swap the first row twice → Keep these → the habits view shows six; back → the
  Clarity card shows the rows and the count; `-titheTab clarNormal` after the seed → the card's
  rows are live. Captures of each state to `$DROP/build/shots/hab-walk-*.png`; describe each. Never
  drive Sign in with Apple; never touch money.
- [ ] **Step 5: Commit** `feat(redesign): Worthy Habits seeds (real rows), fourteen seeded captures, the live walk (plan 8 Task 2)`.

### Task 3: The hold proposal, suite, floor, ship check, report, registers

- [ ] **The proposal** `.planning/proposals/2026-09-14-habits-shield-hold.md` in
  `2026-09-13-fitness-debt-give-instead.md`'s shape (what it would do; the exact shipped calls; the
  apply sites with hunks; what is NOT proposed; to convert): `SessionPhase.bindingHold(until: Date)`
  (`Tithe/Models/SessionPhase.swift:11-56`, the three exhaustive switches named); in
  `tick(scheduledEnd:)` (`SessionService.swift:1509-1515`) the branch
  `if habitsBinding.isBound && habitsBinding.unmarkedTodayCount > 0 { phase = .bindingHold(until: scheduledEnd.addingTimeInterval(600)) } else { completeNaturally() }`
  through an injected `HabitsBindingReading` protocol (so the engine does not import the service);
  the ceiling: the bound session's schedule registered at `makeSchedule(durationMinutes: target + 10)`
  (`ShieldEnforcementService.swift:123-136`) so the extension's own `intervalDidEnd` is FD-5's
  lift, and the app's tick calls `completeNaturally()` at `until`; the lift: `completeNaturally()`
  when `unmarkedTodayCount == 0` and the member taps "Lift the shield"; "End now instead" →
  `requestEarlyExit()`; `RedesignTerminalFlow` arms: `.bindingHold` → `RedesignHabitsScreen(screen: .hold(marked:))`
  with live rows and `endNowAction`; `.completed` after a hold → `.lifted` with
  `liftedFigure = durationLabel(lastSessionDurationSeconds)`; the pins; the FD-17 dependency
  (`isBindingSchemaLive`); the `habHold` re-measurement (CONF-20). Register **FD-56** (convert the
  proposal) beside it.
- [ ] Full suite on `tithe-p3-sim` after an erase; floor 2254 → the total (`scripts/ship-check.sh:74`);
  ship check with defaults after `shutdown all` and an erase of the default iPhone 17
  (`EA1F7DA0-EAC3-40C8-B3C0-CEEEEFA70EEC`); counts from `xcresulttool`.
- [ ] `part2-plan8-report.md` (plan 7's sections): the 22-node table (fixture vs reference, seeded
  vs fixture, what the seeded shot shows; the bound family and the hold trio "fixture-only" with
  the reason and the FD); the walk; the Gap Audit disposition G1 to G23; rulings H1 to H15 and the
  mutants; suite, floor, ship check; commits; carried items with owners (FD-17's migration; FD-54,
  FD-55, FD-56; P-14, P-15; the reference debt; the Settings row to plan 9; the post-session
  handoff; the service's silence; the shipped one-way mark divergence).
- [ ] Registers: `.planning/FOUNDER-OPEN-DECISIONS.md` FD-54 (the quiz gate: the shipped 2–4 vs the
  node's ≥1; the lane follows the copy), FD-55 (what selects the paper ground), FD-56 (the shield
  hold proposal); STATUS: wired count 59 + 15 = **74 of 100** (the fourteen wireable nodes plus
  `habBind` reachable and drawn; `homeActiveBound` was counted in Home's eleven), "Sections left to
  wire" → Settings (6); the plan 8 sentence; "Eng, next" → Settings; `.continue-here.md` stamped;
  the SDD ledger and task reports archived under `.planning/redesign/part2-plan8-task-reports/`.
- [ ] Commit `docs(redesign): Part 2 plan 8 report (Worthy Habits), the shield-hold proposal, FD-54 to FD-56, P-14 and P-15, floor, status`.

## Self-review

- **Spec coverage.** `WORTHY_HABITS.md` §5.01–§5.08 → Tasks 0–2 (G1–G14); §6 → H10, the proposal
  (G15–G19); §7 navigation → H2 and the flow's `back()`; §7 state fields → `QuizViewModel`,
  `WorthyHabit`, `HabitCompletion`, `habitsBound` (inert); §7 screen states → H9, H12; §8.1 → the
  proposal's ceiling mechanism (FD-5's number, brought as code); §8.2–§8.4 recorded. Section
  acceptance (`09-worthy-habits.md:56-66`): the router reaches all 22 (unchanged); 58pt pills
  (unchanged); empty vs unreadable distinct (H9); `habQuizUnanswered` inert with the footnote (Task 0's
  gate); `habCustom` 60 chars, one category, inert until written (H8); no streak/badge/celebration
  (the existing pins run every task); bound sessions → the proposal; the ceiling number → brought.
- **Placeholder scan.** No TBD/TODO; every step names its code or its exact anchor.
- **Type consistency.** `RedesignHabitsContent`, `RedesignHabitRowContent`, `RedesignHabitsResolver`,
  `RedesignHabitsMapping`, `RedesignHabitsWrites`, `RedesignHabitsFlow.Entry/Step` are the names
  used in Tasks 0, 1, 2 and the pins; the closure names (`toggleChip`, `selectPace`, `swap`,
  `markHabit`, `toggleLibrary`, `customTextChanged`, `selectCustomCategory`, `markHabitAction`,
  `allHabitsAction`, `takeQuizAction`) match between the screens and the flow.
- **Money path and engine.** No task edits a money-path or engine file; the digest pin runs every
  task; the hold is a proposal.
- **Release.** No new flag site; the fixture route is byte-identical by `cmp` in Tasks 0, 1 and 2.

## Carried, not settled

FD-17 (the V4→V5 migration that makes `isBound()` live; six nodes wait on it), FD-54 (the quiz
gate), FD-55 (the paper ground), FD-56 (the shield-hold proposal; FD-5's number brought), P-14
(the proposal headline's four/six variants), P-15 (the singular tenure), the `habHold`
re-measurement (the reference is current, corrected 2026-09-14), the FD-11 residuals on `clarHabits`/`clarHabitsUnset`/`clarHabitsBound`/
`habBind`/`homeActiveBound`, the Settings "Worthy habits" row (plan 9), the post-session handoff
(`WORTHY_HABITS.md:310`), `HabitsService`'s silence (a publisher would let the card refresh without
a reload), the shipped card's one-way marking (H5 diverges under the flag only), the persona signal's
privacy posture (`:311`).
