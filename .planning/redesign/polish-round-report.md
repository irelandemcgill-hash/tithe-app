# Polish round — closing the fix-round re-review residuals, `redesign-2026-09`

Work order: `.planning/redesign/fix-round-re-review.md` (verdict APPROVE, 0 CRITICAL · 0 HIGH ·
3 MEDIUM · 5 LOW), read at `5dd7515`. Written incrementally, one section per unit, as each is
verified. Every number is produced in this session unless labelled *asserted-by-others*.

## Lane

| thing | value |
|---|---|
| worktree | `/Users/irelandmcgill/Tithe/.claude/worktrees/redesign`, branch `redesign-2026-09` |
| base | `5dd7515` (`61c9585` + the re-review ledger commit). A concurrent docs-only commit, `0c7e14d` `docs(redesign): integration reconnaissance`, landed between `5dd7515` and this round's first commit; it touches `.planning/redesign/integration-recon.md` only and no test, so the floor arithmetic below is still `5dd7515..HEAD` and still exact. |
| DerivedData | `~/Library/Developer/Xcode/DerivedData/tithe-redesign-polish` (new, lane-private) |
| simulator | `tithe-redesign-p10-sim` `23488B64-3DF9-4381-A8D9-678B29E32A29` (iPhone 16 Pro, iOS 26.2), booted, reused |
| bundle id | `com.takeyourtithe.tithe` |
| gate | FD-11 with FD-16's tier list — photo ≤ 4.5%, text ≤ 2.5%; band attribution above 1.0% |
| suite floor at entry | `MIN_IOS_TESTS=1764` |

**The capture recipe was re-verified before anything was changed.** A baseline build
(`Tithe.app/Tithe` `shasum 2eb940003026d7a51f1b5c932b5d6df6b0d31b90`) was installed, the status
bar overridden to the documented values, `simctl terminate` run before every launch, and the
nine nodes this round touches re-captured into `build/shots-polish-before/`. Against the
committed `build/shots/`:

```
manifesto 0 · permissions 0 · linkConsent 0 · commitPaths 0 · commitReview 0
commitUnlock 0 · shieldConfirm 1 · fulfill 0 · habHold 0        differing pixels
```

`shieldConfirm`'s single pixel is capture noise on an animating screen. All nine passed
`p9-landmark.mjs` (real screens, not springboard PNGs). The three Dynamic Type screens were
also re-captured at L / XL / AX5 and are **byte-identical to `build/dt-after-fixR/`** on all
nine shots, so the fix round's own Dynamic Type numbers reproduce here exactly.

---

## 1 · Back glyph completeness (H-2 residual) — CLOSED, and the review's premise was wrong

### The corpus draws BOTH shapes, and only one of the seven sites was wrong

The re-review carried the seven surviving `Image(systemName: "chevron.left")` back controls as
an open residual on the assumption that the back glyph is the Lucide `arrow-left`. **Read at
the markup, node by node, that is false for six of the seven.** The corpus carries both Lucide
shapes:

```
$ for f in *.dc.html; do  arrow-left 'M19 12H5M11 18l-6-6 6-6'   chevron-left 'M15 18l-6-6 6-6'
Tithe Habits.dc.html          arrow 1   chevron 0
Tithe Permissions.dc.html     arrow 1   chevron 0
Tithe Prototype.dc.html       arrow 1   chevron 1
Tithe Tabs.dc.html            arrow 4   chevron 1
Tithe Commit Flow.dc.html     arrow 0   chevron 3
Tithe Link Account.dc.html    arrow 0   chevron 1
Tithe Shield.dc.html          arrow 0   chevron 1
SetTermsA/ADark.dc.html       arrow 0   chevron 2 each
```

Per site, each read at the cited line before any decision:

| Swift site | node | markup | shape | verdict |
|---|---|---|---|---|
| `PermissionsScreen.swift:122` | `permissions` | `Tithe Permissions.dc.html:38` (button at `:37`, `left:16 top:64 48x48`) | **`M19 12H5M11 18l-6-6 6-6`**, 20x20, sw 1.7 | **PORTED to `TitheBackGlyph`** |
| `ManifestoScreen.swift:123` | `manifesto` | `Tithe Manifesto.dc.html:49` (button `:48`, `left:14 top:88 48x48`, `aria-label="Previous"`) | `m15 18-6-6 6-6`, 19x19, sw 1.6 | chevron — KEPT |
| `ShieldPhaseScreens.swift:116` | `shieldConfirm` | `Tithe Shield.dc.html:110` (button `:109`, `left:20 top:118 42x42`) | `M15 18l-6-6 6-6`, 20x20, sw 1.6 | chevron — KEPT |
| `CommitFlowSessionScreens.swift:59` | `commitPaths` | `Tithe Commit Flow.dc.html:146` (button `:145`) | `M15 18l-6-6 6-6`, 20x20, sw 1.6 | chevron — KEPT |
| `CommitFlowSessionScreens.swift:245` | `commitReview` | `Tithe Commit Flow.dc.html:172` (button `:171`, `isReview` block) | `M15 18l-6-6 6-6`, 20x20, sw 1.6 | chevron — KEPT |
| `CommitFlowSessionScreens.swift:483` | `commitUnlock` | `Tithe Commit Flow.dc.html:240` (button `:239`, `isUnlock` block) | `M15 18l-6-6 6-6`, 20x20, sw 1.6 | chevron — KEPT |
| `LinkConsentScreen.swift:127` | `linkConsent` | `Tithe Link Account.dc.html:41` (button `:40`, `44x44 margin-left:-12`) | `M15 18l-6-6 6-6`, 19x19, sw 1.7 | chevron — KEPT |

So H-2's residual is **one** wrong glyph, not seven, and the two chromes the fix round already
corrected plus this one account for every `arrow-left` in the corpus that the app draws.

### What changed

`Tithe/Screens/Redesign/PermissionsScreen.swift` — the back control now draws
`TitheBackGlyph(size: Metrics.backGlyphSize, ink: TitheColors.statementInk)` inside the same
48pt tap circle, with `backGlyphSize = 20` added to `Metrics` citing `:38`'s own `width="20"`.
Nothing else in the file moved.

### Evidence — and an honest zero

**The captured `permissions` node shows 0 differing pixels, because it does not draw the back
control at all.** `PermissionsScreen` starts at `step = .screenTime`
(`PermissionsScreen.swift:61`) and the back button is inside `if step != .screenTime`
(`:120`) — the reference PNG and the node capture are both step 1. Re-captured from the fixed
build (`Tithe.app/Tithe` `shasum 9e084b7925639d365e702cd4318a98bbe8ddb736`), all nine touched
nodes against the pre-change set:

```
manifesto 0 · permissions 0 · linkConsent 0 · commitPaths 0 · commitReview 0
commitUnlock 0 · shieldConfirm 0 · fulfill 0 · habHold 0        differing pixels
```

**Program pass count therefore does not move on this unit, and no reference node pictures the
fix.** So it was verified by driving the screen: launched `-titheScreen permissions`, tapped
"Connect Screen Time" to reach `step = .notifications`, and measured the drawn glyph's ink box
on the capture:

```
measured ink box   13.33 x 11.33 pt   at centre (39.83, 87.83)
expected           13.08 x 11.42 pt   = 14 x 20/24 + 1.7 x 20/24  (shaft span + stroke)
button centre      (40, 88)           = left 16 + 24, top 64 + 24
```

Within a third of a point on both axes — the same residual the H-2 pin already records for the
two shared chromes (13.00 x 11.33 measured against a 13.00 x 11.00 reference, a 3x capture of a
1.4167pt round-capped stroke). Evidence: `polish-permissions-back-glyph.png`.

### The pin

`TitheTests/BackGlyphPinTests.swift` gains a runtime disk sweep of
`Tithe/Screens/Redesign` + `Tithe/Components/Redesign` (66 files) and **3** tests:

* `testTheChevronSweepVisitsBothRedesignDirectories` — >= 60 files and two named files present,
  so the two rules below cannot pass on an empty list.
* `testChevronLeftIsConfinedToTheCitedAllowList` — any `chevron.left` outside the four
  allow-listed files fails, and the assertion runs **both ways** (`seen == allowList`), so
  deleting a site without deleting its row also fails. Each allow-list row carries the
  `.dc.html` line it was read at.
* `testPermissionsDrawsThePortedArrowAtTheSourcesOwnTwentyPoint` — a forbidding rule alone can
  be satisfied by deleting the control, so the positive claim is pinned separately.
  `PermissionsScreen.Metrics` is `private`; the two constants are read out of the source rather
  than by widening access, the shape `RedesignDesignLinterTests` already uses for this file.

**Mutants — 4, all killed, three batches; every file restored and `shasum`-verified.**

| batch | mutant | verdict |
|---|---|---|
| A (alone) | `PermissionsScreen`'s `TitheBackGlyph` reverted to `Image(systemName: "chevron.left")` | KILLED — `testChevronLeftIsConfinedToTheCitedAllowList` **and** `testPermissionsDrawsThePortedArrow…` |
| B | a `chevron.left` added to `TitheHoldButton.swift` (a non-allow-listed *component*) | KILLED — `testChevronLeftIsConfinedToTheCitedAllowList` only |
| B | `PermissionsScreen.Metrics.backGlyphSize` 20 → 24 | KILLED — `testPermissionsDrawsThePortedArrow…` only |
| C (alone) | `sweptDirectories` narrowed to `Components/Redesign` | KILLED — `testTheChevronSweepVisitsBothRedesignDirectories` |

Batch B's two mutants share no detector. Executed-test count read from the result bundle on
every run (9 cases, all named) — never the verdict.

Restored shasums: `PermissionsScreen.swift d162b8bd…`, `TitheHoldButton.swift 2aec9582…`,
`BackGlyphPinTests.swift 32231233…`.

### REPORTED, not fixed

The six kept sites draw **SF Symbols'** `chevron.left`, not a port of Lucide's `chevron-left`.
They are the right family of shape by the markup; their metrics are SF's — the same class of
divergence H-2 measured for the arrow (SF `chevron.left` @20 draws a 9.67 x 17.00 ink box where
the reference wants 13.00 x 11.00). Porting them is a pixel-moving change on six in-programme
nodes and wants its own measured round. Recorded in the pin's own doc comment so it cannot be
lost.

Also noticed and NOT touched: `PermissionsScreen.swift:136`'s "Later" affordance draws SF
`arrow.right` at `.system(size: 15)` where `Tithe Permissions.dc.html:43` draws Lucide
`arrow-right` `M5 12h14M13 6l6 6-6 6` at 17x17 / sw 1.7. Same family of defect, forward glyph,
out of this unit's scope.

---

## 2 · AX5 residuals (H-3) — REACHABLE, and one of the three is a scrim decision, not a clip

### What changed

New: `Tithe/Components/Redesign/TitheAccessibilitySizeFallback.swift` — the house pattern from
`ExitGateBody` (`Tithe/Views/EarlyExitDecisionView.swift:224-291`, read-only; written after the
2026-07-06 QA finding "at AX5 the fixed layout clipped BOTH actions off-screen — a member at
the largest type size could neither confirm nor decline on the money screen"), factored as a
modifier because the three screens here share no scaffold: a `TitheGroundScreen` content
column, a `HabitsFlexColumn` `Layout`, and a bare `VStack` inside a `ZStack`.

```
if Gate.usesFallback(dynamicTypeSize) {          // Gate = size.isAccessibilitySize
    GeometryReader { geo in
        ScrollView(showsIndicators: false) { content.frame(minHeight: geo.size.height, alignment: .top) }
            .scrollBounceBehavior(.basedOnSize)
    }
} else {
    content                                       // untouched — the no-op branch
}
```

The shipped `ExitGateBody` was **not** touched: it owns its own hero/headline/controls spacing
and sits on the money path.

Applied at exactly three sites: `ObligationScreens.swift` (`fulfill`'s content column),
`HabitsScreens.swift` (`holdColumn` only), `CommitFlowSessionScreens.swift`
(`CommitReviewScreen`'s content column).

**The default rendering is unchanged by construction.** Below `isAccessibilitySize` the
modifier returns its content with nothing wrapped around it, so the 0.0000% deltas below are a
confirmation of the code path rather than the argument for it.

### The binding line, and where the gate sits

`05-VISUAL-VERIFICATION.md` §5's acceptance line is "Dynamic Type one step up does not clip".
One step up from `.large` is `.xLarge`, and the DESIGNED layout has to survive it — a gate that
fired at `.xLarge` would swap the layout on the very size the checklist judges. So the gate is
`isAccessibilitySize` (`.accessibility1` and above) and nothing else, and that is pinned as a
pure function rather than left as an inline condition.

### Clip status — measured, 18 shots (3 screens x L/XL/AX5, before and after)

Ink in the 836..874pt bottom inset, home indicator's own pill excluded (`zz-bottom.mjs`):

| screen | L | XL | AX5 before | AX5 after | verdict |
|---|---|---|---|---|---|
| `fulfill` | 0 px | 0 px | **5,359 px** (first row 845.3pt) | **0 px** | **FIXED — reachable** |
| `habHold` | 0 px | 0 px | **12,920 px** (first row 836.0pt) | **0 px** | **FIXED — reachable** |
| `commitReview` | 11,383 px | 8,905 px | 2,112 px | 2,112 px | **NOT CLIPPED at any size** — the ink in the inset is the full-bleed photograph, by design (the fix round's own table says so); the fallback is a guard here, not a fix |

Pixel delta, before vs after, same build recipe:

```
              L          XL         AX5
fulfill    0.0000%    0.0000%    16.4344%
habHold    0.0000%    0.0000%    28.4524%
commitReview 0.0000%  0.0000%     0.0000%
```

**L and XL are byte-identical on all three screens** — 0 differing pixels, not "under
threshold". `commitReview` is 0.0000% at AX5 as well, because its content already fits the
viewport and `minHeight: geo.size.height` therefore reproduces the identical layout.

### Reachability was verified by driving the simulator, not inferred from the inset count

A zero in the bottom-inset band could equally mean "scrolled out of view and still
unreachable". So both fixed screens were launched at
`-UIPreferredContentSizeCategoryName UICTContentSizeCategoryAccessibilityXXXL` and scrolled:

* `fulfill` — "Confirm on my word" comes fully into the frame below "I've made the transfer".
* `habHold` — both "Lift the shield" (inert, five outstanding) and "End now instead" come fully
  into the frame below the fifth habit row.

Evidence: `polish-ax5-reachability-fulfill-habHold.png`.

**And the drag control was checked, because a `ScrollView` around a gesture is the obvious way
to break one.** `commitReview`'s `TitheSlideToCommit` is a bare `DragGesture` with no tap path.
At AX5, with the fallback active, a slow ten-sample horizontal drag from the knob moved it
36.0 -> 60.0 -> 61.3pt while the progress fill grew 85.7 -> 150.3pt across concurrent frames —
so the vertical scroll view does not steal the horizontal drag and the control still works.

### `commitReview`'s real residual, NOT fixed — a design decision

The fix round described `commitReview` at AX5 as "slide control low, prose on the unscrimmed
photograph". Measured here, **only the second half is true**: nothing is clipped and everything
is reachable at every size, before and after. What remains is that "Nothing moves unless you
end early." sits at low contrast on the bright part of `poolside-towel` once the type grows.
That is a **scrim decision** — whether the photo's mask ramp grows with the type size — and it
is a design change with its own capture, not a layout literal. Not taken here. The fallback is
kept on the screen anyway, as a guard against a longer string or a shorter device pushing the
content past the viewport; it costs nothing at standard sizes (0.0000%) and nothing at AX5
today (0.0000%).

### The pin

`TitheTests/AccessibilitySizeFallbackPinTests.swift`, **5** tests:

* `testTheGateIsAccessibilitySizesOnlySoTheBindingStepUpKeepsTheDesignedLayout` — a behavioural
  pin on `Gate.usesFallback`: false for all seven standard sizes (`.xLarge` named in the
  message), true for all five accessibility sizes.
* `testTheFallbackIsTheHousePattern` — the modifier must carry the gate branch, the
  `ScrollView`, `minHeight: geo.size.height`, `.scrollBounceBehavior(.basedOnSize)`, **and** an
  `else` branch that returns `content` untouched. That last assertion is what holds the
  "unchanged by construction" claim executably.
* `testTheThreeMeasuredScreensCarryTheFallback` — each of the three named files.
* `testTheFallbackSitesAreExactlyTheThreeMeasuredScreens` — a two-way sweep of both redesign
  directories, so a fourth site (which would move a screen nobody measured) also fails.
* `testTheFallbackSweepVisitsBothRedesignDirectories` — 67 files, so the rule above cannot pass
  on an empty list.

**Mutants — 4, all killed, two batches; every file restored and `shasum`-verified.**

| batch | mutant | verdict |
|---|---|---|
| D | `Gate.usesFallback` widened to `size >= .xLarge` | KILLED — `testTheGateIsAccessibilitySizesOnly…` only |
| D | `.scrollBounceBehavior(.basedOnSize)` deleted from the modifier | KILLED — `testTheFallbackIsTheHousePattern` only |
| D | `.titheAccessibilitySizeFallback()` added to `ManifestoScreen.swift` | KILLED — `testTheFallbackSitesAreExactlyTheThree…` only |
| E (alone) | `.titheAccessibilitySizeFallback()` removed from `HabitsScreens.swift` | KILLED — `testTheThreeMeasuredScreensCarryTheFallback` (it also blinds the site rule, hence its own batch) |

Batch D's three mutants share no detector. Executed-test counts read from the result bundle on
every run (5 cases, all named), never the verdict. Restored shasums:
`TitheAccessibilitySizeFallback.swift 745f57a0…`, `HabitsScreens.swift 8632d654…`,
`ManifestoScreen.swift a863f630…`.

### Whole-programme pixel check

All **99** nodes re-captured from the fixed build
(`Tithe.app/Tithe` `shasum e50dfd75e815366562576eb0c3e90a6c9fc41ded`) and diffed against the
committed `build/shots/`:

```
97 of 99 nodes: 0 differing pixels
splash        146 px (0.0046%)  — the documented animation noise on that screen
shieldConfirm   1 px (0.0000%)  — capture noise
```

Two nodes first read as moved (`permissions` 51px, `sessionSetupDark` 42px) and **re-captured
at 0 on both** — transition timing, not layout. All 99 passed `p9-landmark.mjs`.
`node compare.mjs --all`: **22 not passing, 77 of 99** — unchanged, as expected from a
pixel-neutral round. Evidence: `polish-dynamic-type-grid.png`. No
`polish-<node>-side-by-side.png` was produced, because **no node moved** at the captured size.

---

## 3 · The re-review's three MEDIUM and five LOW — one line each

| finding | outcome |
|---|---|
| **RR-1** the 900ms dwell is bypassed on the assistive path, and the record calls the intent "honoured" | **Behaviour unchanged (founder decision, §4). The RECORD is corrected**: `TitheHoldButton.swift`'s dated correction now says precisely which half of the intent survives ("a stray tap does nothing") and which does not (the dwell), and routes the decision to §4 rather than closing it in a comment. |
| **RR-2** the claim that the corpus carries exactly one accessibility string is false, and it is in shipped source | **FIXED as a dated correction, with my own count**: 54 `aria-*` occurrences and **25** distinct `aria-label` values (22 literal + 3 template placeholders) across all 25 `.dc.html` files. All 25 read; none names a hold, slide, commit or confirm control, so H-1's conclusion survives — and that was checked, not assumed. The corpus's own a11y specification (tab bar, spine, splash progressbar, manifesto tablist) is filed as still-unchecked. |
| **RR-3** M-1's duration ceiling has no pin | **FIXED with the swept form the re-review asked for**: `testEveryDurationConstantInTheSweptTreeIsInsideTheHouseCeiling` reads every `static let …Duration…` out of the tree at runtime (9 constants) instead of five named ones, with the 900ms hold as the single `file:constant`-keyed exception. |
| **LOW-1** `HomeCopyPinTests:201` is a new tautology | **FIXED**: replaced with uniqueness of the `(node, text, file)` triple. "Done" is legitimately pinned twice (`obPending` in `HomeCommitFlowScreens`, `obVerified` in `HomeScreen` — the same citation, two files, two independent claims), so plain text-uniqueness would have been wrong; the triple is the real invariant. |
| **LOW-2** `HomeIdleScreen.Metrics.frameWidth` is dead | **FIXED**: deleted. `grep` confirms no remaining reference; 0 differing pixels on `homeIdle`. |
| **LOW-3** `TitheTermsSheet:17`'s `reduceMotion` is unused | **FIXED**: deleted. The live one is the modifier's at `:112`. `TitheTermsSheet` has no call site outside its own file, so no node can move. |
| **LOW-4** citation drift, four instances | **FIXED, each re-read at the source before correcting**: `PermissionsScreen.swift:114` → `:122`; `Tithe Prototype.dc.html:342` → `:343` (`:342` is the button; the inner column's `gap:5px` is `:343`); `:339` → `:340` (`:339` is the `<sc-if>`; the wrapper carrying `margin-top:8px` is `:340`); the "45-row" copy table → **46** rows, in the report, in `ship-check.sh`'s floor comment, and in the assertion itself (`>= 45` → `>= 46`). The `HomeCopyPinTests` header's "FOUR template strings" → three. All corrections are dated and visible, never silent. |
| **LOW-5** the seven `chevron.left` sites have no tripwire | **FIXED in §1** — a cited, two-way allow-list in `BackGlyphPinTests`. |

### Pins and mutants for this unit

`RedesignDesignLinterTests` goes 9 → 10 tests; `HomeCopyPinTests` stays at 4 (one assertion
replaced, not added).

| batch | mutant | verdict |
|---|---|---|
| F | `PermissionsScreen.Metrics.stepDuration` 0.42 → 0.44 — **exactly the M-1 regression RR-3 named** | KILLED — `testEveryDurationConstantInTheSweptTreeIsInsideTheHouseCeiling` only. `testEveryAnimationDurationIsInsideTheHouseCeiling` (the old five-constant rule) stayed GREEN, which is the gap, demonstrated rather than asserted. |
| F | a `HomeCopyPinTests` row duplicated verbatim | KILLED — `testTheTableCoversAllElevenHomeStatesAndDidNotShrink` only |

No shared detector. Restored shasums: `PermissionsScreen.swift d162b8bd…`,
`HomeCopyPinTests.swift 0a15afef…`.

Pixel check on the nodes these edits could touch: `homeIdle`, `exitPending`, `setDelete`,
`habHold`, `permissions`, `paywall` — **0 differing pixels each**.

---

## 4 · FOR THE FOUNDER — the 900ms dwell on the assistive path (RR-1)

**Filed, not fixed. No behaviour was changed here and none should be until this is decided.**

**What is true today.** *verified-in-code.* `TitheHoldButton` is the 900ms hold-to-confirm on
two member-facing gates: **"Hold to delete"** (account deletion, `setDelete`) and **"Hold to
step away"** (the step-away gate, `exitPending`), plus the `habHold` variants. Since the fix
round closed H-1, VoiceOver members can reach it — before that the control was inert for them,
which was strictly worse. But the assistive path runs
`HoldState.confirmWithoutHold()` (`TitheHoldButton.swift:238-243` at `6089b68`), which is
`begin(); complete(); release()` with no timer, and `confirmFromAssistiveAction()` cancels the
pending work item, zeroes the progress, plays the haptic and calls `onComplete()` immediately.
So **under VoiceOver these two controls fire on a single standard double-tap.** A sighted
member must dwell for 900ms; an assistive member must not. The touch path is byte-unchanged and
a stray tap still does nothing — but the dwell, which is what the 900ms *is*, is gone on that
path.

This is a member-facing asymmetry on a destructive action and a money-adjacent one, and the
900ms exists precisely to make those two acts deliberate. That is a product judgment about who
gets which friction, not an engineering detail, so it is put here rather than resolved in a
comment. (The comment at the site has been corrected in this round to say exactly this instead
of claiming the intent is "honoured".)

**The three options, as they actually trade off:**

1. **Keep the immediate confirm.** VoiceOver's own double-tap is already a deliberate,
   two-stage act (focus the element, then double-tap), and the platform's convention is that a
   button activates on activation. Simplest, ships today, and is what is in the tree.
   *Cost:* the two gates are meaningfully easier to trigger for assistive members than for
   everyone else, and nothing announces that difference.
2. **Require a second confirmation step.** The default activate ARMS the control and announces
   it ("Armed. Activate again to delete."); a second activation within a short window fires.
   Restores deliberateness as a *count* rather than as a *duration*, which is the standard
   assistive idiom for destructive actions, and needs no synthesised gesture.
   *Cost:* two taps where the rest of the app takes one; the armed state has to time out and be
   announced, and the copy is member-facing, so it is a copy decision as well.
3. **Run the real 900ms timer with a spoken progress announcement.** The assistive action starts
   the same timer the touch path runs and posts VoiceOver announcements as it fills; completion
   fires at 900ms.
   *Cost:* the member waits with nothing to hold, which reads as an unexplained delay rather
   than as an act; announcements during a wait are noisy; and it is the most code on the most
   sensitive control.

**No agent should pick.** Options 2 and 3 both change member-facing behaviour on a destructive
and a money-adjacent gate, and option 2 adds a member-facing string, which `CLAUDE.md` makes a
founder decision outright.

---

## 5 · Gate, floor, tests, and evidence

**Suite: 1773 total · 1769 passed · 4 skipped · 0 failed.** *measured*, one foreground run,
lane DerivedData `tithe-redesign-polish`, destination
`23488B64-3DF9-4381-A8D9-678B29E32A29`, `xcrun xcresulttool get test-results summary` on a
pinned result bundle. Per-class, every new and changed class accounted for by name and count:

```
BackGlyphPinTests                  9   (6 -> 9)
AccessibilitySizeFallbackPinTests  5   (new)
RedesignDesignLinterTests         10   (9 -> 10)
HomeCopyPinTests                   4   (unchanged; one assertion replaced)
```

**Floor 1764 -> 1773 (+9), exact.** `git diff 5dd7515 HEAD -- TitheTests/` gives **9** added
`func test` and **0** removed. 1764 + 9 = 1773, and `MIN_IOS_TESTS` equals the measured total
rather than merely not exceeding it.

**Mutants: 10, in 6 batches, ALL KILLED — none surviving.** No two mutants in a batch share a
detector; every mutated file was restored and `shasum`-verified against its pre-mutant value;
and on every run the **executed-test count and the detector's own name** were read out of the
result bundle, never the verdict — the guard the fix round's own process note asked for, since
a mistyped `-only-testing:` runs zero tests and prints `TEST SUCCEEDED`.

**Program pass count: 77 of 99 — unchanged, and that is the expected outcome of a
pixel-neutral round.** The 22 over gate are unchanged in membership and to the hundredth:
`charityPicker` 8.09 · `homeActive` 7.14 · `homeActiveBound` 6.98 · `obOutstanding` 5.64 ·
`homeEmpty` 4.99 · `obVerified` 4.61 · `homeUnreadable` 4.45 · `clarHabitsUnset` 4.43 ·
`linkConsent` 4.27 · `amountCause` 4.21 · `amountFuture` 4.18 · `clarHabitsBound` 4.01 ·
`clarHabits` 3.84 · `fitTarget` 3.78 · `commitUnlock` 3.68 · `sessionSetup` 3.58 ·
`sessionSetupDark` 3.58 · `appSelection` 3.37 · `habBind` 3.20 · `linkChoose` 2.93 ·
`paywall` 2.74 · `clarNormal` 2.55. 92 still print the FD-11 band-attribution notice.

**Final whole-programme pixel check**, all 99 nodes from the final build
(`Tithe.app/Tithe` `shasum 1466dd15dd0240475de5d93e7513369fe867641a`), against the committed
`build/shots/`, all 99 passing `p9-landmark.mjs`:

```
93 of 99 at 0 differing pixels on the first capture.
Six read as moved and FIVE re-captured at 0 — exitConfirm 38, habViewLight 148,
homeFailure 68, schedUnread 46, shieldConfirm 1: transition timing, not layout.
splash 150 px (0.0047%), and 176 on the re-capture — the documented animation
noise on that screen, which varies capture to capture and is why it is documented.
```

So: **no node in the programme moved at the captured Dynamic Type size, on any of the three
units.**

**Parity.** `tools/redesign-diff/verify-parity.sh` — OK on all three tracked files
(`compare.mjs 3224b42c16fcc438`, `capture-references.mjs 956b1a94432b8466`,
`photo-screens.json de2e830df9132114`). Nothing in `tools/redesign-diff/` was touched.

**Evidence**, in `/Users/irelandmcgill/Tithe/scratchpad/redesign-phase0-evidence/`:

* `polish-dynamic-type-grid.png` — the three AX5 screens at L / XL / AX5, **before and after**,
  18 panels. L and XL rows are byte-identical across the split.
* `polish-ax5-reachability-fulfill-habHold.png` — `fulfill` and `habHold` at AX5, scrolled, with
  "Confirm on my word" / "Lift the shield" + "End now instead" fully in frame.
* `polish-permissions-back-glyph.png` — the ported Lucide `arrow-left` on `permissions` step 2,
  the only place in the build that draws it and no captured node shows it.

**No `polish-<node>-side-by-side.png` was produced, and that is a finding rather than an
omission:** no screen moved at the captured size, so there is no before/after pair to composite.

---

## 6 · What is still open after this round

1. **RR-1, the assistive dwell** (§4) — a founder decision, filed with its three options.
2. **`commitReview`'s AX5 contrast** — the note on the unscrimmed photograph. A scrim decision;
   the screen is NOT clipped and everything on it is reachable, measured.
3. **The corpus's own accessibility specification** — 54 `aria-*` occurrences and 25 distinct
   `aria-label` values across the drop (tab bar, spine, splash progressbar, manifesto tablist,
   "Show password"), and the build has never been checked against them. RR-2 surfaced this by
   demolishing the "exactly one string" premise; nobody has done the pass.
4. **The six kept `chevron.left` sites draw SF Symbols, not a port of Lucide's `chevron-left`.**
   Right family, wrong metrics — the same class of divergence H-2 measured for the arrow. Six
   in-programme nodes would move; wants its own measured round.
5. **`PermissionsScreen`'s "Later" glyph** — SF `arrow.right` at 15pt where
   `Tithe Permissions.dc.html:43` draws Lucide `arrow-right` at 17 / sw 1.7. Same family,
   forward glyph.
6. **The 22 screens over gate** — unchanged by this round, and the fix round's own "what a next
   round should take first" list (charityPicker's CTA state, the `amount` block's +13.5pt
   offset, the Link family's glyph substitution, M-4/M-8, M-9) still stands ahead of them.
