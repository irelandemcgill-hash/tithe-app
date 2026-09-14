# Task 2 report — The tab containers, the seams, the intent, the seeds, the captures

Other tabs plan (`.planning/plans/2026-09-13-redesign-other-tabs.md`), Part 2 plan 7, Task 2.
Branch `redesign-2026-09`. Simulator `21BBED78-8619-4DEC-863D-BC0822AC0764`, DerivedData
`tithe-redesign-p3`.

---

## 1 · What I inherited and what I did with it

The working tree held a stalled implementer's partial work. All five files were read before
anything was touched.

| inherited | verdict |
|---|---|
| `ClarityScreen.swift` / `CommunityScreen.swift` / `ScheduleScreen.swift` (+23 lines: the `showsTabBar` / `respectsBottomInset` pass-throughs, and ruling R-e's insights-spacer fix) | **KEPT verbatim.** Checked against `TitheTabSurface`'s Task 0 signature and against the `whereItWent` / `content.splits` pattern at `ClarityScreen.swift:176-181` that R-e names as the model. The R-e edit is correct: both 48pt spacers now live inside `if !content.insights.isEmpty`. |
| `Tithe/Debug/TabSeed.swift` (128 lines) | **KEPT the shape and most of the body** — the node list, `node(arguments:)`, `tabIndex(for:)`, `forcesPermissionMissing`, the schedule fixtures, the audit fixture, and the doc comments' reasoning. **Added:** `forcesQuietFeed`, `communityService(arguments:)` (ruling R-d), `liveTabNode(arguments:)` (the `-live` capture route), the three named tab-index constants, the `clarUnread` ledger-blob write, and a rewrite of `sessionFixtures()` (below). |
| `Integration/RedesignScheduleTab.swift` (105 lines) | **REWRITTEN, same design.** The predecessor's facts, seams and comments were right; the *structure* was not: it computed `var permissionMissing` and then mutated it inside an `if` **in the `body` ViewBuilder**, where an `if` is a view expression, not a statement. Every fact moved to a private computed property and `body` became a two-arm `Group`. The seed branch, the `permissionAction` fork and the `ScheduleInput` mapping survive with their comments. |

No report file existed; this is the first.

---

## 2 · What I implemented

### The three containers (new)

| file | what it is |
|---|---|
| `Tithe/Screens/Redesign/Integration/RedesignScheduleTab.swift` | `@Query` schedules + the shipped permission rule → `RedesignScheduleResolver` → `RedesignScheduleMapping.content`. State at `:92-98`, content `:100-107`, the permission fork `:111-118`, seed mode `:122-138`, the model→primitives map `:145-155`. |
| `Tithe/Screens/Redesign/Integration/RedesignClarityTab.swift` | one `reload()` (`:85-152`) over `FetchDescriptor<SchemaV4.FocusSession>`, `ConsequenceStore().isUnreadable`, `AuditResultStore().load()`, `PatternsEngine(...).weekdayPatternCopy()` and `HabitsService`. Cross-tab start `:155-160`, the shipped retake cover `:60-66`. |
| `Tithe/Screens/Redesign/Integration/RedesignCommunityTab.swift` | `@StateObject` feed service (`:16`, built through `makeFeedService()` `:98-106`), `.task { await feedService.load() }` `:38`, resolver `:56-58`, mapping `:70-85`, the shipped reader pushed with `.titheRedesignPush()` `:30-35`. |

Ruling R-b honoured exactly: `LedgerNarrative.Period` is week/month/quarter only, so the container
sums `durationSeconds` itself for the all-time figure, this week's figure, and the seven Sun..Sat
weekday buckets (`RedesignClarityTab.swift:95-114`). `LedgerNarrative.fetch` is **not** called —
nothing it returns is used, and calling it would be a read the surface does not consume.
`LedgerNarrative.formatDuration` still supplies every string, through the Task 1 mapping.

Ruling T7: `splits: []` (`:135`). Ruling T6: `scope`/`lens` are the node's own literals and
`standardFraction`/`standardLabel` are nil (`:129-131`, `:138-139`), so the standard track is
absent, which is the acceptance line satisfied rather than skipped.

### The seams

- **`TitheApp.swift:573-579` (Schedule), `:586-590` (Clarity), `:600-604` (Community)** — each tab
  root's CONTENT swaps inside the existing `NavigationStack`, each with a bare `#else` holding the
  shipped root. Flag mentions in that file: 6 → 9.
- **`TitheApp.swift:625-635`** — a `#if DEBUG` `onAppear` that selects the seeded node's tab
  (`-titheSeedTab`) or the live capture route's (`-titheTab`). Not a flag site; inert without the
  argument; absent in Release.
- **`HomeView.swift:336`** — `pendingSetupIntentKey = "dashboard.pendingSetupIntent"`, declared
  unconditionally beside `pendingLedgerRouteKey`, the `ReceiptView.swift:152` precedent.
- **`HomeView.swift:766-779`** — the consumer, under the flag with a bare `#else` (ruling R-a):
  reads on appear, **removes the key first**, then `beginSetupFlow()` only `if case .idle =
  sessionService.phase`. Count pin 17 → 18.

### The seeds

`Tithe/Debug/TabSeed.swift`, entirely `#if DEBUG`. Seeds INPUTS, never strings (ruling T9):
real `SchemaV4.FocusSchedule` rows, real `SchemaV4.FocusSession` rows, a real `AuditResult`
through `AuditResultStore.save`, and the feed through `CommunityFeedService`'s own injectable
`remoteFetch`/`presenceFetch` (ruling R-d). Two narrow forced facts, each for exactly one node and
each pinned as such: `forcesPermissionMissing` (`schedPerm`, ruling R-c) and `forcesQuietFeed`
(`commQuiet`) — the latter is necessary because `CommunityFeedService.load()` treats an empty
remote as normal and falls back to the bundled pieces, so no injected fetch can produce an empty
feed.

### Two changes the captures forced (both measured, both described in code)

1. **`clarUnread` could not be seeded from outside the app.** Plan 4's `corrupt_ledger` step
   (`defaults write` against the app-group container's plist) did not land on a fresh install —
   the container's `Library/Preferences` plist does not exist before first launch, `plutil`
   reported the file missing, and the node **rendered `clarEmpty`** (first capture run, evidence
   in `cap.log`). Moved into `TabSeed.apply` as a `Data("oops".utf8)` write to
   `tithe.consequence.records` (`TabSeed.swift:126-133`) — the same bytes, through the same
   defaults the store reads. `clarUnread` seeded is now **byte-identical** to its fixture.
2. **`TitheTabSurface`'s in-shell arm mis-anchored any column taller than the screen.**
   `commNormal-live` came back starting mid-piece with its header and presence cell off the top.
   Root cause: in-shell the column has no height of its own, and inside a ZStack whose height is
   set by its tallest child there is nothing to clip against. `maxHeight: .infinity` is circular
   there (tried, measured, no change). A `ScrollView` fixed the feed and **broke the degraded
   states** — `TitheDegradedBlock` anchors LOW and needs a definite height, and `clarEmpty-live`
   came back top-anchored under the status bar (tried, measured, reverted). The landed fix is a
   `GeometryReader` giving the column the height the shell actually has
   (`TabSurfaceBlocks.swift:61-86`). Both shapes are correct in the final captures. The fixture
   arm is untouched — proved by three byte-identical fixture↔seeded pairs after the change.

---

## 3 · TDD evidence

| run | log | result |
|---|---|---|
| RED (pins written, containers absent) | `red1.log` | **40 tests, 9 failures.** `test_titheAppFlagSiteCountNamesTheThreeTabRoots` ("6" ≠ "9", and all three container names absent), `test_homeViewFlagSitesEachCarryAReleaseBranch` ("17" ≠ "18"), and four pins failing on `RedesignClarityTab.swift` / `RedesignCommunityTab.swift` not existing. |
| GREEN (containers + seams landed) | `green1.log` | 77 tests, 0 failures. |
| GREEN (+ the `-titheTab` live route and its pin) | `green2.log` | 78 tests, 0 failures. |
| MUTANTS | `mutants.log` | 12 tests, 6 failures — see below. |
| FINAL (post-capture, all fixes in) | `final.log` | **120 tests, 0 failures.** Classes: `RedesignTabsFlowPinTests`, `RedesignTabsMappingTests`, `RedesignFlagPinTests`, `RedesignHomeFlowPinTests`, `OtherTabsPinTests`, `HomeCopyPinTests`, `ObligationScreensPinTests`, `MoneyPathDigestPinTests`, `RedesignShellMeasurePinTests`, `RedesignTokenPinTests`, `RedesignDesignLinterTests`. Whole-target flag sites: 26 (was 22). |

### Pins and their named mutants

All four mutants from the brief were applied **together** in one run so each pin's death is
separately visible, then reverted by inverse edit (`git diff --stat` confirms the tree is clean of
them).

| pin | mutant | died |
|---|---|---|
| `RedesignFlagPinTests.test_everyRedesignEnabledIfHasAnElse` | (a) the Community tab site's bare `#else` deleted | ✅ |
| `RedesignTabsFlowPinTests.test_crossTabStartIntentIsWrittenInClarityAndConsumedInHome` | (b) `"dashboard.pendingSetupIntent"` → `…IntentX` in HomeView | ✅ |
| `…test_schedulePermissionActionCarriesBothArms` | (c) the permission action always opens Settings | ✅ |
| `…test_tabSeedResolvesTheNineNodesAndRoutesEachToItsTab` | (d) `"commQuiet"` dropped from `TabSeed.nodes` | ✅ (and `…test_theLiveTabArgumentSelectsATabAndSeedsNothing` with it) |

Other pins landed this task, each with its own named mutant in the source: the TitheApp count of
nine plus the three container names and the three shipped roots; the Schedule container naming no
editor and no EventKit write; the Clarity container's allow-list of reads and refusal of every
money-path type; the Community container's `.task` load, `navigationDestination` reader push,
shared push chrome, and the shipped `CommunityEditorial.excerpt(from:)`; `showsTabBar: false` +
`respectsBottomInset: true` on all three; and `-titheTab` seeding nothing.

Ruling R-e's two additions: `RedesignTabsMappingTests.testScheduleMappingMonthIsTheMonthContainingNow`
(fixed `now` of 2026-08-12 → `"August"`; mutant: returning `Copy.month` or an `"MMM"` format), and
the zip-invariant comment at `RedesignScheduleMapping.swift:146-153`.

---

## 4 · Captures

Fixture = `-titheScreen <node>`. Seeded = `-titheSeedTab <node>` (the REAL container in the shipped
shell, node's own bar drawn, plan 4's H6 shape). Live = `-titheTab <node>`, no seed at all.
Script: `scratchpad/lane-tools/capture-tabs.sh`. Shots in
`scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app/build/shots/`.

| node | fixture vs reference | seeded vs fixture (FD-33 gate) | what the seeded shot shows |
|---|---|---|---|
| schedNormal | 1.49% ✓ | 19.905% differ | The real board: "Schedule September", the real week strip (Sept 14–20, Monday ringed), the two seeded rules as shielded blocks (Mon 6:30a, Wed 9:30a), agenda "MONDAY 14 / 1 of 1 shielded", the row "Monday morning · 6:30 AM – 7:30 AM · SHIELDED", and the live rules line naming both. Every differing pixel is live content where the fixture had fixture content. |
| schedEmpty | 0.92% ✓ | 8.552% differ | Same real week, empty grid, "MONDAY 14", "Nothing scheduled.", **no rules row** and no count — the node's own acceptance line, live. |
| schedPerm | 1.18% ✓ | **byte-identical** | The takeover: "Calendar access is off." + "Allow access". CTA clear of the drawn bar. |
| schedUnread | 1.76% ✓ | N/A (G3) | Fixture route only — the `.ephemeral` gate (`TitheApp.swift:481`) blocks the shell before the tab renders. Recorded in the script, not faked. |
| clarNormal | 2.03% ✓ | 22.293% differ | "1h 5m reclaimed all time", two real bars (S, M) with the other five drawn as 4pt **tracks** (the "zero day is a blank track" rule, live), stats 1h 5m / 1h 5m, splits module **absent** (T7), insights module **absent** (the engine has no week of history yet — and no 96pt hole where it would be, R-e), habits card in `unset` with no count. |
| clarEmpty | 1.64% ✓ | **byte-identical** | "Your first session starts the record." + "Start reclaiming". |
| clarUnread | 1.88% ✓ | **byte-identical** | The unreadable takeover — after the seed moved inside the app (§2). |
| commNormal | 2.15% ✓ | 40.617% differ | "Members, this week.", presence "3 reclaiming right now" (the injected snapshot), the first editorial piece with its real `community-<slug>` art and a **three-line excerpt**, the second piece following. **No byline anywhere** (ruling T8). |
| commQuiet | 1.07% ✓ | 11.141% differ | "Quiet, so far." + its sub line + the share row. **No presence block at all** (nil snapshot → G19), no feed. The 11% is exactly the fixture's presence cell, absent. |

`-live` captures (no seed, fresh install, shipped bar):

| shot | what it shows |
|---|---|
| `schedEmpty-live` | The real empty board under the **shipped iOS 26 floating bar**. Nothing under the bar. |
| `clarEmpty-live` | The low-anchored empty block with "Start reclaiming" sitting **fully above** the shipped bar — `respectsBottomInset: true` doing its job (G1). |
| `commNormal-live` | Header, first piece, second piece, top-anchored, after the `GeometryReader` fix. Presence absent (offline → no snapshot → the block disappears, G19). |

Every seeded capture was opened and looked at. **No bottom control sits under the shipped bar in
any of them.** The one thing that passes under the bar is CONTENT (Community's third piece, clipped
at the column's edge) — the same posture the fixture route and the reference PNG have.

All nine fixture shots are within the compare.mjs threshold. Eight carry FD-11 band-attribution
warnings (>1.0%); those are **Phase 8's own pre-existing residuals, not this task's** — the fixture
route is provably unchanged here (three byte-identical fixture↔seeded pairs after every source
change, and the fixture arm of `TitheTabSurface` was never edited).

---

## 5 · pbxproj

`python3 scratchpad/lane-tools/pbxadd.py Tithe.xcodeproj/project.pbxproj <anchor> <path>`, five
files, three anchors, in two invocations:

| file | anchor |
|---|---|
| `Tithe/Debug/TabSeed.swift` | `ObligationSeed.swift` |
| `TitheTests/RedesignTabsFlowPinTests.swift` | `RedesignTabsMappingTests.swift` |
| `Integration/RedesignScheduleTab.swift`, `RedesignClarityTab.swift`, `RedesignCommunityTab.swift` | `RedesignObligationMapping.swift` |

20 lines added to the pbxproj, four per file, fresh 24-hex ids. Verified by the files compiling
into both targets in `final.log`.

---

## 6 · Files changed

**New (5):** `Tithe/Debug/TabSeed.swift`,
`Tithe/Screens/Redesign/Integration/RedesignScheduleTab.swift`, `…/RedesignClarityTab.swift`,
`…/RedesignCommunityTab.swift`, `TitheTests/RedesignTabsFlowPinTests.swift`.
Plus `scratchpad/lane-tools/capture-tabs.sh` (scratchpad is gitignored, as plan 4's and plan 6's
capture scripts are).

**Modified (10):** `Tithe.xcodeproj/project.pbxproj`,
`Tithe/Components/Redesign/TabSurfaceBlocks.swift`, `Tithe/TitheApp.swift`,
`Tithe/Screens/Home/HomeView.swift`, `Tithe/Screens/Redesign/{Schedule,Clarity,Community}Screen.swift`
(the predecessor's kept pass-throughs), `…/Integration/RedesignScheduleMapping.swift` (the zip
comment), `TitheTests/RedesignHomeFlowPinTests.swift`, `TitheTests/RedesignTabsMappingTests.swift`.

**Money path: untouched.** No file in the nine changed; `MoneyPathDigestPinTests` green in every
run. `ConsequenceStore` is READ (`isUnreadable`) and its storage key is written by a DEBUG seed —
neither touches the file.

---

## 7 · Self-review

- **Release is unchanged.** Every one of the four new flag sites carries a bare `#else`
  (`RedesignFlagPinTests` proves it target-wide, 26 sites). Every seed is `#if DEBUG`. The
  fixture route is byte-identical.
- **The `selectedDay` state is inert.** `RedesignScheduleScreen` draws the day strip as static
  columns and offers no tap seam, so the container's `@State selectedDay` is always nil and the
  mapping falls back to today. Kept (the brief names it) with a comment saying exactly that; it is
  where a ruled tap seam (FD-47) would land.
- **`RedesignClarityTab` references `HomeView`.** Deliberate, and the shipped precedent:
  `ReceiptView.swift:152` writes `HomeView.pendingLedgerRouteKey` the same way. The alternative —
  a third home for the key — would put the string in two places, which is exactly what mutant (b)
  is about.
- **The seeded `clarNormal` is thin by construction.** The capture ran on a Monday morning, so
  "this week" honestly contains two days. I rewrote `sessionFixtures()` to anchor today's session
  backwards from `now` rather than skip it when 8am has not arrived (it seeded ONE bar before),
  but nothing seeds a session into the future: a record of time not yet reclaimed would be a lie.
- **`AuditResult.selectedPlatforms` is a `Set`** — sorted before it reaches the mapping
  (`RedesignClarityTab.swift:141`) so the row reads the same on every launch instead of following
  the hash seed.

## 8 · Concerns / carried

1. **The audit card is below the fold on `clarNormal`.** The column is a clipped, unscrolled
   surface, so the seeded `AuditResult`'s rows and "Taken" stamp are not visible in the capture —
   the mapping that builds them is unit-pinned, but they have not been seen on a device. Same is
   true of the fixture route and the reference PNG. Worth a founder look once the column's scroll
   posture is ruled.
2. **Community's tail is unreachable in-shell.** With a definite height and a clip, a real feed's
   third piece onward cannot be reached. The prototype's own container IS a scroll container
   (`Tithe Tabs.dc.html:433`, `padding:30px 30px 180px`), so restoring the scroll in-shell is
   probably right — but it broke the low-anchored degraded states when I tried it, and choosing
   between them is a design decision, not mine. **Recommend a founder/controller ruling**, with
   `commNormal-live` as the evidence.
3. **`schedEmpty` has no add affordance** (G5 / FD-45, carried by the plan): a member under the
   flag with no schedules cannot create one from this tab. Unchanged by this task, restated
   because the live capture makes it concrete.
4. **`commNormal`'s live presence is usually absent**, because the offline simulator cannot reach
   the presence rollup. That is the correct behaviour (G19), but it means the presence cell is
   only ever exercised through the seeded snapshot.
5. **FD-11 band attribution** is outstanding on eight fixture shots, as it was before this task.
   Not introduced here; flagged so it is not read as new.

---

# Fix round 1

Review returned Needs fixes on `0937099`. Every item below is addressed; the three "not in this
round" items (FD-50's `.failed` affordance, the duplicated model→value mapping, the "AUGUST" scope
chip, the unexercised retake cover) were left untouched as instructed.

## Controller ruling (Important 3) — the in-shell arm scrolls

`TabSurfaceBlocks.swift:61-90`. The `GeometryReader` stays; inside it the column is now wrapped in
`ScrollView(.vertical)` with `.scrollIndicators(.hidden)` and `.scrollBounceBehavior(.basedOnSize)`,
and the column carries `.frame(minHeight: proxy.size.height, alignment: .topLeading)`. One shape,
both requirements: a short column fills the viewport so `TitheDegradedBlock` keeps its low anchor;
a long column grows past it and scrolls. Bottom clearance is the ScrollView's own safe-area inset
(this arm does not ignore the bottom edge) — **no magic number**. `RedesignHomeScreen.scrollColumn`
is the precedent; `Tithe Tabs.dc.html:433` is the source's own scroll container. The fixture arm is
untouched.

## Important 1 — a thrown fetch is unreadable, never empty

`RedesignClarityTab.swift:106-126`. `try? … ?? []` replaced with `do/catch`: the catch logs and
sets `sessionsAreReadable = false`, and the resolver input is
`isLedgerUnreadable: !sessionsAreReadable || ConsequenceStore().isUnreadable`. Do-NOT #9 — the
empty state and the unreadable state are different screens; `try?` had collapsed them, so a store
that could not be read told the member they had never run a session.

## Important 2 — the week is Sunday-first on every locale

The summing moved out of the view into a static pure function over `(endedAt, durationSeconds)`
pairs: `RedesignClarityTab.weekTotals(sessions:now:calendar:)` (`:189-205`), which forces
`firstWeekday = 1` before taking the week interval and the weekday index. `TabSeed.sessionFixtures()`
(`TabSeed.swift:161-165`) makes the same override, so the seeded week and the summed week are the
same week on a Monday-first device. Pinned **behaviourally**, not by source scan, because the
helper is now testable without SwiftData.

> **Correction, 2026-09-14 (plan 7 Task 3, from the re-review).** The sentence above overstates
> the `TabSeed.sessionFixtures()` override. That fixture's dates were already anchored to a
> Sunday-first week before the override was added, so setting `firstWeekday = 1` there changes
> nothing it produces — it is **inert**, kept as a statement of intent beside
> `RedesignClarityTab.weekTotals`' own (load-bearing) override. The claim that it "makes the
> seeded week and the summed week the same week on a Monday-first device" is true of
> `weekTotals`, which is the side that is pinned
> (`test_weekTotalsAreSundayFirstOnAMondayFirstCalendar`); it is not evidence about the seed.

## Important 4 — the pin distinguishes the arms

Each container gained `seededScreen()` (`showsTabBar: true, respectsBottomInset: false`, plus the
`.toolbar(.hidden, for: .tabBar)`) and `inShellScreen()` (`showsTabBar: false, respectsBottomInset:
true`), and each body is the one line `if isSeedMode { seededScreen() } else { inShellScreen() }`.
`test_everyContainerRendersItsNodeInShellWithTheShippedBar` now reads each helper's body by name
through a `functionBody(_:_:)` extractor, asserts the opposite pair is absent from each, and pins
the branch line itself — so swapping the call sites kills it.

## Minors

- **(5)** `RedesignClarityTab.swift:36-42`: `state` is now `RedesignClarityScreen.State?`, nil until
  the first `reload()`. While nil the surface draws its ground and the bar and nothing else
  (`:93-99`). **Which option:** "a state that draws nothing until loaded", not the Community
  container's resolve-in-body — resolving here means a SwiftData fetch, and a fetch on every body
  evaluation would be a different defect.
- **(7)** `RedesignTabsFlowPinTests.swift:44-51`: TitheApp's flag sites are counted over
  `codeOnly` source. The number is **8** (five real sites from plans 1 and 5, plus plan 7's three);
  the ninth raw match was a prose mention inside a doc comment, which the stripped count can no
  longer be traded against.
- **(9)** `clarUnread`'s blob now cleans itself up. `TabSeed.restoreSeededLedgerIfPresent()`
  (`TabSeed.swift:115-126`) removes the key **only when its bytes equal the sentinel the seed
  wrote** — a real ledger, or any other corruption, is left exactly as found — and the Clarity
  container calls it on any launch that is not seeding that tab (`RedesignClarityTab.swift:231-240`).
  `capture-tabs.sh` ends with one unseeded `-titheTab clarEmpty` launch that trips it, and both the
  seed's comment and the script say so. No erase is required after a `clarUnread` run.

## Evidence retention

All logs now live in `.superpowers/sdd/2026-09-13-redesign-other-tabs/task-2-logs/`. The round-0
logs the first report cited **did exist** — they were written to this session's scratchpad
(`/private/tmp/claude-501/-Users-irelandmcgill-Tithe/8bfc…/scratchpad/`), which the reviewer could
not see. They have been copied in and prefixed `round0-`:

| file | what it is |
|---|---|
| `round0-red1.log` | the failing run (40 tests, 9 failures) |
| `round0-green1.log`, `round0-green2.log` | 77 / 78 tests, 0 failures |
| `round0-mutants.log` | the four round-0 mutants (12 tests, 6 failures) |
| `round0-final.log` | 120 tests, 0 failures |
| `round0-cap.log` … `round0-cap5.log` | the five capture runs, including the `clarUnread` plist failure and the two rejected layout attempts |
| `round1-green.log` | this round, first green: **123 tests, 0 failures** |
| `round1-mutants.log` | this round's three mutants: **13 tests, 4 failures** |
| `round1-build.log`, `round1-captures.log`, `round1-scroll.log` | the rebuild, the re-captures, the scroll run |
| `round1-final.log` | after the mutant revert: **123 tests, 0 failures**, flag sites 26 |

## Mutants this round

| pin | mutant | died |
|---|---|---|
| `test_clarityTabResolvesAThrownFetchAsUnreadableNeverEmpty` | the catch arm keeps `sessionsAreReadable = true` (i.e. returns `[]` and forgets the failure) | ✅ |
| `test_weekTotalsAreSundayFirstOnAMondayFirstCalendar` | `sundayFirst.firstWeekday = 1` deleted | ✅ |
| `test_everyContainerRendersItsNodeInShellWithTheShippedBar` | the two call sites swapped in `RedesignCommunityTab` | ✅ |

(4 failures for 3 mutants: the thrown-fetch mutant also broke
`test_everyContainerRendersItsNodeInShellWithTheShippedBar`'s Clarity pass, since both live in the
same file the swap mutated. Each mutant's own named pin died.) Reverted by inverse edit; the final
run above is on the reverted tree.

## Re-captures

| pair | number | what it shows |
|---|---|---|
| schedPerm fixture↔seeded | **byte-identical** | the seed arm is provably untouched by the ScrollView change |
| clarEmpty fixture↔seeded | **byte-identical** | same |
| clarUnread fixture↔seeded | **byte-identical** | same |
| clarNormal fixture↔seeded | 704,945 px (22.293%) | unchanged from round 0 — live figures, two bars and five blank tracks |
| commNormal fixture↔seeded | 1,284,370 px (40.617%) | unchanged from round 0 — live editorial, excerpt, no byline |
| schedEmpty fixture↔seeded | 270,411 px (8.552%) | unchanged from round 0 — the real week, no rules row |

Live shots, re-examined:

- **`clarEmpty-live`** — "Your first session starts the record." and "Start reclaiming" are still
  **low-anchored**, the CTA sitting clear above the shipped floating bar. This is the shape the
  ScrollView broke when it was tried without `minHeight`; with it, the degraded block is unchanged.
- **`schedEmpty-live`** — the real empty board, top-anchored, nothing under the bar.
- **`commNormal-live`** — top-anchored at the surface's own top: eyebrow, "Members, this week.",
  the first piece with its art and excerpt, the second piece following. No presence block (offline
  → no snapshot → G19 hides it).
- **`commNormal-live-scrolled`** (new, the ruling's ask — scrolled on the live sim with three
  drags) — **the tail is reachable**: the last two pieces and the "Show where yours went. / SHARE"
  row, the share row resting fully above the shipped bar. This is the defect the ruling fixes; it
  is closed.

## Concerns after this round

1. Community's content scrolls under the STATUS bar (no top inset). That is the node's own posture
   — the surface deliberately ignores the top edge and starts its content region at 62pt — and it
   matches the fixture route, so it is recorded rather than changed.
2. `clarNormal` is still thin (a Monday capture: this week honestly holds two days) and its audit
   card still sits below the fold; now that the in-shell arm scrolls, a member can reach it, but
   the fixture-route capture cannot show it.
3. The three carried items (FD-50, the duplicated mapping, the "AUGUST" chip, the retake cover)
   remain untouched for Task 3's report, as instructed.
