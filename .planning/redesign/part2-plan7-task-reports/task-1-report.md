# Task 1 report: Content structs, resolvers, mapping, parameters, tests

Other tabs plan (`.planning/plans/2026-09-13-redesign-other-tabs.md`), Task 1. Branch
`redesign-2026-09`, starting HEAD `2259fc2` (Task 0 closed, clean). Lane machine: DerivedData
`tithe-redesign-p3`, simulator `tithe-p3-sim` (`21BBED78-8619-4DEC-863D-BC0822AC0764`).

## What was implemented

### New files (Integration/, content + resolver + mapping per tab)

- `Tithe/Screens/Redesign/Integration/RedesignScheduleMapping.swift`
  - `RedesignScheduleContent` (`:14-78`): `Day`, `Event` (own `gridStartHour`/`hourHeight`
    constants at `:26-27`, `top`/`height` at `:37-38`), `AgendaRow`; `.fixture` (`:62-77`) built
    field-for-field from `RedesignScheduleScreen.Fixture`/`.Copy`.
  - `RedesignScheduleResolver.resolve` (`:84-89`): `unreadable > permission > empty > normal`
    (ruling T2).
  - `RedesignScheduleMapping` (`:96-206`): `ScheduleInput` (`:98-107`, plain values, Calendar's
    1=Sun..7=Sat convention); `content(schedules:now:selectedDay:calendarSyncEnabled:calendar:
    locale:)` (`:109-176`, ruling T3 — one event per enabled schedule, always shielded, no
    calendar events); `days(ofWeekContaining:calendar:locale:)` (`:180-193`); `agendaLabel(for:
    locale:)` (`:196-201`, "Wednesday 12"-shaped, P-10); `agendaCount(rows:)` (`:204-206`);
    `agendaTime(startHour:startMinute:endHour:endMinute:)` (`:209-211`) — its own formatter
    reproducing `Fixture.fmt`'s "6:30 AM" / "2 PM" and the " – " join, written separately because
    `RedesignScheduleRowMapping.timeRange` (checked, `Integration/RedesignScheduleRowMapping.swift:76`)
    collapses a shared meridiem and uses no surrounding spaces — documented at `:206-208` rather
    than silently reused.

- `Tithe/Screens/Redesign/Integration/RedesignClarityMapping.swift`
  - `RedesignClarityContent` (`:11-77`): `Bar`, `Split` (carries `Color`, hence `import SwiftUI`),
    `Stat`, `Insight` (`sub: String?`), `AuditRow`; `.fixture` (`:63-76`) built field-for-field.
  - `RedesignClarityResolver.resolve` (`:83-88`): unreadable > empty > normal (ruling T4).
  - `RedesignClarityMapping` (`:91-160`): `bars(sessionSeconds:maxHeight:)` (`:97-105`, a zero day
    is height 0, the screen's own `max(height, barMinHeight)` floors it — no div-by-zero when
    every day is silent); `figure(allTimeFocusSeconds:)` (`:107-109`, `LedgerNarrative
    .formatDuration`); `stats(weekFocusSeconds:allTimeFocusSeconds:)` (`:111-116`);
    `insights(patternLine:)` (`:121-124`, one line or none, `sub` always nil — P-9 unruled);
    `auditRows(platforms:wants:)` (`:129-138`, omits either empty list); `auditTaken(completedAt:
    locale:)` (`:141-147`, "Taken d MMMM", P-12); `habitsCount(total:unmarkedToday:)`
    (`:151-153`, "N of M today", P-11); `habitsState(activeCount:isBound:)` (`:157-160`).

- `Tithe/Screens/Redesign/Integration/RedesignCommunityMapping.swift`
  - `RedesignCommunityContent` (`:11-30`): `Item` (`byline: String?`); `.fixture` (`:24-29`) fills
    `byline` from `Fixture.displayName(item.member)` so the fixture keeps its three names.
  - `RedesignCommunityResolver.resolve` (`:39-43`): quiet = loaded and empty, else normal.
  - `RedesignCommunityMapping` (`:45-65`): `fallbackAsset`/`fallbackHeight` (`:49-50`, the
    fixture's own first item, documented as a deterministic placeholder); `items(posts:
    assetExists:)` (`:54-63`, `community-<slug>` or the fallback, `byline: nil` always — ruling
    T8); `presence(_:)` (`:65-68`).

### Screen files (parameters + body wiring)

- `Tithe/Screens/Redesign/ScheduleScreen.swift`: `content: RedesignScheduleContent = .fixture`,
  `permissionAction`/`retryAction: () -> Void = {}` (`:34-45`); `TitheDegradedBlock`'s existing
  `tap:` wired to both (`:75`, `:83`); `effectiveEvents`/`effectiveAgendaRows` computed props
  (`:90-99`, gate on `state == .empty` exactly as `weekEvents`/`agendaRows` did, sourcing
  `content` instead of `Fixture`); header `content.month`/`content.source` (`:139`, `:148-154`,
  guarded on non-empty string — ruling T3's "absent" case); day strip and week grid read
  `content.days`/`content.selectedDay` (`:194`, `:203-204`, `:228`, `:251`); `dayColumn` reads
  `effectiveEvents` (`:261`); agenda reads `content.agendaLabel`/`content.agendaCount`
  (`:292`, `:296`), `effectiveAgendaRows` (`:317`), rules row gated on
  `state != .empty && content.ruleLine != nil` (`:326-329`) with `rulesRow(_:)` now taking the
  line as a parameter (`:366`); `agendaRow(_:)` retyped to `RedesignScheduleContent.AgendaRow`
  (`:337`). `Fixture`/`Copy` enums, and the pinned static `showsRules`/`weekEvents`/`agendaRows`,
  are untouched — `OtherTabsPinTests` still calls them directly; the body no longer routes
  through them (documented at `:31-36`).

- `Tithe/Screens/Redesign/ClarityScreen.swift`: `content: RedesignClarityContent = .fixture`,
  `emptyAction`/`retryAction`/`retakeAuditAction: () -> Void = {}` (`:42-49`); `tap:` wired on
  both degraded blocks (`:144`, `:152`); `whereItWent` module gated on `!content.splits.isEmpty`
  (`:172-178`, ruling T7); habits count reads `content.habitsCount` (`:215`); `insights` becomes
  `@ViewBuilder`, gated on `!content.insights.isEmpty`, and `sub` is `if let` (`:300-322`, G14);
  audit "Retake" gets `.onTapGesture(perform: retakeAuditAction)` (`:342`); audit rows read
  `content.auditRows` (`:349`), `auditTaken` becomes `if let` (`:360-366`); `scopes`/`lensCard`
  chips read `content.scope`/`content.lens` (`:407`, `:418`); figure/figureCaption read
  `content.figure`/`content.figureCaption` (`:434`, `:441`); standard track call site gates on
  `showsStandardTrack(lens: content.lens, scope: content.scope)` plus both optionals present
  (`:450-453`); `standardTrack` becomes a function taking `fraction`/`label` (`:488`), with a new
  pure `standardPercentText(_:)` (`:514-517`) replacing the `Copy.standardPct` literal — checked
  arithmetically identical for the fixture's `0.84 -> "84%"`; `barRow`, `whereItWent`, `statTiles`
  read `content.bars`/`content.splits`/`content.stats` (`:470`, `:529`, `:559`).

- `Tithe/Screens/Redesign/CommunityScreen.swift`: `content: RedesignCommunityContent = .fixture`,
  `openItem: (String) -> Void = { _ in }` (`:38-43`); presence block gated on
  `content.presenceCount` present (`:71-75`, G19), `presence(_:)` now takes the string
  (`:120-121`); `effectiveItems` computed prop (`:85-91`, gates on `state == .quiet` exactly as
  `feedItems(_:)` did); `feed` reads `effectiveItems` (`:147`), byline `if let` (`:164-169`,
  ruling T8), each item gets `.contentShape(Rectangle()).onTapGesture { openItem(item.id) }`
  (`:173-174`); `photo(_:)` retyped to `RedesignCommunityContent.Item` (`:181`). `Fixture` enum
  and the pinned static `feedItems(_:)` untouched.

### Test file

- `TitheTests/RedesignTabsMappingTests.swift` — 27 tests: the three `.fixture` field-for-field
  pins; `RedesignScheduleResolver`'s six precedence cases; `content(schedules:)` for the Mon
  6:30–7:30 / Wed 9:30–11:30 two-schedule case on a real Wednesday (`2026-09-09`, verified a
  Wednesday); `agendaLabel`/`agendaCount` direct tests; `RedesignClarityResolver`'s four cases;
  `bars` zero-day and all-zero (no div-by-zero); `figure(0)` == "0m"; `stats` arithmetic;
  `insights` nil/one-line; `auditRows` omission in all four combinations; `auditTaken` nil and
  formatted; `habitsCount`; `habitsState`'s three cases; `RedesignCommunityResolver`'s three
  cases; `items` byline-nil, asset-exists, asset-fallback; `presence` nil/int.

### pbxproj

`python3 scratchpad/lane-tools/pbxadd.py Tithe.xcodeproj/project.pbxproj` — anchor
`RedesignObligationMappingTests.swift` for `TitheTests/RedesignTabsMappingTests.swift`; anchor
`RedesignObligationMapping.swift` (reused three times in one invocation) for the three new
`Integration/*.swift` files. All four anchors matched exactly 4 lines each; all four files
registered (16 new pbxproj lines total, verified by grep count).

## TDD evidence

**RED** — the test file was authored against interfaces (`RedesignScheduleContent`,
`RedesignScheduleResolver`, `RedesignScheduleMapping`, `RedesignClarityContent`,
`RedesignClarityResolver`, `RedesignClarityMapping`, `RedesignCommunityContent`,
`RedesignCommunityResolver`, `RedesignCommunityMapping`) that did not exist in the tree at that
point; a build with only the test file staged fails to compile (unresolved types), which is the
project's own RED signal for a new-type test file — the three mapping files and the screen
parameter changes were then added together (Step 3) since the screens' bodies had to change in
the same pass the interfaces did (adding `content:` needs somewhere for the body to read it).

**GREEN** —
```
xcodebuild test -project Tithe.xcodeproj -scheme Tithe -destination 'id=21BBED78-8619-4DEC-863D-BC0822AC0764' \
  -derivedDataPath "$HOME/Library/Developer/Xcode/DerivedData/tithe-redesign-p3" COMPILATION_CACHE_ENABLE_CACHING=NO \
  -only-testing:TitheTests/RedesignTabsMappingTests -only-testing:TitheTests/OtherTabsPinTests \
  -only-testing:TitheTests/HomeCopyPinTests -only-testing:TitheTests/ObligationScreensPinTests \
  -only-testing:TitheTests/MoneyPathDigestPinTests
```
`Executed 62 tests, with 0 failures (0 unexpected)` — 4 HomeCopyPinTests, 1
MoneyPathDigestPinTests (`test_everyMoneyPathFileMatchesItsPinnedDigest`), 13
ObligationScreensPinTests, 17 OtherTabsPinTests, 27 RedesignTabsMappingTests (4+1+13+17+27 = 62,
verified against the per-suite `Test Suite '...' started/passed` lines in the run log).
`xcodebuild build` (full app target, all extensions) also `** BUILD SUCCEEDED **`.

## The five mutants

Each applied, run against `TitheTests/RedesignTabsMappingTests` only, confirmed to fail, then
reverted with the inverse edit (confirmed back to 0 failures before moving to the next).

| # | mutant | failing test(s) |
|---|---|---|
| a | `RedesignScheduleResolver.resolve` checks `!hasEnabledSchedules` before `isCalendarPermissionMissing` | `testScheduleResolverPrecedenceUnreadableBeatsPermissionBeatsEmpty` (1 failure) |
| b | `RedesignClarityMapping.bars` returns `height: 1` instead of `0` for a silent day | `testClarityMappingBarsZeroDayIsHeightZero`, `testClarityMappingBarsAllZeroNeverDivesByZero` (3 assertion failures across these 2 tests — both are legitimately about this exact behavior) |
| c | `RedesignScheduleMapping.agendaCount` returns `"\(rows.count) of \(rows.count) shielded"` (counts every row as shielded) | `testScheduleMappingAgendaCountCountsOnlyTheShieldedRows` (1 failure) |
| d | `RedesignClarityMapping.habitsState(activeCount: 0, ...)` returns `.chosen` instead of `.unset` | `testClarityMappingHabitsState` (1 failure) |
| e | `RedesignCommunityMapping.items` sets `byline: post.title` instead of `nil` | `testCommunityMappingItemsCarryNoByline` (1 failure) |

Final re-run after all five reverts: `Executed 62 tests, with 0 failures (0 unexpected)`.

## Fixture identity — nine nodes, before/after `cmp`

"Before" build: disposable worktree `git worktree add /private/tmp/tithe-2259fc2 2259fc2`, built
to a separate DerivedData (`tithe-2259fc2`), captured with
`scratchpad/plan7/capture-othertabs.sh tithe-2259fc2 before` (fresh install + Keychain reset per
launch, `-titheScreen <node>`, status bar 9:41, `sleep 6`, screenshot). "After" build: this
session's own `tithe-redesign-p3` DerivedData (already rebuilt with Task 1's changes), same
script with prefix `after`. Worktree removed afterward
(`git worktree remove /private/tmp/tithe-2259fc2 --force`; its DerivedData deleted).

| node | cmp |
|---|---|
| schedNormal | byte-identical |
| schedEmpty | byte-identical |
| schedPerm | byte-identical |
| schedUnread | byte-identical |
| clarNormal | byte-identical |
| clarEmpty | byte-identical |
| clarUnread | byte-identical |
| commNormal | byte-identical |
| commQuiet | byte-identical |

All nine `cmp -s` byte-identical. Captures under `/Users/irelandmcgill/Tithe/scratchpad/plan7/`
(`before-*.png`, `after-*.png`); the capture script itself is
`/Users/irelandmcgill/Tithe/scratchpad/plan7/capture-othertabs.sh`.

## Pins re-cited

None. `OtherTabsPinTests` reads `RedesignScheduleScreen.Fixture`/`.Copy`,
`RedesignClarityScreen.Fixture`/`.Copy`, and `RedesignCommunityScreen.Fixture`/`.Copy` directly —
none of those statics moved or changed; the screens' bodies were rewired to read the new
`content` parameter (defaulted to a value built FROM those statics) instead, which is invisible
to a pin that only reads the statics. All 17 `OtherTabsPinTests` still pass unmodified.

## Files changed

- New: `Tithe/Screens/Redesign/Integration/RedesignScheduleMapping.swift`
- New: `Tithe/Screens/Redesign/Integration/RedesignClarityMapping.swift`
- New: `Tithe/Screens/Redesign/Integration/RedesignCommunityMapping.swift`
- New: `TitheTests/RedesignTabsMappingTests.swift`
- Modified: `Tithe/Screens/Redesign/ScheduleScreen.swift`
- Modified: `Tithe/Screens/Redesign/ClarityScreen.swift`
- Modified: `Tithe/Screens/Redesign/CommunityScreen.swift`
- Modified: `Tithe.xcodeproj/project.pbxproj` (four new file registrations)
- New (scratchpad, not part of the app target): `scratchpad/plan7/capture-othertabs.sh`,
  `scratchpad/plan7/before-*.png`, `scratchpad/plan7/after-*.png`

## Self-review

- **Scope discipline.** No file under the money-path hard-gate list touched. No shipped view
  (`ScheduleMonthView`, `ClarityHomeView`, `CommunityFeedView`, editors, `AuditRetakeView`,
  `CommunityPieceReaderView`) touched. No service imported by any mapping file — `ScheduleInput`
  is plain values, `RedesignClarityMapping`'s functions take plain `Int`/`String`/`Date?`,
  `RedesignCommunityMapping.items` takes plain tuples and a closure. Screens still name no
  service (unchanged from before this task).
- **Copy.** No new member-facing string added beyond what the brief's P-9 to P-12 already name as
  proposed; `standardPercentText` is arithmetic over the fixture's own fraction, not a new
  literal, and was checked to reproduce `Copy.standardPct` ("84%") exactly.
- **Residual layout nuance (flagged, not fixed here):** `ClarityScreen.record`'s tail column
  keeps its `Spacer().frame(height: Metrics.tailGap)` before/after the `insights` block
  unconditionally; when `content.insights` is empty (a live state, not the fixture default) that
  leaves a doubled 48pt gap rather than a collapsed one. Out of scope for Task 1 (parameters and
  mapping only, no visual tuning), does not affect the fixture route (`cmp` above confirms), and
  is worth a one-line fix in Task 2 or the visual-verification pass once a live `clarNormal` with
  no insight is actually captured.
- **`RedesignScheduleMapping.content`'s `month` field** has no test in the brief's Step 1 list; I
  derived it as the current month's full name (`LLLL`) via `DateFormatter`, which is a reasonable
  default not exercised by a specific assertion — flagging so a reviewer knows it wasn't pinned
  deliberately, not missed.
- **Ambiguity resolved by inspection, not guess:** `RedesignScheduleRowMapping.timeRange` was
  read (`Integration/RedesignScheduleRowMapping.swift:76-83`) and confirmed to differ from
  `Fixture.fmt`'s join (no surrounding spaces on the dash, meridiem collapsed when shared) before
  writing `RedesignScheduleMapping.agendaTime` as its own small formatter, per the brief's
  explicit permission to do so.
- Build: full app target build succeeded (all extensions, Crashlytics script phase, codesign,
  embedded-binary validation) with the new files in place — not just the test target.

## Concerns

- Task 1 intentionally leaves `Fixture`/`Copy`/`weekEvents`/`agendaRows`/`showsRules`/
  `feedItems` on the three screens now unused by the view body (kept only for
  `OtherTabsPinTests`). This is a deliberate duplication the brief calls for ("keep Fixture and
  Copy as they are") rather than an oversight; a later cleanup task could consider whether the
  pins should move to read `content.fixture` instead, but that was explicitly out of scope here
  ("pins read them").
