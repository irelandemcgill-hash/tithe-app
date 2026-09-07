# Nav-chrome geometry round, `redesign-2026-09`

Work order: the three defects the glyph/a11y round measured and did not fix
(`glyph-a11y-round-report.md` §4 items 4, 5, 6 and 7). Written incrementally, one section
per unit, as each is verified. Every number is produced in this session unless labelled
*asserted-by-others*.

## Lane

| thing | value |
|---|---|
| worktree | `/Users/irelandmcgill/Tithe/.claude/worktrees/redesign`, branch `redesign-2026-09` |
| base | `31c6211` (the ledger commit after `ecf9d32`) |
| DerivedData | `~/Library/Developer/Xcode/DerivedData/tithe-redesign-polish` (reused) |
| simulator | `tithe-redesign-p10-sim` `23488B64-3DF9-4381-A8D9-678B29E32A29` (iPhone 16 Pro, iOS 26.2), booted, reused |
| bundle id | `com.takeyourtithe.tithe` |
| gate | FD-11 with FD-16's tier list — photo <= 4.5%, text <= 2.5%; band attribution above 1.0% |
| suite floor at entry | `MIN_IOS_TESTS=1791` |

**Entry state reproduced before anything was changed.** The lane's existing build product
(`Tithe.app/Tithe` `shasum c2b0e59da65bf06850fcadbc3c616b517445802a` — the a11y round's own
final binary) was reinstalled, the status bar overridden to the documented values,
`simctl terminate` run before every launch, and the six nodes this round touches or examines
captured into `build/shots-nav-entry/`. Against the committed `build/shots/`:

```
linkConsent 0 · manifesto 0 · shieldConfirm 0
commitPaths 0 · commitReview 0 · commitUnlock 0      differing pixels
```

All six passed `p9-landmark.mjs` (real screens, not springboard PNGs).

---

## 0 · The reference frame — measured first, because two of the three defects are stated in
##     reference coordinates

Everything below is quoted in RAW reference-PNG points unless it says otherwise, so this has
to come first.

Every one of the 99 reference PNGs is 804 x 1750px — 402 x **875**pt at 2x, one point taller
than the 874pt design frame. `compare.mjs` already documents part of why (its "Reference lip
crop" block: a 2-device-row lip of page ground, and a `[data-screen-label]` element that
"carries a 1px border"). What no round had done is **measure what that border does to the
coordinates every geometry claim is made in**, and it turns out to be exactly the 2pt that
defect (7) is made of.

**Measured three independent ways, this session.**

*(a) The live DOM.* `_claude_code/tools/zzn-domgeo.mjs` (new) renders each sheet through the
same Playwright path `capture-references.mjs` uses, then reads `getBoundingClientRect()` for
the frame and its back control. Every frame reports `box-sizing: border-box`,
`border-top-width: 1px`, `402 x 874`. Every back button's border-box top is **its markup
`top:` plus one**:

| node | sheet · label | markup | DOM top, frame-relative |
|---|---|---|---|
| `shieldConfirm` | Session Loop · Shield — confirm | `Tithe Shield.dc.html:109` `top:118px` | **119** |
| `commitPaths` | Session Loop · Choose the path | `Commit Flow:143` 56 + `:144` `padding:6px` | **63** |
| `commitReview` | Session Loop · Commit | `Commit Flow:171` `top:66px` | **67** |
| `commitUnlock` | Session Loop · Ending it early | `Commit Flow:239` `top:66px` | **67** |
| `linkConsent` | Future Branch · Consent | `Link Account:30` 62 + `:39` `padding:4px` | **67** |
| `manifesto` | Onboarding · Manifesto | `Tithe Manifesto.dc.html:48` `top:88px` | **89** |

The absolute `top:` values are resolved against the frame's *padding* box, which the 1px
border insets — so the frame's own interior origin is 1pt below the PNG's frame edge.

*(b) The reference's own pixels.* Column x=400 of `reference/commitUnlock.png`: rows 0-1 are
`rgb(240,238,230)` (the handoff page's ground — the lip), rows 2-3 are `rgb(29,21,21)` (the
frame's border ink, the invariant `compare.mjs`'s census already uses), rows 4+ are
`rgb(45,33,31)` — the screen's own `#2E2220` radial-gradient top. **Screen origin = raw PNG
pt 2.**

*(c) Every other top-anchored element carries the same +2.* Not just the chevrons:

| landmark | markup | raw reference | build |
|---|---|---|---|
| `shieldConfirm` Tithe wordmark | `Tithe Shield.dc.html:113-114` — 132 spacer, `height:13px` | ink **134.00..147.00** | 132.00..145.00 |
| `commitPaths` header row | 56 + 6 | ink **75.50..86.50** | 73.33..84.67 |
| `commitReview` headline L1 | flow | **126.00** | 124.33 |
| `manifesto` Tithe wordmark | `:46` `top:106px;height:11.56px` | ink **108.00..119.00** | not drawn (see §4) |
| `manifesto` Skip | `:52` `top:88px;height:48px` | ink centre **113.50** | 88.50 |

**So: a markup `top:T` lands at raw reference pt `T + 2` (1pt lip + 1pt border).**
`compare.mjs` crops the lip and not the border, so inside the comparison grid the constant is
**1pt**, uniform across all 99 references and every element on them. That residual is the
program's, not a screen's, and this round does not touch `tools/redesign-diff/`.

---

## 1 · `linkConsent`'s back/progress row — defect (4), CLOSED

### What the markup says, read at the line

`Tithe Link Account.dc.html:28` opens the frame's own flex column. Its children, in order:

* `:30` — `height:62px;flex:none`, the status row. Nothing of the app's is drawn into it; the
  real simulator status bar occupies it (`05-VISUAL-VERIFICATION.md` §2).
* `:39` — `padding:4px 24px 0`, the back/progress row. `:40` is the `width:44px;height:44px;
  margin-left:-12px` button, `:43-46` the two `flex:1` 3pt bars at gap 8.
* `:49` — `padding:26px 34px 0`, the head.

So the row's own top edge is **62 + 4 = 66**, and the head clears **62 + (4 + 44) = 110**.

### The defect

`LinkConsentScreen.backAndProgressRow` — an absolute ZStack overlay — carried
`.padding(.top, 4)`: the row's own padding with the status row left out. The content column
immediately above it already got `.padding(.top, Metrics.statusRowHeight + Metrics.backRowHeight)`
= 110 and was correct. Fixed by composing the row's offset from the same two constants:

```swift
static let backRowTop: CGFloat = statusRowHeight + backRowPaddingTop   // 62 + 4
```

`Metrics` gained `backRowPaddingTop` (`:39`) and `backButtonSize` (`:40`) so the row's offset
arithmetic and the tap target cannot drift apart; `backRowHeight` is now
`backRowPaddingTop + backButtonSize` rather than a `4 + 44` literal.

### Measured — ink, in points, `zzg-probe.mjs` / `zzg-rows.mjs` (build 3x, reference 2x)

| landmark | build BEFORE | build AFTER | raw reference | markup |
|---|---|---|---|---|
| chevron ink centre y | 26.17 | **88.17** | 89.50 | 66 + 22 = 88 |
| progress bar 1 centre y | 26.17 | **88.17** | 89.50 | 88 |
| progress bar 1 x span | 70.00..220.00 | 70.00..220.00 | 70.00..220.00 | 70..220 |
| chrome row band (full width) | 20.67..39.00 | **82.67..93.67** | 84.00..95.00 | 82.5..93.5 |

The row moved **62.00pt**, exactly the constant that was missing. The AFTER position is the
markup's to a hundredth; the 1.33pt that remains against the raw reference is §0's 2pt frame
offset less measurement bias on a round-capped stroke — inside the comparison grid it is the
program-wide 1pt.

The BEFORE row was not merely high, it was **occluded**: bar 1's ink measured
`x 100.00..140.00` in the before-shot where the reference has `100.00..200.00` — the dynamic
island (x ~138..263) was painted over it.

### Diff

`node compare.mjs linkConsent`: **4.27% -> 4.09%** (59,950 -> 57,531 differing px). Still over
the 2.5% text gate.

**Band attribution (FD-11, REQUIRED — the node is over 1.0%).** `p9-attrib.mjs`, 50pt bands on
the cropped reference grid, before and after:

```
band        BEFORE      AFTER      what is in it
50-100pt     3,598      1,179      the back/progress row  <- this fix, -2,419 px
150-200pt   10,082     10,082      title line 2
300-350pt    9,222      9,222      row 1 body
450-500pt    8,013      8,013      row 2 body
400-450pt    7,135      7,135      row 2
350-400pt    5,268      5,268      row 1 body / row 2 head
500-550pt    4,795      4,795      row 3
200-250pt    4,653      4,653      subtitle
```

Every band except the chrome row's is byte-identical before and after, which is the fix's own
scope proof. **The residual 4.09% is line-height, not chrome**, and it is measured:

| landmark | raw reference | build | markup |
|---|---|---|---|
| title line 1 top | 142.00 | 139.33 | 136 (+2 = 138) |
| title line 2 top | 177.00 | 171.33 | line pitch 32 x 1.10 = **35.2** |
| title line pitch | **35.00** | **32.00** | 35.2 (`:50` `line-height:1.1`) |
| row-1 body line pitch | **22.00** | **15.00** | 15 x 1.45 = **21.75** (`:62` `line-height:1.45`) |
| row 3 head top | 514.00 | 459.33 | — |

The three row bodies (`LinkConsentScreen.row`, the 15pt `.custom` `Text`) carry no
`.titheLineBox(_:)` at all, so they render at the font's natural leading (15.00pt) against the
source's 21.75, and the head's two lines render at 32.00 against 35.2. The error accumulates
down the column to **54.67pt** by row 3. That is where the remaining 4.09% is, and it is a
type-leading defect, not a nav-chrome one. Filed in §5.

### Sibling check

`grep -rn "backAndProgressRow" --include=*.swift .` returns **three hits, all in
`LinkConsentScreen.swift`** (its doc comment, its ZStack call site, its declaration). No other
screen composes that row. The wider sweep — `grep -rn "padding(.top, 4)"` over
`Tithe/Screens/Redesign/` and `Tithe/Components/Redesign/` — returns exactly one other hit,
`HomeCommitFlowScreens.swift:206`, which is a hero-figure inset inside an already-offset
content column, not chrome. **No sibling carries this defect.**

### The pin

`TitheTests/NavChromeGeometryPinTests.swift` (new), 2 tests for this unit:

* `testLinkConsentChromeRowStartsBelowTheStatusRowNotAtTheFrameTop` — the composed constant,
  the row's use of it, and a negative on the bare `.padding(.top, 4)` literal that WAS the
  defect.
* `testLinkConsentChromeRowIsBuiltFromItsMarkupsOwnBoxModel` — the four constants against
  their markup lines, the content column's offset, and a negative on the re-appearance of the
  `44` literal.

**Mutants — 2, one batch, disjoint detectors, both KILLED.** Executed-case count read out of
the result bundle on both runs (1793 of 1793).

| mutant | verdict |
|---|---|
| `backRowTop = statusRowHeight` (the `+ backRowPaddingTop` dropped) | KILLED — `testLinkConsentChromeRowStartsBelowTheStatusRow…` **only** |
| the tap target back to a `.frame(width: 44, height: 44)` literal | KILLED — `testLinkConsentChromeRowIsBuiltFromItsMarkupsOwnBoxModel` **only** |

Exactly 2 failures on the batch run, one per mutant. File restored and `shasum`-verified:
`LinkConsentScreen.swift 489fbb3db207604ada6864984250c747e0d56868`.

**Suite after this unit: 1793 total · 1789 passed · 4 skipped · 0 failed** (`xcrun
xcresulttool get test-results summary` on `/tmp/nav-r1.xcresult`).

---

## 2 · `manifesto`'s chrome — defects (5) and (6), CLOSED

### What the markup says

* `:48` — `<button aria-label="Previous" disabled="{{ atStart }}" style="position:absolute;
  left:14px;top:88px;width:48px;height:48px;…;color:#EDE7D3;opacity:{{ prevOpacity }}">`
* `:52` — Skip, `position:absolute;right:14px;top:88px;height:48px;padding:0 14px`
* `:121` — `prevOpacity: i === 0 ? 0 : 0.72`

One row, one origin: **top 88, gutter 14 on both sides**, and the back control **invisible on
the first beat** — which is the beat `reference/manifesto.png` captures.

`ManifestoScreen.Metrics` carried `chromeTop = 64` / `chromeHorizontal = 16`, from
`02-onboarding.md`'s own row ("back 48x48 at left16/top64; Skip at right14/top88") — which
gives the two controls in ONE row two different origins, and neither pair is the node's. The
node outranks the section doc (`07-DECISIONS.md` §1). And the ink opacity was
`Metrics.backInkOpacity` (0.72) unconditionally.

### What changed

* `chromeTop` 64 -> **88**, `chromeHorizontal` 16 -> **14**, each carrying `:48`/`:52` and the
  reason the section doc's numbers were not used.
* `Metrics.backHiddenOpacity = 0` (`:121`'s first-beat value) and a new
  `ManifestoScreen.backInkOpacity(atBeat:)` — the source's own ternary, exposed rather than
  inlined so the pin can assert the behaviour through the type (`Metrics` is `private`).
* `:48`'s `disabled="{{ atStart }}"` needed nothing: the action was already beat-guarded
  (`if beatIndex > 0`), which the glyph round had already recorded.

### Measured — ink, in points

| landmark | build BEFORE | build AFTER | raw reference | markup |
|---|---|---|---|---|
| back chevron, old position (`x 25..52, y 76..102`, lum 60) | **6.33 x 11.00 @ (40.17, 88.17)** | — | — | — |
| back chevron, source position (`x 25..52, y 100..126`, lum 60) | no ink | **NO INK** | **NO INK** | opacity 0 at beat 0 |
| Skip ink centre y | 88.50 | **112.50** | 113.50 | 88 + 24 = 112 |
| Skip ink x span | 342.33..371.33 | **344.67..373.33** | 345.00..373.50 | right 14 + padding 14 |

The back control is gone from the beat the reference captures, and Skip moved 24.00pt down and
2.33pt right. Both land within §0's 1pt frame constant of the reference.

### Diff

`node compare.mjs manifesto`: **2.73% -> 2.67%** (38,367 -> 37,496 px). PASSING (photo tier,
<= 4.5%) before and after; the band notice still applies.

**Band attribution (FD-11).** `zzn-attrib.mjs` (`p9-attrib.mjs` with the top-8 cut removed and
sorted by y), every 50pt band, before and after:

```
band          BEFORE     AFTER     delta   what is in it
50-100pt         772       142      -630   the chrome row's OLD position
100-150pt      2,994     2,753      -241   the chrome row's SOURCE position + the wordmark
(every other band, 150-900pt)  BYTE-IDENTICAL, 0 delta
```

Two bands moved, both chrome, and nothing else on the screen did. That is this unit's scope
proof.

**Where the residual 2.67% is** — measured, not guessed:

| landmark | raw reference | build | delta |
|---|---|---|---|
| beat-1 headline, 3 lines | 341.50 / 378.50 / 415.50 | 340.33 / 377.33 / 414.33 | **1.17** (the frame constant) |
| CTA label ink | 731.50..744.00 | 769.33..782.00 | **37.83 LOW** |
| dots | 811.00..816.00 | 829.00..834.00 | **18.00 LOW** |
| Tithe wordmark (`:46`, `left:155;top:106;92 x 11.56`) | ink 108.00..119.00 | **not drawn** | — |

* The text block is right to the frame constant, so bands 200-700pt are photograph and type
  rendering, not position.
* Bands 700-850pt (13,165 px, **35% of the whole residual**) are the CTA and the dots. Cause,
  read at the line: `:69` wraps every dot in a `width:44px;height:44px` button, so the dots
  ROW is 44pt tall and the 5pt bar is centred in it. `ManifestoScreen.dots` draws the 5pt
  capsules with no such row, which puts the dots 18pt low and — because the CTA sits one
  `gap:24` above the row — the CTA 39pt low. Filed in §5; it is a distinct defect from the
  chrome row and deserves its own measured unit.
* Band 100-150pt's residual 2,753 px is dominated by the wordmark at `:46` that the build does
  not draw at all. Also §5.

### Every manifesto beat node on the router

`Tithe/Debug/DebugScreenRouter.swift` exposes `manifesto` and no per-beat node; the 99-node
capture set contains exactly one manifesto entry. **There is no second beat node to re-diff.**
The pin covers the other four beats by asserting `backInkOpacity(atBeat:)` over
`1..<ManifestoScreen.beatCount`.

### The pin

`NavChromeGeometryPinTests` grows by 3:

* `testManifestoChromeSitsAtTheSourcesOwnEightyEightPointTop` — 88 asserted, 64 forbidden.
* `testManifestoChromeUsesTheSourcesOwnFourteenPointGutter` — 14 asserted, 16 forbidden.
* `testManifestoHidesItsBackControlOnTheFirstBeatOnly` — through the TYPE: 0 at beat 0 and
  0.72 at every one of the other `beatCount - 1` beats, plus a `beatCount > 1` guard so the
  rule cannot go vacuous, plus a scan for the call site so the function cannot be left correct
  and orphaned.

**Mutants — 3, one batch, disjoint detectors, all KILLED.** Executed-case count read out of
the bundle on both runs (1796 of 1796).

| mutant | verdict |
|---|---|
| `chromeTop` 88 -> 64 | KILLED — `testManifestoChromeSitsAtTheSourcesOwnEightyEightPointTop` **only** |
| `chromeHorizontal` 14 -> 16 | KILLED — `testManifestoChromeUsesTheSourcesOwnFourteenPointGutter` **only** |
| `backInkOpacity(atBeat:)` returns `Metrics.backInkOpacity` unconditionally | KILLED — `testManifestoHidesItsBackControlOnTheFirstBeatOnly` **only** |

Exactly 3 failures on the batch run, one per mutant. File restored and `shasum`-verified:
`ManifestoScreen.swift 728926bd2cfdc09d346de5813e3202791c825885`.

**Suite after this unit: 1796 total · 1792 passed · 4 skipped · 0 failed** (`/tmp/nav-r2.xcresult`).

---

## 3 · The four commit/shield back controls — defect (7) DISPROVED, and pinned

`glyph-a11y-round-report.md` §4 item 7 recorded that these four chevrons "sit 2pt above their
reference positions … a `backTop`/flow-position question, not a glyph one." The work order
asked for the markup's back-control top for those nodes, a fix, a measurement and a re-diff.
**Reading the markup and measuring both axes says there is nothing to fix: the build is its
source's, exactly, and the 2pt is §0's reference-frame offset.**

### Read at the line, then measured

| node | markup | markup ink centre | build ink centre | raw reference | x, build | x, reference |
|---|---|---|---|---|---|---|
| `shieldConfirm` | `Tithe Shield.dc.html:109` `left:20px;top:118px;width:42px;height:42px` | 139 | **139.00** | 141.00 | **41.00** | **41.00** |
| `commitPaths` | `Commit Flow:143` `height:56px` + `:144` `padding:6px` + `:145` `height:34px` | 79 | **79.00** | 81.00 | **32.00** | **32.00** |
| `commitReview` | `Commit Flow:171` `left:16px;top:66px;width:42px;height:42px` | 87 | **87.00** | 89.00 | **37.00** | **37.00** |
| `commitUnlock` | `Commit Flow:239` `left:16px;top:66px;width:42px;height:42px` | 87 | **87.00** | 89.00 | **37.00** | **37.00** |

(`zzg-probe.mjs`, luminance 120; build at 3x from `build/shots-nav-entry/`, reference at 2x.
The chevron's ink is vertically centred in its own SVG box and the box is centred in the tap
circle, so "markup ink centre" is `top + height/2`.)

**Four independent reasons the 2pt is the reference frame, not the build:**

1. It is exactly §0's measured constant — 1pt page-ground lip plus 1pt frame border — arrived
   at from the DOM and from the reference's own pixels, without reference to these four nodes.
2. **The horizontal column agrees to the hundredth.** A `backTop` defect explains a vertical
   error and says nothing about x. The frame offset does: the raster carries a vertical lip
   and no horizontal one, and the DOM reports `left` = markup and `top` = markup + 1 on every
   frame probed.
3. It is not confined to the back controls. Non-chrome landmarks on the same screens carry it
   too — `shieldConfirm`'s Tithe wordmark (`Tithe Shield.dc.html:113-114`, a `height:132px`
   spacer then `height:13px` of ink) measures **ref 134.00..147.00 vs build 132.00..145.00**.
4. It is uniform in size across four different layout mechanisms — two absolutely-positioned
   buttons, one in-flow header row, and one flex column — which a per-screen constant error
   would not be.

### Consequence

**No production constant is changed by this unit.** Nudging `backTop` by 2 would move each
chevron 2pt off its own cited source line and 1pt PAST the reference inside `compare.mjs`'s
grid (which crops the lip and keeps the border), and would misalign it against every other
element on its own screen, all of which carry the same frame offset. The lip/border question
belongs to `tools/redesign-diff/compare.mjs`, which already documents it, already ran a crop x
shift sweep over it, and is parity-tracked and out of this round's scope.

### Diff

`node compare.mjs` on the four, before and after this round: **unchanged, to the hundredth**
— `shieldConfirm` 2.01%, `commitPaths` 2.82%, `commitReview` 2.77%, `commitUnlock` 3.67% —
and 0 differing pixels between the entry captures and the final ones (§4).

### The pin

Two tests, and they exist precisely because the failure mode this round found is a future
round "fixing" the phantom 2pt:

* `testShieldConfirmBackControlSitsAtItsMarkupsOwnOneEighteen` — 118 / 20 / 42, with the
  measurement in the failure message.
* `testTheThreeCommitFlowBackControlsSitAtTheirMarkupsOwnTops` — 56 / 6 / 34 / −9 / 16, plus a
  COUNT assertion that `backTop = 66` appears exactly twice (`:171` and `:239`), so nudging
  either one fails.

The measured table above is carried in the file's own comment, so the disproof travels with
the constants.

**Mutants — 2, one batch, disjoint detectors, both KILLED.** Executed-case count read out of
the bundle on both runs (1798 of 1798).

| mutant | verdict |
|---|---|
| `ShieldPhaseScreens.Metrics.backTop` 118 -> 120 (the "correction") | KILLED — `testShieldConfirmBackControlSitsAtItsMarkupsOwnOneEighteen` **only** |
| both `CommitFlowSessionScreens` `backTop` 66 -> 68 | KILLED — `testTheThreeCommitFlowBackControlsSitAtTheirMarkupsOwnTops` **only** |

Exactly 2 failures on the batch run, one per mutant. Files restored and `shasum`-verified:
`ShieldPhaseScreens.swift 05cb7aa04b97eb0b0379a0be70f8236f631b6cef`,
`CommitFlowSessionScreens.swift a549f523b3112d7f3e24fb25c06e54da7cf2ac6a`.

**Suite after this unit: 1798 total · 1794 passed · 4 skipped · 0 failed** (`/tmp/nav-r3.xcresult`).

---

## 4 · Whole-programme verification

**All 99 nodes re-captured from the round's final build** (`Tithe.app/Tithe`
`shasum a9161a623b8795a53723c04269be755cb58ad1a7`), into `build/shots-nav-all/`, all 99 passing
`p9-landmark.mjs`. Against the pre-round set (the committed `build/shots/` with `linkConsent`
and `manifesto` taken from `build/shots-nav-entry/`, the reproduced entry captures):

```
96 of 99 nodes: 0 differing pixels
linkConsent  12,735 px (0.4027%)   — §1, intended
manifesto     2,167 px (0.0685%)   — §2, intended
splash        1,639 px (0.0518%)   — NOT this round's; located and explained below
```

**`splash`.** Nothing in this round touches it: `git diff 31c6211 f35be91 --stat` is
`LinkConsentScreen.swift`, `ManifestoScreen.swift`, `NavChromeGeometryPinTests.swift`,
`project.pbxproj` and this report, and no `SplashView` among them (it is outside this lane's
allowed paths in any case). Located rather than asserted — `zzn-whereis.mjs` puts every one of
the 1,639 pixels in **`x 151.3..250.3, y 816.0..817.7`**: a 99 x 1.7pt band, which is the
splash progress bar's fill (`Tithe Splash.dc.html:51`, `role="progressbar"`). Its width is the
elapsed-time fraction at the instant of capture. The glyph round recorded the same screen at
632 px for the same reason. Two captures from the FINAL binary agree at 0 px, so the phase is
stable within a build and drifts between them.

**Consistency.** `build/shots-nav-all` vs the per-unit captures: `linkConsent` 0 px against
`build/shots-nav-fix1`, `manifesto` 0 px against `build/shots-nav-fix2`, and the four
commit/shield nodes 0 px against `build/shots-nav-entry` — so the mutant runs that rebuilt the
binary in between changed nothing that survived the restores.

**`node compare.mjs --all`:**

| node | before | after |
|---|---|---|
| `linkConsent` | 4.27% | **4.09%** |
| `manifesto` | 2.73% | **2.67%** |
| `shieldConfirm` | 2.01% | 2.01% |
| `commitPaths` | 2.82% | 2.82% |
| `commitReview` | 2.77% | 2.77% |
| `commitUnlock` | 3.67% | 3.67% |

**Program pass count: 77 of 99 — unchanged, and the 22 over gate are unchanged in
membership.** `linkConsent` was already one of the 22 and still is; `manifesto` was already
passing on the photo tier and still is. 92 print the FD-11 band-attribution notice.

**Parity.** `tools/redesign-diff/verify-parity.sh` — OK on all three tracked files
(`compare.mjs 3224b42c16fcc438`, `capture-references.mjs 956b1a94432b8466`,
`photo-screens.json de2e830df9132114`). Nothing in `tools/redesign-diff/` was touched. The four
probes this round needed (`zzn-domgeo.mjs`, `zzn-attrib.mjs`, `zzn-sbs.mjs`, `zzn-whereis.mjs`)
live in `_claude_code/tools/` beside the earlier rounds' `zz*`/`zzg*` probes and are not
parity-tracked.

**Project registration.** `Tithe.xcodeproj/project.pbxproj` gained exactly one file —
`NavChromeGeometryPinTests.swift` — as `PBXBuildFile` + `PBXFileReference` + group + Sources
entries, following the previous round's own pattern. No target, phase, or setting changed.

**Floor.** 1791 -> **1798, +7, exact.** `git diff 31c6211 HEAD -- TitheTests/` gives 7 added
`func test` and 0 removed, all in `NavChromeGeometryPinTests.swift`, and the measured suite
total is 1798 — the floor equals the measurement rather than merely not exceeding it.

**Suite: 1798 total · 1794 passed · 4 skipped · 0 failed**, one foreground run per unit,
`xcrun xcresulttool get test-results summary` on a pinned result bundle each time.
Per-class: `NavChromeGeometryPinTests 7 (new)`.

**Mutants: 7 across the round, in 3 batches, ALL KILLED, no survivors.** No two mutants in a
batch share a detector; every mutated file was restored and `shasum`-verified; on every run the
executed-case count and the failing tests' own names were read out of the result bundle, never
the verdict.

**Evidence**, in `/Users/irelandmcgill/Tithe/scratchpad/redesign-phase0-evidence/`:
`geo-linkConsent-side-by-side.png` and `geo-manifesto-side-by-side.png`, each **reference |
build before | build after**, cropped to the chrome band (linkConsent y 0..130 at 3x, manifesto
y 60..140 at 4x). The linkConsent panel shows the before-state's chevron and bars struck
through the "9:41" and swallowed by the island, and the after-state's clear of both. The
manifesto panel shows the reference's bare chrome band, the before-state's chevron, and the
after-state with no chevron and Skip at the reference's own height.

---

## 5 · What this round measured and did NOT fix

Each is a real defect, each measured this session, none of them nav chrome. In descending order
of measured cost:

1. **`linkConsent`'s type leading — the whole of its remaining 4.09%.** Its head renders at a
   32.00pt line pitch against the source's 35.2 (`:50` `font-size:32px;line-height:1.1`), and
   the three row bodies at **15.00pt against 21.75** (`:62`/`:72`/`:82`
   `font-size:15px;line-height:1.45`) — `LinkConsentScreen.row`'s 15pt `.custom` `Text` carries
   no `.titheLineBox(_:)` at all, so it renders at the bundled font's natural leading. The
   error accumulates down the column to **54.67pt** by row 3 (reference 514.00, build 459.33).
   Bands 150-550pt, 47,000+ px.
2. **`manifesto`'s dots row is missing its 44pt height — 13,165 px, 35% of that node's
   residual.** `Tithe Manifesto.dc.html:69` wraps every dot in a `width:44px;height:44px`
   button, so the row is 44pt tall with the 5pt bar centred in it. `ManifestoScreen.dots` draws
   the capsules with no such row, which puts the dots **18.00pt low** (ref 811.00..816.00,
   build 829.00..834.00) and — because the CTA sits one `gap:24` above the row — the CTA
   **37.83pt low** (ref 731.50..744.00, build 769.33..782.00). It is also a tap-target
   question, not only a geometry one, so it deserves its own unit.
3. **`manifesto` does not draw the Tithe wordmark at all.** `:46` is
   `<img alt="Tithe" style="left:155px;top:106px;width:92px;height:11.56px;opacity:0.9">` and
   the reference carries its ink at **x 155.00..247.00, y 108.00..119.00**; the build has none
   (measured: no ink above luminance 150 in `x 140..270, y 90..130`). It is the dominant part
   of the 2,753 px still in that node's 100-150pt band. Note it is also row 24-27's neighbour
   in the a11y corpus — the a11y round fixed six brand marks and this screen has none to fix.
4. **The reference frame's 1pt residual is program-wide, and `compare.mjs` owns it.** §0
   measures the reference's screen origin at raw pt 2 (1pt lip + 1pt border) where the tool
   crops 1pt (the lip) and keeps the other. Every one of the 99 nodes therefore compares 1pt
   misregistered in the vertical only. The tool's own header records the crop-x-shift sweep
   that chose the border box, so this is a known and deliberate state — but it is worth
   1pt of edge on every text run in the programme, and no screen-level fix can remove it.
   `tools/redesign-diff/` is parity-tracked; changing it is a founder-scoped decision.

Carried forward unchanged from the glyph/a11y round's own open list: RR-1 (the assistive
dwell), `commitReview`'s AX5 contrast, the 22 screens over gate, the two cited SF `arrow.right`
sites, the `Tithe Tabs.dc.html:788` "Calendar"/"Schedule" WCAG 2.5.3 divergence FOR THE
FOUNDER, and the shipped `SplashView`'s unimplemented `role="progressbar"`.

## 6 · One process note

While this round was running, a second writer committed `f1b8949`
(`docs(redesign): integration design spec — approach C`) onto `redesign-2026-09` on top of this
round's third commit. Nothing of this round's is affected — it is a single new `.planning/`
file and my three commits' file lists are disjoint from it — but it is a **one-writer-per-branch
exception** (`ENGINEERING-METHOD.md` §Multi-session governance) and is recorded here rather
than left to be discovered from the log.
