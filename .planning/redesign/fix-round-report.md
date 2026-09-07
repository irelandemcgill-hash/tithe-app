# Fix round — whole-branch review findings, `redesign-2026-09`

Work order: `.planning/redesign/whole-branch-review.md` (verdict WARN, 0 CRITICAL · 5 HIGH ·
12 MEDIUM · 9 LOW), read at `48d52ac`. This report is written incrementally, one section per
finding, as each is verified. Every number below was produced in this session unless it is
explicitly labelled *asserted-by-others*.

## Lane

| thing | value |
|---|---|
| worktree | `/Users/irelandmcgill/Tithe/.claude/worktrees/redesign`, branch `redesign-2026-09` |
| base | `48d52ac` (the review commit) |
| DerivedData | `~/Library/Developer/Xcode/DerivedData/tithe-redesign-fixR` (new, lane-private) |
| simulator | `tithe-redesign-p10-sim` `23488B64-3DF9-4381-A8D9-678B29E32A29` (iPhone 16 Pro, iOS 26.2), booted |
| bundle id | `com.takeyourtithe.tithe` |
| gate | FD-11 — photo ≤ 4.5%, text ≤ 2.5%; band attribution required above 1.0% |
| suite floor at entry | `MIN_IOS_TESTS=1729` |

**Program pass count at entry: 75 of 99** (`compare.mjs --all` over the existing
`build/shots/` set, no recapture — reproduces the review's own table exactly). The 24 over
gate are listed in §H-5.

---

## H-1 · VoiceOver: hold-to-confirm and slide-to-commit were inert — FIXED

### What was wrong

`TitheHoldButton.swift`, `SessionLoopControls.swift`'s `TitheSlideToCommit` and
`TitheKnobConfirm` each carried exactly one interaction — a `DragGesture` — plus an
`.accessibilityAddTraits(.isButton)` that promised an activation none of them implemented.
VoiceOver synthesises no drag for a double-tap, so a VoiceOver member could not step away
(`exitPending`), could not commit (`commitReview`), could not confirm a shield
(`shieldConfirm`), could not lift a habit hold (`habHold`), and could not delete their
account (`setDelete`).

### What changed

* **`Tithe/Components/Redesign/TitheHoldButton.swift`**
  * New file-scope `TitheConfirmAccessibility` — the assistive vocabulary for all three
    controls in one place (`holdHint`, `slideHint`, `confirmActionName`, `commitActionName`,
    and `progressValue(for:)`). None of these strings has a prototype source: the `.dc.html`
    corpus carries exactly one accessibility string in total (`aria-label="Back"` on the
    onboarding spine), so the copy law has nothing to reproduce here. They are written to the
    voice law and pinned against it.
  * `TitheHoldButton` gains `.accessibilityElement(children: .ignore)`, `.accessibilityHint`,
    `.accessibilityValue` (progress), a default `.accessibilityAction` and a named
    `.accessibilityAction(named: "Confirm")`. `.isButton` is KEPT — the trait is now truthful.
  * `HoldState.confirmWithoutHold()` — the assistive path reuses the SAME one-shot machine
    the timed hold uses, so "completion fires exactly once" is one contract, not two, and an
    assistive confirm cannot strand `isHolding` true and kill the touch path.
  * **No `TapGesture` was added.** The 900ms hold's intent ("a deliberate act, never an
    accident") is honoured by requiring an explicit assistive ACTION. The touch path is
    byte-unchanged and a stray tap still does nothing.
* **`Tithe/Components/Redesign/SessionLoopControls.swift`** — the same treatment for
  `TitheSlideToCommit` (hint `slideHint`, value = slide fraction, actions default +
  "Commit") and `TitheKnobConfirm` (value = `offsetX / travel`, actions default + "Confirm").
  `TitheSlideToCommit`'s own acceptance line ("a tap does nothing") still holds structurally
  for touch: there is still no tap path to guard.

### Evidence

**Pixel-neutral.** Rebuilt (`Tithe.app/Tithe` `shasum 55042153eb6db791d097ef6fecb4d3239bcc0bc7`),
installed, `simctl terminate` before each launch, status bar overridden, the five nodes that
carry these controls re-captured and diffed against the pre-change `build/shots/`:

```
exitPending      0 differing px   (0.0000%)
setDelete        0 differing px   (0.0000%)
commitReview     0 differing px   (0.0000%)
shieldConfirm    0 differing px   (0.0000%)
habHold          0 differing px   (0.0000%)
```

Zero on all five — which also re-verifies the capture recipe reproduces the existing shot set
exactly, landmark for landmark.

**The pin: `TitheTests/HoldControlAccessibilityTests.swift`, 9 tests.** These host the REAL
controls in a `UIHostingController` inside a window and drive the LIVE `UIAccessibility`
surface — they call `accessibilityActivate()` and invoke the named custom action, then assert
the completion closure fired. Nothing in them reads the Swift source, so a modifier that does
not actually reach UIKit fails.

One thing had to be discovered to make that possible, and it is recorded because it is the
kind of thing that makes an accessibility test pass vacuously: **SwiftUI builds no
accessibility tree at all until an assistive technology is attached.** Measured directly — a
freshly hosted `TitheHoldButton`'s `_UIHostingView` reported `accessibilityElements == []`
and `accessibilityElementCount() == 0`, and posting `.screenChanged` / `.layoutChanged` did
not change it. The harness attaches `_AXSSetAutomationEnabled` (resolved by `dlsym` from
`/usr/lib/libAccessibility.dylib`, TEST TARGET ONLY, never linked into the app); after that
the same view reports one `AccessibilityNode` with the label, hint, traits and custom
actions. `setUpWithError` asserts the switch resolved, so a future OS that drops the symbol
turns these pins RED rather than green-and-empty.

**Mutants — 8 killed in three batches, 1 recorded as surviving.** Every file restored and
`shasum`-verified against its pre-mutant value
(`TitheHoldButton.swift` `2aec95821f2791094de3c23d18ed146d401ad70a`,
`SessionLoopControls.swift` `299af8fa435306ac26f0b820378c1d7f4d7c1f5a`).

| batch | mutant | verdict |
|---|---|---|
| A | remove `TitheHoldButton`'s default `.accessibilityAction` | KILLED — `testHoldButtonIsOperableByAssistiveActivation` |
| A | remove `TitheSlideToCommit`'s default `.accessibilityAction` | KILLED — `testSlideToCommitIsOperableByAssistiveActivation` |
| A | remove `TitheKnobConfirm`'s default `.accessibilityAction` | KILLED — `testKnobConfirmIsOperableByAssistiveActivation` |
| A | `progressValue` floor `> progressFloor` → `>= 0` | KILLED — `testProgressValueIsAbsentAtRestAndReportsPercentOnceEngaged` |
| B (alone) | `HoldState.confirmWithoutHold()` → `return false` | KILLED — `testHoldStateAssistiveConfirmFiresExactlyOnceAndLeavesTheMachineIdle` |
| C | remove `TitheHoldButton`'s named `.accessibilityAction` | KILLED — `testHoldButtonCarriesANamedConfirmActionThatFires` |
| C | remove `TitheSlideToCommit`'s named `.accessibilityAction` | KILLED — `testSlideToCommitCarriesANamedCommitActionAndItsOwnHint` |
| C | em dash into `TitheConfirmAccessibility.holdHint` | KILLED — `testAssistiveVocabularyCarriesNoBannedWordOrBannedPunctuation` |
| C | remove `TitheHoldButton`'s `.accessibilityAddTraits(.isButton)` | **SURVIVED** |

Batch B was run **alone** deliberately: `confirmWithoutHold() → false` also blinds batch A's
first detector, so batching them would have masked a result (the Phase 9a batch-E lesson).
Read by WHICH pin failed, not how many.

**The surviving mutant is a real result, not a miss.** SwiftUI's `.accessibilityAction`
confers the button trait itself, so after this fix the explicit
`.accessibilityAddTraits(.isButton)` is belt-and-braces and its removal is a no-op —
`testHoldButtonAnnouncesButtonTraitAndHint` stayed green with the modifier deleted. The
assertion still holds a real invariant (the element announces as a button, which is what a
member hears); it is simply held by the ACTION, whose own mutant is batch A's first row. The
explicit modifier is kept so the intent does not rest on an implicit SwiftUI behaviour. Same
class as Phase 10's `borderWidth > 0` guard, and recorded in the test file's own header.

**Suite:** `xcresulttool test-results summary` → `Passed`, **1738 total · 1734 passed ·
4 skipped · 0 failed** (1729 + the 9 pins added here). Signed simulator build, never
`CODE_SIGNING_ALLOWED=NO`.

---

## H-2 · The back glyph was the wrong symbol — FIXED (and a second site found)

### What was wrong

`Components/Redesign/OnboardingContentBlocks.swift:101` drew
`Image(systemName: "chevron.left")` where the ground truth draws the Lucide `arrow-left`.
Source, read directly, `Tithe Prototype.dc.html:97`:

```html
<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor"
     stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round">
  <path d="M19 12H5M11 18l-6-6 6-6"/>
</svg>
```

The same 24-box path appears 7 times across the corpus (`Tithe Habits.dc.html:41`,
`Tithe Permissions.dc.html:38`, `Tithe Prototype.dc.html:97`,
`Tithe Tabs.dc.html:809/839/903/976`).

**A second site the review did not name.** `TitheSessionChrome`
(`SessionLoopControls.swift:103`) drew `Image(systemName: "arrow.left")`. Its own header
comment was right that the markup draws a full arrow — and wrong in the next clause, where it
said the spine chrome legitimately draws a chevron `M15 18l-6-6 6-6`. It does not:
`Tithe Prototype.dc.html:97` is a *single* `showBack` block that both shells render, and it
draws the arrow. The spine drew a chevron because of the H-2 defect, not because its markup
asked for one. That comment carried a dated correction with this commit.

### What changed

* New `Tithe/Components/Redesign/TitheArrowGlyph.swift` — `TitheArrowGlyph.Left`, a `Shape`
  in the SVG's own 0–24 space scaled by `rect.width / 24`, exactly the way `TitheTabGlyph`
  ports the four tab SVGs; `strokeStyle(forGlyphSize:)`, which resolves `stroke-width="1.7"`
  through the viewBox transform (user-space units — 1.7 × 20/24 = 1.41667pt in a 20pt box,
  not 1.7pt); and `TitheBackGlyph`, a view rather than a bare shape so no call site can pick
  its own stroke width, which is exactly what the defect was.
* Both back chromes now draw `TitheBackGlyph(size: 20, ink: creamInk)` inside their 48pt tap
  circle.
* REPORTED, not changed: `TitheTabBar.Metrics.glyphStrokeWidth` passes its own `1.5`
  through unscaled (its 23pt box would give 1.4375) — a pre-existing ~0.06pt divergence in
  that file. Touching it would move every tab-bar screen for a reason unrelated to H-2.

### Evidence — direct geometric measurement

`zz-glyphmeasure.mjs` (ink-threshold bounding box at the reference's own median ground) over
the back-glyph region, in points:

| | ink box | ink area | shaft |
|---|---|---|---|
| reference (`charityPicker`, `conseqActive`, `fulfill`, `obDebtSettle`, `setDelete` — all identical) | **13.00 × 11.00** | 39.0 pt² | 1.400pt |
| build BEFORE, spine, SF `chevron.left` @20 | 9.67 × 17.00 | 42.9 pt² | 3.778pt |
| build BEFORE, session, SF `arrow.left` @20 | 18.00 × 14.67 | 59.2 pt² | 1.636pt |
| build AFTER, both | **13.00 × 11.33** | 36.2 pt² | 1.333pt |

Width now matches the reference to the hundredth of a point on both chromes. The residual
0.33pt of height is the 3x capture of a 1.41667pt round-capped stroke read against a 2x
reference. The chevron was not merely the wrong drawing: it was 26% narrower and 55% taller
than the reference glyph, and the session shell's SF arrow was 38% wider and 33% taller.

### The numbers — and a correction to the review's expectation

All 99 nodes were re-captured from a fresh signed build
(`Tithe.app/Tithe` `shasum 7c3fdf9f2c6d13dda5ef0b2070edb78f2d074a54`, `simctl terminate`
before every launch, status bar overridden) and re-diffed. **The whole-screen percentages
barely move.**

Raw pixel movement between the entry shot set and this one, at 3x: 23 spine nodes changed by
256–411 px each (0.008–0.013% of their own raster) and the session-chrome nodes by less. In
`compare.mjs`'s own 2-decimal table that is:

```
conseqConfirm   1.68 -> 1.67   fulfill    2.50 -> 2.49
setData         2.19 -> 2.18   setDelete  1.48 -> 1.47
```

and every other node unchanged to two decimals. `charityPicker` stays **8.09**,
`appSelection` stays **3.37**. Measured in the back-glyph region alone (magenta count in
`build/diff/`), `charityPicker` went 134 → 124 differing pixels and `appSelection` 134 → 124.

**The review's "expect `charityPicker` and `appSelection` to move materially" is therefore
CORRECTED: they do not.** The reason is measurable — the chevron and the arrow's head occupy
nearly the same ink, so a wrong-symbol defect that is obvious to the eye is worth ~0.01pp to
the diff. That is itself the most useful thing H-2 produced: it is direct evidence that the
pixel percentage is a poor detector for a wrong-drawing defect, which is exactly the argument
for H-4's copy pins and for the glyph pin below.

**Program pass count: unchanged at 75 of 99.**

### The pin: `TitheTests/BackGlyphPinTests.swift`, 6 tests

The load-bearing one is `testLeftArrowIsTheLucideArrowNotAChevron`: a chevron's ink box in the
24-viewBox is 6 units wide (`M15 18l-6-6 6-6` spans x 9…15); the arrow's is 14 (x 5…19),
because it has a shaft. Nothing about "it looks like a back button" separates them — the
width does. Plus the stroke resolution, the scale law, a `codeOnly` source scan over BOTH
chrome files for `chevron.left` / `"arrow.left"`, and the 20pt / 48pt geometry.

Also added: `TitheTests/RedesignSourceScan.swift`, one shared `sourceFile` / `codeOnly` —
the first instalment of **L-6**. It is used by the tests added in this round; migrating the
existing 13 copies is a mechanical follow-up deliberately not bundled with a behavioural fix
round. The block-comment-aware stripper is the correct one of the four and is the one kept.

**Mutants — 4, all killed, one batch (disjoint detectors), files restored:**

| mutant | verdict |
|---|---|
| `TitheArrowGlyph.Left`'s shaft deleted (the chevron form) | KILLED — `testLeftArrowIsTheLucideArrowNotAChevron`, `testTheGlyphScalesOutOfItsTwentyFourUnitSpace` |
| `strokeWidthInViewBox` 1.7 → 1.5 | KILLED — `testStrokeStyleResolvesTheSvgWidthIntoTheGlyphBox`, `testViewBoxAndStrokeConstantsAreTheSourcesOwn` |
| `OnboardingContentBlocks` reverted to `Image(systemName: "chevron.left")` | KILLED — `testNeitherBackChromeDrawsAnSFSymbolForItsBackControl` |
| `TitheSessionChrome.Metrics.backGlyphSize` 20 → 24 | KILLED — `testBothChromesDrawTheGlyphAtTheSourcesOwnTwentyPoint` |

**Suite:** `Passed`, **1744 total · 1740 passed · 4 skipped · 0 failed** (1738 + the 6 pins).

### Related, measured, NOT fixed under H-2 (reported)

Seven more `Image(systemName: "chevron.left")` sites live under `Screens/Redesign/`
(`ManifestoScreen.swift:123`, `ShieldPhaseScreens.swift:116`,
`CommitFlowSessionScreens.swift:59/245/483`, `PermissionsScreen.swift:114`,
`LinkConsentScreen.swift:127`). These are **not** automatically the same defect: the corpus
carries the bare chevron `M15 18l-6-6 6-6` 11 times as well as the arrow 7 times (e.g.
`Tithe Prototype.dc.html:431` draws it at `width="15"`, `stroke-width="1.8"`), so those
screens may legitimately want a chevron — but they draw an SF substitute rather than the
ported path, which is the same *mechanism* that made the session shell's arrow 38% too wide.
Measured per screen in the attribution register (§H-5) rather than changed blind.
