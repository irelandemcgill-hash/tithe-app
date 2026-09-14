# Part 2 plan 7 report: Other tabs (nine nodes)

Plan: `.planning/plans/2026-09-13-redesign-other-tabs.md`. Branch `redesign-2026-09`, checkout
`~/Tithe`. Start HEAD `46204a7` (plan 6 closed, floor 2207). Ledger and task reports:
`part2-plan7-task-reports/`. Other tabs is not a founder hard stop (C5 names only Home and the
Session loop); this plan ends in a report with a founder note, not a review packet — nothing
merges past the open Session-loop packet regardless.

## 1. Outcome

All nine Other-tabs nodes are wired behind `REDESIGN_ENABLED` as CONTENT swaps inside the three
shipped `NavigationStack` roots and the shipped `TitheTabShell` (ruling T1): `TitheApp.swift:573-579`
(Schedule), `:586-590` (Clarity), `:600-604` (Community), each with a bare `#else` holding the
shipped root (`ScheduleMonthView(isStoreUnreadable:)`, `ClarityHomeView()`, `CommunityFeedView()`).
The three containers live in `Tithe/Screens/Redesign/Integration/` — `RedesignScheduleTab.swift`,
`RedesignClarityTab.swift`, `RedesignCommunityTab.swift` — and each reads the shipped stores,
resolves one state through a pure resolver, and renders the node with `showsTabBar: false,
respectsBottomInset: true` (`RedesignClarityTab.swift:76-78` and its two siblings, pinned arm by
arm by `RedesignTabsFlowPinTests.test_everyContainerRendersItsNodeInShellWithTheShippedBar`).

The money path is untouched, and from this plan on that is a **test**, not a human step:
must-fix 23 is closed by `TitheTests/MoneyPathDigestPinTests.swift:1-40`
(`test_everyMoneyPathFileMatchesItsPinnedDigest`, SHA-256 over the nine money-path files, green in
the full suite). The three plan 6 push flows now share one chrome modifier
(`Tithe/Components/Redesign/RedesignPushChrome.swift`, `.titheRedesignPush()`), closing the item
plan 6's final review carried here.

**Suite and floor.** The full iOS suite at this plan's final tree: **2251 total, 2247 passed, 4
skipped, 0 failed** (§6). `MIN_IOS_TESTS` 2207 → 2251. Ship check PASS with the script's defaults
on an erased `iPhone 17`.

**Captures.** Three of the eight capturable nodes are byte-identical seeded-vs-fixture through the
real tab (`schedPerm`, `clarEmpty`, `clarUnread`); the other five differ by exactly the live
content that replaces fixture content, node by node (§2). `schedUnread` is fixture-route only (G3:
the `.ephemeral` gate at `TitheApp.swift:481` blocks the whole TabView before the tab can render —
not faked). Against the drop references all nine fixture shots are inside FD-11's thresholds
(0.92% to 2.15%); eight carry FD-11 band-attribution debt that pre-dates this plan — the fixture
route is provably unchanged here (three byte-identical fixture↔seeded pairs re-measured after every
source change, Task 2 fix round 1).

**One new live walk for this report** (§3): the retake cover, which had never been exercised on a
device, opens from the audit card and dismisses back onto it — and the audit card itself, which
Task 2 reported as below the fold, is reachable by scroll on the live route.

## 2. Nine-node table

Fixture = `-titheScreen <node>`. Seeded = `-titheSeedTab <node>` (the REAL container in the shipped
shell, node's own bar drawn, plan 4's H6 shape). Numbers from Task 2's report §4 and its fix-round
re-capture table; shots in
`scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app/build/shots/`.

| node | route / seam | fixture vs reference | seeded vs fixture | what the seeded shot shows |
|---|---|---|---|---|
| `schedNormal` | `RedesignScheduleTab`, `@Query FocusSchedule` → `RedesignScheduleResolver` → `RedesignScheduleMapping.content` (rulings T2, T3) | 1.49% ✓ | 19.905% differ | The real board: "Schedule September", the real week strip (Sept 14–20, Monday ringed), the two seeded rules as shielded blocks (Mon 6:30a, Wed 9:30a), agenda "MONDAY 14 / 1 of 1 shielded", the row "Monday morning · 6:30 AM – 7:30 AM · SHIELDED", and the live rules line naming both. Every differing pixel is live content where the fixture had fixture content. |
| `schedEmpty` | same container, `hasEnabledSchedules == false` | 0.92% ✓ | 8.552% differ | The same real week, empty grid, "MONDAY 14", "Nothing scheduled.", **no rules row** and no count — the node's own acceptance line, live. |
| `schedPerm` | same container, the shipped permission fact (`ScheduleMonthView.isCalendarPermissionMissing`); FD-9's takeover stands as drawn | 1.18% ✓ | **byte-identical** | The takeover: "Calendar access is off." + "Allow access", the CTA clear of the drawn bar. |
| `schedUnread` | unreachable live (G3) — the `.ephemeral` gate (`TitheApp.swift:481`) blocks the shell before the tab renders | 1.76% ✓ | N/A (G3) | Fixture route only, recorded in `capture-tabs.sh` rather than faked. |
| `clarNormal` | `RedesignClarityTab`, one `reload()` over `FetchDescriptor<SchemaV4.FocusSession>`, `ConsequenceStore().isUnreadable`, `AuditResultStore().load()`, `PatternsEngine.weekdayPatternCopy()`, `HabitsService` (ruling T4) | 2.03% ✓ | 22.293% differ | "1h 5m reclaimed all time", two real bars (S, M) with the other five drawn as 4pt **tracks** (the zero-day rule, live), stats 1h 5m / 1h 5m, splits module **absent** (T7), insights module **absent** at capture time and no 96pt hole where it would be, habits card in `unset` with no count. |
| `clarEmpty` | same container, no session ever ended | 1.64% ✓ | **byte-identical** | "Your first session starts the record." + "Start reclaiming". |
| `clarUnread` | same container, `ConsequenceStore().isUnreadable` **or** a thrown session fetch (fix round 1, Do NOT #9) | 1.88% ✓ | **byte-identical** | The unreadable takeover, after the seed moved inside the app (the corrupt blob is written by `TabSeed`, not by `defaults write`, which does not land on a fresh install). |
| `commNormal` | `RedesignCommunityTab`, `@StateObject CommunityFeedService`, `.task { await load() }`, the shipped reader pushed with `.titheRedesignPush()` | 2.15% ✓ | 40.617% differ | "Members, this week.", presence "3 reclaiming right now" (the injected snapshot), the first editorial piece with its real `community-<slug>` art and a three-line excerpt, the second piece following. **No byline anywhere** (ruling T8). |
| `commQuiet` | same container, `.loaded` with no posts | 1.07% ✓ | 11.141% differ | "Quiet, so far." + its sub line + the share row. **No presence block at all** (nil snapshot → G19), no feed. The 11% is exactly the fixture's presence cell, absent. |

Not captured: any Month-segment or agenda-row interaction (inert by ruling, FD-47); the failed feed
(FD-50, no draw); a member-authored piece (the `SharedMoment` layer is parked).

## 3. Live walks

Task 2's own live captures (`-titheTab <node>`, no seed at all, shipped bar) are `schedEmpty-live`,
`clarEmpty-live`, `commNormal-live` and `commNormal-live-scrolled`, described in its report. This
report adds the one the review asked for, walked **2026-09-14** on `tithe-p3-sim` with the Task 2
build (`$HOME/Library/Developer/Xcode/DerivedData/tithe-redesign-p3/.../Tithe.app`), fresh install,
status bar overridden to 9:41:

- **The audit card is reachable by scroll on the live route, and the retake cover works.**
  Launch 1, `-titheSeedTab clarNormal` + `SIMCTL_CHILD_TITHE_SESSION_PHASE=idle`, writes the seeded
  sessions and the `AuditResult` through the app's own entry points and renders the SEEDED arm
  (`seededScreen()`, `showsTabBar: true, respectsBottomInset: false`) — which is the fixture-shaped,
  clipped arm, so the audit card is below its fold exactly as Task 2 reported. Launch 2 on the same
  install, `-titheTab clarNormal` (no seed; the seeded rows persist, and
  `TabSeed.restoreSeededLedgerIfPresent()` touches only `clarUnread`'s sentinel), renders the
  **in-shell arm**, which scrolls since fix round 1.
  - `build/shots/clarNormal-live-scrolled.png` — scrolled with two drags: the weekday bars, the two
    stat tiles, the Worthy Habits card, the live insight **"Sundays are your most focused day."**
    (`PatternsEngine.weekdayPatternCopy()`, not a fixture line), and then **The Audit** card in full:
    "Retake", "Where it goes — Instagram, TikTok", "What matters — More sleep, Less scrolling",
    "Taken 15 August". The card rests fully above the shipped floating bar. This closes Task 2's
    concern 1 as evidence: the rows and the stamp the mapping builds have now been seen on a device.
  - `build/shots/clarNormal-retake-cover.png` — tapping "Retake" presents the SHIPPED
    `AuditRetakeView` full-screen cover (G21): "Which platforms compete for your attention?",
    "Select the ones you use most.", the eight platform pills, a disabled CONTINUE, an X to dismiss.
    It is the shipped light-blue chrome inside an otherwise redesigned dark surface — a style jump
    of the same class as must-fix 4's revoked-member gate, recorded in §8, not a wiring defect: the
    plan's G21 routes deliberately to the shipped surface. The cover also starts with **nothing
    pre-selected** although the stored audit names Instagram and TikTok; that is the shipped
    retake's own behaviour, unchanged by this lane.
  - `build/shots/clarNormal-retake-dismissed.png` — X returns to the same scrolled position with the
    audit card intact and "Taken 15 August" unchanged, i.e. the cover's `onDisappear { reload() }`
    re-read the store and found the same result. Nothing was submitted; no money surface was
    touched; the Sign in with Apple gate was never driven.
  - The same two shots also show the **top edge**: the bars and the surface pass under the status
    bar and the Dynamic Island with no scrim, the same posture `commNormal-live-scrolled.png` shows
    for Community. See §8, FD-44 extended to the tabs.

## 4. Gap Audit disposition (G1 to G23)

| # | disposition |
|---|---|
| G1 | Task 0: `TitheTabSurface.showsTabBar` / `.respectsBottomInset` (`TabSurfaceBlocks.swift:40-79`), the drawn bar inside `if showsTabBar`, the safe area `respectsBottomInset ? [.top, .horizontal] : .all`. The one "blocks" row, closed. |
| G2 | Task 1, ruling T2: `RedesignScheduleResolver.resolve` orders `unreadable > permission > empty > normal` (`RedesignScheduleMapping.swift:84-89`), the permission fact from the shipped `ScheduleMonthView.isCalendarPermissionMissing`. |
| G3 | Recorded, unchanged: `schedUnread` is fixture-route only; the `.ephemeral` gate (`TitheApp.swift:481`) blocks the TabView before the tab can render, and its "Try again" cannot re-open a store in-process. Carried in §8. |
| G4 | Task 2: `permissionAction` forks exactly as the shipped banner does — `requestCalendarAccess()` when `.notDetermined`, else open Settings (`RedesignScheduleTab.swift:111-118`), pinned by `test_schedulePermissionActionCarriesBothArms` (named mutant: always open Settings). |
| G5 | **FD-45**, carried: the empty board draws no add affordance; a member with no schedules cannot create one from this tab under the flag. |
| G6 | Task 1, ruling T3: events are the member's enabled `FocusSchedule`s on their weekday, always shielded; no calendar events (**FD-46**); the source label only when calendar sync is on; the Month segment inert (**FD-47**). |
| G7 | Task 1: `content.ruleLine` is a parameter, the live value from `CopyBank.ScheduleStates.ruleLine(names:)` over the enabled schedules' names; the fixture literal is the default. |
| G8 | Task 1, ruling T4: `RedesignClarityResolver.resolve(isLedgerUnreadable:hasAnySession:)`. Fix round 1 hardened the input: a thrown session fetch now reads **unreadable**, never empty (`RedesignClarityTab.swift:106-126`, Do NOT #9), pinned by `test_clarityTabResolvesAThrownFetchAsUnreadableNeverEmpty`. |
| G9 | Task 2, ruling T5: "Start reclaiming" sets `selectedTab = 0` and persists `"dashboard.pendingSetupIntent"`; `HomeView.swift:766-779` consumes it on appear under the flag, removing the key FIRST and firing `beginSetupFlow()` only from `.idle` (ruling R-a). |
| G10 | Task 1, ruling T6: `scope` "All time" and `lens` "Time" are the node's own literals as parameters; the figure is all-time focus seconds; `standardFraction`/`standardLabel` are nil, so the standard track is absent. Now that those literals render on a LIVE surface they are registered as **FD-53** (§8). |
| G11 | Task 1: `bars` from this week's `FocusSession.durationSeconds` per weekday, a zero day being a blank track (height 0), pinned. Fix round 1 moved the summing into a pure `RedesignClarityTab.weekTotals(sessions:now:calendar:)` (`:189-205`) that forces `firstWeekday = 1`, so the week is Sunday-first on every locale. |
| G12 | Ruling T7: splits absent — `FocusSession` carries no path and the member has one path at a time, so hours-per-path cannot be derived. `splits: []` (`RedesignClarityTab.swift:156`); the module disappears (Do NOT #8). **FD-48**. |
| G13 | Task 1: `stats(weekFocusSeconds:allTimeFocusSeconds:)` through `LedgerNarrative.formatDuration`. |
| G14 | Task 1: `insights(patternLine:)` yields one line or none, `sub` always nil (P-9 unruled); ruling R-e removed the fixed 48pt spacers around an empty insights block, so no hole is left where the module would be. Walked live: with a week of seeded history the engine's real line renders (§3). |
| G15 | Task 1: `auditRows(platforms:wants:)` (omitting either empty list) and `auditTaken(completedAt:locale:)` ("Taken d MMMM", P-12); "Most vulnerable" has no source and is omitted. The no-audit wording is **FD-49**. |
| G16 | Task 1: `habitsState(activeCount:isBound:)` and `habitsCount(total:unmarkedToday:)` (P-11) are wired; the card's ROWS stay fixture until plan 8 (Worthy Habits) — recorded residual. |
| G17 | Task 1: `RedesignCommunityResolver.resolve(isLoaded:postCount:)` — quiet = loaded and empty, else normal. The `.failed` feed has no draw: **FD-50**. |
| G18 | Task 1, ruling T8: `byline` is optional and nil for editorial pieces, so the micro label is omitted rather than mislabelling a Tithe-authored piece "A member". **FD-51** asks for the label. |
| G19 | Task 1: `presence(_:)` maps nil to nil and the block disappears. Exercised live: offline, the simulator cannot reach the presence rollup, so `commNormal-live` correctly draws no presence block; the cell itself is only ever seen through the seeded snapshot (§8). |
| G20 | **FD-52**, carried: the share row is drawn with no action; the shipped V1 feed has no share control in the tab (the moments layer is parked). |
| G21 | Task 2: the audit "Retake" presents the shipped `AuditRetakeView` and a piece cell pushes the shipped `CommunityPieceReaderView`; agenda-row taps stay inert (FD-47). The retake path is walked in §3 — its shipped chrome is recorded in §8. |
| G22 | Task 2: `Tithe/Debug/TabSeed.swift` (`#if DEBUG`) seeds INPUTS, never strings (ruling T9) — real `FocusSchedule` and `FocusSession` rows, a real `AuditResult` through `AuditResultStore.save`, and the feed through `CommunityFeedService`'s own injectable `remoteFetch`/`presenceFetch`. Two narrow forced facts, each pinned to exactly one node: `forcesPermissionMissing` (`schedPerm`) and `forcesQuietFeed` (`commQuiet`, necessary because an empty remote falls back to the bundled pieces). |
| G23 | Task 0: the digest pin (must-fix 23, closed) and `.titheRedesignPush()` adopted by all three plan 6 flows, pinned by `test_theThreePushesShareOneChromeModifier`. |

## 5. Rulings, session rulings, mutants

**Plan rulings (controller, founder can reverse):** T1 (tab-root content swaps) through T9 (seeds
feed inputs) — text in `.planning/plans/2026-09-13-redesign-other-tabs.md`, applied as cited in §4.

**Controller/session rulings** (full text: `part2-plan7-task-reports/sdd-ledger.md`):
- **Pre-flight:** no separate worktree (one writer per branch, implementers sequential on the lane
  checkout). **R-a:** Task 1 adds the `showsTabBar`/`respectsBottomInset` pass-throughs to the three
  screens alongside `content:`, so Task 2 has them. **Task 0's digest** is generated on the FINAL
  plan 6 tree, never earlier.
- **R-b:** `LedgerNarrative.Period` is week/month/quarter only, so `RedesignClarityTab` sums
  `durationSeconds` itself for the all-time figure, this week's figure and the seven weekday
  buckets (`:95-114`); `LedgerNarrative.fetch` is deliberately NOT called — nothing it returns is
  used, and calling it would be a read the surface does not consume. `formatDuration` still supplies
  every string.
- **R-c:** `schedPerm` is seeded through a narrow `forcesPermissionMissing` fact read by the
  container, because `CalendarService` has no DEBUG status seam and this plan does not open one.
- **R-d:** the community feed is seeded through `CommunityFeedService`'s own injectable
  `remoteFetch`/`presenceFetch`, not by touching the service.
- **R-e:** both 48pt spacers around the insights block move inside `if !content.insights.isEmpty`
  (`ClarityScreen.swift:183-188`), plus a `month` assertion and the `agendaRows` zip-invariant
  comment — carried from Task 1's review into Task 2.
- **R-f:** the `TitheApp` flag-site count is asserted over comment-stripped source, so a prose
  mention of the flag can neither inflate the number nor be traded for a real site (fix round 1,
  minor 7). The number is **8**: five real sites from plans 1 and 5, plus this plan's three.
- **The scroll ruling** (controller, Task 2 pre-review, on the evidence of `commNormal-live.png`,
  whose second excerpt was cut at the bar with no way to reach it): the in-shell arm SCROLLS — a
  `ScrollView` inside the `GeometryReader` with the column at `minHeight: proxy.size.height`, so a
  short column keeps `TitheDegradedBlock`'s low anchor and a long one grows past the viewport
  (`TabSurfaceBlocks.swift:61-90`). Precedent: `RedesignHomeScreen.scrollColumn` (plan 6's final
  review); the prototype's own container is a scroll container (`Tithe Tabs.dc.html:433`). Bottom
  clearance is the ScrollView's own safe-area inset — no magic number. The fixture arm is untouched,
  proved by three byte-identical fixture↔seeded pairs after the change.
- **The model-availability ruling** (Task 2): the sonnet implementer stalled twice on a harness
  watchdog and the backend classifier timed out; a fresh implementer was dispatched on opus carrying
  the partial tree. A model change for AVAILABILITY, not capability — cost if wrong: a pricier task.
- **A PLAN DEFECT, caught at whole-plan review (added 2026-09-14).** Ruling **T3** contradicted
  the plan's own **global constraint 3** ("Copy is FINAL. P-9 to P-12 are PROPOSED; no other
  member-facing string is added"). T3 introduced a member-facing source label — `"Calendar"`
  (`RedesignScheduleMapping.swift:175`) — that is neither the node's own literal ("Google
  Calendar", `ScheduleScreen.swift:394`) nor one of P-9 to P-12, so it reached a live surface
  without ever being routed to the founder. Nothing in the plan's own review caught it because
  the constraint and the ruling live in different sections and neither cites the other. The code
  is NOT changed here (the label is flag-gated and the founder decides copy); it is registered as
  **P-13** in §8 and dated on FD-46's row. Lesson for the next plan: a ruling that adds a string
  must name the constraint it is amending, in the ruling's own text.

- **Top-edge posture** (Task 2 re-review): the in-shell surface scrolls under the status bar and the
  Dynamic Island with no scrim while the fixture arm still clips at `Metrics.contentRegionTop`.
  Ruling: keep — it is Home's own ruled posture. Registered as FD-44 extended to the tabs (§8).

**Pins and their named mutants** (RED/GREEN logs in the task reports and
`task-2-logs/`):

| task | pin | mutant | result |
|---|---|---|---|
| T0 | `MoneyPathDigestPinTests.test_everyMoneyPathFileMatchesItsPinnedDigest` | one byte changed in `ObligationPolicy.swift` (a `// MARK:` comment) | killed |
| T0 | `RedesignObligationFlowPinTests.test_theThreePushesShareOneChromeModifier` | a `.toolbar(.hidden, for: .tabBar)` put back in `RedesignFulfillFlow` | killed |
| T0 | `…test_theTabSurfaceConditionsItsBarAndItsSafeAreaForTheShell` | `if showsTabBar { … }` dropped | killed |
| T1 (a) | `testScheduleResolverPrecedenceUnreadableBeatsPermissionBeatsEmpty` | `resolve` checks `!hasEnabledSchedules` before `isCalendarPermissionMissing` | killed |
| T1 (b) | `testClarityMappingBarsZeroDayIsHeightZero` (+ the all-zero test) | `bars` returns height 1 for a silent day | killed (two tests, both true positives) |
| T1 (c) | `testScheduleMappingAgendaCountCountsOnlyTheShieldedRows` | `agendaCount` counts every row as shielded | killed |
| T1 (d) | `testClarityMappingHabitsState` | `habitsState(0, false)` returns `.chosen` | killed |
| T1 (e) | `testCommunityMappingItemsCarryNoByline` | `items` sets `byline: post.title` | killed |
| T2 (a) | `RedesignFlagPinTests.test_everyRedesignEnabledIfHasAnElse` | the Community tab site's bare `#else` deleted | killed |
| T2 (b) | `RedesignTabsFlowPinTests.test_crossTabStartIntentIsWrittenInClarityAndConsumedInHome` | the intent key misspelled in `HomeView` | killed |
| T2 (c) | `…test_schedulePermissionActionCarriesBothArms` | the permission action always opens Settings | killed |
| T2 (d) | `…test_tabSeedResolvesTheNineNodesAndRoutesEachToItsTab` | `"commQuiet"` dropped from `TabSeed.nodes` | killed (and the `-titheTab` pin with it) |
| T2/R-e | `RedesignTabsMappingTests.testScheduleMappingMonthIsTheMonthContainingNow` | return `Copy.month`, or an `"MMM"` format | killed |
| T2/fix 1 | `test_clarityTabResolvesAThrownFetchAsUnreadableNeverEmpty` | the catch arm keeps `sessionsAreReadable = true` | killed |
| T2/fix 1 | `test_weekTotalsAreSundayFirstOnAMondayFirstCalendar` | `sundayFirst.firstWeekday = 1` deleted | killed |
| T2/fix 1 | `test_everyContainerRendersItsNodeInShellWithTheShippedBar` | the two arm call sites swapped in `RedesignCommunityTab` | killed |

Every mutant was reverted by inverse edit and the focused suite re-run green on the reverted tree
(Task 2's `round1-final.log`: 123 tests, 0 failures; whole-target flag sites 26).

## 6. Suite, floor, ship check

- **Full suite**, `tithe-p3-sim` (`21BBED78-…`) erased first, DerivedData `tithe-redesign-p3`,
  `COMPILATION_CACHE_ENABLE_CACHING=NO`, result bundle
  `.superpowers/sdd/2026-09-13-redesign-other-tabs/task-3-logs/full-suite.xcresult` (log beside it,
  both gitignored): **2251 total, 2247 passed, 4 skipped, 0 failed** — `xcrun xcresulttool get
  test-results summary --path <bundle>`, `"result": "Passed"`, device `iPhone 16 Pro`, iOS 26.5.
  No failing test, so nothing was edited to make a test pass.
- **Floor arithmetic:** 2207 (plan 6's final floor) + 1 (`MoneyPathDigestPinTests`, new file)
  + 2 (`RedesignObligationFlowPinTests` 11 → 13, Task 0) + 28 (`RedesignTabsMappingTests`, new
  file: Task 1's 27 plus ruling R-e's month test) + 13 (`RedesignTabsFlowPinTests`, new file)
  = **2251**, matching the measured total exactly. `RedesignHomeFlowPinTests` was modified (a count
  literal) but neither gained nor lost a test function (3 → 3, confirmed against `46204a7` and
  `HEAD`). `MIN_IOS_TESTS` 2207 → 2251 (`scripts/ship-check.sh:74`); history line appended
  (`scripts/ship-check-history.md`).
- **Ship check**, `xcrun simctl shutdown all` + `xcrun simctl erase` on the default gate device
  (`iPhone 17`, `EA1F7DA0-EAC3-40C8-B3C0-CEEEEFA70EEC`), `bash scripts/ship-check.sh` with no
  environment overrides: **PASS**. iOS line, verbatim: `Executed 2251 tests, with 4 tests skipped
  and 0 failures (0 unexpected) in 28.522 (29.400) seconds`; backend 104/104 (9 suites); Release
  build clean; amount-clamp literals verified. Log:
  `.superpowers/sdd/2026-09-13-redesign-other-tabs/task-3-logs/ship-check.log` (gitignored).
- `MoneyPathDigestPinTests` is green in both runs, which is the money-path gate's first automated
  proof that none of the nine files changed on this lane.

## 6b. Final review fix wave (2026-09-14)

The whole-plan review of plan 7 raised four Important items, seven Minors and one walk. All of the
code items were fixed in **one commit** on the reverted tree; two Minors were parked with the
controller's ruling *harmless, carried*.

**What changed (file:line at this commit):**

| # | finding | change |
|---|---|---|
| Important 1 | `RedesignScheduleTab` read the calendar-permission fact as a computed property during body evaluation, and neither `EKEventStore.authorizationStatus` nor `AppGroup.defaults` publishes — so a member who restored access in Settings.app came back to the takeover still standing. The `.notDetermined` arm also DISCARDED `requestCalendarAccess()`'s result. | The shipped board's own shape (`ScheduleMonthView.swift:58-60`, `:106-108`): `@State private var permissionMissing` (`RedesignScheduleTab.swift:38`), `@Environment(\.scenePhase)` (`:30`), `refreshPermission()` (`:97`) with the DEBUG seed OR'd in by the single writer `applyPermission(missing:)` (`:105`), `.onAppear(perform:)` (`:53`) + `.onChange(of: scenePhase)` (`:54`). The request's result is now bound and written back on the main actor (`:144`). |
| Important 2 | The mapping's `"Calendar"` source label is a member-facing string that ruling T3 introduced and no one routed to the founder. | **Code unchanged** (it is flag-gated and copy is a founder decision). Registered as **P-13** in §8, dated on FD-46's row in `FOUNDER-OPEN-DECISIONS.md`, and the plan defect behind it recorded in §5. |
| Important 3 | `ClarityScreen`'s "Retake" and `CommunityScreen`'s feed cell both NAVIGATE and were bare `.onTapGesture`s — static text and a named image with no button trait, no VoiceOver activation, no Full Keyboard Access focus; "Retake"'s hit target measured 33.75pt. | "Retake" is a `Button` with `.buttonStyle(.plain)` and a 44pt minimum hit frame (`ClarityScreen.swift:354-362`, `Metrics.auditRetakeHitHeight` `:816`); the drawn text keeps its baseline (the row aligns `.firstTextBaseline`). The feed cell is `feedCell(_:)` + `.accessibilityAddTraits(.isButton)` + `.accessibilityAction` (`CommunityScreen.swift:161-166`, `:172`) — **measured, and deliberately NOT a `Button`**: a `Button` there collapses the cell into one element with a combined label and DELETES the photograph's own element, which turned `testTheCommunityFeedPhotographsAnnounceAsNamedImages` RED (`Tithe Tabs.dc.html:692`'s `role="img"`). Recorded rather than traded away. |
| Important 4 | The bodies reimplemented the render rules inline over `content` while `OtherTabsPinTests` pinned statics that answered off `Fixture` and that nothing rendered. | Single-sourced `(state:content:)` functions the bodies call: `RedesignScheduleScreen.rulesLine` (`ScheduleScreen.swift:64`, called `:329`), `.weekEvents` (`:69`), `.agendaRows` (`:74`); `RedesignCommunityScreen.feedItems` (`CommunityScreen.swift:58`). The dead `showsRules(_:)` and the no-argument `RedesignClarityScreen.showsStandardTrack` are deleted; `showsStandardTrack(lens:scope:)` (`ClarityScreen.swift:133`) is the one rule left and the pin supplies the literals. Every pin re-pointed, with its behavioural assertions kept and the "answers off `content`, never off `Fixture`" half added. |
| Minor 5 + 6 | `TitheApp`'s seed hook put `#if DEBUG` INSIDE the `.onAppear` closure, so Release compiled an empty `.onAppear { }` — the one non-byte-identical Release site in this plan. And `clarUnread`'s corrupt-blob teardown fired only when the Clarity tab appeared. | The directive wraps the MODIFIER (`TitheApp.swift:625-647`), so Release carries no modifier at all. `TabSeed.restoreSeededLedgerIfPresent()` is called from that launch-scoped hook (`:644`), skipped on the one launch seeding `clarUnread`. `RedesignClarityTab.seedIfNeeded()` **keeps** its own call — idempotent by then (the key is already gone), so the tab route is unchanged. |
| Minor 7 | Two citation drifts in this report. | `RedesignClarityTab.swift:135` -> `:156` for `splits: []`; `MoneyPathDigestPinTests.swift:1-38` -> `:1-40`. |
| Minor 8 | `RedesignTabsMappingTests`' fixture-identity test did not assert `agendaRows.title`. | Asserted (`RedesignTabsMappingTests.swift:35`). |
| Minor 11 | On the tabs the top edge is WORSE than on Home. | Dated line on FD-44's row; §8. |
| **Minor 9** — the redundant insights guard | **PARKED.** Controller's ruling: *harmless, carried*. |
| **Minor 12** — `RedesignPushChrome` sits in the Integration navigator group | **PARKED.** Controller's ruling: *harmless, carried*; the `pbxadd.py` anchor gap is already recorded in §8's deferred minors and by plan 6. |

**New pins and their named mutants** (RED/GREEN logs:
`.superpowers/sdd/2026-09-13-redesign-other-tabs/fix-wave-logs/`, `mutant-A/B/C.log`):

> **Dated correction, 2026-09-14 (plan 7 close-out).** The eight rows below are eight mutations but
> **three runs, not eight** — this section's earlier wording invited the reading that each mutant was
> run alone. Measured in the logs: `mutant-A.log` carries **five** mutations in one run
> (`Executed 60 tests, with 7 failures`; five distinct failing tests), `mutant-B.log` **two**
> (`30 tests, 2 failures`), `mutant-C.log` **one** (`13 tests, 3 failures` — one test, three
> assertion messages). Attribution still holds, and here is why it holds rather than being asserted:
> within each run every kill lands on a **distinct test**, and the two pins that appear twice in the
> table are **split across different runs** with **distinct assertion lines and messages** —
> `OtherTabsPinTests.testScheduleEmptyOmitsTheRulesRowRatherThanEmptyingIt` fails at `:104`
> ("an empty schedule draws no event blocks") in A and at `:92` (the rules line, `XCTAssertNil`) in B;
> `RedesignCorpusAccessibilityTests.testTheTabScreensNavigationTriggersAnnounceAsButtons` fails at
> `:310` ("Retake" …) in B and at `:318` (the feed cell …) in C. No kill is attributed by inference
> from a bundled run.

| pin | mutant | result |
|---|---|---|
| `RedesignTabsFlowPinTests.test_schedulePermissionIsStateRefreshedOnAppearAndOnForeground` | the `.onChange(of: scenePhase)` line deleted | killed |
| `RedesignTabsFlowPinTests.test_theSeedHookIsCompiledOnlyInDebug` | the `#if DEBUG` moved back inside the `.onAppear` closure | killed |
| `RedesignCorpusAccessibilityTests.testTheTabScreensNavigationTriggersAnnounceAsButtons` | "Retake" reverted to `.onTapGesture` | killed |
| the same pin, other half | the feed cell's `.accessibilityAddTraits(.isButton)` + `.accessibilityAction` removed | killed |
| `OtherTabsPinTests.testScheduleEmptyOmitsTheRulesRowRatherThanEmptyingIt` (re-pointed) | `weekEvents`: `state == .empty ? [] : content.events` -> `content.events` | killed |
| the same pin, the rules half | `rulesLine`: `state == .empty ? nil : content.ruleLine` -> `content.ruleLine` | killed |
| `OtherTabsPinTests.testCommunityQuietShowsNoFeedAndNoStandIn` (re-pointed) | `feedItems`: `state == .quiet ? [] : content.items` -> `content.items` | killed |
| `RedesignTabsMappingTests.testScheduleContentFixtureMatchesTheScreensFixtureFieldForField` (minor 8) | `RedesignScheduleContent.fixture`'s `AgendaRow.title` built from `$0.state` | killed |

Every mutant was reverted by inverse edit and the focused set re-run green on the reverted tree
(`focused-final.log`: **96 tests, 0 failures**).

**Captures.** The two screens whose files changed were re-captured on the fixture route and
diffed again: `clarNormal` **2.03% ✓**, `commNormal` **2.15% ✓** — identical to this report's own
table, and the two PNGs are **byte-identical** to the pre-fix-wave captures
(`cmp`), which is the stronger statement: no pixel moved. (The 44pt hit frame is invisible because
the audit card sits below the at-rest fold on every capture route, and the Community cell's change
is a trait, not a view.)

**The audit card re-captured on the fixed build (2026-09-14, plan 7 close-out).** The sentence above
is true of every *at-rest* route, but the one capture that actually SHOWS the audit card —
`build/shots/clarNormal-live-scrolled.png`, reached only by a driven scroll (§7 concern 2) —
predated the 44pt hit frame. Re-captured on the 2fc121e build (fresh install on `tithe-p3-sim`,
`-titheSeedTab clarNormal` then a second launch on the same install with `-titheTab clarNormal`,
`SIMCTL_CHILD_TITHE_SESSION_PHASE=idle`, status bar 9:41, two drags). The previous capture is kept
beside it as `build/shots/clarNormal-live-scrolled-pre-wave.png`.

What the new PNG shows: the card complete — **"The Audit"** with **"Retake"** on the same row,
"Where it goes — Instagram, TikTok", "What matters — More sleep, Less scrolling", "Taken 15 August".
Two things measured rather than eyeballed:

- **"Retake" still sits on the header's baseline.** Both glyph runs end on the **same pixel row** in
  the new capture (`y1880`) exactly as they did in the pre-wave one (`y1896`) — the
  `.firstTextBaseline` alignment absorbed the frame, as `Metrics.auditRetakeHitHeight`'s comment
  claims. The header row rose **5.3pt** (16px) because the card grew upward while the scroll sits at
  the content end; the rows below it did not move at all.
- **The card's bottom still clears the shipped bar,** by the same margin as before: the card's bottom
  hairline at **pt 790–792** and the floating bar's top edge at **pt 795**, byte-for-byte identical
  rows in both captures.

**The number.** `compare.mjs` takes a node id and diffs against `reference/<node>.png`; it does not
accept two arbitrary PNGs, so per the house fallback this used `cmp` (DIFFER) plus the lane's own
two-PNG differ `scratchpad/lane-tools/plan4-pairdiff.mjs` — the one `capture-tabs.sh`'s `pairdiff`
already calls. Total vs the pre-wave capture: **669,731 px, 21.180%**.

**Two metrics, kept apart deliberately.** That headline is `pixelmatch` (what `plan4-pairdiff.mjs`
and `compare.mjs` both use, `threshold: 0`), which discounts antialiasing. The band table below was
measured with **exact RGB inequality**, which does not, and whose own total is **729,183 px,
23.060%** — the bands sum to that figure exactly, not to 21.180%. The two are not interchangeable
and are not averaged here; the band shares are shares of the exact-RGB total.

Band-attributed (FD-11's habit), the difference is almost entirely NOT the fix wave:

| band | diff (exact RGB, % of frame) | cause |
|---|---|---|
| pt 0–433 (content above the insight) | 16.86% | the whole column shifted up: the scroll is pinned at the content end and the content grew |
| pt 433–593 (the insight line) | 5.77% | the line wrapped from one line to two (see below) |
| **pt 593–633 (the audit card's header row)** | **0.36%** | **the fix wave's own change** — the 44pt hit frame raising the header 5.3pt |
| pt 633–787 (the card's rows and bottom) | **0.00%** | byte-identical |
| pt 787–874 (below the card) | 0.07% | the translucent bar re-sampling the moved content (4.12% of pt 840–853; ≤0.16% elsewhere) |
| **total** | **23.06%** | = 729,183 px, the exact-RGB figure |

**Why the insight line changed, and it is not this fix wave.** The line reads **"Mondays are your
most focused day."** where the pre-wave capture read "Sundays…", and the longer `M` run wraps it to
two lines at the 310pt `Metrics.insightMeasure`. Verified in code, not inferred:
`PatternsEngine.mostReliableWeekday` (`Tithe/Services/PatternsEngine.swift:104-111`) resolves the
winner with `counts.max { $0.value < $1.value }` over a `Dictionary`, whose iteration order is
hash-seeded per process — so a **tie is broken at random on every launch**. `TabSeed.sessionFixtures()`
(`Tithe/Debug/TabSeed.swift:188-198`) writes exactly one completed session per elapsed day of the
current week, so on a Monday Sunday and Monday tie 1–1 and the seeded capture is a coin flip. The
fix wave touched neither file (`git show 2fc121e --stat`). Carried in §8 as a real product
nondeterminism, not only a capture artifact.

**The walk (minor 10) — the cross-tab start intent has now run on a device.** Fresh install on
`tithe-p3-sim`, `-titheSeedTab clarEmpty` with `SIMCTL_CHILD_TITHE_SESSION_PHASE=idle`, status bar
overridden to 9:41. `build/shots/clarEmpty-intent-before.png` is the empty Clarity state ("Your
first session starts the record." + "Start reclaiming"). Tapping it produced exactly ruling T5's
intended result, first time, with no change to the consumer's trigger:
`build/shots/clarEmpty-intent-home.png` shows the app on Home with the **shipped setup flow
presented over it** — the FUTURE path chip, the "$10 / What's your attention worth?" amount
slider, TIME TO RECLAIM (Date Today, Starts Now, Ends 8:32 AM, Length 45m), SHIELDED (Select apps,
Shield during calendar events) and the shipped "Start reclaiming" CTA. `selectedTab = 0` +
`HomeView.pendingSetupIntentKey` -> `beginSetupFlow()` (ruling R-a's idle guard) works end to end.
`onAppear` DID fire on the tab change, so the `pendingLedgerRouteKey`-on-phase-change fallback was
not needed and nothing was changed. **Nothing was submitted; the CTA was never tapped; no money
surface was touched; Sign in with Apple was never driven.** The builder is shipped chrome inside a
redesigned surface — the same class already recorded in §8 for `AuditRetakeView`, not a new FD.

**Suite and floor.** Full suite on an erased `tithe-p3-sim`: **2254 total, 2250 passed, 4 skipped,
0 failed**, `"result": "Passed"` (result bundle `fix-wave-logs/full-suite.xcresult`). Arithmetic:
2251 + 2 (`RedesignTabsFlowPinTests` 13 -> 15) + 1 (`RedesignCorpusAccessibilityTests` 12 -> 13) =
2254, matching exactly. `MIN_IOS_TESTS` 2251 -> 2254 (`scripts/ship-check.sh:74`), history line
appended. The floor bump rides in the fix wave's single commit rather than its own `chore(gate):`
commit, by the controller's one-commit instruction — recorded in `ship-check-history.md` so the
exception is visible. Ship check on an erased `iPhone 17` with the script's defaults: **PASS**.
`MoneyPathDigestPinTests` green throughout; none of the nine money-path files was touched.

## 7. Commits on the lane

- `2259fc2` chore(redesign): plan 7 Task 0: money-path digest tripwire (must-fix 23), shared push chrome, the tab surface in-shell
- `d8920bb` feat(redesign): Other tabs content, resolvers and mapping; the three screens' parameters (plan 7 Task 1)
- `0937099` feat(redesign): Other tabs behind the flag: the three tab containers, the cross-tab start intent, seeds, captures (plan 7 Task 2)
- `ea9a1fa` fix(redesign): Other tabs fix round 1: the in-shell surface scrolls, a thrown fetch reads unreadable, the week is Sunday-first, the arms are pinned apart (plan 7 Task 2)
- `9f61031` docs(redesign): Part 2 plan 7 report (Other tabs), FD-45 to FD-53, floor, status
- (this commit) fix(redesign): plan 7 final-review fixes: schedule permission refresh, button
  semantics on Retake and the feed cell, render-rule pins re-pointed, DEBUG-only seed hook;
  P-13 registered

## 8. Carried items, with owners

**Founder** — registered today in `FOUNDER-OPEN-DECISIONS.md`:
- **FD-45** an add-schedule affordance on the empty board (G5) · **FD-46** calendar events on the
  week grid (G6) · **FD-47** the Month segment and agenda-row taps (G6/G21) · **FD-48** the splits
  module (G12) · **FD-49** the audit card with no audit taken (G15) · **FD-50** a failed-feed draw
  (G17) · **FD-51** the byline for editorial pieces (G18) · **FD-52** the community share control
  (G20).
- **FD-53 (new, this report)** — the "AUGUST" scope chip and the "Time" lens are node literals
  passed through as content (ruling T6). T6 was made when they only ever rendered on a FIXTURE
  surface; they now render on a LIVE one, so a member in September reads a scope chip that says
  AUGUST beside an all-time figure. Evidence: `build/shots/clarNormal-live-scrolled.png` and its
  unscrolled pair, captured 2026-09-14. Either the chips become real (a Month scope that drives the
  figure and unhides the standard track, whose parameters already exist) or the literals are
  replaced by the live month; the lane keeps T6 until ruled.
- **FD-44 extended to the tabs** (dated line added to its row): on the live route the in-shell tab
  surfaces scroll under the status bar and the Dynamic Island with no scrim
  (`commNormal-live-scrolled.png`, `clarNormal-live-scrolled.png`), while the fixture arm still
  clips at `Metrics.contentRegionTop` — so the two routes differ at the top edge. Controller ruling:
  keep, it is Home's ruled posture; the founder decides the whole class in FD-44.
- **P-13 (new, proposed copy — final review, 2026-09-14)** — the Schedule board's SOURCE LABEL.
  The live board renders **"Calendar"** (`Tithe/Screens/Redesign/Integration/RedesignScheduleMapping.swift:175`,
  shown only when the member has calendar sync on, else omitted entirely) where the node's own
  literal reads **"Google Calendar"** (`Tithe/Screens/Redesign/ScheduleScreen.swift:394`, still
  what the fixture route draws). Why the string differs: the shipped data carries **no provider**
  — `CalendarService` reads whatever calendars EventKit exposes, Google or iCloud or local — so
  "Google Calendar" would name a provider the app has never checked. Ruling T3 made that
  substitution, and P-9 to P-12 do not cover it, so this is a member-facing string that was never
  routed to the founder (see §5's plan-defect note). It is **flag-gated**: nothing ships until
  `REDESIGN_ENABLED` does. Options: keep "Calendar"; restore the node's "Google Calendar"; drop
  the label entirely; or replace it with the calendar's own title. The lane keeps "Calendar"
  until ruled.
- **Minor 11 (final review, 2026-09-14) — the top edge is WORSE on the tabs than on Home**, added
  as a dated line on FD-44's row: on `build/shots/commNormal-live-scrolled.png` the first feed
  excerpt's opening line runs **behind the Dynamic Island**, not merely under the status bar.
  Home's ruled posture puts a date and a monogram there; a tab puts a member-facing sentence
  there. Same decision class, strictly worse evidence.
- Still open from earlier plans: the **Session-loop review packet** and **FD-39 to FD-44**.

**Designer:** each FD above names a draw once the founder rules the question behind it; this report
commissions none on its own.

**Eng, next:** **Worthy Habits** (22 nodes; plan to write, with its Gap Audit preface), then
Settings (6). Also Eng-owned:
- **`RedesignClarityTab.value(from:)` duplicates `LedgerNarrative.fetchSessions`' private
  model→value mapping.** Not a defect (the private mapping is unreachable), but the two will drift.
  Fold it in when `LedgerNarrative` is next touched. Owner: **Eng**.
- **The dropped `.failed` affordance** — `CommunityFeedService.state == .failed` has no redesign
  draw at all (the shipped notice is old chrome), so a failed feed renders as `normal` with an empty
  list. Owner: **Eng, on FD-50's ruling**.
- **`clarUnread`'s restore fires only when the Clarity tab appears.** `TabSeed
  .restoreSeededLedgerIfPresent()` is called from `RedesignClarityTab`'s `seedIfNeeded()`, so a
  launch that never visits Clarity leaves the sentinel blob in place. DEBUG-only, byte-matched to
  the sentinel (a real ledger is never touched), and `capture-tabs.sh` ends with a launch that trips
  it — noted, not a defect.
- **`schedUnread` is fixture-route only** (G3) — no seeded or live capture exists or can exist while
  the `.ephemeral` gate blocks the shell; the node's "Try again" cannot re-open a store in-process.
- **Community presence is exercised only through the seeded snapshot**, offline: the simulator
  cannot reach the presence rollup, so the live route correctly draws no presence block (G19). The
  cell has never been seen against a real rollup.
- **`clarNormal`'s audit card is below the fold at rest.** Reachable by scroll on the live route —
  §3's walk is the evidence — but not visible in any at-rest capture, the reference PNG included.
- **The Community cell's `.accessibilityAction` is not pinned independently of its `.isButton`
  trait** (final review, Important 3). `testTheTabScreensNavigationTriggersAnnounceAsButtons`
  (`RedesignCorpusAccessibilityTests.swift:318`) asserts the trait; deleting the
  `.accessibilityAction` (`CommunityScreen.swift:172`) alone would leave the cell announcing as a
  button that cannot be activated, and no pin would go RED. One assertion closes it.
  Owner: **Eng, Worthy Habits plan Task 0**. The controller ruling on whether the cell should instead
  become a `Button` (and the photograph's own `role="img"` element be given up) stays **parked**.
- **The Clarity insight's weekday is nondeterministic on a tie** (found by the close-out re-capture,
  §6b). `PatternsEngine.mostReliableWeekday` (`Tithe/Services/PatternsEngine.swift:104-111`) resolves
  `counts.max { $0.value < $1.value }` over a `Dictionary` whose iteration order is hash-seeded per
  process, so with two weekdays tied a member sees a different "…are your most focused day." on
  successive launches with no new data. Verified-in-code, not a regression of this plan (the file is
  shipped and untouched here) and not flag-gated — the shipped Clarity surface reads the same engine.
  It also makes `clarNormal`'s scrolled capture unreproducible byte-for-byte on any day with a tie.
  A deterministic tie-break (lowest weekday, or most recent) would fix both. Owner: **Eng**.
- **The shipped `AuditRetakeView` cover is shipped chrome inside a redesigned surface** (walked, §3):
  light-blue shipped styling, and no pre-selection of the platforms the stored audit already names.
  Same class as must-fix 4's revoked-member gate. Recorded here; not registered as a new FD because
  G21 routes to the shipped surface deliberately and the retake flow is Worthy Habits' neighbourhood.

**Recorded, not this plan's to close:** the Clarity habits card's ROWS stay fixture until plan 8
(G16); FD-11 band attribution is outstanding on eight fixture shots exactly as it was before this
plan; must-fix 21 and 22 (plan 6's carries, both Eng-mainline).

**Deferred minors:**
- `RedesignScheduleScreen`'s day strip offers no tap seam, so the container's `@State selectedDay`
  is always nil and the mapping falls back to today. Kept with a comment saying so; it is where
  FD-47's ruled tap seam would land.
- `Tithe/Components/Redesign/RedesignPushChrome.swift` is registered in the pbxproj under the
  Integration navigator group (its `PBXFileReference.path` and Sources membership are correct; only
  the navigator grouping is off) because `pbxadd.py`'s anchor regex needs a 24-hex sibling and
  `Components/Redesign` is hand-authored with mnemonic ids throughout. Re-anchor when a 24-hex
  sibling exists there. The same tooling gap was recorded by plan 6.
- `ClarityScreen.swift` and `ScheduleScreen.swift` keep `Fixture`/`Copy` and the pinned statics that
  the body no longer routes through (`OtherTabsPinTests` reads them directly). A deliberate
  duplication, flagged by Task 1; a later cleanup could move those pins onto `.fixture`.

> Correction 2026-09-14 (close-out): the SDD workspace `.superpowers/sdd/2026-09-13-redesign-other-tabs/` was deleted after the archive (the skill's close-out); its three log directories (`task-2-logs`, `task-3-logs`, `fix-wave-logs`, the xcresult bundles and mutant logs cited above) were copied to `scratchpad/plan7-logs/` (gitignored, on this Mac) first. Log paths in this report resolve there.
