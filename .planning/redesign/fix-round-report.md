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
`CommitFlowSessionScreens.swift:59/245/483`, `PermissionsScreen.swift:122`,
<!-- DATED CORRECTION 2026-09-07 (polish round, LOW-4): this line read `PermissionsScreen.swift:114`;
     the site was `:122` at 6089b68 after the M-1 edit. The polish round then replaced that site with
     `TitheBackGlyph` — `Tithe Permissions.dc.html:38` draws the ARROW — and left the other six as
     chevrons, each cited. See `polish-round-report.md` §1. -->
`LinkConsentScreen.swift:127`). These are **not** automatically the same defect: the corpus
carries the bare chevron `M15 18l-6-6 6-6` 11 times as well as the arrow 7 times (e.g.
`Tithe Prototype.dc.html:431` draws it at `width="15"`, `stroke-width="1.8"`), so those
screens may legitimately want a chevron — but they draw an SF substitute rather than the
ported path, which is the same *mechanism* that made the session shell's arrow 38% too wide.
Measured per screen in the attribution register (§H-5) rather than changed blind.

---

## H-3 · Dynamic Type — FIXED, with a corrected root cause and two residuals

### (i) The tab bar's labels

**What was wrong.** Both `TitheTabBar` label sites carried a bare `.fixedSize()`, which makes a
`Text` ignore the width it is offered. Ink extents per 78pt slot at XL, measured on the
simulator from a signed build, BEFORE:

```
Home       6..84     19.33..82.67
Schedule  84..162    86.67..161.67
Clarity  162..240   162.00..239.67   <- touches Schedule and Community
Community 240..318  240.00..317.67   <- touches Clarity and Settings
Settings 318..396   318.00..392.00
```

Every label filled its slot edge to edge; adjacent labels met with a 0.33pt gap. At AX5 the
bar's ink ran **0.00..401.67** — off both frame edges.

**The measurement that came first, and what it ruled out.** The work order says to measure the
reference tab-bar label box before choosing a fix. Doing so changed the answer:

| style | reference Community ink | vs the 78pt slot |
|---|---|---|
| `.commitFlow` (`reference/homeIdle.png`) | 234.50..317.00 — **82.50pt** | **overflows by 5.5pt** |
| `.standard` (`reference/schedNormal.png`) | 240.00..315.50 — **76.00pt** | fits, 2pt to spare |

The build reproduces both to within a third of a point (`.commitFlow` 82.67; `.standard`
76.00 exactly). So on the `.commitFlow` bar the obvious fix — `lineLimit(1)` plus a
`minimumScaleFactor` against the slot — would have shrunk `Community` at the DEFAULT size and
moved the 402pt rendering. It was rejected on that measurement.

**What changed.** The label keeps `lineLimit(1)` and a `minimumScaleFactor`, but `fixedSize`
became CONDITIONAL: `.fixedSize(horizontal: dynamicTypeSize <= Metrics.labelFixedSizeCeiling,
vertical: true)`, ceiling `.large`. At or below the default, `.fixedSize(horizontal: true,
vertical: true)` is exactly what a bare `.fixedSize()` means, so the default rendering is
unchanged **by construction**, not by a measurement that happened to come out even. Above the
default the label accepts its slot. `labelMinimumScaleFactor` is 0.6: one step up needs
`78 / 92.8 = 0.84` for `Community`, and AX5 would need ~0.30, which would draw the bar at an
unreadable 3pt — so the ramp stops short and AX5 truncates inside its own slot instead.

**Evidence — default identity.** 8 tab-bar screens across BOTH styles re-captured and diffed
against the pre-change set: `homeIdle`, `homeActive`, `homeSoon`, `schedNormal`, `clarNormal`,
`commNormal`, `setPresets`, `profile` — **0 differing pixels each**.

**Evidence — XL and AX5.** Per-slot ink after the fix:

```
                XL                          AX5
Home       23.00..64.67   (41.67)     15.33..72.67   (57.33)
Schedule   85.33..158.00  (72.67)     85.33..158.00  (72.67)
Clarity   171.33..228.00  (56.67)    163.33..236.33  (73.00)
Community 241.00..314.67  (73.67)    240.67..314.33  (73.67)
Settings  321.00..390.00  (69.00)    319.00..392.33  (73.33)
extents      23.00..390.00               15.33..392.33
```

Every label strictly inside its own slot; smallest gap between neighbours 6.33pt at XL and
4.33pt at AX5; nothing outside the bar's own 6…396 padding box at either size. Verified the
same way on the `.standard` style (`schedNormal` at XL and AX5).

### (ii) The hard-coded 402pt frames

**What changed.** The five `frameWidth: CGFloat = 402` layout literals are gone.
`HomeIdleScreen`, `HomeScreen` and `HomeCommitFlowScreens` (the review named the first two;
the third is the same family and carried the same constant and five more use sites) now lay
out at `.containerRelativeFrame(.horizontal)`; so do `TitheTabSurface` and `SignInScreen`'s
photo box.

**`containerRelativeFrame`, not `maxWidth: .infinity`, and that is a measured choice.** The
flexible-frame form was tried first and it is NOT equivalent: it changes what is *proposed* to
the children, not just the reported width, and it moved ten nodes badly — `signIn` 38.5%,
`obDayTen` 19.0%, `homeActive` 18.1%, `homeEmpty` 17.4%, `obOutstanding` 17.2%,
`homeActiveBound` 17.2%, `obVerified` 16.3%, `homeUnreadable` 15.3%, `homeReclaimed` 5.3%,
`homeIdle` 5.2%. That attempt was reverted in full before anything was committed.

**Evidence.** All **99 nodes** re-captured from a fresh signed build
(`Tithe.app/Tithe` `shasum dc01f7f5f53f15309d422901b8749ede601224a9`) and diffed against the
pre-change set: **0 differing pixels on all 99.**

`TitheTabSurfaceMetrics.frameWidth` survives as a documented DESIGN-FRAME REFERENCE (not a
layout width) because `contentRegionHeight` derives from `frameHeight` beside it and because
`CommunityScreen.Metrics.photoWidth` needs a fixed box for `scaledToFill` to be clipped
against — that one is measured and documented at its own site and converting it is a separate
change with its own measurement. Stated rather than quietly left.

### The root cause the review named is CORRECTED

The review attributed the AX5 Home clipping to the fixed 402pt frames. **It was the tab bar.**

Measured: `homeIdle-AX5.png` is byte-identical (`shasum 56d187ea5574`) across (a) the tab-bar
fix alone, (b) the tab-bar fix plus `HomeIdleScreen`'s container-width change, and (c) the tab
bar fix plus all five container-width changes — and all three differ from the pre-fix shot
(`b5287ceea3ba`). The container-width change moves the AX5 rendering by nothing at all.

The mechanism: `TitheTabBar` is a sibling of the Home content inside the screen's root
`ZStack`. At AX5 its `.fixedSize()` labels made the BAR wider than 402, the ZStack takes the
width of its widest child, and the whole stack was then centred by the screen — which is why
every line lost its LEFT edge while the layout inside was intact. Fixing the labels fixed the
Home family. The container-width change is still the right structural change and is kept; it
is simply not what closed this defect.

### Clipping status per screen, at Dynamic Type L / XL / AX5

Ten screens, 30 shots before and 30 after, from signed builds. "Edge" = rows whose first or
last pixel column carries ink; "bottom inset" = ink in the 836…874pt band with the home
indicator's own pill excluded.

| screen | L | XL | AX5 before | AX5 after |
|---|---|---|---|---|
| `setHistory` | clean | clean | clean | **clean** |
| `sessionComplete` | clean | clean | clean | **clean** |
| `exitConfirm` | clean | clean | clean | **clean** |
| `setDelete` | clean | clean | clean | **clean** |
| `shield` | clean | clean | 81px in the bottom inset | **81px, unchanged (marginal)** |
| `homeIdle` | clean | tab labels collide | **567 rows clipped at the left edge** | **clean — 0 rows** |
| `homeActive` | clean | tab labels collide | **36 left / 18 right rows clipped** | **clean — 0 rows** |
| `habHold` | clean | clean | 12,920px in the bottom inset | **unchanged — NOT FIXED** |
| `fulfill` | clean | clean | 5,359px in the bottom inset, from 845.3pt | **unchanged — NOT FIXED** |
| `commitReview` | photo reaches the frame edges at every size (by design) | same | slide control low, prose on the unscrimmed photograph | **unchanged — NOT FIXED** |

Three residuals, all read by eye on the after shots and all needing a **design decision**, not
a layout literal:

* **`fulfill` at AX5** — "Confirm on my word", the secondary CTA, is cut off by the bottom
  frame edge. The review named this one. It is a sheet, not the Home family, and nothing in
  H-3's scope touches it. The decision is whether the sheet scrolls at accessibility sizes,
  drops the secondary to a smaller rung, or caps its own type size.
* **`habHold` at AX5** — the same shape, not named by the review: 12,920px of content in the
  bottom inset where L has none.
* **`commitReview` at AX5** — "Nothing moves unless you end early." sits on the unscrimmed
  part of the photograph and the slide control is pushed low. The decision is whether the
  scrim grows with the type size.

The review's own summary line — that `setHistory`, `setDelete`, `sessionComplete`, `shield`
and `exitConfirm` reflow correctly at AX5 — is confirmed measured.

### Pins and mutants

`TitheTests/TabBarDynamicTypePinTests.swift`, 4 tests: the slot arithmetic and the two
reference measurements the choice rests on, the two constants (including that the ramp reaches
the 0.84 XL requires), and two `codeOnly` source scans holding the mechanism at both label
sites.

**What this pin deliberately does NOT do, because three attempts at it were vacuous.** Three
rasterising harnesses were built and all three were rejected, each for a measured reason: an
off-window `drawHierarchy` renders a partial tree (it reported a 17.5pt "Community label" — it
was reading the glyph row); `ImageRenderer` ignores `.environment(\.dynamicTypeSize,)` for
font scaling, so **the pin passed with the fix reverted**; and a windowed `drawHierarchy` with
`traitOverrides.preferredContentSizeCategory` returned the same 93.5pt for every category
asked of it. A pin that passes with its own fix removed is worse than no pin, so none shipped.
The mechanism is pinned here; the rendering is verified on the simulator by the capture loop —
the same division of labour the rest of the program uses. This is a real gap and is named as
one.

**Mutants — 4, all killed, three batches** (files restored, `TitheTabBar.swift`
`shasum 7d8924e4da4876948fb23a627b7407433d69233b`):

| mutant | verdict |
|---|---|
| `labelFixedSizeCeiling` `.large` → `.accessibility5` | KILLED — `testLabelScalingConstantsAreTheMeasuredOnes` |
| `labelMinimumScaleFactor` 0.6 → 1.0 | KILLED — same pin's ramp assertion |
| a bare `.fixedSize()` restored on the `.standard` label | KILLED — `testNeitherLabelSiteCarriesAnUnconditionalFixedSize` |
| `.lineLimit(1)` removed from the `.commitFlow` label | KILLED — `testBothLabelSitesCarryTheSingleLineAndScaleModifiers` |

**Suite:** `Passed`, **1748 total · 1744 passed · 4 skipped · 0 failed** (1744 + the 4 pins).
**Program pass count: unchanged at 75 of 99** — as it must be, since nothing moved.

---

## H-4 · The eleven Home states had no copy pin — FIXED

### What was wrong

Of the 99 node ids, 89 appeared in at least one assertion. The ten that did not were **all of
Phase 5 except `homeIdle`**. Phase 5 carries 37 pins, but every one is a state-machine,
geometry or token pin: there was no `testXCopyIsByteVerbatim` for any Home state. Someone
could rewrite `homeFailure`'s headline or `obPending`'s sub-line and nothing would fail — and
the only other tripwire is the pixel diff, which is not a reliable signal here. Five of these
eleven are over gate, and **H-2 measured directly that a plainly wrong glyph moves the diff by
0.01pp**, which is the strongest possible argument for this finding.

### What changed

`TitheTests/HomeCopyPinTests.swift`, 4 tests over a **46-row table** covering all eleven
<!-- DATED CORRECTION 2026-09-07 (polish round, LOW-4): this said "45-row"; the table has 46 rows,
     re-counted. `ship-check.sh`'s floor comment carried the same number and is corrected too. The
     assertion itself was `>= 45`, so it was mis-described rather than wrong; it now reads `>= 46`. -->
nodes. Every string was extracted from the prototype corpus in this session and carries its
own citation — `Tabs` = `Tithe Tabs.dc.html`, `Commit` = `Tithe Commit Flow.dc.html`. A
sample of the table:

| node | string | source |
|---|---|---|
| `homeIdle` | `Decide where your attention goes.` | Commit:521 |
| `homeIdle` | `And what it’s worth.` | Commit:524 |
| `homeFailure` | `Screen Time access is off.` | Tabs:198 |
| `homeFailure` | `Tithe can't shield anything without it.` | Tabs:200 |
| `obOutstanding` | `Complete the transfer you set.` | Tabs:138 |
| `obDayTen` | `Keep it open, or settle it another way` | Tabs:236 |
| `obPending` | `Attested from your side now. Your bank confirms within two business days, and only then does it read as verified.` | Commit:586 |
| `obVerified` | `reached Future` | Tabs:186 |
| `homeEmpty` | `Start with what your attention is worth.` | Tabs:208 |
| `homeUnreadable` | `We can't read your Tithe history right now.` | Tabs:216 |
| `homeReclaimed` | `Finished at 21:22.` | Commit:526 |

Two things about the comparison, both deliberate and both stated in the file:

* **Embedded `\n` normalises to a space.** Three of these strings carry a line break that pins
  the reference's own measured wrap (`heroLine`, `failureHeadline`, `obPendingHeadline`) — a
  layout decision recorded in the copy, not a copy change. `\u{...}` escapes resolve for the
  same reason: `And what it’s worth.` is `\u{2019}` in Swift and `’` in the prototype's JS.
* The scan runs over `codeOnly(...)`, so a string surviving only in a comment does not satisfy
  its pin.

**Four strings are template-derived** and are labelled as such, with the template cited rather
than a literal — `14 apps will be shielded until 22:00.` (Commit:525),
`moved to Future — pending` (Commit:531), `On its way to Vanguard brokerage.` (Commit:585
with `dest` at Commit:393). A fourth test asserts that set has not changed, so a literal that
becomes a template (or the reverse) is caught as the copy-provenance change it is.

**All 45 rows verified against the corpus in this session.** Two fixture values are
arithmetic, not copy, and are excluded with the reason recorded: `2h 52m`
(`homeActiveRemainingLabel`) and the `$25` figure.

### Evidence

Test-only change; no screen moved and none was re-captured.

**Mutants — 3, all killed, three batches, files restored `shasum`-verified:**

| mutant | verdict |
|---|---|
| one character removed from `HomeScreen.Copy.failureSub` ("can't" → "cant") | KILLED — `testEveryHomeStateCarriesItsPrototypeCopyByteVerbatim` |
| one character removed from `ScreenFixtures.homeSoonSubLine` ("22:00." → "22:0.") | KILLED — same pin |
| the curly apostrophe removed from `HomeIdleScreen.Copy.subLine` | KILLED — same pin |

The second test exists so the first cannot be defeated by deleting rows: it asserts all eleven
node ids are covered and that the table has not shrunk below 45 rows.

**Suite:** `Passed`, **1752 total · 1748 passed · 4 skipped · 0 failed** (1748 + the 4 pins).

---

## H-5 · Attribution for all 24 over-gate screens — DONE, two measured fixes

The full register is `.planning/redesign/attribution-register.md` — 24 rows, one per over-gate
screen, each with its band histogram (tenths, % of diff), its dominant band read
reference-against-build in the gate's own geometry, and its mechanism named in one of the
standard forms.

**Method.** The histogram is read off the gate's OWN diff image (`build/diff/<node>.png`,
magenta = differing), so the numbers reconcile with `compare.mjs` by construction rather than
by re-implementing its mask and crop. The dominant band is then cropped reference-against-build
with the reference's lip rows dropped exactly as `compare.mjs` drops them and the 3x shot
resampled to the 2x grid by the same rule, and read — by row-ink run extents, by cream-run
scans for cards, and by eye.

### What it changes about the ledger's reconstructed class summary

Measured, the summary is mostly right and materially incomplete. **Photography is 8 of 24, not
six.** **Per-glyph / registration is 6.** And **three classes it did not contain at all account
for 8 of the 24**: a `+13.5pt` offset of the shared `amount` block on `amountFuture` /
`amountCause` / `fitTarget`; glyph substitution still live in the Link family (`linkChoose`,
`linkConsent`) — the same defect class H-2 fixed for the back arrow; and one-off block offsets
on `commitUnlock` and `sessionSetup` / `sessionSetupDark`. And **`charityPicker`, the worst
number in the program at 8.09, is not a residual at all** — 61.9% of its diff is one
full-width pill's fill tone, the M-11 state divergence, with the pill's geometry identical
(top −1.0pt, height 57.5pt in both).

### The one screen this round moved: `paywall` 3.59 → 2.74

Two defects in the dominant band, each with a markup value and a source line:

* `TithePlanCard.Metrics.nameToNoteGap` stood at **18** — a superseded pre-line-box nudge. The
  markup is `gap:5px` (`Tithe Prototype.dc.html:343`). `PaywallScreen`'s own `Metrics` block
  <!-- DATED CORRECTION 2026-09-07 (polish round, LOW-4): was `:342`; re-read at the source, the
       inner column's `gap:5px` is at `:343` (`:342` is the button). -->
  had its nudges removed in the 2026-09-03 line-height round with a comment saying so; this one
  was missed because it lives in `ConvergenceContentBlocks.swift`, not the screen file.
* `Tithe Prototype.dc.html:340` gives the plans wrapper its own `margin-top:8px` on top of the
  <!-- DATED CORRECTION 2026-09-07 (polish round, LOW-4): was `:339`; re-read at the source, `:339`
       is the `<sc-if value="{{ hasPlans }}">` and the wrapper with `margin-top:8px` is at `:340`. -->
  row gap. It was absent, and the whole block sat 9pt high.

Measured, cream-run scan at x=44pt in the gate's own geometry:

```
reference           228.0..317.5    height  89.5
build, before       219.5..319.5    height 100.0     3.59%
build, gap fixed    219.5..306.5    height  87.0     4.62%   <- WORSE
build, both fixed   227.5..314.5    height  87.0     2.74%
```

**Correcting the gap alone made the screen measure worse** — the over-tall card had been
accidentally aligning its BOTTOM edge with the reference, so one defect was masking the other.
That middle row is recorded in the pin file as well as here, because it is the kind of result
that gets a correct fix reverted. Same class as Phase 10 Task 0(b), except the second
correction pays it back. `paywall` is still 0.24pp over gate; the residual is the card at 87.0
against 89.5, a line-box-versus-CSS-leading difference.

Pin: `TitheTests/PlanCardGeometryPinTests.swift` (3), including a pin on the markup's own
height arithmetic. **Mutants: 2, both killed** (`nameToNoteGap` 5 → 18;
`plansMarginTop` 8 → 0), files restored.

### What was deliberately NOT fixed, and why

* **The `amount` block's +13.5pt offset** (3 screens, ~12% of the program's failing diff).
  Measured to the tenth of a point — figure +13.5, caption +14.5, track +13.5, min/max +15.0,
  steppers +12.5, with heights matching, while the head above (−0.5pt) and the CTA below
  (−1.0pt) are correct. But **no constant is wrong**: `outerGap 34`, `figureGap 8`,
  `trackGap 12`, `stepperGap 12` and the `amountFigure` line box (88 × 0.92) all match
  `Tithe Prototype.dc.html:276-292`. Without a wrong value there is nothing to correct, and the
  program's own rule forbids an unsourced nudge — this is exactly what `clarNormal`'s "no
  source for a nudge" means. Handed on with its numbers.
* **Glyph substitution in the Link family.** `Tithe Link Account.dc.html` draws hand-authored
  paths (the eye `M2 12s3.6-6 10-6 10 6 10 6-3.6 6-10 6-10-6-10-6Z`, the history glyph
  `M3 12a9 9 0 1 0 2.7-6.4` + `M3 4v5h5` + `M12 8v4.5l3 1.8`, and Lucide `trending-up`);
  `LinkConsentScreen.swift:180,209` draws SF Symbols. Same class as H-2 and the same fix — but
  H-2's fix was justified by a measured ink-box mismatch per glyph, and that measurement has
  not been made here. Fixing blind would move `linkChecking` (1.72) and `linkComplete` (1.74),
  both inside gate.
* **`charityPicker`'s CTA state (M-11).** Needs a founder or design decision: either the
  reference was captured with a cause selected, or `CharityPickerScreen.swift:11`'s inert-CTA
  rule contradicts the reference. Not a Swift defect to fix blind.

Eight of the 24 rows have a measured offset and a named band but **no wrong constant**. The
register says so rather than dressing a mechanism up as a diagnosis.

---

## MEDIUM findings — 6 fixed, 5 stated as decisions, 1 out of bounds

Pixel-neutral: all 99 nodes re-captured from a fresh signed build
(`shasum 1396baf9cccca480f8a3c22dd01459e04de91349`) after this round and diffed against the
pre-round set — **0 differing pixels on all 99.**

### Fixed

**M-1 · Reduce Motion at three unguarded sites, and a 440ms animation.**
`SignInScreen.swift:88` and `PermissionsScreen.swift:105` animated unguarded, and
`TitheTermsSheet.swift:94` used `TitheAnimation.standard`, a plain `Animation` rather than the
reduce-motion-aware helper. All three now go through
`TitheAnimation.motion(_:reduceMotion:)`. `PermissionsScreen`'s step cross-fade also came in
from **440ms to 420ms**, CLAUDE.md's own ceiling. The terms sheet needed a `ViewModifier`
rather than a bare `@Environment`, because its call site is a `View` extension, which cannot
read the environment — the shape SwiftUI requires, noted at the site so it does not read as
ceremony. **All 10 animation sites in the tree now honour Reduce Motion** (9 through the
helper, 1 through `ManifestoScreen`'s equivalent hand-rolled ternary).

**M-2 · The one `Color(hex:)` in a screen file.**
`PermissionsScreen.swift:450`'s `groundColor` is now `TitheColors.inkLightMode`, which is
`Color(hex: "2B1F14")` at `TitheDesignSystem.swift:523` — **the same value**. The 14-line
dated DIVERGENCE above it stands word for word: this screen still renders the warm brown the
reference shows and NOT the D11-ruled `TitheColors.ground`. It simply does not need a literal
to say so. Verified 0 differing pixels on `permissions`.

**M-3 · `TitheMicroLabel`'s claim that uppercase "lives here and nowhere else".**
The claim was never true as an absolute — seven other sites apply it. Corrected at its own
site with a dated correction that names all seven and why each is there, and the truth is now
held **executably** by the linter's allow-list rather than by a comment.

**M-6 · Two tautologies, one of them load-bearing.**
`WorthyHabitsPhase9bPinTests`' `habViewLight` identity assertion was
`XCTAssertEqual(H.Screen.habits(marked: .some), H.Screen.habits(marked: .some))` — true by
`Equatable` synthesis, unfailable. Re-aimed at the two **router resolutions**, the falsifiable
form `NodePairIdentityPinTests` already uses. **The review's own named mutant now kills it**:
repointing `DebugScreenRouter`'s `habViewLight` arm to `.habits(marked: .all)` fails
`testHabViewLightIsHabViewOnThePaperThemeAndNotASecondScreen`, measured. The second tautology
(`WorthyHabitsSessionEndPinTests:1306`) is deleted, with a comment saying which assertion
carries that pin's load.

**M-7 · The program-wide design linter the process had been assuming existed.**
`TitheTests/RedesignDesignLinterTests.swift`, 9 tests. It sweeps every file under
`Screens/Redesign`, `Components/Redesign` and `Debug` **enumerated from disk** — not a
hard-coded list, which was the review's whole point — guarded by a floor on how many files the
sweep visited so a broken enumeration fails loudly rather than passing vacuously. Seven rules:
colour literals (M-2), string-literal font faces (M-4), `.system(size:)` off SF Symbols (M-3),
uppercase (M-3), shadows (M-9), tap targets (M-12), and Reduce Motion plus the duration
ceiling (M-1).

It lives in the test target rather than `scripts/` deliberately: it then runs on every suite
invocation, it is counted by the floor, and **its allow-lists sit beside the reasoning that
justifies them**. Each rule carries the known, reported divergences transcribed with a reason,
so the linter is a tripwire for anything NEW and the allow-lists are the branch's reported
divergence register in executable form — shrinking one is a fix, growing one is a decision
that has to be written down there.

**M-12 · A tap target below 44pt.**
`SignInScreen`'s password reveal was 40×40. The box is **not** grown — that would move the
icon 2pt in its trailing-aligned slot — the HIT REGION is, by
`.contentShape(Rectangle().inset(by: -2))`: 40 + 2×2 = 44, zero layout change by construction,
and verified at 0 differing pixels on `signIn`.

### Stated as decisions, not fixed

* **M-4 · 32 `Font.custom` sites minting ~15 off-table rungs.** The mechanism is wrong (the
  scale lives in 12 places) but the correction is to ADD the rungs to `TitheTypography`'s
  canonical table with their citations — which is a `02-TOKENS §3` table change, i.e. a design
  decision, and a 32-site edit whose pixel risk is real. The linter now holds the part that is
  unambiguous: no face may be named by string literal. **Decision needed: does §3 gain the ~15
  measured rungs, or do the screens?**
* **M-5 · Hand-rolled buttons and fields in `SignInScreen`.** `03-PRIMITIVES`' sanctioned
  answer is "add the parameter", and Phase 10 Task 0(b) proved the mechanism. But the fill/ink
  pair `SignInScreen` needs is genuinely not on `TithePillButton`'s style table, so this is a
  new style row — a design decision, and one that moves the one screen a member sees before
  they have an account. **Decision needed: which style row, at what fill/ink?**
* **M-8 · Eleven files mint their own gutter at five values (32 ×5, 30 ×3, 26 ×2, 34, 24).**
  These probably follow their own markup, which would make them a reported divergence class
  rather than a bug — but nobody reported them and `TitheSpacing.gutter` is now decorative.
  **Decision needed: are the five values markup-true (in which case §4's two-value table is
  wrong and should carry all five), or is this drift?** Not fixable without that ruling; a
  blind normalisation would move eleven screens.
* **M-10 · Six files over the repo's own 800-line maximum.** A split is a large mechanical
  refactor across `TitheDesignSystem.swift` (2,799), `WorthyHabitsPinTests.swift` (1,497),
  `HabitsScreens.swift` (1,263), `HabitsContentBlocks.swift` (947), `ClarityScreen.swift`
  (826) and `HomeScreen.swift` (814). Deliberately not bundled with a behavioural fix round —
  it would make every other diff in this round unreadable.
* **M-11 · `charityPicker`'s CTA state.** Measured in the attribution register: 61.9% of the
  worst number in the program is one pill's fill tone, with the pill's geometry identical.
  Needs a founder or design ruling, not a Swift edit.

### Out of bounds

* **M-9 · CLAUDE.md's sanctioned-shadow line is stale** — it says "the Shield panel", and the
  Shield panel draws no shadow; `00-SHELL.md:152` names the exit-deck card. **`CLAUDE.md` is
  outside this round's permitted paths**, so the correction is filed rather than made. What
  IS done: the linter's shadow rule carries the correction in its own failure message, so a
  future reviewer acting on the stale rubric — by adding a shadow to the Shield panel — turns
  the suite red.

### LOW

* **L-6 · duplicated test helpers** — first instalment shipped with H-2:
  `TitheTests/RedesignSourceScan.swift`, one `sourceFile` / `codeOnly` with the correct
  (block-comment-aware) stripper, used by every test added in this round. Migrating the
  existing 13 copies is mechanical and would touch every pin file at once; deliberately not
  bundled here.
* **L-1, L-2, L-3, L-4, L-5, L-7, L-8, L-9** — not fixed. L-2 (two wrap-point divergences on
  `ledger` and `habView`) is the only one with a known mechanism and both screens are inside
  gate at 1.32 and 1.93; changing a wrap point is a layout-in-copy edit with the same
  founder-adjacent character as FD-5, so it is left for a round that can measure it properly.

### One process note worth carrying

A mistyped `-only-testing:` class name **runs zero tests and reports `TEST SUCCEEDED`**.
The M-6 mutant was first run against `TitheTests/WorthyHabitsPinTests` when the test actually
lives in `TitheTests/WorthyHabitsPhase9bPinTests` (the file holds three classes), and the
result read as a SURVIVING mutant. It was caught by reading the executed-test count — 28,
when the class the pin lives in has 17 — not by reading the verdict. Same family as the Phase
9a batch-E masking and Phase 9b's K3: **read which pin ran, not whether the run was green.**

---

## Gate, floor, and evidence

**Floor 1729 → 1764 (+35), and the arithmetic is exact.**
`git diff 48d52ac HEAD -- TitheTests/` shows **36 added `func test` and 1 removed**. The
removal is a SIGNATURE CHANGE, not a deletion:
`testHabViewLightIsHabViewOnThePaperThemeAndNotASecondScreen` gained `throws` when M-6 re-aimed
it, so the old signature line reads as removed and the new one as added — the same class as the
documented renames in `b596c24` and `49e312f`. Net +35, and 1764 − 1729 = 35.

| file | tests |
|---|---|
| `HoldControlAccessibilityTests.swift` (H-1) | 9 |
| `BackGlyphPinTests.swift` (H-2) | 6 |
| `TabBarDynamicTypePinTests.swift` (H-3) | 4 |
| `HomeCopyPinTests.swift` (H-4) | 4 |
| `PlanCardGeometryPinTests.swift` (H-5) | 3 |
| `RedesignDesignLinterTests.swift` (M-7) | 9 |
| `RedesignSourceScan.swift` (L-6, shared helper) | 0 |

**Mutants: 29 in 15 batches — 28 killed, 1 recorded as surviving with its measured reason.**
Every mutated file restored and `shasum`-verified against its pre-mutant value. Batches were
composed so no two mutants in a batch share a detector, and one (H-1 batch B) was run alone
precisely because it would have blinded another's detector.

**Program pass count: 75 of 99 at entry, 75 of 99 at exit.** One screen moved materially
(`paywall` 3.59 → 2.74) and four by 0.01pp; nothing regressed. Against the handoff's own
published gate (`05-VISUAL-VERIFICATION §1`, 1.0 / 2.0) the count is unchanged too — this
round did not close a screen, and says so.

**Evidence**, in `/Users/irelandmcgill/Tithe/scratchpad/redesign-phase0-evidence/`:

* `fixR-<node>-side-by-side.png` — **37 composites**, one per screen whose pixels moved
  (23 onboarding-spine nodes and 13 session-chrome nodes from H-2, `paywall` from H-5, and
  `splash`, whose 147px is capture noise on an animating screen and is included for
  completeness rather than because anything changed).
* `fixR-scoreboard.png` — all 99 nodes, before → after, with the gate verdict.
* `fixR-dynamic-type-grid.png` — the ten review screens at L / XL / AX5 after H-3.

---

## Two things that would have shipped as false claims, and how they were caught

Both are recorded because the mechanism that produced them is general.

**1. A pin that passed with its own fix reverted.** The first `TabBarDynamicTypePinTests`
harness used `ImageRenderer` with `.environment(\.dynamicTypeSize, .xLarge)`. It rendered the
labels at their DEFAULT size, so `testEveryTabLabelStaysInsideItsOwnSlotOneStepUp` passed with
`labelFixedSizeCeiling` set to `.accessibility5` — i.e. with the H-3 fix switched off. It was
caught by running the mutant, not by the pin being green. Two further harnesses failed the same
way for different reasons. None shipped, and the file says so.

**2. A mutant that read as SURVIVING because the test never ran.** `-only-testing:` with a
mistyped class name executes zero tests and reports `TEST SUCCEEDED`. The M-6 mutant was first
run against `TitheTests/WorthyHabitsPinTests` when the pin lives in
`TitheTests/WorthyHabitsPhase9bPinTests` — the file holds three classes. Caught by reading the
executed-test count (28, where the right class has 17), not the verdict. Same family as the
Phase 9a batch-E masking and Phase 9b's K3: **read which pin ran, not whether the run was
green.**

---

## What a next round should take first

1. **`charityPicker`'s CTA state** (M-11) — one ruling closes 61.9% of the worst number in the
   program.
2. **The `amount` block's +13.5pt offset** — three screens, one block, a number measured to the
   tenth of a point and no constant to correct. It wants a fresh read of
   `Tithe Prototype.dc.html:276`'s flex arithmetic against SwiftUI's, not another nudge.
3. **The Link family's glyph substitution** — the same fix H-2 shipped, needing only the
   per-glyph ink-box measurement first, and two of its four screens are inside gate so the
   measurement has to come before the port.
4. **`fulfill` / `habHold` / `commitReview` at AX5** — three design decisions, measured and
   pictured in `fixR-dynamic-type-grid.png`.
5. **M-4 and M-8** — the two `02-TOKENS` table questions (does §3 gain the ~15 measured type
   rungs; are the five gutter values markup-true). Both are design decisions blocking real
   cleanups.
6. **CLAUDE.md's sanctioned-shadow line** (M-9) — a one-line rubric correction this round was
   not permitted to make.
