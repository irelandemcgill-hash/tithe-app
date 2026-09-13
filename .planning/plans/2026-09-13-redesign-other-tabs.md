# Redesign Integration, Part 2, Plan 7: Other tabs (nine nodes)

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

This plan opens with the Gap Audit required of every plan from 2026-09-09
(`.planning/plans/_GAP-AUDIT-TEMPLATE.md`). The audit covers the three non-Home tabs end to end:
the member lands on Schedule, Clarity or Community from the shipped tab bar, each tab resolves one
of its states (normal, empty, permission, unreadable, quiet) from the shipped stores, the degraded
states carry one action each, and the normal states render the member's own schedules, record and
feed. Every gap maps to a task or to a carried item with an owner. Other tabs is not a founder hard
stop (C5 names Home and Session loop), so this plan ends in a report with a founder note. Nothing
merges past the open Session-loop packet regardless.

Written 2026-09-13 after plan 6 (Obligation) closed on the lane (its final-review fix wave landing at
the time of writing), suite 2205, floor 2205, ship check green. Two items plan 6's final review
carried to this plan's Task 0: the money-path digest tripwire (must-fix 23) and the shared push-chrome
modifier. The `profile` node belongs to the Settings plan (recon Phase 10), not here.

---

# Gap Audit: Other tabs

**Role and goal.** Principal UX and Systems Architect inspecting the redesign's Schedule, Clarity and
Community tabs (prototype nodes `schedNormal`, `schedEmpty`, `schedPerm`, `schedUnread`,
`clarNormal`, `clarEmpty`, `clarUnread`, `commNormal`, `commQuiet`; spec
`$DROP/_claude_code/screens/08-other-tabs.md`; `Flow - Other Tabs.dc.html`) against the shipped tabs,
end to end: the tab bar, each tab's state matrix, the degraded states' single actions, and the
normal states' data. Every "exists" or "missing" claim cites code or the prototype.

**The structural facts.** (1) The shipped tabs are three `NavigationStack` roots handed to
`TitheTabShell` (`Tithe/TitheApp.swift:550-593`: `ScheduleMonthView(isStoreUnreadable:)` `:570`,
`ClarityHomeView()` `:576`, `CommunityFeedView()` `:586`; the shell itself `Tithe/Design/
TitheTabShell.swift:30-36` takes five `@ViewBuilder` closures and owns the bar, its VoiceOver
names and the selection). Plan 4's ruling H2 keeps that bar under the flag; plan 6's Task 0 gave
the in-shell Home nodes `respectsBottomInset` so their bottom controls clear it. (2) The three
redesign screens are router-only and take ONE state each: `RedesignScheduleScreen(state:)`
(`Tithe/Screens/Redesign/ScheduleScreen.swift:26-32`, `normal | empty | permission | unreadable`),
`RedesignClarityScreen(state:focus:habitsState:)` (`ClarityScreen.swift:34-71`, `normal | empty |
unreadable`), `RedesignCommunityScreen(state:)` (`CommunityScreen.swift:30-36`, `normal | quiet`).
Their normal states read `Fixture` enums directly (`ScheduleScreen.swift:382-494`: days, events,
hour marks, agenda rows, agenda label and count; `ClarityScreen.swift:599-667`: bars, splits, stats,
standard fraction, insights, audit rows; `CommunityScreen.swift:222-263`: presence count, items) and
their chips are `Copy` literals (`ClarityScreen.swift:554-567`: "The record", "All time", "Time",
"186h 40m", "of your 50h standard", "84%"). Every node renders inside `TitheTabSurface`
(`Tithe/Components/Redesign/TabSurfaceBlocks.swift:40-60`), which draws its own `TitheTabBar` and
applies `.ignoresSafeArea()` to the whole surface, and the degraded states are one
`TitheDegradedBlock(headline:sub:action:anchor:tap:)` each (`:136-141`). (3) The shipped data:
Schedule reads `@Query [SchemaV4.FocusSchedule]` (`ScheduleMonthView.swift:47`; fields `dayOfWeek,
startTime, endTime, appSelectionData, redirectMethod, redirectAmount, isEnabled`, `SchemaV5.swift:
183-195`), resolves `unreadable > empty > normal` (`:131-143`) and treats a missing calendar
permission as a banner, not a state (`:122-126`, `:158-176`, ruling recorded; FD-9 rules the
redesign's full-screen takeover "stands as drawn"); the shipped board's empty CTA opens
`ScheduleEditorView` (`:389-404`, `:97-99`) and the banner's action opens system Settings
(`:490-493`). Clarity's shipped root is `ClarityHomeView` (`Tithe/Screens/AuditHistoryView.swift:
168-215`: the audit entry card, `DashboardHabitCard`, a patterns placeholder), not a record;
the record lives in `LedgerNarrative` (`Tithe/Models/LedgerNarrative.swift:24`, `compute(period:
sessions:records:selectedCharity:monthlyStandardHours:now:)` `:579`, `fetch` `:865`,
`fetchWeeklyRecap` `:887`; `focusSeconds` `:335`, `MonthlyStandard` `:200-280`, `Reclaimed`
`:114-140`), sessions in SwiftData `FocusSession` (`SchemaV4.swift:276`: `startedAt, endedAt,
durationSeconds, targetDurationSeconds, selectedAppNames, outcome, source`; NO per-session path),
the audit in `AuditResultStore().load()` (`Tithe/Services/AuditResultStore.swift:22`; `AuditResult`
`Tithe/Models/AuditResult.swift:11-47`: `selectedPlatforms, ratings, commitments, wants,
platformVerdicts, completedAt`), one pattern line in `PatternsEngine.weekdayPatternCopy()`
(`Tithe/Services/PatternsEngine.swift:114`, after a week of history `:45`), habits in
`HabitsService` (`Tithe/Services/HabitsService.swift:41-58`: `activeHabits()`,
`unmarkedTodayCount()`, `isBound()` false while the schema is inert `:93-100`). Community's shipped
feed is `CommunityFeedService` (`Tithe/Services/CommunityFeedService.swift:30-45, :93-125`:
`posts: [CommunityPost]` (Tithe-authored editorial pieces, bundled seeds when offline, `:183`),
`state: idle | loading | loaded | failed`, `practicingCount: Int?` from `CommunityPresence.
displayCount` `Tithe/Models/CommunityModels.swift:71-80`); pieces have `slug, title, body,
dayAnchor, order, publishedAt` (`:115-128`) and no author; the image is
`CommunityEditorial.imageName(for:)` and the line `excerpt(from:)` (`CommunityFeedView.swift:
232-262`). Member-written pieces (`SharedMoment`) are the parked V2 layer (`TitheApp.swift:580-585`).
(4) Cross-tab: `selectedTab` is `TitheApp`'s state (`:33`); Home's setup cover is Home's own
`showingSetup` (`HomeView.swift`), and the precedent for a cross-surface intent is the persisted
`pendingLedgerRouteKey` (`HomeView.swift:329`, consumed in `handlePhaseChange`).

**Sources.** As cited above, plus `TabSurfaceBlocks.swift:83-91` (`TitheTabSurfaceMetrics`: 874
frame, content region top 62, height = frame − top − bar), `TitheTabBar` (`Tithe/Components/
Redesign/`), `ScheduleOverviewRow.swift:50-67` (`ScheduleBoardCopy.scheduleName(dayName:startHour:)`,
`daysTimeLine`, `appsSummary`), `ScheduleBoardCalendar.weekdayName/daypart/sortedForOverview`,
`Integration/RedesignScheduleRowMapping.swift:76` (`timeRange(startHour:startMinute:durationMinutes:)`,
plan 3), `Integration/RedesignHomeMapping.swift:160-171` (`proseDuration`), `LedgerNarrative.
formatDuration`, `CopyBank.ScheduleStates.ruleLine(names:)` (`Tithe/Utilities/CopyBank.swift:1180+`),
`CalendarService` (`Tithe/Services/CalendarService.swift:74-206`: `requestCalendarAccess()`,
`enableCalendarSync()`, `hasGoogleSource()`, `authorizationStatusForEvents()`), `TitheApp.swift:481`
(the `.ephemeral` gate that keeps the TabView from rendering at all when the store is unreadable),
`TitheTests/OtherTabsPinTests.swift` (the section's sixteen pins), `TitheTests/RedesignFlagPinTests.
swift` (the bare-`#else` sweep over `Tithe/`), plan 6's `RedesignObligationFlowPinTests` (the inset
pin shape), plan 4's `HomeSeed` and plan 6's `ObligationSeed` (the seed precedents).

## 1 · Gap Audit Checklist

Severity: **blocks** (launch), **degrades**, **polish**. Owner: T0..T3 (this plan's tasks), FD
(founder decision, registered in Task 3), MF (`must-fix-before-c7.md`), D (designer draw).

| # | flow step | what exists (cite) | gap | severity | owner |
|---|---|---|---|---|---|
| G1 | The tab bar under the flag | shipped `TitheTabShell` stays (H2); the nodes draw their own bar inside `TitheTabSurface` (`:53-58`) and ignore every safe-area edge (`:60`) | in-shell, the drawn bar must hide and the surface must respect the bottom inset (plan 6 Task 0's defect class) | blocks | T0 (`showsTabBar`, `respectsBottomInset` on `TitheTabSurface`) |
| G2 | Schedule state resolution | shipped: `unreadable > empty > normal` (`ScheduleMonthView.swift:131-143`); permission is a banner (`:158-176`) | the redesign has four states; FD-9 rules the takeover stands as drawn, so the resolver adds `permission` between unreadable and empty, from the shipped fact `isCalendarPermissionMissing(syncEnabled:authorizationStatus:)` | — | T1 (pure resolver), ruling T2 |
| G3 | `schedUnread` live | `isStoreUnreadable: storeOutcome == .ephemeral` (`TitheApp.swift:570`), but the `.ephemeral` gate (`:481`) keeps the TabView from rendering at all | unreachable live, like `homeFailure` (FD-33's class); its "Try again" cannot re-open a store in-process | — | recorded; fixture-route only |
| G4 | `schedPerm` live | the shipped banner's action opens Settings (`:490-493`); `CalendarService.requestCalendarAccess()` (`:149`) is the request | the node's "Allow access": request when `.notDetermined`, else open Settings (the shipped banner's own fork) | — | T2 |
| G5 | `schedEmpty` | the node is the normal layout with no events and no rules row (`ScheduleScreen.swift:13-20`, `testScheduleEmptyOmitsTheRulesRow…`); the shipped empty board carries "Add a schedule" → `ScheduleEditorView` (`:389-404`) | the node draws no CTA; a member with no schedules has no way to add one under the flag except the shipped editor, which the node does not open | degrades | FD-45 (an add affordance; the spec's "filled CTA to set terms" is not in the node's copy) |
| G6 | `schedNormal` content | fixture week (days, events with `isShielded`/`isFree`, agenda rows with "Shielded"/"Shield this", "Google Calendar", "August", "Week" segment, `Rules` line) (`:382-494`); shipped data is weekly `FocusSchedule` rules only; calendar events are read by `CalendarService` for auto-start, never for display (FD-9's fact) | the week grid needs a content struct mapped from the member's schedules for the current week; calendar events ("Prep for review", "Lunch with Maya") have no display source; the source label ("Google Calendar") and the Week/Month segments and day taps are interactions the node draws | degrades | T1 (content + mapping), ruling T3, FD-46 (calendar events on the board), FD-47 (Month segment) |
| G7 | Rules line | shipped `ruleLineText` (`ScheduleMonthView.swift:536-548`: `CopyBank.ScheduleStates.ruleLine(names:)` over enabled schedules' names) | the node's `Copy.ruleLine` is a literal ("Morning routine, Deep work and Gym are shielded automatically, every week.") | — | T1 (parameter; the shipped sentence is the live value) |
| G8 | Clarity state resolution | shipped `ClarityHomeView` has no states; Home's own rules give `unreadable` (`ConsequenceStore().isUnreadable`) and `empty` (`ledgerNarrative.reclaimed.isEmpty`) (`HomeView.swift` inputs) | Clarity's resolver: unreadable (the ledger store, plus `storeOutcome == .ephemeral` which never reaches the tab) > empty (no session ever: `LedgerNarrative.fetch(period: .month)` and all-time both empty) > normal | — | T1 (pure resolver), ruling T4 |
| G9 | `clarEmpty` CTA "Start reclaiming" | Home's `beginSetupFlow` is Home's own (`showingSetup`); the cross-surface precedent is a persisted intent key (`pendingLedgerRouteKey`) | a cross-tab start needs `selectedTab = 0` plus an intent Home consumes on its next appear | degrades | T2 (ruling T5), a flag site in HomeView |
| G10 | `clarNormal` header figure and chips | literals: "186h 40m" / "reclaimed all time", "All time", "Time", "The record"; `showsStandardTrack(lens:scope:)` reads the literals (`ClarityScreen.swift:118`) | the chips are not interactive in the node (static text); the figure and caption come from `LedgerNarrative` all-time `focusSeconds`; the standard track shows only under Time + Month and the node's chips say All time, so the track is absent live unless the scope parameter says Month | — | T1 (parameters: `figure`, `figureCaption`, `scope`, `standardFraction`, `standardLabel`), ruling T6 |
| G11 | `clarNormal` bars | fixture seven weekday bars (`Fixture.bars`, 0 = blank track, pinned by `testClarityZeroDayIsABlankTrackNotAZeroBar`) | live: this week's `FocusSession.durationSeconds` summed per weekday (Sun..Sat) from `LedgerNarrative`'s own session fetch; the spec's "six-month bar row" is not what the node draws (recorded) | — | T1 |
| G12 | `clarNormal` splits | fixture hours per path (Future 54h / Fitness 41h / Philanthropy 31h) | `FocusSession` carries no path; the member has one path at a time (`onboardingState.selectedMethod`); hours per path cannot be derived | degrades | ruling T7 (module absent; FD-48) |
| G13 | `clarNormal` stats | fixture "6h 10m redirected this week" / "112h 40m reclaimed all time" | live: `fetchWeeklyRecap` (this week's focus) and all-time `focusSeconds` through `LedgerNarrative.formatDuration` | — | T1 |
| G14 | `clarNormal` insights | fixture three (line + sub); spec "one insight maximum, absent without meaningful data"; shipped `PatternsEngine.weekdayPatternCopy()` yields one line after a week (`:45`, `:114`) | one insight from the engine, `sub` absent (the engine has no second line); none → module absent | — | T1 (`insights: [Insight]`, `sub` optional), P-9 (the sub) |
| G15 | `clarNormal` audit rows and "Taken 12 July" | fixture rows Most vulnerable / Where it goes / What matters; `AuditResult` has `selectedPlatforms`, `wants`, `commitments`, `completedAt`, no timing | rows from the audit: "Where it goes" = platforms, "What matters" = wants; "Most vulnerable" has no source and is omitted; "Taken <date>" from `completedAt`; no audit → the card's rows absent and "Retake" reads as the entry ("Begin the Audit" is the shipped copy; the node has "Retake") | degrades | T1, FD-49 (the no-audit wording) |
| G16 | `clarNormal` habits card | `habitsState` parameter exists (`:68-71`); the card's rows read `HabitsFixture` (`:218-228`); count "2 of 5 today" is a literal | plan 7 wires the STATE (`unset` when `activeHabits()` is empty, `bound` when `isBound()`, else `chosen`) and the count ("N of M today" from `unmarkedTodayCount()`); the rows stay fixture until plan 8 (Worthy Habits) | — | T1, recorded residual |
| G17 | Community state resolution | shipped: `posts.isEmpty` after `.loaded` → the feed-empty line; bundled seeds make that rare (`:96-99`); `.failed` shows an error notice | quiet = loaded with no posts; normal otherwise; the failed state has no draw (the shipped notice is old chrome) | degrades | T1 (resolver), FD-50 (failed-feed draw) |
| G18 | `commNormal` items | fixture member pieces (photo, line, member name; `displayName(nil)` = "A member", pinned) | live pieces are Tithe-authored editorial with no author; "A member" would mislabel them | degrades | T1 (`byline` optional: nil omits the micro label), ruling T8, FD-51 |
| G19 | `commNormal` presence | `practicingCount: Int?` (nil = hide) | the node always draws the figure; nil → the presence block absent | — | T1 |
| G20 | `commNormal` share | the node draws "Show where yours went." / "Share" with no action (`CommunityScreen.swift:190-195`); the shipped V1 feed has no share control in the tab (the moments layer is parked) | a dead control | degrades | FD-52 (draw or hide; not wired) |
| G21 | Reaching the sub-screens | shipped Schedule pushes the editor and a day; shipped Clarity presents `AuditRetakeView` on "Begin the Audit"; Community pushes `CommunityPieceReaderView` on a piece | the nodes draw agenda rows, audit "Retake", and piece cells; only Clarity's "Retake" → `AuditRetakeView` and a piece cell → the reader are wired (shipped surfaces); agenda row taps are not (FD-47's class) | degrades | T2, FD-47 |
| G22 | Seeds and captures | `HomeSeed`/`ObligationSeed` precedents; `TITHE_SESSION_PHASE` walks the gates; the `.ephemeral` store cannot be seeded | `-titheSeedTab <node>` seeds schedules (SwiftData), sessions, the audit result, the feed (bundled seeds) and the presence count; in-shell captures under FD-33's gate through the tab seed mode (drawn bar) | — | T2 |
| G23 | Plan 6's carries | must-fix 23 (no money-path tripwire); the three push flows carry the same iOS 26 chrome | the digest pin and one `.titheRedesignPush()` modifier | — | T0 |

**Copy PROPOSED for the founder (not settled; captured values are the fixture strings):**
P-9 the insight's second line when the engine gives one line only (the sub is omitted, or the
prototype's pattern "N of M …" if a count exists); P-10 the agenda label as "Wednesday 12" for the
selected day (weekday name and day number, the fixture's own shape); P-11 the habits count "N of
M today" (the fixture's grammar generalised); P-12 "Taken 12 July" as "Taken d MMMM" for the
audit's `completedAt`.

## 2 · Interaction models

### 2.1 The seams (rulings T1, T2, T4, T5, T8)

Each tab root's CONTENT swaps under the flag inside the shipped `NavigationStack` and the shipped
`TitheTabShell`, exactly as cover 1 and Home did: `TitheApp.swift`'s three closures gain an
`#if REDESIGN_ENABLED` branch rendering `RedesignScheduleTab`, `RedesignClarityTab`,
`RedesignCommunityTab` (`Integration/`), each a container that reads the shipped stores, resolves
its state through a pure resolver, and renders the node with `showsTabBar: false,
respectsBottomInset: true`. Every site carries a bare `#else`.

```mermaid
sequenceDiagram
    participant M as Member
    participant S as TitheTabShell (shipped bar)
    participant T as Redesign tab containers (Integration/)
    participant D as Shipped stores (unchanged)
    M->>S: Schedule tab
    S->>T: RedesignScheduleTab
    T->>D: @Query FocusSchedule, CalendarService status, storeOutcome
    T->>T: RedesignScheduleResolver.resolve(unreadable, permissionMissing, schedules.isEmpty)
    T-->>M: schedNormal | schedEmpty | schedPerm (schedUnread never reaches the tab)
    M->>T: Allow access (schedPerm)
    T->>D: CalendarService.requestCalendarAccess() | openSystemSettings
    M->>S: Clarity tab
    S->>T: RedesignClarityTab
    T->>D: LedgerNarrative.fetch(.month), all-time fetch, AuditResultStore, PatternsEngine, HabitsService
    T-->>M: clarNormal | clarEmpty | clarUnread
    M->>T: Start reclaiming (clarEmpty)
    T->>S: selectedTab = 0; UserDefaults "dashboard.pendingSetupIntent" = true
    S->>T: HomeView.onAppear consumes the intent → beginSetupFlow()
    M->>S: Community tab
    S->>T: RedesignCommunityTab
    T->>D: CommunityFeedService.load()
    T-->>M: commNormal (editorial pieces, no byline) | commQuiet
    M->>T: a piece
    T->>S: push CommunityPieceReaderView (shipped)
```

### 2.2 The state machines (pure resolvers)

```mermaid
stateDiagram-v2
    state "Schedule (RedesignScheduleResolver)" as S {
        [*] --> unreadable: storeOutcome == .ephemeral (never reaches the tab)
        [*] --> permission: isCalendarPermissionMissing (FD-9, the takeover stands)
        [*] --> empty: no enabled schedules
        [*] --> normal: otherwise
    }
    state "Clarity (RedesignClarityResolver)" as C {
        [*] --> unreadable: ledger store unreadable
        [*] --> empty: no session ever
        [*] --> normal: otherwise
    }
    state "Community (RedesignCommunityResolver)" as K {
        [*] --> quiet: loaded and posts empty
        [*] --> normal: posts present (loading shows normal with an empty list until load)
    }
```

### 2.3 What is asynchronous

`CommunityFeedService.load()` (shipped, awaited in `.task` as the shipped view does) and
`CalendarService.requestCalendarAccess()` (shipped). No new timer, store or network call.

## 3 · Component and state specification

Parameters only, non-visual, defaulted to the fixtures (plans 4 to 6 precedent). No new screen.

| screen / primitive | added parameter | default | live source |
|---|---|---|---|
| `TitheTabSurface` | `showsTabBar: Bool`, `respectsBottomInset: Bool` | `true`, `false` | `false`, `true` in-shell |
| `RedesignScheduleScreen` | `content: RedesignScheduleContent` (month, source, days, selectedDay, events, agendaLabel, agendaRows, agendaCount, ruleLine?) | `.fixture` (the `Fixture` values) | `RedesignScheduleMapping.content(schedules:now:calendar:)` |
| `RedesignScheduleScreen` | `permissionAction`, `retryAction: () -> Void` | `{}` | request/open Settings; no-op (unreachable) |
| `RedesignClarityScreen` | `content: RedesignClarityContent` (figure, figureCaption, scope, lens, bars, splits (may be empty), stats, standardFraction?, standardLabel?, insights, auditRows, auditTaken?, habitsCount) | `.fixture` | `RedesignClarityMapping.content(...)` |
| `RedesignClarityScreen` | `emptyAction`, `retryAction`, `retakeAuditAction` | `{}` | the intent; refresh; `AuditRetakeView` |
| `RedesignCommunityScreen` | `content: RedesignCommunityContent` (presenceCount?, items with optional `byline`) | `.fixture` | `RedesignCommunityMapping.content(posts:presence:)` |
| `RedesignCommunityScreen` | `openItem: (String) -> Void` | `{ _ in }` | push the reader |

**Tokens.** None new. **Interaction rules.** Day-strip taps change `selectedDay` (a `@State` in the
container, re-mapping the agenda); the Week/Month segments stay drawn, Month inert (FD-47); agenda
row taps inert (FD-47); pushes fade.

---

## Global Constraints

1. **Money-path hard gate.** No file in `Tithe/Services/{Settlement,Consequence}Service.swift`,
   `ConsequenceStore.swift`, `ObligationPolicy.swift`, `ObligationSurface.swift`,
   `DonationService.swift`, `LinkedAccountStore.swift`, `Tithe/Views/FitnessExitDecisionView.swift`,
   `Tithe/Models/ConsequenceRecord.swift` changes; Task 0's digest pin proves it from then on.
2. **No Release behaviour change.** Every `TitheApp`/`HomeView` line under `#if REDESIGN_ENABLED`
   with a bare `#else`; seeds `#if DEBUG`; fixture captures byte-identical.
3. **Copy is FINAL.** P-9 to P-12 are PROPOSED; no other member-facing string is added; the
   editorial pieces render with no byline rather than a new label (ruling T8).
4. **Shipped views stay compiled**: `ScheduleMonthView`, `ClarityHomeView`, `CommunityFeedView`,
   `ScheduleEditorView`, `AuditRetakeView`, `CommunityPieceReaderView` untouched.
5. **Captures.** Fixture vs seeded through the real tab under FD-33's in-shell gate for every
   node; `schedUnread` fixture-route only (G3); compare.mjs recorded.
6. **Tests.** Every task that changes a Redesign screen file runs `OtherTabsPinTests`,
   `HomeCopyPinTests` and `ObligationScreensPinTests` with its focused classes (plan 6's rule).
   Named mutants per pin; floor from 2205; ship check with defaults after the erases.
7. **Restricted git.** No push, reset, checkout of paths, stash or clean. Commits end with
   `Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>`.

## Rulings (controller, founder can reverse)

- **T1 — Tab-root content swaps** inside the shipped shell and stacks; the bar is the shipped one.
- **T2 — Schedule resolves `permission` as a state** (FD-9: the takeover stands as drawn), placed
  between unreadable and empty; the shipped banner rule supplies the fact.
- **T3 — The week grid shows the member's schedules only.** Events = enabled `FocusSchedule`s on
  their weekday in the current week (title `ScheduleBoardCopy.scheduleName`, start/end from the
  times, `isShielded` true); no calendar events (FD-46); the source label = "Calendar" only when
  calendar sync is enabled, else absent; the Month segment inert (FD-47).
- **T4 — Clarity resolves from the ledger and the sessions**: unreadable when
  `ConsequenceStore().isUnreadable`, empty when no session has ever ended, else normal.
- **T5 — Cross-tab start** = `selectedTab = 0` plus `UserDefaults.standard.set(true, forKey:
  "dashboard.pendingSetupIntent")`, consumed by `HomeView` on appear under the flag
  (`beginSetupFlow()`), the `pendingLedgerRouteKey` shape.
- **T6 — Chips are static**: scope "All time", lens "Time" as the node draws them; the figure is
  all-time focus; the standard track is absent (Time + Month only) and its parameters exist for
  the founder's alternative (a Month scope).
- **T7 — Splits absent** (no per-path hours exist), FD-48; the module disappears.
- **T8 — Editorial pieces carry no byline**; `byline == nil` omits the micro label (FD-51 asks
  for the label).
- **T9 — Seeds feed inputs, never strings**: `-titheSeedTab <node>` seeds schedules, sessions, the
  audit, the feed's bundled pieces and a presence count; in-shell captures through the tab seed
  mode (drawn bar).

## File structure

| file | change |
|---|---|
| `Tithe/Components/Redesign/TabSurfaceBlocks.swift` | `TitheTabSurface.showsTabBar`, `.respectsBottomInset` |
| `Tithe/Components/Redesign/RedesignPushChrome.swift` | NEW: `.titheRedesignPush()` (the three plan 6 flows adopt it) |
| `TitheTests/MoneyPathDigestPinTests.swift` | NEW: SHA-256 digests of the nine money-path files pinned (`scratchpad/lane-tools/money-path-digest.sh` prints them) |
| `Integration/RedesignScheduleMapping.swift`, `RedesignClarityMapping.swift`, `RedesignCommunityMapping.swift` | NEW: content structs, resolvers, pure mapping |
| `Integration/RedesignScheduleTab.swift`, `RedesignClarityTab.swift`, `RedesignCommunityTab.swift` | NEW: the containers |
| `Tithe/Screens/Redesign/ScheduleScreen.swift`, `ClarityScreen.swift`, `CommunityScreen.swift` | content and action parameters, fixture defaults |
| `Tithe/TitheApp.swift` | three flag sites in the tab closures |
| `Tithe/Screens/Home/HomeView.swift` | the intent consumer (one flag site, count 17 → 18) |
| `Tithe/Debug/TabSeed.swift` | NEW, `#if DEBUG` |
| `TitheTests/RedesignTabsMappingTests.swift`, `RedesignTabsFlowPinTests.swift` | NEW |
| `.planning/redesign/part2-plan7-report.md`, registers, `scripts/ship-check.sh` | Task 3 |

### Task 0: Prerequisites (must-fix 23, the push chrome, the tab surface in-shell)

**Files:** Create `TitheTests/MoneyPathDigestPinTests.swift`, `scratchpad/lane-tools/money-path-digest.sh`,
`Tithe/Components/Redesign/RedesignPushChrome.swift`. Modify `TabSurfaceBlocks.swift:40-60`, the three
plan 6 flows (`RedesignFulfillFlow`, `RedesignLedgerFlow`, `RedesignDebtSettleFlow`: replace the two
`.toolbar(.hidden, …)` lines with `.titheRedesignPush()`), `TitheTests/RedesignObligationFlowPinTests.swift`.

- [ ] **Step 1: Write the failing tests.**

```swift
final class MoneyPathDigestPinTests: XCTestCase {
    /// SHA-256 of each money-path file at the lane head that last changed it with the founder's word.
    /// Updated only in a commit whose message says why (the Engineering Method's tripwire).
    static let pinned: [String: String] = [
        "Tithe/Services/SettlementService.swift": "<digest>",
        "Tithe/Services/ConsequenceService.swift": "<digest>",
        "Tithe/Services/ConsequenceStore.swift": "<digest>",
        "Tithe/Services/ObligationPolicy.swift": "<digest>",
        "Tithe/Services/ObligationSurface.swift": "<digest>",
        "Tithe/Services/DonationService.swift": "<digest>",
        "Tithe/Services/LinkedAccountStore.swift": "<digest>",
        "Tithe/Views/FitnessExitDecisionView.swift": "<digest>",
        "Tithe/Models/ConsequenceRecord.swift": "<digest>",
    ]
    func test_everyMoneyPathFileMatchesItsPinnedDigest() throws {
        for (path, expected) in Self.pinned {
            let data = Data(try RedesignSourceScan.sourceFile(path).utf8)
            let digest = SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
            XCTAssertEqual(digest, expected, "\(path) changed; a money-path edit needs the founder's word and a new pin in the same commit")
        }
    }
}
```

  (`import CryptoKit`; the digests come from `money-path-digest.sh`: `shasum -a 256` over the nine
  paths from the repo root, printed as the Swift dictionary.) And in `RedesignObligationFlowPinTests`:

```swift
func test_theThreePushesShareOneChromeModifier() throws {
    for file in ["RedesignFulfillFlow", "RedesignLedgerFlow", "RedesignDebtSettleFlow"] {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/Integration/\(file).swift"))
        XCTAssertTrue(code.contains(".titheRedesignPush()"), "\(file) uses the shared push chrome")
        XCTAssertFalse(code.contains(".toolbar(.hidden, for: .tabBar)"), "\(file) no longer hand-rolls the chrome")
    }
}
func test_theTabSurfaceConditionsItsBarAndItsSafeAreaForTheShell() throws {
    let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Components/Redesign/TabSurfaceBlocks.swift"))
    XCTAssertTrue(code.contains("var showsTabBar: Bool = true"))
    XCTAssertTrue(code.contains("var respectsBottomInset: Bool = false"))
    XCTAssertTrue(code.contains("if showsTabBar {"))
    XCTAssertTrue(code.contains("respectsBottomInset ? [.top, .horizontal] : .all"))
}
```

- [ ] **Step 2: Run, expect FAIL** (missing digests/modifier/parameters).
- [ ] **Step 3: Implement.** `money-path-digest.sh` prints the dictionary; paste it. `RedesignPushChrome.swift`:

```swift
extension View {
    /// The chrome every redesign push off Home applies under the shipped NavigationStack on iOS 26:
    /// the floating tab bar does not auto-hide on push and the stack draws a second back control.
    func titheRedesignPush() -> some View {
        self.toolbar(.hidden, for: .tabBar).toolbar(.hidden, for: .navigationBar)
    }
}
```

  `TitheTabSurface`: `var showsTabBar: Bool = true`, `var respectsBottomInset: Bool = false`; the bar
  inside `if showsTabBar { … }`; the content frame `height: respectsBottomInset ? nil :
  Metrics.contentRegionHeight` with `.clipped()` on the fixture branch only; the outer
  `.ignoresSafeArea(edges: respectsBottomInset ? [.top, .horizontal] : .all)`.
- [ ] **Step 4: Run, expect PASS**; fixture identity: `-titheScreen schedNormal`, `clarNormal`,
  `commNormal`, `fulfill`, `ledger`, `obDebtSettle` before/after `cmp` byte-identical.
- [ ] **Step 5: Mutants.** (a) change one byte in `ObligationPolicy.swift` (a comment): the digest
  pin fails on that path; restore by inverse edit. (b) put a `.toolbar(.hidden, for: .tabBar)` back
  in one flow: the chrome pin fails. (c) drop `if showsTabBar`: the surface pin fails.
- [ ] **Step 6: Commit** `chore(redesign): plan 7 Task 0: money-path digest tripwire (must-fix 23), shared push chrome, the tab surface in-shell`.

### Task 1: Content structs, resolvers, mapping, parameters, tests

**Files:** Create the three `Integration/Redesign*Mapping.swift` files and
`TitheTests/RedesignTabsMappingTests.swift`. Modify the three screen files (parameters with fixture
defaults), `OtherTabsPinTests` if a default's home moves.

**Interfaces (produced):**

```swift
struct RedesignScheduleContent: Equatable {
    struct Day: Equatable { let letter: String; let number: String }
    struct Event: Identifiable, Equatable { let id: String; let day: Int; let start: Double; let end: Double; let title: String; let isShielded: Bool; var isFree: Bool = false }
    struct AgendaRow: Identifiable, Equatable { let id: String; let title: String; let time: String; let state: String; let isShielded: Bool }
    let month: String; let source: String; let days: [Day]; let selectedDay: Int; let events: [Event]
    let agendaLabel: String; let agendaRows: [AgendaRow]; let agendaCount: String; let ruleLine: String?
    static let fixture: RedesignScheduleContent   // exactly RedesignScheduleScreen.Fixture's values
}
enum RedesignScheduleResolver { static func resolve(isStoreUnreadable: Bool, isCalendarPermissionMissing: Bool, hasEnabledSchedules: Bool) -> RedesignScheduleScreen.State }
enum RedesignScheduleMapping {
    struct ScheduleInput: Equatable { let dayOfWeek: Int; let startHour: Int; let startMinute: Int; let endHour: Int; let endMinute: Int; let isEnabled: Bool }
    static func content(schedules: [ScheduleInput], now: Date, selectedDay: Int?, calendarSyncEnabled: Bool, calendar: Calendar = .current, locale: Locale = .current) -> RedesignScheduleContent
    static func days(ofWeekContaining now: Date, calendar: Calendar, locale: Locale) -> [RedesignScheduleContent.Day]   // Mon..Sun letters + day numbers
    static func agendaLabel(for date: Date, locale: Locale) -> String   // "Wednesday 12" (P-10)
    static func agendaCount(rows: [RedesignScheduleContent.AgendaRow]) -> String   // "2 of 2 shielded"
}
struct RedesignClarityContent: Equatable { /* figure, figureCaption, scope, lens, bars: [(height: CGFloat, day: String)], splits, stats, standardFraction: CGFloat?, standardLabel: String?, insights: [(line: String, sub: String?)], auditRows: [(key: String, value: String)], auditTaken: String?, habitsCount: String; static let fixture */ }
enum RedesignClarityResolver { static func resolve(isLedgerUnreadable: Bool, hasAnySession: Bool) -> RedesignClarityScreen.State }
enum RedesignClarityMapping {
    static func bars(sessionSeconds byWeekday: [Int], maxHeight: CGFloat = 88) -> [RedesignClarityContent.Bar]   // 0 → height 0 (blank track)
    static func figure(allTimeFocusSeconds: Int) -> String   // LedgerNarrative.formatDuration
    static func stats(weekFocusSeconds: Int, allTimeFocusSeconds: Int) -> [RedesignClarityContent.Stat]
    static func insights(patternLine: String?) -> [RedesignClarityContent.Insight]
    static func auditRows(platforms: [String], wants: [String]) -> [RedesignClarityContent.AuditRow]
    static func auditTaken(completedAt: Date?, locale: Locale) -> String?   // "Taken 12 July" (P-12)
    static func habitsCount(total: Int, unmarkedToday: Int) -> String   // "2 of 5 today" (P-11)
    static func habitsState(activeCount: Int, isBound: Bool) -> RedesignClarityScreen.HabitsState
}
struct RedesignCommunityContent: Equatable { struct Item: Identifiable, Equatable { let id: String; let asset: String; let alt: String; let height: CGFloat; let line: String; let byline: String? }; let presenceCount: String?; let items: [Item]; static let fixture }
enum RedesignCommunityResolver { static func resolve(isLoaded: Bool, postCount: Int) -> RedesignCommunityScreen.State }
enum RedesignCommunityMapping { static func items(posts: [(slug: String, title: String, body: String)], assetExists: (String) -> Bool) -> [RedesignCommunityContent.Item]; static func presence(_ count: Int?) -> String? }
```

- [ ] **Step 1: Write the failing tests** (one per fixture value and edge): the three `fixture`
  statics equal the screens' `Fixture` values field for field; `RedesignScheduleResolver`'s four
  outcomes and their precedence (unreadable beats permission beats empty); `content(schedules:)`
  for two schedules (Mon 6:30–7:30, Wed 9:30–11:30) with `now` = a Wednesday: seven days with the
  right numbers, two events, the Wednesday agenda "Wednesday 12"-shaped label, rows with "Shielded",
  count "1 of 1 shielded", `ruleLine` from `CopyBank.ScheduleStates.ruleLine(names:)`; `source`
  "Calendar" only when sync is enabled; `RedesignClarityResolver` three outcomes; `bars` with a zero
  day producing height 0; `figure(0)` "0m"; `insights(nil)` empty; `auditRows` omits empty lists;
  `auditTaken(nil)` nil; `habitsCount(5, 3)` "2 of 5 today"; `habitsState(0, false)` `.unset`,
  `(3, true)` `.bound`, `(3, false)` `.chosen`; `RedesignCommunityResolver(true, 0)` `.quiet`,
  `(false, 0)` `.normal`; `items` map `community-<slug>` when the asset exists else the fixture's
  fallback asset name, `byline` nil; `presence(nil)` nil, `presence(3)` "3".
- [ ] **Step 2: Run, expect FAIL.**
- [ ] **Step 3: Implement** the structs, resolvers, mappings; add `content:` and the action
  parameters to the three screens with `.fixture` defaults; the screens' bodies read `content.*`
  where they read `Fixture.*` today, `content.ruleLine` in place of `Copy.ruleLine`, the chips from
  `content.scope`/`content.lens`, `Copy.figure`/`figureCaption` from content, `habitsCount` from
  content, the byline `if let byline = item.byline { TitheMicroLabel(byline, …) }`.
- [ ] **Step 4: Run, expect PASS**; `OtherTabsPinTests`, `HomeCopyPinTests`, `ObligationScreensPinTests`
  green; fixture `cmp` for all nine nodes byte-identical before/after.
- [ ] **Step 5: Mutants:** (a) the resolver returns `.empty` before `.permission`; (b) `bars` maps
  0 to a 1pt bar; (c) `agendaCount` counts all rows as shielded; (d) `habitsState(0, false)` returns
  `.chosen`; (e) `items` sets a byline. Each fails exactly its test.
- [ ] **Step 6: Commit** `feat(redesign): Other tabs content, resolvers and mapping; the three screens' parameters (plan 7 Task 1)`.

### Task 2: The tab containers, the seams, the intent, the seeds, the captures

**Files:** Create the three `Integration/Redesign*Tab.swift`, `Tithe/Debug/TabSeed.swift`,
`TitheTests/RedesignTabsFlowPinTests.swift`, `scratchpad/lane-tools/capture-tabs.sh`. Modify
`TitheApp.swift` (three sites), `HomeView.swift` (the intent consumer, count 17 → 18),
`RedesignHomeFlowPinTests`.

- [ ] **Step 1: Write the failing pins:** the three `TitheApp` sites each have a bare `#else`
  (the house sweep) and the `TitheApp` flag-site count moves from its current value to +3 (measure
  first); `HomeView` 18; `RedesignScheduleTab` names no editor or EventKit write (`ScheduleEditorView`
  is reachable only through the shipped board); `RedesignClarityTab` consumes only the listed reads;
  the intent key `"dashboard.pendingSetupIntent"` is written in the clarity container and read in
  `HomeView` under the flag; `TabSeed.node(arguments:)` resolves the nine names; the containers pass
  `showsTabBar: false, respectsBottomInset: true`; the community container calls
  `feedService.load()` in `.task` and pushes `CommunityPieceReaderView` on `openItem`.
- [ ] **Step 2: Run, expect FAIL.**
- [ ] **Step 3: The containers.** `RedesignScheduleTab`: `@Query var schedules`, `@EnvironmentObject
  calendarService`, `@State selectedDay: Int?`; state = `RedesignScheduleResolver.resolve(
  isStoreUnreadable: storeOutcome == .ephemeral (passed in), isCalendarPermissionMissing:
  ScheduleMonthView.isCalendarPermissionMissing(syncEnabled:authorizationStatus:), hasEnabledSchedules:
  schedules.contains(where: \.isEnabled))`; content from the mapping; `permissionAction`: if
  `EKEventStore.authorizationStatus(for: .event) == .notDetermined` → `Task { _ = await
  calendarService.requestCalendarAccess() }` else `UIApplication.shared.open(settings URL)` (the
  shipped banner's two arms). `RedesignClarityTab`: reads `LedgerNarrative.fetch(period: .month)`
  and an all-time narrative, `AuditResultStore().load()`, `PatternsEngine(...).weekdayPatternCopy()`,
  `HabitsService`; `emptyAction` sets the intent and `selectedTab = 0` (the tab binding passed in);
  `retakeAuditAction` presents `AuditRetakeView` (the shipped cover); `retryAction` re-reads.
  `RedesignCommunityTab`: `@StateObject feedService = CommunityFeedService()`, `.task { await
  feedService.load() }`, state from the resolver, items from the mapping (asset existence via
  `UIImage(named:) != nil`), `openItem` → `navigationDestination(item:)` with the shipped reader.
  `TitheApp`: the three sites. `HomeView`: under the flag, on appear consume the intent
  (`UserDefaults.standard.bool(forKey:)`, remove, `beginSetupFlow()`), bare `#else`.
- [ ] **Step 4: Seeds.** `TabSeed` (`#if DEBUG`): `-titheSeedTab schedNormal` inserts the two
  schedules of Task 1's test into the model context on first appear; `schedEmpty` none; `schedPerm`
  sets calendar sync enabled with the authorization status faked through the existing
  `CalendarService` seam if one exists (else record as fixture-route only); `clarNormal` inserts
  sessions across the week and an audit result; `clarEmpty` none; `clarUnread` = the corrupt ledger
  blob (plan 4's `corrupt_ledger` script step); `commNormal` = the bundled seeds with presence 3
  through a `-titheSeedTabPresence 3` argument read by the container; `commQuiet` = an empty
  bundle path argument. The tab seed mode renders the node with the drawn bar
  (`showsTabBar: true`, `.toolbar(.hidden, for: .tabBar)`), plan 4's H6 shape.
- [ ] **Step 5: Captures.** `capture-tabs.sh` in the plan 4 shape: fixture vs seeded per node,
  `cmp` or `plan4-pairdiff.mjs` under FD-33's gate; `-live` captures where a shipped seam reaches
  the state; compare.mjs against the references; `schedUnread` fixture-route only.
- [ ] **Step 6: Run every pin, expect PASS**; mutants: (a) drop one `#else`; (b) the intent key
  misspelled in Home; (c) the permission action always opens Settings; (d) a seed name dropped.
- [ ] **Step 7: Commit** `feat(redesign): Other tabs behind the flag: the three tab containers, the cross-tab start intent, seeds, captures (plan 7 Task 2)`.

### Task 3: Suite, floor, ship check, report, registers

- [ ] Full suite on `tithe-p3-sim` after an erase; floor 2205 → the total; ship check with defaults
  after `shutdown all` and an erase of the default iPhone 17.
- [ ] `part2-plan7-report.md` (plan 6's sections), the SDD ledger and task reports archived;
  FD-45 to FD-52 registered; must-fix 23 closed (Task 0); STATUS: 59 of 100 wired, Other tabs
  removed from the sections left, Worthy Habits next; `.continue-here.md`.
- [ ] Commit `docs(redesign): Part 2 plan 7 report (Other tabs), FD-45 to FD-52, floor, status`.

## Self-review

- Every G row maps to a task, a ruling with a registered FD, or "recorded". The one "blocks" row
  (G1) is Task 0.
- No money-path file changes; Task 0's digest pin is the tripwire from here on.
- Release unchanged: three `TitheApp` sites and one `HomeView` site with bare `#else`; `TabSeed`
  `#if DEBUG`; every screen parameter defaults to its fixture.
- Copy: P-9 to P-12 proposed; the byline is omitted, not invented.
- Types: `RedesignScheduleContent` / `RedesignClarityContent` / `RedesignCommunityContent` are the
  names the screens, mappings, seeds and tests share; the resolvers return the screens' own `State`.

## Carried, not settled

FD-45 (an add-schedule affordance on the empty board), FD-46 (calendar events on the week grid),
FD-47 (the Month segment and agenda row taps), FD-48 (the splits module), FD-49 (the audit card
with no audit taken), FD-50 (a failed-feed draw), FD-51 (the byline for editorial pieces), FD-52
(the community share control), the Clarity habits rows (plan 8), `schedUnread` (fixture-route only),
FD-9's rescope facts (on file).
