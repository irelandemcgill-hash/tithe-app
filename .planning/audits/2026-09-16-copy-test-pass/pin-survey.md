# Pin and label survey — copy-test cuts, Task 0

Read-only survey. No code changed. Covers the 34 in-scope findings from
`.planning/audits/2026-09-16-copy-test-pass/failures.json` (47 rows minus the 13 exempt: every
row whose `surface` is `onboarding` or `misc` — 7 rows — plus the 6 exempt strings wherever they
appear, which is 5 exact-match rows and, by the same "wherever they appear" reading, the
`Copy.bindSub` row that opens with the exempt sentence 1 verbatim (`… holds past the time until
you've marked them.`) even though it appends a second sentence the exempt list's ellipsis
doesn't carry (`(Your Tithe stays exactly as you set it.)`) — 13 rows total, verified by
`47 - 13 = 34`).

All line numbers below are as of `HEAD` on `redesign-2026-09` (clean tree, commit `104df91`).

## Table

Columns: **#** = index in `failures.json` (0-based) · **NAMES** = test pins asserting the exact
string · **COUNTS** = test pins asserting a number/list-length/array-count the string is part of
· **a11y** = accessibilityLabel/Hint/Value hits · **Fixture node(s)** = `-titheScreen <node>`
that draws it · **Live?** = reachable through real navigation with real data.

| # | String (truncated) | Constant · file:line | Pins NAMES | Pins COUNTS | a11y | Fixture node | Live? |
|---|---|---|---|---|---|---|---|
| 0 | "Name it plainly. It shapes what's proposed." | `Copy.weighsSub`, `HabitsScreens.swift:1487` | `WorthyHabitsPinTests.swift:58` `testHabQuizWeighsCopyIsByteIdenticalToTheMarkup` | — | none | `habQuizWeighs` | **Yes** — `RedesignHabitsFlow` `.quizWeighs` step, live from `RedesignClarityTab.swift:91` |
| 1 | "How much practice you want to hold." | `Copy.paceSub`, `HabitsScreens.swift:1490` | `WorthyHabitsPinTests.swift:67` `testHabQuizPaceCopyIsByteIdenticalToTheMarkup` | — | none | `habQuizPace` | **Yes** — `.quizPace` step |
| 2 | "Keep what fits. Swap what doesn't." | `Copy.proposalSub`, `HabitsScreens.swift:1500` | `WorthyHabitsPinTests.swift:91` `testHabProposalCopyIsByteIdenticalToTheMarkup` | — | none | `habProposal` | **Yes** — `.proposal` step |
| 3 | "Small, repeatable actions that compound." | `Copy.habitsSub`, `HabitsScreens.swift:1508` | `WorthyHabitsPinTests.swift:111` `testHabViewCopyIsByteIdenticalToTheMarkup` | — | none | `habView` (also drawn on `habNone`/`habAll` marked-variants of the same screen) | **Yes** — `.habits` step |
| 6 | "You can end a session early at any time. The terms you\nset still apply." | `Copy.bindFootnote`, `HabitsScreens.swift:1588-1589` | `WorthyHabitsPinTests.swift:948` **and** `:950` (both inside `testTheBindFactsAreTheFourRowsInTheMarkupsOrderWithTheReferencesOwnWraps`, one with `\n` one normalized) | — | none | `habBind` | **Yes** — `.bind` step, reached via `bindAction: { step = .bind }` (`RedesignHabitsFlow.swift:102`) |
| 8 | "22 habits, written small on purpose." | `Copy.librarySub`, `HabitsScreens.swift:1534` | `WorthyHabitsPinTests.swift:149` `testHabAddCopyIsByteIdenticalToTheMarkup` | `WorthyHabitsPinTests.swift:162` (`HabitsFixture.libraryRowCount == 22`, message quotes this exact string) **and** `HabitsQuizCopyTests.swift:113` (`CuratedHabit.library.count == 22`) — **arithmetic does NOT move**: the rec keeps "22" as scope, only cuts "written small on purpose" | none | `habAdd` | **Yes** — `.library` step |
| 9 | "Nothing here says it the way you would." | `Copy.writeYourOwnLine`, `HabitsScreens.swift:1536` | `WorthyHabitsPinTests.swift:152` (same func as row 8) | — | none | `habAdd` | **Yes** |
| 10 | "Your own words" | `Copy.customEyebrow`, `HabitsScreens.swift:1542` | `WorthyHabitsPinTests.swift:173` `testHabCustomCopyIsByteIdenticalToTheMarkup` | — | none | `habCustom` | **Yes** — `.custom` step |
| 11 | "Small enough to do today. Worded however you'd say it." | `Copy.customSub`, `HabitsScreens.swift:1544` | `WorthyHabitsPinTests.swift:176` (same func as row 10) | — | none | `habCustom` | **Yes** |
| 13 | "Finished at 21:22." | `HomeReclaimedScreen.subLine`, `HomeCommitFlowScreens.swift:76` | `HomeCopyPinTests.swift:99` (table row) → `testEveryHomeStateCarriesItsPrototypeCopyByteVerbatim` | shares `testTheTableCoversAllElevenHomeStatesAndDidNotShrink`'s `pins.count >= 46` floor — **does not move** (REWRITE keeps the row, just changes its text) | none | `homeReclaimed` | **Yes, but wrong**: `RedesignHomeFlow.swift:187-198` never overrides `subLine`, so every real member reads the fixture's literal "21:22" regardless of their session's actual end time (this is the bug the finding names) |
| 14 | "Complete the transfer you set." | `RedesignHomeScreen.Copy.completeTransferNote`, `HomeScreen.swift:1024` | `HomeCopyPinTests.swift:106` (table row) → same func; **and** `HomeCopyTests.swift:48` `testHomeCopyPinsExactly` pins a separate legacy constant `CopyBank.Home.outstandingInstruction` carrying the identical string | shares the 46-row floor — does not move (REWRITE) | none | `obOutstanding` | **Yes** (redesign path). The `CopyBank.Home.outstandingInstruction` twin has no production call site at all (`grep -rn "outstandingInstruction" Tithe/` finds only its declaration and this test) — it is an orphaned pin on dead copy, not something a live member ever sees |
| 15 | "Tithe watches for it to arrive." | `FulfillScreen.Copy.sub(for: .linked)`, `ObligationScreens.swift:484` | `ObligationScreensPinTests.swift:177` `testObligationCopyIsByteIdenticalToThePrototype` | — | none | **None by default** — `DebugScreenRouter.swift:682`'s `fulfill` case renders `ScreenFixtures.fulfillLinkState`, hardcoded to `.notLinked` (`ScreenFixtures.swift:368`), so `-titheScreen fulfill` never draws the `.linked` sub-copy this finding is about | **Yes** — `RedesignFulfillFlow.swift:29` computes `linkState` from `settlementService.hasLinkedDestination`, a real signal; a member with a linked destination account sees this line live |
| 16 | "And what it's worth." | `HomeIdleScreen.Copy.subLine`, `HomeIdleScreen.swift:326` | `HomeCopyPinTests.swift:71` (table row, curly-apostrophe `\u{2019}` form); **and** `HomeIdleScreenPinTests.swift:60` + `:61` (source-scan: asserts the file contains the curly form and does NOT contain a straight-apostrophe form) | shares the 46-row floor — **MOVES**: the rec is DEDUPE (cut from this screen), which removes a row, dropping the table to 45 and failing `XCTAssertGreaterThanOrEqual(pins.count, 46)` | none | `homeIdle` | **Yes** — `RedesignHomeFlow.swift:155` |
| 17 | "Tithe can't shield anything without it." | `RedesignHomeScreen.Copy.failureSub`, `HomeScreen.swift:1019` | `HomeCopyPinTests.swift:80` (table row) | shares the 46-row floor — **MOVES**: rec is CUT, another row removed | none | `homeFailure` | **Yes** — `RedesignHomeFlow.swift:218` |
| 25 | "reclaimed all time" (stat tile) | `RedesignClarityScreen.Fixture.stats[1]`, `ClarityScreen.swift:723` | No direct pin on `Fixture.stats`'s literal array. Two **look-alike** pins hit the same words on a *different* constant, the lens card's own caption, which this cut does not touch: `OtherTabsPinTests.swift:364` and `WorthyHabitsPinTests.swift:593`, both asserting `RedesignClarityScreen.Copy.figureCaption == "reclaimed all time"` | `RedesignTabsMappingTests.swift:55-56` structurally compares `RedesignClarityContent.fixture.stats` against `Fixture.stats` (self-referential — re-derives from source, doesn't need re-citing, but its element count moves with the source) | none | `clarNormal` (default `content = .fixture`, `ClarityScreen.swift:45`) | **No** — `RedesignClarityContent.fixture` (and by extension `Fixture.stats`) is never passed to the live tab; see row 26 |
| 26 | "reclaimed all time" (live mapping) | `RedesignClarityMapping.stats(...)`, `Integration/RedesignClarityMapping.swift:114` | `RedesignTabsMappingTests.swift:231` `testClarityMappingStats` — `stats.map(\.label) == ["redirected this week", "reclaimed all time"]` (2-element array, shared with row 28) | same line is also list-length-shaped; **MOVES** if the label is cut outright (drops the returned array to 1 element) | none | none (mapping-only; no `-titheScreen` override wires it to the router) | **Yes** — `RedesignClarityTab.swift:201` calls this unconditionally |
| 27 | "redirected this week" (stat tile) | `RedesignClarityScreen.Fixture.stats[0]`, `ClarityScreen.swift:722` | none found isolating this literal alone (only the structural `:55-56` comparison, same as row 25) | see row 25's structural comparison | none | `clarNormal` | **No** — same reasoning as row 25 |
| 28 | "redirected this week" (live mapping) | `RedesignClarityMapping.stats(...)`, `:113` | shares `RedesignTabsMappingTests.swift:231` with row 26 | shares row 26's array — **MOVES** if cut | none | none | **Yes** — `RedesignClarityTab.swift:201` |
| 29 | "Your attention is clearest before noon." | `RedesignClarityScreen.Fixture.insights[0].line`, `ClarityScreen.swift:700` | `WorthyHabitsPinTests.swift:202` (array pin); `RedesignTabsMappingTests.swift:242-244` `testClarityMappingInsightsOneLineNoSub` (proves the mapping fn is an identity pass-through for whatever line it's *given* — does not prove the live engine ever produces this sentence). **Look-alike, different subsystem:** `HomeInsightTests.swift:107` pins the identical words on Home's own `LedgerNarrative`/`§8.16` insight module — unrelated code, still live | — | none | `clarNormal` | **No — CONFIRMED fixture-only** (one of the brief's "two Clarity findings"). Live, `RedesignClarityMapping.insights(patternLine:)` is fed `PatternsEngine.weekdayPatternCopy()` → `CopyBank.Redesign.Clarity.weekdayPattern(weekdayName:)` = `"\(weekdayName)s are your most focused day."` (`CopyBank.swift:1499-1501`) — structurally different text, never this sentence, on the Clarity tab. (The same words *do* ship live, coincidentally, through the unrelated Home insight module.) |
| 30 | "Your mornings stay yours more often than your evenings." | `Fixture.insights[2].line`, `ClarityScreen.swift:704` | `WorthyHabitsPinTests.swift:204` (array pin, same func as row 29) | — | none | `clarNormal` | **No — CONFIRMED fixture-only** (the second of the brief's "two Clarity findings"). Same reasoning as row 29 |
| 31 | "Days" | `Copy.subTabs`, `ClarityScreen.swift:612` | `OtherTabsPinTests.swift:360` — `Copy.subTabs == ["The record", "Days"]` | same line is a 2-element array; **MOVES** to a 1-element array if cut | none | `clarNormal` | **Yes, drawn** — `Copy.subTabs` is rendered directly in the view body (`ForEach`, not routed through `content`), so it appears on both routes; the control behind it is inert either way |
| 32 | "August" (scope chip) | `Copy.scopes`, `ClarityScreen.swift:615` | `OtherTabsPinTests.swift:361` — `Copy.scopes == ["August", "All time"]` | 2-element array; **MOVES** if cut | none | `clarNormal` | **Yes, drawn** (inert) — same reasoning as row 31; `ForEach(Copy.scopes, ...)` at `ClarityScreen.swift:472` |
| 33 | "August" (`showsStandardTrack` predicate literal) | `showsStandardTrack`, `ClarityScreen.swift:134` | `OtherTabsPinTests.swift:176` and `:177` (`testClarityStandardTrackIsAbsentAtTheAllTimeScope`) — functional/logic pins on the predicate's branches, using "August"/"Sessions" as literal *arguments*, not asserting rendered copy | — | n/a — not rendered text | **None** — the literal is never actually passed as `content.scope`: both the fixture (`Copy.activeScope`, `:662`) and the live mapping (`RedesignClarityTab.swift:195`, `scope: RedesignClarityScreen.Copy.activeScope`) always resolve to `"All time"`. The `August` arm of `showsStandardTrack` is dead — exercised only inside this test | **No** — dead code on both routes. This is the brief's "the standard track," CONFIRMED unreachable through real rendering |
| 34 | "Sessions" | `Copy.lenses`, `ClarityScreen.swift:618` | `OtherTabsPinTests.swift:362` — `Copy.lenses == ["Time", "Sessions"]`; also cited as a bare argument at `:177` (shared with row 33) | 2-element array; **MOVES** if cut | none | `clarNormal` | **Yes, drawn** (inert) |
| 35 | "Day" | `RedesignScheduleScreen.Copy.views`, `ScheduleScreen.swift:395` | `OtherTabsPinTests.swift:346` — `Copy.views == ["Day", "Week", "Month"]` (shared with row 36) | 3-element array; **MOVES** to 2 if cut | none | `schedNormal` | **Yes, drawn** (inert) — `RedesignScheduleTab`, gated `#if REDESIGN_ENABLED` (see Notes) |
| 36 | "Month" | same constant as row 35 | same `OtherTabsPinTests.swift:346` line | shares row 35's array | none | `schedNormal` | **Yes, drawn** (inert) |
| 37 | "This is what keeping\nit up looks like." | `CommitUnlockScreen.Copy.headline`, `CommitFlowSessionScreens.swift:562` | `SessionLoopPinTests.swift:509` (with `\n`) and `:512` (normalized, same func `testMemberFacingStringsAreByteIdenticalToThePrototype`). **Legacy twin, itself live**: `CoreLoopCopyTests.swift:240` `testCommitUnlockEyebrowAndHeadlineArePinnedVerbatim` pins `CopyBank.CommitUnlock.headline = "This is what keeping it up looks like."` (no `\n`), which IS rendered live at `Tithe/Screens/CommitUnlockView.swift:139` | — | none | `commitUnlock` | **Yes** — `RedesignExitChain.unlock(sessionService:)`, called from `TitheApp.swift:423` (the real first exit gate). Note the legacy `CommitUnlockView` (a *different*, pre-redesign screen) ships the same words live too, independent of this finding |
| 38 | "The movement is open." | `ConsequenceCarriedScreen.Copy.headline(for: .open)`, `ConsequenceScreens.swift:109` | `SessionLoopPinTests.swift:469` (same func as row 37) | — | none | `conseqActive` | **Yes** — `RedesignTerminalFlow()` (`HomeView.swift:1791`) → `carried(.open)` |
| 41 | "Back to shield" | `ShieldEndedScreen.Copy.quietCTA`, `ShieldPhaseScreens.swift:292` | `SessionLoopPinTests.swift:504` (same func) | — | none | `shieldEnded` (also the `#Preview("shieldEnded")` canvas, `ShieldPhaseScreens.swift:350-353`) | **No — surprising.** `grep -rn "ShieldEndedScreen"` across all of `Tithe/` turns up exactly three call sites: the struct's own definition, its `#Preview`, and the `DebugScreenRouter` case. No `Integration/` flow, no `TitheApp.swift` site, nothing pushes this screen in real navigation. It appears entirely unwired — a member currently cannot reach it at all |
| 42 | "This week" | `RedesignCommunityScreen.Copy.eyebrow`, `CommunityScreen.swift:256` | `OtherTabsPinTests.swift:374` `testEveryPhaseEightStringIsByteIdenticalToTheMarkup` | — | none | `commNormal` | **Yes** — `RedesignCommunityTab()`, `TitheApp.swift:602`, `#if REDESIGN_ENABLED` |
| 43 | "What members share lands here." | `RedesignCommunityScreen.Copy.quietSub`, `CommunityScreen.swift:260` | `OtherTabsPinTests.swift:238` (via `sub(.quiet)`, `testCommunityQuietShowsNoFeedAndNoStandIn`) **and** `:377` (via `Copy.quietSub`, same func as row 42) | — | none | `commQuiet` | **Yes**, state-wise — reachable when the live feed is empty. Per the finding itself the live feed's `byline` is always `nil` (`CommunityFeedService.swift:57,63`), so the state's trigger condition is real but the phrase's own honesty is the separate P-24/FD-72 question the finding already raises |
| 44 | "reclaiming right now" | `RedesignCommunityScreen.Copy.presenceCaption`, `CommunityScreen.swift:261` | `OtherTabsPinTests.swift:378` (same func as row 42) | — | none | `commNormal` | **Yes** — fed by `CommunityFeedService.practicingThisWeek` per the finding's own citation |
| 45 | "Settings" (section label) | `RedesignProfileScreen.Copy.settingsLabel`, `ProfileScreen.swift:343` | `SettingsPinTests.swift:154` `testProfileSectionLabelsAreTheFourTheMarkupDraws` | — | none | `profile` (also its `#Preview("profile")`) | **No — surprising, and bigger than this one string.** The live Profile tab (`TitheApp.swift:606-612`) is `NavigationStack { SettingsView() }` with **no `#if REDESIGN_ENABLED` gate at all** and no reference to `RedesignProfileScreen` anywhere. `grep -rn "RedesignProfileScreen("` across all of `Tithe/` finds only the struct definition, its own `#Preview`, and the `DebugScreenRouter` case — zero production call sites |
| 46 | "What Tithe holds, and where it sits." | `SettingsRecordScreen.sub(.setData)`, `SettingsScreens.swift:172` | `SettingsRecordPinTests.swift:115` `testSetDataCopyIsVerbatim` | — | none | `setData` (also `#Preview("setData")`) | **No — same defect as row 45.** `grep -rn "SettingsRecordScreen("` finds only the definition, four `#Preview`s, and the `DebugScreenRouter` cases (`setLinked`/`setPresets`/`setHistory`/`setData`). The entire redesigned Settings surface is unwired; every real member on this build still sees the legacy `SettingsView()` |

## Totals

- **Pins to re-cite: 42** distinct `TitheTests/` file:line assertions cite one of the 34 strings
  or its backing constant. Of those, **36 sit on the exact constant a finding's rec would change**
  and must be edited alongside it. The other 6 are pins that name these same words but on a
  *different* symbol the recs don't touch, listed so a later task doesn't mistake them for the
  real pin: `WorthyHabitsPinTests.swift:593` and `OtherTabsPinTests.swift:364` (both on
  `Copy.figureCaption`, the lens card's caption — not the stat tile row 25/27 recommends cutting),
  `HomeInsightTests.swift:107` (Home's own, unrelated insight module), `CopyBank.CommitUnlock`'s
  pin at `CoreLoopCopyTests.swift:240` and `HomeCopyTests.swift:48`'s pin on
  `CopyBank.Home.outstandingInstruction` (two legacy, independently-shipping constants that
  happen to carry near-identical words), and `RedesignTabsMappingTests.swift:55-56` (a
  self-referential structural comparison that re-derives from source and needs no re-citing).
- **Count pins whose arithmetic moves: 1 of 3.** `HomeCopyPinTests.swift`'s
  `testTheTableCoversAllElevenHomeStatesAndDidNotShrink` (`XCTAssertGreaterThanOrEqual(pins.count,
  46)`) sits at **exactly** 46 rows today (verified: `grep -c '\.init(node:' … = 46`) with **zero
  slack**. Rows 16 and 17 are both recommended CUT/DEDUPE-cut, which would drop two rows and the
  count to 44 — this assertion fails outright unless the floor number is lowered in the same
  change. The other two COUNTS pins (`HabitsQuizCopyTests.swift:113` and
  `WorthyHabitsPinTests.swift:162`, both `== 22`) do **not** move: row 8's rec keeps "22" as the
  library's scope figure and cuts only the trailing rationale clause.
- **A11y labels to correct: 0.** Every `accessibilityLabel(`/`accessibilityHint(`/
  `accessibilityValue(` call in the thirteen screen files that render these 34 strings
  (`HabitsScreens`, `HomeScreen`, `HomeIdleScreen`, `HomeCommitFlowScreens`, `ObligationScreens`,
  `ClarityScreen`, `ScheduleScreen`, `CommitFlowSessionScreens`, `ConsequenceScreens`,
  `ShieldPhaseScreens`, `CommunityScreen`, `ProfileScreen`, `SettingsScreens`) was read directly;
  none of them references any of the 34 strings, their backing `Copy` constants, or wraps the
  `Text` views that carry them. VoiceOver reads these 34 strings exactly as printed today, so
  none needs a correction as a *side effect* of a cut/rewrite — though the usual rule still
  applies going forward: whatever replacement text lands should get the same free ride (no
  override needed) unless a screen adds an explicit override later.
- **Fixture nodes to re-capture: 20.** `habQuizWeighs`, `habQuizPace`, `habProposal`, `habView`,
  `habBind`, `habAdd`, `habCustom`, `homeReclaimed`, `obOutstanding`, `homeIdle`, `homeFailure`,
  `clarNormal`, `schedNormal`, `commitUnlock`, `conseqActive`, `shieldEnded`, `commNormal`,
  `commQuiet`, `profile`, `setData`. (`fulfill` is excluded — its default fixture state never
  draws row 15's string in the first place, per the table above.)

## Anything that surprised me

1. **Two redesign screens are entirely unwired to live navigation: `RedesignProfileScreen` and
   `SettingsRecordScreen`** (rows 45, 46). The live Profile tab root
   (`TitheApp.swift:606-612`) is unconditionally the legacy `SettingsView()` — not even gated by
   `#if REDESIGN_ENABLED` the way Schedule/Clarity/Community are. Every real member on this build
   sees the OLD settings surface; the redesigned one exists only behind `-titheScreen` and in
   Xcode previews. This is bigger than the two findings it touches — it means the whole
   `settings-profile-community` surface's "Profile"/"Settings" half of the copy-test pass may
   have been graded against screens no member can currently reach. Worth flagging to whoever owns
   that surface before treating any Profile/Settings finding as "member-facing" without checking
   this table first.
2. **`ShieldEndedScreen` (row 41) has no live call site either** — same shape of problem, one
   screen. `grep` across all of `Tithe/` turns up only its own definition, its `#Preview`, and
   the debug router. Founder-facing risk is smaller here (one CTA string, not a whole tab), but
   the finding's own "why" (a stray prototype navigation binding) undersells it: the member can't
   reach the confusion described because they can't reach the screen.
3. **The `fulfill` fixture node cannot draw the string it's cited for** (row 15). The node
   defaults to `.notLinked` (`ScreenFixtures.swift:368`), so the reference PNG for `fulfill`
   never shows "Tithe watches for it to arrive." — only its not-linked sibling. Anyone editing
   this string and re-capturing the `fulfill` node's screenshot for verification will see no
   diff, because the current screenshot never contained it. A `-titheScreen` variant for the
   `.linked` state doesn't exist yet.
4. **The Home copy table's count floor sits at exactly zero slack** (`pins.count == 46`,
   assertion `>= 46`) — any cut anywhere in that 46-row table trips it, not just the two this
   survey flags. Whoever executes the cuts should expect to touch this one line even if they
   didn't expect a "count" test to be in scope for a copy edit.
5. **The identical sentence in row 29 ("Your attention is clearest before noon.") independently
   ships live through a completely unrelated code path** — Home's own `§8.16` insight module
   (`LedgerNarrative`/`HomeInsightTests.swift`), which is a different feature with a different
   honesty-bar computation, not the Clarity screen this finding is about. A search-and-replace
   across the codebase for this exact string would touch a live, working, unrelated feature by
   accident.
6. **Two of the COUNTS pins are false alarms once you read the rec closely**: both "22" pins
   (row 8) look like they'll need arithmetic, but the recommended REWRITE keeps "22" as the
   library's scope claim and only cuts the trailing rationale clause — so neither pin actually
   moves. The expensive COUNTS pin is the one nobody would guess from the string itself (the Home
   table's row-count floor, rows 16/17).
