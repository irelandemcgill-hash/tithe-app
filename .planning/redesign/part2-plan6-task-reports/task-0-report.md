# Task 0 report: In-shell nodes clear the shipped tab bar (must-fix 18, walk W2)

Commit: `902ccff3d0277f354deae59d5a0c56ab7ea5e6d6` on `redesign-2026-09`
(`fix(redesign): in-shell nodes respect the shipped tab bar's inset on the live route (must-fix 18)`)

## What was implemented

Each of the four in-shell node screens gained a `respectsBottomInset: Bool = false` parameter and
its outer `.ignoresSafeArea()` became conditional on it; `RedesignHomeFlow` now passes
`respectsBottomInset: !showsTabBar` at every construction site, and its root carries
`.toolbarColorScheme(.dark, for: .tabBar)` so the shipped bar reads dark over every node.

- `Tithe/Screens/Redesign/ObPendingScreen.swift:37` — new `var respectsBottomInset: Bool = false`
  property (beside `done`). `:97` — `.ignoresSafeArea()` → `.ignoresSafeArea(edges:
  respectsBottomInset ? [.top, .horizontal] : .all)`.
- `Tithe/Screens/Redesign/HomeScreen.swift` (`RedesignHomeScreen`) `:77` — new property beside
  `showsTabBar`. `:221` — outer `.ignoresSafeArea()` made conditional (the inner
  `.ignoresSafeArea(edges: .bottom)` on the drawn tab bar container, `:218`, untouched).
- `Tithe/Screens/Redesign/HomeIdleScreen.swift` `:54` — new property beside `showsTabBar`.
  `:72` — outer `.ignoresSafeArea()` made conditional.
- `Tithe/Screens/Redesign/HomeCommitFlowScreens.swift`:
  - `HomeSoonScreen` `:37` — new property, forwarded at its `HomeCommitFlowLayout` call site
    (`:51`).
  - `HomeReclaimedScreen` `:71` — new property, forwarded at its call site (`:86`).
  - `HomeCommitFlowLayout` `:113` — new property (the one that actually drives the modifier).
    `:131` — outer `.ignoresSafeArea()` made conditional.
- `Tithe/Screens/Redesign/Integration/RedesignHomeFlow.swift` — wrapped the state `switch` in a
  `Group`; added `respectsBottomInset: !showsTabBar` at all five construction sites (`.idle` →
  `HomeIdleScreen` at `:86`, `.startingSoon` → `HomeSoonScreen` at `:98`, `.justReclaimed` →
  `HomeReclaimedScreen` at `:109`, `.transferPending` → `ObPendingScreen` at `:117`, `standard` →
  `RedesignHomeScreen` at `:144`), and added `.toolbarColorScheme(.dark, for: .tabBar)` on the
  `Group`'s trailing modifier (`:124`) so it reaches the shipped `TabView`'s chrome regardless of
  which case renders.
- New pin: `TitheTests/RedesignObligationFlowPinTests.swift` (registered in
  `Tithe.xcodeproj/project.pbxproj` — see below).

## TDD evidence

**RED** (before implementation, anchor test file added but source unchanged):
```
xcodebuild test … -only-testing:TitheTests/RedesignObligationFlowPinTests
```
```
.../RedesignObligationFlowPinTests.swift:18: error: … XCTAssertTrue failed - Tithe/Screens/Redesign/ObPendingScreen.swift declares the inset flag
.../RedesignObligationFlowPinTests.swift:19: error: … XCTAssertTrue failed - Tithe/Screens/Redesign/ObPendingScreen.swift conditions its outer ignoresSafeArea
.../RedesignObligationFlowPinTests.swift:18: error: … HomeScreen.swift declares the inset flag
.../RedesignObligationFlowPinTests.swift:19: error: … HomeScreen.swift conditions its outer ignoresSafeArea
.../RedesignObligationFlowPinTests.swift:18: error: … HomeCommitFlowScreens.swift declares the inset flag
.../RedesignObligationFlowPinTests.swift:19: error: … HomeCommitFlowScreens.swift conditions its outer ignoresSafeArea
.../RedesignObligationFlowPinTests.swift:18: error: … HomeIdleScreen.swift declares the inset flag
.../RedesignObligationFlowPinTests.swift:19: error: … HomeIdleScreen.swift conditions its outer ignoresSafeArea
.../RedesignObligationFlowPinTests.swift:22: error: XCTAssertEqual failed: ("0") is not equal to ("5") - the flow passes the inset at its five construction sites
	 Executed 1 test, with 9 failures (0 unexpected)
** TEST FAILED **
```

**GREEN** (after implementation), focused run of all four requested suites:
```
xcodebuild test … -only-testing:TitheTests/RedesignObligationFlowPinTests \
  -only-testing:TitheTests/NodePairIdentityPinTests \
  -only-testing:TitheTests/RedesignHomeFlowPinTests -only-testing:TitheTests/HomeScreensPinTests
```
```
	 Executed 21 tests, with 0 failures (0 unexpected) in 0.047 seconds
** TEST SUCCEEDED **
```
(14 `HomeScreensPinTests` + 3 `NodePairIdentityPinTests` + 3 `RedesignHomeFlowPinTests` + 1 new
`RedesignObligationFlowPinTests` = 21, all passing — no regression in the three sibling pins the
brief named.)

## Mutant

Reverted `ObPendingScreen.swift:97` from `.ignoresSafeArea(edges: respectsBottomInset ?
[.top, .horizontal] : .all)` back to plain `.ignoresSafeArea()`, re-ran
`-only-testing:TitheTests/RedesignObligationFlowPinTests`:
```
.../RedesignObligationFlowPinTests.swift:19: error: … XCTAssertTrue failed - Tithe/Screens/Redesign/ObPendingScreen.swift conditions its outer ignoresSafeArea
	 Executed 1 test, with 1 failure (0 unexpected)
** TEST FAILED **
```
Failed exactly on that file's assertion, as expected. Restored by inverse edit (put the
conditional back); re-ran the same four-suite focused pass afterward — 21/21 green again, confirming the restore was exact.

## Fixture identity

Baseline ("before") built and captured at clean `HEAD` 2885c95, *before* any source edit:
`xcodebuild build` succeeded, then `-titheScreen obPending` fixture-route screenshot taken.
After implementing, rebuilt (`BUILD SUCCEEDED`) and recaptured the same fixture route.

```
cmp obPending-fixture-before.png obPending-fixture-after.png
```
No output — **byte-identical**. The default `respectsBottomInset: false` keeps the fixture route
(`DebugScreenRouter`, full 874pt frame) completely unchanged.

## Live captures

Fresh install each time (`terminate` → `uninstall` → `install`), status bar pinned (9:41, full
signal, charging 100%), `sleep 6` before each screenshot.

- `env SIMCTL_CHILD_TITHE_OBLIGATION_STATE=pending xcrun simctl launch …` →
  `$DROP/build/shots/obPending-live-t0.png`. Shows the `obPending` node inside the real tab
  shell: the "Done" pill now sits with a clear gap above the tab bar (previously hidden behind
  it); the tab bar itself renders in a dark tone consistent with the screen's dark ground (icons
  and the active "Home" pill are legible in white/light ink, not the shipped light bar).
- `env SIMCTL_CHILD_TITHE_SESSION_PHASE=idle xcrun simctl launch … --args -titheSeedHomeDebtDays 8`
  → `$DROP/build/shots/obDayTen-live-t0.png`. `-titheSeedHomeDebtDays 8` (past the 7-day
  `FitnessDebt.alertThresholdDays`) resolves the mapped state to `.idle` + `standing == .alert`,
  which `RedesignHomeFlow` routes to `standard` (`RedesignHomeScreen`, the `obDayTen` node) — the
  standard-variant header (date, crossed-bell glyph, "T" monogram) confirms this, not
  `HomeIdleScreen`. The carried-debt alert card ("1,500 steps" / the locked copy "carried 10
  days" — `HomeScreen.swift:790`, a static string, not a days-count format, so it does not track
  the seeded `8`) renders fully above the tab bar with both its rows visible; previously its last
  row was cut. The tab bar again reads dark.

  > **2026-09-13 DATED CORRECTION (fix round 1).** The sentence above is wrong: the card has
  > THREE rows, not two — "1,500 steps", "carried 10 days", and a third `HStack` ("Keep it open,
  > or settle it another way" with a chevron, `HomeScreen.swift`'s `standingCard`). "Both rows"
  > counted only the two text lines and missed the third; the controller's own check of this same
  > capture found the third row still ending at the tab bar, unfixed. See "Fix report — round 1"
  > at the end of this document for the actual fix and corrected verification.

Both captures answer the brief's two checks affirmatively: the Done pill and the alert card's
last row are above the bar, and the bar is dark in both — `.toolbarColorScheme(.dark, for:
.tabBar)` did not need to be "recorded and carried" as a residual issue.

Files: `/Users/irelandmcgill/Tithe/scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app/build/shots/obPending-live-t0.png`,
`.../build/shots/obDayTen-live-t0.png`.

## pbxproj handling

`grep -c PBXFileSystemSynchronizedRootGroup Tithe.xcodeproj/project.pbxproj` → `0`, so the new
test file needed manual registration. `scratchpad/lane-tools/pbxadd.py`'s anchor-clone regex
assumes 24-hex Xcode-generated object ids (`new_id()` mints `secrets.token_hex(12).upper()`); the
brief's suggested anchor, `NodePairIdentityPinTests.swift`, instead uses this repo's mnemonic
short ids (`P9NPIBF`/`P9NPIFR`), which the regex `^\t\t([0-9A-F]{24})…` cannot match — the script
raised `AttributeError` on that anchor. Found a different existing `TitheTests`-target file that
does carry standard 24-hex ids (`LinkFailureCopyTests.swift`, confirmed via its four pbxproj
lines and the `FFF50002` Sources phase belonging to the `FFF50001 /* TitheTests */`
`PBXNativeTarget`) and used that as the anchor instead:
```
python3 scratchpad/lane-tools/pbxadd.py Tithe.xcodeproj/project.pbxproj \
  LinkFailureCopyTests.swift TitheTests/RedesignObligationFlowPinTests.swift
```
This produced fresh 24-hex ids for the new file's four pbxproj entries (build file, file
reference, group child, sources phase member), confirmed by `xcodebuild test` actually compiling
and running the new file (both the RED and GREEN runs above). The regex's 24-hex assumption is a
latent gap in `pbxadd.py` for anchors chosen from this repo's mnemonic-id test files; not fixed
here (out of this task's scope) — flagging as a follow-up below.

## Files changed

- `Tithe/Screens/Redesign/ObPendingScreen.swift`
- `Tithe/Screens/Redesign/HomeScreen.swift`
- `Tithe/Screens/Redesign/HomeCommitFlowScreens.swift`
- `Tithe/Screens/Redesign/HomeIdleScreen.swift`
- `Tithe/Screens/Redesign/Integration/RedesignHomeFlow.swift`
- `Tithe.xcodeproj/project.pbxproj` (new file registration only)
- `TitheTests/RedesignObligationFlowPinTests.swift` (new)

## Self-review

- Confirmed the inner `.ignoresSafeArea(edges: .bottom)` on `HomeScreen.swift:218`'s drawn tab
  bar container and the `TitheDark.ground.ignoresSafeArea()` / `TitheDark.homeGround
  .ignoresSafeArea()` ground layers were left untouched everywhere, per the brief.
  Never touched `HomeIdleScreen.recordSheet` or the Commit Flow `recordSheet` guards from the
  prior fix round (65167b4) — grep confirms no diff lines in those methods.
- `respectsBottomInset` defaults to `false` on every one of the four screens, so every other
  caller of these types (there are none outside `RedesignHomeFlow` and the test/fixture routers
  — checked with `grep -rn "ObPendingScreen(\|HomeIdleScreen(\|HomeSoonScreen(\|HomeReclaimedScreen(\|RedesignHomeScreen("`)
  is unaffected.
- `.toolbarColorScheme(.dark, for: .tabBar)` was placed on `RedesignHomeFlow`'s own `Group`, per
  the brief's "on the flow's root" instruction, rather than reaching into `HomeView.swift`'s two
  call sites — this keeps the fix self-contained to the flow and applies uniformly whether the
  flow is reached via the DEBUG fixture-in-shell branch or the live route.
  `RedesignHomeFlowPinTests.test_flowReadsNoServiceAndNoShippedHomeType` and
  `test_flowSwitchNamesEveryStateAndHasNoDefault` still pass with the `switch` now wrapped in a
  `Group` (their source-scan assertions look for the `switch`/case list, not for it being the
  direct `body` value).
- Verified via the pbxproj `grep -n "RedesignObligationFlowPinTests.swift"` that exactly one
  `PBXBuildFile`, one `PBXFileReference`, one group child line, and one `Sources` member line
  were added — matching the anchor's four-line shape, no duplicates.
- Confirmed one commit only, no push/reset/stash/clean, and did not touch the full suite or run
  a ship check (both explicitly Task 3's).

## Concerns

- `pbxadd.py`'s 24-hex-only regex can't clone from any of this repo's many mnemonic-short-id
  anchors (`P9…`, `BBB…`, `AAA…`, etc.) — a latent tooling gap. It happened to have a usable
  24-hex anchor in the `TitheTests` target this time; a future task that only has mnemonic-id
  neighbors nearby would hit the same `AttributeError` and need the same workaround (find any
  24-hex anchor already in the right target) or a script fix. Not fixed here since it's tooling
  outside this task's file list.
- `HomeScreen.swift`'s carried-alert card copy (`Copy.carriedTenDays = "carried 10 days"`) is a
  locked, non-parameterized string (pre-existing, untouched by this task) — confirmed it is not
  a bug in this fix; documented here only because it was surprising during live-capture
  verification (the `-titheSeedHomeDebtDays 8` capture reads "carried 10 days" regardless of the
  `8` passed).

---

# Fix report — round 1 (2026-09-13): the standard Home column scrolls on the live route

Commit: `42724742ef0d1aa87c9f198fe607fd22d6217c3b` on `redesign-2026-09`
(`fix(redesign): the standard Home column scrolls on the live route so the Day-7 card's last row
is reachable (must-fix 18, fix round 1)`)

## The gap

The controller's own check of `obDayTen-live-t0.png` (the original round's capture) found the
Day-7 alert card's THIRD row still ending at the tab bar. The card
(`RedesignHomeScreen.standingCard`) has three rows — "1,500 steps", "carried 10 days", and an
`HStack` reading "Keep it open, or settle it another way" with a chevron — and the original
report's "renders fully above the tab bar with both its rows visible" counted only the two text
lines, missing the third (corrected in place above, dated). `RedesignHomeScreen`'s content is a
fixed, non-scrolling column (`Tithe/Screens/Redesign/HomeScreen.swift`, then lines 88-125: header,
the 472pt state block, `standingCard`, the record card, `Spacer(minLength: 0)`), clipped to
`Metrics.contentRegionHeight` (874 − 86 = 788pt, matching the source markup's own clip — see the
2026-09-03 comment already in the file). Once the live route's own bottom inset shortens the
available frame further, anything past that fixed clip is unreachable by construction — must-fix
18 names this card explicitly, so the round 1 fix left the actual bug in place for `obDayTen`.

## What changed

`Tithe/Screens/Redesign/HomeScreen.swift` (`RedesignHomeScreen.body`): wrapped the existing
content column in a non-indicator vertical `ScrollView`, unconditionally (not gated on
`respectsBottomInset` — see the cmp results below for why that was safe to leave unconditional).

- `:88-94` — new comment explaining the wrap.
- `:95` — `ScrollView(.vertical, showsIndicators: false) {` opens around the column.
- `:96-133` — the column itself (header, fixed-height state block, `standingCard`, the optional
  record card, trailing `Spacer(minLength: 0)`) is unchanged verbatim, now the `ScrollView`'s
  content.
- `:134` — the `ScrollView` closes.
- `:181-182` (unchanged, now applies to the `ScrollView` instead of directly to the `VStack`) —
  `.frame(height: Metrics.contentRegionHeight, alignment: .top)` then `.clipped()`: on the
  fixture route this still bounds the viewport to exactly the same 788pt it always was (so
  nothing new is reachable there, matching the cmp results); on the live route the `ScrollView`
  lets content past that bound be reached by scrolling instead of being permanently clipped away.

No other file changed this round.

## Covering test

Added `test_theStandardHomeColumnScrollsOnTheLiveRoute` to
`TitheTests/RedesignObligationFlowPinTests.swift` (`:26-42`): asserts (source-scan,
`RedesignSourceScan.codeOnly`) that `HomeScreen.swift` contains
`ScrollView(.vertical, showsIndicators: false)`, and — only if a preceding
`if respectsBottomInset` is found — that no unmatched `}` sits between that condition and the
`ScrollView` (i.e., if a future round makes the wrap conditional, the pin holds that the
`ScrollView` is actually inside that branch, not merely textually preceded by it elsewhere in the
file). The wrap landed unconditional this round, so only the first assertion binds today; the
second is inert until/unless a later round goes conditional.

**RED** (test added before the source change):
```
xcodebuild test … -only-testing:TitheTests/RedesignObligationFlowPinTests
```
```
.../RedesignObligationFlowPinTests.swift:34: error: … XCTAssertTrue failed - HomeScreen.swift wraps its content column in a non-indicator vertical ScrollView
	 Executed 2 tests, with 1 failure (0 unexpected)
** TEST FAILED **
```

**GREEN** (after the `ScrollView` wrap), full four-suite focused run:
```
xcodebuild test … -only-testing:TitheTests/RedesignObligationFlowPinTests \
  -only-testing:TitheTests/NodePairIdentityPinTests \
  -only-testing:TitheTests/RedesignHomeFlowPinTests -only-testing:TitheTests/HomeScreensPinTests
```
```
	 Executed 22 tests, with 0 failures (0 unexpected) in 0.059 seconds
** TEST SUCCEEDED **
```
(21 from round 0 + the 1 new test, no regressions.)

**Mutant**: replaced `ScrollView(.vertical, showsIndicators: false) {` with `Group {` (removing
the scroll while keeping valid Swift), re-ran the same focused test:
```
.../RedesignObligationFlowPinTests.swift:34: error: … XCTAssertTrue failed - HomeScreen.swift wraps its content column in a non-indicator vertical ScrollView
	 Executed 2 tests, with 1 failure (0 unexpected)
** TEST FAILED **
```
Restored by inverse edit (`Group {` → `ScrollView(.vertical, showsIndicators: false) {`);
`diff` against a pre-mutation backup of the file confirmed byte-for-byte restoration before
rebuilding and re-confirming 22/22 green.

## Fixture identity (cmp)

Tried the unconditional wrap first, as the controller's ruling instructed. Built at `902ccff`
(the tree was already exactly that commit, clean) for "before", then built again after the
`ScrollView` change for "after". Fresh install per capture, status bar pinned, `sleep 6`,
`-titheScreen <node>`:

| node          | cmp result  |
|---------------|-------------|
| `obDayTen`    | IDENTICAL   |
| `homeEmpty`   | IDENTICAL   |
| `obOutstanding` | IDENTICAL |
| `obVerified`  | IDENTICAL   |

All four byte-identical, so the unconditional wrap was kept — no need for the
`if respectsBottomInset { ScrollView… } else { … }` fallback the ruling described as the next
step if any pair differed.

## Live capture (round 1) and honest description

Rebuilt, fresh install, `env SIMCTL_CHILD_TITHE_SESSION_PHASE=idle xcrun simctl launch …
--args -titheSeedHomeDebtDays 8`, status bar pinned, `sleep 6`:

- `$DROP/build/shots/obDayTen-live-t0-round1.png` — captured as-is (no scroll driven). This
  capture looks IDENTICAL to the original round's `obDayTen-live-t0.png`: the card's third row
  ("Keep it open, or settle it another way") still ends exactly at the tab bar's top edge, not
  visible. This is expected and does not mean the fix failed — a `ScrollView` at rest renders its
  initial (top) scroll position, which is precisely the same content the old fixed clip showed;
  the fix is that the row is now reachable by scrolling, not that it appears without scrolling.

- To prove reachability rather than only assert it from the code path, I drove an actual scroll:
  `mcp__Claude_Code_iOS_Simulator__control` (attach → `swipe` from (200, 780) to (200, 250) over
  0.4s on the same booted simulator, coordinate space 402×874pt) then `xcrun simctl io screenshot`
  immediately after (the control tool's own `screenshot` action returned `captureFailed` on this
  setup; `simctl io screenshot` captured the resulting frame correctly). Saved as
  `$DROP/build/shots/obDayTen-live-t0-round1-scrolled.png`. This capture shows the card fully
  scrolled into view: "1,500 steps", "carried 10 days", and now the previously-unreachable third
  row "Keep it open, or settle it another way" with its chevron, all three sitting inside the
  card, above the tab bar. So this round's fix is verified by an actually-driven scroll gesture,
  not only by the source-scan pin and the code path — a stronger check than the ruling anticipated
  when it assumed `simctl` alone (which indeed cannot scroll) was the only capture tool available.

Files:
`/Users/irelandmcgill/Tithe/scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app/build/shots/obDayTen-live-t0-round1.png`,
`.../build/shots/obDayTen-live-t0-round1-scrolled.png`.

## Self-review

- Confirmed no other call site of `RedesignHomeScreen` needed a change — the `ScrollView` wrap is
  entirely internal to the view's own body.
- Confirmed the `.frame(maxWidth: .infinity, alignment: .topLeading)` that used to sit on the
  outer `VStack` stayed exactly where it was, just now inside the `ScrollView`'s content closure,
  rather than being hoisted onto the `ScrollView` itself — this matches the controller's "around
  the existing column" instruction literally (the column, not the frame math around it, moved).
- Confirmed the photo/scrim/grain chrome (`showsPhoto` branch, `:83-86`) and the drawn tab bar
  block (inside `standingCard`'s sibling structure — actually there is no separate drawn-bar
  block in `RedesignHomeScreen`; the shipped `TabView` is what draws the real bar for this
  screen) stayed outside the `ScrollView`, per the ruling's "stay outside it as they are."
- Did not touch `HomeIdleScreen.swift`, `HomeCommitFlowScreens.swift`, `ObPendingScreen.swift`, or
  `RedesignHomeFlow.swift` this round — the controller's finding was specific to
  `RedesignHomeScreen`'s fixed column and this fix is scoped to that file alone.
- One commit only; no push/reset/stash/clean/checkout --; git rules from round 0 held.

## Concerns

- The `ScrollView` is unconditional (applies on the fixture route too, not gated on
  `respectsBottomInset`). The four cmp checks prove no visual regression for the four named
  fixture nodes at their current content heights, but any fixture node whose content already
  exceeded 788pt (none of the four checked did) would now be scrollable there too where it was
  previously statically clipped. This is a narrow risk (the fixture route is not the one this
  fix targets and none of the sampled nodes changed), not verified exhaustively against all
  eleven Home nodes.
- The `simctl io screenshot`-after-`swipe`-via-a-different-tool technique is not a repeatable
  automated check (no test asserts the scrolled state); it's a one-time manual verification of
  reachability. The durable guarantee is the source pin (`ScrollView` presence) plus the cmp
  identity, not this capture.
