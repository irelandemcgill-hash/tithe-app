# Plan 7 (Other tabs) — final review fix wave

Branch `redesign-2026-09`, checkout `~/Tithe`. Start HEAD `9f61031` (tree clean), end HEAD
`2fc121e` — **one commit**, code + docs + floor together, by the controller's instruction.
Logs: `.superpowers/sdd/2026-09-13-redesign-other-tabs/fix-wave-logs/`.

No subagents. No push, reset, stash, clean, or `git checkout --`. None of the nine money-path
files touched (`MoneyPathDigestPinTests` green in every run). No member-facing string added,
altered, or removed.

---

## 1. Code findings

### F1 (Important 1) — the calendar-permission fact was never invalidated

**Was.** `RedesignScheduleTab.isCalendarPermissionMissing` was a computed property read during
body evaluation. Neither `EKEventStore.authorizationStatus(for:)` nor
`AppGroup.defaults.bool(forKey:)` publishes, and `CalendarService` has no `@Published` for it, so
nothing invalidated the body. The member's path back from a revoked grant runs through
Settings.app — they would have returned with access restored and found the takeover still up. The
`.notDetermined` arm additionally threw the result away: `Task { _ = await
calendarService.requestCalendarAccess() }`.

**Now** — the shipped root's own shape (`Tithe/Screens/Schedules/ScheduleMonthView.swift:58-60`,
`:106-108`, `:178-183`):

- `Tithe/Screens/Redesign/Integration/RedesignScheduleTab.swift:38` — `@State private var permissionMissing = false`
- `:30` — `@Environment(\.scenePhase) private var scenePhase`
- `:53` — `.onAppear(perform: refreshPermission)`
- `:54-56` — `.onChange(of: scenePhase) { _, phase in if phase == .active { refreshPermission() } }`
- `:97-102` — `refreshPermission()`, calling `ScheduleMonthView.isCalendarPermissionMissing(syncEnabled:authorizationStatus:)`
- `:105-113` — `applyPermission(missing:)`, the ONE writer, so ruling R-c's DEBUG seed
  (`TabSeed.forcesPermissionMissing`) is OR'd in exactly once, still `#if DEBUG` only
- `:120` — the resolver now reads `isCalendarPermissionMissing: permissionMissing`
- `:141-147` — `Task { @MainActor in let granted = await calendarService.requestCalendarAccess();
  applyPermission(missing: calendarSyncEnabled && !granted) }` — the result is bound and written
  back on the main actor

**Pin.** `RedesignTabsFlowPinTests.test_schedulePermissionIsStateRefreshedOnAppearAndOnForeground`
(comment-stripped source scan): the container names `permissionMissing` as `@State`, names
`scenePhase` in the environment, names `refreshPermission` in BOTH the appear site and the
scene-change site, resolves off the state, does NOT contain `_ = await
calendarService.requestCalendarAccess()`, and DOES bind `let granted = …` and assign it.

**Mutant (named).** The `.onChange(of: scenePhase)` block deleted.
**Evidence** — `fix-wave-logs/mutant-A.log`:

```
error: -[TitheTests.RedesignTabsFlowPinTests test_schedulePermissionIsStateRefreshedOnAppearAndOnForeground]
  : XCTAssertTrue failed - and on every scene-phase change — the Settings.app round trip
  : XCTAssertTrue failed - the scene-change site names refreshPermission for the .active phase
```

Reverted by inverse edit; green on the reverted tree (`focused-final.log`).

---

### F2 (Important 3) — button semantics on the two navigation triggers

Both elements NAVIGATE and were bare `.onTapGesture`s: they announced as static text / a named
image, with no button trait, no VoiceOver activation, and no Full Keyboard Access focus.

**Clarity's "Retake"** (`Tithe/Screens/Redesign/ClarityScreen.swift:354-363`) is now a `Button` with
`.buttonStyle(.plain)`, plus `.frame(minHeight: Metrics.auditRetakeHitHeight)` (44,
`ClarityScreen.swift:816`) and `.contentShape(Rectangle())` INSIDE the label, after the padding.
The drawn label is a 21.75pt `.bodyMedium15` box plus 2 × 6pt = 33.75pt; the frame raises the hit
target only, and the enclosing row aligns `.firstTextBaseline`, so the drawn text keeps its
baseline. Verified by capture, not by argument (§4).

**The Community feed cell** (`Tithe/Screens/Redesign/CommunityScreen.swift:161-166`) is
`feedCell(item)` (extracted, `:172`) carrying `.accessibilityAddTraits(.isButton)` +
`.accessibilityAction { openItem(item.id) }` + the existing `.onTapGesture`.

**It is deliberately NOT a `Button`, and that was measured, not assumed.** The first build DID use
a `Button` there. It turned an existing pin RED:

```
error: -[TitheTests.RedesignCorpusAccessibilityTests testTheCommunityFeedPhotographsAnnounceAsNamedImages]
  : expected exactly one element labelled "A player walking off a clay court", found 0
  (present: [… "A player walking off a clay court, Six mornings off the feed, and the court by seven., Nadia" …])
```

A `Button` with a composite label collapses the cell into ONE accessibility element with a
combined label and deletes the photograph's own element — and `Tithe Tabs.dc.html:692` declares
that photograph `role="img" aria-label="{{ f.alt }}"`, which the corpus round pinned. The brief's
fallback (`.isButton` + an explicit label) was taken, but **without** `.accessibilityElement(children:
.combine)`, because `.combine` collapses the tree the same way the `Button` did. The trait plus an
explicit action gives the same activation and the same keyboard focus while the photograph keeps
its `role="img"` element. Both pins are green together. (Log: `fix-wave-logs/focused-1.log` is the
RED Button build; `a11y-probe.log` is the fallback, 13 tests / 0 failures.)

**Pin.** `RedesignCorpusAccessibilityTests.testTheTabScreensNavigationTriggersAnnounceAsButtons` —
a LIVE UIKit read (the class's own `UIHostingController` harness with the accessibility automation
switch attached), not a source scan: the element labelled `Copy.auditRetake` carries `.button`,
and for each fixture feed item some element carrying its line or its alt carries `.button`.

**Mutants (named), one per half** — each run alone so the attribution is real:

| mutant | log | evidence |
|---|---|---|
| "Retake" reverted to `.onTapGesture` | `mutant-B.log` | `XCTAssertTrue failed - "Retake" presents the shipped audit retake but does not announce as a button` |
| the cell's `.isButton` + `.accessibilityAction` removed | `mutant-C.log` | `… no element carrying its text announces as a button (buttons present: [])`, three times |

Both reverted by inverse edit.

---

### F3 (Important 4) — the render rules are single-sourced

**Was.** The bodies reimplemented the rules inline over `content` (`effectiveEvents`,
`effectiveAgendaRows`, the rules-line guard, `effectiveItems`) while `OtherTabsPinTests` and
`RedesignCorpusAccessibilityTests` pinned statics that answered off `Fixture` — rules nothing
rendered. Either side could drift with every test green.

**Now**, `internal static` functions over `(state:content:)` that the bodies call:

| rule | definition | body call site |
|---|---|---|
| `RedesignScheduleScreen.rulesLine(state:content:)` | `ScheduleScreen.swift:64-66` | `:329` (`if let ruleLine = Self.rulesLine(…)`) |
| `RedesignScheduleScreen.weekEvents(state:content:)` | `:69-71` | `:107-109` (`effectiveEvents`) |
| `RedesignScheduleScreen.agendaRows(state:content:)` | `:74-76` | `:111-113` (`effectiveAgendaRows`) |
| `RedesignCommunityScreen.feedItems(state:content:)` | `CommunityScreen.swift:58-60` | `:158` (`ForEach`) |
| `RedesignClarityScreen.showsStandardTrack(lens:scope:)` | `ClarityScreen.swift:133-135` | `:468` (already the body's) |

`rulesLine` folds BOTH of the body's conditions (`state != .empty` AND a non-nil rule sentence)
into one function returning the line or nil, so the row's absence has one source. Deleted:
`showsRules(_:)`, `weekEvents(_:)`, `agendaRows(_:)`, `feedItems(_:)`, and the no-argument
`showsStandardTrack` — every one of them dead once the body routed through the new form.

**Pins re-pointed** (same behavioural assertions, plus a "the rule answers off `content`, never
off `Fixture`" half that the old shape could not express):

- `OtherTabsPinTests.testScheduleEmptyOmitsTheRulesRowRatherThanEmptyingIt` (`:83-107`)
- `OtherTabsPinTests.testClarityStandardTrackIsAbsentAtTheAllTimeScope` (`:158-166`)
- `OtherTabsPinTests.testCommunityQuietShowsNoFeedAndNoStandIn` (`:210-221`)
- `RedesignCorpusAccessibilityTests.testTheWeekGridNamesEveryEventWithItsOwnTitle` (`:270-272`)

**Mutants (named), one per rule** — `mutant-A.log` and `mutant-B.log`:

| mutant | evidence |
|---|---|
| `weekEvents`: `state == .empty ? [] : content.events` → `content.events` | `testScheduleEmptyOmitsTheRulesRowRatherThanEmptyingIt : XCTAssertTrue failed - an empty schedule draws no event blocks` |
| `rulesLine`: `state == .empty ? nil : content.ruleLine` → `content.ruleLine` | `… : XCTAssertNil failed: "Morning routine, Deep work and Gym are shielded automatically, every week." - the rules row is absent when the schedule is empty, not emptied` |
| `feedItems`: `state == .quiet ? [] : content.items` → `content.items` | `testCommunityQuietShowsNoFeedAndNoStandIn : XCTAssertTrue failed - the quiet state shows no feed item` |

`HomeCopyPinTests`, `ObligationScreensPinTests` and `OtherTabsPinTests` all green (§5).

---

### F4 (Minor 5 + 6) — the seed hook is DEBUG-only, and the teardown is launch-scoped

**Was.** `TitheApp.swift` attached `.onAppear { #if DEBUG … #endif }` unconditionally, so a
Release build compiled an empty `.onAppear { }` on the shell — the one non-byte-identical Release
site this plan introduced (global constraint 2).

**Now** (`Tithe/TitheApp.swift:621-647`) the directive wraps the MODIFIER (`#if DEBUG` … `.onAppear
{ … }` … `#endif`, a postfix-member-chain `#if`), so Release carries no modifier at all. Inside
that hook, `TabSeed.restoreSeededLedgerIfPresent()` is now called at LAUNCH (`:644`), guarded by
`TabSeed.node(arguments:) != "clarUnread"` so the one launch that is seeding that node is not
immediately undone. `RedesignClarityTab.seedIfNeeded()` **keeps** its own call — by the time the
tab appears the key is already gone, so the call is idempotent and the tab route is unchanged.
(Stated explicitly, per the brief: the tab call was KEPT.)

**Pin.** `RedesignTabsFlowPinTests.test_theSeedHookIsCompiledOnlyInDebug` — code-only source: it
locates the hook's body, walks back to the enclosing `.onAppear {`, then back to the nearest
`#if DEBUG`, and asserts that directive is not closed before the modifier and that no `#if DEBUG`
survives inside the closure. It also asserts the launch-scoped restore and its `clarUnread` guard.

**Mutant (named).** The `#if DEBUG` moved back inside the closure.
**Evidence** — `mutant-A.log`:

```
error: -[… test_theSeedHookIsCompiledOnlyInDebug] : XCTAssertFalse failed
  - the #if DEBUG above the seed hook is already closed — the modifier compiles in Release
  - the directive wraps the modifier, not its body
```

---

### F5 (Minor 8) — `agendaRows.title` asserted

`TitheTests/RedesignTabsMappingTests.swift:35` now asserts
`content.agendaRows.map(\.title) == RedesignScheduleScreen.Fixture.agendaRows.map(\.title)` in the
fixture-identity test. `title` was the one `AgendaRow` field the test did not check, and it is the
row's only member-facing sentence.

**Mutant (named).** `RedesignScheduleContent.fixture` builds each `AgendaRow.title` from `$0.state`.
**Evidence** — `mutant-A.log`:

```
error: -[… testScheduleContentFixtureMatchesTheScreensFixtureFieldForField] : XCTAssertEqual failed:
  ("["Shielded", "Shielded", "Shield this", "Shielded"]")
  is not equal to ("["Morning routine", "Deep work", "Prep for board meeting", "Tithe hour"]")
```

---

## 2. The walk (Minor 10) — the cross-tab start intent, on a device, for the first time

Ruling T5 had never been exercised outside the pins. Fresh install on `tithe-p3-sim`
(`21BBED78-…`), status bar overridden to 9:41, launched
`env SIMCTL_CHILD_TITHE_SESSION_PHASE=idle xcrun simctl launch … --args -titheSeedTab clarEmpty`.

- `build/shots/clarEmpty-intent-before.png` — the seeded Clarity empty state as expected: "Your
  first session starts the record." / "What you reclaim, and where it goes, will show here." /
  the "Start reclaiming" pill, with the node's own tab bar drawn (seed mode, plan 4's H6 shape).
- Tapped "Start reclaiming" at (201, 710) device points.
- `build/shots/clarEmpty-intent-home.png` — **the expected result, first time, with no change to
  the consumer's trigger.** The app is on Home (tab 0) with the **shipped setup flow presented
  over it**: the `FUTURE ⌄` path chip and "Savings account", the "$10 / What's your attention
  worth?" amount slider ($10–$200), TIME TO RECLAIM (Date Today, Starts Now, Ends 8:32 AM, Length
  45m ›), SHIELDED (Select apps ›, Shield during calendar events toggle) and the shipped "Start
  reclaiming" CTA, with an X to dismiss.

So `selectedTab = 0` + `HomeView.pendingSetupIntentKey` → `beginSetupFlow()` under ruling R-a's
idle guard works end to end. `onAppear` DID fire on the tab change; the fallback the brief named
(`HomeView`'s `pendingLedgerRouteKey` consumer on the phase change) was not needed and **nothing
was changed**. No finding to report other than the success.

**Safety.** The CTA was never tapped. Nothing was submitted. No money surface was touched, and no
money movement was executed or simulated. Sign in with Apple was never driven.

**Recorded, not a new FD:** the builder is shipped chrome inside a redesigned surface — the same
class already recorded in the plan report §8 for the `AuditRetakeView` cover.

---

## 3. Docs (same commit)

**D1 (Important 2) — P-13.** Ruling T3 substituted the member-facing source label `"Calendar"`
(`RedesignScheduleMapping.swift:175`, drawn only when calendar sync is on, else omitted) for the
node's own `"Google Calendar"` (`ScheduleScreen.swift:394`). The reason is sound — the shipped data
names no provider; `CalendarService` reads whatever EventKit exposes — but it is a member-facing
string that P-9 to P-12 do not cover and that no one routed to the founder. **The code is not
changed.** Registered as:

- `part2-plan7-report.md` §8, Founder block: **P-13**, with the two literals, the reason, the
  options, and the note that it is flag-gated.
- `.planning/FOUNDER-OPEN-DECISIONS.md`, FD-46's row: a dated 2026-09-14 line pointing at P-13.
- `part2-plan7-report.md` §5: a dated note that **T3 contradicted the plan's own global constraint
  3** ("Copy is FINAL … no other member-facing string is added") — a plan defect, caught at
  whole-plan review, with the lesson (a ruling that adds a string must name the constraint it
  amends, in the ruling's own text).

**D2 (Minor 7) — citation drifts** in `part2-plan7-report.md`: `RedesignClarityTab.swift:135` →
`:156` for `splits: []` (the real line); `MoneyPathDigestPinTests.swift:1-38` → `:1-40` (the file
is 40 lines).

**D3 — `## 6b. Final review fix wave (2026-09-14)`** added to `part2-plan7-report.md` between §6
and §7: the findings table with file:line, the new-pins-and-mutants table, the walk, the fixture
re-diff numbers, the suite/floor arithmetic, and **Minor 9 (the redundant insights guard)** and
**Minor 12 (`RedesignPushChrome`'s navigator group)** parked with the controller's ruling
*harmless, carried*. §7's commit list updated. **Minor 11** registered as a dated line on FD-44's
row in `FOUNDER-OPEN-DECISIONS.md`: on the tabs the top edge is worse than on Home — a member-facing
sentence (the first feed excerpt line) runs behind the Dynamic Island in
`commNormal-live-scrolled.png`, where Home puts only a date and the monogram.

---

## 4. Captures

Re-captured on the fixture route (`-titheScreen <node>`) with the fix-wave build, on a fresh
install, status bar 9:41:

| node | fixture vs the drop reference (`compare.mjs`) | vs the pre-fix-wave capture |
|---|---|---|
| `clarNormal` | **2.03% ✓** (threshold 2.5%) | **byte-identical** (`cmp`) |
| `commNormal` | **2.15% ✓** (threshold 4.5%) | **byte-identical** (`cmp`) |

Both numbers are exactly this plan's own table, unchanged — and the byte-identity is the stronger
statement: not one pixel moved. The 44pt hit frame on "Retake" is invisible because the audit card
sits below the at-rest fold on every capture route (recorded in the report §8 before this wave),
and the Community cell's change is a trait, not a view. FD-11 band-attribution debt on these two
shots is unchanged and still outstanding, exactly as before.

Note on method: `compare.mjs` reads `build/shots/<node>.png`, which `capture-tabs.sh` fills with
the SEEDED shot — so the fixture number is produced by copying `<node>-fixture.png` over it for the
run and restoring the seeded shot afterwards (both seeded shots restored, verified).

---

## 5. Tests, floor, ship check

**Focused set** (lane sim `21BBED78-…`, DerivedData `tithe-redesign-p3`,
`COMPILATION_CACHE_ENABLE_CACHING=NO`): `RedesignTabsFlowPinTests`, `RedesignTabsMappingTests`,
`RedesignFlagPinTests`, `RedesignHomeFlowPinTests`, `OtherTabsPinTests`, `HomeCopyPinTests`,
`ObligationScreensPinTests`, `MoneyPathDigestPinTests`, `RedesignCorpusAccessibilityTests` —
**96 tests, 0 failures** (`focused-final.log`, the reverted tree after every mutant).

**Full suite**, `xcrun simctl shutdown all` + `xcrun simctl erase 21BBED78-…` first, result bundle
`fix-wave-logs/full-suite.xcresult`, `xcrun xcresulttool get test-results summary`:

```
result: Passed   total: 2254   passed: 2250   skipped: 4   failed: 0   expectedFailures: 0
device: tithe-p3-sim (iPhone 16 Pro), iOS 26.5
```

**Floor arithmetic.** 2251 (plan 7's floor) + 2 (`RedesignTabsFlowPinTests` 13 → 15:
`test_schedulePermissionIsStateRefreshedOnAppearAndOnForeground`,
`test_theSeedHookIsCompiledOnlyInDebug`) + 1 (`RedesignCorpusAccessibilityTests` 12 → 13:
`testTheTabScreensNavigationTriggersAnnounceAsButtons`) = **2254**, matching the measured total
exactly. No test deleted or renamed; `OtherTabsPinTests` (17), `RedesignTabsMappingTests` (28) and
the other re-pointed classes gained assertions inside existing functions without changing their
counts. `MIN_IOS_TESTS` 2251 → 2254 (`scripts/ship-check.sh:74`), history entry appended to
`scripts/ship-check-history.md` — which also records that the bump rides in this single commit
rather than its own `chore(gate):` commit, by the controller's one-commit instruction.

**Ship check**, `xcrun simctl shutdown all` + `xcrun simctl erase EA1F7DA0-…` first, then
`bash scripts/ship-check.sh` with the script's defaults (`fix-wave-logs/ship-check.log`):

```
=== iOS tests (iPhone 17) ===   Executed 2254 tests, with 4 tests skipped and 0 failures (0 unexpected)
=== Backend tests ===           Test Suites: 9 passed, 9 total   Tests: 104 passed, 104 total
=== Release build ===           (clean)
=== Amount clamp literals ===   (clean)
=== VERDICT ===                 PASS — automated invariants hold.
```

(The CoreData "Failed to stat path … default.store" lines in the iOS section are the erased
device's first-launch app-group noise and predate this wave; the run reported 0 failures.)

---

## 6. Concerns

1. **The Community feed cell is not a `Button`.** It carries `.isButton` + an explicit
   accessibility action, which gives activation and keyboard focus, but it is not a first-class
   control and a future reader may "fix" it into a `Button` and silently delete the photograph's
   `role="img"` element again. The comment at `CommunityScreen.swift:152-160` names the measurement
   and the RED pin so the next person hits the evidence, not the surprise. The real resolution is a
   founder/designer call on whether the photograph should stay a separately focusable image at all
   once the cell is a control — not this wave's to make.
2. **P-13 is one of several member-facing strings ruling T3's class can produce.** The source label
   is the one that renders today; an FD-46 ruling that draws real calendar events would bring more.
3. **The floor bump is not in its own `chore(gate):` commit**, against `ship-check.sh`'s own header
   instruction, because the brief required one commit. Recorded in `ship-check-history.md`.
4. **FD-11 band attribution** remains outstanding on both re-diffed shots, unchanged by this wave.
